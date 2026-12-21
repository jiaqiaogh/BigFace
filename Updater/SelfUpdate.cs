using System;
using System.Diagnostics;
using System.IO;
using System.Net.Http;
using System.Reflection;
using System.Security.Cryptography;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;
using System.Web.Script.Serialization;
using System.Windows.Forms;

internal static class SelfUpdate {
    const string Raw="https://raw.githubusercontent.com/jiaqiaogh/BigFace/";
    const string Signal=@"Local\BigFaceSwap-";
    static readonly HttpClient client=new HttpClient(new HttpClientHandler{AllowAutoRedirect=false}){
        Timeout=TimeSpan.FromSeconds(45), MaxResponseContentBufferSize=64*1024*1024
    };
    static string Current {get{return Assembly.GetExecutingAssembly().Location;}}
    public class Release {
        public string version{get;set;}
        public string sha256{get;set;}
        public int bytes{get;set;}
    }
    internal static Release Parse(string json,string current){
        var r=new JavaScriptSerializer().Deserialize<Release>(json);
        if(r==null||!Regex.IsMatch(r.version??"",@"\A\d{4}\.\d{2}\.\d{2}\.\d{2,}\z")||
           !Regex.IsMatch(r.sha256??"",@"\A[0-9a-fA-F]{64}\z")||r.bytes<=0||r.bytes>64*1024*1024)
            throw new InvalidDataException("更新清单无效");
        return new Version(r.version)>new Version(current)?r:null;
    }
    internal static async Task<Release> Check(){
        string minute=DateTime.UtcNow.ToString("yyyyMMddHHmm",System.Globalization.CultureInfo.InvariantCulture);
        string json=await client.GetStringAsync(Raw+"AddOns-Update/updater.json?t="+minute).ConfigureAwait(false);
        return Parse(json,App.version);
    }
    internal static string Hash(string path){
        using(var file=File.OpenRead(path))
        using(var sha=SHA256.Create())return BitConverter.ToString(sha.ComputeHash(file)).Replace("-","");
    }
    internal static void Verify(string path,Release r){
        if(new FileInfo(path).Length!=r.bytes)
            throw new InvalidDataException("更新文件校验失败，已保留当前版本。预期 "+r.bytes+" 字节，实际 "+new FileInfo(path).Length+" 字节。");
        if(!String.Equals(Hash(path),r.sha256,StringComparison.OrdinalIgnoreCase))
            throw new InvalidDataException("更新文件 SHA256 不匹配，已保留当前版本。");
    }
    static Process Launch(string path,string args){
        return Process.Start(new ProcessStartInfo(path,args){UseShellExecute=false,WorkingDirectory=Path.GetDirectoryName(path)});
    }
    static string Suffix(string id){return "."+id+".upgrade.exe";}
    static async Task<byte[]> Fetch(string url){
        using(var req=new HttpRequestMessage(HttpMethod.Get,url)){
            req.Headers.UserAgent.ParseAdd("BigFaceUpdater/1.0");
            req.Headers.CacheControl=new System.Net.Http.Headers.CacheControlHeaderValue{NoCache=true};
            if(req.RequestUri.Host=="api.github.com")req.Headers.Accept.ParseAdd("application/vnd.github.raw+json");
            using(var response=await client.SendAsync(req).ConfigureAwait(false)){
                response.EnsureSuccessStatusCode();
                return await response.Content.ReadAsByteArrayAsync().ConfigureAwait(false);
            }
        }
    }
    internal static async Task DownloadVerified(string commit,Release notice,string stage,Func<string,Task<byte[]>> fetch){
        string root=Raw+commit+"/",name=Uri.EscapeDataString("插件更新器.EXE");
        var json=await fetch(root+"updater.json").ConfigureAwait(false);
        var pinned=Parse(System.Text.Encoding.UTF8.GetString(json),App.version);
        if(pinned==null||pinned.version!=notice.version||pinned.bytes!=notice.bytes||
           !String.Equals(pinned.sha256,notice.sha256,StringComparison.OrdinalIgnoreCase))
            throw new InvalidDataException("发布版本已变化，请重新检查更新。");
        for(int attempt=0;attempt<3;attempt++){
            string url=attempt==2
                ?"https://api.github.com/repos/jiaqiaogh/BigFace/contents/"+name+"?ref="+commit
                :root+name+"?request="+Guid.NewGuid().ToString("N");
            try{
                var data=await fetch(url).ConfigureAwait(false);
                using(var f=new FileStream(stage,FileMode.CreateNew,FileAccess.Write,FileShare.None))
                    f.Write(data,0,data.Length);
                Verify(stage,pinned);
                return;
            }catch(Exception ex) when(ex is InvalidDataException||ex is HttpRequestException||ex is TaskCanceledException){
                TryDelete(stage);
                if(attempt==2)throw;
                await Task.Delay(500*(attempt+1)).ConfigureAwait(false);
            }
        }
    }
    internal static async Task Prepare(Release r){
        var commit=await Task.Run(()=>Engine.BranchCommit("AddOns-Update")).ConfigureAwait(false);
        string id=Guid.NewGuid().ToString("N"),stage=Current+Suffix(id);
        bool handed=false;
        try{
            await DownloadVerified(commit,r,stage,Fetch).ConfigureAwait(false);
            using(var ready=new EventWaitHandle(false,EventResetMode.ManualReset,Signal+id))
            using(var child=Launch(stage,"--apply "+Process.GetCurrentProcess().Id+" "+id+" "+r.sha256)){
                if(!ready.WaitOne(15000))throw new IOException("新版未响应，当前版本继续运行。");
                handed=true;
            }
        }finally{if(!handed)TryDelete(stage);}
    }
    static void TryDelete(string path){try{File.Delete(path);}catch(IOException){}catch(UnauthorizedAccessException){}}
    internal static void Replace(string source,string target,string expected,Func<bool> restart){
        string candidate=source+".tmp",backup=source+".bak";
        try{
            File.Copy(source,candidate,false);
            if(!String.Equals(Hash(candidate),expected,StringComparison.OrdinalIgnoreCase))throw new InvalidDataException("新版本校验失败");
            File.Replace(candidate,target,backup);
            try{
                if(!restart())throw new IOException("新版本未成功启动");
            }catch{
                File.Replace(backup,target,null);
                throw;
            }
            TryDelete(backup);
        }finally{TryDelete(candidate);}
    }
    // The verified new executable performs the swap after the running copy exits.
    internal static int Apply(string[] args){
        string target=null;bool stopped=false;
        try{
            Guid token;int pid;
            if(args.Length!=4||!Guid.TryParseExact(args[2],"N",out token)||!int.TryParse(args[1],out pid))return 2;
            string id=args[2],suffix=Suffix(id);
            if(!Current.EndsWith(suffix,StringComparison.OrdinalIgnoreCase))return 2;
            target=Current.Substring(0,Current.Length-suffix.Length);
            using(var parent=Process.GetProcessById(pid)){
                if(!String.Equals(parent.MainModule.FileName,target,StringComparison.OrdinalIgnoreCase)||
                    !String.Equals(Hash(Current),args[3],StringComparison.OrdinalIgnoreCase))return 2;
                using(var gate=EventWaitHandle.OpenExisting(Signal+id))gate.Set();
                if(!parent.WaitForExit(30000))return 3;
            }
            stopped=true;
            Replace(Current,target,args[3],()=>{
                using(var started=new EventWaitHandle(false,EventResetMode.ManualReset,Signal+"ready-"+id))
                using(var child=Launch(target,"--updated "+id)){
                    while(true){
                        if(started.WaitOne(200))return true;
                        if(child.HasExited)return false;
                    }
                }
            });
            return 0;
        }catch(Exception ex){
            if(stopped){
                MessageBox.Show("更新器升级未完成："+ex.Message,"插件更新器");
                try{if(File.Exists(target)&&!File.Exists(Current+".bak"))Launch(target,"");}catch{}
            }
            return 1;
        }
    }
    internal static void SignalWindow(){
        var args=Environment.GetCommandLineArgs();Guid id;
        if(args.Length!=3||args[1]!="--updated"||!Guid.TryParseExact(args[2],"N",out id))return;
        try{using(var ready=EventWaitHandle.OpenExisting(Signal+"ready-"+args[2]))ready.Set();}
        catch(WaitHandleCannotBeOpenedException){return;}
        Task.Run(()=>{
            string stage=Current+Suffix(args[2]);
            for(int i=0;i<60&&File.Exists(stage);i++){Thread.Sleep(500);TryDelete(stage);}
        });
    }
}

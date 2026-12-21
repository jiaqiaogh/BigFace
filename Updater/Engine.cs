using System;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Collections.Generic;
using System.Text;
using System.Text.RegularExpressions;
using System.Net;
using System.Net.Http;
using System.Security.Cryptography;
using System.Web.Script.Serialization;

class Item {
    public string name{get;set;}
    public string displayName{get;set;}
    public string local{get;set;}
    public string remote{get;set;}
    public string status{get;set;}
    public string notes{get;set;}
    internal Dictionary<string,byte[]> files=new Dictionary<string,byte[]>(StringComparer.OrdinalIgnoreCase);
    internal string original;
}
class Engine {
    internal string Folder;
    internal bool Connected;
    internal volatile bool Installing;
    internal List<Item> Items=new List<Item>();
    static readonly StringComparer CI=StringComparer.OrdinalIgnoreCase;
    static readonly HttpClient http=new HttpClient{Timeout=TimeSpan.FromSeconds(90)};
    string revision;
    int total;
    const int Limit=256*1024*1024;
    internal static string Resolve(string selected){
        var d=new DirectoryInfo(selected);
        if(!d.Exists)return null;
        if(CI.Equals(d.Name,"AddOns")&&d.Parent!=null&&CI.Equals(d.Parent.Name,"Interface"))return d.FullName;
        if(File.Exists(Path.Combine(d.FullName,"WoW.exe"))||Directory.Exists(Path.Combine(d.FullName,"Interface","AddOns")))
            return Path.Combine(d.FullName,"Interface","AddOns");
        return null;
    }
    static byte[] Download(string url){
        using(var req=new HttpRequestMessage(HttpMethod.Get,url)){
            req.Headers.UserAgent.ParseAdd("BigFaceUpdater/1.0");
            using(var res=http.SendAsync(req,HttpCompletionOption.ResponseContentRead).GetAwaiter().GetResult()){
                if(res.StatusCode==HttpStatusCode.Forbidden || (int)res.StatusCode==429)throw new Exception("GitHub 请求受限，请稍后再试");
                res.EnsureSuccessStatusCode();
                return res.Content.ReadAsByteArrayAsync().GetAwaiter().GetResult();
            }
        }
    }
    static Engine(){ServicePointManager.SecurityProtocol=SecurityProtocolType.Tls12;http.MaxResponseContentBufferSize=Limit;}
    public class EntryCommit { public Tree commit{get;set;} }
    public class Tree {public string sha{get;set;}public bool truncated{get;set;}public Entry[] tree{get;set;}}
    public class Entry {public string path{get;set;}}
    internal static string BranchCommit(string branch){
        var commit=new JavaScriptSerializer{MaxJsonLength=16777216}.Deserialize<EntryCommit>(Encoding.UTF8.GetString(Download("https://api.github.com/repos/jiaqiaogh/BigFace/branches/"+branch))).commit.sha;
        if(!Regex.IsMatch(commit,"^[0-9a-f]{40}$"))throw new Exception("提交号无效");
        return commit;
    }
    internal void Scan(){
        Connected=false;
        try{
            var commit=BranchCommit("AddOns");
            var raw=Download("https://api.github.com/repos/jiaqiaogh/BigFace/git/trees/"+commit+"?recursive=1");
            var tree=new JavaScriptSerializer{MaxJsonLength=16777216}.Deserialize<Tree>(Encoding.UTF8.GetString(raw));
            if(tree.truncated||tree.tree==null||!Regex.IsMatch(tree.sha,"^[0-9a-f]{40}$"))throw new Exception("GitHub 插件清单不完整");
            if(revision!=tree.sha){
                var addons=tree.tree.Any(t=>!t.path.StartsWith("Updater/",StringComparison.OrdinalIgnoreCase)&&Regex.IsMatch(t.path,@"\.(toc|zip)$",RegexOptions.IgnoreCase));
                var next=addons?ReadRelease(Download("https://codeload.github.com/jiaqiaogh/BigFace/zip/"+commit)):new List<Item>();
                Items=next;revision=tree.sha;
            }
            CompareLocal();Connected=true;
        }catch{Items.Clear();revision=null;throw;}
    }
    internal string Summary(){
        if(Items.Count==0)return "GitHub 已连接，AddOns 分支暂无插件";
        if(Folder==null)return "请选择游戏目录，已找到 "+Items.Count+" 个插件";
        return "共 "+Items.Count+" 个插件，"+Items.Count(x=>x.status=="available")+" 个可更新";
    }
    static string Validate(string rel){
        if(string.IsNullOrWhiteSpace(rel)||rel.Length>230||rel.Contains("\\"))throw new Exception("插件路径无效");
        foreach(var p in rel.Split('/')){
            if(p.Length==0||p.Trim()!=p||p.EndsWith(".")||p.IndexOfAny(Path.GetInvalidFileNameChars())>=0||
               Regex.IsMatch(p,@"^(CON|PRN|AUX|NUL|COM[0-9]|LPT[0-9])($|\.)",RegexOptions.IgnoreCase))throw new Exception("不支持的插件路径："+rel);
        }
        return rel;
    }
    static string VersionOf(byte[] body,string field){
        var m=Regex.Match(Encoding.UTF8.GetString(body).TrimStart('\uFEFF'),@"(?im)^##[ \t]*"+field+@":[ \t]*([^\r\n]*)");
        return m.Groups[1].Value.Trim();
    }
    internal static string AddonVersion(byte[] toc){
        string ignored;
        return AddonVersion(toc,out ignored);
    }
    internal static string AddonVersion(byte[] toc,out string displayName){
        var title=Regex.Replace(VersionOf(toc,"Title"),@"(?i)\|(?:c[0-9a-f]{8}|r)","").Trim();
        // Ignore the optional character-selection command hint after the version.
        title=Regex.Replace(title,@"\s*[(（]\s*(?:命令行\s*[:：]\s*)?/[^()（）]*[)）]$","");
        var match=Regex.Match(title,@"\[([^\[\]]+)\]$");
        displayName=match.Success?title.Substring(0,match.Index).Trim():title.Trim();
        var value=match.Groups[1].Value.Trim();
        return value.Length==0?"未标注":value;
    }
    static bool SplitVersion(string value,out string original,out DateTime date){
        int split=value.LastIndexOf('-');
        original=split<0?value:value.Substring(0,split).Trim();
        date=DateTime.MinValue;
        return split<0||DateTime.TryParseExact(value.Substring(split+1).Trim(),"yyyy.MM.dd",
            System.Globalization.CultureInfo.InvariantCulture,System.Globalization.DateTimeStyles.None,out date);
    }
    internal static bool LocalNewer(string local,string remote){
        string a,b;DateTime x,y;
        if(!SplitVersion(local,out a,out x)||!SplitVersion(remote,out b,out y))return false;
        if(CI.Equals(a,b))return x>y;
        Version va,vb;
        if(!Version.TryParse(a.TrimStart('v','V'),out va)||!Version.TryParse(b.TrimStart('v','V'),out vb))return false;
        return va==vb?x>y:va>vb;
    }
    byte[] Read(ZipArchiveEntry e,bool compressed){
        if(e.Length>64*1024*1024||(!compressed && (total+=checked((int)e.Length))>Limit))throw new Exception("插件包过大");
        using(var s=e.Open())using(var buffer=new MemoryStream()){
            var chunk=new byte[32768];int n;
            while((n=s.Read(chunk,0,chunk.Length))>0){if(buffer.Length+n>e.Length)throw new InvalidDataException();buffer.Write(chunk,0,n);}
            if(buffer.Length!=e.Length)throw new InvalidDataException();
            return buffer.ToArray();
        }
    }
    internal List<Item> ReadRelease(byte[] zip){
        total=0;var result=new List<Item>();
        Parse(zip,true,result);
        if(result.GroupBy(i=>i.name,CI).Any(g=>g.Count()>1))throw new Exception("发现同名插件，请检查仓库");
        return result.OrderBy(i=>i.name,CI).ToList();
    }
    void Parse(byte[] zip,bool outer,List<Item> result){
      using(var z=new ZipArchive(new MemoryStream(zip),ZipArchiveMode.Read)){
        var entries=new Dictionary<string,ZipArchiveEntry>(CI);
        foreach(var entry in z.Entries){
            var path=entry.FullName;
            if(path.EndsWith("/"))continue;
            if(outer)path=path.Substring(path.IndexOf('/')+1);
            if(path.StartsWith("Updater/",StringComparison.OrdinalIgnoreCase)||path.StartsWith(".github/")||path.StartsWith("__MACOSX/"))continue;
            if(path.StartsWith("Interface/AddOns/",StringComparison.OrdinalIgnoreCase))path=path.Substring(17);
            else if(path.StartsWith("AddOns/",StringComparison.OrdinalIgnoreCase))path=path.Substring(7);
            if(outer&&path.EndsWith(".zip",StringComparison.OrdinalIgnoreCase)&&!path.Contains("/")){
                Parse(Read(entry,true),false,result);continue;
            }
            if(entries.ContainsKey(path))throw new Exception("重复文件："+path);
            entries.Add(path,entry);
        }
        foreach(var pair in entries.Where(t=>t.Key.EndsWith(".toc",StringComparison.OrdinalIgnoreCase))){
            var name=Validate(Path.GetFileNameWithoutExtension(pair.Key));
            var prefix=pair.Key.Substring(0,pair.Key.LastIndexOf('/')+1);
            if(outer&&!CI.Equals(prefix,name+"/"))continue;
            if(!outer&&prefix!=""&&!CI.Equals(prefix.TrimEnd('/').Split('/').Last(),name)&&prefix.Count(c=>c=='/')>1)continue;
            var item=new Item{name=name};
            foreach(var kv in entries.Where(t=>t.Key.StartsWith(prefix,StringComparison.OrdinalIgnoreCase))){
                var path=Validate(kv.Key.Substring(prefix.Length));
                if(Regex.IsMatch(path,@"(^|/)(\.git|\.github)/",RegexOptions.IgnoreCase))continue;
                if(!Regex.IsMatch(path,@"\.(toc|lua|xml|blp|tga|jpg|jpeg|png|gif|ttf|otf|wav|ogg|mp3|txt|md|csv|dat|ini|json|bmp|dds|html|css|pdf|bak|old)$",RegexOptions.IgnoreCase)
                    &&!Regex.IsMatch(Path.GetFileName(path),@"^(license|readme|changelog|copying|\.gitignore|\.gitattributes)$",RegexOptions.IgnoreCase))
                    throw new Exception("插件包含不支持的文件："+path);
                item.files.Add(path,Read(kv.Value,false));
            }
            var toc=item.files[name+".toc"];
            var api=VersionOf(toc,"Interface");
            if(api!=""&&api!="11200"&&api!="11201")continue;
            string title;
            item.remote=AddonVersion(toc,out title);
            item.displayName=title.Length==0?item.name:title;
            item.notes=VersionOf(toc,"Notes-zhCN");
            if(item.notes=="")item.notes=VersionOf(toc,"Notes");
            result.Add(item);
        }
      }
    }
    static void Plain(string path){
        if((File.GetAttributes(path)&FileAttributes.ReparsePoint)!=0)throw new IOException("不能写入链接目录："+path);
    }
    static IEnumerable<string> LocalFiles(string directory){
        foreach(var path in Directory.EnumerateFileSystemEntries(directory)){
            Plain(path);
            if(Directory.Exists(path)){
                foreach(var file in LocalFiles(path))yield return file;
            }else yield return path;
        }
    }
    static string CheckLocal(Item item,string dest,out string version){
        version="未安装";
        if(!Directory.Exists(dest))return "missing";
        Plain(dest);
        string toc=Path.Combine(dest,item.name+".toc");
        if(!File.Exists(toc))return "conflict";
        Plain(toc);version=AddonVersion(File.ReadAllBytes(toc));
        bool same=true;
        using(var hash=SHA256.Create()){
          var fingerprint=new StringBuilder();
          foreach(var f in item.files.OrderBy(k=>k.Key,CI)){
            var file=dest;
            foreach(var part in f.Key.Split('/')){
                file=Path.Combine(file,part);
                if(Directory.Exists(file)||File.Exists(file))Plain(file);
            }
            if(!File.Exists(file)){same=false;fingerprint.Append("-");continue;}
            using(var stream=File.OpenRead(file)){
                var local=hash.ComputeHash(stream);
                fingerprint.Append(Convert.ToBase64String(local));
                if(!local.SequenceEqual(hash.ComputeHash(f.Value)))same=false;
            }
          }
          // Include local-only paths and their contents in the pre-install change check.
          foreach(var file in LocalFiles(dest).OrderBy(path=>path,CI)){
              var relative=file.Substring(dest.Length+1).Replace(Path.DirectorySeparatorChar,'/');
              if(item.files.ContainsKey(relative))continue;
              same=false;
              fingerprint.Append('|').Append(relative.Length).Append(':').Append(relative);
              using(var stream=File.OpenRead(file))
                  fingerprint.Append(Convert.ToBase64String(hash.ComputeHash(stream)));
          }
          item.original=fingerprint.ToString();
        }
        if(same)return "latest";
        if(LocalNewer(version,item.remote))return "newer";
        return "available";
    }
    internal void CompareLocal(){
        foreach(var i in Items){
            if(Folder==null){i.status="unset";i.local="—";continue;}
            string v;i.status=CheckLocal(i,Path.Combine(Folder,i.name),out v);i.local=v;
        }
        Items=Items.OrderBy(x=>x.status=="available"?0:x.status=="missing"?1:2).ThenBy(x=>x.name,CI).ToList();
    }
    internal int Install(int index,Action<int,int> notify){
      if(!Connected||Folder==null||index>=Items.Count)throw new Exception("请先选择游戏目录并检查更新");
      Installing=true;
      try{
        Directory.CreateDirectory(Folder);
        Plain(Folder);Plain(Directory.GetParent(Folder).FullName);
        int completed=0;
        for(int j=0;j<Items.Count;j++){
            var item=Items[j];
            if(index==-1?item.status!="available":(j!=index||(item.status!="available"&&item.status!="missing")))continue;
            string dest=Path.Combine(Folder,item.name),version;
            var before=item.original;
            if(CheckLocal(item,dest,out version)!=item.status||before!=item.original)throw new IOException(item.name+" 已变动，请重新检查");
            string id=Guid.NewGuid().ToString("N");
            string stage=Path.Combine(Folder,".BigFace-"+id);
            string backup=Path.Combine(Directory.GetParent(Folder).FullName,"BigFaceBackups",DateTime.Now.ToString("yyyyMMdd-HHmmss")+"-"+id,item.name);
            try{
                Directory.CreateDirectory(stage);
                notify(j,0);int done=0;
                foreach(var file in item.files){
                    var target=Path.Combine(stage,file.Key);
                    Directory.CreateDirectory(Path.GetDirectoryName(target));
                    File.WriteAllBytes(target,file.Value);
                    done++;if(done==item.files.Count||done*90/item.files.Count!=(done-1)*90/item.files.Count)notify(j,done*90/item.files.Count);
                }
                if(CheckLocal(item,stage,out version)!="latest")throw new IOException("写入校验失败");
                bool old=item.status=="available";
                if(old){
                    var root=Directory.GetParent(backup).Parent.FullName;
                    Directory.CreateDirectory(root);Plain(root);
                    Directory.CreateDirectory(Path.GetDirectoryName(backup));
                    Directory.Move(dest,backup);
                }
                try{Directory.Move(stage,dest);}
                catch{if(old&&!Directory.Exists(dest))Directory.Move(backup,dest);throw;}
                item.local=item.remote;item.status="latest";completed++;notify(j,100);
            }finally{if(Directory.Exists(stage))Directory.Delete(stage,true);}
        }
        return completed;
      }finally{Installing=false;}
    }
}

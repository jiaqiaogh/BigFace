using System;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Text;
using System.Collections.Generic;

static class Tests {
    internal static string Log=Path.Combine(Path.GetTempPath(),"BigFace-check.txt");
    static byte[] Pack(params object[] pairs){
        using(var mem=new MemoryStream()){
            using(var zip=new ZipArchive(mem,ZipArchiveMode.Create,true)){
                for(int i=0;i<pairs.Length;i+=2){
                    var bytes=pairs[i+1] as byte[]??Encoding.UTF8.GetBytes((string)pairs[i+1]);
                    using(var s=zip.CreateEntry((string)pairs[i]).Open())s.Write(bytes,0,bytes.Length);
                }
            }
            return mem.ToArray();
        }
    }
    static void Assert(bool valid,string name){if(!valid)throw new Exception(name);}
    static void TestUpgrade(string temp){
        string target=Path.Combine(temp,"测试 插件更新器.EXE");
        string source=Path.Combine(temp,"新版.exe");
        string settings=Path.Combine(temp,"game.txt");
        File.WriteAllText(settings,"D:\\魔兽世界");
        File.Copy(System.Reflection.Assembly.GetExecutingAssembly().Location,source);
        File.WriteAllText(target,"previous");
        var sha=SelfUpdate.Hash(source);
        var manifest=new System.Web.Script.Serialization.JavaScriptSerializer().Serialize(
            new{version="2026.12.20.10",sha256=sha,bytes=new FileInfo(source).Length});
        var release=SelfUpdate.Parse(manifest,"2026.12.20.09");
        Assert(release!=null && SelfUpdate.Parse(manifest,"2026.12.20.10")==null &&
               SelfUpdate.Parse(manifest,"2026.12.21.01")==null,"numeric version order");
        SelfUpdate.Verify(source,release);
        string pinnedJson=manifest.Replace("2026.12.20.10","9999.12.31.01");
        var next=SelfUpdate.Parse(pinnedJson,App.version);
        string commit=new string('a',40),stage=source+".download";
        foreach(bool recover in new[]{true,false}){
            int tries=0;
            bool failed=false;
            try{
                SelfUpdate.DownloadVerified(commit,next,stage,url=>{
                    Assert(url.Contains(commit),"immutable download");
                    if(url.EndsWith("/updater.json"))return System.Threading.Tasks.Task.FromResult(Encoding.UTF8.GetBytes(pinnedJson));
                    tries++;
                    Assert((tries==3)==url.Contains("api.github.com"),"fallback route");
                    return System.Threading.Tasks.Task.FromResult(tries==1?new byte[2]:
                        tries==3&&recover?File.ReadAllBytes(source):new byte[next.bytes]);
                }).GetAwaiter().GetResult();
            }catch(InvalidDataException){failed=true;}
            Assert(tries==3&&failed!=recover&&File.ReadAllText(target)=="previous","bounded retries preserve target");
            Assert(recover?SelfUpdate.Hash(stage)==sha:!File.Exists(stage),"verified file or cleanup");
            File.Delete(stage);
        }
        bool rejected=false;
        release.sha256=new string('0',64);
        try{SelfUpdate.Verify(source,release);}catch(InvalidDataException){rejected=true;}
        Assert(rejected&&File.ReadAllText(target)=="previous","reject corrupt candidate");
        rejected=false;
        try{SelfUpdate.Replace(source,target,sha,()=>false);}catch(IOException){rejected=true;}
        Assert(rejected&&File.ReadAllText(target)=="previous","restore previous binary");
        SelfUpdate.Replace(source,target,sha,()=>{
            using(var process=System.Diagnostics.Process.Start(new System.Diagnostics.ProcessStartInfo(target,"--version-probe"){UseShellExecute=false}))
                return process.WaitForExit(15000)&&process.ExitCode==0;
        });
        Assert(SelfUpdate.Hash(target)==sha&&File.ReadAllText(settings)=="D:\\魔兽世界","restart and retain settings");
        File.Delete(target);File.Delete(source);
    }
    internal static void Run(){
        var temp=Path.Combine(Path.GetTempPath(),"BigFace-"+Guid.NewGuid().ToString("N"));
        string folder=Path.Combine(temp,"Interface","AddOns");
        Directory.CreateDirectory(folder);
        try{
            TestUpgrade(temp);
            foreach(int width in new[]{760,980,1160}){
                int height=(int)Math.Round(width*992.0/1586);
                using(var region=BookOutline.Create(new System.Drawing.Size(width,height))){
                    Assert(!region.IsVisible(0,0)&&!region.IsVisible(width-1,0)&&
                        !region.IsVisible(0,height-1)&&!region.IsVisible(width-1,height-1),"book corners");
                    Assert(region.IsVisible(width/2,height-6)&&region.IsVisible(width-20,height/2)
                        &&region.IsVisible(width/2,5)&&region.IsVisible(8,height/2),"book edges");
                }
            }
            var e=new Engine{Folder=Engine.Resolve(temp),Connected=true};
            Assert(e.Folder==folder,"folder");
            var body="## Interface: 11200\r\n## Title: |CFFFF0000插件支持库:|RACE[2.0-2026.12.21]|r\r\n## Version: 9.9\r\nfile.lua";
            Assert(Engine.AddonVersion(Encoding.UTF8.GetBytes("## Title: Ace2.0\n## Version: 2.0"))=="未标注","ignore legacy version");
            Assert(Engine.LocalNewer("2.0-2026.12.22","2.0-2026.12.21")&&
                !Engine.LocalNewer("2.0-2026.12.20","2.0-2026.12.21")&&
                Engine.LocalNewer("2.10-2026.01.01","2.9-2026.12.21"),"base and date order");
            var source=Pack("repo/AddOns/Test/Test.toc",body,"repo/AddOns/Test/file.lua","good","repo/Extra.zip",Pack("Extra.toc",body,"file.lua","extra"),"repo/Updater/ignored.toc",body);
            e.Items=e.ReadRelease(source);e.CompareLocal();
            Assert(e.Items.Count==2&&e.Items.All(i=>i.status=="missing"&&i.remote=="2.0-2026.12.21"),"parse");
            Action<int,int> p=(i,n)=>{};
            Assert(e.Install(-1,p)==0,"no unsolicited install");
            Assert(e.Install(1,p)==1,"single");
            string lua=Path.Combine(folder,"Test","file.lua");
            var localToc=Path.Combine(folder,"Test","Test.toc");
            File.WriteAllText(localToc,body.Replace("2026.12.21","2026.12.22"));
            e.CompareLocal();
            Assert(e.Items.Any(i=>i.local=="2.0-2026.12.22"&&i.status=="newer"),"protect newer local date");
            File.WriteAllText(localToc,body);
            File.WriteAllText(lua,"old");
            e.CompareLocal();
            Assert(e.Items[0].status=="available","same version change");
            Assert(e.Install(-1,p)==1,"batch");
            Assert(File.ReadAllText(lua)=="good","installed");
            Assert(File.ReadAllText(Directory.GetFiles(Path.Combine(temp,"Interface","BigFaceBackups"),"file.lua",SearchOption.AllDirectories).Single())=="old","backup");
            e.CompareLocal();Assert(!e.Items.Any(i=>i.status=="available"),"stable");
            bool rejected=false;
            try{e.ReadRelease(Pack("repo/Main/Main.toc",body,"repo/Main/../escape.lua","bad"));}catch{rejected=true;}
            Assert(rejected,"traversal");
            Assert(File.Exists(Path.Combine(App.files,"paper.png")),"assets");
            File.WriteAllText(Log,"PASS: version ordering, SHA256 rejection, replacement, process probe, rollback, settings, book corners and edges, folder, zip, directory, install, batch, content check, backup, stable rescan, path rejection, assets");
        }finally{Directory.Delete(temp,true);}
    }
}

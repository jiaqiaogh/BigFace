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
    internal static void Run(){
        var temp=Path.Combine(Path.GetTempPath(),"BigFace-"+Guid.NewGuid().ToString("N"));
        string folder=Path.Combine(temp,"Interface","AddOns");
        Directory.CreateDirectory(folder);
        try{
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
            var body="## Interface: 11200\r\n## Version: 2.0\r\nfile.lua";
            var source=Pack("repo/AddOns/Test/Test.toc",body,"repo/AddOns/Test/file.lua","good","repo/Extra.zip",Pack("Extra.toc",body,"file.lua","extra"),"repo/Updater/ignored.toc",body);
            e.Items=e.ReadRelease(source);e.CompareLocal();
            Assert(e.Items.Count==2&&e.Items.All(i=>i.status=="missing"),"parse");
            Action<int,int> p=(i,n)=>{};
            Assert(e.Install(-1,p)==0,"no unsolicited install");
            Assert(e.Install(1,p)==1,"single");
            string lua=Path.Combine(folder,"Test","file.lua");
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
            File.WriteAllText(Log,"PASS: book corners and edges, folder, zip, directory, install, batch, content check, backup, stable rescan, path rejection, assets");
        }finally{Directory.Delete(temp,true);}
    }
}

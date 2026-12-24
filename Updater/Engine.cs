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
    internal string sourceRevision;
    internal List<Engine.Change> plan;
    internal Dictionary<string,string> hashes;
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
            req.Headers.CacheControl=new System.Net.Http.Headers.CacheControlHeaderValue{NoCache=true,NoStore=true};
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
        var commit=new JavaScriptSerializer{MaxJsonLength=16777216}.Deserialize<EntryCommit>(Encoding.UTF8.GetString(Download("https://api.github.com/repos/jiaqiaogh/BigFace/branches/"+branch+"?t="+Guid.NewGuid().ToString("N")))).commit.sha;
        if(!Regex.IsMatch(commit,"^[0-9a-f]{40}$"))throw new Exception("提交号无效");
        return commit;
    }
    public class AddonIndex { public string revision{get;set;} public IndexEntry[] addons{get;set;} }
    public class IndexEntry { public string name{get;set;} public string version{get;set;} public string displayName{get;set;} public string notes{get;set;} public Dictionary<string,string> files{get;set;} }
    internal static AddonIndex ParseIndex(byte[] raw){
        var index=Json().Deserialize<AddonIndex>(Encoding.UTF8.GetString(raw).TrimStart('\uFEFF'));
        if(index==null||index.addons==null||!Regex.IsMatch(index.revision??"","^[0-9a-f]{40}$"))
            throw new InvalidDataException("插件索引无效");
        return index;
    }
    internal void Scan(){
        Connected=false;
        try{
            var head=BranchCommit("AddOns");
            var index=ParseIndex(Download("https://raw.githubusercontent.com/jiaqiaogh/BigFace/"+head+"/addons.json"));
            if(revision!=index.revision){
                var next=index.addons.Any(x=>x.files==null)
                    ?ReadRelease(Download("https://codeload.github.com/jiaqiaogh/BigFace/zip/"+index.revision))
                    :ReadIndex(index);
                Items=next;revision=index.revision;
            }
            CompareLocal();Connected=true;
        }catch{throw;}
    }
    internal List<Item> ReadIndex(AddonIndex index){
        var result=new List<Item>();
        foreach(var entry in index.addons){
            var name=Validate(entry.name);
            if(name.Contains("/")||entry.files==null)throw new InvalidDataException("插件索引无效");
            var hashes=new Dictionary<string,string>(CI);
            foreach(var pair in entry.files){
                Validate(pair.Key);
                if(Convert.FromBase64String(pair.Value).Length!=32)throw new InvalidDataException("文件哈希无效");
                hashes.Add(pair.Key,pair.Value);
            }
            if(!hashes.ContainsKey(name+".toc"))throw new InvalidDataException("插件 TOC 缺失");
            result.Add(new Item{name=name,remote=entry.version,displayName=String.IsNullOrEmpty(entry.displayName)?name:entry.displayName,notes=entry.notes,hashes=hashes,sourceRevision=index.revision});
        }
        if(result.GroupBy(i=>i.name,CI).Any(g=>g.Count()>1))throw new InvalidDataException("发现同名插件");
        return result;
    }
    internal Func<string,byte[]> FetchFile=Download;
    byte[] RemoteFile(Item item,Change change){
        if(item.sourceRevision==null)return item.files[change.path];
        var path=String.Join("/",(item.name+"/"+change.path).Split('/').Select(Uri.EscapeDataString));
        var bytes=FetchFile("https://raw.githubusercontent.com/jiaqiaogh/BigFace/"+item.sourceRevision+"/"+path);
        if(Digest(bytes)!=change.next)throw new InvalidDataException("下载文件校验失败 "+change.path);
        return bytes;
    }
    internal string Summary(){
        if(Items.Count==0)return "GitHub 已连接，AddOns 分支暂无插件";
        if(Folder==null)return "请选择游戏目录，已找到 "+Items.Count+" 个插件";
        return "共 "+Items.Count+" 个插件，"+Items.Count(x=>x.status=="available")+" 个可更新，"+Items.Count(x=>x.status=="missing")+" 个未安装";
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
            if(path.EndsWith("/")||IsDocs(path))continue;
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
    static bool IsDocs(string path){return Regex.IsMatch(path,@"(^|/)Docs/",RegexOptions.IgnoreCase);}
    internal class Change {
        internal string path,old,next;
        internal bool conflict;
    }
    internal Func<string,string,bool?> ResolveConflict;
    static void Retry(string path,Action action){
        for(int n=0;;n++){
            try{action();return;}
            catch(Exception e) when(e is IOException||e is UnauthorizedAccessException){
                if(n==3)throw new IOException("无法操作文件 "+path+"\n"+e.Message,e);
                System.Threading.Thread.Sleep(180*(n+1));
            }
        }
    }
    static string Digest(byte[] bytes){
        using(var sha=SHA256.Create())return Convert.ToBase64String(sha.ComputeHash(bytes));
    }
    static string FileHash(string path){
        string result=null;
        Retry(path,()=>{
            Plain(path);
            using(var f=new FileStream(path,FileMode.Open,FileAccess.Read,FileShare.ReadWrite|FileShare.Delete))
            using(var sha=SHA256.Create())result=Convert.ToBase64String(sha.ComputeHash(f));
        });
        return result;
    }
    static string SafePath(string root,string relative){
        Plain(root);
        foreach(var part in Validate(relative).Split('/')){
            root=Path.Combine(root,part);
            if(File.Exists(root)||Directory.Exists(root))Plain(root);
        }
        return root;
    }
    static string StatePath(string dest){
        return SafePath(Directory.GetParent(dest).Parent.FullName,"BigFaceState/"+Path.GetFileName(dest)+".json");
    }
    static JavaScriptSerializer Json(){return new JavaScriptSerializer{MaxJsonLength=16777216};}
    static Dictionary<string,string> LoadState(string path){
        if(!File.Exists(path))return new Dictionary<string,string>(CI);
        var data=Json().Deserialize<Dictionary<string,string>>(File.ReadAllText(path));
        foreach(var pair in data){
            Validate(pair.Key);
            if(Convert.FromBase64String(pair.Value).Length!=32)throw new InvalidDataException("文件清单无效 "+path);
        }
        return new Dictionary<string,string>(data,CI);
    }
    static void SaveState(string path,Dictionary<string,string> hashes){
        Directory.CreateDirectory(Path.GetDirectoryName(path));
        string temp=path+"."+Guid.NewGuid().ToString("N")+".tmp";
        try{
            File.WriteAllText(temp,Json().Serialize(hashes));
            Retry(path,()=>{if(File.Exists(path))File.Replace(temp,path,null);else File.Move(temp,path);});
        }finally{if(File.Exists(temp))File.Delete(temp);}
    }
    static IEnumerable<string> LocalFiles(string dir){
        Plain(dir);
        foreach(var sub in Directory.EnumerateDirectories(dir))
            foreach(var f in LocalFiles(sub))yield return f;
        foreach(var f in Directory.EnumerateFiles(dir)){Plain(f);yield return f;}
    }
    static IEnumerable<string> LocalDirectories(string dir){
        Plain(dir);
        foreach(var sub in Directory.EnumerateDirectories(dir)){
            Plain(sub);
            yield return sub;
            foreach(var child in LocalDirectories(sub))yield return child;
        }
    }
    static string CheckLocal(Item item,string dest,out string version,bool initialize=false){
        item.plan=new List<Change>();
        item.original=null;
        if(item.sourceRevision==null)item.hashes=item.files.ToDictionary(k=>k.Key,k=>Digest(k.Value),CI);
        version="未安装";
        bool exists=Directory.Exists(dest);
        if(exists){
            Plain(dest);
            string toc=SafePath(dest,item.name+".toc");
            if(File.Exists(toc)){
            byte[] bytes=null;
            Retry(toc,()=>{using(var f=new FileStream(toc,FileMode.Open,FileAccess.Read,FileShare.ReadWrite|FileShare.Delete))
                using(var m=new MemoryStream()){f.CopyTo(m);bytes=m.ToArray();}});
            version=AddonVersion(bytes);
            }
        }
        var state=StatePath(dest);
        var baseline=exists?LoadState(state):new Dictionary<string,string>(CI);
        var paths=new HashSet<string>(item.hashes.Keys,CI);
        if(exists){
            paths.UnionWith(baseline.Keys);
            foreach(var f in LocalFiles(dest))paths.Add(f.Substring(dest.Length+1).Replace(Path.DirectorySeparatorChar,'/'));
        }
        var stamp=new StringBuilder();
        foreach(var rel in paths.OrderBy(k=>k,CI)){
            string prior,next,local=null;
            baseline.TryGetValue(rel,out prior);
            item.hashes.TryGetValue(rel,out next);
            if(exists){
                var path=SafePath(dest,rel);
                if(File.Exists(path))local=FileHash(path);
            }
            stamp.Append(rel.Length).Append(':').Append(rel).Append('|').Append(local).Append('|').Append(prior).Append(';');
            if(local==next)continue;
            item.plan.Add(new Change{path=rel,old=local,next=next,conflict=false});
        }
        bool empty=false;
        if(exists)foreach(var dir in LocalDirectories(dest).OrderBy(x=>x,CI)){
            stamp.Append("dir:").Append(dir).Append(';');
            if(!Directory.EnumerateFileSystemEntries(dir).Any())empty=true;
        }
        item.original=Digest(Encoding.UTF8.GetBytes(stamp.ToString()));
        if(!exists)return "missing";
        if(item.plan.Any(c=>c.conflict))return "review";
        if(item.plan.Count>0||empty)return "available";
        if(initialize&&!File.Exists(state)){
            SaveState(state,item.hashes);
            return CheckLocal(item,dest,out version);
        }
        return "latest";
    }
    internal void CompareLocal(){
        foreach(var i in Items){
            if(Folder==null){i.status="unset";i.local="—";continue;}
            Plain(Directory.GetParent(Folder).FullName);
            if(Directory.Exists(Folder))Plain(Folder);
            string v;i.status=CheckLocal(i,Path.Combine(Folder,i.name),out v,true);i.local=v;
        }
        SortItems();
    }
    internal void SortItems(){
        Items=Items.OrderBy(x=>x.status=="available"?0:x.status=="missing"?1:x.status=="review"?2:3).ThenBy(x=>x.name,CI).ToList();
    }
    static void Put(string path,byte[] bytes,bool replace){
        var parent=Path.GetDirectoryName(path);
        Directory.CreateDirectory(parent);
        string tmp=Path.Combine(parent,".bf-"+Guid.NewGuid().ToString("N"));
        try{
            File.WriteAllBytes(tmp,bytes);
            if(FileHash(tmp)!=Digest(bytes))throw new IOException("写入校验失败 "+path);
            Retry(path,()=>{if(replace)File.Replace(tmp,path,null);else File.Move(tmp,path);});
        }finally{if(File.Exists(tmp))File.Delete(tmp);}
    }
    internal int Install(int index,Action<int,int> notify){
      if(!Connected||Folder==null||index>=Items.Count)throw new Exception("请先选择游戏目录并检查更新");
      Installing=true;
      try{
        var parent=Directory.GetParent(Folder).FullName;
        Plain(parent);Directory.CreateDirectory(Folder);Plain(Folder);
        int completed=0;
        for(int j=0;j<Items.Count;j++){
            var item=Items[j];
            if(index==-2?item.status!="missing":index==-1?item.status!="available":(j!=index||(item.status!="available"&&item.status!="missing"&&item.status!="review")))continue;
            string dest=Path.Combine(Folder,item.name),version;
            var before=item.original;
            if(CheckLocal(item,dest,out version)!=item.status||before!=item.original){
                item.original=before;
                throw new IOException(item.name+" 已变动，请重新检查");
            }
            var work=new List<Change>();
            foreach(var change in item.plan){
                if(change.conflict){
                    bool? useRemote=ResolveConflict==null?null:ResolveConflict(Path.Combine(dest,change.path),change.next==null?"删除本地文件":change.old==null?"恢复仓库文件":"覆盖本地文件");
                    if(!useRemote.HasValue)return completed;
                    if(!useRemote.Value)continue;
                }
                work.Add(change);
            }
            string backup=SafePath(parent,"BigFaceBackups/"+DateTime.Now.ToString("yyyyMMdd-HHmmss")+"-"+Guid.NewGuid().ToString("N")+"/"+item.name);
            bool fresh=!Directory.Exists(dest);
            Directory.CreateDirectory(dest);Plain(dest);
            var done=new Stack<Change>();
            notify(j,0);
            try{
                foreach(var c in work){
                    var file=SafePath(dest,c.path);
                    if((File.Exists(file)?FileHash(file):null)!=c.old)throw new IOException("文件已变动，请重新检查 "+file);
                    if(c.old!=null){
                        string copy=Path.Combine(backup,c.path);
                        Directory.CreateDirectory(Path.GetDirectoryName(copy));
                        Retry(file,()=>File.Copy(file,copy,true));
                        if(FileHash(copy)!=c.old)throw new IOException("备份校验失败 "+file);
                    }
                    if(c.next==null)Retry(file,()=>File.Delete(file));
                    else Put(file,RemoteFile(item,c),c.old!=null);
                    done.Push(c);
                    if(c.next!=null&&FileHash(file)!=c.next)throw new IOException("更新校验失败 "+file);
                    notify(j,done.Count*95/work.Count);
                }
                SaveState(StatePath(dest),item.hashes);
            }catch(Exception failure){
                var failed=new List<string>();
                foreach(var c in done){
                    try{
                        var file=SafePath(dest,c.path);
                        if((File.Exists(file)?FileHash(file):null)!=c.next)throw new IOException(file);
                        if(c.old==null)File.Delete(file);
                        else Put(file,File.ReadAllBytes(Path.Combine(backup,c.path)),c.next!=null);
                    }catch{failed.Add(c.path);}
                }
                if(fresh&&failed.Count==0)try{RemoveEmpty(dest);}catch(IOException){}
                if(failed.Count>0)throw new IOException(failure.Message+"\n未能回滚 "+string.Join(", ",failed)+"\n备份 "+backup);
                throw;
            }
            foreach(var c in work.Where(k=>k.next==null)){
                var dir=Path.GetDirectoryName(Path.Combine(dest,c.path));
                while(!CI.Equals(dir,dest)){
                    try{Directory.Delete(dir,false);}catch(IOException){break;}catch(UnauthorizedAccessException){break;}
                    dir=Path.GetDirectoryName(dir);
                }
            }
            foreach(var dir in LocalDirectories(dest).OrderByDescending(x=>x.Length).ToList())
                if(!Directory.EnumerateFileSystemEntries(dir).Any())Directory.Delete(dir,false);
            item.status=CheckLocal(item,dest,out version);item.local=version;
            completed++;notify(j,100);
        }
        return completed;
      }finally{Installing=false;SortItems();}
    }
    static void RemoveEmpty(string dir){
        Plain(dir);
        foreach(var sub in Directory.GetDirectories(dir))RemoveEmpty(sub);
        if(!Directory.EnumerateFileSystemEntries(dir).Any())Directory.Delete(dir,false);
    }
}

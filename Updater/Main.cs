using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Forms;
using System.Web.Script.Serialization;
using Microsoft.Web.WebView2.Core;
using Microsoft.Web.WebView2.WinForms;

static class App {
    internal static readonly string root=Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),"BigFaceUpdater");
    internal static string files;
    internal static string version;
    [DllImport("kernel32",CharSet=CharSet.Unicode)] static extern IntPtr LoadLibrary(string path);
    [DllImport("user32")] static extern bool SetProcessDPIAware();
    [STAThread] static int Main(string[] args) {
        if(args.Length==1&&args[0]=="--version-probe"){
            using(var stream=Assembly.GetExecutingAssembly().GetManifestResourceStream("version.txt"))
                return stream!=null&&stream.Length>0?0:1;
        }
        if(args.Length>0&&args[0]=="--apply")return SelfUpdate.Apply(args);
        bool test=args.Length==1 && args[0]=="--test";
        bool first;
        using(var mutex=new Mutex(true,"Local\\BigFaceUpdater1121"+(test?"Test":""),out first)){
          if(!first)return 1;
          try {
            var asm=Assembly.GetExecutingAssembly();
            using(var reader=new StreamReader(asm.GetManifestResourceStream("version.txt")))version=reader.ReadToEnd().Trim();
            files=Path.Combine(root,version);
            Directory.CreateDirectory(files);
            foreach(var name in asm.GetManifestResourceNames()){
                using(var src=asm.GetManifestResourceStream(name))
                using(var dest=File.Create(Path.Combine(files,name)))src.CopyTo(dest);
            }
            AppDomain.CurrentDomain.AssemblyResolve+=(s,e)=>{
                string name=new AssemblyName(e.Name).Name;
                if(name!="Microsoft.Web.WebView2.Core" && name!="Microsoft.Web.WebView2.WinForms")return null;
                return Assembly.LoadFrom(Path.Combine(files,name+".dll"));
            };
            if(LoadLibrary(Path.Combine(files,"WebView2Loader.dll"))==IntPtr.Zero)throw new Exception("WebView2Loader 加载失败");
            SetProcessDPIAware();
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            if(test){Tests.Run();return 0;}
            Start();
            GC.KeepAlive(mutex);
            return 0;
          }catch(Exception ex){
            if(test)File.WriteAllText(Tests.Log,ex.ToString());
            else MessageBox.Show(ex.Message,"插件更新器");
            return 1;
          }
        }
    }
    static void Start(){ Application.Run(new Window()); }
}

static class BookOutline {
    // Trace the original 1586 x 992 cover including its asymmetric spine.
    internal static Region Create(Size size){
        using(var path=new GraphicsPath())
        using(var scale=new Matrix()){
            path.StartFigure();
            path.AddBezier(2,40, 5,11, 10,1, 42,1);
            path.AddLine(42,1,1562,1);
            path.AddBezier(1562,1,1578,1,1585,9,1585,25);
            path.AddLine(1585,25,1585,959);
            path.AddBezier(1585,959,1585,978,1576,988,1555,988);
            path.AddLine(1555,988,53,988);
            path.AddBezier(53,988,18,988,2,982,2,960);
            path.CloseFigure();
            scale.Scale(size.Width/1586f,size.Height/992f);
            path.Transform(scale);
            return new Region(path);
        }
    }
}

class Window:Form {
    static readonly string Host="https://bigface.local/index.html?v="+App.version;
    readonly WebView2 view=new WebView2();
    readonly JavaScriptSerializer json=new JavaScriptSerializer();
    readonly Engine engine=new Engine();
    readonly string config=Path.Combine(App.root,"game.txt");
    bool working,checkingSelf,upgrading,initialScan=true;
    SelfUpdate.Release available;
    readonly System.Windows.Forms.Timer updaterTimer=new System.Windows.Forms.Timer{Interval=60000};
    async void CheckSelf(){
        if(checkingSelf||upgrading||IsDisposed||Disposing)return;
        checkingSelf=true;
        try{
            var next=await SelfUpdate.Check();
            if(IsDisposed||Disposing||upgrading)return;
            available=next;
            Send(new{selfVersion=next==null?"":next.version});
        }catch(Exception ex){System.Diagnostics.Trace.WriteLine(ex.Message);}
        finally{checkingSelf=false;}
    }
    async Task Upgrade(){
        if(available==null||working||upgrading)return;
        var next=available;
        upgrading=true;
        try{
            Send(new{busy=true,selfInstalling=true});
            await SelfUpdate.Prepare(next);
        }catch(Exception ex){
            upgrading=false;
            Send(new{busy=false,selfInstalling=false,error=true,message="升级失败："+ex.Message});
            return;
        }
        upgrading=false;
        Close();
    }
    [DllImport("user32")] static extern bool ReleaseCapture();
    [DllImport("user32")] static extern IntPtr SendMessage(IntPtr h,int msg,IntPtr w,IntPtr l);
    bool? ChooseFile(string path,string action){
        if(InvokeRequired)return (bool?)Invoke(new Func<string,string,bool?>(ChooseFile),path,action);
        var choice=MessageBox.Show(this,"无法安全合并此文件，可能是首次升级或双方都已修改。\n"+path+
            "\n\n是：保留本地改动\n否：按仓库版本"+action+"\n取消：跳过整个插件","选择冲突文件的处理方式",
            MessageBoxButtons.YesNoCancel,MessageBoxIcon.Question,MessageBoxDefaultButton.Button1);
        if(choice==DialogResult.Cancel)return null;
        return choice==DialogResult.No;
    }
    public Window(){
        engine.ResolveConflict=ChooseFile;
        Text="插件更新器 "+App.version;StartPosition=FormStartPosition.CenterScreen;
        Icon=System.Drawing.Icon.ExtractAssociatedIcon(Application.ExecutablePath);
        FormBorderStyle=FormBorderStyle.None;MaximizeBox=false;BackColor=Color.FromArgb(235,200,140);
        var bounds=Screen.PrimaryScreen.WorkingArea;
        int width=(int)Math.Min(1160,Math.Min(bounds.Width*.94,(bounds.Height-70)*1.48));
        ClientSize=new Size(width,(int)Math.Round(width*992.0/1586));
        Region=BookOutline.Create(ClientSize);
        ClientSizeChanged+=(s,e)=>{
            if(WindowState==FormWindowState.Normal && ClientSize.Width>0 && ClientSize.Height>0)
                Region=BookOutline.Create(ClientSize);
        };
        view.Dock=DockStyle.Fill;Controls.Add(view);
        FormClosing+=(s,e)=>{if(upgrading){e.Cancel=true;return;}if(working && engine.Installing){e.Cancel=true;Send(new{message="正在写入插件，请稍候再关闭"});}};
        updaterTimer.Tick+=(s,e)=>CheckSelf();
        FormClosed+=(s,e)=>updaterTimer.Dispose();
        Shown+=Init;
    }
    async void Init(object sender,EventArgs args){
      try{
        var env=await CoreWebView2Environment.CreateAsync(null,Path.Combine(App.root,"WebView"));
        await view.EnsureCoreWebView2Async(env);
        var web=view.CoreWebView2;
        web.SetVirtualHostNameToFolderMapping("bigface.local",App.files,CoreWebView2HostResourceAccessKind.Deny);
        web.Settings.AreDefaultContextMenusEnabled=false;web.Settings.AreDevToolsEnabled=false;web.Settings.IsZoomControlEnabled=false;
        web.NewWindowRequested+=(s,e)=>e.Handled=true;
        web.NavigationStarting+=(s,e)=>e.Cancel=e.Uri!=Host;
        web.WebMessageReceived+=(s,e)=>{if(e.Source==Host)Command(e.TryGetWebMessageAsString());};
        engine.Folder=Engine.Resolve(AppDomain.CurrentDomain.BaseDirectory);
        if(engine.Folder!=null&&!Directory.Exists(engine.Folder))engine.Folder=null;
        web.Navigate(Host);
      }catch(Exception ex){MessageBox.Show("启动失败，请确认已安装 Microsoft Edge WebView2 运行时。\n"+ex.Message,Text);Close();}
    }
    void Send(object data){
        if(IsDisposed||Disposing)return;
        if(InvokeRequired){BeginInvoke(new Action(()=>Send(data)));return;}
        view.CoreWebView2.PostWebMessageAsJson(json.Serialize(data));
    }
    string GameExe(){
        if(engine.Folder==null)return null;
        var root=Directory.GetParent(engine.Folder).Parent.FullName;
        var exe=Path.Combine(root,"WoW.exe");
        return File.Exists(exe)?exe:null;
    }
    bool ChooseGame(){
        using(var dlg=new FolderBrowserDialog{Description="选择魔兽世界 1.12.1 游戏根目录",ShowNewFolderButton=false}){
            if(dlg.ShowDialog(this)!=DialogResult.OK)return false;
            var folder=Engine.Resolve(dlg.SelectedPath);
            if(folder==null)throw new Exception("请选择魔兽世界游戏根目录");
            File.WriteAllText(config,folder);engine.Folder=folder;
            return true;
        }
    }
    async void Command(string cmd){
      if(cmd=="min"){WindowState=FormWindowState.Minimized;return;}
      if(cmd=="close"){Close();return;}
      if(cmd=="drag"){ReleaseCapture();SendMessage(Handle,161,(IntPtr)2,IntPtr.Zero);return;}
      if(working||upgrading)return;
      if(cmd=="self-update"){await Upgrade();return;}
      if(cmd=="scan"){
          if(!updaterTimer.Enabled){SelfUpdate.SignalWindow();updaterTimer.Start();}
          if(available!=null)Send(new{selfVersion=available.version});
          CheckSelf();
      }
      working=true;
      try{
        if(cmd=="play"){
            var exe=GameExe();
            if(exe==null)throw new Exception("未找到 WoW.exe");
            System.Diagnostics.Process.Start(new System.Diagnostics.ProcessStartInfo(exe){WorkingDirectory=Path.GetDirectoryName(exe),UseShellExecute=true});
            return;
        }
        if(cmd=="choose"&&!ChooseGame())return;
        if(cmd=="scan"&&initialScan){
            initialScan=false;
            if(engine.Folder==null)ChooseGame();
        }
        if(cmd=="scan"||cmd=="choose"){
            Send(new{busy=true,folder=engine.Folder,message="正在检查 GitHub…"});
            await Task.Run(()=>engine.Scan());
            Send(new{message=engine.Summary()});
        } else if(cmd=="all"||cmd=="install-all"||cmd.StartsWith("one:")){
            int i=cmd=="install-all"?-2:-1;
            if(cmd!="all"&&cmd!="install-all"&&(!int.TryParse(cmd.Substring(4),out i)||i<0))return;
            Send(new{busy=true,message="正在更新插件…"});
            int count=await Task.Run(()=>engine.Install(i,(index,percent)=>Send(new{index,percent})));
            Send(new{message="已完成 "+count+" 项，原插件已按需备份"});
        }
      }catch(Exception ex){Send(new{message=ex.Message,error=true});}
      finally{working=false;Send(new{busy=false,connected=engine.Connected,folder=engine.Folder,canPlay=GameExe()!=null,items=engine.Items});}
    }
}

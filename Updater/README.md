# 插件更新器 2026.12.21.05

Windows x64，.NET Framework 4.8，Microsoft Edge WebView2 Runtime。下载 AddOns-Update 分支根目录的 插件更新器.EXE，放在 WoW.exe 旁或在启动后点击“选择游戏目录”。无需提供 GitHub 密码。启动和“检查更新”会访问 jiaqiaogh/BigFace 的 AddOns 分支。

## 发布插件

推荐 AddOns/插件名/插件名.toc 和同目录资源，也支持分支根目录下的插件目录，或根目录、AddOns/ 下的 ZIP。每个 ZIP 请仅放一个插件，可在 ZIP 根目录直接放同名 .toc，或包含一层插件文件夹。使用 UTF-8，Interface 为 11200、11201 或留空。请提供 ## Version: 1.2.3。只从可信来源发布插件。

## 更新范围

- 本地未安装需单独点击安装。全部更新只更新本地已有且仓库文件内容不同的插件。同版本文件有变化也会提示，能识别的较新本地数字版本跳过。
- 更新会替换整个插件目录。先退出游戏，自定义修改也会随旧目录移到 Interface/BigFaceBackups/日期-编号/，可退出游戏后将旧目录拷回 AddOns 恢复。WTF 不在写入范围。
- 首次发现插件取该提交的完整 ZIP 快照。上限 256 MiB，单文件 64 MiB。未认证请求受 GitHub 限流。仅检查当前分支提供的插件。
- 编译需要 Windows x64、Visual Studio 2022 C# 工具、NuGet 和 PowerShell 7。执行 ./Updater/build.ps1。源码变动会触发 Windows 工作流生成 EXE 及 SHA256.txt。

界面源自 2026.12.20.06，1737cc9e3c14a391b8a318514f3aed600473b701。

## 更新器自身升级

窗口启动及每 60 秒读取 AddOns-Update 分支根目录的 updater.json。发现更高版本后，最小化左侧显示绿色“更新器升级”，悬停查看目标版本。单击后锁定 AddOns-Update 的提交，按该提交重新读取清单并下载 EXE，核对大小和 SHA256。下载或校验失败时最多重试两次，最后一次改用 GitHub API。验证通过后，等待旧程序退出，替换原文件并重启。不改变现有文件名、游戏目录或已保存的配置。插件操作期间暂时禁用此按钮。请放在当前用户有写入权限的文件夹内运行。

工作流在 Windows 自测通过后将清单、校验文件与 EXE 一次提交。版本号采用 YYYY.MM.DD.NN，同日递增。从 2026.12.20.09 或更早版本切换到新分支需手动下载一次。SHA256 用于检查内容一致性，发布信任来源为该 GitHub 仓库。

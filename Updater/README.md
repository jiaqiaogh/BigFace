# 插件更新器 2026.12.20.07

Windows x64，.NET Framework 4.8，Microsoft Edge WebView2 Runtime。下载分支根目录的 插件更新器.EXE，放在 WoW.exe 旁或在启动后点击“选择游戏目录”。无需提供 GitHub 密码。启动和“检查更新”会访问 jiaqiaogh/BigFace 的 AddOns 分支。

## 发布插件

推荐 AddOns/插件名/插件名.toc 和同目录资源，也支持分支根目录下的插件目录，或根目录、AddOns/ 下的 ZIP。每个 ZIP 请仅放一个插件，可在 ZIP 根目录直接放同名 .toc，或包含一层插件文件夹。使用 UTF-8，Interface 为 11200、11201 或留空。请提供 ## Version: 1.2.3。只从可信来源发布插件。

## 更新范围

- 本地未安装需单独点击安装。全部更新只更新本地已有且仓库文件内容不同的插件。同版本文件有变化也会提示，能识别的较新本地数字版本跳过。
- 更新会替换整个插件目录。先退出游戏，自定义修改也会随旧目录移到 Interface/BigFaceBackups/日期-编号/，可退出游戏后将旧目录拷回 AddOns 恢复。WTF 不在写入范围。
- 首次发现插件取该提交的完整 ZIP 快照。上限 256 MiB，单文件 64 MiB。未认证请求受 GitHub 限流。仅检查当前分支提供的插件。
- 编译需要 Windows x64、Visual Studio 2022 C# 工具、NuGet 和 PowerShell 7。执行 ./Updater/build.ps1。源码变动会触发 Windows 工作流生成 EXE 及 SHA256.txt。

界面源自 2026.12.20.06，1737cc9e3c14a391b8a318514f3aed600473b701。

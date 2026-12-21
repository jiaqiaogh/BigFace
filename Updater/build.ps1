$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$version = (Get-Content version.txt -Raw).Trim()
if (!(Select-String -SimpleMatch $version ui/index.html)) { throw 'Version mismatch' }
$pkg='1.0.2903.40'
nuget install Microsoft.Web.WebView2 -Version $pkg -OutputDirectory .packages -NonInteractive -Source https://api.nuget.org/v3/index.json
if ($LASTEXITCODE -ne 0) { throw 'NuGet failed' }
$lib=".packages/Microsoft.Web.WebView2.$pkg"
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products '*' -requires Microsoft.Component.MSBuild -property installationPath
$csc = Join-Path $vs 'MSBuild/Current/Bin/Roslyn/csc.exe'
$libs = @("$lib/lib/net462/Microsoft.Web.WebView2.Core.dll","$lib/lib/net462/Microsoft.Web.WebView2.WinForms.dll")
$assets = $libs + @("$lib/runtimes/win-x64/native/WebView2Loader.dll","version.txt") + @(Get-ChildItem ui -File | ForEach-Object { $_.FullName })
$flags = @($assets | ForEach-Object { "/resource:$_,$([IO.Path]::GetFileName($_))" }) + @($libs | ForEach-Object { "/reference:$_" })
$exe=Join-Path (Split-Path $PSScriptRoot) '插件更新器.EXE'
& $csc /nologo /codepage:65001 /target:winexe /win32icon:BigFace.ico /platform:x64 /optimize+ /deterministic /langversion:latest /reference:System.Windows.Forms.dll,System.Drawing.dll,System.Web.Extensions.dll,System.IO.Compression.dll,System.Net.Http.dll,System.Core.dll /out:$exe @flags Main.cs Engine.cs SelfUpdate.cs Tests.cs
if ($LASTEXITCODE -ne 0) { throw 'C# compilation failed' }
$proc=Start-Process -FilePath $exe -ArgumentList '--test' -PassThru -Wait
if ($proc.ExitCode -ne 0) { Get-Content "$env:TEMP/BigFace-check.txt"; throw 'Self-test failed' }
Get-Content "$env:TEMP/BigFace-check.txt"
Write-Host 'Windows self-test passed'
Set-Location ..

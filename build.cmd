@echo off
cd /d "%~dp0"
set FW=%WINDIR%\Microsoft.NET\Framework64\v4.0.30319
"%FW%\csc.exe" /nologo /codepage:65001 /optimize+ /nowarn:0618 /target:winexe /out:claudepet.exe /win32manifest:src\app.manifest /win32icon:src\icon.ico /resource:pet.svg,pet.svg /lib:"%FW%\WPF" /r:PresentationCore.dll,PresentationFramework.dll,WindowsBase.dll,System.Xaml.dll,System.Windows.Forms.dll,System.Drawing.dll,System.Xml.dll,System.Web.Extensions.dll,UIAutomationClient.dll,UIAutomationTypes.dll /r:"%FW%\System.Runtime.dll" /r:"%FW%\System.Runtime.InteropServices.WindowsRuntime.dll" /r:"%FW%\System.Runtime.WindowsRuntime.dll" /r:"%WINDIR%\System32\WinMetadata\Windows.Media.winmd" /r:"%WINDIR%\System32\WinMetadata\Windows.Foundation.winmd" src\Sprite.cs src\Snow.cs src\Fishes.cs src\Pet.cs src\Fireworks.cs src\FirePet.cs src\Desktop.cs src\Clock.cs src\Rhythm.cs src\Music.cs src\Settings.cs src\Words.cs src\Letters.cs src\Startup.cs src\Updates.cs src\Pixel.cs src\Panel.cs src\Book.cs src\Log.cs src\Art.cs src\FireArt.cs src\Program.cs
if errorlevel 1 (echo BUILD FAILED & exit /b 1)
echo OK: claudepet.exe

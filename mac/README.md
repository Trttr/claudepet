# BrickPet Mac 版

住在 Mac 桌面上的像素小宠物。从 [Windows 版](../README.md) 1.7.1 移植，动作、画面、图鉴和设置都一样。

[English](#english)

## 使用

1. 从[发布页](https://github.com/Trttr/claudepet/releases)下载 `BrickPet-mac.zip`，解开后把 `BrickPet.app` 拖进“应用程序”，双击打开。发布里还没有这个文件时，按下面的办法自己编译。它会从屏幕上方掉下来，在屏幕底边、Dock 和窗口上走动。
2. 别人发给你的，第一次打开会被系统拦下，因为没有开发者签名。信得过发给你的人，就去“系统设置 → 隐私与安全性”，点“仍要打开”。

- 按住可以拖走、甩出去；点一下冒爱心；鼠标不按键，在它头上来回蹭是抚摸。
- 右键点它，或点菜单栏上的小人图标：设置、图鉴、语言、退出。
- “设置 → 动作”里可以让它钓鱼、写代码、滑雪橇、堆雪人等。
- 按住雪人可以把雪景拎走；双击雪花球可以展开。

需要 macOS 13 或更新的系统，Apple 芯片和 Intel 都可以。不需要任何系统权限。
联网只用来检查和下载更新，可以在设置里关掉自动检查。

## 和 Windows 版不一样的地方

- **听歌**：看音乐软件是不是正在出声（macOS 14.2 以上支持多数音乐软件；更旧的系统只认“音乐”和 Spotify）。读音量起伏要“系统录音”权限，所以不读，点头固定每分钟 100 拍，不跟真实节拍。
- **看时间**：Windows 版从脚边的任务栏上把时间拔出来。Mac 的时钟在屏幕顶上，所以改成从身边掏出一块时间牌子，时间是画的，不截屏。早睡提醒用的也是这个动作。
- **更新**：和 Windows 版一样一键更新，先找 GitHub，不行就换 Gitee，核对签名后换掉整个程序并重启。发布里没有 `BrickPet-mac.zip` 时不提示。程序要先从“下载”挪到“应用程序”之类的文件夹，才能自己更新。
- **Dock** 当成一个能站的窗口。
- 中文用 [Fusion Pixel](https://github.com/TakWolf/fusion-pixel-font) 像素字体。

## 自己编译

需要 Xcode 或命令行工具，转换代码需要 Python 3。

| 命令 | 作用 |
|---|---|
| `./build.sh` | 编译出 `build/BrickPet.app`，两种芯片通用 |
| `./build.sh quick` | 只编译这台电脑用的芯片，快一些 |
| `./test.sh` | 行为测试，并把各个动作画到 `build/sheet.png` |
| `Tests/update.sh` | 更新演练：用临时密钥和本机的假网站，把整个更新过程走一遍 |
| `./release.sh <私钥>` | 测试、编译、打包、签名，结果在 `build/release/`，不会上传 |
| `./sync.sh` | Windows 版的源码改了以后，重新转换、测试、编译 |

- `Sources/Shared`：由 `tools/cs2swift.py` 从 `../src` 的 C# 转换而来，不要直接改，下次转换会覆盖。要改就改 `tools/rules.py`。
- `Sources/Mac`：窗口、鼠标、桌面、听歌、存设置等，Mac 版自己写的。

## 发布

没有 Mac 也能发布：每次推送后，GitHub 上的 Mac 工作流会测试、编译，并留下没签名的 `BrickPet-mac.zip`。下载下来，在有私钥的电脑上签名（对整个文件做 RSA + SHA-256，写成 base64，存成 `BrickPet-mac.sig`），再从第 2 步开始。

1. `./release.sh <私钥>`。私钥用 Windows 版签 `claudepet.sig` 的那一把，PEM 或 .NET 的 XML 都行；拿错了会在最后一步报错。
2. 把 `build/release/` 里的 `BrickPet-mac.zip` 和 `BrickPet-mac.sig` 加进同一个版本号的 GitHub 发布。
3. `gitee.yml` 会在发布时把所有文件一起复制到 Gitee。发布以后才补传的，要手动运行一次这个工作流并填上版本号。

## 许可证

GPL v3，见 [LICENSE](../LICENSE)。
像素字体用 SIL OFL 1.1，见 `Resources/字体许可证-OFL.txt`。
非官方作品，与 Anthropic 无关。形象基于 Clawd，归 Anthropic 所有。

## English

A pixel pet for the Mac desktop, ported from the [Windows version](../README.md) 1.7.1.

Download `BrickPet-mac.zip` from the [releases](https://github.com/Trttr/claudepet/releases), or build it with `./build.sh` if a release does not have it yet. Move `BrickPet.app` to Applications and open it. If macOS blocks it, go to System Settings > Privacy & Security and choose "Open Anyway"; the app is not signed by a registered developer. Drag or throw the pet, click it for hearts, stroke its head by moving the pointer back and forth, and right-click it for settings, the fish log and Quit.

Requires macOS 13 or later, Apple silicon or Intel. No system permissions are needed. It goes online only to check for and download updates; automatic checks can be turned off in the settings.

Differences from Windows: it nods at a fixed 100 beats per minute instead of following the real beat, and the pet pulls a drawn clock sign from its side instead of lifting the time off the taskbar.

Licensed under GPL v3. The pixel font is Fusion Pixel, under SIL OFL 1.1. Unofficial; not affiliated with Anthropic.

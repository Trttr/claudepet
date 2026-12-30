# BrickPet

[English](#brickpet) | [中文](#中文)

A pixel-art desktop pet for Windows. It walks on the desktop and on top of open windows, responds to the mouse, and performs a set of animations on its own.

<img src="docs/climb.gif" width="840" alt="The pet climbs a window and walks along its top edge">

## Requirements

Windows 10 or 11. No installation is needed.

For macOS 13 or later, see the [Mac version](mac/README.md).

## Usage

1. Download `claudepet.exe` from the [latest release](https://github.com/Trttr/claudepet/releases/latest). `claudepet.zip` contains the same program with a user guide. The same files are on [Gitee](https://gitee.com/Trttr/brickpet/releases).
2. Run `claudepet.exe`.
3. The program is not digitally signed, so Windows may show "Windows protected your PC". Select **More info**, then **Run anyway**, or [build it from source](#building).

To exit, right-click the pet and select **Quit**.

The project was formerly named claudepet. The repository and the program file keep that name so that earlier versions can still update.

## Mouse interaction

<table>
<tr>
<td align="center" valign="top" width="270"><img src="docs/click.gif" width="248" alt="Click"><br><b>Click</b><br>Shows hearts</td>
<td align="center" valign="top" width="270"><img src="docs/pet.gif" width="248" alt="Stroke"><br><b>Stroke</b><br>Move the pointer back and forth over its head</td>
<td align="center" valign="top" width="270"><img src="docs/grab.gif" width="248" alt="Drag"><br><b>Drag</b><br>Moves the pet; a question mark appears if held</td>
</tr>
<tr>
<td align="center" valign="top" width="270"><img src="docs/bundle.gif" width="248" alt="Drag the snowman"><br><b>Drag the snowman</b><br>Moves the snow scene to another place</td>
<td align="center" valign="top" width="270"><img src="docs/globe.gif" width="248" alt="Snow globe"><br><b>Snow globe</b><br>Packs the snow scene from the settings; double-click to unpack</td>
</tr>
</table>

**Throw**: release while dragging. The pet can be thrown to another monitor.

<img src="docs/throw.gif" width="840" alt="Throw">

## Automatic behaviour

<table>
<tr>
<td align="center" valign="top" width="270"><img src="docs/walk.gif" width="248" alt="Walk"><br><b>Walk</b><br>On the desktop and on windows</td>
<td align="center" valign="top" width="270"><img src="docs/code.gif" width="248" alt="Code"><br><b>Code</b><br>Works in a terminal; the build passes or fails</td>
<td align="center" valign="top" width="270"><img src="docs/sleep.gif" width="248" alt="Sleep"><br><b>Sleep</b><br>Uses a bed and a lamp</td>
</tr>
<tr>
<td align="center" valign="top" width="270"><img src="docs/music.gif" width="248" alt="Listen to music"><br><b>Listen to music</b><br>Runs while a music player is playing</td>
<td align="center" valign="top" width="270"><img src="docs/clock.gif" width="248" alt="Bedtime reminder"><br><b>Bedtime reminder</b><br>Shows the taskbar clock late at night</td>
<td align="center" valign="top" width="270"><img src="docs/snowman.gif" width="248" alt="Build a snowman"><br><b>Build a snowman</b><br>Occasional</td>
</tr>
<tr>
<td align="center" valign="top" width="270"><img src="docs/hat.gif" width="248" alt="Fall"><br><b>Fall</b><br>The hat slips down after a fall from a height</td>
<td align="center" valign="top" width="270"><img src="docs/jump.gif" width="248" alt="Jump"><br><b>Jump</b><br>Jumps in place</td>
<td align="center" valign="top" width="270"><img src="docs/wave.gif" width="248" alt="Wave"><br><b>Wave</b><br>Raises a hand</td>
</tr>
<tr>
<td align="center" valign="top" width="270"><img src="docs/roast.gif" width="248" alt="Roast marshmallows"><br><b>Roast marshmallows</b><br>Golden or burnt</td>
<td align="center" valign="top" width="270"><img src="docs/read.gif" width="248" alt="Read"><br><b>Read</b><br>A maths book or a coding book</td>
</tr>
</table>

**Fish**: catches one of 41 kinds of fish, or a piece of junk. Catches are recorded in the [fish log](#fish-log).

<img src="docs/fish.gif" width="840" alt="Fish">

**Sled**: slides until it reaches the edge of the screen.

<img src="docs/sled.gif" width="840" alt="Sled">

**Fireworks**: lights the fuse and runs. It does not always go as planned.

<img src="docs/fireworks.gif" width="560" alt="Fireworks">

Most of these can also be started, or turned off, in the settings. While a program is in full screen, the pet moves to another monitor, or is hidden if there is none. The only exception is midnight on New Year's Eve.

## Fish log

Right-click the pet and select **Fish log**. It lists the 41 kinds of fish and 4 kinds of junk. Select an entry to see its description, the number caught and the date of the first catch. Kinds that have not been caught are shown as silhouettes.

Any catch has a 1% chance to be shiny. Shiny catches are marked with a star; select one again to see its normal colors.

<img src="docs/log-en.png" width="720" alt="Fish log">

## Settings

Right-click the pet and select **Settings**, or double-click the tray icon. The interface is available in English and Chinese. It follows the Windows display language until one is chosen from the right-click menu.

<img src="docs/settings-en.png" width="620" alt="Settings: General, Actions, Looks and About">

| Tab | Options |
| --- | --- |
| General | Bedtime reminder and its hours, listening to music, staying in place, starting with Windows, checking for updates |
| Actions | Start an animation; **Manage** sets which ones the pet does by itself; melt, pack or unpack the snow scene |
| Looks | Size, hat, headphone colour |
| About | Version, author, license, links to the project page and issues |

Settings and the fish log are saved in `settings.txt` next to the program.

## Updates

The program checks GitHub for a new release shortly after it starts and every four hours. When one is available, the pet receives a letter and shows it every 30 minutes; clicking the pet while it has the letter opens the **General** tab, where the update can be installed. A dot also appears next to **Settings** in the menu. Nothing is installed without a click. When GitHub cannot be reached, Gitee is used instead. Only files signed by the author are installed. Automatic checks can be turned off.

**Changelog** in the same place lists the changes in each version, including a new version before it is installed.

<img src="docs/update.gif" width="840" alt="The wind blows a letter to the pet, which holds it up">

The letter was added in version 1.3. Version 1.0 has no update feature and must be replaced by hand.

## Building

Run `build.cmd`. It uses the C# compiler included with Windows (.NET Framework 4) and has no other dependencies.

| File | Contents |
| --- | --- |
| `src/Pet.cs` | Behaviour and physics |
| `src/FirePet.cs`, `src/Fireworks.cs`, `src/FireArt.cs` | Fireworks |
| `src/Art.cs` | Drawing |
| `src/Program.cs` | Windows and mouse input |
| `src/Panel.cs` | Settings window |
| `src/Fishes.cs`, `src/Book.cs` | Fish and the fish log |
| `src/Updates.cs` | Update check and installation |
| `src/Log.cs` | Changelog |

## Privacy

The only network access is to GitHub, or to Gitee when GitHub cannot be reached, to check for and download updates. No personal data is sent. The following is read locally and not stored:

- window positions, to walk on windows
- music playback state and volume, to follow the music
- an image of the taskbar clock, for the bedtime reminder

## Known limitations

- Music played in a web browser is not detected.

## License

Copyright © 2026 Trttr. The code is licensed under the [GNU General Public License v3.0](LICENSE).

This is an unofficial project and is not affiliated with or endorsed by Anthropic. The character is based on Clawd, which belongs to Anthropic and is not covered by this license.

---

# 中文

[English](#brickpet) | [中文](#中文)

Windows 像素风桌面宠物。可以在桌面和已打开的窗口上行走，响应鼠标操作，并会自动播放一系列动作。

<img src="docs/climb.gif" width="840" alt="爬上窗口并沿窗口顶部行走">

## 系统要求

Windows 10 或 11，无需安装。

macOS 13 或更新的系统请看 [Mac 版](mac/README.md)。

## 使用方法

1. 从[最新版本](https://github.com/Trttr/claudepet/releases/latest)下载 `claudepet.exe`。`claudepet.zip` 内是同一个程序，另附说明书。无法访问 GitHub 时，可以从 [Gitee](https://gitee.com/Trttr/brickpet/releases) 下载，文件相同。
2. 运行 `claudepet.exe`。
3. 程序没有数字签名，Windows 可能提示“Windows 已保护你的电脑”。选择**更多信息**，再选择**仍要运行**，或[自行编译](#编译)。

退出：右键点击宠物，选择**退出**。

本项目原名 claudepet。仓库和程序文件沿用原名，以便旧版本继续更新。

## 鼠标操作

<table>
<tr>
<td align="center" valign="top" width="270"><img src="docs/click.gif" width="248" alt="点击"><br><b>点击</b><br>显示爱心</td>
<td align="center" valign="top" width="270"><img src="docs/pet.gif" width="248" alt="抚摸"><br><b>抚摸</b><br>指针在头部来回移动</td>
<td align="center" valign="top" width="270"><img src="docs/grab.gif" width="248" alt="拖动"><br><b>拖动</b><br>移动宠物，按住较久会显示问号</td>
</tr>
<tr>
<td align="center" valign="top" width="270"><img src="docs/bundle.gif" width="248" alt="拖动雪人"><br><b>拖动雪人</b><br>将雪景移到其他位置</td>
<td align="center" valign="top" width="270"><img src="docs/globe.gif" width="248" alt="雪花球"><br><b>雪花球</b><br>在设置中打包雪景，双击展开</td>
</tr>
</table>

**抛出**：拖动时松开鼠标，可以抛到另一块显示器。

<img src="docs/throw.gif" width="840" alt="抛出">

## 自动动作

<table>
<tr>
<td align="center" valign="top" width="270"><img src="docs/walk.gif" width="248" alt="散步"><br><b>散步</b><br>在桌面和窗口上行走</td>
<td align="center" valign="top" width="270"><img src="docs/code.gif" width="248" alt="写代码"><br><b>写代码</b><br>在终端中编写并构建，结果为成功或失败</td>
<td align="center" valign="top" width="270"><img src="docs/sleep.gif" width="248" alt="睡觉"><br><b>睡觉</b><br>使用床和台灯</td>
</tr>
<tr>
<td align="center" valign="top" width="270"><img src="docs/music.gif" width="248" alt="听歌"><br><b>听歌</b><br>音乐播放器播放时触发</td>
<td align="center" valign="top" width="270"><img src="docs/clock.gif" width="248" alt="早睡提醒"><br><b>早睡提醒</b><br>深夜展示任务栏时间</td>
<td align="center" valign="top" width="270"><img src="docs/snowman.gif" width="248" alt="堆雪人"><br><b>堆雪人</b><br>偶尔触发</td>
</tr>
<tr>
<td align="center" valign="top" width="270"><img src="docs/hat.gif" width="248" alt="掉落"><br><b>掉落</b><br>从高处落下后帽子滑落</td>
<td align="center" valign="top" width="270"><img src="docs/jump.gif" width="248" alt="跳跃"><br><b>跳跃</b><br>原地跳跃</td>
<td align="center" valign="top" width="270"><img src="docs/wave.gif" width="248" alt="打招呼"><br><b>打招呼</b><br>挥手</td>
</tr>
<tr>
<td align="center" valign="top" width="270"><img src="docs/roast.gif" width="248" alt="烤棉花糖"><br><b>烤棉花糖</b><br>烤成金黄色，或者烤焦</td>
<td align="center" valign="top" width="270"><img src="docs/read.gif" width="248" alt="看书"><br><b>看书</b><br>数学书或编程书</td>
</tr>
</table>

**钓鱼**：共有 41 种鱼，也可能钓到杂物。钓到的种类会记入[图鉴](#图鉴)。

<img src="docs/fish.gif" width="840" alt="钓鱼">

**滑雪橇**：滑行至屏幕边缘。

<img src="docs/sled.gif" width="840" alt="滑雪橇">

**放烟花**：点着引线就跑，不过不一定顺利。

<img src="docs/fireworks.gif" width="560" alt="放烟花">

以上动作大多可以在设置中手动触发，也可以单独关闭。有程序全屏时，宠物会换到其他显示器；没有其他显示器时自动隐藏。只有跨年零点例外。

## 图鉴

右键点击宠物，选择**图鉴**。图鉴收录 41 种鱼和 4 种杂物，点击条目可以查看介绍、钓到的数量和首次钓到的日期。尚未钓到的种类显示为剪影。

每次钓到的东西都有 1% 的机会是炫彩的。炫彩的种类带有星标，再次点击可以查看原来的颜色。

<img src="docs/log-zh.png" width="720" alt="图鉴">

## 设置

右键点击宠物，选择**设置**，或双击托盘图标。界面支持中文和英文，默认跟随 Windows 显示语言，可以在右键菜单中切换。

<img src="docs/settings-zh.png" width="620" alt="设置：通用、动作、外观、关于">

| 页面 | 选项 |
| --- | --- |
| 通用 | 早睡提醒及时段、跟听音乐、不乱走、开机启动、检查更新 |
| 动作 | 触发动作；**管理**中选择启用的动作；融化、打包或展开雪景 |
| 外观 | 大小、帽子、耳机颜色 |
| 关于 | 版本、作者、许可证，项目主页和问题反馈的链接 |

设置和图鉴记录保存在程序同目录的 `settings.txt` 中。

## 更新

程序启动后不久会到 GitHub 检查新版本，之后每四小时检查一次。有新版本时，宠物会收到一封信，每 30 分钟展示一次；此时点击宠物会打开**通用**页，可在其中安装。菜单中的**设置**旁也会出现圆点。不点击就不会安装。无法连接 GitHub 时改用 Gitee。只安装带有作者签名的文件。自动检查可以关闭。

同一处的**更新日志**列出各版本的改动，也包括尚未安装的新版本。

<img src="docs/update.gif" width="840" alt="风吹来一封信，宠物将信举起">

收信提醒从 1.3 版开始提供。1.0 版没有更新功能，需要手动替换。

## 编译

运行 `build.cmd`。使用 Windows 自带的 C# 编译器（.NET Framework 4），没有其他依赖。

| 文件 | 内容 |
| --- | --- |
| `src/Pet.cs` | 行为和物理 |
| `src/FirePet.cs`、`src/Fireworks.cs`、`src/FireArt.cs` | 放烟花 |
| `src/Art.cs` | 绘制 |
| `src/Program.cs` | 窗口和鼠标输入 |
| `src/Panel.cs` | 设置窗口 |
| `src/Fishes.cs`、`src/Book.cs` | 鱼的种类和图鉴 |
| `src/Updates.cs` | 检查和安装更新 |
| `src/Log.cs` | 更新日志 |

## 隐私

程序只在检查和下载更新时访问 GitHub，无法连接时访问 Gitee，不发送个人信息。以下信息仅在本地读取，不保存：

- 窗口位置，用于在窗口上行走
- 音乐播放状态和音量，用于跟随音乐
- 任务栏时间的截图，用于早睡提醒

## 已知限制

- 无法识别浏览器中播放的音乐。

## 许可证

版权所有 © 2026 Trttr。代码以 [GNU GPL v3.0](LICENSE) 许可证发布。

本项目为非官方作品，与 Anthropic 无关，也未获其认可。角色形象基于 Clawd，归 Anthropic 所有，不在本许可证范围内。

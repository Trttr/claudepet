# claudepet

[English](#claudepet) · [中文](#中文)

A little pixel pet for your Windows desktop. It strolls around, climbs your windows, builds snowmen, writes code that doesn't compile, and takes naps.

<img src="docs/climb.gif" width="840" alt="The pet climbs a window, walks along the top and gets a fright at the edge">

**[Download claudepet.zip](https://github.com/Trttr/claudepet/releases/latest)** · Windows 10 or 11 · nothing to install · never goes online

## Getting started

1. Download `claudepet.zip` and extract all of it.
2. Double-click `claudepet.exe`. The pet drops in from the top of the screen. Keep `claudepet.exe` and `pet.svg` in the same folder.
3. Windows may say "Windows protected your PC", because the program isn't digitally signed. Click **More info**, then **Run anyway**, or [build it yourself](#build-it-yourself).

To close it, right-click the pet and choose **Quit**.

## Play with it

<table>
<tr>
<td align="center" valign="top" width="270"><img src="docs/click.gif" width="248" alt="Click"><br><b>Click</b><br>Hearts</td>
<td align="center" valign="top" width="270"><img src="docs/pet.gif" width="248" alt="Rub its head"><br><b>Rub its head</b><br>No button needed. It leans into your hand</td>
<td align="center" valign="top" width="270"><img src="docs/grab.gif" width="248" alt="Pick it up"><br><b>Pick it up</b><br>Hold it for a while and it gets puzzled</td>
</tr>
</table>

**Throw it** · Works across screens too. If it tumbles, it lands dizzy

<img src="docs/throw.gif" width="840" alt="Throw it">

<table>
<tr>
<td align="center" valign="top" width="270"><img src="docs/bundle.gif" width="248" alt="Move the snowman"><br><b>Move the snowman</b><br>Drag it. It turns into a bundle and rebuilds where you put it down</td>
<td align="center" valign="top" width="270"><img src="docs/globe.gif" width="248" alt="Snow globe"><br><b>Snow globe</b><br>Pack the snow scene up from the settings. Double-click the globe to unpack it</td>
</tr>
</table>

## What it does by itself

<table>
<tr>
<td align="center" valign="top" width="270"><img src="docs/code.gif" width="248" alt="Write code"><br><b>Write code</b><br>Build fails. Hide everything, act innocent</td>
<td align="center" valign="top" width="270"><img src="docs/sleep.gif" width="248" alt="Take a nap"><br><b>Take a nap</b><br>Bed, lamp and quilt included</td>
<td align="center" valign="top" width="270"><img src="docs/music.gif" width="248" alt="Listen along"><br><b>Listen along</b><br>Nods along while your music player is playing</td>
</tr>
<tr>
<td align="center" valign="top" width="270"><img src="docs/clock.gif" width="248" alt="Bedtime reminder"><br><b>Bedtime reminder</b><br>Late at night it pulls the clock out of the taskbar</td>
<td align="center" valign="top" width="270"><img src="docs/hat.gif" width="248" alt="Fall from high up"><br><b>Fall from high up</b><br>The hat slips down over its body</td>
<td align="center" valign="top" width="270"><img src="docs/walk.gif" width="248" alt="Stroll"><br><b>Stroll</b><br>On the desktop, or on top of your windows</td>
</tr>
<tr>
<td align="center" valign="top" width="270"><img src="docs/snowman.gif" width="248" alt="Build a snowman"><br><b>Build a snowman</b><br>Now and then, with its own snowfall</td>
<td align="center" valign="top" width="270"><img src="docs/jump.gif" width="248" alt="Jump"><br><b>Jump</b><br>For no particular reason</td>
<td align="center" valign="top" width="270"><img src="docs/wave.gif" width="248" alt="Say hi"><br><b>Say hi</b><br>A small wave</td>
</tr>
</table>

**Ride a sled** · Until it hits the edge of the screen

<img src="docs/sled.gif" width="840" alt="Ride a sled">

You can also ask for most of these from the settings, or send it to your next screen. It hides while a program is full screen and comes back afterwards.

## Settings

Right-click the pet and choose **Settings**, or double-click its icon in the system tray. You can change its size, hat, headphone colour and habits. The menu and settings come in English and Chinese.

<img src="docs/settings-en.png" width="840" alt="The three settings tabs: Actions, Looks and Habits">

## Build it yourself

Run `build.cmd`. It uses the C# compiler that comes with Windows, so there is no SDK to install and there are no packages to download.

The code is in `src/`. `Pet.cs` holds the behaviours, `Art.cs` the drawing, and `Program.cs` the windows and the mouse.

## Privacy

It never goes online. On your own computer it looks at where your windows are, so it can walk on them. It checks whether music is playing and how loud it is, so it can nod along. It takes a picture of the taskbar clock to show you. None of that is saved. The only file it writes is `settings.txt`, next to the program.

Listening along works with music players, not with music in a web browser.

## License

Copyright © 2026 Trttr. The code is released under the [GNU General Public License v3.0](LICENSE). You can use, change and share it, but if you distribute a changed version, you must share its source under the same license.

This is an unofficial fan project, not made or endorsed by Anthropic. The character is based on Clawd, which belongs to Anthropic and is not covered by the license above.

---

# 中文

[English](#claudepet) · [中文](#中文)

一只住在 Windows 桌面上的像素小宠物。它会散步、爬窗口、堆雪人、写编译不过的代码，还会睡觉。

**爬窗口** · 在窗口上面走，走到边上会吓一跳

<img src="docs/climb.gif" width="840" alt="爬窗口">

**[下载 claudepet.zip](https://github.com/Trttr/claudepet/releases/latest)** · Windows 10 或 11 · 不用安装 · 不联网

## 开始使用

1. 下载 `claudepet.zip`，整个解压出来。
2. 双击 `claudepet.exe`，它会从屏幕上方掉下来。`claudepet.exe` 和 `pet.svg` 要放在同一个文件夹里。
3. 如果弹出“Windows 已保护你的电脑”，是因为程序没有数字签名。点**更多信息**，再点**仍要运行**，或者[自己编译](#自己编译)。

想关掉它，右键点它，选**退出**。

## 跟它玩

<table>
<tr>
<td align="center" valign="top" width="270"><img src="docs/click.gif" width="248" alt="点一下"><br><b>点一下</b><br>冒爱心</td>
<td align="center" valign="top" width="270"><img src="docs/pet.gif" width="248" alt="摸摸头"><br><b>摸摸头</b><br>不用按键，来回蹭，它会往你手上靠</td>
<td align="center" valign="top" width="270"><img src="docs/grab.gif" width="248" alt="拎起来"><br><b>拎起来</b><br>拎久了它会冒问号</td>
</tr>
</table>

**扔出去** · 可以扔到另一块屏幕，翻了跟头落地会晕

<img src="docs/throw.gif" width="840" alt="扔出去">

<table>
<tr>
<td align="center" valign="top" width="270"><img src="docs/bundle.gif" width="248" alt="搬雪人"><br><b>搬雪人</b><br>拖动它，它会变成包袱，放到哪里就在哪里重新长出来</td>
<td align="center" valign="top" width="270"><img src="docs/globe.gif" width="248" alt="雪花球"><br><b>雪花球</b><br>在设置里把雪景装进球里，双击雪花球再展开</td>
</tr>
</table>

## 它自己会做什么

<table>
<tr>
<td align="center" valign="top" width="270"><img src="docs/code.gif" width="248" alt="写代码"><br><b>写代码</b><br>构建失败，赶紧收起来装作没事</td>
<td align="center" valign="top" width="270"><img src="docs/sleep.gif" width="248" alt="睡一会儿"><br><b>睡一会儿</b><br>自带床、台灯和被子</td>
<td align="center" valign="top" width="270"><img src="docs/music.gif" width="248" alt="听歌"><br><b>听歌</b><br>播放器放歌时戴上耳机跟着点头</td>
</tr>
<tr>
<td align="center" valign="top" width="270"><img src="docs/clock.gif" width="248" alt="早睡提醒"><br><b>早睡提醒</b><br>很晚了，把任务栏上的时间拔出来给你看</td>
<td align="center" valign="top" width="270"><img src="docs/hat.gif" width="248" alt="从高处掉下来"><br><b>从高处掉下来</b><br>帽子滑下来套住半个身子</td>
<td align="center" valign="top" width="270"><img src="docs/walk.gif" width="248" alt="散步"><br><b>散步</b><br>在桌面上走，也在窗口上面走</td>
</tr>
<tr>
<td align="center" valign="top" width="270"><img src="docs/snowman.gif" width="248" alt="堆雪人"><br><b>堆雪人</b><br>偶尔堆一个，还会下雪</td>
<td align="center" valign="top" width="270"><img src="docs/jump.gif" width="248" alt="跳一跳"><br><b>跳一跳</b><br>没什么理由</td>
<td align="center" valign="top" width="270"><img src="docs/wave.gif" width="248" alt="打招呼"><br><b>打招呼</b><br>挥挥手</td>
</tr>
</table>

**滑雪橇** · 一直滑到撞上屏幕边

<img src="docs/sled.gif" width="840" alt="滑雪橇">

这些动作大多也可以在设置里点名让它做，还能让它去另一块屏幕。有程序全屏时它会躲起来，退出全屏再出来。

## 设置

右键点它，选**设置**，或者双击托盘里的小图标。可以改大小、帽子、耳机颜色和习惯。菜单和设置有中文和英文。

<img src="docs/settings-zh.png" width="840" alt="设置的三个页面：动作、外观、习惯">

## 自己编译

运行 `build.cmd` 就行。它用的是 Windows 自带的 C# 编译器，不用装 SDK，也不用下载别的包。

代码在 `src/` 里：`Pet.cs` 是行为，`Art.cs` 是画图，`Program.cs` 是窗口和鼠标。

## 隐私

程序不联网。它会在你的电脑上看窗口的位置，好在上面走路；看有没有在放歌、声音多大，好跟着点头；还会截下任务栏上的时间，好拿给你看。这些都不保存。它只写一个文件，就是程序旁边的 `settings.txt`。

跟听音乐只认音乐播放器，浏览器里放的歌不算。

## 协议

版权所有 © 2026 Trttr。代码使用 [GNU GPL v3.0](LICENSE) 协议。可以随便用、改、分享，但如果你发布改过的版本，也要用同样的协议公开源码。

这是非官方的同人作品，与 Anthropic 无关，也未获其认可。角色形象来自 Clawd，归 Anthropic 所有，不在上面的协议范围内。

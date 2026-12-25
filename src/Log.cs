using System;
using System.Collections.Generic;
using System.Drawing;

// 每个版本改了什么。以前的写在这里，不联网也能看；还没装的新版本用 GitHub 上的说明
class Log
{
    public Version V;
    public string Day = "";
    public string[] Zh, En;
    public bool Fresh;                                        // 有这个版本，但还没更新
    public string[] Lines { get { return Words.Lang == "en" ? En : Zh; } }

    // 发布新版本时在最上面加一条，版本号和 Updates.cs 里的一致。小更新一两句带过就行
    static readonly Log[] all = {
        new Log { V = new Version(1, 4, 1), Zh = new[] {
            "新增：设置的习惯页中加入更新日志。",
            "优化性能，减少内存占用，修复了一些小问题。" }, En = new[] {
            "New: changelog in the Habits page of the settings.",
            "Better performance, lower memory use and minor fixes." } },
        new Log { V = new Version(1, 4, 0), Day = "2026.12.25", Zh = new[] {
            "新增：右键菜单中加入图鉴，可以查看每种鱼的介绍、钓到的数量和首次钓到的日期。",
            "新增：增加 19 种鱼，共 39 种。",
            "新增：写代码时会停下来思考；构建时显示进度条，结果可能成功，也可能失败。",
            "调整：钓鱼时收起鱼的动作更换，水池离宠物更远，等待和收线的时间有长有短。",
            "调整：钓到的杂物会被扔出去，落到地面或窗口上，两秒后消失。",
            "调整：未选择语言时跟随 Windows 显示语言，菜单中的语言一项以两种语言显示。" }, En = new[] {
            "New: fish log in the right-click menu, with a description, the number caught and the date of the first catch for each kind.",
            "New: 19 more kinds of fish, 39 in total.",
            "New: while coding, the pet stops to think, and the build shows a progress bar and can now pass as well as fail.",
            "Changed: fishing has a new animation for putting the catch away, the pool is further from the pet, and waiting and reeling times vary.",
            "Changed: junk is thrown away, falls to the ground or onto a window, and disappears after two seconds.",
            "Changed: the language follows the Windows display language until one is chosen, and the language item in the menu is shown in both languages." } },
        new Log { V = new Version(1, 3, 0), Day = "2026.12.25", Zh = new[] {
            "新增：有新版本时，风会吹来一封信，宠物将信举起。点击宠物即可打开更新页面。每 30 分钟提醒一次。",
            "调整：检查更新的间隔由每天一次改为每四小时一次。",
            "调整：钓鱼时改为站立，遇到难钓的鱼会双手握竿，钓上来后会举起展示。",
            "修复：钓鱼时看起来陷入任务栏的问题。" }, En = new[] {
            "New: when an update is available, the wind blows a letter to the pet, which holds it up. Click the pet to open the update page. It repeats every 30 minutes.",
            "Changed: updates are checked every four hours instead of once a day.",
            "Changed: while fishing the pet stands, holds the rod with both hands for fish that are hard to land, and holds up its catch.",
            "Fixed: the pet appeared to sink into the taskbar while fishing." } },
        new Log { V = new Version(1, 2, 0), Day = "2026.12.25", Zh = new[] {
            "新增：钓鱼，共 20 种鱼，也可能钓到杂物。可在设置的动作页中触发。",
            "调整：拖动时手的位置放低。" }, En = new[] {
            "New: fishing. 20 kinds of fish, plus some junk. It can also be started from the Actions page of the settings.",
            "Changed: the arms are held lower while the pet is being dragged." } },
        new Log { V = new Version(1, 1, 0), Day = "2026.12.25", Zh = new[] {
            "新增：检查更新和一键更新，自动检查可以关闭。",
            "新增：开机启动选项。",
            "调整：合成单个文件，不再需要 pet.svg。",
            "调整：英文和数字换用新的像素字体。",
            "调整：任务栏不在屏幕底部时，不再触发早睡提醒。",
            "修复：拔掉显示器或改变分辨率后，雪人和雪花球可能留在屏幕外。",
            "修复：中途接上显示器时，不显示去另一屏的按钮。" }, En = new[] {
            "New: update check and one-click update. Automatic checks can be turned off.",
            "New: option to start with Windows.",
            "Changed: the program is a single file and no longer needs pet.svg.",
            "Changed: new pixel font for English text and numbers.",
            "Changed: the bedtime reminder is skipped when the taskbar is not at the bottom of the screen.",
            "Fixed: the snowman and snow globe could be lost off screen after a monitor was unplugged or its resolution changed.",
            "Fixed: the Next screen button did not appear when a monitor was connected later." } },
        new Log { V = new Version(1, 0, 0), Day = "2026.12.24", Zh = new[] { "第一个版本。" }, En = new[] { "First release." } } };

    // 从新到旧。比现在新的只有 GitHub 上那一个
    public static List<Log> Pages()
    {
        var list = new List<Log>();
        if (Updates.Next != null && Updates.Next > Updates.Mine)
        {
            var l = Read(Updates.Said);
            if (l != null) { l.V = Updates.Next; l.Fresh = true; list.Add(l); }
        }
        foreach (var l in all) if (l.V <= Updates.Mine) list.Add(l);
        return list;
    }

    // 发布说明的写法：先英文，一行 ---，再中文，每条以 - 开头。缺哪种就用另一种
    public static Log Read(string text)
    {
        var both = new[] { new List<string>(), new List<string>() };
        int now = 0;
        foreach (string line in (text ?? "").Split('\n'))
        {
            string s = line.Trim();
            if (s == "---") { now = 1; continue; }
            if (!s.StartsWith("- ") || both[now].Count >= 12) continue;
            s = s.Substring(2).Replace("`", "").Replace("**", "").Trim();
            if (s != "") both[now].Add(s.Length > 240 ? s.Substring(0, 240) + "..." : s);
        }
        if (both[0].Count + both[1].Count == 0) return null;
        return new Log { En = both[both[0].Count > 0 ? 0 : 1].ToArray(), Zh = both[both[1].Count > 0 ? 1 : 0].ToArray() };
    }
}

// 更新日志窗口：一页一个版本
class PixelLog : PixelPage
{
    const int Line = 15, Gap = 4, Head = 52, Most = 20;       // 太长的只显示前 20 行
    List<Log> pages;
    int page;

    public PixelLog(double dpi) : base("更新日志", dpi) { Wide = 300; Refresh(); }

    // 高度按最长的一页定，翻页时窗口不跳
    void Refresh()
    {
        pages = Log.Pages();
        page = Math.Min(page, pages.Count - 1);
        High = 90;
        using (var b = new Bitmap(1, 1))
        {
            var g = new Pix(b);
            using (g.G) foreach (var l in pages) High = Math.Max(High, Draw(g, l, false) + 8);
        }
    }

    public void Again() { Refresh(); Redraw(); }              // 查到新版本了
    public override void Relabel() { Refresh(); base.Relabel(); }

    protected override void Paint(Pix g)
    {
        Frame(g);
        var l = pages[page];
        string v = Updates.Show(l.V);
        g.Block(Pix.Ink, 8, 25, 58, 19);
        g.Fill(Pix.Clay, 9, 26, 56, 17);
        g.Center(v, Pix.White, new Rectangle(8, 25, 58, 19));
        g.Text(l.Fresh ? Words.T("新版本") : l.Day, l.Fresh ? Pix.Dark : Pix.Faint, 74, 28);
        string at = page + 1 + "/" + pages.Count;
        g.Text(at, Pix.Faint, Wide - 60 - g.Wide(at), 28);
        Button(g, "<", Wide - 54, 25, 21, 19, page > 0, () => page--);
        Button(g, ">", Wide - 29, 25, 21, 19, page < pages.Count - 1, () => page++);
        Draw(g, l, true);
    }

    // 返回最下面到哪了
    int Draw(Pix g, Log l, bool ink)
    {
        int y = Head, n = 0;
        foreach (string s in l.Lines)
        {
            var lines = PixelBook.Wrap(g, s, Wide - 32);
            if (n + lines.Count > Most) break;
            n += lines.Count;
            if (ink) g.Fill(Pix.Clay, 10, y + 5, 3, 3);
            foreach (string t in lines) { if (ink) g.Text(t, Pix.Ink, 19, y); y += Line; }
            y += Gap;
        }
        return y;
    }
}

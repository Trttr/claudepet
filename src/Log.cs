using System;
using System.Collections.Generic;
using System.Drawing;

// 每个版本改了什么。以前的写在这里，不联网也能看；还没装的新版本用 GitHub 上的说明
class Log
{
    public Version V;
    public string Day = "";
    public string[] Zh, En, Joke = { "", "" };                // Joke：最下面一句小字的玩笑话，中文、英文
    public bool Fresh;                                        // 有这个版本，但还没更新
    public string Fun { get { return Joke[Words.Lang == "en" ? 1 : 0]; } }
    public string[] Lines { get { return Words.Lang == "en" ? En : Zh; } }

    // ~~~~~~ 显示成一直在跳的乱码。发布新版本时在最上面加一条，版本号和 Updates.cs 里的一致。每条一行左右，小更新一两句带过
    static readonly Log[] all = {
        new Log { V = new Version(1, 7, 1), Day = "2026.12.31", Zh = new[] {
            "修复跨年夜的惊喜可能迟到。" }, En = new[] {
            "Fixed the New Year's Eve surprise sometimes being late." },
            Joke = new[] { "为了赶上零点，它放弃了优雅。", "To make it by midnight, it gave up on grace." } },
        new Log { V = new Version(1, 7, 0), Day = "2026.12.30", Zh = new[] {
            "新增放烟花。", "跨年夜有惊喜。" }, En = new[] {
            "New: fireworks.", "A surprise on New Year's Eve." },
            Joke = new[] { "烟花已通过安全测试，虽然会有一半的概率点不着。", "Fireworks passed safety testing, though half fail to light." } },
        new Log { V = new Version(1, 6, 2), Day = "2026.12.27", Zh = new[] {
            "屏幕全屏时，宠物会换到别的屏幕。", "修复雪人等会盖在全屏画面上。" }, En = new[] {
            "Moves to another screen when one goes full screen.", "Fixed the snowman showing over full-screen programs." },
            Joke = new[] { "只有一块屏幕的话，它只能假装不在。", "With only one screen, it can only pretend to be out." } },
        new Log { V = new Version(1, 6, 1), Day = "2026.12.27", Zh = new[] {
            "每个动作都可以单独启用或关闭。" }, En = new[] {
            "Each action can be turned on or off." },
            Joke = new[] { "被关掉的动作已经带薪休假。", "Actions you turn off are on paid leave." } },
        new Log { V = new Version(1, 6, 0), Day = "2026.12.27", Zh = new[] {
            "新增手绘鱼、斗鸡眼鱼和 ~~~~~~。", "钓到的东西有 1% 的机会是炫彩的。" }, En = new[] {
            "New catches: hand-drawn fish, cross-eyed fish and ~~~~~~", "Catches have a 1% chance to be shiny." },
            Joke = new[] { "「~~~~~~」不是 Bug，我们查过了。", "We checked. It is not a bug: ~~~~~~" } },
        new Log { V = new Version(1, 5, 0), Day = "2026.12.26", Zh = new[] {
            "新增烤棉花糖。", "新增看书。", "听歌时节拍更准。", "滑雪橇撞墙更流畅。" }, En = new[] {
            "New: roasting marshmallows.", "New: reading.", "Nods more accurately to music.", "Smoother sled crashes." },
            Joke = new[] { "书拿反了不影响理解，反正都没看懂。", "Holding the book upside down made no difference." } },
        new Log { V = new Version(1, 4, 5), Day = "2026.12.26", Zh = new[] {
            "优化抚摸的动作。" }, En = new[] {
            "Improved the stroking animation." },
            Joke = new[] { "脖子可以休息了，虽然它没有脖子。", "Its neck can rest now. It does not have one." } },
        new Log { V = new Version(1, 4, 4), Day = "2026.12.26", Zh = new[] {
            "修复从 Gitee 下载较慢时更新失败。" }, En = new[] {
            "Fixed updates failing when Gitee is slow." },
            Joke = new[] { "上一版的路绕得有点远。", "The last detour was a little too long." } },
        new Log { V = new Version(1, 4, 3), Day = "2026.12.25", Zh = new[] {
            "连不上 GitHub 时，改用 Gitee 更新。", "更新文件增加签名检查。" }, En = new[] {
            "Updates use Gitee when GitHub is unreachable.", "Update files are now signed." },
            Joke = new[] { "本次更新绕了一点路。", "This update took a small detour." } },
        new Log { V = new Version(1, 4, 2), Day = "2026.12.25", Zh = new[] {
            "改名为 BrickPet。", "设置新增关于页，标签页重新排序。", "修复托盘菜单有时打不开。" }, En = new[] {
            "Renamed to BrickPet.", "Settings: added an About page and new tab order.", "Fixed the tray menu closing by itself." },
            Joke = new[] { "托盘菜单已接受批评教育。", "The tray menu has been spoken to." } },
        new Log { V = new Version(1, 4, 1), Day = "2026.12.25", Zh = new[] {
            "新增更新日志。", "优化性能，修复了一些小问题。" }, En = new[] {
            "Added a changelog.", "Better performance and minor fixes." },
            Joke = new[] { "另外，开发者今晚吃的是寿司。", "Also, the developer had sushi tonight." } },
        new Log { V = new Version(1, 4, 0), Day = "2026.12.25", Zh = new[] {
            "新增图鉴，记录钓到过的鱼。", "新增 19 种鱼，共 39 种。", "写代码会思考，构建有成功也有失败。", "优化钓鱼的动作和节奏。", "界面语言默认跟随系统。" }, En = new[] {
            "Added a fish log.", "19 more kinds of fish, 39 in total.", "Coding builds can now pass or fail.", "Improved fishing animations and timing.", "The language follows Windows by default." },
            Joke = new[] { "修复了可能会被修复的问题。", "Fixed problems that might get fixed." } },
        new Log { V = new Version(1, 3, 0), Day = "2026.12.25", Zh = new[] {
            "有新版本时，宠物会收到一封信。", "新的钓鱼姿势，钓到后会举起展示。" }, En = new[] {
            "A letter arrives when there is an update.", "New fishing poses." },
            Joke = new[] { "信是风送的，省了邮费。", "The wind delivers the letters. No postage needed." } },
        new Log { V = new Version(1, 2, 0), Day = "2026.12.25", Zh = new[] {
            "新增钓鱼，共 20 种鱼。" }, En = new[] {
            "Added fishing, with 20 kinds of fish." },
            Joke = new[] { "没有鱼参与本次测试。", "No fish took part in testing." } },
        new Log { V = new Version(1, 1, 0), Day = "2026.12.25", Zh = new[] {
            "新增检查更新和一键更新。", "新增开机启动。", "英文和数字换用新的像素字体。", "修复多显示器的一些问题。" }, En = new[] {
            "Added update check and one-click update.", "Added an option to start with Windows.", "New pixel font for English text and numbers.", "Fixed some problems with multiple monitors." },
            Joke = new[] { "从这一版开始可以自动更新，除了更新到这一版。", "You can now update to any version except this one." } },
        new Log { V = new Version(1, 0, 0), Day = "2026.12.24", Zh = new[] {
            "第一个版本。" }, En = new[] {
            "First release." },
            Joke = new[] { "没有修复任何问题，因为之前没有问题。", "No bugs fixed, because there were none before." } } };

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

    // 发布说明的写法：先英文，一行 ---，再中文，每条以 - 开头，玩笑话以 > 开头。缺哪种就用另一种
    public static Log Read(string text)
    {
        var both = new[] { new List<string>(), new List<string>() };
        var fun = new[] { "", "" };
        int now = 0;
        foreach (string line in (text ?? "").Split('\n'))
        {
            string s = line.Trim();
            if (s == "---") { now = 1; continue; }
            if (s.StartsWith("> ")) fun[now] = s.Length > 62 ? s.Substring(2, 60) + "..." : s.Substring(2);
            if (!s.StartsWith("- ") || both[now].Count >= 12) continue;
            s = s.Substring(2).Replace("`", "").Replace("**", "").Trim();
            if (s != "") both[now].Add(s.Length > 240 ? s.Substring(0, 240) + "..." : s);
        }
        if (both[0].Count + both[1].Count == 0) return null;
        return new Log { En = both[both[0].Count > 0 ? 0 : 1].ToArray(), Zh = both[both[1].Count > 0 ? 1 : 0].ToArray(),
                         Joke = new[] { fun[1] != "" ? fun[1] : fun[0], fun[0] != "" ? fun[0] : fun[1] } };
    }
}

// 更新日志窗口：一页一个版本
class PixelLog : PixelPage
{
    const int Line = 15, Gap = 4, Head = 52, Most = 20;       // 太长的只显示前 20 行
    List<Log> pages;
    int page;

    // 这一页有没有乱码在跳
    public bool Moving
    {
        get
        {
            foreach (string t in pages[page].Lines) if (t.IndexOf("~~~~~~") >= 0) return true;
            return pages[page].Fun.IndexOf("~~~~~~") >= 0;
        }
    }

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
            using (g.G) foreach (var l in pages) High = Math.Max(High, Draw(g, l, false) + 24);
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
        if (l.Fun == "") return;
        g.Fill(Pix.Edge, 8, High - 21, Wide - 16, 1);
        Small(PixelBook.Mess(l.Fun, 40), Pix.Faint, 10, High - 15);
    }

    // 返回最下面到哪了
    int Draw(Pix g, Log l, bool ink)
    {
        int y = Head, n = 0;
        foreach (string s in l.Lines)
        {
            var lines = PixelBook.Wrap(g, PixelBook.Mess(s, 20), Wide - 32);
            if (n + lines.Count > Most) break;
            n += lines.Count;
            if (ink) g.Fill(Pix.Clay, 10, y + 5, 3, 3);
            foreach (string t in lines) { if (ink) g.Text(t, Pix.Ink, 19, y); y += Line; }
            y += Gap;
        }
        return y;
    }
}

using System;
using System.Collections.Generic;
using System.Drawing;
using System.Windows.Media.Imaging;
using W = System.Windows;
using WF = System.Windows.Forms;
using Tint = System.Windows.Media.Color;

// 用户的选择，和界面能对桌宠做的事
class Choices
{
    public int Size = 2, Hat;
    public bool Remind = true, Tune = true, Calm, Startup, Updates = true;
    public Tint Phones = Tint.FromRgb(0xF0, 0xDF, 0xC2);
    public int From = 23 * 60, To = 5 * 60;                   // 早睡提醒的时间段，从零点起多少分钟，可以跨过半夜
    public bool TwoScreens;
    public string Off = ",";                                  // 哪些动作不让它自己做，写法见 Pet.Off
    public Func<string, bool> Can = s => true;
    public Action<string> Do = s => { };
    public Action<string> Changed = s => { };

    public bool Late(DateTime now)
    {
        int m = now.Hour * 60 + now.Minute;
        return Remind && (From < To ? m >= From && m < To : m >= From || m < To);
    }

    static int Minutes(string name, int otherwise)
    {
        int m = Settings.GetInt(name, otherwise);
        return m >= 0 && m < 1440 ? m : otherwise;
    }

    public void Load()
    {
        Size = Math.Max(1, Math.Min(4, Settings.GetInt("size", Size)));
        Hat = Math.Max(-1, Math.Min(2, Settings.GetInt("hat", Hat)));
        Remind = Settings.GetInt("remind", 1) != 0; Tune = Settings.GetInt("tune", 1) != 0; Calm = Settings.GetInt("calm", 0) != 0; Updates = Settings.GetInt("update", 1) != 0;
        From = Minutes("from", From); To = Minutes("to", To);
        if (From == To) { From = 23 * 60; To = 5 * 60; }
        Phones = Settings.GetColor("phones", Phones);
        Off = Settings.Get("off", ",");
        if (Off == "") Off = ",";
        string lang = Settings.Get("lang", Words.Lang);
        Words.Lang = lang == "en" ? "en" : "zh";
    }

    // 听歌和拔时间就是「跟听音乐」和「早睡提醒」，两边是同一个开关
    public bool Ok(string what) { return what == "listen" ? Tune : what == "clock" ? Remind : Off.IndexOf("," + what + ",") < 0; }

    // 开关一个动作，返回改了哪一项设置
    public string Flip(string what)
    {
        if (what == "listen") { Tune = !Tune; return "tune"; }
        if (what == "clock") { Remind = !Remind; return "remind"; }
        Off = Ok(what) ? Off + what + "," : Off.Replace("," + what + ",", ",");
        return "off";
    }

    public void Save(string name)
    {
        switch (name)
        {
            case "size": Settings.Set(name, Size.ToString()); break;
            case "hat": Settings.Set(name, Hat.ToString()); break;
            case "remind": Settings.Set(name, Remind ? "1" : "0"); break;
            case "from": Settings.Set(name, From.ToString()); break;
            case "to": Settings.Set(name, To.ToString()); break;
            case "tune": Settings.Set(name, Tune ? "1" : "0"); break;
            case "calm": Settings.Set(name, Calm ? "1" : "0"); break;
            case "update": Settings.Set(name, Updates ? "1" : "0"); break;
            case "phones": Settings.Set(name, Phones); break;
            case "lang": Settings.Set(name, Words.Lang); break;
            case "off": Settings.Set(name, Off); break;
        }
    }
}

// 右键菜单：设置、图鉴、语言、退出
class PixelMenu : PixelWindow
{
    static readonly string[] Gear = { "...##....", ".#.##.#..", "..####...", "###..###.", "###..###.", "..####...", ".#.##.#..", "...##...." };
    static readonly string[] Pages = { "###...###", "#..#.#..#", "#...#...#", "#...#...#", "#...#...#", "###.#.###", "...###..." };
    static readonly string[] Globe = { "..####...", ".#.##.#..", "#..##..#.", "########.", "#..##..#.", "########.", ".#.##.#..", "..####..." };
    static readonly string[] Door = { "######...", "#....#...", "#....#.#.", "#......##", "#....#.#.", "#....#...", "######..." };
    static readonly string[] Right = { "#...", "##..", "###.", "##..", "#..." };
    static readonly string[] Below = { "#####", ".###.", "..#.." };
    static readonly string[] Tick = { "......#", ".....##", "#...##.", "##.##..", ".###...", "..#...." };
    readonly Action settings, book, quit, relabel;
    readonly Point at;
    readonly System.Diagnostics.Stopwatch age = System.Diagnostics.Stopwatch.StartNew();
    bool open, closing, ready;

    public PixelMenu(double dpi, Point at, Action settings, Action book, Action relabel, Action quit) : base(Words.App + " menu", dpi)
    {
        this.at = at; this.settings = settings; this.book = book; this.relabel = relabel; this.quit = quit;
        ShowInTaskbar = false; Topmost = true;
        Wide = 130; High = 86;
    }

    public bool Unfolded { set { open = value; High = open ? 122 : 86; } }

    protected override void OnSourceInitialized(EventArgs e)
    {
        base.OnSourceInitialized(e);
        Native.SetWindowLong(Handle, -20, Native.GetWindowLong(Handle, -20) | 0x80);
        Place();
    }

    // 贴着鼠标，放不下就往上、往左挪
    void Place()
    {
        Redraw();
        var a = WF.Screen.FromPoint(at).WorkingArea;
        int w = Wide * Scale, h = High * Scale;
        MoveTo(Math.Max(a.Left, at.X + w > a.Right ? at.X - w : at.X), Math.Max(a.Top, Math.Min(at.Y, a.Bottom - h)));
    }

    protected override void Paint(Pix g)
    {
        g.Block(Pix.Ink, 0, 0, Wide, High);
        g.Fill(Pix.Paper, 1, 1, Wide - 2, High - 2);
        int y = 3;
        Row(g, Gear, Words.T("设置"), ref y, () => { Shut(); settings(); });
        if (Updates.Now == Updates.Is.Found) g.Block(Pix.Clay, Wide - 13, y - 13, 5, 5);      // 有新版本
        Row(g, Pages, Words.T("图鉴"), ref y, () => { Shut(); book(); });
        Row(g, Globe, "语言 Language", ref y, () => { Unfolded = !open; Place(); });
        g.Map(open ? Below : Right, Pix.Faint, Wide - 12, y - 12);
        if (open)
        {
            Pick(g, "简体中文", "zh", ref y);
            Pick(g, "English", "en", ref y);
        }
        Row(g, Door, Words.T("退出"), ref y, () => { Shut(); quit(); });
    }

    void Row(Pix g, string[] icon, string text, ref int y, Action click)
    {
        var r = new Rectangle(3, y, Wide - 6, 20);
        bool over = Over(r);
        if (over) g.Block(Pix.Clay, r.X, r.Y, r.Width, r.Height);
        g.Map(icon, over ? Pix.White : Pix.Dark, r.X + 6, r.Y + (20 - icon.Length) / 2);
        g.Text(text, over ? Pix.White : Pix.Ink, r.X + 21, r.Y + 4);
        Hot(r, click);
        y += 20;
    }

    void Pick(Pix g, string text, string lang, ref int y)
    {
        var r = new Rectangle(3, y, Wide - 6, 18);
        bool over = Over(r);
        g.Fill(over ? Pix.Light : Pix.Card, r.X, r.Y, r.Width, r.Height);
        g.Text(text, Pix.Ink, r.X + 21, r.Y + 3);
        if (Words.Lang == lang) g.Map(Tick, Pix.Dark, r.X + 8, r.Y + 6);
        Hot(r, () => { Words.Lang = lang; relabel(); });
        y += 18;
    }

    public void Shut() { if (closing) return; closing = true; Close(); }
    protected override void OnClosing(System.ComponentModel.CancelEventArgs e) { closing = true; base.OnClosing(e); }

    // 从任务栏的隐藏图标里打开时，那个小面板收起来会把焦点还给别的窗口。刚打开就失去焦点不算，再要回来
    protected override void OnDeactivated(EventArgs e)
    {
        base.OnDeactivated(e);
        if (age.ElapsedMilliseconds > 700) Shut();
        else if (!closing) Dispatcher.BeginInvoke(new Action(() => { if (!closing) Native.SetForegroundWindow(Handle); }));
    }

    // 点了别处就收起来。打开时按着的那一下不算
    public void Watch()
    {
        bool down = false;
        foreach (int key in new[] { 1, 2, 4 }) if (Native.GetAsyncKeyState(key) < 0) down = true;
        if (!down) { ready = true; return; }
        Native.RECT r;
        var c = WF.Cursor.Position;
        if (ready && Native.GetWindowRect(Handle, out r) && (c.X < r.L || c.X >= r.R || c.Y < r.T || c.Y >= r.B)) Shut();
    }
}

// 有标题栏的窗口：设置和图鉴
abstract class PixelPage : PixelWindow
{
    static readonly string[] Face = { "############", "############", "##.######.##", "##.######.##", "############", "############", ".#.#....#.#.", ".#.#....#.#." };
    protected static readonly string[] Cross = { "#...#", ".#.#.", "..#..", ".#.#.", "#...#" };
    readonly string name;

    protected PixelPage(string name, double dpi) : base(Words.App + " " + Words.T(name), dpi) { this.name = name; }

    public void Open()
    {
        Show();
        var a = WF.Screen.FromPoint(WF.Cursor.Position).WorkingArea;
        MoveTo(a.Left + (a.Width - Wide * Scale) / 2, a.Top + (a.Height - High * Scale) / 2);
        Activate();
    }

    protected override void OnSourceInitialized(EventArgs e) { base.OnSourceInitialized(e); Redraw(); }

    public virtual void Relabel() { Title = Words.App + " " + Words.T(name); Redraw(); }

    protected override void Grip(Point p) { if (p.Y < 20) DragMove(); }

    protected void Frame(Pix g)
    {
        g.Block(Pix.Ink, 0, 0, Wide, High);
        g.Fill(Pix.Paper, 1, 1, Wide - 2, High - 2);
        g.Fill(Pix.Clay, 1, 1, Wide - 2, 18);
        g.Fill(Pix.Light, 1, 1, Wide - 2, 1); g.Fill(Pix.Dark, 1, 17, Wide - 2, 2); g.Fill(Pix.Ink, 1, 19, Wide - 2, 1);
        g.Map(Face, Pix.White, 7, 5);
        g.Text(Words.T(name), Pix.White, 25, 3);
        var x = new Rectangle(Wide - 18, 3, 14, 13);
        if (Over(x)) g.Block(Pix.Dark, x.X, x.Y, x.Width, x.Height);
        g.Map(Cross, Pix.White, x.X + 5, x.Y + 4);
        Hot(x, Close);
    }
}

// 设置窗口
partial class PixelPanel : PixelPage
{
    static readonly int[] Shades = { 0xF0DFC2, 0xF2B632, 0xF0607F, 0x74D0AC, 0x559CE4, 0xA98BE0, 0x4A4F63 };
    static readonly int[] Hats = { 0x2C66AE, 0xCF4058, 0x35997C };
    readonly Choices my;
    readonly Sprite sprite;
    readonly Pet doll = new Pet(1);
    double hue, sat, val;
    string dirty;
    int tab;
    public int Tab { get { return tab; } set { tab = value; int h = tab == 0 ? 238 : tab == 3 ? 194 : tab == 1 ? 120 + Rows * 24 : 216; MoreHigh(ref h); High = h; } }

    // 自己编译时可以另外加标签页；没有加就什么都不做
    partial void MoreTabs(List<string> names);
    partial void MoreHigh(ref int high);
    partial void MorePaint(Pix g);

    public PixelPanel(double dpi, Choices my, Sprite sprite) : base("设置", dpi)
    {
        this.my = my; this.sprite = sprite;
        Wide = 250; Tab = 0;
        doll.SetZones(new List<Zone> { new Zone { L = -500, R = 500, Top = -900, Floor = 0 } });
        doll.Update(1 / 60.0);
        FromColor(my.Phones);
    }

    protected override void Paint(Pix g)
    {
        Frame(g);

        var tabs = new List<string> { "通用", "动作", "外观", "关于" };
        MoreTabs(tabs);
        int step = 237 / tabs.Count;
        for (int i = 0; i < tabs.Count; i++)
        {
            int n = i;
            var r = new Rectangle(8 + i * step, 25, step - 3, 18);
            bool me = Tab == i;
            g.Block(me ? Pix.Ink : Pix.Edge, r.X, r.Y, r.Width, r.Height);
            g.Fill(me ? Pix.Clay : Over(r) ? Pix.White : Pix.Card, r.X + 1, r.Y + 1, r.Width - 2, r.Height - 2);
            g.Center(Words.T(tabs[i]), me ? Pix.White : Pix.Ink, r);
            if (i == 0 && Updates.Now == Updates.Is.Found) g.Block(me ? Pix.White : Pix.Clay, r.Right - 9, r.Y + 4, 5, 5);
            Hot(r, () => Tab = n);
        }
        if (Tab == 0) General(g); else if (Tab == 1) Actions(g); else if (Tab == 2) Looks(g); else if (Tab == 3) About(g); else MorePaint(g);
    }

    int Rows { get { return (Tasks().Count + 2) / 3; } }

    List<string[]> Tasks()
    {
        var list = new List<string[]> {
            new[] { "堆雪人", "snow" }, new[] { "去散步", "walk" }, new[] { "爬窗口", "climb" }, new[] { "滑雪橇", "skate" }, new[] { "跳一跳", "jump" },
            new[] { "打招呼", "wave" }, new[] { "睡一会儿", "sleep" }, new[] { "拔时间", "clock" }, new[] { "听歌", "listen" }, new[] { "写代码", "code" }, new[] { "钓鱼", "fish" }, new[] { "烤棉花糖", "roast" }, new[] { "看书", "read" }, new[] { "放烟花", "party" } };
        if (my.TwoScreens) list.Add(new[] { "去另一屏", "cross" });
        return list;
    }

    void Actions(Pix g)
    {
        if (picking) g.Text(Words.T("启用的动作"), Pix.Faint, 9, 49);
        Button(g, Words.T(picking ? "完成" : "管理"), Wide - 60, 46, 52, 17, true, () => picking = !picking);
        if (picking) Pick(g, Tasks(), 65); else Ask(g, Tasks(), 65);
        int y = 71 + Rows * 24;
        g.Text(Words.T("雪人"), Pix.Faint, 9, y);
        Grid(g, new List<string[]> { new[] { "融化", "melt" }, new[] { "打包", "pack" }, new[] { "展开", "unpack" } }, y + 15);
    }

    // 选哪些动作它可以自己做：亮的会做，灰的不会
    bool picking;
    void Pick(Pix g, List<string[]> list, int top)
    {
        for (int i = 0; i < list.Count; i++)
        {
            string what = list[i][1];
            var r = new Rectangle(8 + i % 3 * 79, top + i / 3 * 24, 76, 21);
            bool on = my.Ok(what);
            g.Block(on ? Pix.Ink : Pix.Edge, r.X, r.Y, r.Width, r.Height);
            g.Fill(on ? Pix.Clay : Over(r) ? Pix.White : Pix.Card, r.X + 1, r.Y + 1, r.Width - 2, r.Height - 2);
            g.Center(Words.T(list[i][0]), on ? Pix.White : Pix.Faint, r);
            Hot(r, () => Set(my.Flip(what)));
        }
    }

    // 点一下就做。启用的底边是橙色，没启用的灰着，点了也会做
    void Ask(Pix g, List<string[]> list, int top)
    {
        for (int i = 0; i < list.Count; i++)
        {
            string what = list[i][1];
            var r = new Rectangle(8 + i % 3 * 79, top + i / 3 * 24, 76, 21);
            bool on = my.Ok(what), hot = Over(r);
            int low = Down(r) ? 1 : 0;                        // 按下去矮一格
            g.Block(on || hot ? Pix.Ink : Pix.Edge, r.X, r.Y, r.Width, r.Height);
            g.Fill(on ? Pix.Clay : Pix.Edge, r.X + 1, r.Y + 1, r.Width - 2, r.Height - 2);
            g.Fill(on || hot ? Pix.White : Pix.Card, r.X + 1, r.Y + 1 + low, r.Width - 2, r.Height - 4);
            g.Center(Words.T(list[i][0]), on || hot ? Pix.Ink : Pix.Faint, new Rectangle(r.X, r.Y + low, r.Width, r.Height - 2));
            Hot(r, () => my.Do(what));
        }
    }

    void Grid(Pix g, List<string[]> list, int top)
    {
        for (int i = 0; i < list.Count; i++)
        {
            string what = list[i][1];
            Button(g, Words.T(list[i][0]), 8 + i % 3 * 79, top + i / 3 * 24, 76, 21, my.Can(what), () => my.Do(what));
        }
    }

    // 现在的样子
    void Portrait(Pix g)
    {
        g.Block(Pix.Ink, 8, 49, 84, 80);
        g.Fill(Pix.C(0x8FA3B5), 9, 50, 82, 78); g.Fill(Pix.C(0x7C90A3), 9, 116, 82, 12);
        doll.Hat = my.Hat; doll.Phones = 1;
        var small = new RenderTargetBitmap(40, 38, 96, 96, System.Windows.Media.PixelFormats.Pbgra32);
        Art.Render(small, 40, 66, d => Art.DrawPet(d, sprite, doll));
        var p = new int[40 * 38];
        small.CopyPixels(p, 160, 0);
        for (int i = 0; i < p.Length; i++) if (p[i] != 0) g.Fill(Color.FromArgb(p[i]), 10 + i % 40 * 2, 54 + i / 40 * 2, 2, 2);
    }

    void About(Pix g)
    {
        Portrait(g);
        g.Text(Words.App, Pix.Ink, 103, 53);
        var facts = new[] { "版本", Updates.Show(Updates.Mine), "作者", "Trttr", "许可证", "GPL v3" };
        int wide = Math.Max(g.Wide(Words.T("版本")), Math.Max(g.Wide(Words.T("作者")), g.Wide(Words.T("许可证")))) + 10;
        for (int i = 0; i < 3; i++)
        {
            g.Text(Words.T(facts[i * 2]), Pix.Faint, 103, 75 + i * 18);
            g.Text(facts[i * 2 + 1], Pix.Ink, 103 + wide, 75 + i * 18);
        }
        Button(g, Words.T("项目主页"), 8, 137, 115, 21, true, () => Visit(Updates.Web));
        Button(g, Words.T("反馈问题"), 127, 137, 115, 21, true, () => Visit(Updates.Web + "/issues"));
        Small(Words.T("非官方作品，与 Anthropic 无关。"), Pix.Faint, 10, 166);
        Small(Words.T("形象基于 Clawd，归 Anthropic 所有。"), Pix.Faint, 10, 177);
    }

    static void Visit(string page) { try { System.Diagnostics.Process.Start(page); } catch (Exception) { } }      // 没装浏览器

    void Looks(Pix g)
    {
        Portrait(g);
        g.Text(Words.T("大小"), Pix.Faint, 101, 50);
        var names = new[] { "迷你", "小", "中", "大" };
        for (int i = 0; i < 4; i++)
        {
            int n = i + 1;
            var r = new Rectangle(100 + i * 36, 65, 33, 19);
            Choice(g, r, my.Size == n, () => { my.Size = n; Set("size"); });
            g.Center(Words.T(names[i]), my.Size == n ? Pix.White : Pix.Ink, r);
        }
        g.Text(Words.T("帽子"), Pix.Faint, 101, 92);
        for (int i = 0; i < 4; i++)
        {
            int n = i == 3 ? -1 : i;
            var r = new Rectangle(100 + i * 36, 107, 33, 19);
            Choice(g, r, my.Hat == n, () => { my.Hat = n; Set("hat"); });
            if (n < 0) g.Map(Cross, my.Hat == n ? Pix.White : Pix.Faint, r.X + 14, r.Y + 7);
            else { g.Fill(Pix.Ink, r.X + 8, r.Y + 4, 17, 11); g.Fill(Pix.C(Hats[n]), r.X + 9, r.Y + 5, 15, 9); }
        }

        g.Text(Words.T("耳机颜色"), Pix.Faint, 9, 135);
        for (int i = 0; i < Shades.Length; i++)
        {
            Color c = Pix.C(Shades[i]);
            var r = new Rectangle(82 + i * 23, 133, 20, 16);
            bool me = my.Phones.R == c.R && my.Phones.G == c.G && my.Phones.B == c.B;
            g.Block(me ? Pix.Ink : Over(r) ? Pix.Clay : Pix.Edge, r.X, r.Y, r.Width, r.Height);
            g.Fill(me ? Pix.White : Pix.Paper, r.X + 1, r.Y + 1, 18, 14);
            g.Fill(c, r.X + 3, r.Y + 3, 14, 10);
            Hot(r, () => { my.Phones = Tint.FromRgb(c.R, c.G, c.B); FromColor(my.Phones); Set("phones"); });
        }

        // 自定义：左边选深浅，右边选颜色
        g.Text(Words.T("自定义"), Pix.Faint, 9, 154);
        const int n1 = 26, n2 = 6, k = 6;
        var box = new Rectangle(82, 154, n1 * k, n2 * k);
        g.Block(Pix.Ink, box.X - 1, box.Y - 1, box.Width + 2, box.Height + 2);
        for (int i = 0; i < n1; i++)
            for (int j = 0; j < n2; j++) g.Fill(Hsv(hue, i / (n1 - 1.0), 1 - j / (n2 - 1.0) * .9), box.X + i * k, box.Y + j * k, k, k);
        Mark(g, box.X + (int)Math.Round(sat * (n1 - 1)) * k, box.Y + (int)Math.Round((1 - val) / .9 * (n2 - 1)) * k, k, k);
        Hot(box, null).Drag = (x, y) => { sat = x / k / (n1 - 1.0); val = 1 - y / k / (n2 - 1.0) * .9; Mixed(); };

        var bar = new Rectangle(82, 196, n1 * k, 10);
        g.Block(Pix.Ink, bar.X - 1, bar.Y - 1, bar.Width + 2, bar.Height + 2);
        for (int i = 0; i < n1; i++) g.Fill(Hsv(i * 360.0 / n1, .8, 1), bar.X + i * k, bar.Y, k, bar.Height);
        Mark(g, bar.X + (int)Math.Round(hue / 360 * n1) % n1 * k, bar.Y, k, bar.Height);
        Hot(bar, null).Drag = (x, y) => { hue = x / k * 360.0 / n1; if (sat < .1) sat = .6; if (val < .2) val = .9; Mixed(); };
        g.Block(Pix.Ink, 9, 172, 34, 34);
        g.Fill(Color.FromArgb(my.Phones.R, my.Phones.G, my.Phones.B), 10, 173, 32, 32);
    }

    static void Mark(Pix g, int x, int y, int w, int h)
    {
        g.Fill(Pix.Ink, x - 2, y - 2, w + 4, 1); g.Fill(Pix.Ink, x - 2, y + h + 1, w + 4, 1); g.Fill(Pix.Ink, x - 2, y - 2, 1, h + 4); g.Fill(Pix.Ink, x + w + 1, y - 2, 1, h + 4);
        g.Fill(Pix.White, x - 1, y - 1, w + 2, 1); g.Fill(Pix.White, x - 1, y + h, w + 2, 1); g.Fill(Pix.White, x - 1, y - 1, 1, h + 2); g.Fill(Pix.White, x + w, y - 1, 1, h + 2);
    }

    void Choice(Pix g, Rectangle r, bool me, Action click)
    {
        g.Block(me ? Pix.Ink : Pix.Edge, r.X, r.Y, r.Width, r.Height);
        g.Fill(me ? Pix.Clay : Over(r) ? Pix.Card : Pix.White, r.X + 1, r.Y + 1, r.Width - 2, r.Height - 2);
        Hot(r, click);
    }

    void General(Pix g)
    {
        int more = my.Remind ? 22 : 0;                        // 打开时多一行：从几点到几点
        Toggle(g, 50, "早睡提醒", my.Remind, () => { my.Remind = !my.Remind; Set("remind"); }, more);
        if (my.Remind)
        {
            int x = Clock(g, 16, 72, "从", my.From, by => { my.From = Turn(my.From, by, my.To); Set("from"); });
            Clock(g, x + 10, 72, "到", my.To, by => { my.To = Turn(my.To, by, my.From); Set("to"); });
        }
        Toggle(g, 78 + more, "跟听音乐", my.Tune, () => { my.Tune = !my.Tune; Set("tune"); });
        Toggle(g, 106 + more, "不乱走", my.Calm, () => { my.Calm = !my.Calm; Set("calm"); });
        Toggle(g, 134 + more, "开机启动", my.Startup, () => { my.Startup = !my.Startup; Set("startup"); });
        int y = 162 + more;
        Toggle(g, y, "检查更新", my.Updates, () => { my.Updates = !my.Updates; Set("update"); }, 22);
        g.Text(Updates.Show(Updates.Mine), Pix.Faint, 16 + g.Wide(Words.T("检查更新")) + 8, y + 6);
        Button(g, Words.T("更新日志"), 16, y + 23, 98, 19, true, () => my.Do("log"));
        var now = Updates.Now;
        string say = now == Updates.Is.Found ? Words.T("更新到") + " " + Updates.Show(Updates.Next)
            : Words.T(now == Updates.Is.Checking ? "检查中" : now == Updates.Is.Loading ? "下载中" : now == Updates.Is.Latest ? "已是最新" : now == Updates.Is.Failed ? "连接失败" : "立即检查");
        Button(g, say, Wide - 114, y + 23, 98, 19, now != Updates.Is.Checking && now != Updates.Is.Loading, () => my.Do("update"));
        if (now == Updates.Is.Found) g.Block(Pix.Clay, Wide - 23, y + 26, 5, 5);
    }

    // 每点一下半小时，转一圈回来；跳过和另一头一样的时间
    static int Turn(int now, int by, int other)
    {
        do now = (now + by * 30 + 1440) % 1440; while (now == other);
        return now;
    }

    static readonly string[] Less = { "..#", ".##", "###", ".##", "..#" }, More = { "#..", "##.", "###", "##.", "#.." };

    // 「从 < 23:00 >」，返回右边界
    int Clock(Pix g, int x, int y, string label, int minutes, Action<int> turn)
    {
        string s = Words.T(label);
        g.Text(s, Pix.Faint, x, y + 3);
        x += g.Wide(s) + 5;
        g.Block(Pix.Ink, x, y, 66, 18);
        g.Fill(Pix.Paper, x + 1, y + 1, 64, 16);
        g.Center(string.Format("{0:00}:{1:00}", minutes / 60, minutes % 60), Pix.Ink, new Rectangle(x, y, 66, 18));
        for (int i = 0; i < 2; i++)
        {
            int by = i * 2 - 1;
            var r = new Rectangle(x + 1 + i * 49, y + 1, 15, 16);
            g.Fill(Over(r) ? Pix.Clay : Pix.Card, r.X, r.Y, r.Width, r.Height);
            g.Map(i == 0 ? Less : More, Over(r) ? Pix.White : Pix.Dark, r.X + 6, r.Y + 6);
            Hot(r, () => turn(by));
        }
        return x + 66;
    }

    void Toggle(Pix g, int y, string name, bool on, Action click, int more = 0)
    {
        var r = new Rectangle(8, y, Wide - 16, 24 + more);
        g.Block(Over(r) ? Pix.Clay : Pix.Edge, r.X, r.Y, r.Width, r.Height);
        g.Fill(Pix.White, r.X + 1, r.Y + 1, r.Width - 2, r.Height - 2);
        g.Text(Words.T(name), Pix.Ink, r.X + 8, r.Y + 6);
        int sx = r.Right - 32, sy = r.Y + 5;
        g.Block(Pix.Ink, sx, sy, 25, 13);
        g.Fill(on ? Pix.Clay : Pix.Edge, sx + 1, sy + 1, 23, 11);
        g.Block(Pix.Ink, on ? sx + 12 : sx, sy, 13, 13);
        g.Fill(Pix.White, (on ? sx + 12 : sx) + 1, sy + 1, 11, 11);
        Hot(r, click);
    }

    void Set(string name) { my.Changed(name); dirty = name; }
    void Mixed() { Color c = Hsv(hue, sat, val); my.Phones = Tint.FromRgb(c.R, c.G, c.B); Set("phones"); }
    protected override void Released() { if (dirty != null) my.Save(dirty); dirty = null; }      // 松手才存，拖的时候不反复写文件

    void FromColor(Tint t)
    {
        Color c = Color.FromArgb(t.R, t.G, t.B);
        int max = Math.Max(c.R, Math.Max(c.G, c.B)), min = Math.Min(c.R, Math.Min(c.G, c.B));
        hue = c.GetHue(); sat = max == 0 ? 0 : 1 - (double)min / max; val = Math.Max(.1, max / 255.0);
    }

    static Color Hsv(double h, double s, double v)
    {
        double f = h / 60 % 6; int i = (int)f; f -= i;
        double p = v * (1 - s), q = v * (1 - s * f), t = v * (1 - s * (1 - f));
        double r = i == 0 || i == 5 ? v : i == 1 ? q : i == 4 ? t : p, g = i == 1 || i == 2 ? v : i == 0 ? t : i == 3 ? q : p, b = i == 3 || i == 4 ? v : i == 2 ? t : i == 5 ? q : p;
        return Color.FromArgb((int)(r * 255), (int)(g * 255), (int)(b * 255));
    }
}

using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Windows;
using System.Windows.Media;
using System.Windows.Media.Imaging;

// 真像素绘制：先画到低分辨率画布（2 个 svg 单位 = 1 个像素），再整数倍放大。
// 所有位置都用 Q() 对齐到像素格；每样东西只用 2~3 个平涂色阶。
static partial class Art
{
    public const double Cell = 2;

    static readonly Dictionary<char, Brush> Pal = new Dictionary<char, Brush> {
        { 'K', B("#3A4048") }, { 'k', B("#565E68") }, { 'J', B("#262A31") },
        { 'O', B("#F2923C") }, { 'o', B("#C4601A") }, { 'b', B("#7A5236") },
        { 'G', B("#A9B5C9") }, { 'E', B("#74829B") },
        { 'p', B("#F6F8FF") }, { 's', B("#BCCBE6") },
        { 'e', B("#E6F3FD") }, { 'f', B("#C6E0F4") }, { 'h', B("#F0607F") }, { 'z', B("#559CE4") }, { 'y', B("#F2B632") } };
    static readonly Brush[][] Cloth = {                       // 0 最亮 1 亮 2 主色 3 暗
        new[] { B("#A6CDF6"), B("#559CE4"), B("#2C66AE"), B("#154082") },
        new[] { B("#FBBDC1"), B("#F07F88"), B("#CF4058"), B("#932A42") },
        new[] { B("#B4EAD3"), B("#74D0AC"), B("#35997C"), B("#216556") },
        new[] { B("#8A8790"), B("#625F69"), B("#45434C"), B("#2B2930") } };
    static readonly Brush White = B("#FFFFFF"),
        FlakeBlue = B("#B4CDF2"), Water = B("#9CC6F0"), HatShadow = B("#50401028");

    // 桌宠的毛线帽：三个独立部件，各自位移
    static readonly string[] HatPom = { ".0001.", "000011", "000011", "000112", ".1112." };
    static readonly string[] HatDome = {
        "....22222222....",
        "..112222222233..",
        ".11222322232233.",
        ".12222222222233.",
        ".12322232223233." };
    static readonly string[] HatCuff = {
        "112112112112112112",
        "112112112112112112",
        "333333333333333333" };
    static readonly string[][] Hats = {
        new[] { "...pps....", "..122223..", ".12222223.", ".12222223.", "pppppppppp" },
        new[] { "..kkKKKJ..", "..kkKKKJ..", "..kkKKKJ..", "..112223..", "kkkKKKKKJJ" },
        new[] { "..GGGGEE..", "..GGGGEE..", ".GGGGGGEE.", ".GGGGGGEE.", "GGGGGGGGEE" } };
    static readonly string[] EyesMap = { "K..K", "K..K" };
    static readonly string[] NoseMap = { "OOOo" };
    static readonly string[] ButtonsMap = { "K", ".", ".", "K" };
    // 雪人：矮墩墩的两层身子加一个方脑袋，a 最亮 d 最暗
    static readonly string[] BodyMap = {
        "....aaaaaabbcc....",
        "...aaaaaaabbccc...",
        "...aaaaaaabbccc...",
        "...aaaaaabbbccc...",
        "...bbbbbbbcccdd...",
        "..aaaaaaaabbbccc..",
        ".aaaaaaaaabbbcccc.",
        ".aaaaaaaaabbbcccc.",
        ".aaaaaaaabbbbcccc.",
        ".bbbbbbbbbcccccdd.",
        "aaaaaaaaabbbbbcccc",
        "aaaaaaaabbbbbccccc",
        "bbbbbbbbbbccccccdd" };
    static readonly string[] HeadMap = {
        "..aaaaabb.",
        ".aaaaaabbc",
        "aaaaaaabbc",
        "aaaaaaabbc",
        "aaaaaaabbc",
        "aaaaaabbcc",
        "aaaaabbbcc",
        ".bbbbbccc." };
    static readonly Brush[] Tone = { B("#E6F3FD"), B("#C6E0F4"), B("#9FC4E4"), B("#789FCB") };
    static readonly string[] TwigMap = { "b.b....", ".bb....", "...b...", "....bb.", "......b" };
    static readonly string[] ScarfMap = { "122222222223", "233333333333", ".......122..", ".......122..", ".......2.3.." };
    static readonly string[][] ZMaps = {                      // 越飘越大
        new[] { "zzzz", "..z.", ".z..", "zzzz" },
        new[] { "zzzzz", "...z.", "..z..", ".z...", "zzzzz" } };
    static readonly string[] StarMap = { ".y.", "yyy", ".y." };
    static readonly string[] AskMap = { ".yyy.", "yy.yy", "...yy", "..yy.", "..y..", ".....", "..y.." };
    static readonly Brush AskEdge = B("#5A3A12");
    // 耳机：深色头梁，两边各一个描边的圆盘耳罩。0 高光 1 主色 2 暗 3 头梁和描边 4 头梁亮边。第二张是不戴帽子时用的
    static readonly string[] PhonesMap = {
        "........3344443333........",
        "......33333333333333......",
        ".....333..........333.....",
        "....333............333....",
        "...3333............3333...",
        ".3333................3333.",
        "300113..............300113",
        "301113..............301113",
        "311113..............311113",
        "311123..............311123",
        "311223..............311223",
        ".3333................3333." };
    static readonly string[] BarePhonesMap = {
        "........3444433333........",
        "......33333333333333......",
        ".333333333333333333333333.",
        "300113..............300113",
        "301113..............301113",
        "311113..............311113",
        "311123..............311123",
        "311223..............311223",
        ".3333................3333." };
    static Brush[] Shell = { B("#FFFFFF"), B("#F0DFC2"), B("#CDB491"), B("#2E3242"), B("#666E90") };
    static readonly string[][] NoteMaps = {
        new[] { "..z..", "..zz.", "..z.z", ".zz..", "zzz..", ".z..." },
        new[] { ".yyyyy", ".y...y", ".y...y", "yy..yy", "yy..yy" } };
    static readonly string[] HeartMap = { "h.h", "hhh", ".h." };

    static Brush B(string hex)
    {
        var b = new SolidColorBrush((Color)ColorConverter.ConvertFromString(hex)); b.Freeze(); return b;
    }

    public static double Q(double v) { return Math.Floor(v / Cell + .5) * Cell; }

    // 画到低分辨率画布；(ox, oy) 是原点在画布里的位置（svg 单位）
    public static void Render(RenderTargetBitmap target, double ox, double oy, Action<DrawingContext> paint)
    {
        var v = new DrawingVisual();
        RenderOptions.SetEdgeMode(v, EdgeMode.Aliased);
        using (var dc = v.RenderOpen())
        {
            dc.PushTransform(new ScaleTransform(1 / Cell, 1 / Cell));
            dc.PushTransform(new TranslateTransform(ox, oy));
            paint(dc);
        }
        target.Clear();
        target.Render(v);
    }

    // 翻跟头：绕 (cx, cy) 逐像素旋转。每格只取原图的一个像素，不混色，边缘保持硬边
    public static BitmapSource Rotate(BitmapSource src, int degrees, double cx, double cy)
    {
        if (degrees == 0) return src;
        int w = src.PixelWidth, h = src.PixelHeight;
        int[] a = new int[w * h], b = new int[w * h];
        src.CopyPixels(a, w * 4, 0);
        double t = degrees * Math.PI / 180, cos = Math.Cos(t), sin = Math.Sin(t);
        int n = degrees % 90 == 0 ? 1 : 4;                    // 斜着转：先把轮廓补圆滑放大四倍再取样，边上不缺口不冒刺，颜色一个不多
        if (n > 1) a = Double(Double(a, w, h), w * 2, h * 2);
        for (int y = 0; y < h; y++)
            for (int x = 0; x < w; x++)
            {
                double dx = x + .5 - cx, dy = y + .5 - cy;
                int sx = (int)Math.Floor((cx + dx * cos + dy * sin) * n), sy = (int)Math.Floor((cy - dx * sin + dy * cos) * n);
                if (sx >= 0 && sx < w * n && sy >= 0 && sy < h * n) b[y * w + x] = a[sy * w * n + sx];
            }
        return BitmapSource.Create(w, h, 96, 96, PixelFormats.Pbgra32, null, b, w * 4);
    }

    // 放大两倍，斜边按邻居补角（Scale2x），只用原有的颜色
    static int[] Double(int[] a, int w, int h)
    {
        var b = new int[w * h * 4];
        for (int y = 0; y < h; y++)
            for (int x = 0; x < w; x++)
            {
                int i = y * w + x, c = a[i], up = y > 0 ? a[i - w] : 0, dn = y < h - 1 ? a[i + w] : 0, lf = x > 0 ? a[i - 1] : 0, rt = x < w - 1 ? a[i + 1] : 0;
                int o = y * 4 * w + x * 2, q = o + w * 2;
                bool mix = up != dn && lf != rt;
                b[o] = mix && lf == up ? lf : c; b[o + 1] = mix && up == rt ? rt : c;
                b[q] = mix && lf == dn ? lf : c; b[q + 1] = mix && dn == rt ? rt : c;
            }
        return b;
    }

    static int[] small = new int[0], line = new int[0];       // 放大时用的，反复用，只会变大。只在界面线程里用

    // 逐像素放大 n 倍，每个像素都是硬边方块。old 是上次返回的那张，大小没变就直接改它，不再新建
    public static WriteableBitmap Enlarge(BitmapSource src, int n, double dpi, WriteableBitmap old = null)
    {
        int w = src.PixelWidth, h = src.PixelHeight, W = w * n;
        if (small.Length < w * h) small = new int[w * h];
        if (line.Length < W) line = new int[W];
        src.CopyPixels(small, w * 4, 0);
        var r = old != null && old.PixelWidth == W && old.PixelHeight == h * n && old.DpiX == dpi ? old : new WriteableBitmap(W, h * n, dpi, dpi, PixelFormats.Pbgra32, null);
        r.Lock();
        try
        {
            IntPtr to = r.BackBuffer;
            for (int y = 0; y < h; y++)
            {
                for (int x = 0, o = 0; x < w; x++)
                {
                    int c = small[y * w + x];                 // 透明的也要写，上一帧的像素还留在里面
                    for (int i = 0; i < n; i++) line[o++] = c;
                }
                for (int j = 0; j < n; j++) { Marshal.Copy(line, 0, to, W); to += r.BackBufferStride; }
            }
            r.AddDirtyRect(new Int32Rect(0, 0, W, h * n));
        }
        finally { r.Unlock(); }
        return r;
    }

    static void Map(DrawingContext dc, string[] m, double cx, double cy, int cloth, bool flip)
    {
        int w = m[0].Length;
        double x0 = Q(cx - w * Cell / 2), y0 = Q(cy - m.Length * Cell / 2);
        for (int r = 0; r < m.Length; r++)
            for (int c = 0; c < w; c++)
            {
                char ch = m[r][flip ? w - 1 - c : c];
                if (ch == '.') continue;
                Brush b = ch <= '3' ? Cloth[cloth][ch - '0'] : Pal[ch];
                dc.DrawRectangle(b, null, new Rect(x0 + c * Cell, y0 + r * Cell, Cell, Cell));
            }
    }

    static string[] MapOf(Item it, SnowScene s)
    {
        switch (it)
        {
            case Item.Eyes: return EyesMap;
            case Item.Nose: return NoseMap;
            case Item.Buttons: return ButtonsMap;
            case Item.Scarf: return ScarfMap;
            case Item.Hat: return Hats[s.HatKind];
            default: return TwigMap;
        }
    }

    // ---------- 桌宠：部件来自 pet.svg，只做整像素位移 ----------
    public static void DrawPet(DrawingContext dc, Sprite s, Pet p)
    {
        if (p.Loosed) SpinSled(dc, Q(p.SledX - p.X), Q(p.SledTop - p.Y), p.SledDir, p.SledA);                // 撞飞的雪橇，在身后
        if (p.SledPuff >= 0) DrawSledPuff(dc, p);
        if (p.Stars) Stars(dc, p, false);
        if (p.Wind >= 0) DrawWind(dc, p);
        if (p.Pool > 0) DrawPool(dc, p);
        if (p.Rod > 0) DrawRod(dc, p);
        if (p.Logs > 0 || p.Out >= 0) DrawFire(dc, p);
        if (p.Stick > 0) DrawStick(dc, p);
        if (p.Match > 0) DrawMatch(dc, s, p);
        if (p.Chair) DrawChair(dc, p);
        double hop = Q(p.Hop);
        if (hop > 0) dc.PushTransform(new TranslateTransform(0, -hop));
        if (p.Catch != null && p.CatchBack) DrawCatch(dc, s, p);
        if (p.InBed) DrawBed(dc, s, p); else if (p.Grime > 0) DrawGrimy(dc, s, p); else DrawFigure(dc, s, p);
        if (p.Lap > 0)                                        // 蹦起来时键盘留在地上，窗口被头顶着往上走
        {
            if (hop > 0) dc.Pop();
            DrawKeys(dc, p);
            if (hop > 0) dc.PushTransform(new TranslateTransform(0, -hop));
            if (p.Thought >= 0) DrawThought(dc, p);
        }
        if (p.Both > 0) DrawGrip(dc, s, p);
        if (p.Catch != null && !p.CatchBack) DrawCatch(dc, s, p);
        if (p.Tuck != 0) DrawTuck(dc, s, p);
        if (p.Lens > 0 || p.Paw) DrawLens(dc, s, p);
        if (p.Book > 0) DrawBook(dc, s, p);
        if (p.Twig > 0) DrawTwig(dc, p);
        if (p.AtMouth) DrawMallow(dc, p, Math.Round(p.BedSide * p.TipX / Cell), Math.Round(p.TipY / Cell));
        if (p.Broke >= 0) DrawBroken(dc, p);
        if (p.Bam >= 0) DrawBam(dc, p);
        if (p.Poof >= 0) DrawChairPuff(dc, p);
        if (hop > 0) dc.Pop();
        if (p.Stars) Stars(dc, p, true);
        foreach (var b in p.Bits)
            if (b.Ribbon) DrawRibbon(dc, b);
            else if (b.Ember) Dot(dc, b.Age < b.Life * .5 ? Flame['y'] : Flame['o'], b.X, b.Y);
            else if (b.Smoke) DrawSmoke(dc, b);
            else if (b.Bubble) DrawBubble(dc, b);
            else if (b.Sweat)
            {
                dc.DrawRectangle(Pal['z'], null, new Rect(Q(b.X), Q(b.Y), Cell, Cell * 2));
                dc.DrawRectangle(Water, null, new Rect(Q(b.X), Q(b.Y) - Cell, Cell, Cell));
            }
            else if (b.Note) Map(dc, NoteMaps[b.Kind], b.X + Math.Sin(b.Age * 5) * 3, b.Y, 0, false);
            else if (b.Dust) dc.DrawRectangle(b.White ? White : FlakeBlue, null, new Rect(Q(b.X), Q(b.Y), Cell, Cell));
            else Map(dc, !b.Z ? HeartMap : ZMaps[b.Age < 2 ? 0 : 1], b.X, b.Y, 0, false);
        if (p.Phones > 0 && p.Phones < 1) DrawPutOn(dc, p);
        if (p.Puzzled) DrawAsk(dc, p.Grabbed - 2, -74);
        if (p.Shiver >= 0) DrawShiver(dc, p);
        if (p.Wonder >= 0) DrawWonder(dc, p);
        if (p.Baffled >= 0) DrawAsk(dc, p.Baffled, p.Hat >= 0 ? -76 : -52);
        if (p.Smack >= 0 && p.Smack < .15) DrawSmack(dc, p.Smack);
    }

    // 换耳罩颜色：亮面和暗面由主色推出来
    public static void PaintPhones(Color c)
    {
        Shell[0] = Mix(c, Colors.White, .7); Shell[1] = Mix(c, c, 0); Shell[2] = Mix(c, Color.FromRgb(40, 24, 48), .28);
    }

    static Brush Mix(Color a, Color b, double k)
    {
        var s = new SolidColorBrush(Color.FromRgb((byte)(a.R + (b.R - a.R) * k), (byte)(a.G + (b.G - a.G) * k), (byte)(a.B + (b.B - a.B) * k)));
        s.Freeze();
        return s;
    }

    // brim 是帽檐下沿（不戴帽子时是头顶往下 4）。耳罩挂在眼睛两边
    static void DrawPhones(DrawingContext dc, Pet p, double cx, double brim)
    {
        var m = p.Hat >= 0 ? PhonesMap : BarePhonesMap;
        double x0 = Q(cx) - 13 * Cell, y0 = Q(brim) - (p.Hat >= 0 ? 9 : 5) * Cell;
        for (int r = 0; r < m.Length; r++)
            for (int c = 0; c < 26; c++)
                if (m[r][c] != '.') dc.DrawRectangle(Shell[m[r][c] - '0'], null, new Rect(x0 + c * Cell, y0 + r * Cell, Cell, Cell));
    }

    // 从手边举到头顶，再往下扣到头上
    static void DrawPutOn(DrawingContext dc, Pet p)
    {
        double a = Math.Min(1, p.Phones * 2), b = Math.Max(0, p.Phones * 2 - 1);
        double head = -28;
        double x = Q(p.PhonesSide * 28 * (1 - a)), y = Q((-22) * (1 - a) + (head - 22) * a + 22 * b * b);
        DrawPhones(dc, p, x, y);
    }

    // ---------- 写代码 ----------
    static readonly Brush[] Ink = { B("#1D2330"), B("#6FB7F0"), B("#F2A65A"), B("#8FD694"), B("#D9DEE8"), B("#C08BE8"), B("#D23B45"), B("#FFF3EC"), B("#D97757"), B("#4A5468"), B("#3F9A62") };     // 0 底色 1~5 代码 6 失败的红 7 字 8 提示符 9 边框 10 成功的绿
    static readonly int[][] CodeLines = {                     // 缩进，然后是（长度，颜色）一段一段
        new[] { 0, 4, 5, 6, 1, 3, 4 }, new[] { 2, 3, 5, 5, 4, 4, 2 }, new[] { 2, 6, 1, 8, 3 }, new[] { 4, 5, 4, 3, 2 },
        new[] { 4, 3, 5, 7, 1, 2, 4 }, new[] { 2, 9, 4 }, new[] { 2, 5, 5, 4, 2 }, new[] { 0, 3, 4 }, new[] { 0, 4, 5, 8, 1 },
        new[] { 2, 4, 1, 3, 4, 5, 3 }, new[] { 4, 6, 5, 3, 2 }, new[] { 4, 7, 4, 5, 3 }, new[] { 2, 3, 5 } };
    static readonly string[] BuildMap = {                     // > build
        "#......#.......#.#...#", ".#.....#.........#...#", "..#....###.#.#.#.#.###", ".#.....#.#.#.#.#.#.#.#", "#......###.###.#.#.###" };
    static readonly int[] BuildEnds = { 5, 11, 15, 17, 19, 22 };      // 敲到第几个字母时露出多少格
    static readonly string[] CrossMap = { "##...##", "###.###", ".#####.", "..###..", ".#####.", "###.###", "##...##" };
    static readonly string[] TickMap = { ".......##", "......###", "##...###.", "###.###..", ".#####...", "..###....", "...#....." };
    static readonly string[] CloudMap = {
        "...###..####.....", "..#ooo##oooo#....", ".#oooooooooooo#..", ".#ooooooooooooo#.",
        "#ooooooooooooooo#", "#ooooooooooooooo#", "#ooooooooooooooo#", ".#oooooooooooooo#",
        "#ooooooooooooooo#", "#oooooooooooooo#.", ".#ooooooooooooo#.", "..###oooo##ooo#..",
        ".....####..###..." };
    static readonly string[] BulbMap = { "..eee..", ".eyyye.", "eywyyye", "eyyyyye", ".eyyye.", "..eye..", "..ggg..", "..ggg.." };
    static readonly Brush BulbInk = B("#FFD23A"), BulbEdge = B("#C98A12"), BulbOff = B("#D9DEE8"), BulbOffEdge = B("#8A93A3"), BulbCap = B("#6B7484");

    // 头边的思考泡泡：先冒两个小圆点，再冒出一朵云。里面三个点轮着出，想到了就换成亮起来的灯泡
    static void DrawThought(DrawingContext dc, Pet p)
    {
        double top = p.Hat >= 0 ? -29 : p.Phones > 0 ? -23 : -20;
        int d = p.ThoughtSide;
        Action<Brush, double, double, double, double> put = (b, x, y, wide, high) => Box(dc, b, d > 0 ? x : -x - wide, y, wide, high);
        put(FishEdge, 12, top + 5, 2, 2);
        if (p.Thought < .1) return;
        put(FishEdge, 15, top + 1, 3, 4); put(FishEdge, 14, top + 2, 5, 2); put(White, 15, top + 2, 3, 2);
        if (p.Thought < .2) return;
        const int w = 17, h = 13;
        double x0 = d > 0 ? 19 : -19 - w, y0 = top - h - (p.Idea >= 0 && p.Idea < .12 ? 1 : 0);
        for (int r = 0; r < CloudMap.Length; r++)
            for (int c = 0; c < w; c++) if (CloudMap[r][c] != '.') Box(dc, CloudMap[r][c] == '#' ? FishEdge : White, x0 + c, y0 + r, 1, 1);
        if (p.Idea < 0)
        {
            int n = ((int)((p.Thought - .2) / .28) + 1) % 4;
            for (int i = 0; i < n; i++) Box(dc, FishEdge, x0 + 3 + i * 4, y0 + 5, 2, 2);
            return;
        }
        bool lit = p.Idea > .14;
        for (int r = 0; r < BulbMap.Length; r++)
            for (int c = 0; c < 7; c++)
            {
                char ch = BulbMap[r][c];
                if (ch != '.') Box(dc, ch == 'g' ? BulbCap : ch == 'e' ? lit ? BulbEdge : BulbOffEdge : ch == 'w' ? White : lit ? BulbInk : BulbOff, x0 + 5 + c, y0 + 2 + r, 1, 1);
            }
        if (!lit) return;
        double far = (int)(p.Idea / .16) % 2;                 // 泡泡外面一圈小短线，一长一短地闪
        Box(dc, RayInk, x0 + w / 2, y0 - 3 - far, 1, 2);
        Box(dc, RayInk, x0 + 1 - far, y0 - 1 - far, 1, 1); Box(dc, RayInk, x0 - far, y0 - 2 - far, 1, 1);
        Box(dc, RayInk, x0 + w - 2 + far, y0 - 1 - far, 1, 1); Box(dc, RayInk, x0 + w - 1 + far, y0 - 2 - far, 1, 1);
        if (d > 0) Box(dc, RayInk, x0 + w + 1 + far, y0 + h / 2, 2, 1); else Box(dc, RayInk, x0 - 3 - far, y0 + h / 2, 2, 1);
    }

    static readonly Brush[] RibbonInk = { B("#F7B928"), B("#F0607F"), B("#74D0AC"), B("#559CE4"), B("#A98BE0") };

    // 一片彩带：边落边左右晃，一会儿横一会儿竖
    static void DrawRibbon(DrawingContext dc, Bit b)
    {
        double x = Math.Round((b.X + Math.Sin(b.Age * 4 + b.Kind * 2) * 4) / Cell), y = Math.Round(b.Y / Cell);
        int turn = (int)(b.Age * 7 + b.Kind) % 4;
        var ink = RibbonInk[b.Kind];
        if (turn == 0) Box(dc, ink, x, y, 2, 1);
        else if (turn == 2) Box(dc, ink, x, y, 1, 2);
        else { Box(dc, ink, x, y, 1, 1); Box(dc, ink, x + (turn == 1 ? 1 : -1), y + 1, 1, 1); }
    }

    static void Box(DrawingContext dc, Brush b, double x, double y, double w, double h) { dc.DrawRectangle(b, null, new Rect(x * Cell, y * Cell, w * Cell, h * Cell)); }

    static void Glyphs(DrawingContext dc, string[] m, double x, double y, int from, int to, Brush b)
    {
        for (int r = 0; r < m.Length; r++)
            for (int c = from; c < to; c++) if (m[r][c] == '#') Box(dc, b, x + c, y + r, 1, 1);
    }

    // 面前的小键盘。没放好的时候是一小条，在手边和面前之间沿弧线飞
    static void DrawKeys(DrawingContext dc, Pet p)
    {
        double k = p.Lap, half = Math.Round(9 * (.3 + .7 * Math.Min(1, k * 1.3)));
        double x = Math.Round(p.BedSide * 14 * (1 - k)), y = Math.Round(-11 * (1 - k) - Math.Sin(Math.PI * k) * 3);
        Box(dc, Pal['p'], x - half, y - 3, half * 2, 2); Box(dc, Pal['s'], x - half, y - 1, half * 2, 1);
        for (double i = -half + 1; i < half - 1; i += 2) Box(dc, Pal['E'], x + i, y - 2, 1, 1);
        if (p.LapOpen <= 0) return;
        if (p.Stow <= 0)
        {
            dc.PushTransform(new TranslateTransform(0, -Q(p.Hop)));
            DrawTerminal(dc, p);
            dc.Pop();
            return;
        }
        double size = 1 - .85 * p.Stow, top = p.Hat >= 0 ? -35 : p.Phones > 0 ? -29 : -26;     // 窗口从头顶缩回手里
        Render(prop, 80, (20 - top) * Cell, d => DrawTerminal(d, p));
        double mx = Math.Round(p.BedSide * 14 * p.Stow) * Cell, my = Math.Round(top + (-14 - top) * p.Stow * p.Stow) * Cell;
        dc.DrawImage(Stretch(prop, size, size, 40, 20), new Rect(mx - 80, my - 40, 160, 80));
    }

    // 头顶的终端窗口：从一条线展开，关掉时又压成一条线
    static void DrawTerminal(DrawingContext dc, Pet p)
    {
        const int w = 34, h = 11;
        bool bad = p.LapShow == 2, good = p.LapShow == 4, flip = (bad || good) && p.LapTime < .5 && (int)(p.LapTime * 10) % 2 == 1;
        double tall = Math.Max(1, Math.Round(h * p.LapOpen)), top = p.Hat >= 0 ? -29 : p.Phones > 0 ? -23 : -20;
        double shake = bad && p.LapTime < .4 ? (int)(p.LapTime * 16) % 2 * 2 - 1 : 0;
        dc.PushTransform(new TranslateTransform((-w / 2 + shake) * Cell, (top - h / 2 - 1 - Math.Floor(tall / 2)) * Cell));
        Box(dc, bad ? Pal['J'] : Ink[9], 0, 0, w, tall);
        if (tall > 2) Box(dc, Ink[!bad && !good ? 0 : flip ? 7 : bad ? 6 : 10], 1, 1, w - 2, tall - 2);
        if (tall >= h)
        {
            if (bad) Glyphs(dc, CrossMap, 13, 2, 0, 7, Ink[flip ? 6 : 7]);
            else if (good) Glyphs(dc, TickMap, 12, 2, 0, 9, Ink[flip ? 10 : 7]);
            else if (p.LapShow == 3)                          // 进度条，一格一格走
            {
                Box(dc, Ink[4], 3, 3, w - 6, 5); Box(dc, Ink[0], 4, 4, w - 8, 3);
                Box(dc, Ink[3], 4, 4, Math.Floor((w - 8) * p.LapBar), 3);
            }
            else if (p.LapShow == 1)
            {
                int n = (int)p.LapText, end = BuildEnds[Math.Min(5, n)];
                Glyphs(dc, BuildMap, 3, 3, 0, 3, Ink[8]); Glyphs(dc, BuildMap, 3, 3, 3, end, Ink[7]);
                if (n < 6) Box(dc, Ink[4], 3 + end + 1, 3, n < 5 ? 3 : 2, 5);
                else for (int i = 0; i < (int)(p.LapTime / .22) % 4; i++) Box(dc, Ink[4], 26 + i * 2, 7, 1, 1);      // 跑着：一个点一个点冒
            }
            else DrawCode(dc, p);
        }
        dc.Pop();
    }

    static void DrawCode(DrawingContext dc, Pet p)
    {
        int line = 0;
        double text = Math.Floor(p.LapText);
        while (text > Length(line)) text -= Length(line++) + 1;
        int first = Math.Max(0, line - 3);
        for (int i = first; i <= line; i++)
        {
            var m = CodeLines[i % CodeLines.Length];
            double y = 2 + (i - first) * 2, x = 3 + m[0], room = i < line ? 99 : Math.Max(0, text);
            for (int n = 1; n < m.Length && room > 0; n += 2)
            {
                double len = Math.Min(room, m[n]);
                Box(dc, Ink[m[n + 1]], x, y, len, 1);
                room -= m[n]; x += len + (room > 0 ? 1 : 0);
            }
            if (i == line && p.LapTime % .6 < .4) Box(dc, Ink[7], x, y, 1, 1);         // 光标
        }
    }

    static int Length(int line)
    {
        int sum = 0;
        var m = CodeLines[line % CodeLines.Length];
        for (int n = 1; n < m.Length; n += 2) sum += m[n];
        return sum;
    }

    // ---------- 看书 ----------
    static readonly Dictionary<char, Brush> Study = new Dictionary<char, Brush> {
        { 'k', B("#16352C") }, { 'g', B("#2C6A56") }, { 'l', B("#45917A") }, { 's', B("#1F4E40") }, { 'n', B("#E0B04A") }, { 'w', B("#5E3B24") },
        { 'c', B("#8C2F3C") }, { 'C', B("#A8424E") }, { 'q', B("#4E1922") }, { 'a', B("#2B5C96") }, { 'A', B("#4580BE") }, { 'z', B("#17335A") }, { 'y', B("#F2C14E") }, { 'p', B("#FFFAF0") }, { 'P', B("#D9CDB8") } };

    static void Boxes(DrawingContext dc, char c, params double[] a) { for (int i = 0; i < a.Length; i += 4) Box(dc, Study[c], a[i], a[i + 1], a[i + 2], a[i + 3]); }

    // 一把扶手椅，正对着前面。左右对称，只写右半边
    static void DrawChair(DrawingContext dc, Pet p)
    {
        Boxes(dc, 'w', -13, -2, 3, 2, 10, -2, 3, 2);
        Boxes(dc, 'k', -10, -29, 20, 1, -12, -28, 24, 1, -13, -27, 26, 25);               // 靠背
        Boxes(dc, 'g', -10, -28, 20, 1, -12, -27, 24, 22);
        Boxes(dc, 'l', -10, -28, 20, 1, -12, -27, 2, 1, 10, -27, 2, 1);
        Boxes(dc, 's', -12, -13, 24, 8);
        for (int i = 0; i < 4; i++) Boxes(dc, 'n', -12, -25 + i * 3, 1, 1, 11, -25 + i * 3, 1, 1);
        double low = Math.Round(p.Dent / Cell), top = -10 + low;                          // 坐垫：中间压下去，两边鼓起来
        Boxes(dc, 'k', -11, top - 1, 22, 9 - low);
        Boxes(dc, 'g', -10, top, 20, 5 - low + 1); Boxes(dc, 'l', -10, top, 20, 1); Boxes(dc, 's', -10, -4, 20, 1); Boxes(dc, 'g', -10, -3, 20, 1);
        if (low > 0) foreach (int x in new[] { -11, 9 }) { Boxes(dc, 'k', x, top - 2, 2, 1); Boxes(dc, 'l', x, top - 1, 2, 1); }
        foreach (int d in new[] { -1, 1 })                                                // 扶手
        {
            double x = d < 0 ? -17 : 10;
            Boxes(dc, 'k', x + 1, -14, 5, 1, x, -13, 7, 11);
            Boxes(dc, 'g', x + 1, -13, 5, 10); Boxes(dc, 'l', x + 1, -13, 5, 1); Boxes(dc, 's', x + 1, -9, 5, 1, d < 0 ? x + 5 : x + 1, -8, 1, 5);
            Boxes(dc, 'n', x + 3, -11, 1, 1, x + 3, -5, 1, 1);
        }
    }

    static void DrawChairPuff(DrawingContext dc, Pet p)
    {
        int n = (int)(p.Poof / .07);
        if (n >= PuffSize.Length) return;
        foreach (int x in new[] { -9, 9, 0 }) { dc.PushTransform(new TranslateTransform(x * Cell, 0)); DrawPuff(dc, n, x == 0 ? -10 : 0); dc.Pop(); }
    }

    // 单片眼镜：右眼外面一圈金边，链子拴在身子侧面。戴好以后镜片里的眼睛大一圈
    static void DrawLens(DrawingContext dc, Sprite s, Pet p)
    {
        double sink = Math.Round((p.Nod + Math.Max(0, p.Sink * .9)) / Cell), x = 2 + Math.Round(p.LensX), y = -16 + Math.Round(p.LensY) + sink;
        if (p.Lens > 0)
        {
            if (p.Pocket) dc.PushClip(new RectangleGeometry(new Rect(-80, -200, 160, 200 + (-8 + sink) * Cell)));
            double ax = 8, ay = -12 + sink, bx = x + 5, by = y + (p.LensY > 6 ? 0 : 5), sag = Math.Max(0, 6 - Math.Abs(by - ay));
            for (int i = 0; i <= 6; i++) { double k = i / 6.0; if (i % 2 == 0 || p.LensY > 6) Boxes(dc, 'n', Math.Round(ax + (bx - ax) * k), Math.Round(ay + (by - ay) * k + Math.Sin(Math.PI * k) * sag), 1, 1); }
            if (p.LensOn)
            {
                Box(dc, s.Body.Fills[0], x + 1, y + 1, 4, 4);
                double ex = x + 1 + (p.Turn * 2 + p.LookX * 1.4 > .9 ? 1 : 0), ey = y + 1 + (p.LookY * 1.4 > .9 ? 1 : 0);
                var ink = s.Eyes.Fills[0];
                if (p.Happy) { Box(dc, ink, x + 2, y + 2, 2, 1); Box(dc, ink, x + 1, y + 3, 1, 1); Box(dc, ink, x + 4, y + 3, 1, 1); }
                else if (p.Eye > .6) Box(dc, ink, ex, ey, 3, p.Eye > 1.27 ? 4 - (ey - y - 1) : 3);
                else Box(dc, ink, x + 1, y + 3, 4, 1);
            }
            Boxes(dc, 'y', x + 1, y, 4, 1, x + 1, y + 5, 4, 1, x, y + 1, 1, 4, x + 5, y + 1, 1, 4);
            if (p.Glint >= 0)                                 // 一道亮光斜着扫过去
            {
                int at = (int)(p.Glint / .06);
                for (int r = 0; r < 4; r++) for (int i = 0; i < 2; i++) { int c = at - r + i - 1; if (c >= 0 && c < 4) Box(dc, White, x + 1 + c, y + 1 + r, 1, 1); }
                if (at > 3 && at < 8) { Box(dc, White, x + 5, y - 2, 1, 3); Box(dc, White, x + 4, y - 1, 3, 1); }
            }
            if (p.Pocket) dc.Pop();
        }
        if (p.Paw) Hand(dc, s, p.PawX, Q(p.PawY) + sink * Cell);
    }

    // 摊开的书，封面朝外，两只手托着两边。翻页时一张纸从右边翻到左边
    static readonly string[] CodeCover = { "........y.....", ".yyyy....y....", "..........y...", ".yyyy....y....", "........y.yyy." };
    static readonly string[] Cover = { ".........yy...", ".yyyy...y..y..", "........yyyy..", ".yyyy...y..y..", "........y..y.." };

    static void DrawBook(DrawingContext dc, Sprite s, Pet p)
    {
        double w = Math.Round(8 * Math.Min(1, .3 + .7 * p.Book)), y = Math.Round(-9 + (1 - p.Book) * 4 + (p.Sink * .9 + p.Nod) / Cell), high = 8;
        if (p.Turning <= 0)
        {
        Boxes(dc, 'p', 1 - w, y - 1, w * 2 - 2, 1);
        Boxes(dc, 'P', -1, y - 1, 2, 1);
        if (p.PageT >= 0)
        {
            int n = Math.Min(4, (int)(p.PageT * 5));
            if (n == 0) Boxes(dc, 'p', 2, y - 2, 5, 1);
            else if (n == 1) { Boxes(dc, 'p', 1, y - 4, 3, 3); Boxes(dc, 'P', 4, y - 4, 1, 3); }
            else if (n == 2) { Boxes(dc, 'p', -1, y - 5, 2, 4); Boxes(dc, 'P', 1, y - 5, 1, 4); }
            else if (n == 3) { Boxes(dc, 'p', -4, y - 4, 3, 3); Boxes(dc, 'P', -5, y - 4, 1, 3); }
            else Boxes(dc, 'p', -7, y - 2, 5, 1);
        }
        }
        if (p.Turning > 0) { double k = Math.Abs(Math.Cos(Math.PI * p.Turning)); high = Math.Max(1, Math.Round(8 * k)); y += Math.Round((8 - high) / 2); }
        Boxes(dc, p.Coding ? 'z' : 'q', -w, y, w * 2, high);
        if (high > 1) Boxes(dc, p.Coding ? 'a' : 'c', 1 - w, y, w * 2 - 2, high - 1);
        Boxes(dc, p.Coding ? 'A' : 'C', 1 - w, y, w * 2 - 2, 1);
        Boxes(dc, p.Coding ? 'z' : 'q', -1, y, 2, high);
        if (w > 6 && high > 6)                                // 封面：右边一个字母 A，左边两行字。拿反了就全倒过来
            for (int r = 0; r < 5; r++)
                for (int i = 0; i < 14; i++)
                    if ((p.Coding ? CodeCover : Cover)[r][i] == 'y') Boxes(dc, 'y', p.BookBack ? 6 - i : i - 7, p.BookBack ? y + 5 - r : y + 1 + r, 1, 1);
        Hand(dc, s, -w * Cell - 4, y * Cell + 6); Hand(dc, s, w * Cell - 4, y * Cell + 6);
    }

    // 气泡里的东西，每种宽 11 格
    static readonly Dictionary<char, Brush> Ideas = new Dictionary<char, Brush> {
        { 'k', B("#2A2F3D") }, { 'b', B("#3F86C2") }, { 'B', B("#8CC4EC") }, { 'r', B("#E0523F") }, { 'g', B("#3F9A62") }, { 'G', B("#8FD694") }, { 'y', B("#F2B632") }, { 'Y', B("#FFE08A") }, { 'p', B("#8E6BD1") }, { 'o', B("#F08A3C") }, { 'e', B("#8A93A3") } };
    static readonly string[][] IdeaMaps = {
        new[] { ".kk.....kk.", "kkk....kkk.", ".kk..r..kk.", ".kk.rrr.kk.", ".kk..r..kk.", ".kk.....kk.", "kkkk...kkkk" }, // 1+1
        new[] { ".......ggg.", "......ggggg", "gggg..gg.gg", "gggg.....gg", "........gg.", "gggg...gg..", "gggg..gg...", "......ggggg", "......ggggg" }, // =2
        new[] { "....ooo....", "....ooo....", "...........", "ooooooooooo", "ooooooooooo", "...........", "....ooo....", "....ooo...." }, // ÷
        new[] { "bb.........", "bbb........", "bbbb.......", "bb.bb......", "bb..bb.....", "bb...bb....", "bb....bb...", "bbbbbbbbbb.", "bbbbbbbbbbb" }, // 三角板
        new[] { ".....bbbbbb", ".....bbbbbb", ".....bb....", "....bb.....", "....bb.r..r", "bb..bb..rr.", ".bbbb...rr.", "..bbb..r..r", "...b......." }, // √x
        new[] { "..kkkkkkkkk", ".kkkkkkkkkk", "kk.kk..kk..", "...kk..kk..", "...kk..kk..", "...kk..kk..", "..kkk..kk.k", "..kk...kkkk", "..kk....kk." }, // π
        new[] { "pppppppppp.", "pppppppppp.", ".ppp....pp.", "...ppp.....", "....ppp....", "...ppp.....", ".ppp....pp.", "pppppppppp.", "pppppppppp." }, // Σ
        new[] { ".rr.....rr.", ".rrr...rrr.", "..rrr.rrr..", "...rrrrr...", "....rrr....", "...rrrrr...", "..rrr.rrr..", ".rrr...rrr.", ".rr.....rr." }, // ×
        new[] { ".bb.....bb.", "bbbb...bb..", "bbbb..bb...", ".bb..bb....", "....bb.....", "...bb..bb..", "..bb..bbbb.", ".bb...bbbb.", "bb.....bb.." }, // %
        new[] { "..ppp.ppp..", ".pp.ppp.pp.", "pp...p...pp", "pp...p...pp", ".pp.ppp.pp.", "..ppp.ppp.." }, // ∞
        new[] { "......kkk..", ".....kk.kk.", ".....kk....", ".....kk....", "....kkk....", "....kk.....", "....kk.....", ".kk.kk.....", "..kkk......" }, // ∫
        new[] { "........rrr", "..........r", "bb...bb.rrr", ".bb.bb..r..", "..bbb...rrr", "..bbb......", ".bb.bb.....", "bb...bb...." }, // x²
        new[] { "........oo.", ".......oo..", "ooooooooooo", "ooooooooooo", ".....oo....", "ooooooooooo", "ooooooooooo", "..oo.......", ".oo........" }, // ≠
        new[] { "...ppppp...", "..ppppppp..", ".ppp...ppp.", ".pp.....pp.", ".pp.....pp.", ".pp.....pp.", "..pp...pp..", "pppp...pppp", "pppp...pppp" }, // Ω
        new[] { ".gg........", ".ggg.......", "...gg......", "...gg......", "....gg.....", "...gggg....", "..gg..gg...", ".gg...gg...", "gg.....ggg." }, // λ
        new[] { "...bbbbb...", "..bb...bb..", ".bb.....bb.", ".bb.....bb.", ".bbbbbbbbb.", ".bb.....bb.", ".bb.....bb.", "..bb...bb..", "...bbbbb..." }, // θ
        new[] { "...YYYYYYYY", "..YYYYYYYYo", ".YYYYYYYYoo", "yyyyyyyyooo", "yyyyyyyyooo", "yyyyyyyyooo", "yyyyyyyyooo", "yyyyyyyyoo.", "yyyyyyyyo.." }, // 正方体
        new[] { "...rrr.yy..", ".rrrrr.yyy.", ".rrrrr.yyyy", "rrrrrr.....", "rrrrrrrrrr.", "rrrrrrrrrr.", ".rrrrrrrr..", ".rrrrrrrr..", "...rrrr...." }, // 饼图
        new[] { "........ggg", "........ggg", "....yyy.ggg", "....yyy.ggg", "rrr.yyy.ggg", "rrr.yyy.ggg", "rrr.yyy.ggg", "...........", "kkkkkkkkkkk" }, // 柱状图
        new[] { "....ggg....", "....ggg....", ".ggggggggg.", ".ggggggggg.", "....ggg....", "....ggg....", "...........", ".ggggggggg.", ".ggggggggg." }, // ±
        new[] { "kk.......rr", "kk.......rr", "kk......rr.", "kk.....rrr.", "kk....rrr..", "kkrrrrrr...", "kk.rrrr....", "kkkkkkkkkkk", "kkkkkkkkkkk" }, // 曲线
        new[] { "..k.....k..", "...k...k...", "...rrrrr...", "kk.rrkrr.kk", "..rrrkrrr..", "kkrrrkrrrkk", "..rrrkrrr..", "kk.rrkrr.kk", "...rrrrr..." }, // 虫子
        new[] { "....ggg....", ".gg.ggg.gg.", "ggg.ggg.ggg", "gg..ggg..gg", "gg..ggg..gg", "gg.......gg", "gg.......gg", "ggg.....ggg", ".ggggggggg.", "...ggggg..." }, // 电源键
        new[] { "gggg...g...", "g..g..gg...", "g..g.ggggg.", "gggg..gg.gg", ".gg....g.gg", ".gg.....gg.", ".gg.....gg.", "gggg...gggg", "g..g...g..g", "g..g...g..g", "gggg...gggg" }, // Pull Request
        new[] { "bbbb...oooo", "b..b...o..o", "b..b...o..o", "bbbb...oooo", ".bb.....oo.", ".bb....ooo.", ".bboooooo..", "bbbbooo....", "b..b.......", "b..b.......", "bbbb......." }, // 分支
        new[] { "pppp.......", "p..p.......", "p..p.......", "pppp.......", ".ppp...pppp", ".pppp..p..p", ".pp.pppp..p", "pppp...pppp", "p..p.......", "p..p.......", "pppp......." }, // 合并
        new[] { "...ooooo...", "..ooooooo..", "..oo...oo..", "oooo...oooo", "oooo...oooo", "..oo...oo..", "..ooooooo..", "...ooooo..." }, // 提交
        new[] { "..bb...bb..", ".bb.....bb.", ".bb.....bb.", ".bb.....bb.", "bb.......bb", ".bb.....bb.", ".bb.....bb.", ".bb.....bb.", "..bb...bb.." }, // { }
        new[] { "......oo...", "..k...oo.k.", ".kk..oo..kk", "kk...oo...k", "kk...oo...k", ".kk..oo..kk", "..k.oo...k.", "....oo....." }, // </>
        new[] { "kkkkkkkkkkk", "kGkkkkkkkkk", "kGGkkkkkkkk", "kkGGkkkkkkk", "kGGkkkkkkkk", "kGkkkGGGGkk", "kkkkkkkkkkk", "kkkkkkkkkkk" }, // 终端
        new[] { "....bbbb...", "..bbbbbbb..", ".bbbbbbbbb.", "bbbbbbbbbbb", "bbbbbbbbbbb", "BBBBBBBBBBB", ".BBBBBBBBB." }, // 云
        new[] { ".bbbbbbbbb.", "bbbbbbbbbbb", ".BBBBBBBBB.", "bbbbbbbbbbb", "bbbbbbbbbbb", ".BBBBBBBBB.", "bbbbbbbbbbb", "bbbbbbbbbbb", ".bbbbbbbbb." }, // 数据库
        new[] { "...eeeee...", "..ee...ee..", "..ee...ee..", ".yyyyyyyyy.", ".yyyykyyyy.", ".yyyykyyyy.", ".yyyyyyyyy.", ".yyyyyyyyy." }, // 锁
        new[] { "yyyyy......", "yyyyyyyyyyy", "yyyyyyyyyyy", "YYYYYYYYYYY", "yyyyyyyyyyy", "yyyyyyyyyyy", "yyyyyyyyyyy", "yyyyyyyyyyy" }, // 文件夹
        new[] { ".kkk....kk.", "kk.kk..kkk.", "kk.kk...kk.", "kk.kk...kk.", "kk.kk...kk.", "kk.kk...kk.", ".kkk...kkkk" }, // 01
        new[] { "...e..e....", "....e..e...", "...........", "rrrrrrrr...", "rrrrrrrrrr.", "rrrrrrrr.rr", "rrrrrrrr.rr", "rrrrrrrrrr.", ".rrrrrr...." }  // 咖啡
    };
    static readonly string[] Swirl = {                        // 混乱：一个转着的漩涡，一次转四分之一圈
        "...ppppp...", ".ppppppppp.", ".pp.....ppp", "pp.......pp", "pp..ppp..pp", "pp..pppp.pp", "pp..pp..ppp", "pp..ppppppp", ".pp..pppp..", ".ppp.......", "..ppp......" };
    static readonly string[] WhyMap = { "..bbbbbbb..", ".bbbbbbbbb.", ".bbb...bbb.", ".......bbb.", ".....bbbb..", "....bbb....", "....bbb....", "...........", "....bbb....", "....bbb...." };
    static readonly string[] AhaMap = { "...rrrrr...", "...rrrrr...", "...rrrrr...", "....rrr....", "....rrr....", "....rrr....", "...........", "....rrr....", "....rrr...." };
    static readonly string[] LampMap = { "..eeeee..", ".eyyyyye.", "eywwyyyye", "eywyyyyye", "eyyyyyyye", ".eyyyyye.", "..eyyye..", "..ggggg..", "..ggggg..", "...ggg..." };

    static void DrawBubble(DrawingContext dc, Bit b)
    {
        double left = b.Life - b.Age, x = Math.Round((b.X + Math.Sin(b.Age * 2.2) * 2) / Cell), y = Math.Round(b.Y / Cell);
        if (left < .14)                                       // 破了
        {
            double f = left < .07 ? 10 : 9;
            foreach (int dx in new[] { -1, 1 }) foreach (int dy in new[] { -1, 1 }) Box(dc, FishEdge, x + dx * Math.Round(f * .8), y + dy * Math.Round(f * .7), 1, 1);
            Box(dc, FishEdge, x, y - f, 1, 1); Box(dc, FishEdge, x, y + f, 1, 1); Box(dc, FishEdge, x - f - 1, y, 1, 1); Box(dc, FishEdge, x + f + 1, y, 1, 1);
            return;
        }
        double rad = b.Age < .05 ? 2 : b.Age < .1 ? 4.4 : b.Age < .15 ? 7 : b.Age < .22 ? 9.3 : 8.5;
        int R = 10;
        for (int j = -R; j <= R; j++)
            for (int i = -R; i <= R; i++)
            {
                double q = Math.Sqrt(i * i * .82 + j * j);
                if (q > rad) continue;
                bool edge = Math.Sqrt((Math.Abs(i) + 1) * (Math.Abs(i) + 1) * .82 + j * j) > rad || Math.Sqrt(i * i * .82 + (Math.Abs(j) + 1) * (Math.Abs(j) + 1)) > rad;
                Box(dc, edge ? FishEdge : White, x + i, y + j, 1, 1);
            }
        if (b.Age < .15) return;
        if (b.Kind == Pet.Bulb)                               // 先是灭的，闪一下亮起来，外面一圈小短线
        {
            bool lit = b.Age > .55 || b.Age > .4 && b.Age < .47;
            for (int r = 0; r < LampMap.Length; r++)
                for (int c = 0; c < 9; c++)
                {
                    char ch = LampMap[r][c];
                    if (ch != '.') Box(dc, ch == 'g' ? BulbCap : ch == 'e' ? lit ? BulbEdge : BulbOffEdge : ch == 'w' ? White : lit ? BulbInk : BulbOff, x - 4 + c, y - 5 + r, 1, 1);
                }
            if (!lit) return;
            double far = 11 + (int)(b.Age / .16) % 2;
            Box(dc, RayInk, x, y - far - 1, 1, 2);
            foreach (int d in new[] { -1, 1 })
            {
                Box(dc, RayInk, d < 0 ? x - far - 2 : x + far + 1, y, 2, 1);
                foreach (int e in new[] { -1, 1 }) { Box(dc, RayInk, x + d * (far - 2), y + e * (far - 3), 1, 1); Box(dc, RayInk, x + d * (far - 1), y + e * (far - 2), 1, 1); }
            }
            return;
        }
        var m = b.Kind == Pet.Muddle ? Swirl : b.Kind == Pet.Ask ? WhyMap : b.Kind == Pet.Aha ? AhaMap : IdeaMaps[b.Kind];
        int turn = b.Kind == Pet.Muddle ? (int)(b.Age / .13) % 4 : 0, h = m.Length;
        for (int r = 0; r < h; r++)
            for (int c = 0; c < 11; c++)
            {
                if (m[r][c] == '.') continue;
                int i = c - 5, j = r - h / 2, q;
                for (int k = 0; k < turn; k++) { q = i; i = -j; j = q; }
                Box(dc, Ideas[m[r][c]], x + i, y + j, 1, 1);
            }
    }

    // ---------- 烤棉花糖 ----------
    static readonly Dictionary<char, Brush> Flame = new Dictionary<char, Brush> {
        { 'r', B("#E2482D") }, { 'o', B("#F8982A") }, { 'y', B("#FFD84F") }, { 'w', B("#FFF6CF") },
        { 'd', B("#4A2F20") }, { 'b', B("#6E4527") }, { 'B', B("#94623A") }, { 'e', B("#D9A86C") }, { 'E', B("#F0CB94") }, { 'h', B("#F8982A") } };
    static readonly string[][] Fires = {
        new[] { "....r....", "....rr...", "..r.orr..", "..rrooor.", ".rrooyor.", ".royyyorr", "rooyyyoor", "royywyyor", "royywwyor", ".oyywwyo." },
        new[] { "...r.....", "...rr..r.", "..rror.r.", "..roorrr.", ".rrooyor.", "rroyyyor.", "rooyyyoor", "royywyyor", "royywwyor", ".oyywwyo." },
        new[] { ".....r...", "..r.rr...", "..r.rorr.", ".rrroor..", ".rooyorr.", ".royyyorr", "rooyyyoor", "royywyyor", "rowwyyyor", ".oywwyyo." },
        new[] { "...r.....", "...rr....", ".r.roor..", ".rrooor..", ".rroyoorr", "rroyyyor.", "rooyyyoor", "royywyyor", "royywwyor", ".oyywwyo." } };
    static readonly string[][] MidFires = { new[] { "...r.", "..rr.", ".roor", "royor", "oywyo" }, new[] { ".r...", ".rr..", "roor.", "royor", "oywyo" } };
    static readonly string[][] LowFires = { new[] { ".r.", "roo", "oyo" }, new[] { "..r", "oor", "oyo" } };
    static readonly string[] LogsMap = { "...db.....bd...", "..dbBb...bBbd..", ".dEebBbbbBbeEd.", ".deEbBBBBBbEed.", "..ddbbbbbbbdd.." };
    static readonly Brush[] Toast = { B("#FFFAF0"), B("#FBE6BC"), B("#F0BC68"), B("#D08A3C"), B("#4B3A36"), B("#33282A") };
    static readonly Brush ToastEdge = B("#6B4A36"), CharEdge = B("#1E1819"), Twig = B("#7A5232");
    static readonly Brush[] SmokeInk = { B("#3C3A42"), B("#6A6873"), B("#33282A") };

    static void Sprite1(DrawingContext dc, string[] m, double x, double y)
    {
        for (int r = 0; r < m.Length; r++)
            for (int c = 0; c < m[r].Length; c++) if (m[r][c] != '.') Box(dc, Flame[m[r][c]], x + c, y + r, 1, 1);
    }

    static void DrawFire(DrawingContext dc, Pet p)
    {
        double cx = Math.Round(p.BedSide * Pet.FireX / Cell);
        if (p.Logs > 0)
        {
            double k = p.Logs, x = Math.Round(p.BedSide * 12 + (cx - p.BedSide * 12) * k), y = Math.Round(-5 - Math.Sin(Math.PI * k) * 9 - 5 * (1 - k));
            Sprite1(dc, LogsMap, x - 7, y);
            if (p.Fire > 0)
            {
                var set = p.Fire < .35 ? LowFires : p.Fire < .75 ? MidFires : Fires;
                var m = set[(int)(p.FireT * 8) % set.Length];
                Sprite1(dc, m, cx - m[0].Length / 2, -3 - m.Length);
                if (p.Fire > .35) for (int i = 0; i < 3; i++) Box(dc, Flame[((int)(p.FireT * 5) + i) % 3 == 0 ? 'y' : 'h'], cx - 3 + i * 3, -3, 1, 1);     // 木头上烧红的地方
            }
        }
        if (p.Out >= 0) { int n = (int)(p.Out / .07); if (n < PuffSize.Length) { dc.PushTransform(new TranslateTransform(cx * Cell, 0)); DrawPuff(dc, n, 0); dc.Pop(); } }
    }

    static void DrawSmoke(DrawingContext dc, Bit b)
    {
        double k = b.Age / b.Life, x = Math.Round((b.X + Math.Sin(b.Age * 5 + b.Kind) * 2) / Cell), y = Math.Round(b.Y / Cell);
        int n = b.Kind == 2 ? 1 : k < .2 ? 1 : k < .55 ? 3 : k < .8 ? 2 : 1;
        if (n == 3) { Box(dc, SmokeInk[b.Kind], x - 1, y, 3, 1); Box(dc, SmokeInk[b.Kind], x, y - 1, 1, 3); Box(dc, SmokeInk[b.Kind], x - 1, y - 1, 2, 2); }
        else Box(dc, SmokeInk[b.Kind], x, y, n, n);
    }

    static void Line(DrawingContext dc, Brush b, double x0, double y0, double x1, double y1)
    {
        int n = (int)(Math.Max(Math.Abs(x1 - x0), Math.Abs(y1 - y0)) / Cell) + 1;
        for (int i = 0; i <= n; i++) Dot(dc, b, x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n);
    }

    // 头顶冒出一颗心，裂开，两半往两边掉
    static readonly string[] BigHeart = { ".hh...hh.", "hwhh.hhhd", "hwhhhhhhd", "hhhhhhhhd", ".hhhhhhd.", "..hhhhd..", "...hhd...", "....d...." };
    static readonly int[] Crack = { 4, 5, 4, 5, 4, 3, 4, 5 };
    static readonly Brush HeartDark = B("#B8385A"), HeartLight = B("#FFC2CF");

    static void DrawBroken(DrawingContext dc, Pet p)
    {
        double t = p.Broke, low = p.Hat >= 0 ? -31 : p.Phones > 0 ? -24 : -20;
        if (t < .08) { Map(dc, HeartMap, 0, (low - 4) * Cell, 0, false); return; }
        double apart = t < .5 ? 0 : t < .8 ? 1 : 1 + (t - .8) * 9, fall = t < .8 ? 0 : (t - .8) * (t - .8) * 60, y0 = low - 8 - (t < .16 ? 1 : 0);
        double shake = t > .4 && t < .8 ? (int)(t * 20) % 2 : 0;
        if (y0 + fall > -7) return;
        for (int r = 0; r < 8; r++)
            for (int c = 0; c < 9; c++)
            {
                char ch = BigHeart[r][c];
                if (ch == '.') continue;
                int side = c < Crack[r] ? -1 : 1;
                Box(dc, ch == 'h' ? Pal['h'] : ch == 'w' ? HeartLight : HeartDark, Math.Round(c - 4 + (side < 0 ? -apart : apart - (t < .8 ? 1 : 0)) + shake), Math.Round(y0 + r + fall), 1, 1);
            }
    }

    static void DrawTwig(DrawingContext dc, Pet p)
    {
        double a = p.TwigTurn * Math.PI / 180;
        Line(dc, Twig, p.BedSide * p.TwigX, p.TwigY, p.BedSide * (p.TwigX + Math.Cos(a) * p.Twig), p.TwigY - Math.Sin(a) * p.Twig);
        if (!p.AtMouth) DrawMallow(dc, p, Math.Round(p.BedSide * (p.TwigX + Math.Cos(a) * p.Twig) / Cell), Math.Round((p.TwigY - Math.Sin(a) * p.Twig) / Cell));      // 连棉花糖一起丢
    }

    static readonly string[][] Mallows = {                    // 剩一口、剩两口、完整的。w 是咬开的地方
        new[] { "#w...", "#....", "#....", "#w..." }, new[] { "###w.", "##w..", "##w..", "###w." }, new[] { "#####", "#####", "#####", "#####" } };

    static void DrawMallow(DrawingContext dc, Pet p, double cx, double cy)
    {
        if (p.Bites == 0) return;
        var m = Mallows[p.Bites - 1];
        double left = cx - 2;
        var edge = p.Roast > 3.4 ? CharEdge : ToastEdge;
        for (int pass = 0; pass < 2; pass++)
            for (int r = 0; r < 4; r++)
                for (int c = 0; c < 5; c++)
                {
                    char ch = m[r][p.BedSide > 0 ? 4 - c : c];       // 从靠身子那边咬掉
                    if (ch == '.') continue;
                    if (pass == 0) { Box(dc, edge, left + c - 1, cy - 2 + r, 3, 1); Box(dc, edge, left + c, cy - 3 + r, 1, 3); continue; }
                    double heat = p.Roast + (p.Flip ? 1.5 - r : r - 1.5) * (p.Roast < .3 ? 0 : p.Flip ? .15 : .35);
                    int t = Math.Max(0, Math.Min(4, (int)Math.Floor(heat)));
                    Box(dc, Toast[ch == 'w' ? 0 : c == (p.BedSide > 0 ? 4 : 0) ? t + 1 : t], left + c, cy - 2 + r, 1, 1);
                }
    }

    // 树枝和上面的棉花糖。朝火那面先变色，翻过来再烤另一面
    static void DrawStick(DrawingContext dc, Pet p)
    {
        int s = p.BedSide;
        double cx = Math.Round(s * p.TipX / Cell), cy = Math.Round(p.TipY / Cell);
        Line(dc, Twig, s * 20, Hold(p), s * (p.TipX + 8), p.TipY - 2);
        DrawMallow(dc, p, cx, cy);
        if (p.Ablaze)
        {
            var m = MidFires[(int)(p.FireT * 9) % 2];
            Sprite1(dc, m, cx - 2, cy - 2 - m.Length);
            Box(dc, Flame['o'], cx - 3, cy - 3, 1, 2); Box(dc, Flame['o'], cx + 3, cy - 2, 1, 2);
        }
    }

    // ---------- 钓鱼 ----------
    static readonly Brush[] Pond = { B("#CFE8FA"), B("#5FA8DC"), B("#3F86C2"), B("#8CC4EC") };          // 边上的亮线、水、深水、水纹
    static readonly Brush Cane = B("#8A5A34"), CaneTip = B("#C08A55"), Cork = B("#5E4029"), Thread = B("#F1F5FB"), Thread2 = B("#4E596C"), FishEdge = B("#2A2F3D");

    // 一小片水面，从中间往两边展开
    static void DrawPool(DrawingContext dc, Pet p)
    {
        double cx = Math.Round(p.BedSide * Pet.PoolX / Cell), half = Math.Round(13 * p.Pool);
        if (half < 1) return;
        if (p.Glitch) { Missing(dc, cx - half - 1, -1, (int)half * 2 + 2, 4, 2); return; }
        Box(dc, Pond[0], cx - half, -1, half * 2, 1);
        Box(dc, Pond[1], cx - half - 1, 0, half * 2 + 2, 2);
        if (half > 3) { Box(dc, Pond[2], cx - half + 1, 2, half * 2 - 2, 1); Box(dc, Pond[3], cx - half + 3, 1, 4, 1); Box(dc, Pond[3], cx + half - 6, 0, 3, 1); }
        double r = Math.Round(2 + p.Ring * 14);               // 水纹往外荡
        if (r < half - 1) foreach (int d in new[] { -1, 1 }) Box(dc, White, cx + d * r - 1, r < 6 ? -1 : 0, 2, 1);
    }

    // 一阵风：几道线扫过去，有的末尾打个卷。{离地几格, 什么时候来, 走多远才打卷, 卷多大（0 不打卷）}
    static readonly double[,] Gusts = { { 34, 0, 62, 4 }, { 22, .12, 200, 0 }, { 46, .3, 200, 0 }, { 12, .42, 96, 3 }, { 40, .62, 104, 5 }, { 28, .8, 200, 0 }, { 8, .9, 200, 0 } };
    static readonly Brush Breeze = B("#A9C4DE");

    static void DrawWind(DrawingContext dc, Pet p)
    {
        for (int i = 0; i < Gusts.GetLength(0); i++)
        {
            double head = (p.Wind - Gusts[i, 1]) * 210, turn = Gusts[i, 2], r = Gusts[i, 3], end = r > 0 ? turn + r * 5 : 170;
            for (double k = Math.Max(0, head - 34); k <= Math.Min(head, end); k += .5)
            {
                double a = k > turn ? (k - turn) / r : 0, x = -72 + Math.Min(k, turn) + Math.Sin(a) * r, y = -Gusts[i, 0] - (1 - Math.Cos(a)) * r;
                Box(dc, Breeze, Math.Round(p.WindDir * x), Math.Round(y), 1, 1);
            }
        }
    }

    static double Hold(Pet p) { return -20 - Q((p.BedSide < 0 ? p.ArmL : p.ArmR) * 12) + Q(Math.Max(0, Math.Min(7, p.Sink * .9))); }

    // 鱼竿：握把粗，越往尖越细，鱼一拉就弯。线从竿尖连到浮漂或鱼嘴
    static void DrawRod(DrawingContext dc, Pet p)
    {
        int s = p.BedSide;
        double x0 = p.RodRest ? 34 : 20, y0 = p.RodRest ? 0 : Hold(p), len = 50 * p.Rod;
        double a = (p.RodRest ? 68 : p.RodAngle) * Math.PI / 180, b = p.RodRest ? a : (p.RodAngle - p.RodBend) * Math.PI / 180;
        double x1 = x0 + Math.Cos(a) * len * .55, y1 = y0 - Math.Sin(a) * len * .55, x2 = x1 + Math.Cos(b) * len * .45, y2 = y1 - Math.Sin(b) * len * .45;
        double mx = x0 + Math.Cos(a) * len * .7, my = y0 - Math.Sin(a) * len * .7;
        if (p.Line == 1) Cord(dc, s * x2, y2, p.BobX, p.BobY - (p.Sunk ? 0 : 4), p.Strain || p.Sunk ? 0 : 7);
        else if (p.Line == 2 && p.Catch != null) Cord(dc, s * x2, y2, p.CatchX, p.CatchY - (p.CatchTurn == 1 ? p.Catch.Wide : 0), 0);
        const int n = 40;
        for (int i = 0; i <= n; i++)
        {
            double k = i / (double)n, u = 1 - k;
            double x = u * u * x0 + 2 * u * k * mx + k * k * x2, y = u * u * y0 + 2 * u * k * my + k * k * y2;
            Dot(dc, k < .2 ? Cork : k < .62 ? Cane : CaneTip, s * x, y);
            if (k < .2) Dot(dc, Cork, s * x, y + Cell);
        }
        if (p.Line == 1 && !p.Sunk)
        {
            double fx = Math.Floor(p.BobX / Cell), fy = Math.Round(p.BobY / Cell);
            Box(dc, Pal['h'], fx, fy - 2, 1, 1); Box(dc, SledInk['R'], fx - 1, fy - 1, 3, 1); Box(dc, White, fx - 1, fy, 3, 1);
        }
    }

    // 两只手握竿：近的手在前面，竿把斜着收到胸前，另一只手横过来抓住末端。都在眼睛下面
    static void DrawGrip(DrawingContext dc, Sprite s, Pet p)
    {
        int side = -p.BedSide;                                // Side() 的方向是反的
        double y = Hold(p), to = Q(-10 + 16 * p.Both), arm = y + 6;
        for (int k = 0; k < 8; k++) Side(dc, Cork, side, 18 - k * Cell, y - 2 + k * Cell, Cell * 2, Cell);
        Side(dc, s.Body.Fills[0], side, 16, y - 4, 8, 6);
        Side(dc, s.Body.Fills[1], side, 16, y + 2, 8, 2);
        Side(dc, s.Body.Fills[1], side, -14, arm - 2, to + 14, 2);
        Side(dc, s.Body.Fills[0], side, -14, arm, to + 14, 4);
        Side(dc, s.Body.Fills[1], side, -14, arm + 4, to + 14, 2);
        Side(dc, s.Body.Fills[1], side, to, arm, Cell, 4);    // 手的边，跟身子分开
    }

    static readonly Brush Glow = B("#FFC93D");
    static void Dot(DrawingContext dc, Brush b, double x, double y) { Box(dc, b, Math.Floor(x / Cell), Math.Floor(y / Cell), 1, 1); }

    static void Cord(DrawingContext dc, double x0, double y0, double x1, double y1, double sag)
    {
        int n = (int)(Math.Max(Math.Abs(x1 - x0), Math.Abs(y1 - y0) + sag * 2) / Cell) + 1;
        for (int i = 0; i <= n; i++)
        {
            double k = i / (double)n;
            Dot(dc, i % 4 < 2 ? Thread : Thread2, x0 + (x1 - x0) * k, y0 + (y1 - y0) * k + Math.Sin(Math.PI * k) * sag * (Math.Abs(x1 - x0) > 6 ? 1 : 0));
        }
    }

    // 钓上来的东西：描一圈深边。抱着的时候两只手托在两头
    // 扔出去的杂物，中心在 (0, -20)。整四分之一圈在这里转，剩下的角度由窗口去转
    public static void DrawLitter(DrawingContext dc, Litter l)
    {
        if (l.F.Odd == 3 && l.Puff >= 0) { DrawBad(dc, l); return; }
        if (l.Puff <= 0) DrawJunk(dc, l);
        if (l.Puff >= 0) DrawPuff(dc, Math.Min(l.Puff, Litter.Puffs - 1), l.Low / Cell - 10);
    }

    // 噗的一团白烟：先鼓起来盖住，再散成几小团
    static readonly int[] PuffSize = { 3, 4, 3, 2, 2, 1 }, PuffFar = { 1, 2, 4, 5, 6, 7 };
    static readonly Brush SmokeShade = B("#D5DEE8"), SmokeEdge = B("#A3B2C4");

    static void DrawPuff(DrawingContext dc, int n, double ground)
    {
        double mid = ground - 5;
        for (int pass = 0; pass < 2; pass++)                  // 先描一圈边，白底上也看得清
        {
            for (int i = 0; i < 6; i++)
            {
                double a = i * Math.PI / 3 + .4;
                Cloud(dc, Math.Round(Math.Cos(a) * PuffFar[n]), Math.Round(Math.Min(ground - 2 - PuffSize[n], mid + Math.Sin(a) * PuffFar[n] * .7 - n * .5)), PuffSize[n] - i % 2, pass == 0);
            }
            if (n < 2) Cloud(dc, 0, Math.Round(Math.Min(ground - 2 - PuffSize[n], mid)), PuffSize[n], pass == 0);
        }
    }

    static void Cloud(DrawingContext dc, double x, double y, int r, bool edge)
    {
        for (int j = -r; j <= r; j++)
            for (int i = -r; r > 0 && i <= r; i++)
            {
                if (i * i + j * j > r * r + r * .6) continue;
                if (edge) { Box(dc, SmokeEdge, x + i - 1, y + j, 3, 1); Box(dc, SmokeEdge, x + i, y + j - 1, 1, 3); }
                else Box(dc, j > r * .35 ? SmokeShade : White, x + i, y + j, 1, 1);
            }
    }

    // 炫彩：一条条糖果色斜着流过去，明暗跟原来一样，黑的（眼睛、描边）不变
    static readonly List<Brush> Candy = Sweets();
    static List<Brush> Sweets()
    {
        var hue = new[] { Color.FromRgb(242, 112, 143), Color.FromRgb(247, 149, 90), Color.FromRgb(247, 203, 87), Color.FromRgb(134, 214, 138), Color.FromRgb(79, 203, 196), Color.FromRgb(88, 166, 240), Color.FromRgb(142, 134, 240), Color.FromRgb(210, 123, 226) };
        var deep = Color.FromRgb(58, 42, 120);
        var all = new List<Brush>();
        for (int i = 0; i < 8; i++)
        {
            all.Add(Mix(hue[i], deep, .42)); all.Add(Mix(hue[i], deep, .2)); all.Add(Mix(hue[i], hue[i], 0));
            all.Add(Mix(hue[i], Colors.White, .38)); all.Add(Mix(hue[i], Colors.White, .74));
        }
        return all;
    }

    // 在 Candy 里是第几个，-1 是不变
    public static int Sweet(Fish f, char ch, int c, int r, double t)
    {
        var k = f.Ink[ch].Color;
        double l = (.299 * k.R + .587 * k.G + .114 * k.B) / 255;
        if (l < .2) return -1;
        int n = l < .38 ? 0 : l < .55 ? 1 : l < .72 ? 2 : l < .88 ? 3 : 4;
        return ((int)Math.Floor((c + r * .6 - t * 9) / 3) % 8 + 8) % 8 * 5 + n;
    }

    static Brush Skin(Fish f, char ch, int c, int r, double t)
    {
        int n = t < 0 ? -1 : Sweet(f, ch, c, r, t);
        return n < 0 ? f.Ink[ch] : Candy[n];
    }
    public static Color Sugar(int n) { return ((SolidColorBrush)Candy[n]).Color; }

    static void DrawJunk(DrawingContext dc, Litter l)
    {
        var f = l.F;
        int w = f.Wide, h = f.High, turns = l.Step / 90, W = turns % 2 == 0 ? w : h, H = turns % 2 == 0 ? h : w;
        for (int pass = 0; pass < 2; pass++)
            for (int r = 0; r < h; r++)
                for (int c = 0; c < w; c++)
                {
                    char ch = f.Map[r][l.Flip ? w - 1 - c : c];
                    if (ch == '.') continue;
                    int a = c, b = r, n = h, t;
                    for (int i = 0; i < turns; i++) { t = a; a = n - 1 - b; b = t; n = n == h ? w : h; }
                    double x = a - W / 2, y = b - H / 2 - 10;
                    if (pass == 1) Box(dc, f.Ink[ch], x, y, 1, 1);
                    else { var rim = f.Ink.ContainsKey('!') ? f.Ink['!'] : FishEdge; Box(dc, rim, x - 1, y, 3, 1); Box(dc, rim, x, y - 1, 1, 3); }
                }
    }

    static void DrawCatch(DrawingContext dc, Sprite s, Pet p)
    {
        var f = p.Catch;
        if (p.OddT >= 0) { DrawOdd(dc, p); return; }
        var rim = f.Ink.ContainsKey('!') ? f.Ink['!'] : FishEdge;
        int w = Math.Max(1, (int)Math.Round(f.Wide * p.CatchSize * (1 + p.CatchFlat))), h = Math.Max(1, (int)Math.Round(f.High * p.CatchSize * (1 - p.CatchFlat)));
        bool flip = p.BedSide < 0;
        bool water = !p.Holding && Math.Abs(p.CatchX) > Pet.PoolX * .6;
        double under = Q(p.CatchY + h - 2), side = p.Holding && under < -22 ? Math.Round(p.Tilt) * Cell : 0;      // 举在头顶时跟着头一起歪
        double glint = p.Shine < 0 ? -99 : (p.Shine % 1.1) * 60 - 6;                                        // 一道亮光斜着扫过去
        if (water) dc.PushClip(new RectangleGeometry(new Rect(-200, -200, 400, 200)));                      // 水面以下看不见
        for (int pass = 0; pass < 2; pass++)
            for (int r = 0; r < h; r++)
                for (int c = 0; c < w; c++)
                {
                    char ch = f.Map[r * f.High / h][c * f.Wide / w];
                    if (ch == '.') continue;
                    int a = c - w / 2, b = r - h / 2, t;
                    if (p.Flop != 0) b += a < -w / 6 ? p.Flop : a > w / 6 ? -p.Flop : 0;                    // 扑腾：一头翘一头沉
                    for (int i = 0; i < p.CatchTurn; i++) { t = a; a = b; b = -t - 1; }
                    if (flip) a = -a - 1;
                    double x = Math.Round((p.CatchX + side) / Cell) + a, y = Math.Round(p.CatchY / Cell) + b, band = c + r - glint;
                    if (pass == 1) Box(dc, band >= 0 && band < 2 ? White : Skin(f, ch, c, r, p.Glow ? p.Breath : -1), x, y, 1, 1);
                    else { Box(dc, rim, x - 1, y, 3, 1); Box(dc, rim, x, y - 1, 1, 3); }
                }
        if (water) dc.Pop();
        if (!p.Holding || p.Tuck != 0) return;
        if (under < -22)                                      // 举到头顶：还是那两只小手，贴着身子抬起来
        {
            double hy = Math.Max(-34, under - 2);
            Hand(dc, s, side - 24, hy); Hand(dc, s, side + 16, hy);
        }
        else
        {
            double reach = Q(Math.Max(w, 9 * p.CatchSize)), lift = p.Flop * Cell;
            Hand(dc, s, -reach - 6, Q(p.CatchY) - 4 + (flip ? -lift : lift));
            Hand(dc, s, reach - 2, Q(p.CatchY) - 4 - (flip ? -lift : lift));
        }
        if (p.Shine >= 0) Sparkle(dc, p, w, h);
        if (p.Rays) DrawRays(dc, p, side, w, h);
    }

    static readonly Brush[] NoTexture = { B("#FF00DC"), B("#000000") };

    // 贴图丢了的地方：紫黑格子
    static void Missing(DrawingContext dc, double x, double y, int w, int h, int cell)
    {
        for (int r = 0; r < h; r += cell) for (int c = 0; c < w; c += cell) Box(dc, NoTexture[(r / cell + c / cell) % 2], x + c, y + r, Math.Min(cell, w - c), Math.Min(cell, h - r));
    }

    // 地面上坏掉的一块：从落点往两边铺开，过一会儿一格一格恢复，边上的先好
    static void DrawBad(DrawingContext dc, Litter l)
    {
        double t = l.Puff * .07, ground = Math.Round(l.Low / Cell) - 10, wide = 5 + 13 * Math.Min(1, t / .3);
        for (int r = -4; r < 3; r++)
            for (int c = -9; c < 9; c++)
            {
                double far = Math.Abs(c + .5) * 2;
                int dice = (c * 37 + r * 91 + 1000) * 53 % 97;                                // 每格有自己的随机数
                if (far > wide || r < 0 && -r * 2 > 9 * (1 - t / .5) + (dice % 3) * 2 - far * .35) continue;       // 地面以上只有薄薄一层，方块自己塌进去
                double heal = 1.1 + 2.7 * (.5 * dice / 97 + .5 * (1 - far / 18));
                if (t > heal) continue;
                int flip = t > heal - .22 ? 1 : 0;            // 恢复前闪一下
                Box(dc, NoTexture[(r + c + 40 + flip) % 2], c * 2, ground + r * 2, 2, 2);
            }
    }

    // 被鼠标拖着走的，和打着转的
    static void DrawOdd(DrawingContext dc, Pet p)
    {
        var f = p.Catch;
        int w = f.Wide, h = f.High;
        double cx = Math.Round(p.CatchX / Cell), cy = Math.Round(p.CatchY / Cell);
        var rim = f.Ink.ContainsKey('!') ? f.Ink['!'] : FishEdge;
        if (f.Odd == 2)                                       // 每 15 度一个样子，一格一格找它对着原图的哪里
        {
            double a = Math.Round(p.OddA / 15) * 15 * Math.PI / 180, cos = Math.Cos(a), sin = Math.Sin(a), sx = 1 + p.CatchFlat, sy = 1 - p.CatchFlat;
            int far = w / 2 + 4, side = p.BedSide < 0 ? -1 : 1;
            for (int pass = 0; pass < 2; pass++)
                for (int r = -far; r <= far; r++)
                    for (int c = -far; c <= far; c++)
                    {
                        double u = (c + .5) / sx, v = (r + .5) / sy;
                        int i = (int)Math.Floor(side * (cos * u + sin * v) + w / 2.0), j = (int)Math.Floor(cos * v - sin * u + h / 2.0);
                        if (i < 0 || i >= w || j < 0 || j >= h || f.Map[j][i] == '.') continue;
                        if (pass == 1) Box(dc, Skin(f, f.Map[j][i], i, j, p.Glow ? p.Breath : -1), cx + c, cy + r, 1, 1);
                        else { Box(dc, rim, cx + c - 1, cy + r, 3, 1); Box(dc, rim, cx + c, cy + r - 1, 1, 3); }
                    }
            return;
        }
        for (int pass = 0; pass < 2; pass++)
            for (int r = 0; r < h; r++)
                for (int c = 0; c < w; c++)
                {
                    char ch = f.Map[r][c];
                    if (ch == '.') continue;
                    double x = cx + (p.BedSide < 0 ? -(c - w / 2) - 1 : c - w / 2), y = cy + r - h / 2;
                    if (pass == 1) Box(dc, Skin(f, ch, c, r, p.Glow ? p.Breath : -1), x, y, 1, 1);
                    else { Box(dc, rim, x - 1, y, 3, 1); Box(dc, rim, x, y - 1, 1, 3); }
                }
        double l = cx - w / 2 - 2, t = cy - h / 2 - 2;        // 虚线框和鼠标
        int run = (int)(p.Breath * 8), W = w + 4, H = h + 4;
        for (int i = 0; i < W; i++) { bool on = (i + run) % 4 < 2; Box(dc, on ? FishEdge : White, l + i, t, 1, 1); Box(dc, on ? White : FishEdge, l + i, t + H - 1, 1, 1); }
        for (int i = 0; i < H; i++) { bool on = (i + run) % 4 < 2; Box(dc, on ? White : FishEdge, l, t + i, 1, 1); Box(dc, on ? FishEdge : White, l + W - 1, t + i, 1, 1); }
        for (int r = 0; r < Arrow.Length; r++)
            for (int c = 0; c < Arrow[r].Length; c++)
                if (Arrow[r][c] != '.') Box(dc, Arrow[r][c] == '#' ? FishEdge : White, cx + 2 + c, cy + 1 + r, 1, 1);
    }
    static readonly string[] Arrow = { "#......", "##.....", "#o#....", "#oo#...", "#ooo#..", "#oooo#.", "#ooooo#", "#ooo###", "#o#oo#.", "##.#oo#", "....##." };

    // 信周围半圈放射线，长短交替着闪：快看这个
    static readonly Brush RayInk = B("#F7B928");

    static void DrawRays(DrawingContext dc, Pet p, double side, int w, int h)
    {
        double cx = Math.Round((p.CatchX + side) / Cell), cy = Math.Round(p.CatchY / Cell);
        int beat = (int)(p.Breath / .18) % 2;
        for (int i = 0; i < 9; i++)
        {
            double a = (180 + i * 22.5) * Math.PI / 180, c = Math.Cos(a), s = Math.Sin(a);
            double from = 1 / Math.Sqrt(c * c / ((w / 2.0 + 4) * (w / 2.0 + 4)) + s * s / ((h / 2.0 + 4) * (h / 2.0 + 4))) + (i % 2 == beat ? 0 : 1);
            for (double k = 0; k < (i % 2 == beat ? 5 : 3); k += .5) Box(dc, RayInk, Math.Round(cx + c * (from + k)), Math.Round(cy + s * (from + k)), 1, 1);
        }
    }

    // 鱼边上一闪一闪的星星：点、十字、大十字，再收回去
    static readonly double[,] Glitter = { { -1, -.9, 0 }, { 1.05, -.6, .3 }, { .2, -1.35, .55 }, { -1.15, .5, .75 }, { 1.1, .7, 1.0 }, { -.45, -1.25, 1.2 }, { .7, -1.2, .1 }, { -.7, .1, .45 }, { .5, .3, .9 } };

    static void Sparkle(DrawingContext dc, Pet p, int w, int h)
    {
        for (int i = 0; i < (p.Catch.Rare ? 9 : 5); i++)
        {
            double t = (p.Shine - Glitter[i, 2]) % 1.3;
            if (t < 0 || t >= .5) continue;
            int n = t < .1 || t >= .4 ? 0 : t < .2 || t >= .3 ? 1 : 2;
            double x = Math.Round(p.CatchX / Cell + Glitter[i, 0] * (w / 2.0 + 3)), y = Math.Round(p.CatchY / Cell + Glitter[i, 1] * (h / 2.0 + 2));
            Box(dc, Glow, x - n, y, n * 2 + 1, 1); Box(dc, Glow, x, y - n, 1, n * 2 + 1);
            if (n > 0) Box(dc, White, x, y, 1, 1);
        }
    }

    // 拍在脸上那一下：四角几道浅浅的短线
    static void DrawSmack(DrawingContext dc, double t)
    {
        double r = 11 + Math.Floor(t / .05);
        foreach (int sx in new[] { -1, 1 })
            foreach (int sy in new[] { -1, 1 })
                for (int k = 0; k < (t < .1 ? 3 : 2); k++) Box(dc, Breeze, sx * (r + k) - (sx < 0 ? 1 : 0), -12 + sy * (6 + (r - 11) + k), 1, 1);
    }

    // 头顶的问号：蹦出来，然后轻轻上下浮。描一圈深边，什么背景上都看得清
    static void DrawAsk(DrawingContext dc, double t, double top)
    {
        double y = top + (t < .08 ? 8 : t < .16 ? 2 : t < .26 ? -4 : t % 1 < .5 ? 0 : -Cell);
        for (int pass = 0; pass < 2; pass++)
            for (int r = 0; r < AskMap.Length; r++)
                for (int c = 0; c < AskMap[r].Length; c++)
                {
                    if (AskMap[r][c] == '.') continue;
                    double x = (c - 2) * Cell, yy = y + r * Cell;
                    if (pass == 0) dc.DrawRectangle(AskEdge, null, new Rect(x - Cell, yy - Cell, Cell * 3, Cell * 3));
                    else dc.DrawRectangle(Pal['y'], null, new Rect(x, yy, Cell, Cell));
                }
    }

    // ---------- 从任务栏上拔下来的时间 ----------
    static readonly string[][] Digits = {
        new[] { ".##.", "#..#", "#..#", "#..#", "#..#", ".##." }, new[] { "..#.", ".##.", "..#.", "..#.", "..#.", ".###" },
        new[] { ".##.", "#..#", "...#", "..#.", ".#..", "####" }, new[] { "###.", "...#", ".##.", "...#", "...#", "###." },
        new[] { "#..#", "#..#", "####", "...#", "...#", "...#" }, new[] { "####", "#...", "###.", "...#", "...#", "###." },
        new[] { ".##.", "#...", "###.", "#..#", "#..#", ".##." }, new[] { "####", "...#", "..#.", "..#.", ".#..", ".#.." },
        new[] { ".##.", "#..#", ".##.", "#..#", "#..#", ".##." }, new[] { ".##.", "#..#", "#..#", ".###", "...#", ".##." } };

    // 截不到图时，自己画一张一样大小的时间
    public static BitmapSource FakeClock(DateTime now)
    {
        const int w = 26, h = 10;
        var p = new int[w * h];
        for (int i = 0; i < p.Length; i++) p[i] = unchecked((int)0xFF20242C);
        int[] d = { now.Hour / 10, now.Hour % 10, now.Minute / 10, now.Minute % 10 }, at = { 2, 7, 15, 20 };
        for (int i = 0; i < 4; i++)
            for (int r = 0; r < 6; r++)
                for (int c = 0; c < 4; c++)
                    if (Digits[d[i]][r][c] == '#') p[(2 + r) * w + at[i] + c] = -1;
        foreach (int r in new[] { 3, 6 }) p[r * w + 12] = p[r * w + 13] = -1;
        var b = BitmapSource.Create(w, h, 96, 96, PixelFormats.Pbgra32, null, p, w * 4);
        b.Freeze();
        return b;
    }

    // 画在照片前面的两只手：一左一右捏着边，右手抬起一点再拍下去
    public static void DrawHands(DrawingContext dc, Sprite s, Pet p)
    {
        if (!p.HasCard || !p.Knocking) return;
        double reach = Q(p.CardW / 2 + 4), lift = Q(p.Tap * 6);
        Hand(dc, s, p.CardX - reach, -20);
        Hand(dc, s, p.CardX + reach - 8, -20 - lift);
    }

    // 往口袋里收：靠外的手在身子侧面，另一只伸到身前，三边描一道暗边才看得出来
    static void DrawTuck(DrawingContext dc, Sprite s, Pet p)
    {
        if (p.TuckX > 12) Hand(dc, s, p.Tuck > 0 ? -24 : 16, Q(p.TuckFar));
        else
        {
            double x = Q(p.TuckX), y = Q(p.TuckFar);
            if (p.Tuck < 0) x = -x - 8;
            dc.DrawRectangle(s.Body.Fills[1], null, new Rect(x - 2, y, 12, 8));
            dc.DrawRectangle(s.Body.Fills[0], null, new Rect(x, y, 8, 6));
        }
        Hand(dc, s, p.Tuck > 0 ? 16 : -24, Q(p.TuckNear));
    }

    static void Hand(DrawingContext dc, Sprite s, double x, double y)
    {
        dc.DrawRectangle(s.Body.Fills[0], null, new Rect(Q(x), y, 8, 6));
        dc.DrawRectangle(s.Body.Fills[1], null, new Rect(Q(x), y + 6, 8, 2));
    }

    // ---------- 睡觉：随手拿出来的床和台灯，侧躺着盖被子 ----------
    const int LieSize = 80;                                   // 躺倒时先画到这张小画布上再转，单位是像素
    const double LieX = 80, LieY = 112;                       // 脚底中心在小画布里的位置（svg 单位）
    static readonly RenderTargetBitmap lying = new RenderTargetBitmap(LieSize, LieSize, 96, 96, PixelFormats.Pbgra32);
    static readonly int[] QuiltTop = { 38, 38, 38, 38, 38, 36, 36, 34, 32, 28, 22, 14, 10, 8, 8 };    // 被子每一列多高，往脚那头塌下去
    const double QuiltX = 4;
    static int Deeper(Pet p) { return p.Hat < 0 ? 10 : 0; }    // 没有帽子占着枕头：人往床头多躺几格，被子也多盖几格

    static void DrawBed(DrawingContext dc, Sprite s, Pet p)
    {
        int side = p.BedSide;
        bool asleep = p.Lie >= 1;
        double breath = asleep && p.Breath % 3 < 1.5 ? Cell : 0;
        double quilt = Q(QuiltX - Deeper(p) * Cell + (QuiltTop.Length + Deeper(p)) * Cell * (1 - p.Cover));

        double soft = p.Bed >= 1 && p.Rise >= Pet.Mattress - 1 ? 2 : 0;                  // 陷进床垫一点
        if (p.Bed >= 1) DrawProp(dc, p, true);
        double sag = p.Rise >= Pet.Mattress ? Q(Pet.Mattress * 1.3 * p.BedSoft.S) : 0;    // 床垫被压低，它也跟着低
        dc.PushTransform(new TranslateTransform(0, sag - Q(p.Rise)));
        Render(lying, LieX, LieY, d =>
        {
            DrawFigure(d, s, p);
            if (!asleep) return;
            Rect b = s.Body.Box;                              // 朝上的那侧随呼吸鼓起来，暗边换到贴地的那侧
            foreach (var part in p.Bed < 1 ? new[] { new Rect(0, -26, 0, 16) } : new[] { new Rect(-side * Cell * 2, -26, 0, 6), new Rect(-side * Cell, -20, 0, 6), new Rect(0, -14, 0, 4) })      // 头那半截被枕头垫高
            {
                double y = part.Y, h = part.Height, o = part.X;
                d.DrawRectangle(s.Body.Fills[0], null, side < 0 ? new Rect(b.Right - Cell + o, y, Cell + breath, h) : new Rect(b.X - breath + o, y, Cell + breath, h));
                if (side < 0) d.DrawRectangle(s.Body.Fills[1], null, new Rect(b.X + o, y, Cell, h));
            }
            if (p.Bed < 1) return;
            double ax = side < 0 ? -10 : -8;                  // 上面那只手软软地搭在身前
            d.DrawRectangle(s.Body.Fills[1], null, new Rect(ax, -20, 18, 8));
            d.DrawRectangle(s.Body.Fills[0], null, new Rect(side < 0 ? ax + 2 : ax, -20, 16, 6));
        });
        int deg = ((int)Math.Round(p.Lie * 9) * 10 * side + 360) % 360;
        var img = Rotate(lying, deg, LieX / Cell, (LieY - 16) / Cell);
        if (p.Soft.Moving) img = Stretch(img, 1 + p.Soft.S * .9, 1 - p.Soft.S, LieX / Cell, LowestRow(img) + 1);
        double bottom = (LowestRow(img) + 1) * Cell - LieY;   // 转到哪个角度都让最低点挨着地
        double dx = Q((-side * 4 + side * (Deeper(p) * Cell)) * p.Lie), dy = -bottom + soft;
        double show = quilt + 4;                              // 被子底下的部分不画
        if (p.Cover > 0) dc.PushClip(new RectangleGeometry(side < 0 ? new Rect(-90, -120, 90 + show, 130) : new Rect(-show, -120, 90 + show, 130)));
        dc.DrawImage(img, new Rect(dx - LieX, dy - LieY, LieSize * Cell, LieSize * Cell));
        if (p.Cover > 0) dc.Pop();
        dc.Pop();
        if (soft > 0 && p.Rise < Pet.Mattress + 2)            // 床垫前沿挡住陷下去的部分
        {
            dc.PushTransform(new TranslateTransform(Q(p.X + p.BedOff) - Q(p.X), sag));
            Side(dc, Tone[0], side, -40, -12, 74, 2);
            dc.Pop();
        }
        if (p.Cover > 0)
        {
            dc.PushTransform(new TranslateTransform(0, sag - Pet.Mattress));
            DrawQuilt(dc, p, side, quilt, breath);
            dc.Pop();
        }
        if (p.Bed > 0 && p.Bed < 1) DrawProp(dc, p, true);
        if (p.Lamp > 0) DrawProp(dc, p, false);
    }

    // 床或台灯：在手边和摆放位置之间飞，边飞边变大
    static readonly RenderTargetBitmap prop = new RenderTargetBitmap(80, 40, 96, 96, PixelFormats.Pbgra32);
    static void DrawProp(DrawingContext dc, Pet p, bool bed)
    {
        double k = bed ? p.Bed : p.Lamp, x1 = Q(p.X + p.BedOff) - Q(p.X) + (bed ? 0 : p.BedSide * 56);      // 摆好后的中心
        double x0 = p.BedSide * 28, y0 = -22;                // 手边
        var soft = bed ? p.BedSoft : p.LampSoft;
        if (k >= 1 && !soft.Moving)
        {
            dc.PushTransform(new TranslateTransform(x1, 0));
            if (bed) DrawFrame(dc, p); else DrawLamp(dc, p);
            dc.Pop();
            return;
        }
        Render(prop, 80, 76, d => { if (bed) DrawFrame(d, p); else DrawLamp(d, p); });
        if (k >= 1)
        {
            dc.DrawImage(Stretch(prop, 1 + soft.S * (bed ? .25 : .9), 1 - soft.S, 40, 38), new Rect(x1 - 80, -76, 160, 80));
            return;
        }
        double size = .12 + .88 * Math.Min(1, k * 1.35);
        double x = Q(x0 + (x1 - x0) * k), y = Q(y0 * (1 - k) - Math.Sin(Math.PI * k) * (bed ? 26 : 24));
        dc.DrawImage(Stretch(prop, size, size, 40, 38), new Rect(x - 80, y - 76, 160, 80));
    }

    // 以 (cx, cy) 为中心缩放，每格只取原图一个像素，不混色
    static BitmapSource Stretch(BitmapSource src, double kx, double ky, double cx, double cy)
    {
        int w = src.PixelWidth, h = src.PixelHeight;
        int[] a = new int[w * h], b = new int[w * h];
        src.CopyPixels(a, w * 4, 0);
        for (int y = 0; y < h; y++)
            for (int x = 0; x < w; x++)
            {
                int sx = (int)Math.Floor(cx + (x + .5 - cx) / kx), sy = (int)Math.Floor(cy + (y + .5 - cy) / ky);
                if (sx >= 0 && sx < w && sy >= 0 && sy < h) b[y * w + x] = a[sy * w + sx];
            }
        return BitmapSource.Create(w, h, 96, 96, PixelFormats.Pbgra32, null, b, w * 4);
    }

    // 木头床：床头板、床尾板、床垫、枕头，没盖的时候被子叠在床尾
    static void DrawFrame(DrawingContext dc, Pet p)
    {
        int s = p.BedSide;
        Side(dc, Wood, s, -46, -32, 6, 32); Side(dc, WoodLite, s, -46, -34, 6, 2); Side(dc, WoodDark, s, -42, -32, 2, 32);
        Side(dc, Wood, s, 34, -20, 6, 20); Side(dc, WoodLite, s, 34, -22, 6, 2); Side(dc, WoodDark, s, 38, -20, 2, 20);
        Side(dc, Wood, s, -40, -8, 74, 4); Side(dc, WoodDark, s, -40, -4, 74, 2);
        Side(dc, Tone[0], s, -40, -14, 74, 4); Side(dc, Tone[1], s, -40, -10, 74, 2);
        Side(dc, White, s, -36, -20, 36, 2); Side(dc, Tone[0], s, -38, -18, 42, 2); Side(dc, Tone[1], s, -38, -16, 44, 2);
        if (p.Cover > 0) return;
        Brush[] c = Cloth[p.Hat == 1 ? 0 : 1];
        Side(dc, c[1], s, 16, -22, 16, 2); Side(dc, c[2], s, 14, -20, 20, 4); Side(dc, c[3], s, 14, -16, 20, 2);
        Side(dc, Tone[0], s, 14, -20, 2, 6);
    }

    // 台灯：细杆，上窄下宽的灯罩，亮和灭两种颜色
    static readonly Brush[] ShadeOn = { B("#FFF3C2"), B("#FFD766"), B("#EDB23A") }, ShadeOff = { B("#B9A98A"), B("#94846A"), B("#6F624E") };
    static void DrawLamp(DrawingContext dc, Pet p)
    {
        var c = p.LampOn ? ShadeOn : ShadeOff;
        dc.DrawRectangle(Pal['K'], null, new Rect(-6, -2, 12, 2));
        dc.DrawRectangle(Pal['k'], null, new Rect(-4, -4, 8, 2));
        dc.DrawRectangle(Pal['K'], null, new Rect(-1 - 1, -34, 2, 30));
        for (int i = 0; i < 6; i++)
        {
            double w = 4 + i / 2 * 2 + 2, y = -46 + i * 2;
            dc.DrawRectangle(c[1], null, new Rect(-w, y, w * 2, 2));
            dc.DrawRectangle(c[0], null, new Rect(-w + 2, y, 4, 2));
            dc.DrawRectangle(c[2], null, new Rect(w - 2, y, 2, 2));
        }
        dc.DrawRectangle(c[2], null, new Rect(-10, -34, 20, 2));
        if (!p.LampOn) return;
        dc.DrawRectangle(ShadeOn[0], null, new Rect(-4, -32, 8, 2));     // 灯泡，和几道短短的光
        foreach (int d in new[] { -1, 1 })
        {
            dc.DrawRectangle(ShadeOn[1], null, new Rect(d < 0 ? -16 : 12, -40, 4, 2));
            dc.DrawRectangle(ShadeOn[1], null, new Rect(d < 0 ? -14 : 12, -30, 2, 2));
            dc.DrawRectangle(ShadeOn[1], null, new Rect(d < 0 ? -14 : 12, -50, 2, 2));
        }
    }

    static void DrawQuilt(DrawingContext dc, Pet p, int side, double left, double breath)
    {
        Brush[] c = Cloth[p.Hat == 1 ? 0 : 1];                // 红帽子配蓝被子，其余配红被子
        double edge = 0;
        for (int i = -Deeper(p); i < QuiltTop.Length; i++)
        {
            double x = QuiltX + i * Cell, h = Q(QuiltTop[Math.Min(QuiltTop.Length - 1, i + Deeper(p))] * (1 - p.Soft.S) + (i + Deeper(p) < 8 ? breath : 0));
            if (x < left) continue;
            if (edge == 0) edge = h;
            Side(dc, c[2], side, x, -h, Cell, h + 8);
            Side(dc, c[1], side, x, -h, Cell, Cell);          // 上沿一条亮边
            Side(dc, c[3], side, x, 6, Cell, Cell);
            if ((i + Deeper(p)) % 3 == 1)
                for (double y = 8 + (i + Deeper(p)) % 2 * 4; y < h - 6; y += 8) Side(dc, c[1], side, x, -y, Cell, Cell);
        }
        if (edge == 0) return;
        Side(dc, Tone[0], side, left, -edge, 4, edge + 8);    // 翻过来的白边
        Side(dc, Tone[2], side, left + 4, -edge, Cell, edge + 8);
    }

    // 按头朝左摆的位置画一块，头朝右时左右对调
    static void Side(DrawingContext dc, Brush b, int side, double x, double y, double w, double h)
    {
        dc.DrawRectangle(b, null, new Rect(side < 0 ? x : -x - w, y, w, h));
    }

    static int LowestRow(BitmapSource b)
    {
        int w = b.PixelWidth, h = b.PixelHeight;
        var a = new int[w * h];
        b.CopyPixels(a, w * 4, 0);
        for (int i = a.Length - 1; i >= 0; i--) if (a[i] != 0) return i / w;
        return h - 1;
    }

    static void DrawFigure(DrawingContext dc, Sprite s, Pet p)
    {
        bool moving = p.WalkAmt > .5;
        double swing = Math.Sin(p.Phase);
        double bob = moving && !p.Dragging && Math.Abs(swing) > .6 ? -Cell : 0;
        double sink = Q(Math.Max(-2, Math.Min(7, p.Sink * .9 + p.Crouch)));
        double lean = Q(p.Lean * 2) + (p.Strain && (int)(p.Breath * 12) % 4 == 0 ? Cell : 0);     // 使劲时上半身偶尔颤一下

        if (p.Skates)                                         // 站在雪橇上，整个人高两格
        {
            DrawSled(dc, 0, 0, p.SledDir, 0);
            dc.PushTransform(new TranslateTransform(0, -Cell * 2));
        }
        dc.PushTransform(new TranslateTransform(0, sink));
        for (int i = 0; i < s.Feet.Count; i++)
        {
            if (p.Dragging || p.Kick > .5)                    // 悬空：四条腿姿势一致，不各动各的
            {
                Rect f = s.Feet[i].Box;
                double knee = f.Y + Cell * 2;
                double lift = p.Dragging ? 0 : Q(Math.Min(4, Math.Max(0, p.VY) * .01));      // 掉得越快，腿一起往上收
                double sway = Q(p.PomX * .6 + (p.Dragging ? Math.Sin(p.LegPhase) * 1.2 : 0)); // 横着飞时小腿一起往后摆
                dc.PushTransform(new TranslateTransform(0, -lift - Math.Max(0, sink)));
                dc.PushClip(new RectangleGeometry(new Rect(-80, f.Y, 160, Cell * 2)));
                Moved(dc, s.Feet[i], 0, 0);
                dc.Pop();
                dc.PushClip(new RectangleGeometry(new Rect(-80, knee, 160, f.Bottom - knee)));
                Moved(dc, s.Feet[i], sway, 0);
                dc.Pop(); dc.Pop();
                continue;
            }
            if (p.Bed >= 1 && p.Lie > .4)                     // 躺在床上：腿缩起来一点，小腿软软垂着
            {
                Rect f = s.Feet[i].Box;
                double knee = f.Y + Cell;
                dc.PushClip(new RectangleGeometry(new Rect(-80, f.Y, 160, Cell)));
                Moved(dc, s.Feet[i], 0, 0);
                dc.Pop();
                dc.PushClip(new RectangleGeometry(new Rect(-80, knee, 160, Cell * 2)));
                Moved(dc, s.Feet[i], i == (p.BedSide < 0 ? 0 : s.Feet.Count - 1) ? 0 : p.BedSide * Cell, -Cell);
                dc.Pop();
                continue;
            }
            if (p.Skates && Math.Abs(p.Push) > .2)            // 发力：四条小腿一起往后蹬
            {
                Rect f = s.Feet[i].Box;
                Moved(dc, s.Feet[i], 0, -Math.Max(0, sink) - Cell * 2);
                dc.PushClip(new RectangleGeometry(new Rect(-80, f.Y + Cell * 2 - sink, 160, 20)));
                Moved(dc, s.Feet[i], Q(-p.Turn * p.Push * 4), -sink);
                dc.Pop();
                continue;
            }
            if (p.ToeUp > 0 && i == (p.Toe < 0 ? 0 : s.Feet.Count - 1))      // 打拍子：原地抬起来，上半截缩到身子后面
            {
                Moved(dc, s.Feet[i], 0, -sink - p.ToeUp * Cell);
                continue;
            }
            if (sink < 0) Moved(dc, s.Feet[i], 0, 0);         // 回弹时腿被拉长一点
            double a = i % 2 == 0 ? swing : -swing;
            double fy = moving && a > .3 ? -Cell : 0;
            Moved(dc, s.Feet[i], 0, bob - sink);              // 垫一层，身体抬起时脚不脱节
            if (fy == 0) Moved(dc, s.Feet[i], 0, -sink);
        }
        dc.PushTransform(new TranslateTransform(lean, bob));
        bool pillow = p.Bed >= 1 && p.Lie > .6;
        int tilt = pillow ? -p.BedSide * 2 : (int)Math.Round(p.Tilt), bands = Math.Abs(tilt) + 1;
        double nod = Q(p.Nod), jump = p.Hat < 0 ? nod : Q(p.Nod + p.Bounce);    // 肩膀以上整个往下沉，肚子那截被压短
        bool soft = p.Loose && !pillow && Math.Abs(tilt) < 3;
        if (soft) bands = Math.Max(2, bands);
        if (tilt == 0 && !soft) DrawUpper(dc, s, p, bob != 0, true);
        else
        {
            // 歪身子：越往上错开越多，保持整像素。切口避开帽子、眼睛和手，帽子永远是完整的一块
            double[] cut = pillow ? PillowCuts : soft ? Cuts[1] : Cuts[Math.Min(bands - 2, Cuts.Length - 1)];
            double brim = p.Hat >= 0 ? s.Body.Box.Y + Cell * 2 - Q(p.HatLift) + Q(p.HatDown) : -200;
            for (int i = 0; i < bands; i++)
            {
                double bottom = i == 0 ? 0 : Cut(cut, i - 1, brim), top = i == bands - 1 ? -120 : Cut(cut, i, brim);
                if (bottom <= top) continue;
                if (i == 0 && nod < 0) top += nod;            // 头抬高时脖子补上，不露缝
                dc.PushTransform(new TranslateTransform(Math.Sign(tilt) * i * Cell, i == 0 ? 0 : nod));
                dc.PushClip(new RectangleGeometry(new Rect(-80, top, 160, bottom - top)));
                DrawUpper(dc, s, p, bob != 0, false);
                dc.Pop(); dc.Pop();
            }
            int at = 0;
            while (at < bands - 1 && Cut(cut, at, -200) > -26) at++;
            dc.PushTransform(new TranslateTransform(Math.Sign(tilt) * at * Cell, nod));
            dc.PushClip(new RectangleGeometry(new Rect(-80, Math.Max(-120, brim), 160, 200)));       // 帽檐以上的看不见
            DrawFace(dc, s, p);
            dc.Pop(); dc.Pop();
            if (p.Phones >= 1)                                // 耳机跟着帽子走，也不切开
                Moved(dc, d => DrawPhones(d, p, s.Body.Box.X + s.Body.Box.Width / 2, p.Hat >= 0 ? brim : s.Body.Box.Y + Cell * 2), tilt * Cell, jump);
        }
        dc.Pop(); dc.Pop();
        if (p.Skates) dc.Pop();
    }
    static readonly double[][] Cuts = { new double[] { -24 }, new double[] { -16, -24 }, new double[] { -16, -24, -28 }, new double[] { -12, -16, -24, -28 } };
    static readonly double[] PillowCuts = { -14, -20 };       // 枕着枕头：从肩膀往上慢慢垫高
    static double Cut(double[] cut, int i, double brim) { return Math.Max(brim, cut[Math.Min(i, cut.Length - 1)]); }

    // 雪橇：黄色木板、红色滑轨，头上高高翘起一个卷。头朝右画，turn 是翻到第几个四分之一圈
    static readonly string[] SledMap = {
        "..........................RR.",
        ".........................R..R",
        "............................R",
        "YYYYYYYYYYYYYYYYYYYYYYYYYYyRR",
        "RRRRRRRRRRRRRRRRRRRRRRRRRRRr." };
    static readonly Dictionary<char, Brush> SledInk = new Dictionary<char, Brush> {
        { 'Y', B("#F2B632") }, { 'y', B("#C98A1E") }, { 'R', B("#D8343F") }, { 'r', B("#9C2230") } };

    static void DrawSled(DrawingContext dc, double x, double y, int dir, int turn)
    {
        int h = SledMap.Length, w = SledMap[0].Length;
        for (int r = 0; r < h; r++)
            for (int c = 0; c < w; c++)
            {
                char ch = SledMap[r][c];
                if (ch == '.') continue;
                int a = c - 13, b = r - h, t;                 // 相对木板中间
                for (int i = 0; i < turn; i++) { t = a; a = b; b = -t - 1; }
                dc.DrawRectangle(SledInk[ch], null, new Rect(Q(x) + (dir > 0 ? a : -a - 1) * Cell, Q(y) + b * Cell, Cell, Cell));
            }
    }

    // 打着转的雪橇：每 15 度一个样子，一格一格找它对着原图的哪里，所以边还是整齐的。转起来时绕着木板中间
    static void SpinSled(DrawingContext dc, double x, double y, int dir, double angle)
    {
        double a = Math.Round(angle * dir / 15) * 15 * Math.PI / 180, cos = Math.Cos(a), sin = Math.Sin(a);
        int h = SledMap.Length, w = SledMap[0].Length;
        for (int r = -16; r <= 16; r++)
            for (int c = -16; c <= 16; c++)
            {
                int i = (int)Math.Floor(cos * c + sin * r + 14.5), j = (int)Math.Floor(cos * r - sin * c + 3.5);
                if (i < 0 || i >= w || j < 0 || j >= h || SledMap[j][i] == '.') continue;
                dc.DrawRectangle(SledInk[SledMap[j][i]], null, new Rect(x + (dir > 0 ? c + 1 : -c - 2) * Cell, y + (r - 2) * Cell, Cell, Cell));
            }
    }

    // 撞上那一下：先是一个小点，炸成一颗大星芒，再散成一圈短线
    static readonly string[] BamMap = {
        ".......y.......", ".......y.......", "..y...yyy...y..", "...yy.yoy.yy...", "...yyyowoyyy...", "....yowwwoy....", "..yyowwwwwoyy..", "yyyowwwwwwwoyyy",
        "..yyowwwwwoyy..", "....yowwwoy....", "...yyyowoyyy...", "...yy.yoy.yy...", "..y...yyy...y..", ".......y.......", ".......y......." };

    static void DrawBam(DrawingContext dc, Pet p)
    {
        double x = Math.Round((p.BamX - p.X) / Cell), y = Math.Round((p.BamY - p.Y) / Cell);
        if (p.Bam < .035) { Box(dc, White, x - 2, y - 1, 5, 3); Box(dc, White, x - 1, y - 2, 3, 5); return; }
        if (p.Bam < .13)
        {
            for (int r = 0; r < 15; r++)
                for (int c = 0; c < 15; c++)
                    if (BamMap[r][c] != '.') Box(dc, BamMap[r][c] == 'w' ? White : BamMap[r][c] == 'o' ? Flame['w'] : RayInk, x - 7 + c, y - 7 + r, 1, 1);
            return;
        }
        double far = 7 + Math.Floor((p.Bam - .13) / .035) * 1.5, size = p.Bam < .23 ? 3 : 2;
        for (int i = 0; i < 8; i++)
        {
            double a = (i + .5) * Math.PI / 4, cos = Math.Cos(a), sin = Math.Sin(a);
            for (double k = 0; k < size; k++) Box(dc, RayInk, Math.Round(x + cos * (far + k)), Math.Round(y + sin * (far + k)), 1, 1);
        }
    }

    static void DrawSledPuff(DrawingContext dc, Pet p)
    {
        int n = (int)(p.SledPuff / .07);
        if (n >= PuffSize.Length) return;
        dc.PushTransform(new TranslateTransform(Q(p.SledX - p.X), Q(p.SledY - p.Y)));
        foreach (int x in new[] { -7, 7 }) { dc.PushTransform(new TranslateTransform(x * Cell, 0)); DrawPuff(dc, n, 0); dc.Pop(); }
        dc.Pop();
    }

    // 头顶绕圈的小星星，前半圈在帽子前面，后半圈在后面
    static void Stars(DrawingContext dc, Pet p, bool front)
    {
        double cx = p.BedSide * 24 * p.Lie, cy = (p.Hat >= 0 ? -48 : -36) * (1 - p.Lie) - 40 * p.Lie;    // 躺着时绕着脑袋上方转
        for (int i = 0; i < 3; i++)
        {
            double a = p.DizzyT * 5 + i * Math.PI * 2 / 3;
            if (Math.Sin(a) >= 0 == front)
                Map(dc, StarMap, cx + Math.Cos(a) * (24 - 6 * p.Lie), cy + Math.Sin(a) * 5, 0, false);
        }
    }

    // 晕眼：3x3 的圈，缺口一直在转
    static void DizzyEye(DrawingContext dc, Rect e, Brush ink, Pet p)
    {
        bool left = e.X < 0;
        double x0 = left ? e.X : e.Right - Cell * 3, y0 = e.Y;
        int gap = (int)((p.Dizzy ? p.DizzyT * 11 : p.Angle / 45.0)) % 8;
        if (!left) gap = 7 - gap;
        for (int i = 0; i < 8; i++)
            if (i != gap) dc.DrawRectangle(ink, null, new Rect(x0 + RingX[i] * Cell, y0 + RingY[i] * Cell, Cell, Cell));
    }
    // 使劲眼：左边 >，右边 <
    static void StrainEye(DrawingContext dc, Rect e, Brush ink)
    {
        bool left = e.X < 0;
        double x0 = left ? e.X : e.Right - Cell * 3;
        for (int r = 0; r < 3; r++)
            for (int c = 0; c < 2; c++)
                dc.DrawRectangle(ink, null, new Rect(x0 + (left ? (r == 1 ? 1 : 0) + c : (r == 1 ? 0 : 1) + c) * Cell, e.Y + r * Cell, Cell, Cell));
    }
    // 眯眯眼：两边都是 ^，顶上平一点才显得软
    static void HappyEye(DrawingContext dc, Rect e, Brush ink)
    {
        dc.DrawRectangle(ink, null, new Rect(e.X, e.Y, Cell * 2, Cell));
        dc.DrawRectangle(ink, null, new Rect(e.X - Cell, e.Y + Cell, Cell, Cell));
        dc.DrawRectangle(ink, null, new Rect(e.X + Cell * 2, e.Y + Cell, Cell, Cell));
    }
    static readonly int[] RingX = { 0, 1, 2, 2, 2, 1, 0, 0 }, RingY = { 0, 0, 0, 1, 2, 2, 2, 1 };

    // 眼睛和额角的冷汗。身子歪的时候整块跟着挪，不会被切口切斜
    static void DrawFace(DrawingContext dc, Sprite s, Pet p)
    {
        if (s.Eyes != null)
        {
            double ex = Q(p.Turn * 2 + p.LookX * 1.4), ey = Q(p.LookY * 1.4);
            if (p.Squeeze > 0) { ex = Math.Max(-Cell, Math.Min(Cell, ex)); ey = 0; }      // 闭上的眼睛宽一些，别贴到脸边
            dc.PushTransform(new TranslateTransform(ex, ey));
            if (p.Squeeze > 0) DrawScared(dc, s, p);
            else if (p.Strain) foreach (Rect e in s.Eyes.Rects) StrainEye(dc, e, s.Eyes.Fills[0]);
            else if (p.Speechless >= 0)                       // 无语：两条横线，刚开始那一下短一点。戴帽子时低一格
                foreach (Rect e in s.Eyes.Rects)
                {
                    double more = p.Speechless < .07 ? 0 : Cell;
                    dc.DrawRectangle(s.Eyes.Fills[0], null, new Rect(e.X < 0 ? e.X - more : e.X, e.Y + (p.Hat >= 0 ? Cell * 2 : Cell), e.Width + more, Cell));
                }
            else if (p.Happy) foreach (Rect e in s.Eyes.Rects) HappyEye(dc, p.Hat < 0 ? e : new Rect(e.X, e.Y + Cell, e.Width, e.Height), s.Eyes.Fills[0]);      // 戴帽子时低一格，不跟帽檐糊在一起
            else if (p.DizzyEyes) foreach (Rect e in s.Eyes.Rects) DizzyEye(dc, e, s.Eyes.Fills[0], p);
            else if (p.Eye > .6)
            {
                s.Eyes.Draw(dc);
                if (p.Eye > 1.27)                             // 吓到了：眼睛瞪大一格
                    foreach (Rect e in s.Eyes.Rects) dc.DrawRectangle(s.Eyes.Fills[0], null, new Rect(e.X, e.Bottom, e.Width, Cell));
            }
            else                                              // 闭眼：只留下半截，一条像素线
                for (int i = 0; i < s.Eyes.Rects.Count; i++)
                {
                    Rect e = s.Eyes.Rects[i];
                    dc.DrawRectangle(s.Eyes.Fills[i], null, new Rect(e.X, e.Bottom - Cell, e.Width, Cell));
                }
            dc.Pop();
        }
        if (p.Speechless > .25 && p.Speechless < 1.65)        // 一大滴汗从额角滑下来，只流一次
        {
            double k = Math.Max(0, Math.Min(1, (p.Speechless - .5) / 1.1)), y = Q(-26 + k * k * 16);
            int d = p.BedSide;
            Side(dc, Water, d, 16, y, Cell, Cell);
            Side(dc, Water, d, 14, y + Cell, 6, 6);
            Side(dc, Pal['z'], d, 18, y + Cell, Cell, 4);
            Side(dc, Pal['z'], d, 14, y + Cell * 3, 6, Cell);
            Side(dc, White, d, 16, y + Cell * 2, Cell, Cell);
        }
        if (p.Drops != 0)                                     // 额角挂着一大滴冷汗，一上一下往下滑
        {
            double y = -28 + (p.Breath % .8 < .4 ? 0 : Cell);
            Side(dc, Water, -p.Drops, 14, y, Cell, Cell);
            Side(dc, Water, -p.Drops, 12, y + Cell, 4, 4);
            Side(dc, Pal['z'], -p.Drops, 14, y + Cell, Cell, 4);
            Side(dc, Pal['z'], -p.Drops, 12, y + Cell * 2, 4, Cell);
        }
    }

    static void DrawUpper(DrawingContext dc, Sprite s, Pet p, bool bouncing, bool face)
    {
        double tuck = Q(8 * Math.Min(1, p.Lie * 3));          // 躺下时手收到身子后面
        if (s.ArmL != null && p.WipeSide >= 0 && !p.Holding && !(p.Both > 0 && p.BedSide > 0) && !(p.ArmOut > 0 && p.BedSide < 0)) Moved(dc, s.ArmL, tuck, Q(-p.ArmL * 12));
        if (s.ArmR != null && !p.Paw && !p.Knocking && !p.Holding && p.WipeSide <= 0 && !(p.Both > 0 && p.BedSide < 0) && !(p.ArmOut > 0 && p.BedSide > 0)) Moved(dc, s.ArmR, -tuck, Q(-p.ArmR * 12));    // 拍的那只手画在照片前面
        Rect t = s.Body.Box;
        double down = p.Hat >= 0 ? Q(p.HatDown) : 0;
        double brim = t.Y + Cell * 2 - Q(p.HatLift) + down;
        if (down > 0) dc.PushClip(new RectangleGeometry(new Rect(-80, brim - Cell, 160, 80)));   // 套在帽子里的部分看不见
        s.Body.Draw(dc);
        foreach (var o in s.Others) o.Draw(dc);
        if (p.Hat >= 0 && p.HatLift < 1 && down == 0)
            dc.DrawRectangle(HatShadow, null, new Rect(t.X, t.Y + Cell * 2, t.Width, Cell));     // 帽檐的影子
        if (face) DrawFace(dc, s, p);
        if (down > 0) dc.Pop();
        if (p.Hat < 0) Drift(dc, HeadSnow, p.HatSnow, t.X, t.Y);
        if (p.Hat >= 0) DrawHat(dc, p, t.X + t.Width / 2, brim, bouncing);
        if (face && p.Phones >= 1) DrawPhones(dc, p, t.X + t.Width / 2, brim);
        if (p.WipeSide != 0)                                  // 胳膊横过额头，手从那头抹到这头
        {
            double hx = Q(-14 + 24 * p.Wipe);
            Side(dc, s.Body.Fills[0], -p.WipeSide, 16, -30, 6, 10);
            Side(dc, s.Body.Fills[1], -p.WipeSide, 16, -20, 6, 2);
            Side(dc, s.Body.Fills[0], -p.WipeSide, hx, -34, 22 - hx, 6);
            Side(dc, s.Body.Fills[1], -p.WipeSide, hx, -28, 16 - hx, 2);
        }
        if (p.Held != Item.None && p.Scene != null)
        {
            bool right = p.ArmR > p.ArmL;
            var arm = right ? s.ArmR : s.ArmL;
            Rect a = arm != null ? arm.Box : t;
            var m = MapOf(p.Held, p.Scene);
            Map(dc, m, a.X + a.Width / 2 + (right ? 2 : -2), a.Y + Q(-(right ? p.ArmR : p.ArmL) * 12) - m.Length,
                p.Scene.ScarfKind, p.Held == Item.TwigR);
        }
    }

    // 积雪：{列, 行, 积到多少才出现}，相对部件左上角
    static readonly double[,] PomSnow = { { 2, 0, .06 }, { 3, 0, .12 }, { 1, 0, .3 }, { 4, 0, .36 }, { 2, -1, .62 }, { 3, -1, .7 } };
    static readonly double[,] DomeSnow = { { 4, 0, .1 }, { 12, 1, .16 }, { 3, 1, .22 }, { 11, 0, .28 }, { 2, 1, .4 }, { 13, 1, .44 },
        { 1, 2, .52 }, { 14, 2, .56 }, { -1, 5, .6 }, { 16, 5, .64 }, { 0, 5, .72 }, { 15, 5, .76 }, { 4, -1, .8 }, { 3, 0, .84 }, { 12, 0, .88 }, { 11, -1, .92 } };
    static readonly double[,] HeadSnow = { { 3, 0, .06 }, { 9, 0, .12 }, { 4, 0, .2 }, { 12, 0, .26 }, { 10, 0, .32 }, { 6, 0, .4 }, { 1, 0, .46 }, { 5, 0, .52 },
        { 11, 0, .58 }, { 14, 0, .64 }, { 2, 0, .7 }, { 7, 0, .74 }, { 8, 0, .78 }, { 13, 0, .82 }, { 4, -1, .86 }, { 5, -1, .9 }, { 10, -1, .94 } };

    static void Drift(DrawingContext dc, double[,] cells, double amount, double x, double y)
    {
        for (int i = 0; i < cells.GetLength(0); i++)
            if (amount > cells[i, 2])
                dc.DrawRectangle(i % 4 == 3 ? Tone[1] : White, null, new Rect(x + cells[i, 0] * Cell, y + cells[i, 1] * Cell, Cell, Cell));
    }

    // bottom 是翻边的下沿。从后往前：毛球、帽身、翻边
    static void DrawHat(DrawingContext dc, Pet p, double cx, double bottom, bool bouncing)
    {
        double cuff = bottom - HatCuff.Length * Cell, dome = cuff - HatDome.Length * Cell;
        double swing = Q(p.PomX), lag = Q(p.PomX * .45);
        int hat = grimy ? 3 : p.Hat;
        double pomY = dome - (HatPom.Length - 1) * Cell + (bouncing ? Cell : 0);
        Map(dc, HatPom, cx + swing, pomY + HatPom.Length, hat, false);
        for (int i = 0; i < HatDome.Length; i++)              // 帽顶两行比下面软，会跟着歪
            Map(dc, new[] { HatDome[i] }, cx + (i < 2 ? lag : 0), dome + i * Cell + 1, hat, false);
        Map(dc, HatCuff, cx, cuff + HatCuff.Length, hat, false);
        Drift(dc, PomSnow, p.HatSnow, Q(cx + swing - 6), Q(pomY));
        Drift(dc, DomeSnow, p.HatSnow, Q(cx - 16), dome);
    }

    static void Moved(DrawingContext dc, Action<DrawingContext> draw, double x, double y)
    {
        dc.PushTransform(new TranslateTransform(x, y)); draw(dc); dc.Pop();
    }

    static void Moved(DrawingContext dc, Part p, double x, double y)
    {
        dc.PushTransform(new TranslateTransform(x, y)); p.Draw(dc); dc.Pop();
    }

    // ---------- 雪景 ----------
    public static void DrawScene(DrawingContext dc, SnowScene s)
    {
        double m = Math.Max(0, s.Melt), mx = SnowScene.ManX;
        int rows = (int)Math.Round(s.Snow * 3);
        for (int i = 0; i < rows; i++)
        {
            double hw = Q(100 - i * 14);
            dc.DrawRectangle(i == 0 ? Tone[1] : Tone[0], null, Strip(s, -hw, hw, -(i + 1) * Cell));
        }
        if (m > 0 && s.Base != null)
        {
            double pw = Q(30 * Math.Min(1, m * 2) * (m > .8 ? (1 - m) * 5 : 1));
            dc.DrawRectangle(Water, null, Strip(s, mx - pw, mx + pw, -Cell));
        }
        if (m > .85) return;                                  // 最后只剩水洼慢慢缩小

        double k = Math.Max(.05, 1 - m * 1.15);               // 融化：一格一格往下塌
        double shake = s.Wobble > 0 && (int)(s.Wobble * 14) % 2 == 1 ? Cell : 0;
        bool stacked = s.Age[(int)Item.Eyes] >= 0;
        if (s.Base != null)
            if (s.Base.Packed) DrawPacked(dc, BodyMap, mx, 0, k, 1 + m * .4, s.BodyFrom, s.Fresh && s.Layers < 4 ? s.BodyFrom + (s.Layers == 1 ? 3 : 5) : 0); else DrawBall(dc, s.Base, 0, k, m);
        if (s.Head != null)
            if (s.Head.Packed) DrawPacked(dc, HeadMap, mx + (stacked ? shake : 0), -24 * k, k, 1 + m * .4, s.HeadFrom, s.Fresh && s.Layers > 3 ? s.HeadFrom + (s.Layers == 4 ? 5 : 3) : 0); else DrawBall(dc, s.Head, 0, k, m);
        double hx = mx + shake;
        if (m < .35)
        {
            Deco(dc, s, Item.Buttons, mx, -11 * k);
            Deco(dc, s, Item.TwigL, mx - 17, -20 * k);
            Deco(dc, s, Item.TwigR, mx + 17, -20 * k);
            Deco(dc, s, Item.Eyes, hx, -33 * k);
            Deco(dc, s, Item.Nose, hx + 4, -29 * k);
        }
        int n = Hats[s.HatKind].Length;
        Deco(dc, s, Item.Scarf, mx, Math.Min(-5, -21 * k));
        Deco(dc, s, Item.Hat, hx, Math.Min(-n, -37 * k - n));

        foreach (var p in s.Puffs) dc.DrawRectangle(FlakeBlue, null, new Rect(Q(p.X), Q(p.Y - 2), Cell, Cell));
        foreach (var f in s.Flakes)
        {
            double x = Q(f.X), y = Q(f.Y);
            if (f.Size > 1)                                   // 大雪花：小十字
            {
                dc.DrawRectangle(FlakeBlue, null, new Rect(x - 2, y, 6, 2));
                dc.DrawRectangle(FlakeBlue, null, new Rect(x, y - 2, 2, 6));
                dc.DrawRectangle(White, null, new Rect(x, y, 2, 2));
            }
            else dc.DrawRectangle(f.VY > 23 ? White : FlakeBlue, null, new Rect(x, y, 2, 2));
        }
    }

    // 地上的一条雪，摆在窗口上时不超出窗口
    static Rect Strip(SnowScene s, double l, double right, double y)
    {
        l = Q(Math.Max(l, s.ClipL)); right = Q(Math.Min(right, s.ClipR));
        return new Rect(l, y, Math.Max(0, right - l), Cell);
    }

    // 拍实的雪块；k 是融化时的高度比例，wide 是变宽的比例
    // from 以上的行还没冒出来；from 到 fat 之间是刚冒出来的，左右各胖一格
    static void DrawPacked(DrawingContext dc, string[] map, double cx, double bottom, double k, double wide, int from, int fat)
    {
        int sh = map.Length, sw = map[0].Length;
        int h = Math.Max(1, (int)Math.Round(sh * k)), w = (int)Math.Round(sw * wide / 2) * 2;
        double x0 = Q(cx - w), y0 = Q(bottom) - h * Cell;
        for (int j = 0; j < h; j++)
        {
            int row = (int)((j + .5) * sh / h);
            if (row < from) continue;
            int more = row < fat ? 1 : 0, rw = w + more * 2;
            for (int i = 0; i < rw; i++)
            {
                char ch = map[row][(int)((i + .5) * sw / rw)];
                if (ch != '.') dc.DrawRectangle(Tone[ch - 'a'], null, new Rect(x0 + (i - more) * Cell, y0 + j * Cell, Cell, Cell));
            }
        }
    }

    // ---------- 雪花球 ----------
    static readonly string[] MiniMan = { ".KKK.", "KKKKK", ".aab.", ".aab.", "RRRRR", "aaabb", "aaabb", "aabbb" };
    static readonly Brush Glass = B("#7FA9D6"), Night = B("#2F4A78"), Night2 = B("#3C5C92"), Shine = B("#D8ECFB"),
        Wood = B("#8A5A3C"), WoodDark = B("#6A4029"), WoodLite = B("#A8744F");

    // 包袱：花布裹着雪人，露出两根树枝；落地压扁一下，松开结，摊平
    static readonly string[] BundleMap = {
        ".....11........22.....",
        "....1122......2233....",
        ".....1222....2233.....",
        "......11222.2233......",
        "........112233........",
        ".........1223.........",
        ".......12233223.......",
        ".....112232222333.....",
        "b.b.11222322223233.b.b",
        ".bb1122023222202233bb.",
        "..b1222222222222233b..",
        "..112202222022220233..",
        "..112222222222222233..",
        "..112222022220222233..",
        "..122022222222222033..",
        "...12222202222022233..",
        "....33333333333333...." };
    static readonly string[] LooseMap = {
        "...11..............22...",
        "..1122....eeff....2233..",
        "...12222eeeeefff22233...",
        "..122022222222222022233.",
        "..112222202222202222233.",
        "...33333333333333333333." };
    static readonly string[] FlatMap = {
        ".11......................22.",
        "1122222222022222022222222233",
        ".33333333333333333333333333." };
    static readonly Brush Touch = B("#01000000");             // 几乎看不见，只用来接住鼠标

    static void DrawBundle(DrawingContext dc, Globe g)
    {
        var m = g.Open < .16 ? BundleMap : g.Open < .27 ? LooseMap : FlatMap;
        bool squash = g.Open > 0 && g.Open < .1;
        int n = m.Length, y = 0;
        for (int r = n - 1; r >= 0; r--)
        {
            if (squash && (r == 12 || r == 7)) continue;
            Map(dc, new[] { m[r] }, Q(g.Sway * r / n), -y * Cell - 1, g.ScarfKind, false);
            y++;
        }
    }

    // 盖在雪人上面、接住鼠标的区域
    public static void DrawTouch(DrawingContext dc)
    {
        dc.DrawRectangle(Touch, null, new Rect(-18, -26, 36, 26));
        dc.DrawRectangle(Touch, null, new Rect(-12, -50, 24, 24));
    }

    public static void DrawGlobe(DrawingContext dc, Globe g)
    {
        if (g.Bundle) { DrawBundle(dc, g); return; }
        const int d = 18;
        double x0 = -d, y0 = -8 - d * Cell + Cell;
        for (int j = 0; j < d; j++)
            for (int i = 0; i < d; i++)
            {
                if (!Inside(i, j, d, d)) continue;
                bool edge = !Inside(i - 1, j, d, d) || !Inside(i + 1, j, d, d) || !Inside(i, j - 1, d, d) || !Inside(i, j + 1, d, d);
                Brush c = edge ? Glass : j >= d - 4 ? Tone[j == d - 4 ? 0 : 1] : j > 8 ? Night2 : Night;
                dc.DrawRectangle(c, null, new Rect(x0 + i * Cell, y0 + j * Cell, Cell, Cell));
            }
        for (int r = 0; r < MiniMan.Length; r++)
            for (int c = 0; c < 5; c++)
            {
                char ch = MiniMan[r][c];
                if (ch == '.') continue;
                Brush b = ch == 'K' ? Pal['K'] : ch == 'R' ? Cloth[g.ScarfKind][2] : Tone[ch - 'a'];
                dc.DrawRectangle(b, null, new Rect(-6 + c * Cell, y0 + (d - 3 - MiniMan.Length + r) * Cell, Cell, Cell));
            }
        for (int i = 0; i < 9; i++)                           // 球里的雪花
        {
            double a = i * 2.4 + g.Phase * .35, fall = (i * .37 + g.Phase * .12) % 1;
            int fx = (int)(d / 2 + Math.Sin(a) * 6), fy = 2 + (int)(fall * (d - 6));
            if (Inside(fx - 1, fy, d, d) && Inside(fx + 1, fy, d, d))
                dc.DrawRectangle(White, null, new Rect(x0 + fx * Cell, y0 + fy * Cell, Cell, Cell));
        }
        dc.DrawRectangle(Shine, null, new Rect(x0 + 4 * Cell, y0 + 3 * Cell, 2 * Cell, Cell));
        dc.DrawRectangle(Shine, null, new Rect(x0 + 3 * Cell, y0 + 4 * Cell, Cell, 2 * Cell));
        dc.DrawRectangle(WoodLite, null, new Rect(-12, -8, 24, 2));
        dc.DrawRectangle(Wood, null, new Rect(-14, -6, 28, 4));
        dc.DrawRectangle(WoodDark, null, new Rect(-14, -2, 28, 2));
    }

    static void Deco(DrawingContext dc, SnowScene s, Item it, double x, double y)
    {
        double age = s.Age[(int)it];
        if (age < 0) return;
        Map(dc, MapOf(it, s), x, y - (age < .1 ? Cell : 0), s.ScarfKind, it == Item.TwigR);
    }

    // 像素圆：1 像素描边 + 白色 + 右下角一块阴影
    static void DrawBall(DrawingContext dc, Ball b, double shake, double k, double melt)
    {
        int w = Math.Max(1, (int)Math.Round(b.R * (1 + melt * .4))), h = Math.Max(1, (int)Math.Round(b.R * k));
        double x0 = Q(b.X + shake - w), y0 = Q((b.Y + b.R) * k) - h * Cell;
        for (int j = 0; j < h; j++)
            for (int i = 0; i < w; i++)
            {
                if (!Inside(i, j, w, h)) continue;
                bool edge = !Inside(i - 1, j, w, h) || !Inside(i + 1, j, w, h) || !Inside(i, j - 1, w, h) || !Inside(i, j + 1, w, h);
                double u = (i + .5) / w - .42, v = (j + .5) / h - .4;
                Brush c = edge ? Tone[2] : u * u + v * v > .185 ? Tone[1] : Tone[0];
                dc.DrawRectangle(c, null, new Rect(x0 + i * Cell, y0 + j * Cell, Cell, Cell));
            }
        if (!b.Rolling || w < 5) return;
        for (int i = 0; i < 3; i++)                           // 滚动时能看出在转的小坑
        {
            double a = b.Angle + i * 2.1, r = w * .27;
            int cx = (int)(w * .5 + Math.Cos(a) * r), cy = (int)(h * .5 + Math.Sin(a) * r);
            dc.DrawRectangle(Tone[3], null, new Rect(x0 + cx * Cell, y0 + cy * Cell, Cell, Cell));
        }
    }

    static bool Inside(int i, int j, int w, int h)
    {
        double u = (i + .5 - w / 2.0) / (w / 2.0 - .08), v = (j + .5 - h / 2.0) / (h / 2.0 - .08);
        return u * u + v * v <= 1;
    }
}

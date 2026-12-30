"""转换规则：转哪些文件、哪些地方先改一改、哪些由 Mac 版自己写（在 Sources/Mac 里）。"""

FILES = ['Snow.cs', 'Fishes.cs', 'Fireworks.cs', 'Pet.cs', 'Rhythm.cs', 'Art.cs', 'Words.cs', 'Letters.cs', 'Panel.cs', 'Book.cs', 'Log.cs']
MERGE = {'Pet.cs': [('FirePet.cs', 'Pet')], 'Art.cs': [('FireArt.cs', 'Art')]}      # 一个类拆成两个文件的，先接起来

RENAME = {'Globe': 'SnowGlobe'}                               # 类名：Pet 里有同名的字段，Swift 分不清
MEMBER = {'Type': 'Typing', 'max': 'hi', 'min': 'lo'}                                   # 成员名：Swift 里有别的意思
VALUES = {'Rect', 'Rectangle', 'Point', 'Color', 'Item', 'Is', 'Version', 'DateTime'}

# 只读签名，内容由 Mac 版自己写
SKIP = {
    ('Art', 'B'), ('Art', 'Mix'), ('Art', 'Render'), ('Art', 'Rotate'), ('Art', 'Double'), ('Art', 'Enlarge'), ('Art', 'Stretch'),
    ('Art', 'LowestRow'), ('Art', 'FakeClock'), ('Art', 'small'), ('Art', 'line'),
    ('PixelMenu', 'OnSourceInitialized'), ('PixelMenu', 'Place'), ('PixelMenu', 'Shut'), ('PixelMenu', 'OnClosing'), ('PixelMenu', 'OnDeactivated'), ('PixelMenu', 'Watch'),
    ('PixelPage', 'Open'), ('PixelPage', 'OnSourceInitialized'), ('Basket',) }

# 转换前先替换。每段必须正好出现一次，对不上就停下来报告
PATCH = {
    'Fireworks.cs': [
        ('if (Out >= 0 && (Out += dt) > .45) Out = -1;',
         'if (Out >= 0) Out += dt;\n        if (Out > .45) Out = -1;'),
        ('if (Blast >= 0 && (Blast += dt) > .6) Blast = -1;',
         'if (Blast >= 0) Blast += dt;\n        if (Blast > .6) Blast = -1;'),
    ],
    'Fishes.cs': [
        ('            var b = new SolidColorBrush((Color)ColorConverter.ConvertFromString("#" + s.Substring(1))); b.Freeze();\n            f.Ink[s[0]] = b;', '            f.Ink[s[0]] = Art.B("#" + s.Substring(1));'),
        ('    static Fish()\n    {\n        foreach (var f in All)\n        {\n            for (int i = 0; i < Odds.Length; i++) if (Odds[i] == f.Name) f.Odd = i + 1;\n            f.Junk = f.Name == "缺失贴图" || f.Name == "靴子" || f.Name == "空罐头" || f.Name == "水草";\n            f.Rare = f.Name == "黄金鱼" || f.Name == "腔棘鱼" || f.Name == "鲸鲨";\n        }\n    }\n', ''),
        ('Heavy = heavy, Map = map };', 'Heavy = heavy, Map = map };\n        f.Odd = name == "手绘鱼" ? 1 : name == "斗鸡眼鱼" ? 2 : name == "缺失贴图" ? 3 : 0;\n        f.Junk = f.Odd == 3 || name == "靴子" || name == "空罐头" || name == "水草";\n        f.Rare = name == "黄金鱼" || name == "腔棘鱼" || name == "鲸鲨";') ],
    'Pet.cs': [
        ('                    wait = gaps[at++];\n',
         '                    wait = gaps[at]; at++;\n'),
        ('                if (at < plan.Length && (wait -= dt) <= 0)\n',
         '                if (at < plan.Length) wait -= dt;\n                if (at < plan.Length && wait <= 0)\n'),
        ('    public long Id;\n    public double L, R, Y, Bottom, WinL, WinR;', '    public const long Dock = 4611686018427387904;             // Mac 的 Dock 当成一个特殊的窗口\n    public long Id;\n    public double L, R, Y, Bottom, WinL, WinR;'),
        ('''    // 很晚了：走到时间旁边，把时间拔出来放在胸前，拍一拍给你看，再塞回去，伸个懒腰，示范一下睡觉
''', '''    // 很晚了：手往旁边一伸掏出一块时间牌子，放在胸前拍一拍给你看，再收起来，伸个懒腰，示范一下睡觉（原版是从任务栏上拔，Mac 的时钟不在脚边）
'''),
        ('''        foreach (var _ in Descend()) yield return 0;
        double at = double.NaN;
        foreach (double c in Clocks)
            if (On == null && c > RunEdge(-1) && c < RunEdge(1) && (double.IsNaN(at) || Math.Abs(c - X) < Math.Abs(at - X))) at = c;
        if (double.IsNaN(at)) yield break;                    // 这块屏幕上没有时间

        int side = at - 24 - HalfW > RunEdge(-1) ? 1 : -1;    // 站在时间左边，用右手指；左边没地方就反过来
        foreach (var _ in WalkTo(at - side * 24, WalkSpeed * 1.6)) yield return 0;
        if (Math.Abs(X - (at - side * 24)) > 30) yield break;
        tTurn = side; gazeX = side; gazeY = 1;                // 低头看见时间，伸手去够
        foreach (var _ in Wait(.5)) yield return 0;
        Reach(side, -.75); tSink = 4;
        foreach (var _ in Wait(.4)) yield return 0;
        Strain = true; tTilt = -side; tSink = 1;              // 先拽一下，纹丝不动（歪 2 格会从眼睛中间错开，所以只歪 1 或 3 格）
        foreach (var _ in Struggle(.45, side)) yield return 0;
        Strain = false; tTilt = 0; tSink = 5;                 // 松劲，喘口气
        foreach (var _ in Wait(.28)) yield return 0;
        if (Snap != null) Snap(at);                           // 就在这时截图
        HasCard = CardSunk = true; CardX = at - X; CardY = CardH / 2;
        Strain = true; tTilt = -side * 3; tSink = 2;          // 再来，整个人往后仰，时间一点点冒出来
        foreach (var _ in Slide(CardX, CardH / 2 - 13, .2, 0)) yield return 0;
        foreach (var _ in Struggle(.45, side)) yield return 0;
        Strain = false; tEye = Eye = 1.3; tSink = -1;         // 啵的一下整张拔出来，自己也吓一跳
        foreach (var _ in Slide(CardX, -CardH / 2 - 12, .1, 0)) yield return 0;
        CardSunk = false;
        Chips(6, side, CardX, -2);
        tArmL = side < 0 ? 1 : .2; tArmR = side > 0 ? 1 : .2;
        foreach (var _ in Wait(.3)) yield return 0;
        tEye = 1; tTilt = 0; tSink = 0; tTurn = 0;
        foreach (var _ in Slide(0, CardHeld, .3, 8)) yield return 0;
''', '''        int side = rnd.Next(2) * 2 - 1;
        tTurn = side; gazeX = side; gazeY = 1; Reach(side, .9);
        foreach (var _ in Wait(.25)) yield return 0;
        if (Snap != null) Snap(X);
        double w = CardW, h = CardH, held = CardHeld;
        HasCard = sliding = true;
        for (double t = 0; t < .32; t += dt)                  // 从手边飞到胸前，边飞边变大
        {
            double k = Smooth(t / .32);
            CardW = w * (.5 + .5 * k); CardH = h * (.5 + .5 * k);
            CardX = side * 28 * (1 - k); CardY = -22 + (held + 22) * k - Math.Sin(k * Math.PI) * 8;
            yield return 0;
        }
        CardW = w; CardH = h; CardX = 0; CardY = held; sliding = false;
        tTurn = 0;
'''),
        ('''        Knocking = false;                                     // 塞回任务栏里
        tTurn = side; gazeX = side; gazeY = 1;
        foreach (var _ in Slide(at - X, -CardH / 2 - 4, .35, 6)) yield return 0;
        CardSunk = true; Reach(side, -.75); tSink = 4;
        foreach (var _ in Slide(at - X, CardH / 2 + 1, .4, 0)) yield return 0;
        HasCard = CardSunk = false;
        foreach (var _ in Wait(.25)) yield return 0;
''', '''        Knocking = false;                                     // 收回身边
        tTurn = side; gazeX = side; gazeY = 1; Reach(side, .9);
        sliding = true;
        for (double t = 0; t < .28; t += dt)
        {
            double k = 1 - Smooth(t / .28);
            CardW = w * (.5 + .5 * k); CardH = h * (.5 + .5 * k);
            CardX = side * 28 * (1 - k); CardY = -22 + (held + 22) * k - Math.Sin(k * Math.PI) * 8;
            yield return 0;
        }
        HasCard = sliding = false; CardW = w; CardH = h;
        foreach (var _ in Wait(.25)) yield return 0;
'''),
        ('Late && nudgeIn <= 0 && Clocks.Count > 0', 'Late && nudgeIn <= 0'),
        ('p.Y < Floor - 40 &&', 'p.Y < Floor - (p.Id == Plat.Dock ? 12 : 40) &&'),        # 调大以后 Dock 相对很矮，也要上得去
        ('public IEnumerable<long> Watched()', 'public HashSet<long> Watched()'),
        ('Kind = blown++ % 2, X = -s * (Phones > 0 ? 34 : 29), Y = -32, VX = -s * 5, VY = -13, Life = 1.3 });', 'Kind = blown % 2, X = -s * (Phones > 0 ? 34 : 29), Y = -32, VX = -s * 5, VY = -13, Life = 1.3 });\n            if (t >= blown * .62) blown++;'),
        ('            if ((next -= dt) <= 0)\n', '            next -= dt;\n            if (next <= 0)\n'),
        ('if (lately.Contains(f) || (r -= f.Chance) >= 0) continue;', 'if (lately.Contains(f)) continue;\n            r -= f.Chance;\n            if (r >= 0) continue;'),
        # 放烟花：日期换成“离跨年零点还有多少秒”
        ('    public Func<DateTime> Now = () => DateTime.Now;',
         '    public Func<double> ToNewYear = () => Mac.ToNewYear();   // 离最近的跨年零点还有多少秒，过了就是负的'),
        ('    bool Eve { get { var n = Now(); return n.Month == 12 && n.Day == 31 && n.Hour >= 18 || n.Month == 1 && n.Day == 1; } }',
         '    bool Eve { get { double n = ToNewYear(); return n <= 21600 && n > -86400; } }'),
        ('        var n = Now();\n        var y = n.AddSeconds(25);\n        return y.Month == 1 && y.Day == 1 && y.Hour == 0 && y.Minute < 10 && wished != y.Year;',
         '        double n = ToNewYear();\n        return n <= 25 && n > -575 && wished != Mac.NewYear();'),
        ('    bool Soon { get { var n = Now(); return n.Month == 12 && n.Day == 31 && n.TimeOfDay.TotalSeconds > 86400 - 90 && wished != n.Year + 1; } }',
         '    bool Soon { get { double n = ToNewYear(); return n > 0 && n < 90 && wished != Mac.NewYear(); } }'),
        ('int y = Now().AddSeconds(25).Year;',
         'int y = Mac.NewYear();'),
        ('        var toGo = new DateTime(Now().Year, 12, 31).AddDays(1) - Now();                   // 离零点还有多久',
         '        double toGo = ToNewYear();                            // 离零点还有多久'),
        ('kind == 2 && toGo.TotalSeconds < 30',
         'kind == 2 && toGo > 0 && toGo < 30'),
        ('Number = Now().AddMonths(1).Year',
         'Number = Mac.NewYear()'),
        ('Math.Max(2, (new DateTime(Now().AddHours(1).Year, 1, 1) - Now()).TotalSeconds)',
         'Math.Max(2, ToNewYear())'),
        ('        IEnumerator<int> w = WalkTo(target, 16).GetEnumerator();\n        while (w.MoveNext()) {', '        foreach (var _ in WalkTo(target, 16)) {') ],
    'Rhythm.cs': [
        ('Array.Clear(hit, 0, N);', 'for (int i = 0; i < N; i++) hit[i] = 0;'),
        ('shortAvg += (e - shortAvg) * Bin / .8;', 'bins++; shortAvg += (e - shortAvg) * Bin / .8;'),
        ('1.0 / ++bins', '1.0 / bins') ],
    'Art.cs': [
        ('        double n = (Hash(i, j) * (1 - a) + Hash(i + 1, j) * a) * (1 - b) + (Hash(i, j + 1) * (1 - a) + Hash(i + 1, j + 1) * a) * b;',
         '        double up = Hash(i, j) * (1 - a) + Hash(i + 1, j) * a, dn = Hash(i, j + 1) * (1 - a) + Hash(i + 1, j + 1) * a;\n        double n = up * (1 - b) + dn * b;'),
        ('                    Box(dc, w.Burnt ? SmokeInk[r < Jag[c] + 1 || c == 12 || r == 9 ? 2 : (r * 5 + c * 3) % 7 == 0 ? 1 : 0] : CakeInk[CakeMap[r][c]], x - 6 + c, y + r, 1, 1);',
         '                    int dark = r < Jag[c] + 1 || c == 12 || r == 9 ? 2 : (r * 5 + c * 3) % 7 == 0 ? 1 : 0;\n                    Brush ink = w.Burnt ? SmokeInk[dark] : CakeInk[CakeMap[r][c]];\n                    Box(dc, ink, x - 6 + c, y + r, 1, 1);'),
        ('new RenderTargetBitmap(LieSize, LieSize, 96, 96, PixelFormats.Pbgra32)', 'new RenderTargetBitmap(LieSize, LieSize)'),
        ('new RenderTargetBitmap(80, 40, 96, 96, PixelFormats.Pbgra32)', 'new RenderTargetBitmap(80, 40)'),
        ('var k = f.Ink[ch].Color;', 'var k = f.Ink[ch];'),
        ('((SolidColorBrush)Candy[n]).Color', 'Candy[n]'),
        # 灰一块一块掉：Mac 的画笔只会按矩形裁剪
        ('        if (p.Grime < 1)\n        {\n            DrawFigure(dc, s, p);\n            var g = new StreamGeometry();\n            using (var c = g.Open())\n                for (int y = -30; y < 0; y++)\n                {\n                    int from = 99;\n                    for (int x = -15; x <= 15; x++)\n                    {\n                        bool eye = y >= -16 && y < -10 && (x >= -8 && x < -2 || x >= 2 && x < 8);\n                        bool on = x < 15 && (eye ? .5 : Stain(x, y)) < p.Grime;\n                        if (on && from == 99) from = x;\n                        if (on || from == 99) continue;\n                        double l = (from + Math.Round(p.Lean)) * Cell, r = (x + Math.Round(p.Lean)) * Cell, t = y * Cell;\n                        c.BeginFigure(new Point(l, t), true, true);\n                        c.LineTo(new Point(r, t), false, false); c.LineTo(new Point(r, t + Cell), false, false); c.LineTo(new Point(l, t + Cell), false, false);\n                        from = 99;\n                    }\n                }\n            g.Freeze();\n            dc.PushClip(g);\n        }\n        grimy = true;\n        DrawFigure(dc, s.Black, p);\n        grimy = false;\n        if (p.Grime < 1) dc.Pop();\n',
         '        grimy = true;\n        if (p.Grime >= 1) DrawFigure(dc, s.Black, p);\n        else\n        {\n            grimy = false; DrawFigure(dc, s, p); grimy = true;\n            Render(soot, 80, 120, d => DrawFigure(d, s.Black, p));\n            double lean = Math.Round(p.Lean);                 // 先画到小图上，把已经掉了灰的格子擦掉\n            Mac.Keep(soot, (i, j) => Dirty(i - 40 - (int)lean, j - 60, p.Grime));\n            dc.DrawImage(soot, new Rect(-80, -120, 160, 160));\n        }\n        grimy = false;\n'),
        ('    static bool grimy;\n',
         '    static bool grimy;\n    static readonly RenderTargetBitmap soot = new RenderTargetBitmap(80, 80);\n    static bool Dirty(int x, int y, double grime)\n    {\n        if (x < -15 || x > 14 || y < -30 || y > -1) return false;\n        bool eye = y >= -16 && y < -10 && (x >= -8 && x < -2 || x >= 2 && x < 8);\n        return (eye ? .5 : Stain(x, y)) < grime;\n    }\n'),
        ('text -= Length(line++) + 1;', '{ text -= Length(line) + 1; line++; }') ],
    'Words.cs': [
        ('CultureInfo.CurrentUICulture.TwoLetterISOLanguageName == "zh" ? "zh" : "en"', 'Mac.Language()'),
        ('        string en;\n        return Lang == "en" && English.TryGetValue(zh, out en) ? en : zh;', '        return Lang == "en" && English.ContainsKey(zh) ? English[zh] : zh;'),
        ('"拔时间"', '"看时间"'),
        ('"Start with Windows"', '"Open at login"') ],
    'Letters.cs': [
        ('public static string[] Of(char c) { string[] g; return map.TryGetValue(c, out g) ? g : null; }', 'public static string[]? Of(char c) { if (map.ContainsKey(c)) return map[c]; return null; }') ],
    'Panel.cs': [
        ('    readonly System.Diagnostics.Stopwatch age = System.Diagnostics.Stopwatch.StartNew();\n', ''),
        ('        ShowInTaskbar = false; Topmost = true;\n', '        Topmost = true;\n'),
        ('"拔时间"', '"看时间"'),
        ('    string dirty;', '    string? dirty;'),
        (' MoreHigh(ref h);', ''), ('        MoreTabs(tabs);\n', ''), (' else MorePaint(g);', ''),
        ('    // 自己编译时可以另外加标签页；没有加就什么都不做\n    partial void MoreTabs(List<string> names);\n    partial void MoreHigh(ref int high);\n    partial void MorePaint(Pix g);\n', ''),
        ('new RenderTargetBitmap(40, 38, 96, 96, System.Windows.Media.PixelFormats.Pbgra32)', 'new RenderTargetBitmap(40, 38)'),
        ('        var p = new int[40 * 38];\n        small.CopyPixels(p, 160, 0);\n', '        var p = small.Px;\n'),
        ('try { System.Diagnostics.Process.Start(page); } catch (Exception) { }', 'Mac.Open(page);'),
        ('string.Format("{0:00}:{1:00}", minutes / 60, minutes % 60)', 'Mac.Two(minutes / 60) + ":" + Mac.Two(minutes % 60)'),
        ('new[] { "版本", Updates.Show(Updates.Mine),', 'new[] { "版本", Updates.Show(Updates.Mine) + " Mac",') ],
    'Book.cs': [
        ('string day = e.First.ToString("yyyy.MM.dd", CultureInfo.InvariantCulture)', 'string day = e.Day'),
        ('var k = f.Ink[ch].Color; return Color.FromArgb(k.R, k.G, k.B);', 'return f.Ink[ch];'),
        ('var k = Art.Sugar(n); return Color.FromArgb(k.R, k.G, k.B);', 'return Art.Sugar(n);'),
        ('{ string[] s; return all.TryGetValue(f.Name, out s) ? s[Words.Lang == "en" ? 1 : 0] : ""; }', '{ return all.ContainsKey(f.Name) ? all[f.Name][Words.Lang == "en" ? 1 : 0] : ""; }'),
        ('{ string[] s; return all.TryGetValue(f.Name, out s) && s.Length > 3 ? s[Words.Lang == "en" ? 3 : 2] : ""; }', '{ return all.ContainsKey(f.Name) && all[f.Name].Length > 3 ? all[f.Name][Words.Lang == "en" ? 3 : 2] : ""; }') ],
    'Log.cs': [
        ('public static Log Read(string text)', 'public static Log Read(string? text)'),
        ('        using (var b = new Bitmap(1, 1))\n        {\n            var g = new Pix(b);\n            using (g.G) foreach', '        {\n            var g = new Pix(1, 1);\n            foreach') ],
}

# Mac 版自己写的类长什么样，给转换器看类型用
STUBS = '''
enum Is { Idle, Checking, Latest, Found, Loading, Failed }
class Random { Random(int seed); double NextDouble(); int Next(int n); }
class Color { int R, G, B; double GetHue(); static Color FromRgb(int r, int g, int b); static Color FromArgb(int r, int g, int b); static Color FromArgb(int v); }
static class Colors { static Color White; }
class Rect { double X, Y, Width, Height, Left, Top, Right, Bottom; Rect(double x, double y, double w, double h); }
class Point { int X, Y; Point(int x, int y); }
class Rectangle { int X, Y, Width, Height, Right, Bottom; Rectangle(int x, int y, int w, int h); bool Contains(Point p); }
class DateTime { int Hour, Minute; }
class Version { Version(int a, int b, int c); }
class TranslateTransform { TranslateTransform(double x, double y); }
class RectangleGeometry { RectangleGeometry(Rect r); }
class BitmapSource { int PixelWidth, PixelHeight; int[] Px; BitmapSource(int w, int h); }
class DrawingContext { void DrawRectangle(Color c, object pen, Rect r); void PushTransform(TranslateTransform t); void PushClip(RectangleGeometry g); void Pop(); void DrawImage(BitmapSource b, Rect r); }
class Part { List<Rect> Rects; List<Color> Fills; Rect Box; void Draw(DrawingContext dc); }
class Sprite { Part Body, ArmL, ArmR, Eyes; List<Part> Feet, Others; Sprite Black; }
class Pix { static Color Ink, Paper, Card, Edge, Faint, Clay, Dark, Light, White; static Color C(int v); Pix(int w, int h);
    void Fill(Color c, int x, int y, int w, int h); void Block(Color c, int x, int y, int w, int h); int Wide(string s); void Text(string s, Color c, int x, int y);
    void Center(string s, Color c, Rectangle r); void Map(string[] m, Color c, int x, int y); }
class Spot { Rectangle R; Action Click; Action<int, int> Drag; }
class PixelWindow { int Wide, High, Scale; double Dpi; string Title; bool Topmost; PixelWindow(string title, double dpi); virtual void Paint(Pix g); void Redraw(); void Small(string s, Color c, int x, int y);
    Spot Hot(Rectangle r, Action click); bool Over(Rectangle r); bool Down(Rectangle r); void Button(Pix g, string text, int x, int y, int w, int h, bool on, Action click);
    virtual void Grip(Point p); virtual void Released(); void Close(); void DragMove(); }
class Entry { int Count; string Day; }
static class Basket { static Entry Of(Fish f); static Entry Shiny(Fish f); static int Kinds, Shinies; }
static class Settings { static string Get(string name, string otherwise); static int GetInt(string name, int otherwise); static Color GetColor(string name, Color otherwise); static void Set(string name, string v); static void Set(string name, Color c); }
static class Updates { static Is Now; static Version? Next; static Version Mine; static string? Said; static string Web; static string Show(Version v); }
static class Mac { static string Language(); static void Open(string page); static string Two(int n); static double ToNewYear(); static int NewYear(); static void Keep(BitmapSource b, Func<int, int, bool> f); }
'''

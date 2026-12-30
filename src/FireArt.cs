using System;
using System.Collections.Generic;
using System.Windows;
using System.Windows.Media;

static partial class Art
{
    // 每种颜色从亮到暗：刚炸开、亮、主色、快灭了
    static readonly Brush[][] Sparks = {
        new[] { B("#FFF3D6"), B("#FFD84F"), B("#F2A62E"), B("#A8641C") },       // 0 金
        new[] { B("#FFE3E3"), B("#FF7A7F"), B("#E23B4E"), B("#8E2338") },       // 1 红
        new[] { B("#DDF3FF"), B("#6FC3FF"), B("#2F86E0"), B("#1E4C94") },       // 2 蓝
        new[] { B("#E2FFE9"), B("#74E09A"), B("#2FAE6C"), B("#1D6B4A") },       // 3 绿
        new[] { B("#F6E4FF"), B("#C98BFF"), B("#9350DE"), B("#56308A") },       // 4 紫
        new[] { B("#FFE9DD"), B("#F0A182"), B("#D97757"), B("#8C4630") },       // 5 它自己的颜色
        new[] { B("#FFE4F0"), B("#FF92BC"), B("#F0607F"), B("#932A4E") },       // 6 粉
        new[] { B("#FFFFFF"), B("#FFFFFF"), B("#DCE6F5"), B("#8FA0BC") } };     // 7 白
    static readonly Dictionary<char, Brush> CakeInk = new Dictionary<char, Brush> {
        { 'R', B("#D8343F") }, { 'r', B("#9C2230") }, { 'Y', B("#F6C343") }, { 'y', B("#C98A1E") }, { 'K', B("#3A1D22") }, { 'P', B("#F07F88") } };
    static readonly string[] CakeMap = {
        "RKKRKKRKKRKKr",
        "PRRRRRRRRRRRr",
        "YYYYYYYYYYYYy",
        "PRRRRRYRRRRRr",
        "PRRRRYYYRRRRr",
        "PRRRYYYYYRRRr",
        "PRRRRYYYRRRRr",
        "PRRRRRYRRRRRr",
        "YYYYYYYYYYYYy",
        "rrrrrrrrrrrrr" };
    static readonly int[,] Fuses = { { 6, -11 }, { 7, -12 }, { 8, -12 }, { 9, -11 }, { 9, -10 }, { 9, -9 }, { 10, -8 }, { 11, -8 }, { 12, -8 } };
    static readonly int[] Jag = { 4, 3, 5, 6, 5, 7, 6, 4, 5, 3, 2, 4, 3 };
    static readonly Brush FuseInk = B("#5B4A3C");

    static double Hash(double a, double b) { double v = Math.Sin(a * 127.1 + b * 311.7) * 43758.5453; return v - Math.Floor(v); }

    // 画在原点：地上的烟花筒，和它上方的天空
    public static void DrawShow(DrawingContext dc, FireShow w)
    {
        foreach (var s in w.Shells) if (s.Age < 0) DrawRise(dc, s); else DrawBurst(dc, s);
        if (w.Box && w.In > 0)
        {
            double k = w.In, x = Math.Round(w.Side * 21 * (1 - k)), y = -10 - Math.Round(Math.Sin(Math.PI * k) * 5) + (w.Kick > .07 ? 1 : 0);
            for (int r = 0; r < 10; r++)
                for (int c = 0; c < 13; c++)
                {
                    if (y + r >= 0 || w.Burnt && r < Jag[c]) continue;
                    Box(dc, w.Burnt ? SmokeInk[r < Jag[c] + 1 || c == 12 || r == 9 ? 2 : (r * 5 + c * 3) % 7 == 0 ? 1 : 0] : CakeInk[CakeMap[r][c]], x - 6 + c, y + r, 1, 1);
                }
            int n = (int)Math.Ceiling(w.Fuse * 9);
            for (int i = 0; i < n; i++) Box(dc, FuseInk, w.Side > 0 ? x + Fuses[i, 0] : x - Fuses[i, 0], y + 10 + Fuses[i, 1], 1, 1);
            if (w.Lit && n > 0) DrawFizz(dc, x + w.Side * Fuses[n - 1, 0], y + 10 + Fuses[n - 1, 1], w.T);
            if (w.Kick > 0) for (int i = 0; i < 5; i++) Box(dc, Sparks[0][i % 3], x - 3 + Math.Floor(Hash(i, 3) * 7), y - 1 - Math.Floor(Hash(i, 9) * 5), 1, 1);
        }
        if (w.Ash > 0) DrawAsh(dc, w);
        if (w.Blast >= 0) DrawBlast(dc, w.Blast);
        if (w.Out >= 0) DrawPuff(dc, Math.Min(5, (int)(w.Out / .075)), 0);
    }

    // 引线头上滋滋冒的火花
    static void DrawFizz(DrawingContext dc, double x, double y, double t)
    {
        int f = (int)(t * 16);
        Box(dc, Sparks[0][1], x - 1, y, 3, 1); Box(dc, Sparks[0][1], x, y - 1, 1, 3); Box(dc, Sparks[0][0], x, y, 1, 1);
        for (int i = 0; i < 5; i++)
        {
            double a = Hash(f, i) * 6.28, r = 2 + Math.Floor(Hash(i, f) * 3);
            Box(dc, Sparks[0][1 + i % 2], x + Math.Round(Math.Cos(a) * r), y + Math.Round(Math.Sin(a) * r), 1, 1);
        }
    }

    // 窜上去：越往上越慢，身后拖一道火星
    static void DrawRise(DrawingContext dc, Rocket s)
    {
        for (int i = 9; i >= 0; i--)
        {
            double k = (s.T - i * .022) / s.Rise;
            if (k < 0) continue;
            double e = 1 - (1 - k) * (1 - k), wob = Math.Sin(k * 14 + s.Hue) * (i > 0 ? 1 : .6);
            double x = Math.Round(s.X * e / Cell + wob * .6), y = Math.Round((-20 + (s.Y + 20) * e) / Cell) + (i > 5 ? i - 5 : 0);
            if (i > 3 && Hash(i, (int)(s.T * 20)) < .4) continue;
            Box(dc, Sparks[i == 0 ? 7 : 0][Math.Min(3, i / 3)], x, y, 1, i == 0 ? 2 : 1);
        }
    }

    static void DrawBurst(DrawingContext dc, Rocket s)
    {
        double cx = Math.Round(s.X / Cell), cy = Math.Round(s.Y / Cell), t = s.Age;
        if (t < .1)                                           // 炸开的一下闪光
        {
            int r = t < .05 ? 3 : 5;
            Box(dc, White, cx - r, cy, r * 2 + 1, 1); Box(dc, White, cx, cy - r, 1, r * 2 + 1);
            Box(dc, White, cx - 2, cy - 2, 5, 5); Box(dc, White, cx - 3, cy - 1, 7, 3); Box(dc, White, cx - 1, cy - 3, 3, 7);
        }
        int tail = s.Shape ? 1 : s.Kind == Rocket.Willow ? 7 : s.Kind == Rocket.Ball ? 4 : 2;
        double step = s.Kind == Rocket.Willow ? .07 : .045;
        for (int j = tail - 1; j >= 0; j--)
            for (int i = 0; i < s.Motes.Count; i++)
            {
                var m = s.Motes[i];
                double u = t - m.Late - j * step;
                if (u < 0) continue;
                double k = u / (s.Life - m.Late), x, y;
                if (s.Shape)                                  // 摆成图案：撑开，停一会儿，再散着往下掉
                {
                    double e = 1 - Math.Exp(-9 * u), hold = s.Life - 1.1, fall = Math.Max(0, u - hold - Hash(i, 5) * .35);
                    x = m.DX * e + (Hash(i, 2) - .5) * fall * 7; y = m.DY * e + 9 * fall * fall + (u % .9 < .45 ? 0 : 0);
                    k = u < .12 ? .04 : fall > 0 ? .6 + fall * .7 : Hash(i, (int)(u * 7)) < .1 ? .04 : .3;
                }
                else
                {
                    double drag = s.Kind == Rocket.Willow ? 2.6 : 4.2, e = 1 - Math.Exp(-drag * u);
                    x = m.DX * e; y = m.DY * e + (s.Kind == Rocket.Willow ? 5.2 : 3.2) * u * u;
                    k += j * .11;
                }
                if (k >= 1) continue;
                if (k > .62 && Hash(i, (int)(t * 14) + j) < (k - .62) * 2.2) continue;        // 快灭的时候一闪一闪
                int tone = k < .07 ? 0 : k < .34 ? 1 : k < .68 ? 2 : 3;
                if (s.Kind == Rocket.Ring && k > .55 && Hash(i, (int)(t * 12)) > .7) tone = 0;
                if (cy + Math.Round(y) >= -1) continue;
                int big = j == 0 && k < (s.Shape ? .72 : .6) ? 2 : 1;       // 火星头两格大，快灭时缩成一格
                Box(dc, Sparks[m.Hue][tone], cx + Math.Round(x), cy + Math.Round(y), big, big);
            }
    }

    // 贴脸炸开：一团尖角的火光，再散成黑烟
    static void DrawBlast(DrawingContext dc, double t)
    {
        int n = (int)(t / .06);
        if (n > 4) return;
        double[] size = { 12, 21, 24, 22, 17 };
        for (int pass = 0; pass < 4; pass++)
        {
            double r = size[n] * (1 - pass * .24) - n;
            if (r <= 1) continue;
            Brush b = pass == 0 ? Flame['r'] : pass == 1 ? Flame['o'] : pass == 2 ? Flame['y'] : Flame['w'];
            for (int y = -25; y <= 25; y++)
            {
                int from = 99, to = -99;
                for (int x = -25; x <= 25; x++)
                {
                    double a = Math.Atan2(y, x), edge = r * (.78 + .22 * Math.Cos(a * 9 + n));
                    if (x * x + y * y <= edge * edge) { from = Math.Min(from, x); to = Math.Max(to, x); }
                }
                if (to >= from && y - 9 < 0) Box(dc, b, from, y - 9, to - from + 1, 1);
            }
        }
    }

    // 抖下来的灰，在脚两边堆成两小堆
    static readonly string[] AshL = { ".....#....", "...##+#...", ".#+####+#." }, AshR = { "..........", "....#+....", "..+####+.." };
    static void DrawAsh(DrawingContext dc, FireShow w)
    {
        double x = Math.Round((w.AshX - w.X) / Cell);
        for (int side = 0; side < 2; side++)
        {
            var m = side == 0 ? AshL : AshR;
            for (int r = 0; r < 3; r++)
                for (int c = 0; c < 10; c++)
                    if (m[r][c] != '.' && w.Ash > (2 - r) * .3 + Math.Abs(c - 4.5) * .07) Box(dc, SmokeInk[m[r][c] == '+' ? 1 : 0], x + (side == 0 ? -17 : 7) + c, r - 3, 1, 1);
        }
    }

    // 身上还剩一部分灰：干净的画一遍，再把没抖掉的那几块盖上去。眼睛整只一起变
    static bool grimy;
    // 哪里的灰先掉（大的先掉）：一团一团的，不规则
    static double Stain(int x, int y)
    {
        double u = (x + 100) / 4.5, v = (y + 100) / 3.7, i = Math.Floor(u), j = Math.Floor(v), a = u - i, b = v - j;
        a = a * a * (3 - 2 * a); b = b * b * (3 - 2 * b);
        double n = (Hash(i, j) * (1 - a) + Hash(i + 1, j) * a) * (1 - b) + (Hash(i, j + 1) * (1 - a) + Hash(i + 1, j + 1) * a) * b;
        return Math.Max(.03, Math.Min(.97, n * .88 + Hash(x, y) * .12));
    }
    static void DrawGrimy(DrawingContext dc, Sprite s, Pet p)
    {
        if (p.Grime < 1)
        {
            DrawFigure(dc, s, p);
            var g = new StreamGeometry();
            using (var c = g.Open())
                for (int y = -30; y < 0; y++)
                {
                    int from = 99;
                    for (int x = -15; x <= 15; x++)
                    {
                        bool eye = y >= -16 && y < -10 && (x >= -8 && x < -2 || x >= 2 && x < 8);
                        bool on = x < 15 && (eye ? .5 : Stain(x, y)) < p.Grime;
                        if (on && from == 99) from = x;
                        if (on || from == 99) continue;
                        double l = (from + Math.Round(p.Lean)) * Cell, r = (x + Math.Round(p.Lean)) * Cell, t = y * Cell;
                        c.BeginFigure(new Point(l, t), true, true);
                        c.LineTo(new Point(r, t), false, false); c.LineTo(new Point(r, t + Cell), false, false); c.LineTo(new Point(l, t + Cell), false, false);
                        from = 99;
                    }
                }
            g.Freeze();
            dc.PushClip(g);
        }
        grimy = true;
        DrawFigure(dc, s.Black, p);
        grimy = false;
        if (p.Grime < 1) dc.Pop();
    }

    // 吓得紧紧闭上：小小的 > <，跟平时的眼睛差不多大。刚闭上时先是条线，使劲那一下往中间挤一格
    static readonly string[][] Scared = { new[] { "...", "###", "..." }, new[] { "##.", ".##", "##." } };
    static void DrawScared(DrawingContext dc, Sprite s, Pet p)
    {
        foreach (Rect e in s.Eyes.Rects)
        {
            bool left = e.X < 0;
            double x = Math.Round(e.X / Cell) - (left ? 0 : 1), y = Math.Round(e.Y / Cell) + 1;
            if (p.Squeeze == 4 && left == p.BedSide < 0) { Box(dc, s.Eyes.Fills[0], left ? x : x + 1, y, 2, 2); continue; }      // 偷看的那只
            if (p.Squeeze == 3) x += left ? 1 : -1;
            var m = Scared[p.Squeeze == 1 ? 0 : 1];
            for (int r = 0; r < 3; r++)
                for (int c = 0; c < 3; c++) if (m[r][left ? c : 2 - c] == '#') Box(dc, s.Eyes.Fills[0], x + c, y + r, 1, 1);
        }
    }

    // 哆嗦那一阵，头两边各迸两道斜线
    static readonly Brush Pale = B("#E8EEF6");
    static void DrawShiver(DrawingContext dc, Pet p)
    {
        if (!p.Shaky) return;
        int f = (int)(p.Shiver / .1) % 2;
        foreach (int d in new[] { -1, 1 })
        {
            double o = d < 0 ? -1 : 0;
            for (int i = 0; i < 3; i++) Box(dc, Pale, d * (11 + f + i) + o, -21 - i, 1, 1);
            for (int i = 0; i < 2; i++) Box(dc, Pale, d * (13 + f + i) + o, -18, 1, 1);
        }
    }

    // 头顶的大问号：从头顶弹出来，拉长、压扁、站稳，然后跟着脑袋左右晃
    static readonly string[] WonderMap = {
        "..yyyyy..",
        ".wwyyyyy.",
        "wwyyyyyyo",
        "wyo..yyyo",
        ".o...yyyo",
        "....yyyo.",
        "...yyyo..",
        "...yyo...",
        "...yyo...",
        "....o....",
        "...wy....",
        "...yyo...",
        "....o...." };
    static readonly Brush WonderShade = B("#D98A1F"), WonderLight = B("#FFF0B0"), WonderInk = B("#FFC93C");
    static void DrawWonder(DrawingContext dc, Pet p)
    {
        double t = p.Wonder, low = p.Hat >= 0 ? -29 : -18;
        int h = WonderMap.Length, from = t < .06 ? 10 : t < .12 ? 5 : 0;                    // 先是一个点，再长出弯钩
        double up = t < .12 ? 0 : t < .2 ? 3 : t < .27 ? -1 : t < .34 ? 1 : 0;
        double sway = t < .4 ? 0 : Math.Sin((t - .4) * 7);
        if (t > .12 && t < .32)                               // 弹出来那一下，两边迸两道短线
            foreach (int d in new[] { -1, 1 })
                for (int i = 0; i < 2; i++) { double r = 8 + Math.Floor((t - .12) / .07) + i; Box(dc, WonderInk, d * r, low - 7 - i - up, 1, 1); Box(dc, WonderInk, d * r, low - 2 - up, 1, 1); }
        for (int pass = 0; pass < 2; pass++)
            for (int r = from; r < h; r++)
                for (int c = 0; c < 9; c++)
                {
                    char ch = WonderMap[r][c];
                    if (ch == '.') continue;
                    double x = c - 4 + Math.Round(sway * (h - 1 - r) / 6.5), y = low - h + r - up + (r > 9 ? up * .67 : 0);
                    y = Math.Round(y);
                    if (pass == 0) { Box(dc, AskEdge, x - 1, y, 3, 1); Box(dc, AskEdge, x, y - 1, 1, 3); }
                    else Box(dc, ch == 'w' ? WonderLight : ch == 'o' ? WonderShade : WonderInk, x, y, 1, 1);
                }
    }

    // 点火用的树枝，头上一小团火
    static void DrawMatch(DrawingContext dc, Sprite s0, Pet p)
    {
        int s = p.BedSide;
        if (p.ArmOut > 0)                                      // 胳膊伸得长长的，手那头跟着哆嗦
        {
            double end = Q(p.ArmOut), y = -22;
            Line(dc, Twig, s * (end - 2), y + 4 + p.Quake, s * p.MatchX, p.MatchY);
            Side(dc, s0.Body.Fills[0], -s, 8, y, end - 14, 6); Side(dc, s0.Body.Fills[1], -s, 8, y + 6, end - 14, 2);
            Side(dc, s0.Body.Fills[0], -s, end - 6, y + p.Quake, 6, 6); Side(dc, s0.Body.Fills[1], -s, end - 6, y + 6 + p.Quake, 6, 2);
        }
        else Line(dc, Twig, s * 20, Hold(p), s * p.MatchX, p.MatchY);
        var m = LowFires[(int)(p.FireT * 9) % 2];
        Sprite1(dc, m, Math.Round(s * p.MatchX / Cell) - 1, Math.Round(p.MatchY / Cell) - 3);
    }
}

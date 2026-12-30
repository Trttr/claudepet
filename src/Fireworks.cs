using System;
using System.Collections.Generic;

// 一发烟花：先窜上去（Rise 秒），再炸开。位置全由时间算出来，不用每帧推
class Rocket
{
    public const int Ball = 0, Willow = 1, Ring = 2, Heart = 3, FishKind = 4, Me = 5, Year = 6;
    public double X, Y, Rise = .75, T, Life = 1.7;         // X / Y：在哪炸开，相对烟花筒底部
    public int Kind, Hue, Hue2;
    public List<Mote> Motes = new List<Mote>();
    public double Age { get { return T - Rise; } }
    public double NowX { get { double k = Math.Min(1, T / Rise); return X * (1 - (1 - k) * (1 - k)); } }      // 现在飞到哪了
    public double NowY { get { double k = Math.Min(1, T / Rise); return -20 + (Y + 20) * (1 - (1 - k) * (1 - k)); } }
    public bool Over { get { return Age > Life; } }
    public bool Shape { get { return Kind >= Heart; } }
}
class Mote { public double DX, DY, Late; public int Hue; }  // 炸开以后飞到哪（格）

// 地上的烟花筒和天上的烟花。坐标以 (X, Ground) 为原点，向上为负
class FireShow
{
    public double X, Ground, In, Fuse = 1, T, Kick, Blast = -1, Out = -1;       // In 从手边滑过去；Fuse 引线还剩多少；Blast 贴脸炸开过了多久；Out 收走时那团烟
    public bool Lit, Box = true, Stop, Burnt;               // Burnt：炸剩下的半截黑筒
    public double Ash, AshX;                                // 抖下来的灰堆了多少，在哪
    public int Side = 1;                                    // 引线朝哪边（桌宠那边）
    public List<Rocket> Shells = new List<Rocket>();
    readonly Random rnd;
    public FireShow(Random r) { rnd = r; }
    public bool Moving { get { return Shells.Count > 0 || Lit || In < 1 || Kick > 0 || Blast >= 0 || Out >= 0; } }      // 画面在动，要一直重画
    public bool Quiet { get { return Shells.Count == 0; } }
    public bool Gone { get { return Stop && Quiet && !Box && Out < 0; } }

    public void Update(double dt)
    {
        T += dt; Kick = Math.Max(0, Kick - dt);
        if (Blast >= 0 && (Blast += dt) > .6) Blast = -1;
        if (Out >= 0 && (Out += dt) > .45) Out = -1;
        foreach (var s in Shells) s.T += dt;
        Shells.RemoveAll(s => s.Over);
    }

    public void Clear() { if (Box) { Box = false; Out = 0; } Lit = false; Stop = true; }

    public Rocket Fire(int kind, double x, double y, int hue, int hue2, double rise = .75)
    {
        var s = new Rocket { Kind = kind, X = x, Y = y, Hue = hue, Hue2 = hue2, Rise = rise };
        if (kind == Rocket.Willow) s.Life = 2.4;
        if (s.Shape) s.Life = kind == Rocket.Year ? 3.6 : 2.3;
        Build(s); Shells.Add(s); Kick = .14;
        return s;
    }

    void Circle(Rocket s, int n, double r, int hue, double late = 0, double wild = .07)
    {
        double off = rnd.NextDouble() * 6.28;
        for (int i = 0; i < n; i++)
        {
            double a = off + i * Math.PI * 2 / n, k = r * (1 + (rnd.NextDouble() - .5) * 2 * wild);
            s.Motes.Add(new Mote { DX = Math.Cos(a) * k, DY = Math.Sin(a) * k, Hue = hue, Late = late });
        }
    }

    static readonly string[] Hearts = { ".##.##.", "#######", "#######", ".#####.", "..###..", "...#..." };
    static readonly string[] Fishes = { "...####...#", ".#######.##", "##o########", "###########", ".#######.##", "...####...#" };
    static readonly string[] Mes = { "..########..", "..########..", "..#o####o#..", "###o####o###", "############", "..########..", "..########..", "..#.#..#.#..", "..#.#..#.#.." };
    static readonly string[][] Digits = {
        new[] { "####", "#..#", "#..#", "#..#", "#..#", "####" }, new[] { "..#.", ".##.", "..#.", "..#.", "..#.", ".###" },
        new[] { "####", "...#", "####", "#...", "#...", "####" }, new[] { "####", "...#", ".###", "...#", "...#", "####" },
        new[] { "#..#", "#..#", "####", "...#", "...#", "...#" }, new[] { "####", "#...", "####", "...#", "...#", "####" },
        new[] { "####", "#...", "####", "#..#", "#..#", "####" }, new[] { "####", "...#", "..#.", "..#.", ".#..", ".#.." },
        new[] { "####", "#..#", "####", "#..#", "#..#", "####" }, new[] { "####", "#..#", "####", "...#", "...#", "####" } };
    public int Number = 2027;

    void Pattern(Rocket s, string[] m, double left, double top)
    {
        for (int r = 0; r < m.Length; r++)
            for (int c = 0; c < m[r].Length; c++)
                if (m[r][c] == '#') s.Motes.Add(new Mote { DX = left + c * 3, DY = top + r * 3, Hue = s.Hue });
    }

    void Build(Rocket s)
    {
        switch (s.Kind)
        {
            case Rocket.Ball: Circle(s, 24, 25, s.Hue); Circle(s, 15, 16, s.Hue2); Circle(s, 8, 7.5, s.Hue2); break;
            case Rocket.Willow: Circle(s, 18, 22, s.Hue, 0, .16); Circle(s, 10, 11, s.Hue, 0, .2); break;
            case Rocket.Ring: Circle(s, 26, 23, s.Hue, 0, 0); Circle(s, 10, 9, s.Hue2, .12, .1); break;
            case Rocket.Heart: Pattern(s, Hearts, -10, -8); break;
            case Rocket.FishKind: Pattern(s, Fishes, -16, -8); break;
            case Rocket.Me: Pattern(s, Mes, -17, -13); break;
            case Rocket.Year:
                string n = Number.ToString();
                for (int i = 0; i < n.Length; i++) Pattern(s, Digits[n[i] - '0'], -n.Length * 7 + 1 + i * 14, -8);
                break;
        }
    }
}

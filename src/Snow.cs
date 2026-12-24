using System;
using System.Collections.Generic;

// 雪景。坐标以 (X, 地面) 为原点，向上为负，单位和 pet.svg 一致。
class Ball
{
    public double X, Y, R, Angle;
    public bool Rolling, Packed;        // Packed：拍实成型，按像素图画
    public Ball(double x, double r) { X = x; R = r; Y = -r; }
    public void RollTo(double x) { Angle += (x - X) / Math.Max(R, 2); X = x; Y = -R; }
}

class Flake { public double X, Y, VY, Sway, Size; }
class Puff { public double X, Y, VX, VY, Age; }

enum Item { None, Eyes, Nose, Buttons, TwigL, TwigR, Scarf, Hat }

class SnowScene
{
    public const double HalfW = 112, Height = 108;
    public const double ManX = 14, BaseR = 16, HeadR = 10, HeadY = -34;

    public double X, Ground;
    public Ball Base, Head;
    public double Snow, SnowTarget = 1, Fall = 1;
    public double[] Age = new double[8];      // 各装饰装上后经过的时间，-1 表示还没装
    public int HatKind, ScarfKind;
    public double Melt = -1, Life = -1, Wobble;
    public List<Flake> Flakes = new List<Flake>();
    public List<Puff> Puffs = new List<Puff>();
    public long Support;                // 摆在哪个窗口上，0 = 屏幕底部
    public double VY, ClipL = double.MinValue, ClipR = double.MaxValue;
    public bool Gone, Dirty = true;
    readonly Random rnd;
    double spawn;

    public SnowScene(double x, double ground, Random r)
    {
        X = x; Ground = ground; rnd = r;
        for (int i = 0; i < Age.Length; i++) Age[i] = -1;
        HatKind = r.Next(3); ScarfKind = r.Next(3);
    }

    // 雪花球展开：直接就是堆好的样子，一直飘小雪，不会自己融化
    public void Finish()
    {
        Base = new Ball(ManX, BaseR) { Packed = true };
        Head = new Ball(ManX, HeadR) { Packed = true, Y = HeadY };
        for (int i = 1; i < Age.Length; i++) Age[i] = 1;
        Life = double.PositiveInfinity; Fall = .4;
        Burst(ManX, -10, 16);
    }

    // 从包袱里放出来：雪人从下往上一层一层冒出来，再一样一样戴上东西。Build 是放出来以后过了多久，-1 = 已经是完整的
    public double Build = -1;
    static readonly double[] LayerAt = { .05, .17, .29, .41, .53 };          // 身子三层，脑袋两层
    static readonly double[] LayerY = { -4, -14, -24, -32, -40 };
    static readonly Item[] Order = { Item.Buttons, Item.Scarf, Item.Eyes, Item.Nose, Item.TwigL, Item.TwigR, Item.Hat };
    double endFall;
    public int Layers { get { if (Build < 0) return 5; int n = 0; while (n < 5 && LayerAt[n] <= Build) n++; return n; } }
    public bool Fresh { get { int n = Layers; return Build >= 0 && n > 0 && Build - LayerAt[n - 1] < .07; } }      // 刚冒出来的那层先胖一圈
    public int BodyFrom { get { int n = Layers; return n > 2 ? 0 : n == 2 ? 5 : n == 1 ? 10 : 13; } }
    public int HeadFrom { get { int n = Layers; return n > 4 ? 0 : n == 4 ? 3 : 8; } }

    public void Grow(double life, double fall)
    {
        Base = new Ball(ManX, BaseR) { Packed = true };
        Head = new Ball(ManX, HeadR) { Packed = true, Y = HeadY };
        Build = 0; Life = life; endFall = fall; Fall = .5;
        Burst(ManX, -4, 10);
    }

    void Growing(double dt)
    {
        int was = Layers, had = Worn;
        Build += dt;
        Dirty = true;
        if (Layers > was) Burst(ManX, LayerY[was], 6);
        for (int i = had; i < Worn; i++) Put(Order[i]);
        if (Build < 1.35) return;
        Build = -1; Fall = endFall; Wobble = .5;
        Burst(ManX, -40, 10);
    }
    int Worn { get { return Math.Max(0, Math.Min(Order.Length, (int)Math.Floor((Build - .57) / .08))); } }

    public void Put(Item it) { Age[(int)it] = 0; }

    public void StartMelt()
    {
        if (Melt < 0) { Melt = 0; Fall = 0; SnowTarget = 0; Life = -1; }
    }

    public void Burst(double x, double y, int n)
    {
        for (int i = 0; i < n; i++)
            Puffs.Add(new Puff { X = x, Y = y, VX = (rnd.NextDouble() - .5) * 50, VY = -15 - rnd.NextDouble() * 35 });
    }

    public void Update(double dt)
    {
        Dirty = Flakes.Count > 0 || Puffs.Count > 0 || Life < 0 || Wobble > 0 || Fall > 0;
        Snow += (SnowTarget - Snow) * Math.Min(1, dt * (Build >= 0 ? 3 : .5));
        if (Build >= 0 && Melt < 0) Growing(dt);
        for (int i = 0; i < Age.Length; i++)
            if (Age[i] >= 0 && Age[i] < 1) { Age[i] += dt; Dirty = true; }
        Wobble = Math.Max(0, Wobble - dt);

        spawn += dt * 18 * Fall;
        while (spawn > 1)
        {
            spawn -= 1;
            Flakes.Add(new Flake {
                X = (rnd.NextDouble() * 2 - 1) * HalfW, Y = -Height, VY = 16 + rnd.NextDouble() * 14,
                Sway = rnd.NextDouble() * 6.28, Size = rnd.Next(5) == 0 ? 2 : 1 });
        }
        foreach (var f in Flakes) { f.Y += f.VY * dt; f.Sway += dt * 1.6; f.X += Math.Sin(f.Sway) * 5 * dt; }
        Flakes.RemoveAll(f => f.Y > -2);
        foreach (var p in Puffs) { p.Age += dt; p.VY += 130 * dt; p.X += p.VX * dt; p.Y = Math.Min(-1, p.Y + p.VY * dt); }
        Puffs.RemoveAll(p => p.Age > .6);

        if (Life > 0) { Life -= dt; if (Life <= 0) StartMelt(); }
        if (Melt >= 0) { Melt += dt / 9; if (Melt >= 1) Gone = true; }
    }
}

// 打包好的雪景：一个可以拖来拖去的雪花球
class Globe
{
    public double X, Y, VY, Swirl, Phase;   // Swirl：球里的雪被晃得多厉害
    public bool Held;
    public bool Bundle;                     // 拖雪人时裹成的包袱，放下后自己打开
    public double Open, Sway, Life, Fall;   // Open：落地后过了多久；Sway：拎着时甩来甩去；Life、Fall：雪景原来的状态
    public long Support;
    public int HatKind, ScarfKind;
}

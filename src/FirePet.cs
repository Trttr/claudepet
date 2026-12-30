using System;
using System.Collections.Generic;

partial class Pet
{
    public FireShow Cake;
    public double Match, MatchX, MatchY;            // 点火的树枝拿出来没有，火头在哪（X 朝烟花筒那边为正）
    public double ArmOut, Quake;                     // 点火那只手伸到离身子中心多远，0 是没在伸；哆嗦时往下掉多少
    public double Grime;                            // 身上还有多少灰，1 是全黑
    public double Shiver = -1, Wonder = -1;         // 发抖多久了；冒问号多久了
    public const double CakeX = 52;                 // 烟花筒离它多远
    public int Party = -1;                          // 指定下一次放什么（试看用）：0 正常，1 哑炮，2 跨年，-1 自己定
    public double FuseFor = 0;                        // 引线烧多少秒，0 就是随机（试看用）
    public double Sky = 170;                        // 能放多高
    double fireIn = 540;                            // 还有多久才可能再放
    int wished;                                     // 哪一年的零点已经放过了

    // 12 月 31 日傍晚到 1 月 1 日：放得勤一点
    public Func<DateTime> Now = () => DateTime.Now;
    bool Eve { get { var n = Now(); return n.Month == 12 && n.Day == 31 && n.Hour >= 18 || n.Month == 1 && n.Day == 1; } }

    // 快到零点了（提前 25 秒开始准备），或者刚过不到十分钟：该放跨年的了。一年只放一次
    bool Midnight()
    {
        var n = Now();
        var y = n.AddSeconds(25);
        return y.Month == 1 && y.Day == 1 && y.Hour == 0 && y.Minute < 10 && wished != y.Year;
    }
    // 离跨年零点不到一分半：先别开始放普通的，也别堆雪人，免得撞上
    bool Soon { get { var n = Now(); return n.Month == 12 && n.Day == 31 && n.TimeOfDay.TotalSeconds > 86400 - 90 && wished != n.Year + 1; } }
    bool Due { get { return fireIn < 0 && Ok("party") && !Soon; } }

    // 零点这一次只要程序开着就放：不乱走、关掉了放烟花、正在全屏，都不管。Gala：该放了，或者正在放
    bool gala, popped;                              // popped：已经有飞上天的了
    public bool Gala { get { return gala || Midnight(); } }
    // 手头的事放下，去放跨年烟花。正被拎着、飞着、挂着、堆着雪人的时候等一等
    void Welcome()
    {
        if (gala || !Midnight() || Dragging || Airborne || Hanging || Building || Shift != 0) return;
        greeted = true;
        int y = Now().AddSeconds(25).Year;
        Party = 2;
        Do("party");
        wished = y; gala = true; popped = false;
    }
    // 还没飞上天就被打断：不算放过，待会儿重新来
    void CutShort() { if (gala && !popped) wished = 0; gala = false; }

    // 火头往引线那边够，手一直在哆嗦。胳膊最多伸到平时的两倍多一点
    IEnumerable<int> Grope(double x, double secs)
    {
        double from = MatchX;
        for (double t = 0; t < secs; t += dt)
        {
            MatchX = from + (x - from) * Smooth(Math.Min(1, t / secs));
            Quake = (int)(Breath / .09) % 2 == 0 ? 2 : 0;
            MatchY = -17 + Quake; ArmOut = Math.Max(20, Math.Min(34, MatchX - 12));
            blink = Math.Max(blink, .5);
            yield return 0;
        }
        MatchX = x;
    }

    public int Miss = -1;                           // 第一下：0 一定点着，1 一定没点着，-1 各一半
    // 掏出小火把，倒退两步，伸长了手去点，然后快跑。shy：中间吓得缩回来一次；hit：真的点着了，不然是闭着眼戳空了
    IEnumerable<int> Ignite(int s, bool shy, bool hit)
    {
        Match = 1; MatchX = 26; MatchY = -34; Raise(.5); gazeY = 0;
        foreach (var _ in Wait(.45)) yield return 0;
        if (shy)                                              // 看一眼，咽口水
        {
            Nod = 2; foreach (var _ in Wait(.12)) yield return 0; Nod = 0;
            foreach (var _ in Wait(.25)) yield return 0;
        }
        foreach (var _ in WalkTo(X - s * 16, 26)) { tTurn = gazeX = s; yield return 0; }  // 脸朝着它，倒退两步
        tTurn = gazeX = s; Raise(0);
        double need = Math.Abs(Cake.X - X) - 25;              // 引线头离它多远
        tTilt = -s * 3; tSink = 3;                                                // 身子往后仰，眯着眼，另一只手不动
        ArmOut = 22; MatchX = 32; MatchY = -24; tEye = .3;
        if (shy)
        {
            foreach (var _ in Grope(need - 9, .75)) yield return 0;
            Wince = 3; tLean = -s;                            // 差一点，吓得缩回来
            foreach (var _ in Grope(need - 18, .13)) yield return 0;
            Wince = 2; foreach (var _ in Grope(need - 18, .4)) yield return 0;
            Wince = 0; tEye = .3; tLean = 0;
            foreach (var _ in Grope(need - 18, .35)) yield return 0;
        }
        foreach (var _ in Grope(need - (hit ? 3 : 12), .9)) yield return 0;               // 一点一点够过去
        Wince = 2;                                            // 最后一下不敢看
        foreach (var _ in Grope(need - (hit ? 0 : 7), .4)) yield return 0;
        if (hit)
        {
            Cake.Lit = true;
            foreach (var _ in Grope(need, .3)) yield return 0;
            Wince = 0; tEye = 1.3;                            // 睁眼一看：着了！
            foreach (var _ in Grope(need, .22)) yield return 0;
        }
        else foreach (var _ in Grope(need - 7, .3)) yield return 0;                       // 戳了个空，看都没看就跑
        double mx = s * MatchX, my = MatchY;
        Match = 0; ArmOut = 0; tTilt = 0; tSink = 0; tEye = 1; Hands(.7);
        if (!hit) Bits.Add(new Bit { Smoke = true, Stay = true, Kind = 1, X = mx, Y = my, VY = -18, Life = .9 });      // 小火把灭了
        foreach (var _ in WalkTo(X - s * 32, 92)) yield return 0;
        Wince = 0; Dust(3);
    }

    // 躲在远处，缩着身子发抖，眼睛一直盯着烟花筒
    IEnumerable<int> Cower(int s, double secs, double left)
    {
        tTurn = gazeX = s; gazeY = .4; tSink = 6; Hands(1); tEye = 1.1; hatTip = 0;
        double from = Cake.Fuse;
        if (Shiver < 0) { Shiver = 0; if (fit > 0) NextFit(); }
        for (double t = 0; t < secs; t += dt)
        {
            Cake.Fuse = from + (left - from) * t / secs;         // 引线烧到只剩 left
            Shiver += dt; Tremble();
            yield return 0;
        }
    }
    // 一轮：闭紧眼睛哆嗦 1.1 秒，睁一只眼偷看（最少 .6 秒），两只都睁开看（最少 .65 秒），赶紧又缩回去。偷看多久每轮都不一样
    const double Fit = 1.1;
    double fit = 1, one = .6, both = .65;
    public bool Shaky { get { return Shiver >= 0 && fit < Fit; } }
    public int Wince;                               // 不在哆嗦时也可以用这些眼睛，编号同下
    // 眼睛：0 睁着，1 刚要闭上的一条线，2 使劲闭 > <，3 使劲那一下，往中间挤，4 只睁开靠烟花筒那只
    public int Squeeze
    {
        get
        {
            if (Shiver < 0) return Wince;
            if (fit < .04 || fit >= Fit + one + both) return 1;
            return fit < .14 ? 3 : fit < Fit ? 2 : fit < Fit + one ? 4 : 0;
        }
    }
    void NextFit() { fit = 0; one = .6 + rnd.NextDouble() * .9; both = .65 + rnd.NextDouble() * 1.4; }
    void Tremble()
    {
        fit += dt;
        if (fit >= Fit + one + both + .05) NextFit();
        blink = Math.Max(blink, .5);                          // 偷看的时候别正好眨眼
        tLean = Lean = Shaky && (int)(Shiver / .1) % 2 == 0 ? .5 : 0; pomPull = Lean * 3;
        tSink = Shaky ? 7 : fit < Fit + one ? 4.5 : 3; tEye = 1;                          // 偷看时探起来一点，哆嗦时缩下去
    }
    void Calmly() { fit = 1; Shiver = -1; tLean = Lean = 0; pomPull = 0; }

    // 像小狗一样甩：头和身子往两边拧，灰一边甩出来一边掉
    IEnumerable<int> ShakeOff(double secs, double to)
    {
        double from = Grime, ash = Cake.Ash; int was = -1;
        for (double t = 0; t < secs; t += dt)
        {
            double k = t / secs; int n = (int)(t / .1), d = n % 2 == 0 ? 1 : -1;
            Tilt = tTilt = d * (k < .15 || k > .85 ? 2 : 3); Lean = tLean = -d; pomPull = d * 12;
            ArmL = tArmL = d > 0 ? 1 : -.2; ArmR = tArmR = d > 0 ? -.2 : 1; Sink = tSink = 2;
            tEye = .2; hatTip = n % 2 == 0 ? 3 : 0;
            Grime = from + (to - from) * k; Cake.Ash = Math.Min(1, ash + (from - to) * k); Cake.AshX = X;
            if (n != was)
            {
                was = n;
                for (int i = 0; i < 6; i++)                   // 顺着甩的方向飞出去，划着弧线落下来
                    Bits.Add(new Bit { Smoke = true, Stay = true, Kind = 2, X = d * (12 + rnd.NextDouble() * 8), Y = -12 - i * 6, VX = d * (50 + rnd.NextDouble() * 70), VY = -50 - rnd.NextDouble() * 50, G = 330, Life = .42 + i * .035 });
                Bits.Add(new Bit { Smoke = true, Stay = true, Kind = n % 2, X = d * 24, Y = -16 - rnd.NextDouble() * 24, VX = d * 22, VY = -12, Life = .7 });
            }
            yield return 0;
        }
        Grime = to; tTilt = Tilt = 0; tLean = Lean = 0; pomPull = 0; hatTip = 0; Hands(0); tSink = 0;
    }

    // 眼睛跟着那一发走
    void Watch(Rocket r)
    {
        double dx = Cake.X + r.NowX - X, dy = r.NowY + 26, d = Math.Max(1, Math.Sqrt(dx * dx + dy * dy));
        gazeX = tTurn = Math.Max(-1, Math.Min(1, dx / d * 1.4)); gazeY = Math.Max(-1, Math.Min(1, dy / d * 1.4));
    }

    // 引线灭了它还不知道：把这一轮做完，正在偷看的话就再来一轮，最后睁着眼停下来
    IEnumerable<int> Doubt(int s)
    {
        bool again = fit > Fit;
        while (again || fit < Fit + one + both - .06)
        {
            double was = fit;
            Shiver += dt; Tremble();
            if (fit < was) again = false;
            yield return 0;
        }
    }

    void Soot(double x, double y, int n, double wide)
    {
        for (int i = 0; i < n; i++)
            Bits.Add(new Bit { Smoke = true, Kind = i % 3 == 0 ? 1 : 0, X = x + (rnd.NextDouble() - .5) * wide, Y = y - rnd.NextDouble() * 14, VX = (rnd.NextDouble() - .5) * 30, VY = -16 - rnd.NextDouble() * 20, Life = .8 + rnd.NextDouble() * .7 });
    }

    // 摆好烟花筒，点着，跑开捂住头。不响就凑过去看
    IEnumerable<int> Fireworks()
    {
        int kind = Party < 0 ? rnd.Next(4) == 0 ? 1 : 0 : Party, miss = Miss;              // 四次里大概有一次是哑炮
        Party = Miss = -1;
        fireIn = Eve ? 240 + rnd.NextDouble() * 240 : 900 + rnd.NextDouble() * 900;
        if (On != null && !gala) foreach (var _ in Descend()) yield return 0;             // 到地上放，天上才够高
        for (int i = 0; i < 8 && On != null; i++)             // 赶零点，或者没能从边上下去：直接往下掉
        {
            if (On.Id < 0) { On = null; break; }
            skipId = On.Id; On = null; air = true; apex = Y; VX = VY = 0;
            do yield return 0; while (Airborne);
        }
        double lo = BedL + 78, hi = BedR - 78;                // 贴着边就往里走走，不然点着了没地方跑
        if (lo < hi && (X < lo || X > hi)) foreach (var _ in WalkTo(Math.Max(lo, Math.Min(hi, X)), WalkSpeed * 1.6)) yield return 0;
        foreach (var _ in Room(CakeX + 34)) yield return 0;
        int s = BedSide;
        double other = X - s * CakeX;                         // 别摆在雪人脚下
        if (Scene != null && Math.Abs(X + s * CakeX - Scene.X - SnowScene.ManX) < 50 && other - 34 > BedL && other + 34 < BedR) s = BedSide = -s;
        Sky = Math.Max(70, Math.Min(kind == 2 ? 190 : 170, Y - ZoneAt(X, Y).Top - 56));
        var toGo = new DateTime(Now().Year, 12, 31).AddDays(1) - Now();                   // 离零点还有多久
        bool count = kind == 2 && toGo.TotalSeconds < 30;
        if (count || gala) miss = 0;
        tTurn = gazeX = s; gazeY = 1; Raise(.7);
        foreach (var _ in Wait(.25)) yield return 0;
        Raise(.2);
        Cake = new FireShow(rnd) { X = X + s * CakeX, Ground = Y, Side = -s, In = .01, Number = Now().AddMonths(1).Year };
        for (double t = 0; t < .32; t += dt) { Cake.In = Math.Max(.01, t / .32); yield return 0; }
        Cake.In = 1;
        foreach (int d in new[] { -1, 1 }) Bits.Add(new Bit { Dust = true, X = s * CakeX + d * 14, Y = -2, VX = d * 26, VY = -14, Life = .3 });
        foreach (var _ in Wait(.4)) yield return 0;

        if (miss < 0 ? rnd.Next(2) == 0 : miss == 1)          // 一半的时候第一下没点着，它还以为着了
        {
            foreach (var _ in Ignite(s, true, false)) yield return 0;
            NextFit(); one = .7; both = .9;                   // 躲好，哆嗦，偷看……怎么没火星
            foreach (var _ in Cower(s, Fit + one + both, 1)) yield return 0;
            Calmly(); Hands(0); tSink = 1; tEye = 1;          // 探头凑近看：真的没着
            tTilt = s * 2; tLean = s;
            foreach (var _ in Wait(.7)) yield return 0;
            for (int i = 0; i < 2; i++) { tEye = .1; foreach (var _ in Wait(.12)) yield return 0; tEye = 1; foreach (var _ in Wait(.22)) yield return 0; }
            tTilt = 0; tLean = 0; tSink = 0;
            foreach (var _ in Wait(.25)) yield return 0;
            tEye = .1; gazeX = tTurn = 0; gazeY = 1; Nod = 2; tSink = 4;                  // 低下头，叹口气
            for (double t = 0; t < .9; t += dt) { blink = 1; yield return 0; }
            Nod = 0; tSink = 0; tEye = 1; gazeY = 0;
            foreach (var _ in Wait(.3)) yield return 0;
            foreach (var _ in WalkTo(Cake.X - s * CakeX, 40)) yield return 0;
            tTurn = gazeX = s;
            foreach (var _ in Wait(.2)) yield return 0;
            foreach (var _ in Ignite(s, false, true)) yield return 0;                     // 第二回一定点着
        }
        else foreach (var _ in Ignite(s, true, true)) yield return 0;
        bool dud = kind == 1;
        double burn = FuseFor > 0 ? FuseFor : 2 + rnd.NextDouble() * 6;                   // 2~8 秒，谁也不知道什么时候响
        if (gala && !count) burn = 2;                         // 已经过了零点，别再磨蹭
        if (count) burn = Math.Max(2, (new DateTime(Now().AddHours(1).Year, 1, 1) - Now()).TotalSeconds);     // 正好烧到零点
        foreach (var _ in Cower(s, dud ? burn * .7 : burn, dud ? .3 : 0)) yield return 0;

        if (dud)
        {
            Cake.Lit = false; Cake.Fuse = .3;                 // 噗，灭了
            double hx = Cake.X - X;
            Bits.Add(new Bit { Smoke = true, Stay = true, Kind = 1, X = hx - s * 14, Y = -22, VY = -20, Life = 1.2 });
            foreach (var _ in Doubt(s)) yield return 0;
            Calmly(); tSink = 3; Hands(.5);                   // 不抖了：咦，怎么没响
            foreach (var _ in Wait(.35)) yield return 0;
            for (int i = 0; i < 2; i++) { tEye = .1; foreach (var _ in Wait(.12)) yield return 0; tEye = 1.1; foreach (var _ in Wait(.2)) yield return 0; }
            Hands(0); tSink = 0; tEye = 1; gazeY = 0; tTilt = -s * 2; Wonder = 0;         // 歪着头想
            for (double t = 0; t < 1.7; t += dt) { Wonder += dt; if (t > .85) tTilt = s * 2; yield return 0; }
            Wonder = -1; tTilt = 0;
            foreach (var _ in WalkTo(Cake.X - s * 34, 32)) yield return 0;                // 蹑手蹑脚走回去
            tTurn = gazeX = s; gazeY = 1; tTilt = s * 2; tLean = s;                       // 凑近了看
            foreach (var _ in Wait(.9)) yield return 0;
            Nod = 2; foreach (var _ in Wait(.18)) yield return 0; Nod = 0;
            foreach (var _ in Wait(.5)) yield return 0;
            Cake.Fuse = 0; tEye = 1.3; gazeY = 0;
            foreach (var _ in Wait(.12)) yield return 0;

            Cake.Blast = 0; Grime = 1;                     // 砰！
            double bx = Cake.X - X;
            Soot(bx * .6, -14, 18, 80);
            Cake.Burnt = true;
            hatTip = 40; Tilt = tTilt = -s * 4; tLean = -s; Hands(1); ArmL = ArmR = 1; pomPull = -s * 9; tEye = 1.3; gazeX = gazeY = 0;
            for (double t = 0; t < .3; t += dt) { X -= s * 130 * dt * (1 - t / .3); yield return 0; }
            tTilt = 0; tLean = 0; pomPull = 0; hatTip = 0; Hands(0);
            foreach (var _ in Wait(.3)) yield return 0;
            tTurn = 0; crouchV = 80;                          // 帽子掉回头上
            foreach (var _ in Wait(.9)) yield return 0;       // 呆住，只有两只眼睛在眨
            for (int i = 0; i < 2; i++) { tEye = .1; foreach (var _ in Wait(.13)) yield return 0; tEye = 1; foreach (var _ in Wait(.3)) yield return 0; }
            Nod = 2; tEye = .2;                               // 咳出一口烟
            for (int i = 0; i < 4; i++) Bits.Add(new Bit { Smoke = true, Kind = 1, X = s * (16 + i * 4), Y = -12, VX = s * (16 + i * 5), VY = -10 - i * 3, Life = .8 });
            foreach (var _ in Wait(.25)) yield return 0;
            Nod = 0; tEye = 1;
            foreach (var _ in Wait(.7)) yield return 0;

            gazeY = 1; gazeX = -1; tArmL = .5;                // 看看左手，看看右手：全黑了
            foreach (var _ in Wait(.55)) yield return 0;
            tArmL = 0; tArmR = .5; gazeX = 1;
            foreach (var _ in Wait(.55)) yield return 0;
            Hands(0); gazeX = gazeY = 0;
            foreach (var _ in Wait(.25)) yield return 0;
            tSink = 6; tEye = .2;                             // 蹲下去攒劲，使劲甩
            foreach (var _ in Wait(.4)) yield return 0;
            foreach (var _ in ShakeOff(1.0, .42)) yield return 0;
            tEye = 1; crouchV = 60;
            foreach (var _ in Wait(.35)) yield return 0;
            gazeX = -1; gazeY = 1;                            // 低头一看，还花着呢
            foreach (var _ in Wait(.4)) yield return 0;
            gazeX = 1;
            foreach (var _ in Wait(.35)) yield return 0;
            gazeX = gazeY = 0; tSink = 6; tEye = .2;
            foreach (var _ in Wait(.25)) yield return 0;
            foreach (var _ in ShakeOff(.8, 0)) yield return 0;
            tEye = 1; crouchV = 60;
            foreach (var _ in Wait(.5)) yield return 0;

            tTurn = s;                                        // 鼻子里还有灰：吸气，吸气……阿嚏！
            for (int i = 1; i <= 2; i++)
            {
                tEye = .5; tTilt = -s * i; hatTip = i * 1.6; tSink = -1.5; Hands(.2 * i);
                foreach (var _ in Wait(.3)) yield return 0;
                tTilt = -s * (i - .5); foreach (var _ in Wait(.12)) yield return 0;
            }
            tEye = .1; tTilt = -s * 3; foreach (var _ in Wait(.28)) yield return 0;
            Tilt = tTilt = s * 3; Lean = tLean = s; Sink = tSink = 5; Hands(0); hatTip = 12; pomPull = s * 12;
            for (int i = 0; i < 9; i++)
                Bits.Add(new Bit { Smoke = true, Stay = true, Kind = i % 3, X = s * (20 + i), Y = -14 + (i % 3 - 1) * 3, VX = s * (50 + i * 11), VY = (i % 3 - 1) * 14 - 6, Life = .45 + i * .03 });
            foreach (var _ in Wait(.16)) yield return 0;
            hatTip = 0; pomPull = 0; Cake.Kick = .14;         // 喷嚏一震，筒里最后一发飞出来了
            var late = Cake.Fire(Rocket.Heart, 0, -Sky * .74, 6, 6, .85);
            foreach (var _ in Wait(.12)) yield return 0;
            tTilt = 0; tLean = 0; tSink = 0; tEye = 1.3; hatTip = 2.6;
            while (late.Age < .3) { Watch(late); yield return 0; }
            tEye = 1; Happy = true; Hands(.6);
            foreach (var _ in Wait(1.5)) yield return 0;
        }
        else
        {
            Cake.Lit = false; Cake.Fuse = 0;
            var plan = kind == 2 ? new[] {
                    new[] { Rocket.Ball, -44, 78, 1, 0 }, new[] { Rocket.Ball, 40, 92, 2, 7 }, new[] { Rocket.Ring, -6, 66, 3, 0 }, new[] { Rocket.Willow, -62, 96, 0, 0 },
                    new[] { Rocket.Ball, 58, 74, 4, 6 }, new[] { Rocket.Year, 0, 86, 0, 0 }, new[] { Rocket.Me, -72, 56, 5, 7 }, new[] { Rocket.Heart, 74, 56, 6, 6 },
                    new[] { Rocket.Willow, 0, 100, 0, 0 }, new[] { Rocket.Ball, -50, 86, 1, 0 }, new[] { Rocket.Ball, 50, 86, 2, 7 } }
                : new[] { new[] { Rocket.Ball, -8, 80, 1, 0 }, new[] { Rocket.Ring, 34, 94, 2, 7 }, new[] { Rocket.FishKind, -34, 72, 3, 7 }, new[] { Rocket.Ball, 20, 84, 4, 6 }, new[] { Rocket.Willow, -4, 98, 0, 0 } };
            var gaps = kind == 2 ? new[] { .5, .5, .45, .5, 1.3, .7, .5, 2.2, .35, .35, 0 } : new[] { 1.25, 1.0, 1.7, .8, 0 };
            int at = 0; double wait = 0, cheer = -1, all = 0;
            Rocket first = null;
            while (at < plan.Length || !Cake.Quiet)
            {
                all += dt;
                if (at < plan.Length && (wait -= dt) <= 0)
                {
                    var q = plan[at];
                    var shell = Cake.Fire(q[0], s * -26 + q[1], -Sky * q[2] / 100, q[3], q[4]);
                    if (first == null) first = shell;
                    popped = true;
                    wait = gaps[at++];
                }
                if (first.Age < 0) { Watch(first); tEye = 1.2; hatTip = 2.6; if (all < .25) { Shiver += dt; Tremble(); } else { if (Shiver >= 0) Calmly(); tSink = 2; Hands(.5); } }       // 一窜出来就盯着看
                else if (cheer < 0) { cheer = 0; tSink = 0; tEye = 1.3; hatTip = 2.6; Hands(.5); }
                else
                {
                    cheer += dt;
                    Rocket last = Cake.Shells.Count > 0 ? Cake.Shells[Cake.Shells.Count - 1] : null;
                    if (last != null) Watch(last); else { gazeX = tTurn = 0; gazeY = -1; }
                    if (cheer > .5) tEye = 1.1;
                    bool jump = cheer > 1.2 && cheer % 2.6 < 1.0;                         // 看高兴了就蹦两下
                    Happy = jump; Cheer(cheer % 2.6, jump); Hands(jump ? .9 : .35);
                }
                yield return 0;
            }
            Hop = 0; tSink = 0;
        }
        hatTip = 0; Happy = true; gazeX = gazeY = 0; tTurn = 0; Hands(.3); Love(1); Love(-1);
        if (Cake.Box) { Cake.Box = false; Cake.Out = 0; Cake.Ash = 0; }
        foreach (var _ in Wait(1.2)) yield return 0;
        Happy = false; Hands(0); Cake = null; gala = false;
        foreach (var _ in Wait(.4)) yield return 0;
    }
}

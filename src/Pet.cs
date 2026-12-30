using System;
using System.Collections.Generic;

class Bit { public bool Stay, Bubble, Ember, Smoke, Ribbon, White, Sweat, Note; public int Kind; public double G; public bool Z, Dust; public double X, Y, VX, VY, Age, Life; }

// 果冻：被压一下就扁，弹回来会过头，抖几下才停。S > 0 是压扁，< 0 是拉长
class Jelly
{
    public double S;
    double v;
    public bool Moving { get { return Math.Abs(S) > .015 || Math.Abs(v) > .3; } }
    public void Hit(double speed) { v += speed; }
    public void Stop() { S = v = 0; }
    public void Step(double dt)
    {
        v += (-430 * S - 18 * v) * dt; S = Math.Max(-.28, Math.Min(.32, S + v * dt));
        if (!Moving) Stop();
    }
}

// 一段能站的窗口上边框。LOpen / ROpen：这一头是真正的窗口边角（不是被别的窗口挡住）
class Plat
{
    public long Id;
    public double L, R, Y, Bottom, WinL, WinR;
    public bool LOpen, ROpen;
    public double Edge(int side) { return side > 0 ? R : L; }
    public bool Open(int side) { return side > 0 ? ROpen : LOpen; }
}

// 一块屏幕的可用区域
class Zone { public double L, R, Top, Floor; public bool Busy; }       // Busy：被全屏的程序占着

// 桌宠的动作和物理。只管数值，不碰窗口。
partial class Pet
{
    public const double HalfW = 24, Tall = 32;
    const double Gravity = 320, WalkSpeed = 26;
    const double LowDrop = 90;                      // 低于这个高度直接跳下去
    public double HighFall = 130;                   // 摔得超过这个高度，帽子会套住身子（主程序按屏幕高度设置）
    const double Grip = 34;                         // 双手扒住边沿时，脚在边沿下方多远

    public double X, Y, VX, VY, Ground;
    public double Floor, Left, Right;   // 当前位置的地面高度，以及这个高度上左右能到的范围（会跨过相连的屏幕）
    public bool Dragging, Calm, Shaking;
    public bool Music;                                      // 电脑正在放歌
    public double Beat, Loud = .5;                          // 走到第几拍（整数是重音），现在响还是轻
    public double Phones;                                   // 耳机：0 没有，0~1 正从手里拿到头上，1 戴好了
    public int PhonesSide = 1;                              // 哪只手拿出来的
    public double Nod, Bounce;                              // 头比身子多沉多少，耳机又比头多沉多少
    public bool Loose { get { return Grooving || Nod != 0 || Bounce != 0 || Phones > 0 && Phones < 1 || Fond; } }      // 软着动，要画得勤一点
    public bool Grooving;                                   // 正跟着节奏点头
    bool wearing, free;                                     // free：手头的事随时可以放下
    long noted;
    public double Grabbed;                                  // 被鼠标拎着多久了
    public bool Puzzled { get { return Dragging && Grabbed > 2; } }      // 拎太久：头上冒问号

    // 窗口平台
    public List<Plat> Plats = new List<Plat>();
    public Plat On;                     // 正站在哪段上，null = 屏幕底部
    public bool Hanging;                // 正扒在窗口侧边
    public long HoldId;                 // 扒着哪个窗口
    long skipId;

    // 多屏幕。相邻屏幕底部高度不同时，高的那块边上就是悬崖（Id 为负的平台）
    List<Zone> zones = new List<Zone>();
    readonly List<Plat> cliffs = new List<Plat>();
    const double Step = 10;             // 高度差在这以内当作平地

    // 被扔出去
    const double ThrowGravity = 960, MaxThrow = 1800;
    bool thrown;
    double bounce, spinV, spinA, spun;  // spun：这次一共翻了多少个四分之一圈
    public bool Dizzy;                  // 落地后晕头转向
    public double DizzyT;
    public bool Stars;                  // 头顶冒星星：摔到地上以后才有
    public bool DizzyEyes { get { return Dizzy || spun > 3.5; } }
    // 翻跟头的角度，15 度一档。spinA 的单位是四分之一圈
    public int Angle { get { return ((int)Math.Round(spinA * 6) * 15 % 360 + 360) % 360; } }
    public bool Sliding { get { return !air && !Hanging && !Dragging && VX != 0; } }
    bool air, startle, lost;
    double apex, lastFall, carried;

    // 当前姿势（每帧平滑地靠近 t* 目标值）
    public double Turn, WalkAmt, Phase, ArmL, ArmR, Eye = 1, Sink, Lean, LookX, LookY;
    // 腿：Kick 是腿悬空收起的程度，Crouch 是落地时被压下去多少（弹簧，会回弹）
    public double Kick, LegPhase, Crouch;
    // 帽子有自己的惯性：下落时离开脑袋，毛球往反方向甩再弹回来
    public double HatLift, HatDown, PomX, Tilt;
    double tHatDown, tTilt, pomV, prevX = double.NaN, prevY;

    double tTurn, tArmL, tArmR, tEye = 1, tSink, tLean, crouchV, blink = 2;
    bool walking;
    public double CursorX = double.NaN, CursorY;
    // 摸头：鼠标不按键，在头上来回蹭
    public bool Pressed;                // 鼠标键正按着（主程序告诉它），那就不算摸
    double hatTip;                      // 仰起头来，帽檐往后抬多少
    public bool Fond, Happy;            // 正在被摸（包括停手后找手的那一会儿）；Happy：眯成 ^ ^
    double handX = double.NaN, handV, farX, sinceRub = 99;      // 手的位置、速度，这一下蹭到的最远处，多久没蹭了
    int rubDir, rubs;                   // 正往哪边蹭，连着来回了几下
    const double Stroke = 7;            // 一下至少要蹭这么远，手抖不算

    public Item Held;
    public int Hat;                     // 帽子颜色，-1 = 不戴
    public List<Bit> Bits = new List<Bit>();
    // 深夜提醒：Clocks 是各屏幕任务栏上时间的水平位置
    public List<double> Clocks = new List<double>();
    public bool Late;
    public bool News;                   // 有新版本：过一阵收到一封信
    public double Telling = -1;         // 不是 -1 就是正拿着信
    public double Wind = -1;            // 刮了多久的风，-1 是没风
    public int WindDir = 1;
    public double Smack = -1, Baffled = -1;         // 拍在脸上多久了；看不懂多久了
    public bool Rays;                   // 手里的东西周围有一圈放射线
    public double CatchFlat;            // 手里的东西被拍扁多少，负的是往高里弹
    double newsIn;
    // 手里的时间照片。CardX / CardY 是中心；HasCard 手里有没有；CardSunk 下半截还插在任务栏里
    public double CardX, CardY, CardW = 38, CardH = 18, Tap;
    public bool HasCard, CardSunk, Knocking;                // Knocking：两只手拿着，Tap 是右手抬起来准备拍的程度
    public bool Strain;                 // 使劲：眯眼、轻轻发颤
    public Action<Fish> Caught = f => { };      // 钓到一条，记进图鉴
    public Action<double> Snap;         // 主程序来截图，参数是时间的水平位置
    bool sliding;
    double tTap;
    public int WipeSide;                                    // 正在用哪边的手抹额头（0 = 没在抹）
    public double Wipe;                                     // 手抹到哪了：0 在额头另一头，1 回到自己这边
    public int Drops;                                       // 哪边额角挂着冷汗（0 = 没有）
    double CardHeld { get { return CardH / 2 - 22; } }      // 胸前，露出整张脸和脚
    double nudgeIn = 60;                // 还有多少秒该提醒一次
    double gazeX, gazeY;                // 不为 0 时盯着某个方向看

    // 睡觉：Lie 躺倒的程度，Cover 被子拉上来的程度，都是 0~1。BedSide 是头朝哪边
    // Bed / Lamp 是床和台灯拿出来的进度（0 = 还没拿出来，1 = 摆好了），Rise 是站到床上有多高
    public double Lie, Cover, Bed, Lamp, Rise, Breath;
    public readonly Jelly Soft = new Jelly(), BedSoft = new Jelly(), LampSoft = new Jelly();       // 它自己、床、台灯
    public double BedOff;                           // 床的中心离它多远：床摆在旁边，跳上去以后就是 0
    public bool LampOn;
    public int BedSide = -1;
    public bool InBed { get { return Lie > 0 || Cover > 0 || Bed > 0 || Lamp > 0 || Rise > 0; } }
    static bool Part(double v, double full) { return v > 0 && v < full; }
    public bool Tucking { get { return Part(Lie, 1) || Part(Cover, 1) || Part(Bed, 1) || Part(Lamp, 1) || Rise > 0 && Rise != Mattress || InBed && (Soft.Moving || BedSoft.Moving || LampSoft.Moving) || sliding || reeling || Bam >= 0 || Loosed && sledHops < 3 || SledPuff >= 0 || Strain || Tap > 0 || WipeSide != 0; } }
    double tLie, tCover, tBed, tLamp, tRise;
    public const double BedHead = 72, BedFoot = 40; // 床（连台灯）从床中心往头、往脚各伸出多远
    const double BedAway = 66;                      // 床摆在旁边多远
    public const double Mattress = 14;              // 床垫有多高

    // 写代码：Lap 键盘拿出来的进度，LapOpen 终端窗口展开多少，LapText 敲了多少个字，LapTime 当前画面显示了多久。从 BedSide 那边拿出来，摆在面前
    public double Lap, LapOpen, LapText, LapTime;
    public int Toe, ToeUp;                          // 哪边的脚在打拍子（0 = 没有），脚抬多高
    public double Stow;                             // 窗口往手里收了多少
    public int LapShow;                             // 窗口里是什么：0 代码，1 敲命令，2 失败，3 进度条，4 成功
    public double Thought = -1, Idea = -1;          // 想了多久、有主意多久了，-1 没有。泡泡在 ThoughtSide 那边
    public int ThoughtSide = 1;
    public double LapBar;                           // 进度条走了多少，0~1
    double tLap, codeIn = 90, snowIn = 1200;                       // codeIn / snowIn：还有多久才可能再写代码 / 堆雪人

    // 钓鱼：站着朝 BedSide 那边甩竿。Both 是另一只手伸过来帮忙握竿的程度
    public double Both, Rod, RodAngle, RodBend;     // Rod 鱼竿拿出来多少，RodAngle 抬多高（度），RodBend 竿尖往下弯多少度
    public bool RodRest;                            // 鱼竿插在旁边（两只手要抱鱼）
    public int Line;                                // 线：0 收着，1 连着浮漂，2 连着鱼
    public double BobX, BobY, Pool, Ring = 9;       // 浮漂的位置，水面展开多少，上一圈水纹过了多久
    public bool Sunk;                               // 浮漂被拖下水了
    public Fish Catch;                              // 钓上来的东西
    public double CatchX, CatchY;                   // 它的中心
    public double Hop;                              // 举着鱼蹦起来有多高（水面和鱼竿留在地上）
    public double Speechless = -1;                  // 钓到垃圾，无语了多久，-1 没有
    public int CatchTurn, Flop;                     // 转了几个四分之一圈，正往哪边扭
    public double CatchSize = 1, Shine = -1;        // 收起来时越来越小；举起来闪了多久，-1 是没在闪
    public bool Holding;                            // 抱在胸前
    public int Tuck;                                // 正往哪边的口袋里收，0 是没在收
    public bool CatchBack;                          // 快收进去了，画在身子后面
    public double TuckNear, TuckFar, TuckX;         // 两只手的高度：靠外那只在身子侧面，另一只伸到身前（TuckX 是它在哪，大于 12 就还在原来那边举着）
    public const double PoolX = 80;                 // 水面中心离它多远
    public Fish Wish = null;                          // 指定下一条钓到什么（试看用）
    public double OddT = -1, OddA;                  // 不是 -1 就是正在演古怪的上岸动画；OddA 转了多少度
    public bool Glow;                               // 这一条是炫彩的
    public double GlowChance = .01;
    public bool Glitch;                             // 水面也坏掉了
    bool reeling;
    double tBoth;
    double fishIn = 240, roastIn = 420;
    readonly List<Fish> lately = new List<Fish>();  // 最近钓过的，先不重复

    // 烤棉花糖：火堆在 BedSide 那边。Logs 木头摆好的进度，Fire 火有多旺，Stick 树枝拿出来没有，Tip 是棉花糖的中心（X 朝火那边为正）
    public double Logs, Fire, FireT, Stick, TipX, TipY, Roast, Out = -1;      // Roast 0 生的 ~ 4 焦的，Out 收走时那团烟过了多久
    public double Twig, TwigX, TwigY, TwigTurn;            // 抽出来的树枝：Twig 有多长，朝里那头在哪，往上翘多少度
    public double Broke = -1;                       // 心碎了多久，-1 没有
    public int Bites;                               // 棉花糖还剩几口
    public bool Ablaze, Flip, AtMouth;              // 着火了，翻过面了，拿在手里了
    public const double FireX = 54;
    double emberIn;

    // 看书：Chair 椅子在不在，Poof 椅子出现或收走时那团烟过了多久，Book 书拿出来多少，PageT 翻页翻到哪了（-1 没在翻），Lens 单片眼镜戴上多少，Glint 镜片反光多久了
    public bool Chair;
    public double Poof = -1, Book, PageT = -1, Lens, Glint = -1;
    public double LensX, LensY, PawX, PawY;         // 眼镜离眼睛多远（格），右手在哪
    public bool Paw, Pocket, LensOn;                // 右手单独画；正在口袋里掏；戴好了（那只眼睛看起来大一圈）
    public bool BookBack; public double Turning;    // 书拿反了；转书转到哪了，0~1
    public double Dent;                             // 坐垫被压下去多少
    public int Subject = -1;                        // 0 一定拿数学书，1 一定拿编程书，-1 随便拿
    public double Study = 0;                            // 隔几秒冒一个气泡，0 就是平常的速度（一共看一分钟左右）
    double readIn = 600;

    // 滑雪橇：Skates 踩着雪橇，Push 发力的幅度，bonk 撞上了哪边的墙
    public bool Skates;
    // 撞飞的雪橇：在屏幕上的位置、转了多少度。落地弹两下，躺在那儿，等它爬起来再收走
    public bool Loosed;
    public double Bam = -1, BamX, BamY;             // 撞墙那一下的星芒过了多久，在哪
    public double SledX, SledY, SledA, SledPuff = -1;
    double sledVX, sledVY, sledSpin, sledFloor;
    int sledHops;
    double wasX, wasY;
    // 从屏幕边上进来：Shift 是画出来的样子比真正的位置偏出去多少，Door 是只能在哪块屏幕里露面，都没有时是 0 和 null
    public double Shift;
    public Zone Door;
    public bool Coming;
    int walls;                                      // 哪块屏幕能去变过几次
    public double SledTop { get { return Math.Min(SledY, sledFloor - 27 * Math.Abs(Math.Sin(SledA * Math.PI / 180))); } }      // 斜着的时候抬高一点，两头不插进地里
    public double Push;
    public int SledDir { get { return -BedSide; } }  // 雪橇头朝哪边（撞翻时脑袋正好朝反方向倒）
    bool skating;
    int bonk;
    double pomPull, tPush, lieRate = 10;
    const double TopSpeed = 380;

    public double HatSnow;              // 帽子上积了多少雪，0~1
    public Globe Globe;
    public List<Litter> Litters = new List<Litter>();
    public const int MaxLitter = 3;
    public SnowScene Scene;
    public bool Building;
    public double SnowmanLife = 180;

    readonly Random rnd;
    IEnumerator<int> act;
    double dt;
    int done;
    bool greeted;

    public Pet(int seed) { rnd = new Random(seed); }

    public bool Airborne { get { return !Hanging && (air || VY < 0); } }

    // ---------- 外部触发 ----------
    public void Do(string what)
    {
        Interrupt(); spun = 0;
        IEnumerable<int> a = null;
        switch (what)
        {
            case "snow":
                Scene = null;
                if (Globe != null && Globe.Bundle) Globe = null;
                a = BuildSnowman(); break;
            case "walk": a = Stroll(); break;
            case "climb": a = Explore(); break;
            case "cross": a = Cross(); break;
            case "clock": a = Nudge(); break;
            case "skate": a = Skate(); break;
            case "jump": a = Jumps(3); break;
            case "sleep": a = Sleep(40); break;
            case "wave": a = Wave(); break;
            case "listen": a = Listen(14, true); break;
            case "code": a = Code(); break;
            case "fish": a = GoFishing(); break;
            case "roast": a = Roasting(); break;
            case "read": a = Reading(); break;
            case "news": a = Tell(); break;
            case "party": a = Fireworks(); break;
        }
        act = AfterLanding(a).GetEnumerator();
    }

    IEnumerable<int> AfterLanding(IEnumerable<int> a)
    {
        while (Airborne) yield return 0;
        foreach (var _ in a) yield return 0;
    }

    public void Interrupt()
    {
        if (Building && Scene != null) Scene.StartMelt();
        Building = false;
        CutShort();
        if (Cake != null) Cake.Clear();                       // 烟花筒收走，已经飞上天的让它放完
        act = null; free = false;
        if (Hanging) LetGo();
        if (!air) VX = 0;
        if (On != null && On.Id < 0) On = null;
        tHatDown = 0;
        Bits.RemoveAll(b => b.Z || b.Ribbon || b.Ember || b.Smoke || b.Bubble);       // 被叫醒，zzz 立刻消失
        lieRate = 10; Cover = Bed = Lamp = 0; LampOn = false; Soft.Stop(); BedSoft.Stop(); LampSoft.Stop(); // 床和灯也立刻收走，人很快翻身起来
        Rest();
    }

    public void Poke()
    {
        if (Building) { Hearts(3); return; }
        Interrupt(); spun = 0;
        act = AfterLanding(Petted()).GetEnumerator();
    }

    public void Grab() { Interrupt(); spun = 0; X += Shift; Shift = 0; Door = null; Dragging = true; Grabbed = 0; VX = VY = 0; On = null; air = lost = startle = thrown = false; Settle(); }

    public void Drop(double vx, double vy)
    {
        Dragging = false;
        air = true; apex = Y;
        VX = Math.Max(-MaxThrow, Math.Min(MaxThrow, vx));
        VY = Math.Max(-MaxThrow, Math.Min(MaxThrow, vy));
        double speed = Math.Sqrt(VX * VX + VY * VY);
        thrown = true; lastFall = 0; spun = 0;
        bounce = speed > 400 ? .45 : 0;                      // 直直放手不弹，甩出去才弹
        spinA = 0;
        spinV = speed > 500 && Math.Abs(VX) > 150 ? Math.Sign(VX) * Math.Max(3, Math.Min(9, Math.Abs(VX) / 160)) : 0;
        act = Landing().GetEnumerator();
    }

    void Rest()
    {
        walking = false; Coming = false; Held = Item.None;
        tArmL = tArmR = 0; tEye = 1; tSink = 0; tLean = 0; tTilt = 0; Shaking = Dizzy = Stars = false; gazeX = gazeY = 0;
        tLie = tCover = tBed = tLamp = tRise = 0;
        Grooving = false; Nod = Bounce = 0; Phones = wearing ? 1 : 0;
        skating = Skates = Loosed = false; SledPuff = Bam = -1; tPush = pomPull = 0;
        HasCard = CardSunk = Knocking = sliding = Strain = false; Tap = tTap = 0;
        WipeSide = 0; Drops = 0;
        Fond = Happy = false; hatTip = 0; Match = 0; Grime = 0; Wonder = Shiver = -1; ArmOut = 0; Wince = 0;
        Chair = Paw = Pocket = LensOn = BookBack = false; Book = Lens = Dent = Turning = 0; Poof = PageT = Glint = -1;
        Logs = Fire = Stick = Twig = Roast = 0; Broke = -1; Out = -1; Bites = 0; Ablaze = Flip = AtMouth = false;
        Lap = tLap = LapOpen = LapText = LapBar = Stow = 0; Thought = Idea = -1; Toe = ToeUp = 0; LapShow = 0;
        OddT = -1; Glitch = Glow = false;
        Both = tBoth = Rod = Pool = 0; Line = 0; Catch = null; RodRest = Sunk = Holding = reeling = false; CatchTurn = Flop = 0; CatchSize = 1; Shine = Speechless = -1; Hop = 0; Telling = Wind = Smack = Baffled = -1; CatchFlat = 0; Rays = false; Tuck = 0; CatchBack = false;
    }

    // ---------- 每帧 ----------
    public void Update(double step)
    {
        dt = step;
        Grabbed = Dragging ? Grabbed + dt : 0;
        Sense();
        Feel();
        Welcome();
        if (!Dragging)
        {
            Footing();                                        // 先确认脚下还在，再继续动作
            if (free && Music && !wearing && !Airborne && VX == 0 && greeted) { Interrupt(); act = Listen(20, false).GetEnumerator(); }     // 一放歌就停下来听
            if (rubs >= 3 && !Fond && Pettable)
            {
                double nod = Nod; Interrupt(); spun = 0; Nod = nod;
                act = Stroked().GetEnumerator();
            }
            if (act == null || !act.MoveNext()) { Rest(); act = (Airborne ? Landing() : Next()).GetEnumerator(); }
            Physics();
            Footing();
        }
        else { tArmL = tArmR = .34; tEye = 1.25; Phase += dt * 14; }     // 被拎着：手平举在眼睛旁边，再高就像长了角

        if (!Coming) Shift = Toward(Shift, 0, 200);           // 进来的半路被打断：剩下的一小段直接滑进来
        if (Door != null && Shift == 0 && !Coming && !(Airborne && Y < Door.Top + 70)) Door = null;

        Turn = Ease(Turn, tTurn, 9);
        WalkAmt = Ease(WalkAmt, walking || Dragging ? 1 : 0, 14);
        ArmL = Ease(ArmL, tArmL, 14); ArmR = Ease(ArmR, tArmR, 14);
        Sink = Ease(Sink, tSink, 6); Lean = Ease(Lean, tLean, 8);
        Tilt = Ease(Tilt, tTilt, 14); HatDown = Ease(HatDown, tHatDown, 24);
        Lie = Toward(Lie, tLie, lieRate);
        Cover = Toward(Cover, tCover, 3);
        Bed = Toward(Bed, tBed, 2.8); Lamp = Toward(Lamp, tLamp, 3.2);
        Rise = Toward(Rise, tRise, Bed > 0 ? 45 : 160);
        Lap = Toward(Lap, tLap, 3.6); LapTime += dt; if (Thought >= 0) Thought += dt; if (Idea >= 0) Idea += dt; codeIn -= dt; snowIn -= dt; fishIn -= dt; roastIn -= dt; Ring += dt; Both = Toward(Both, tBoth, 9);
        Soft.Step(dt); BedSoft.Step(dt); LampSoft.Step(dt);
        Breath += dt; Tap = Toward(Tap, tTap, 16);
        Push = Ease(Push, tPush, 16);
        blink -= dt;
        if (blink < -.12) blink = 1.5 + rnd.NextDouble() * 4;
        Eye = Ease(Eye, blink < 0 ? Math.Min(.15, tEye) : tEye, 28);

        if (spinV == 0 && spinA != 0) spinA -= Math.Sign(spinA) * Math.Min(Math.Abs(spinA), 10 * dt);

        crouchV += (-170 * Crouch - 18 * crouchV) * dt; Crouch += crouchV * dt;
        bool reach = !Dragging && VY > 0 && Ground - Y < VY * .1;     // 马上着地：腿伸直去够地面
        bool loose = !Dragging && Airborne && (thrown || VY > 60);
        Kick = Ease(Kick, loose && !reach ? 1 : 0, 22);
        LegPhase += dt * 2.4;

        double lx = 0, ly = 0;
        if (!double.IsNaN(CursorX) && !walking && !Building && !Dizzy && !Happy && tEye > .6)   // 闭着眼就不看鼠标
        {
            double dx = CursorX - X, dy = CursorY - (Y - 26), d = Math.Sqrt(dx * dx + dy * dy);
            if (d < 220 && d > 1) { lx = dx / d; ly = dy / d; }
        }
        if (gazeX != 0 || gazeY != 0) { lx = gazeX; ly = gazeY; }
        newsIn = News ? newsIn - dt : 0;
        nudgeIn = Late ? nudgeIn - dt : Math.Max(nudgeIn, 60);
        LookX = Ease(LookX, lx, 8); LookY = Ease(LookY, ly, 8);

        HatPhysics();
        long beat = (long)Math.Floor(Beat);
        if (beat != noted)                                    // 戴着耳机时，隔几拍飘一个音符
        {
            noted = beat;
            if (wearing && (Music || Grooving) && !InBed && !Dragging && !Airborne && beat % (Grooving ? 3 : 8) == 0)
            {
                int s = beat % 2 == 0 ? 1 : -1;
                Bits.Add(new Bit { Note = true, Kind = rnd.Next(2), X = s * (20 + rnd.Next(4)), Y = -46, VX = s * 4, VY = -13, Life = 1.7 });
            }
        }
        Embers();
        if (Cake != null) { Cake.Update(dt); if (Cake.Gone) Cake = null; }
        fireIn -= dt;
        FlySled();
        foreach (var b in Bits) if (b.Stay) { b.X -= X + Shift - wasX; b.Y -= Y - wasY; }       // 留在原地的，不跟着它走
        wasX = X + Shift; wasY = Y;
        foreach (var b in Bits) { b.Age += dt; b.VY += b.G * dt; if (b.Ribbon) { b.VY = Math.Min(b.VY, 26 + b.Kind * 3); b.VX *= 1 - Math.Min(1, 2.2 * dt); } b.X += b.VX * dt; b.Y += b.VY * dt; }
        Bits.RemoveAll(b => b.Age > b.Life || (b.Dust || b.Ribbon) && b.G > 0 && b.VY > 0 && b.Y > -1);      // 雪粒落地就没了

        if (Scene != null) { Scene.Update(dt); if (Scene.Gone) Scene = null; }
        Props();
        bool snowed = Scene != null && Scene.Fall > .1 && !Dragging && Math.Abs(X - Scene.X) < SnowScene.HalfW - 10
            && Y <= Scene.Ground + 1 && Y > Scene.Ground - 70;
        HatSnow = Math.Max(0, Math.Min(1, HatSnow + dt * (snowed ? .06 * (.4 + Scene.Fall) : -.025)));
    }

    // ---------- 雪景和雪花球：也会站在窗口上、跟着窗口走、没了支撑就掉下去 ----------
    void Props()
    {
        foreach (var l in Litters) Tumble(l);
        Litters.RemoveAll(l => l.Gone);
        if (Globe != null)
        {
            var g = Globe;
            g.Swirl = Math.Max(.25, g.Swirl - dt * .5); g.Phase += dt * g.Swirl * 4;
            if (!g.Held) g.Support = Rest(g.X, ref g.Y, ref g.VY, g.Support);
            else g.VY = 0;
            if (g.Bundle)
            {
                g.Sway = Ease(g.Sway, 0, 7);
                bool down = !g.Held && g.VY == 0 && (g.Support != 0 || g.Y > FloorAt(g.X, g.Y) - 3);
                g.Open = down ? g.Open + dt : 0;
                if (g.Open > .36) Unwrap();
            }
        }
        if (Scene != null && !Building)
        {
            double y = Scene.Ground, vy = Scene.VY;
            long was = Scene.Support;
            double at = Scene.X + SnowScene.ManX;
            Scene.Support = Rest(at, ref y, ref vy, was);
            if (y != Scene.Ground) Scene.Dirty = true;
            if (Scene.VY > 0 && vy == 0) { Scene.Burst(SnowScene.ManX, -4, 14); Scene.Wobble = .5; }
            Scene.Ground = y; Scene.VY = vy;
            var p = Scene.Support != 0 ? Under(Scene.Support, at) : null;
            Scene.ClipL = p != null ? p.L - Scene.X : double.MinValue;
            Scene.ClipR = p != null ? p.R - Scene.X : double.MaxValue;
        }
    }

    // 杂物：抛出去、弹两下、滑一小段停住，过一会儿噗的一下没了
    void Toss(Fish f, double x, double y, int dir)
    {
        if (Litters.Count >= MaxLitter) Litters.RemoveAt(0);
        Litters.Add(new Litter { F = f, X = x, Y = y, VX = dir * (150 + rnd.NextDouble() * 60), VY = -290 - rnd.NextDouble() * 50,
                                 Spin = dir * (420 + rnd.NextDouble() * 240), Flip = BedSide < 0, Skip = On != null && On.Id > 0 ? On.Id : 0 });
    }

    void Tumble(Litter l)
    {
        l.Life += dt;
        if (l.Down || l.Puff >= 0) l.Age += dt;
        if (l.Down)
        {
            var p = l.Support != 0 ? Under(l.Support, l.X) : null;
            double ground = p != null ? p.Y : FloorAt(l.X, l.Y);
            if (p == null && (l.Support != 0 || l.Y + l.Low < ground - 3))                  // 滑出边沿，或者窗口没了
            {
                l.Down = false; l.Support = 0;
                l.Spin = l.VX < 0 ? -200 : 200;
            }
            else
            {
                double flat = Math.Round(l.Turn / 90) * 90;                                   // 倒向最近的一面
                l.Turn = Toward(l.Turn, flat, 420);
                l.VX = Toward(l.VX, 0, 240);
                Slide(l);
                l.Y = ground - l.Low;
                return;
            }
        }
        l.Turn += l.Spin * dt;
        double old = l.Y + l.Low;
        l.VY += ThrowGravity * dt; l.Y += l.VY * dt;
        Slide(l);
        double floor = FloorAt(l.X, l.Y), bottom = l.Y + l.Low;
        if (l.VY < 0) { if (bottom > floor) l.Y = floor - l.Low; return; }
        Plat best = null;
        foreach (var q in Plats)
            if (q.Id != l.Skip && q.Y >= old - 3 && q.Y < floor && l.X > q.L && l.X < q.R && (best == null || q.Y < best.Y)) best = q;
        double land = best != null ? best.Y : floor;
        if (bottom < land) return;
        l.Y = land - l.Low;
        if (l.F.Odd == 3)                                     // 贴图丢了：一碰到地就粘住，把那块地也弄坏了
        {
            l.VX = l.VY = 0; l.Spin = l.Turn = 0; l.Skip = 0; l.Down = true; l.Y = land - l.Low; l.Support = best != null ? best.Id : 0;
            return;
        }
        l.VX *= .6;
        if (l.VY > 130) { l.VY = -Math.Min(230, l.VY * .34); l.Spin *= .55; return; }
        l.VY = 0; l.Spin = 0; l.Skip = 0; l.Down = true; l.Support = best != null ? best.Id : 0;
    }

    // 横着走一步，碰到屏幕边就弹回来
    void Slide(Litter l)
    {
        double x = l.X + l.VX * dt, edge = x + (l.VX < 0 ? -11 : 11);
        if (l.VX != 0 && ZoneAt(edge, l.Y + l.Low) == null && ZoneAt(l.X, l.Y + l.Low) != null) { l.VX *= -.4; l.Spin *= -.5; }
        else l.X = x;
    }

    Plat Under(long id, double x) { return Plats.Find(p => p.Id == id && x > p.L - 4 && x < p.R + 4); }

    long Rest(double x, ref double y, ref double vy, long id)
    {
        var p = id != 0 ? Under(id, x) : null;
        if (p != null) { y = p.Y; vy = 0; return id; }
        double floor = FloorAt(x, y);
        if (id == 0 && vy == 0 && y > floor - 3) { y = floor; return 0; }
        double old = y;
        vy += ThrowGravity * dt; y += vy * dt;
        Plat best = null;
        foreach (var q in Plats)
            if (q.Y >= old - .01 && q.Y < floor && x > q.L && x < q.R && (best == null || q.Y < best.Y)) best = q;
        double land = best != null ? best.Y : floor;
        if (y < land) return 0;
        y = land; vy = 0;
        return best != null ? best.Id : 0;
    }

    public bool CanPack { get { return Scene != null && !Building && Scene.Life > 0 && Scene.Melt < 0 && Globe == null; } }
    public bool CanUnpack { get { return Globe != null && !Globe.Bundle && Scene == null && !Globe.Held; } }

    // 拖雪人：裹成包袱拎走
    public void Lift()
    {
        if (!CanPack) return;
        Pack0(true);
        Globe.Held = true;
    }

    // 包袱落地打开，雪人一层一层冒出来
    void Unwrap()
    {
        var g = Globe;
        Globe = null;
        if (Building || Scene != null) return;
        Scene = new SnowScene(g.X - SnowScene.ManX, g.Y, rnd) { HatKind = g.HatKind, ScarfKind = g.ScarfKind, Support = g.Support };
        Scene.Grow(Math.Max(60, g.Life), g.Fall);
    }

    public void Pack()
    {
        if (CanPack) Pack0(false);
    }

    void Pack0(bool bundle)
    {
        Globe = new Globe { Bundle = bundle, Life = Scene.Life, Fall = Scene.Build >= 0 ? 0 : Scene.Fall, X = Scene.X + SnowScene.ManX, Y = Scene.Ground, Support = Scene.Support, Swirl = 3,
                            HatKind = Scene.HatKind, ScarfKind = Scene.ScarfKind };
        Scene = null;
    }

    public void Unpack()
    {
        if (!CanUnpack) return;
        Scene = new SnowScene(Globe.X - SnowScene.ManX, Globe.Y, rnd) {
            HatKind = Globe.HatKind, ScarfKind = Globe.ScarfKind, Support = Globe.Support, VY = Globe.VY };
        Scene.Finish();
        Globe = null;
    }

    public void DragGlobe(double x, double y)
    {
        Globe.Swirl = Math.Min(4, Globe.Swirl + (Math.Abs(x - Globe.X) + Math.Abs(y - Globe.Y)) * .02);
        Globe.Sway = Math.Max(-8, Math.Min(8, Globe.Sway - (x - Globe.X) * .25));
        Globe.Held = true; Globe.Support = 0;
        Globe.X = x; Globe.Y = Math.Min(y, FloorAt(x, y));
    }

    // 需要盯着的窗口
    public IEnumerable<long> Watched()
    {
        var ids = new HashSet<long>();
        if (On != null) ids.Add(On.Id);
        ids.Add(HoldId);
        if (Globe != null) ids.Add(Globe.Support);
        foreach (var l in Litters) ids.Add(l.Support);
        if (Scene != null) ids.Add(Scene.Support);
        ids.RemoveWhere(i => i <= 0);
        return ids;
    }

    void HatPhysics()
    {
        if (double.IsNaN(prevX)) { prevX = X + Shift; prevY = Y; }
        double y = Y - Rise - Hop, vx = (X + Shift - prevX) / dt, vy = (y - prevY) / dt;
        prevX = X + Shift; prevY = y;
        HatLift = Ease(HatLift, Lie > .3 ? 0 : Math.Max(WipeSide != 0 ? 4.4 : hatTip, Math.Min(9, vy * .04)), 10);
        double pull = Math.Max(-4, Math.Min(4, -vx * .05)) + (Lie > .5 ? BedSide * 3 : 0) + pomPull;   // 躺下后毛球往地面垂
        pomV += (260 * (pull - PomX) - 9 * pomV) * dt;
        PomX = Math.Max(-6, Math.Min(6, PomX + pomV * dt));
    }

    double Toward(double v, double target, double rate) { return v < target ? Math.Min(target, v + rate * dt) : Math.Max(target, v - rate * dt); }

    double Ease(double v, double target, double rate) { return v + (target - v) * Math.Min(1, rate * dt); }

    // ---------- 屏幕 ----------
    public void SetZones(List<Zone> list)
    {
        bool same = list.Count == zones.Count;
        for (int i = 0; same && i < list.Count; i++) same = list[i].Busy == zones[i].Busy;
        if (!same) walls++;
        zones = list;
        cliffs.Clear();
        for (int i = 0; i < list.Count; i++)
        {
            var z = list[i];
            Zone a = Beside(z, -1), b = Beside(z, 1);
            var c = new Plat { Id = -1 - i, L = z.L, R = z.R, Y = z.Floor, WinL = z.L, WinR = z.R,
                               LOpen = a != null && a.Floor > z.Floor + Step, ROpen = b != null && b.Floor > z.Floor + Step };
            if (c.LOpen) c.Bottom = a.Floor + 50;
            if (c.ROpen) c.Bottom = Math.Max(c.Bottom, b.Floor + 50);
            cliffs.Add(c);
        }
        if (On != null && On.Id < 0) { long id = On.Id; On = cliffs.Find(c => c.Id == id); }
        if (Scene != null && !Building) { double x = Seen(Scene.X + SnowScene.ManX) - SnowScene.ManX; if (x != Scene.X) { Scene.X = x; Scene.Dirty = true; } }
        if (Globe != null && !Globe.Held) Globe.X = Seen(Globe.X);
        foreach (var l in Litters) l.X = Seen(l.X);
        Sense();
        if (Dragging && Y > Floor) Y = Floor;
    }

    // 屏幕拔掉或变小了：把留在外面的东西挪回最近的屏幕里
    double Seen(double x)
    {
        double best = x, near = double.MaxValue;
        foreach (var z in zones)
        {
            if (x >= z.L && x <= z.R) return x;
            double at = Math.Max(z.L + 30, Math.Min(z.R - 30, x));
            if (Math.Abs(at - x) < near) { near = Math.Abs(at - x); best = at; }
        }
        return best;
    }

    // 左边或右边紧挨着、并且中间真的连通的屏幕。被全屏占着的当作没有
    Zone Beside(Zone z, int side)
    {
        foreach (var n in zones)
            if (n != z && !n.Busy && Math.Abs(side > 0 ? n.L - z.R : n.R - z.L) < 4 && n.Top < z.Floor - 60 && z.Top < n.Floor - 60) return n;
        return null;
    }

    // x 处、高度 y 下面最近的屏幕底部
    Zone ZoneAt(double x, double y)
    {
        Zone best = null;
        foreach (var z in zones)
            if (x >= z.L && x <= z.R && z.Floor >= y - Step && (best == null || z.Floor < best.Floor)) best = z;
        return best;
    }

    double FloorAt(double x, double y)
    {
        var z = ZoneAt(x, y);
        if (z != null) return z.Floor;
        double best = double.NaN, near = double.MaxValue;     // 跑到所有屏幕外面了：取最近那块的底部
        foreach (var n in zones)
        {
            double d = Math.Max(0, Math.Max(n.L - x, x - n.R));
            if (d < near || (d == near && n.Floor > best)) { near = d; best = n.Floor; }
        }
        return near == double.MaxValue ? Y : best;
    }

    void Sense()
    {
        if (zones.Count == 0) return;
        Floor = FloorAt(X, Y);
        var z = ZoneAt(X, Y);
        if (z == null)
        {
            z = zones[0];
            foreach (var n in zones)
                if (Math.Max(n.L - X, X - n.R) < Math.Max(z.L - X, X - z.R)) z = n;
        }
        Left = z.L; Right = z.R;
        for (bool more = true; more; )
        {
            more = false;
            foreach (var n in zones)
            {
                if (n.Floor < Y - Step || n.Busy) continue;   // 比它高的屏幕底部，侧面就是墙；全屏的那块也不过去
                if (Math.Abs(n.R - Left) < 4 && n.L < Left) { Left = n.L; more = true; }
                if (Math.Abs(n.L - Right) < 4 && n.R > Right) { Right = n.R; more = true; }
            }
        }
    }

    // 同一高度、能一直走过去的地面
    double RunEdge(int side)
    {
        var z = ZoneAt(X, Y);
        if (z == null) return side > 0 ? Right : Left;
        for (int i = 0; i < zones.Count; i++)
        {
            var n = Beside(z, side);
            if (n == null || Math.Abs(n.Floor - z.Floor) > Step) break;
            z = n;
        }
        return side > 0 ? z.R : z.L;
    }

    bool Fits(double x, double y) { return ZoneAt(x - HalfW, y) != null && ZoneAt(x + HalfW, y) != null; }

    // ---------- 物理 ----------
    // 站着的窗口突然没了：打断当前动作，往下掉
    void Footing()
    {
        if (lost && On == null && !air && !Hanging) { air = startle = true; apex = Y; VX = VY = 0; }
        lost = false;
        if (!startle) return;
        startle = false;
        Interrupt();
        act = Landing().GetEnumerator();
    }

    // (x, y) 正下方最近的落脚点
    double Below(double x, double y)
    {
        var p = PlatBelow(x, y);
        return p != null ? p.Y : FloorAt(x, y);
    }

    Plat PlatBelow(double x, double y)
    {
        Plat best = null;
        if (Building && Scene != null) return null;           // 堆雪人时只认地面
        double floor = FloorAt(x, y);
        foreach (var p in Plats)
            if (p.Id != skipId && p.Y >= y - .01 && p.Y < floor && x > p.L - 2 && x < p.R + 2 && (best == null || p.Y < best.Y)) best = p;
        return best;
    }

    void Physics()
    {
        if (Hanging) { air = false; return; }
        if (!air && VY < 0) { air = true; apex = Y; On = null; }
        Sense();
        if (!air) { Stand(); return; }

        double oldY = Y;
        VY += (thrown ? ThrowGravity : Gravity) * dt; Y += VY * dt; X += VX * dt;
        if (thrown) { VX *= 1 - .12 * dt; spinA += spinV * dt; spun += Math.Abs(spinV) * dt; }
        if (skating && VX != 0 && (VX < 0 ? X < Left + HalfW : X > Right - HalfW)) { bonk = Math.Sign(VX); VX = 0; }
        if (X < Left + HalfW) { X = Left + HalfW; if (VX < 0) HitWall(1); }
        if (X > Right - HalfW) { X = Right - HalfW; if (VX > 0) HitWall(-1); }
        if (thrown && VY < 0 && Y - 50 < Ceiling()) VY = -VY * .4;
        apex = Math.Min(apex, Y);

        var land = PlatBelow(X, oldY);
        Ground = land != null ? land.Y : FloorAt(X, oldY);
        if (VY < 0 || Y < Ground) return;

        double hit = VY;
        crouchV = Math.Min(220, hit * .5);
        lastFall = Math.Max(thrown ? lastFall : 0, Ground - apex);
        Y = Ground;
        if (thrown && bounce > 0 && hit > 260)                              // 弹起来
        {
            VY = -hit * bounce; VX *= .72; apex = Y;
            AimSpin(2 * -VY / ThrowGravity);
            Dust(3);
            return;
        }
        VY = 0; air = false; On = land; skipId = 0; Settle();
        if (!thrown || Math.Abs(VX) < 40) VX = 0;             // 还有速度就贴地滑一段
        thrown = false;
    }

    void Stand()
    {
        if (skating && VX != 0 && (On != null ? X < On.L - 3 || X > On.R + 3 : Y < Floor - Step))
        {
            On = null; air = thrown = true;                   // 冲出边缘：带着速度飞出去，落地接着滑
            apex = Y; VY = -50; bounce = lastFall = spinA = spinV = spun = 0;
            return;
        }
        if (On != null && (X < On.L - 3 || X > On.R + 3 || On.Y > Floor + Step)) { On = null; lost = true; }
        if (On == null && (lost || Y < Floor - Step)) { lost = true; return; }
        Y = Ground = On != null ? On.Y : Floor;
        if (VX != 0)
        {
            X += VX * dt;
            VX -= Math.Sign(VX) * Math.Min(Math.Abs(VX), (skating ? 25 : 620) * dt);
            if (!skating && rnd.Next(5) == 0) Dust(1);
        }
        if (X < Left + HalfW || X > Right - HalfW) { if (skating && VX != 0) bonk = Math.Sign(VX); VX = 0; }
        X = Math.Max(Left + HalfW, Math.Min(Right - HalfW, X));
    }

    // 调整转速，让这一跳落地时正好头朝上
    void AimSpin(double flight)
    {
        if (spinV == 0) { Settle(); return; }
        int dir = Math.Sign(spinV);
        double end = Math.Round((spinA + spinV * .8 * flight) / 4) * 4;
        while ((end - spinA) * dir < .5) end += 4 * dir;
        if (Math.Abs(end - spinA) / flight > 11) { Settle(); return; }      // 跳得太矮，来不及再转
        spinV = (end - spinA) / flight;
    }

    // 不再翻了：从最近的方向平滑转正
    void Settle() { spinA -= 4 * Math.Round(spinA / 4); spinV = 0; }

    void HitWall(int away)
    {
        VX = away * Math.Abs(VX) * .6;
        spinV = -spinV * .8;
    }

    double Ceiling()
    {
        double top = double.MaxValue;
        foreach (var z in zones) if (X >= z.L && X <= z.R) top = Math.Min(top, z.Top);
        return top == double.MaxValue ? double.MinValue : top;
    }

    void Dust(int n)
    {
        for (int i = 0; i < n; i++)
            Bits.Add(new Bit { Dust = true, X = (rnd.NextDouble() - .5) * 30, Y = -2, VX = (rnd.NextDouble() - .5) * 60,
                               VY = -6 - rnd.NextDouble() * 16, Life = .35 });
    }

    // ---------- 窗口变化（由主程序通知） ----------
    public void SetPlatforms(List<Plat> list)
    {
        Plats = list;
        if (On == null || On.Id < 0) return;
        long id = On.Id;
        On = null;
        foreach (var p in list) if (p.Id == id && X >= p.L - 3 && X <= p.R + 3) On = p;
        lost = On == null;
    }

    public void LoseWindow(long id)
    {
        Plats.RemoveAll(p => p.Id == id);
        if (On != null && On.Id == id) { On = null; lost = true; }
    }

    // 窗口被拖动或改变大小：站在上面就跟着走
    public bool MoveWindow(long id, double l, double r, double t, double b)
    {
        bool changed = false, moved = false;
        foreach (var p in Plats)
        {
            if (p.Id != id) continue;
            double dl = l - p.WinL, dr = r - p.WinR;
            if (Math.Abs(dl) + Math.Abs(dr) + Math.Abs(t - p.Y) + Math.Abs(b - p.Bottom) < .01) continue;
            changed = true;
            if (Math.Abs(dl - dr) < .01)
            {
                p.L += dl; p.R += dl;
                if (p == On) { X += dl; carried += dl; }
                if (!moved)
                {
                    moved = true;
                    if (Globe != null && Globe.Support == id) Globe.X += dl;
                    foreach (var j in Litters) if (j.Support == id) j.X += dl;
                    if (Scene != null && Scene.Support == id) { Scene.X += dl; Scene.Dirty = true; }
                }
            }
            else { if (p.LOpen) p.L = l; if (p.ROpen) p.R = r; }
            p.WinL = l; p.WinR = r; p.Y = t; p.Bottom = b;
        }
        return changed;
    }

    // ---------- 行为 ----------
    // 哪些动作不让它自己做：",snow,fish," 这样写。点了让它做还是会做
    public string Off = ",";
    bool Ok(string what) { return Off.IndexOf("," + what + ",") < 0; }

    // 0~41 散步，42~65 发呆，66~73 跳，74~81 发呆，82~87 睡，88~91 滑雪橇，后面是别的。抽到关掉的就重抽
    int Roll()
    {
        for (int i = 0; i < 12; i++)
        {
            int r = rnd.Next(100);
            if (r < 42 ? Ok("walk") : r < 66 ? true : r < 74 ? Ok("jump") : r < 82 ? true : r < 88 ? Ok("sleep") : r < 92 ? Ok("skate") : true) return r;
        }
        return 50;
    }

    IEnumerable<int> Next()
    {
        done++; free = false;
        if (On != null && On.Id < 0) On = null;
        if (!greeted) { greeted = true; return Wave(); }
        if (News && newsIn <= 0) return Tell();
        if (wearing && !Music) return TakeOff();
        if (Music && (!wearing || rnd.Next(100) < (Calm ? 85 : 28))) return Listen(12 + rnd.NextDouble() * 14, false);
        if (Calm) { if (codeIn < 0 && Ok("code") && rnd.Next(6) == 0) return Code(); if (readIn < 0 && Ok("read") && rnd.Next(6) == 0) return Reading(); if (fishIn < 0 && Ok("fish") && rnd.Next(6) == 0) return GoFishing(); if (Ok("sleep") && rnd.Next(4) == 0) return Sleep(30); free = true; return Idle(4); }
        if (Late && nudgeIn <= 0 && Clocks.Count > 0) return Nudge();
        if (Eve && Due) return Fireworks();
        int r = rnd.Next(100);
        if (Ok("climb") && (done == 2 || done == 3 || r < (On != null ? 40 : 22))) return Explore();
        if (Ok("cross") && On == null && rnd.Next(100) < 12 && (Beside(ZoneAt(X, Y), -1) ?? Beside(ZoneAt(X, Y), 1)) != null) return Cross();
        r = Roll();
        free = r < 82;
        if (r < 42) return Stroll();
        if (r < 66) return Idle(2 + rnd.NextDouble() * 4);
        if (r < 74) return Jumps(1 + rnd.Next(2));
        if (r < 82) return Idle(2 + rnd.NextDouble() * 4);
        if (r < 88) return Sleep(15 + rnd.NextDouble() * 15);
        if (r < 92) return Skate();
        if (codeIn < 0 && Ok("code") && rnd.Next(100) < 45) return Code();
        if (fishIn < 0 && Ok("fish") && rnd.Next(100) < 60) return GoFishing();
        if (roastIn < 0 && Ok("roast") && rnd.Next(100) < 60) return Roasting();
        if (readIn < 0 && Ok("read") && rnd.Next(100) < 60) return Reading();
        if (Due && rnd.Next(100) < 60) return Fireworks();
        if (snowIn < 0 && Ok("snow") && !Soon && Scene == null && Globe == null) return BuildSnowman();
        if (Ok("wave")) return Wave();
        free = true;
        return Idle(3);
    }

    // 有新版本：一阵风把一封信拍在脸上，掀开偷看，看不懂，塞回去举给你看，蹦几下，再收起来
    IEnumerable<int> Tell()
    {
        newsIn = 1800;                                        // 半小时后再说
        Telling = 0; tTurn = 0; BedSide = 1; reeling = true;
        Catch = Fish.Letter; CatchTurn = 0;
        double hold = -2 - Catch.High;
        int d = WindDir = X - ZoneAt(X, Y).L < 150 ? -1 : ZoneAt(X, Y).R - X < 150 ? 1 : rnd.Next(2) * 2 - 1;     // 从宽敞的那边吹来
        CatchX = -d * 170; CatchY = -60;
        for (Wind = 0; Wind < 1.2; Wind += dt)                // 起风了，信被卷着翻过来，越来越快
        {
            double k = Math.Pow(Math.Max(0, (Wind - .4) / .8), 1.7);
            tTilt = Wind > .15 ? d * 2 : 0; tLean = d; pomPull = d * 9;
            gazeX = -d; gazeY = k > 0 && k < .4 ? -1 : 0; tEye = k > 0 ? 1.25 : 1;
            CatchX = -d * 170 * (1 - k); CatchY = -60 + 36 * k - Math.Sin(k * 9) * 12 * (1 - k); CatchTurn = (int)(k * 8) % 4;
            yield return 0;
        }
        CatchX = 0; CatchY = -24; CatchTurn = 0;              // 啪叽！拍扁在脸上，人往后一仰
        Tilt = tTilt = d * 4; crouchV = 90; ArmL = ArmR = 1; Hands(1); Smack = 0; pomPull = -d * 9;
        for (int n = 0; n < 8; n++)
            Bits.Add(new Bit { Dust = true, White = n % 2 == 0, X = (n % 4 - 1.5) * 14, Y = n < 4 ? -34 : -18, VX = (n % 4 - 1.5) * 60, VY = n < 4 ? -70 : -20, G = 300, Life = .5 });
        for (double t = 0; t < .95; t += dt)
        {
            Wind += dt; Smack += dt;
            CatchFlat = t < .1 ? .5 : t < .2 ? .3 : t < .28 ? -.15 : t < .36 ? .12 : 0;      // 扁，弹回来，再晃一下
            if (t > .25) { tTilt = 0; pomPull = 0; tLean = 0; Hands(.3); }
            if (t > .55) CatchY = -24 + Q2(10 * (t - .55) / .4);                             // 顺着脸慢慢滑下来
            yield return 0;
        }
        Smack = Wind = -1; Hands(0); Holding = true; gazeX = 0; gazeY = 1; tEye = 1.2; Nod = 2;
        double low = CatchY;
        for (double t = 0; t < .12; t += dt) { CatchY = low + (hold - low) * Smooth(t / .12); yield return 0; }
        CatchY = hold; Nod = 0; tEye = 1;
        foreach (var _ in Wait(.3)) yield return 0;

        gazeY = .01;                                          // 身子不动，眼睛左右瞄瞄有没有人
        foreach (int look in new[] { -1, 1 })
        {
            gazeX = look * 1.5;
            foreach (var _ in Wait(.5)) yield return 0;
        }
        gazeX = 0; gazeY = 1;
        foreach (var _ in Swap(Fish.Opened, .25)) yield return 0;                            // 掀开一条缝，往里瞅
        Catch = Fish.Peek; CatchY = -2 - Catch.High;
        for (double t = 0; t < 1; t += dt) { gazeX = -.8 + 1.6 * (t % .5 / .5); yield return 0; }
        gazeX = -d * 1.5; gazeY = .01;                        // 再瞄一眼旁边
        foreach (var _ in Wait(.4)) yield return 0;
        gazeY = 1; tEye = 1.15;                               // 还是看不懂
        for (Baffled = 0; Baffled < 1.5; Baffled += dt) { gazeX = Baffled < .7 ? -.8 + 1.6 * (Baffled / .7) : 0; yield return 0; }
        Baffled = -1; tEye = 1;
        foreach (var _ in Swap(Fish.Opened, .12)) yield return 0;                            // 赶紧塞回去，按两下
        Catch = Fish.Letter; CatchY = hold;
        for (int n = 0; n < 2; n++)
        {
            CatchFlat = .12; Nod = 2; foreach (var _ in Wait(.09)) yield return 0;
            CatchFlat = 0; Nod = 0; foreach (var _ in Wait(.09)) yield return 0;
        }
        foreach (var _ in HoldUp(-34)) yield return 0;
        Happy = false; tEye = 1.1; Rays = true;               // 看着你：你瞅瞅，你瞅瞅嘛
        for (int i = 0; i < 3; i++)
        {
            for (int n = 0; n < 2; n++) foreach (var _ in Jump(n == 0 ? 5 : 8)) yield return 0;
            foreach (var _ in Wait(i < 2 ? .9 : 1.4)) yield return 0;      // 举着等你看
        }
        Rays = false;
        foreach (var _ in PutAway()) yield return 0;
        Happy = reeling = false; Telling = -1;
    }

    static double Q2(double v) { return Math.Round(v / 2) * 2; }

    // 手里换一样东西，底边不动
    IEnumerable<int> Swap(Fish f, double secs)
    {
        Catch = f; CatchY = -2 - f.High;
        foreach (var _ in Wait(secs)) yield return 0;
    }

    // 把怀里的东西举到头顶，底边在 bottom
    IEnumerable<int> HoldUp(double bottom)
    {
        reeling = true; gazeX = 0; gazeY = -1;
        double from = CatchY, top = bottom - Catch.High;
        tSink = 3;
        foreach (var _ in Wait(.1)) yield return 0;
        tSink = 0;
        for (double t = 0; t < .2; t += dt) { CatchY = from + (top - from) * Smooth(t / .2); yield return 0; }
        CatchY = top; Happy = true; gazeY = 0;
    }

    // 收进侧边的口袋：往上一提，划条弧线越来越小地塞进去，低头掖几下，拍两下。鱼竿在一边就收到另一边
    static readonly double[] FussAt = { 0, .10, .20, .30, .42, .52, .63, .73 }, FussDrop = { 6, 0, 6, 2, -4, 5, -4, 5 };
    IEnumerable<int> PutAway()
    {
        int d = Rod > 0 ? -BedSide : 1;
        double top = CatchY - 2;
        Shine = -1; CatchY = top; Sink = tSink = -2;
        foreach (var _ in Wait(.11)) yield return 0;
        tSink = 0; Happy = false; tEye = 1; tTurn = d; gazeX = 0; gazeY = .01; Tuck = d;
        for (double t = 0; t < .26; t += dt)
        {
            double k = t / .26; k = k * k * (1.6 - .6 * k);
            CatchX = d * (2 * k * (1 - k) * 34 + k * k * 19); CatchY = (1 - k) * (1 - k) * top + 2 * k * (1 - k) * (top + 4) - k * k * 13;
            CatchSize = 1 - .8 * k; CatchBack = k > .86;
            TuckNear = -34 + 16 * k; TuckFar = k < .5 ? -34 + 16 * k : -20 + 2 * k; TuckX = k < .5 ? 24 : -6 + 10 * k;
            if (k > .4) gazeY = 1;
            pomPull = -3 * d * k;
            yield return 0;
        }
        Catch = null; CatchX = 0; CatchSize = 1; CatchBack = false; pomPull = 0; gazeY = 1; TuckX = 3;
        int n = 0;
        for (double t = 0; t < .85; t += dt)
        {
            while (n < FussAt.Length - 1 && t >= FussAt[n + 1]) n++;
            bool pat = n >= 4;                                // 前面是掖，两只手一上一下；最后两下是一起拍
            TuckNear = -24 + FussDrop[n]; TuckFar = Math.Max(-20, Math.Min(-16, pat ? -22 + FussDrop[n] * 1.2 : -16 - FussDrop[n]));
            Nod = t < .08 || pat && FussDrop[n] > 0 ? 2 : 0;
            yield return 0;
        }
        Tuck = 0; Holding = false; Nod = 0; Happy = true; gazeY = 0; tTurn = 0;
        foreach (var _ in Wait(.4)) yield return 0;
    }

    // 很晚了：走到时间旁边，把时间拔出来放在胸前，拍一拍给你看，再塞回去，伸个懒腰，示范一下睡觉
    IEnumerable<int> Nudge()
    {
        nudgeIn = 1200 + rnd.NextDouble() * 900;              // 20~35 分钟后再说
        foreach (var _ in Descend()) yield return 0;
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

        tArmL = tArmR = -.35; Knocking = true;                // 放在胸前，正对着你
        gazeX = 0; gazeY = .01;
        foreach (var _ in Wait(.45)) yield return 0;
        for (int i = 0; i < 2; i++)                           // 低头拍两下牌子，再抬头看你
        {
            gazeY = 1;
            foreach (var _ in Wait(.2)) yield return 0;
            for (int k = 0; k < 2; k++)
            {
                tTap = 1; foreach (var _ in Wait(.14)) yield return 0;
                tTap = 0; foreach (var _ in Wait(.07)) yield return 0;
                CardY = CardHeld + 1; foreach (var _ in Wait(.08)) yield return 0;
                CardY = CardHeld; foreach (var _ in Wait(.06)) yield return 0;
            }
            gazeY = .01;
            foreach (var _ in Wait(1.2)) yield return 0;
        }
        tEye = .28;                                           // 看着看着自己先困了
        foreach (var _ in Wait(.9)) yield return 0;
        tEye = 1;
        foreach (var _ in Wait(.4)) yield return 0;

        Knocking = false;                                     // 塞回任务栏里
        tTurn = side; gazeX = side; gazeY = 1;
        foreach (var _ in Slide(at - X, -CardH / 2 - 4, .35, 6)) yield return 0;
        CardSunk = true; Reach(side, -.75); tSink = 4;
        foreach (var _ in Slide(at - X, CardH / 2 + 1, .4, 0)) yield return 0;
        HasCard = CardSunk = false;
        foreach (var _ in Wait(.25)) yield return 0;
        Rest();
        foreach (var _ in Wait(.4)) yield return 0;

        tEye = .15; tArmL = tArmR = 1; tTilt = side;          // 伸个懒腰
        foreach (var _ in Wait(1.3)) yield return 0;
        Rest();
        foreach (var _ in Wait(.3)) yield return 0;
        foreach (var _ in Sleep(6)) yield return 0;
    }

    void Reach(int side, double arm)
    {
        tArmL = side < 0 ? arm : .2; tArmR = side > 0 ? arm : .2;
    }

    // 憋着劲跟任务栏较劲，头上甩汗珠
    IEnumerable<int> Struggle(double secs, int side)
    {
        double sweat = .05;
        for (double t = 0; t < secs; t += dt)
        {
            if (t > sweat)
            {
                sweat += .2;
                int s = rnd.Next(3) == 0 ? side : -side;
                Bits.Add(new Bit { Sweat = true, X = s * 20, Y = -34 - rnd.NextDouble() * 8, VX = s * (22 + rnd.NextDouble() * 20), VY = -45, G = 230, Life = .5 });
            }
            yield return 0;
        }
    }

    // 照片从现在的位置挪到 (x, y)，中途往上拱 hump 那么高
    IEnumerable<int> Slide(double x, double y, double secs, double hump)
    {
        double x0 = CardX, y0 = CardY;
        sliding = true;
        for (double t = 0; t < secs; t += dt)
        {
            double k = t / secs;
            CardX = x0 + (x - x0) * k; CardY = y0 + (y - y0) * k - Math.Sin(k * Math.PI) * hump;
            yield return 0;
        }
        CardX = x; CardY = y; sliding = false;
    }

    IEnumerable<int> Wait(double secs)
    {
        for (double t = 0; t < secs; t += dt) yield return 0;
    }

    IEnumerable<int> WalkTo(double x, double speed)
    {
        double lo = Lo, hi = Math.Max(lo, Hi), c = carried;
        int seen = walls;
        x = Math.Max(lo, Math.Min(hi, x));
        double dir = Math.Sign(x - X);
        tTurn = dir; walking = true;
        while (dir * (x - X) > .3)
        {
            double s = Math.Min(speed * dt, Math.Abs(x - X));
            if (On != null && (dir < 0 ? X - s < On.L : X + s > On.R)) break;   // 窗口被缩小了
            X += dir * s; Phase += s * .34;
            yield return 0;
            x += carried - c; c = carried;
            if (seen != walls) { seen = walls; x = Math.Max(Lo, Math.Min(Math.Max(Lo, Hi), x)); }     // 走到一半，那边全屏了
        }
        walking = false;
    }

    // 现在能走的左右范围
    double Lo { get { return On != null ? Math.Max(Left + HalfW, On.L + 2) : RunEdge(-1) + HalfW; } }
    double Hi { get { return On != null ? Math.Min(Right - HalfW, On.R - 2) : RunEdge(1) - HalfW; } }

    IEnumerable<int> Idle(double secs)
    {
        for (double t = 0, next = 0; t < secs; t += dt)
        {
            if (t >= next) { tTurn = rnd.Next(3) - 1; next = t + 1 + rnd.NextDouble() * 2; }
            yield return 0;
        }
    }

    IEnumerable<int> Stroll()
    {
        double lo = Lo, span = Math.Max(0, Hi - lo), x;
        do x = lo + rnd.NextDouble() * span; while (Math.Abs(x - X) < 40 && span > 120);
        x = X + Math.Max(-260, Math.Min(260, x - X));
        foreach (var _ in WalkTo(x, WalkSpeed * (rnd.Next(4) == 0 ? 2 : 1))) yield return 0;
    }

    IEnumerable<int> Jump(double height)
    {
        tSink = 4;
        foreach (var _ in Wait(.12)) yield return 0;
        tSink = 0; Sink = 0;
        VY = -Math.Sqrt(2 * Gravity * height);
        do yield return 0; while (Airborne);
    }

    IEnumerable<int> Jumps(int n)
    {
        for (int i = 0; i < n; i++)
        {
            tArmL = tArmR = 1;
            foreach (var _ in Jump(12 + rnd.NextDouble() * 8)) yield return 0;
            tArmL = tArmR = 0;
            foreach (var _ in Wait(.15)) yield return 0;
        }
    }

    IEnumerable<int> Wave()
    {
        tTurn = 0;
        for (double t = 0; t < 1.8; t += dt) { tArmR = .75 + .35 * Math.Sin(t * 16); yield return 0; }
        tArmR = 0;
    }

    IEnumerable<int> Sleep(double secs)
    {
        if (wearing) foreach (var _ in TakeOff()) yield return 0;     // 摘了耳机再睡，不硌
        foreach (var _ in Room(BedAway + BedHead)) yield return 0;    // 床和台灯都摆在一边，另一边只要站得下
        BedOff = BedSide * BedAway;

        tTurn = gazeX = BedSide; Raise(.9);                   // 手往旁边一伸，直接拿出一张床
        foreach (var _ in Wait(.15)) yield return 0;
        tBed = 1;
        while (Bed < 1) yield return 0;
        Bits.Add(new Bit { Dust = true, X = BedOff - 30, Y = -2, VX = -30, VY = -16, Life = .35 });
        Bits.Add(new Bit { Dust = true, X = BedOff + 30, Y = -2, VX = 30, VY = -16, Life = .35 });
        BedSoft.Hit(2); Raise(.2);                            // 咚，床轻轻一颤
        foreach (var _ in Wait(.15)) yield return 0;
        Raise(.9); tLamp = 1;                                 // 再拿一盏台灯，放到床头，一放就亮
        while (Lamp < 1) yield return 0;
        LampOn = true; LampSoft.Hit(2);

        gazeX = gazeY = 0; Soft.Hit(3);                       // 微微一蹲，跳到床上
        foreach (var _ in Wait(.11)) yield return 0;
        tArmL = tArmR = .7; Soft.Hit(-3.5);
        foreach (var _ in Leap(BedOff, Mattress, 20, .36)) yield return 0;
        Soft.Hit(3.5); BedSoft.Hit(2.5);                      // 床垫软软地压下去一点
        tArmL = tArmR = 0; tTurn = 0;
        foreach (var _ in Wait(.22)) yield return 0;

        tEye = .28; lieRate = 0;           // 倒下去：越倒越快，噗地陷进床垫
        for (double t = 0; t < .28; t += dt) { Lie = tLie = Math.Min(.99, t * t / .0784); yield return 0; }
        Lie = tLie = 1; lieRate = 2.4;
        Soft.Hit(3.5); BedSoft.Hit(2.5);
        foreach (var _ in Wait(.25)) yield return 0;
        tCover = 1;
        while (Cover < 1) yield return 0;
        Soft.Hit(1.5);                                        // 被子盖上来，轻轻鼓一下
        foreach (var _ in Wait(.35)) yield return 0;
        LampOn = false; LampSoft.Hit(1.2);
        for (double t = 0, next = .8; t < secs; t += dt)
        {
            if (t >= next)
            {
                next = t + 1.2;
                Bits.Add(new Bit { Z = true, X = BedSide * 24 - 2, Y = -42 - Mattress, VX = 3.5, VY = -10, Life = 3.5 });
            }
            yield return 0;
        }
        Bits.RemoveAll(b => b.Z);
        LampOn = true; tEye = 1;                              // 开灯，掀被子，起来，跳回床边
        foreach (var _ in Wait(.4)) yield return 0;
        tCover = 0;
        foreach (var _ in Wait(.35)) yield return 0;
        tLie = 0; lieRate = 3.4;
        while (Lie > 0) yield return 0;
        Soft.Hit(3); BedSoft.Hit(2);
        foreach (var _ in Wait(.11)) yield return 0;
        tArmL = tArmR = .7; Soft.Hit(-3.5);
        foreach (var _ in Leap(-BedSide * BedAway, 0, 18, .34)) yield return 0;
        tArmL = tArmR = 0; Soft.Hit(3);
        LampOn = false; tTurn = gazeX = BedSide; Raise(.9);   // 伸手把台灯和床先后收回去
        tLamp = 0;
        foreach (var _ in Wait(.18)) yield return 0;
        tBed = 0;
        while (Bed > 0 || Lamp > 0) yield return 0;
        Raise(0); gazeX = gazeY = 0; tTurn = 0;
        foreach (var _ in Wait(.25)) yield return 0;
    }

    // 要在身边摆东西：选一边有 ahead 那么宽的地方（记在 BedSide），不够就挪一挪
    IEnumerable<int> Room(double ahead)
    {
        if (BedR - BedL < ahead + HalfW) foreach (var _ in Descend()) yield return 0;           // 这块太窄，下去睡
        bool l = X - ahead >= BedL && X + HalfW <= BedR, r = X + ahead <= BedR && X - HalfW >= BedL;
        if (!l && !r)                                         // 地方不够：往里挪一点
        {
            r = X - BedL < BedR - X; l = !r;
            foreach (var _ in WalkTo(r ? Math.Min(X, BedR - ahead) : Math.Max(X, BedL + ahead), WalkSpeed * 1.6)) yield return 0;
        }
        BedSide = l && r ? rnd.Next(2) * 2 - 1 : l ? -1 : 1;
    }

    // 敲着小键盘写代码，头顶浮着终端窗口，写写停停想一想。一运行，进度条慢慢走：
    // 打勾就蹦两下、飘点彩带；打叉就连窗口带键盘赶紧收走，望着别处吹口哨
    IEnumerable<int> Code()
    {
        codeIn = 300 + rnd.NextDouble() * 400;
        var z = ZoneAt(X, Y);                                 // 头顶要放得下终端窗口：太靠屏幕顶就先下来，太靠边就挪进来
        if (On != null && z != null && Y - z.Top < 90) foreach (var _ in Descend()) yield return 0;
        double room = Math.Max(BedL + HalfW, Math.Min(BedR - HalfW, Math.Max(Left + 38, Math.Min(Right - 38, X))));
        if (Math.Abs(room - X) > 1) foreach (var _ in WalkTo(room, WalkSpeed * 1.6)) yield return 0;
        int s = BedSide = rnd.Next(2) * 2 - 1;
        tTurn = gazeX = s; Raise(.9);                         // 手往旁边一伸，拿出来放在面前
        foreach (var _ in Wait(.15)) yield return 0;
        tLap = 1;
        while (Lap < 1) yield return 0;
        Puff();
        tTurn = 0; gazeX = 0; gazeY = 1; tSink = 5; Hands(-.1);      // 蹲下，头顶弹出终端窗口
        foreach (var _ in Wait(.25)) yield return 0;
        Hands(.25);
        for (double t = 0; t < .2; t += dt) { LapOpen = Smooth(t / .2); yield return 0; }
        LapOpen = 1; Hands(0);
        foreach (var _ in Wait(.3)) yield return 0;

        int how = rnd.Next(3);
        foreach (var _ in Type(1.8 + rnd.NextDouble() * 1.2, .1)) yield return 0;
        foreach (var _ in Ponder(s, how, false)) yield return 0;                           // 停下来想一想
        if (rnd.Next(5) < 2) foreach (var _ in Erase()) yield return 0;                    // 不对，删掉重来
        foreach (var _ in Type(1.2 + rnd.NextDouble(), .08)) yield return 0;
        foreach (var _ in Ponder(s, (how + 1 + rnd.Next(2)) % 3, true)) yield return 0;
        foreach (var _ in Type(1.6 + rnd.NextDouble(), .06)) yield return 0;               // 有了！敲得飞快

        LapShow = 1; LapText = 0;                             // 一个字一个字敲下 build
        for (int i = 0; i < 5; i++)
        {
            bool left = i % 2 == 0;
            ArmL = tArmL = left ? -.3 : .1; ArmR = tArmR = left ? .1 : -.3; LapText++;
            foreach (var _ in Wait(.11)) yield return 0;
        }
        Hands(0); Raise(.7);                                  // 得意地重重一按：运行
        foreach (var _ in Wait(.22)) yield return 0;
        Hands(-.3); LapText = 6; LapTime = 0; Nod = 2;
        foreach (var _ in Wait(.12)) yield return 0;
        Nod = 0; Hands(0); tEye = 1.1; gazeY = -1; hatTip = 2.6;     // 抬头眼巴巴等结果
        foreach (var _ in Wait(.3)) yield return 0;
        bool good = rnd.Next(100) < 45;
        foreach (var _ in Load(good ? 1 : .6 + rnd.NextDouble() * .35)) yield return 0;
        if (good)
        {
            foreach (var _ in Passed(s)) yield return 0;
            yield break;
        }
        LapShow = 2; LapTime = 0;
        foreach (var _ in Wait(.35)) yield return 0;          // 愣一下才反应过来
        tEye = 1.3; tSink = 0; Hands(.8); Drops = -s;
        foreach (var _ in Wait(.7)) yield return 0;

        // 赶紧收回来：伸手一把抓走窗口，再抓走键盘
        hatTip = 0; tTurn = gazeX = s; gazeY = -1; Hands(.2); Raise(1);
        foreach (var _ in Wait(.06)) yield return 0;
        for (double t = 0; t < .24; t += dt) { Stow = t / .24; yield return 0; }
        Stow = LapOpen = 0; LapShow = 0;
        gazeY = 1; Raise(.3);
        foreach (var _ in Wait(.08)) yield return 0;
        Raise(.9); tLap = 0;
        while (Lap > 0) yield return 0;
        foreach (var _ in Wait(.12)) yield return 0;

        Drops = 0; tEye = 1; Hands(0);                        // 望向远处吹口哨，一只脚原地打拍子，身子跟着晃
        tTurn = gazeX = -s; gazeY = -1; hatTip = 2.6; tSink = 0;
        foreach (var _ in Wait(.25)) yield return 0;
        Toe = -s;
        int blown = 0;
        for (double t = 0; t < 2.64; t += dt)                 // 一拍 .44 秒：脚原地抬起来，啪嗒落地
        {
            double k = t % .44;
            ToeUp = k < .05 ? 1 : k < .17 ? 2 : k < .2 ? 1 : 0;
            tTilt = t % .88 < .44 ? 0 : -s;
            if (t >= blown * .62) Bits.Add(new Bit { Note = true, Kind = blown++ % 2, X = -s * (Phones > 0 ? 34 : 29), Y = -32, VX = -s * 5, VY = -13, Life = 1.3 });
            yield return 0;
        }
        Toe = ToeUp = 0; tTilt = 0;
        hatTip = 0; tSink = 0; gazeX = gazeY = 0; tTurn = 0;
        foreach (var _ in Wait(.3)) yield return 0;
    }

    // 想一想，头边冒个泡泡：0 托着腮东看西看，1 挠头，2 闭上眼睛点着头想。idea：想到了，泡泡里亮起灯泡
    IEnumerable<int> Ponder(int s, int how, bool idea)
    {
        Hands(0); gazeY = -1;
        ThoughtSide = X - s * 80 > Left && X - s * 80 < Right ? -s : s;      // 放在不抬手的那边，屏幕边上放不下就换一边
        Thought = 0;
        if (how == 0)
        {
            gazeX = s; hatTip = 2.6; tTilt = -s;
            for (double t = 0; t < 1.7; t += dt)
            {
                gazeX = t < .8 ? s : -s;
                Raise(t % .44 < .22 ? .5 : .36);              // 手指一下一下点着
                yield return 0;
            }
        }
        else if (how == 1)
        {
            gazeX = -s; hatTip = 2.6; tTilt = s; tEye = .28;
            for (double t = 0; t < 1.4; t += dt)
            {
                if (t > .6) tEye = 1;
                Raise(t < .95 ? (t % .24 < .12 ? 1.05 : .8) : .3);
                yield return 0;
            }
        }
        else
        {
            gazeY = 1; tEye = .28;
            for (double t = 0; t < 1.5; t += dt) { Nod = t % .5 < .25 ? 0 : 2; yield return 0; }
            Nod = 0; tEye = 1; gazeY = -1;
            foreach (var _ in Wait(.3)) yield return 0;
        }
        if (idea)
        {
            Idea = 0; tEye = 1.3; tTilt = 0; gazeX = ThoughtSide * .8; gazeY = -1; hatTip = 4; Raise(1);
            foreach (var _ in Wait(.2)) yield return 0;
            hatTip = 2.6; Happy = true;
            foreach (var _ in Wait(.9)) yield return 0;
            Happy = false;
        }
        Thought = Idea = -1;
        Hands(0); tEye = 1; hatTip = 0; tTilt = 0; gazeX = 0; gazeY = 1;
        foreach (var _ in Wait(.12)) yield return 0;
    }

    // 按住退格删掉一段
    IEnumerable<int> Erase()
    {
        Raise(-.3); gazeY = -1;
        double stop = Math.Max(0, LapText - 16);
        foreach (var _ in Wait(.15)) yield return 0;
        for (; LapText > stop; LapText -= dt * 24) yield return 0;
        LapText = stop; Raise(0); gazeY = 1;
        foreach (var _ in Wait(.2)) yield return 0;
    }

    // 进度条：一段快一段慢，中间还会卡住。眼睛跟着它走
    IEnumerable<int> Load(double end)
    {
        LapShow = 3; LapBar = 0; LapTime = 0;
        double[] at = { 0, .35 + rnd.NextDouble() * .15, .72, .9, 1 }, secs = { .55, .5, .7, .2 }, rest = { .3, .15, .45, .25 };
        for (int i = 0; i < 4 && LapBar < end; i++)
        {
            for (double t = 0; t < secs[i] && LapBar < end; t += dt) { LapBar = Math.Min(end, at[i] + (at[i + 1] - at[i]) * t / secs[i]); gazeX = LapBar * 1.8 - .9; yield return 0; }
            LapBar = Math.Min(end, at[i + 1]);
            if (LapBar >= end && end < 1) break;              // 卡在这儿不动了
            foreach (var _ in Wait(rest[i])) yield return 0;
        }
        if (end < 1) foreach (var _ in Wait(.6)) yield return 0;
        gazeX = 0;
    }

    // 打勾了：蹦两下，窗口两边飘下一点彩带，然后不慌不忙收起来
    IEnumerable<int> Passed(int s)
    {
        LapShow = 4; LapTime = 0; tEye = 1.3;
        foreach (var _ in Wait(.25)) yield return 0;
        double top = Hat >= 0 ? -62 : Phones > 0 ? -50 : -44;
        for (int i = 0; i < 18; i++)
        {
            int d = i % 2 * 2 - 1;
            Bits.Add(new Bit { Ribbon = true, Kind = i % 5, X = d * (30 + rnd.Next(6)), Y = top - rnd.Next(10), VX = d * (rnd.NextDouble() * 75 - 45), VY = -55 - rnd.NextDouble() * 45, G = 170, Life = 4 });
        }
        reeling = Happy = true; tEye = 1; gazeY = 0; hatTip = 0; tSink = 0; Hands(.9);
        for (double t = 0; t < 1.9; t += dt) { Cheer(t, true); yield return 0; }
        Hop = 0; tSink = 0; Hands(.2); reeling = false;
        foreach (var _ in Wait(.9)) yield return 0;           // 看着彩带落完
        Happy = false; Hands(0); gazeY = -1;
        for (double t = 0; t < .2; t += dt) { LapOpen = 1 - Smooth(t / .2); yield return 0; }
        LapOpen = 0; LapShow = 0;
        tTurn = gazeX = s; gazeY = 1; Raise(.9); tLap = 0;
        while (Lap > 0) yield return 0;
        Raise(0); gazeX = gazeY = 0; tTurn = 0;
        foreach (var _ in Wait(.5)) yield return 0;
        while (Bits.Exists(b => b.Ribbon)) yield return 0;    // 等彩带落完再走，不然会跟着一起挪
    }

    void Hands(double arm) { tArmL = tArmR = arm; }

    // ---------- 看书 ----------
    const double Seat = 8;                          // 坐在椅子上抬高多少

    // 冒出来的气泡。两本书随机拿一本：数学书从 1+1 学起，编程书从一只虫子学起，中间随便抽几样，
    // 学晕了，又想通了，结果想通的是 1+1=2，或者重启一下就好
    public const int OneOne = 0, Two = 1, Bug = 21, Restart = 22, Symbols = 36, Muddle = 100, Ask = 101, Aha = 102, Bulb = 103;
    public bool Coding;                             // 拿的是编程书
    readonly List<int>[] unread = { new List<int>(), new List<int>() };                   // 两本书各自还没抽到的，抽完再从头来
    List<int> Lesson()
    {
        var all = new List<int> { Coding ? Bug : OneOne };
        int b = Coding ? 1 : 0;
        while (all.Count < 7)
        {
            if (unread[b].Count == 0) for (int i = Coding ? Bug + 2 : 2; i < (Coding ? Symbols : Bug); i++) if (!all.Contains(i)) unread[b].Insert(rnd.Next(unread[b].Count + 1), i);
            all.Add(unread[b][0]); unread[b].RemoveAt(0);
        }
        foreach (int k in new[] { Muddle, Ask, Aha, Bulb, Coding ? Restart : Two }) all.Add(k);
        return all;
    }
    void Learn(int side, int kind, double life) { Bits.Add(new Bit { Bubble = true, Kind = kind, X = side * 52, Y = -58, VX = side, VY = -4.5, Life = life }); }

    IEnumerable<int> HopTo(double from, double to, double high, double secs, double mid)
    {
        bool done = false;
        for (double t = 0; t < secs; t += dt)
        {
            double k = t / secs;
            Hop = from + (to - from) * k + Math.Sin(Math.PI * k) * high;
            if (!done && k > mid) { done = true; Chair = !Chair; Poof = 0; }          // 人在半空的时候椅子出现或者收走
            yield return 0;
        }
        Hop = to;
    }

    IEnumerable<int> LensTo(double x, double y, double secs, bool hand)
    {
        double fx = LensX, fy = LensY;
        for (double t = 0; ; t += dt)
        {
            double k = Smooth(Math.Min(1, t / secs));
            LensX = fx + (x - fx) * k; LensY = fy + (y - fy) * k;
            if (hand) { PawX = 14 + LensX * 2; PawY = Math.Min(-18, -24 + LensY * 2); }
            if (k >= 1) break;
            yield return 0;
        }
    }

    // 在口袋里摸来摸去，掏出单片眼镜。第一次没夹住，滑下来挂在链子上晃，再戴一次
    IEnumerable<int> LensUp()
    {
        Paw = Pocket = true; PawX = 16; PawY = -18; tEye = 1;
        for (double t = 0; t < 1.5; t += dt)
        {
            double k = Math.Min(1, t / .15);
            PawX = 16 - 7 * k + (t > .2 ? (int)(t / .13) % 2 * 2 : 0); PawY = -20 + 2 * k - (t > .2 ? (int)(t / .26) % 2 * 2 : 0);
            gazeX = t < .55 ? 1 : t < 1.05 ? -1 : 1; gazeY = t < 1.05 ? -1 : 1;           // 咦，放哪儿了
            yield return 0;
        }
        tEye = 1.2; hatTip = 4.4;                             // 找到了
        Lens = 1; LensX = 1; LensY = 9;
        foreach (var _ in LensTo(1, 3, .22, true)) yield return 0;
        Pocket = false;
        foreach (var _ in LensTo(9, 2, .2, true)) yield return 0;
        Glint = 0; gazeX = 1; gazeY = 0;
        foreach (var _ in Wait(.55)) yield return 0;
        tEye = 1; gazeX = 0;
        foreach (var _ in LensTo(0, 0, .28, true)) yield return 0;
        LensOn = true; Nod = 2;
        foreach (var _ in Wait(.12)) yield return 0;
        Nod = 0; Paw = false;
        foreach (var _ in Wait(.5)) yield return 0;

        LensOn = false; tEye = 1.3;                           // 掉了
        double y = 0;
        for (double t = 0; y < 9; t += dt) { y = 160 * t * t; LensY = Math.Min(9, y); LensX = y / 9 * 4; yield return 0; }
        for (double t = 0; t < 1.15; t += dt)
        {
            LensX = 4 + Math.Sin(t * 9) * 3 * (1 - t / 1.3); LensY = 9 - Math.Abs(Math.Sin(t * 9)) * (1 - t / 1.3);
            if (t > .2) { tEye = 1; gazeX = .8; gazeY = 1; }
            yield return 0;
        }
        Paw = true;
        foreach (var _ in LensTo(0, 0, .3, true)) yield return 0;
        LensOn = true; Nod = 2; gazeX = gazeY = 0;            // 使劲按一按
        foreach (var _ in Wait(.12)) yield return 0;
        Nod = 0;
        foreach (var _ in Wait(.12)) yield return 0;
        Nod = 2;
        foreach (var _ in Wait(.12)) yield return 0;
        Nod = 0; Paw = false; Glint = 0;
        foreach (var _ in Wait(.55)) yield return 0;
    }

    // 坐进扶手椅，戴上单片眼镜，看一分钟左右的书，身边不断冒出学到的东西
    IEnumerable<int> Reading()
    {
        readIn = 900 + rnd.NextDouble() * 900;
        foreach (var _ in Room(36)) yield return 0;
        tSink = 5;
        foreach (var _ in Wait(.16)) yield return 0;
        tSink = Sink = 0; Hands(.8); gazeY = 1;
        foreach (var _ in HopTo(0, Seat, 26, .52, .3)) yield return 0;                    // 跳起来，落进椅子里
        Happy = true; gazeY = 0;                              // 垫子很软：陷下去，再慢慢弹回来
        double v = -118, off = 0;
        for (double t = 0; t < 1.15; t += dt)
        {
            v += (-230 * off - 13 * v) * dt; off += v * dt;
            Hop = Seat + off; Dent = Math.Max(0, -off);
            if (t > .12) Hands(.35); if (t > .4) Hands(0);
            yield return 0;
        }
        Hop = Seat; Dent = 0; Happy = false;
        foreach (var _ in Wait(.2)) yield return 0;

        foreach (var _ in LensUp()) yield return 0;
        int side = rnd.Next(2) * 2 - 1;
        Coding = Subject < 0 ? rnd.Next(2) == 0 : Subject == 1;
        bool upside = Study > 0 || rnd.Next(2) == 0;
        gazeY = 1; Holding = true; BookBack = upside;
        for (double t = 0; t < .3; t += dt) { Book = Math.Max(.01, Smooth(t / .3)); yield return 0; }
        Book = 1;
        if (upside)                                           // 看了一会儿，越看越不对：拿反了
        {
            for (double t = 0; t < 1.7; t += dt) { gazeX = -1 + 2 * Math.Min(1, t % .8 / .7); yield return 0; }
            Learn(side, Ask, 2); gazeX = side; gazeY = -1;
            foreach (var _ in Wait(1)) yield return 0;
            gazeX = 0; gazeY = 1; tEye = .28;
            foreach (var _ in Wait(.45)) yield return 0;
            tEye = 1.3; Drops = -side;
            foreach (var _ in Wait(.4)) yield return 0;
            for (double t = 0; t < .34; t += dt) { Turning = t / .34; BookBack = Turning < .5; yield return 0; }
            Turning = 0; BookBack = false; tEye = 1;
            gazeX = 1; gazeY = -1;                            // 没人看见吧
            foreach (var _ in Wait(.45)) yield return 0;
            gazeX = -1;
            foreach (var _ in Wait(.45)) yield return 0;
            Drops = 0;
        }
        foreach (var _ in Wait(.3)) yield return 0;

        double gap = Study > 0 ? Study : 4.2 + rnd.NextDouble() * .7, page = 0, line = 0, all = 0;
        var lesson = Lesson();
        foreach (int kind in lesson)
        {
            Learn(side, kind, Math.Min(3.4, gap - .35));
            if (kind == Muddle) { PageT = 0; page = 0; }
            if (kind == Bulb) Glint = 0;
            double react = kind == Muddle ? 1.9 : kind == Two || kind == Restart ? gap : kind >= Muddle ? 1.6 : 0;
            for (double t = 0; t < gap; t += dt)
            {
                line += dt; page += dt; all += dt;
                tEye = 1; Happy = false; Drops = 0; Toe = ToeUp = 0; Nod = 0;
                if (t < react)
                {
                    line = 0;
                    if (kind == Muddle) { tEye = .28; gazeX = (int)(t / .22) % 2 * 2 - 1; gazeY = 1; Drops = side; }
                    else if (kind == Ask) { gazeX = side; gazeY = -1; }
                    else if (kind == Aha) { tEye = 1.3; gazeX = 0; gazeY = t < .3 ? 0 : 1; Nod = t < .1 ? 2 : 0; }
                    else if (kind == Bulb) { gazeX = gazeY = 0; Happy = t > .4; tEye = t > .4 ? 1 : 1.3; }
                    else { gazeX = gazeY = 0; Happy = true; Nod = t > .5 && t < 1.4 && t % .3 < .15 ? 2 : 0; }          // 原来如此
                }
                else
                {
                    gazeX = -1 + 2 * Math.Min(1, line / 1.5); gazeY = 1;                  // 一行一行地看
                    if (line > 1.62) line = 0;
                    if ((kind == lesson[0] || kind == lesson[1]) && t > .5 && t < 1.1) Nod = t % .3 < .15 ? 2 : 0;             // 这个我会
                    if (all % 9 > 7) { Toe = (int)(all / .5) % 2 * 2 - 1; ToeUp = 1; }    // 悬着的脚偶尔晃一晃
                    if (PageT < 0 && page > 4) { page = -rnd.NextDouble() * 2; PageT = 0; line = 0; }
                }
                if (PageT >= 0) PageT += dt / .42;
                if (PageT >= 1) PageT = -1;
                yield return 0;
            }
        }
        Nod = 0; PageT = -1; Toe = ToeUp = 0; Happy = false; tEye = 1; Drops = 0;

        foreach (var _ in Wait(.2)) yield return 0;                                       // 合上书，抬起头，镜片一闪
        for (double t = 0; t < .22; t += dt) { Book = 1 - Smooth(t / .22); yield return 0; }
        Book = 0; Holding = false; gazeX = gazeY = 0; tEye = 1.1; Glint = 0;
        foreach (var _ in Wait(.8)) yield return 0;
        Happy = true;
        for (int i = 0; i < 4; i++) { Nod = i % 2 == 0 ? 2 : 0; foreach (var _ in Wait(.16)) yield return 0; }
        foreach (var _ in Wait(.5)) yield return 0;
        Happy = false; tEye = 1; Paw = true; LensOn = false;  // 眼镜塞回口袋
        foreach (var _ in LensTo(1, 3, .25, true)) yield return 0;
        Pocket = true; gazeY = 1;
        foreach (var _ in LensTo(1, 9, .18, true)) yield return 0;
        Lens = 0;
        foreach (var _ in Wait(.15)) yield return 0;
        Paw = Pocket = false; hatTip = 0; gazeY = 0; Hands(0);
        foreach (var _ in Wait(.25)) yield return 0;
        for (double t = 0; t < .16; t += dt) { Dent = 4 * Math.Sin(Math.PI * t / .16); Hop = Seat - Dent; yield return 0; }      // 往下一压，借力蹦出来
        Dent = 0; Hop = Seat; Hands(.8);
        foreach (var _ in HopTo(Seat, 0, 22, .46, .4)) yield return 0;                    // 跳下来，椅子收走
        Hands(0); Sink = 5; Puff();
        foreach (var _ in Wait(.6)) yield return 0;
    }

    // ---------- 烤棉花糖 ----------
    public int Burn = -1;                           // 0 一定烤好，1 一定烤焦，-1 看运气

    // 火星和烟，不管在演哪一段都照样冒
    void Embers()
    {
        FireT += dt; emberIn -= dt; readIn -= dt;
        if (Poof >= 0) Poof += dt;
        if (Poof > .5) Poof = -1;
        if (Glint >= 0) Glint += dt;
        if (Glint > .5) Glint = -1;
        if (Fire > .7 && emberIn < 0)
        {
            emberIn = .35 + rnd.NextDouble() * .5;
            Bits.Add(new Bit { Ember = true, X = BedSide * FireX + (rnd.NextDouble() - .5) * 12, Y = -24, VX = (rnd.NextDouble() - .5) * 12, VY = -26 - rnd.NextDouble() * 14, Life = .7 + rnd.NextDouble() * .4 });
        }
        if (Out >= 0) Out += dt;
        if (Broke >= 0) Broke += dt;
        if (Broke > 2) Broke = -1;
    }

    void Smoke(double x, double y, int kind) { Bits.Add(new Bit { Smoke = true, Kind = kind, X = x, Y = y, VX = (rnd.NextDouble() - .5) * 10, VY = -22 - rnd.NextDouble() * 8, Life = 1 + rnd.NextDouble() * .4 }); }

    void Blow(int s, double y, double up = 0) { for (int i = 0; i < 3; i++) Bits.Add(new Bit { Dust = true, X = s * (18 + i * 3), Y = y + (i - 1) * 4, VX = s * (52 + i * 14), VY = (i - 1) * 7 - up, Life = .3 }); }

    IEnumerable<int> Tip(double x, double y, double secs)
    {
        double fx = TipX, fy = TipY;
        for (double t = 0; t < secs; t += dt) { double k = Smooth(t / secs); TipX = fx + (x - fx) * k; TipY = fy + (y - fy) * k; yield return 0; }
        TipX = x; TipY = y;
    }

    // 东西掉进火里，溅起一圈火星
    void Burst(int s, int n)
    {
        for (int i = 0; i < n; i++)
        {
            double d = i - (n - 1) / 2.0;
            Bits.Add(new Bit { Ember = true, X = s * FireX + d * 4, Y = -22, VX = d * 14, VY = -46 - rnd.NextDouble() * 24, G = 60, Life = .55 + rnd.NextDouble() * .3 });
        }
    }

    // 从树枝上拿下来：收到手边，树枝往外一抽，顺手甩进火里，棉花糖留在手上
    IEnumerable<int> OffStick(int s)
    {
        Raise(.1); gazeY = .5;
        foreach (var _ in Tip(32, -18, .3)) yield return 0;
        AtMouth = true; Stick = 0; Twig = 22; TwigTurn = 8; TwigY = -18;
        for (double t = 0; t < .26; t += dt) { double k = t / .26; TwigX = 20 + 14 * k * k; yield return 0; }      // 先慢慢抽，再一下子出来
        Raise(.3); gazeY = 0;
        for (double t = 0; t < .36; t += dt)
        {
            double k = t / .36;
            if (k > .4) Raise(.1);
            TipY = -18 - Math.Sin(Math.PI * Math.Min(1, k * 1.6)) * 4;
            TwigX = 34 + (FireX - 44) * k; TwigY = -18 - Math.Sin(Math.PI * k) * 20 + 6 * k; TwigTurn = 8 - 60 * k;
            yield return 0;
        }
        Twig = 0; TipY = -18; Burst(s, 5);
        foreach (var _ in Wait(.35)) yield return 0;
    }

    // 送到嘴边咬一口，放下来嚼
    IEnumerable<int> Bite(int chews)
    {
        foreach (var _ in Tip(18, -15, .2)) yield return 0;
        Bites--; Nod = 2;
        foreach (var _ in Wait(.1)) yield return 0;
        Nod = 0;
        if (Bites == 0) yield break;
        foreach (var _ in Tip(Bites == 2 ? 30 : 26, -18, .24)) yield return 0;       // 越吃越小，一直贴着手
        foreach (var _ in Wait(.06)) yield return 0;
        foreach (var _ in Chew(chews)) yield return 0;
    }

    void Love(int side) { Bits.Add(new Bit { X = side * 17, Y = Hat < 0 ? -34 : -52, VX = side * 4, VY = -14, Life = 1.4 }); }

    IEnumerable<int> Chew(int n)
    {
        for (int i = 0; i < n; i++) { Nod = i % 2 == 0 ? 2 : 0; foreach (var _ in Wait(.13)) yield return 0; }
        Nod = 0;
    }

    // 点一堆火，坐下来烤一串棉花糖。盯着烤就是金黄的，一走神就着了
    IEnumerable<int> Roasting()
    {
        roastIn = 700 + rnd.NextDouble() * 600;
        foreach (var _ in Room(FireX + 34)) yield return 0;
        int s = BedSide;
        double other = X - s * FireX;                         // 别把火生在雪人脚下
        if (Scene != null && Math.Abs(X + s * FireX - Scene.X - SnowScene.ManX) < 50 && other - 34 > BedL && other + 34 < BedR) s = BedSide = -s;
        bool burn = Burn < 0 ? rnd.Next(100) < 35 : Burn == 1;
        tTurn = gazeX = s; gazeY = 1; Raise(.7);
        foreach (var _ in Wait(.2)) yield return 0;
        Raise(.2);
        for (double t = 0; t < .3; t += dt) { Logs = Math.Max(.01, t / .3); yield return 0; }      // 木头丢过去
        Logs = 1;
        foreach (int d in new[] { -1, 1 }) Bits.Add(new Bit { Dust = true, X = s * FireX + d * 16, Y = -2, VX = d * 26, VY = -14, Life = .3 });
        foreach (var _ in Wait(.3)) yield return 0;
        tSink = 5; Raise(0);                                  // 坐下，吹两口气，火苗就起来了
        foreach (var _ in Wait(.25)) yield return 0;
        for (int i = 0; i < 2; i++)
        {
            tEye = .28; Nod = 2; Blow(s, -14);
            foreach (var _ in Wait(.2)) yield return 0;
            Nod = 0; tEye = 1;
            double from = Fire, to = i == 0 ? .3 : 1;
            for (double t = 0; t < .35; t += dt) { Fire = from + (to - from) * t / .35; yield return 0; }
            Fire = to;
        }
        foreach (var _ in Wait(.25)) yield return 0;

        Bites = 3; Roast = 0; Stick = 1; TipX = 24; TipY = -22; Raise(.25);       // 拿出来，伸到火上
        foreach (var _ in Tip(FireX - 2, -34, .4)) yield return 0;
        gazeY = 0;
        if (!burn)
        {
            for (double t = 0; t < 5.6; t += dt)
            {
                Roast = Math.Min(2.35, t * .42);
                bool turn = t > 2.7 && t < 2.98;              // 烤一会儿翻个面
                if (t > 2.84) Flip = true;
                TipY = turn ? -38 : -34 + (t % 1.6 < .8 ? 0 : 2);
                Raise(turn ? .45 : .25);
                hatTip = 0;
                yield return 0;
            }
            tEye = 1.1;                                       // 好了
            foreach (var _ in Tip(38, -30, .3)) yield return 0;
            gazeY = .5;
            for (int i = 0; i < 2; i++)                       // 烫，吹一吹
            {
                tEye = .28; Nod = 2; Blow(s, -20, 26);
                foreach (var _ in Wait(.22)) yield return 0;
                Nod = 0; tEye = 1;
                foreach (var _ in Wait(.24)) yield return 0;
            }
            foreach (var _ in OffStick(s)) yield return 0;
            Happy = true; gazeX = gazeY = 0; tTurn = s * .5;
            foreach (var _ in Bite(4)) yield return 0;
            foreach (var _ in Bite(4)) yield return 0;
            foreach (var _ in Bite(0)) yield return 0;
            AtMouth = false; Raise(0); tTurn = 0;
            foreach (var _ in Chew(6)) yield return 0;
            tSink = 6;                                        // 咽下去，回味一会儿，才开心得冒爱心
            foreach (var _ in Wait(.7)) yield return 0;
            tSink = 2; Hands(.35); Love(-1);
            foreach (var _ in Wait(.4)) yield return 0;
            Love(1); tSink = 0; Hands(.7);
            foreach (var _ in Wait(.3)) yield return 0;
            for (double t = 0; t < .95; t += dt) { Cheer(t, true); yield return 0; }
            Hop = 0; Hands(.3); tSink = 2;
            foreach (var _ in Wait(.25)) yield return 0;
            Hands(0); tSink = 4;
            foreach (var _ in Wait(.45)) yield return 0;
            Happy = false;
        }
        else
        {
            for (double t = 0; t < 1.9; t += dt) { Roast = t * .5; TipY = -34 + (t % 1.6 < .8 ? 0 : 2); yield return 0; }
            tTurn = gazeX = -s; gazeY = -1; hatTip = 2.6;     // 走神了，望着别处吹口哨
            int blown = 0; double smoke = 0;
            TipY = -32;
            for (double t = 0; t < 3; t += dt)
            {
                Roast = Math.Min(4.7, .95 + t * 1.5);
                if (t >= .3 + blown * .62 && blown < 4)
                {
                    Bits.Add(new Bit { Note = true, Kind = blown % 2, X = -s * (Phones > 0 ? 34 : 29), Y = -28, VX = -s * 5, VY = -13, Life = 1.3 });
                    blown++;
                }
                if (t > 1.9) Ablaze = true;
                smoke -= dt;
                if (t > 1.3 && smoke < 0) { smoke = .22; Smoke(s * TipX, TipY - (Ablaze ? 18 : 8), t > 2.2 ? 0 : 1); }
                yield return 0;
            }
            hatTip = 0; tTurn = gazeX = s; gazeY = 0; tEye = 1.3; tSink = 0; Drops = -s; Raise(.6);      // 糟了
            foreach (var _ in Tip(42, -40, .16)) yield return 0;
            foreach (var _ in Wait(.3)) yield return 0;
            for (int i = 0; i < 3; i++)                       // 使劲吹
            {
                tEye = .28; Nod = 2; Blow(s, -26, 34);
                foreach (var _ in Wait(.14)) yield return 0;
                Nod = 0; tEye = 1.2;
                if (i == 2) { Ablaze = false; for (int n = 0; n < 3; n++) Smoke(s * TipX + (n - 1) * 5, TipY - 8 - n * 3, n % 2); }
                foreach (var _ in Wait(.16)) yield return 0;
            }
            Drops = 0; tEye = 1; tSink = 5; Raise(.1);
            foreach (var _ in Tip(32, -24, .35)) yield return 0;
            gazeY = .5;
            smoke = .2;
            tEye = 1.1;
            for (double t = 0; t < .8; t += dt)               // 盯着这块黑炭
            {
                smoke -= dt;
                if (smoke < 0) { smoke = .45; Smoke(s * TipX, TipY - 8, 1); }
                yield return 0;
            }
            Broke = 0; tTurn = gazeX = 0; gazeY = -1;         // 心碎了
            foreach (var _ in Wait(.72)) yield return 0;
            gazeY = 1; tEye = .28; tSink = 6; Nod = 2;
            foreach (var _ in Wait(1.15)) yield return 0;
            Nod = 0; tEye = 1; tSink = 3; tTurn = gazeX = s; gazeY = 0;
            foreach (var _ in Wait(.2)) yield return 0;
            Raise(.9);                                        // 举起来，连树枝一起丢进火里
            foreach (var _ in Tip(26, -44, .22)) yield return 0;
            foreach (var _ in Wait(.1)) yield return 0;
            Stick = 0; Twig = 14; Raise(.1); tSink = 5;
            for (double t = 0; t < .42; t += dt)
            {
                double k = t / .42;
                TwigTurn = 60 - 130 * k; TwigX = 18 + (FireX - 22) * k; TwigY = -32 - Math.Sin(Math.PI * k) * 18 + 10 * k;
                yield return 0;
            }
            Twig = 0; Bites = 0; Burst(s, 7);
            for (int i = 0; i < 3; i++) Smoke(s * FireX + (i - 1) * 6, -30 - i * 4, i % 2);
            foreach (var _ in Wait(.7)) yield return 0;
            tEye = .28; Nod = 2;                              // 叹口气
            foreach (var _ in Wait(.55)) yield return 0;
            Nod = 0; tEye = 1;
            foreach (var _ in Wait(.25)) yield return 0;
        }

        tTurn = gazeX = s; gazeY = 1; Raise(.3); tSink = 4;   // 吹灭，收走
        foreach (var _ in Wait(.2)) yield return 0;
        tEye = .28; Nod = 2; Blow(s, -14);
        for (double t = 0; t < .3; t += dt) { Fire = 1 - t / .3; yield return 0; }
        Fire = 0; Nod = 0; tEye = 1;
        Smoke(s * FireX, -10, 1); Smoke(s * FireX + 4, -14, 1);
        foreach (var _ in Wait(.5)) yield return 0;
        Raise(.7); Out = 0;
        foreach (var _ in Wait(.09)) yield return 0;
        Logs = 0;
        foreach (var _ in Wait(.4)) yield return 0;
        Out = -1; Raise(0); tSink = 0; gazeX = gazeY = 0; tTurn = 0;
        foreach (var _ in Wait(.4)) yield return 0;
    }

    // ---------- 钓鱼 ----------
    // 甩竿，等鱼上钩，拉上来举给你看，再收起来
    IEnumerable<int> GoFishing()
    {
        fishIn = 600 + rnd.NextDouble() * 500;
        foreach (var _ in Room(PoolX + 34)) yield return 0;
        int s = BedSide;
        double other = X - s * PoolX;                         // 别把水面开在雪人脚下
        if (Scene != null && Math.Abs(X + s * PoolX - Scene.X - SnowScene.ManX) < 50 && other - 34 > BedL && other + 34 < BedR) s = BedSide = -s;

        tTurn = gazeX = s; Raise(.7); RodAngle = 60; RodBend = 0;
        foreach (var _ in Wait(.15)) yield return 0;
        reeling = true;
        for (double t = 0; t < .25; t += dt) { Rod = Smooth(t / .25); yield return 0; }
        Rod = 1;

        for (int i = 2 + rnd.Next(2); i > 0; i--)
        {
            foreach (var _ in Cast(s)) yield return 0;
            var f = Wish != null ? Wish : Pick();
            Glow = rnd.NextDouble() < GlowChance;
            foreach (var _ in Nibble(s)) yield return 0;
            if (f.Heavy == 2 && rnd.Next(4) == 0) { foreach (var _ in Lost(s)) yield return 0; continue; }
            if (f.Odd > 0) foreach (var _ in LandOdd(s, f)) yield return 0;
            else foreach (var _ in Land(s, f)) yield return 0;
            foreach (var _ in Show(s, f)) yield return 0;
        }

        gazeY = 0; tEye = 1; reeling = true;                  // 收工
        Raise(.7);
        for (double t = 0; t < .25; t += dt) { Rod = 1 - Smooth(t / .25); Pool = Math.Min(Pool, Rod); yield return 0; }
        Rod = Pool = 0; reeling = false; Raise(0); gazeX = 0; tTurn = 0;
        foreach (var _ in Wait(.4)) yield return 0;
    }

    IEnumerable<int> Swing(double angle, double bend, double secs)
    {
        double a = RodAngle, b = RodBend;
        for (double t = 0; t < secs; t += dt)
        {
            double k = Smooth(t / secs);
            RodAngle = a + (angle - a) * k; RodBend = b + (bend - b) * k;
            yield return 0;
        }
        RodAngle = angle; RodBend = bend;
    }

    // 往后一扬，往前一甩，浮漂划一道弧落进水里
    IEnumerable<int> Cast(int s)
    {
        reeling = true; RodRest = false; Line = 0; tEye = 1; gazeX = s; gazeY = 0; tTurn = s;
        Raise(.9); tTilt = -s;
        foreach (var _ in Swing(118, 8, .3)) yield return 0;
        foreach (var _ in Wait(.12)) yield return 0;
        tTilt = s; Raise(.3);
        foreach (var _ in Swing(38, -22, .11)) yield return 0;
        double x0 = s * 62, y0 = -54;
        Line = 1; Sunk = false;
        for (double t = 0; t < .47; t += dt)                  // 先往上飞出去，再落下来
        {
            double k = t / .47;
            BobX = x0 + (s * PoolX - x0) * k; BobY = y0 * (1 - k * k) - Math.Sin(Math.PI * k) * 20;
            RodAngle = 38 + 6 * k; RodBend = -22 * (1 - k) + 10 * k;
            yield return 0;
        }
        BobX = s * PoolX; BobY = 0; tTilt = 0;
        Splash(s * PoolX, 4);
        for (double t = 0; t < .22; t += dt) { Pool = Math.Max(Pool, Smooth(t / .22)); yield return 0; }
        Pool = 1; reeling = false; Raise(.05);
    }

    void Splash(double x, int n)
    {
        Ring = 0;
        for (int i = 0; i < n; i++)
            Bits.Add(new Bit { Dust = true, White = i % 3 == 0, X = x + (rnd.NextDouble() - .5) * 14, Y = -4, VX = (rnd.NextDouble() - .5) * 60, VY = -40 - rnd.NextDouble() * 45, G = 260, Life = .8 });
    }

    // 有长有短：多半在 low 和 mid 之间，有时拖得很久，最久到 high
    double Vary(double low, double mid, double high)
    {
        double k = rnd.NextDouble();
        return rnd.NextDouble() < .6 ? low + (mid - low) * k : mid + (high - mid) * k * k;
    }

    // 盯着浮漂等，有时一甩下去就上钩，有时要等很久。有时等困了，有时哼两句，有时是假动静
    IEnumerable<int> Nibble(int s)
    {
        gazeX = s; gazeY = 1; tTurn = s;
        double wait = Vary(1.2, 5, 14), note = .5, sleepy = Math.Max(1.2, wait * .35), fake = 1.4 + rnd.NextDouble();
        int mood = rnd.Next(3);
        for (double t = 0; t < wait; t += dt)
        {
            BobY = t % 1.6 < .8 ? 0 : Cell2;
            if (mood == 0 && t > sleepy) { tEye = .28; Nod = t % 1.6 < 1.1 ? 0 : 2; }           // 等困了，一点一点
            if (mood == 1 && t > note)                        // 哼几句，歇一会儿再哼
            {
                note += note % 5 < 2.3 ? .6 : 2.6;
                Bits.Add(new Bit { Note = true, Kind = rnd.Next(2), X = -s * 26, Y = -30, VX = -s * 5, VY = -13, Life = 1.3 });
            }
            if (mood == 2 && t > fake && t < fake + .5 && fake + .9 < wait) { BobY = t % .2 < .1 ? Cell2 : 0; tEye = 1.1; tTilt = s; if (Ring > .3) Ring = 0; }      // 动了一下，又没了
            else if (mood == 2) { tTilt = 0; tEye = 1; if (t > fake + .5) fake = t + 1.8 + rnd.NextDouble() * 3; }
            yield return 0;
        }
        Nod = 0; tTilt = 0; tEye = 1.3; Sunk = true; Splash(s * PoolX, 5);                       // 上钩了！
        foreach (var _ in Wait(.22)) yield return 0;
    }
    const double Cell2 = -2;

    // 拽多久：越大的鱼越久，每次都不一样
    double Fight(int heavy)
    {
        double k = rnd.NextDouble();
        return heavy == 0 ? 1 + k : heavy == 1 ? 1.5 + 1.5 * k : 3.4 + 2.6 * k;
    }

    // 拉扯：人被拽过去又拉回来
    IEnumerable<int> Pull(int s, double secs, double bend)
    {
        bool hard = bend > 40;
        reeling = true; Strain = true; tEye = 1; Raise(.45);
        if (hard) { tBoth = 1; tSink = 3; Raise(.25); }              // 难拽的：两只手一起，重心放低
        double from = RodAngle, splash = .3, t = 0;
        foreach (var _ in Struggle(secs, s))
        {
            t += dt;
            double k = Math.Min(1, t / .15), tug = t % .7 < .42 ? 1 : 0;
            RodAngle = from + ((hard ? 52 : 66) - from) * k; RodBend = (bend + (int)(t * 14) % 2 * 5 - tug * 6) * k;
            BobX = s * (PoolX + Math.Round(Math.Sin(t * 9) * bend / 12));
            tTilt = hard && tug == 0 ? s : -s * 3;
            if (t > splash) { splash += .32; Splash(BobX, 3); }
            yield return 0;
        }
        Strain = false; tBoth = 0; tSink = 0;
    }

    IEnumerable<int> Land(int s, Fish f)
    {
        foreach (var _ in Pull(s, Fight(f.Heavy), 30 + f.Heavy * 22)) yield return 0;
        Splash(s * PoolX, 6 + f.Heavy * 4);
        Catch = f; Line = 2; Sunk = false; tTilt = -s; tEye = 1.3; Raise(.8); gazeY = -1;
        double from = RodAngle, bend = RodBend, low = f.Wide, high = Math.Min(-18 + f.High, -f.High);
        const double secs = .63;
        for (double t = 0; t < secs; t += dt)                 // 出水，翻一圈，落进怀里
        {
            double k = t / secs;
            CatchX = s * PoolX * (1 - k); CatchY = low + (high - low) * k - Math.Sin(Math.PI * k) * (46 + f.High);
            CatchTurn = k < .3 ? 1 : k < .5 ? 2 : k < .7 ? 3 : 0;                               // 1 是头朝上
            RodAngle = from + (88 - from) * Math.Min(1, k * 2); RodBend = bend * (1 - Math.Min(1, k * 2.5));
            if (k > .5) { Line = 0; RodRest = true; Raise(0); }
            yield return 0;
        }
        CatchTurn = 0; CatchX = 0; CatchY = high; Holding = true; Caught(f); Line = 0; RodRest = true; Nod = 2; tTilt = 0;
        gazeX = 0; gazeY = 1; tTurn = 0;
        for (int i = 0; i < (f.Junk ? 0 : 5); i++)            // 在怀里扑腾几下
        {
            Flop = i % 2 * 2 - 1; Nod = i == 0 ? 2 : 0;
            if (i < 3) Bits.Add(new Bit { Dust = true, X = (i - 1) * 14, Y = -14, VX = (i - 1) * 40, VY = -50, G = 260, Life = .6 });
            foreach (var _ in Wait(.1)) yield return 0;
        }
        Flop = 0; Nod = 0;
    }

    // 从一处飞到另一处，中途拱起 hump
    IEnumerable<int> Fly(double x, double y, double hump, double secs)
    {
        double fx = CatchX, fy = CatchY;
        for (double t = 0; t < secs; t += dt)
        {
            double k = t / secs;
            CatchX = fx + (x - fx) * k; CatchY = fy + (y - fy) * k - Math.Sin(Math.PI * k) * hump;
            Follow();
            yield return 0;
        }
        CatchX = x; CatchY = y;
    }

    // 眼睛和脸都跟着它转；往上看的时候帽檐抬起来，不挡眼睛
    void Follow()
    {
        gazeX = Math.Max(-1, Math.Min(1, CatchX / 34)); gazeY = Math.Max(-1, Math.Min(1, (CatchY + 30) / 22));
        if (gazeX == 0 && gazeY == 0) gazeY = .01;
        tTurn = gazeX; hatTip = gazeY < -.3 ? 4.4 : 0;
    }

    // 古怪的东西各有各的上法，最后都抱在怀里
    IEnumerable<int> LandOdd(int s, Fish f)
    {
        double low = f.Wide, high = Math.Min(-18 + f.High, -f.High), pool = s * PoolX;
        CatchTurn = 0; CatchSize = 1; OddT = -1; OddA = 0;
        foreach (var _ in Pull(s, Fight(0), 34)) yield return 0;
        Splash(pool, 7);
        Catch = f; Sunk = false; Line = 0; tTilt = 0; tEye = 1.3; CatchX = pool; CatchY = low;
        RodRest = true; Raise(0);

        if (f.Odd == 1)                                       // 框选，拖动，手一抖，再拖
        {
            OddT = 0; CatchY = -4; Follow();
            foreach (var _ in Wait(.4)) yield return 0;
            tEye = 1.1;
            double[] px = { 66, 52, 60, 30, -30, -24 }, py = { -44, -66, -58, -76, -72, -60 }, secs = { .32, .24, .14, .34, .5, .16 };
            for (int i = 0; i < 6; i++)
            {
                double fx = CatchX, fy = CatchY;
                for (double t = 0; t < secs[i]; t += dt) { double k = Smooth(t / secs[i]); CatchX = fx + (s * px[i] - fx) * k; CatchY = fy + (py[i] - fy) * k; Follow(); yield return 0; }
                foreach (var _ in Wait(i == 2 ? .35 : i == 4 ? .3 : .12)) yield return 0;
            }
            foreach (var _ in Fly(0, high - 8, 0, .34)) yield return 0;
            foreach (var _ in Wait(.25)) yield return 0;
            OddT = -1;                                        // 松开鼠标
            foreach (var _ in Fly(0, high, 0, .08)) yield return 0;
        }
        else if (f.Odd == 2)                                  // 打着转飞过来，一头砸在帽子上，弹起来，掉进手里。两段都是抛物线，重力一样
        {
            OddT = 0; Hands(.5);
            double top = Hat >= 0 ? -58 : -44, g = 470, peak = -106, vy = -Math.Sqrt(-2 * g * peak), secs = (-vy + Math.Sqrt(vy * vy + 2 * g * top)) / g;
            for (double t = 0; t < secs; t += dt)
            {
                CatchX = pool * (1 - t / secs); CatchY = vy * t + g * t * t / 2; OddA = s * 720 * t / secs;
                if (t < .3 && rnd.Next(4) == 0) Bits.Add(new Bit { Dust = true, X = CatchX, Y = CatchY + 6, VX = (rnd.NextDouble() - .5) * 40, VY = -20, G = 260, Life = .6 });
                Follow();
                yield return 0;
            }
            OddA = s * 720; CatchX = 0; Strain = true; hatTip = 0; tTurn = 0; Stars = true; DizzyT = 0; Hands(0);
            for (double t = 0; t < .1; t += dt)               // 撞上：两边都压扁一下
            {
                double k = Math.Sin(Math.PI * Math.Min(1, t / .1));
                CatchFlat = .35 * k; CatchY = top + 6 * k; Nod = 6 * k; tSink = 5; DizzyT += dt;
                yield return 0;
            }
            CatchFlat = 0; tSink = 0; Nod = 2; Hands(.3);
            vy = -Math.Sqrt(2 * g * 24); secs = (-vy + Math.Sqrt(vy * vy + 2 * g * (high - top))) / g;
            for (double t = 0; t < secs; t += dt)
            {
                DizzyT += dt; CatchY = top + vy * t + g * t * t / 2; OddA = s * (720 + 360 * t / secs);
                if (t > .12) Nod = 0;
                if (t > .28) { Strain = false; tEye = 1.1; }
                yield return 0;
            }
            Strain = false; OddT = -1; OddA = 0; Stars = false; tSink = 4;
        }
        else                                                  // 贴图丢了：水面先坏掉，它在好几个地方闪来闪去，忽大忽小，突然就在手里了
        {
            Glitch = true;
            double[] px = { 80, 80, 46, 78, 20, 58, -40, 34 }, py = { -10, -34, -52, -16, -76, -36, -60, -50 }, size = { 1, 1.7, .6, 1, 2.2, .8, 1.4, 1 };
            for (int i = 0; i < 8; i++)
            {
                CatchX = s * px[i]; CatchY = py[i]; CatchSize = size[i]; Follow();
                foreach (var _ in Wait(i % 3 == 0 ? .26 : .13)) yield return 0;
                CatchX = s * 900;
                foreach (var _ in Wait(.05)) yield return 0;
            }
            CatchSize = 1; Glitch = false;
        }

        hatTip = 0; tSink = 0;
        OddT = -1; CatchTurn = 0; CatchX = 0; CatchY = high; Holding = true; Caught(f); Line = 0; RodRest = true; tTilt = 0; tEye = 1;
        gazeX = 0; gazeY = 1; tTurn = 0; Nod = 2;
        if (f.Odd == 3 && !Glow)                              // 拿在外边那只手上，不挡脸
        {
            Holding = false; CatchX = -s * 36; CatchY = -22; tTurn = gazeX = -s; gazeY = .01;
            if (s > 0) tArmL = ArmL = .15; else tArmR = ArmR = .15;
        }
        foreach (var _ in Wait(.12)) yield return 0;
        Nod = 0;
        foreach (var _ in Wait(.3)) yield return 0;
    }

    IEnumerable<int> Show(int s, Fish f)
    {
        tEye = 1; reeling = false;
        if (f.Junk && !Glow)                                           // 低头看清是什么，眼睛拉成两条线，额角滑下一滴汗，往身后一扔
        {
            if (f.Odd == 3)                                   // 一只手拿着：这是什么东西？不要了
            {
                hatTip = 2.6; Baffled = 0;
                for (double t = 0; t < 1.7; t += dt)
                {
                    Baffled += dt; tTurn = gazeX = t > .95 && t < 1.4 ? 0 : -s; gazeY = .01; tEye = t < .4 ? 1.3 : t > .6 && t < .7 ? .15 : 1;
                    yield return 0;
                }
                Baffled = -1; tEye = 1; hatTip = 0;
            }
            else foreach (var _ in Wait(.55)) yield return 0;
            gazeY = .01;
            if (f.Odd != 3)
            {
                for (Speechless = 0; Speechless < 1.75; Speechless += dt) yield return 0;
                Speechless = -1;
            }
        }
        else
        {
            foreach (var _ in Wait(.25)) yield return 0;
            foreach (var _ in HoldUp(Hat >= 0 ? -30 : -32)) yield return 0;       // 双手举到头顶，亮晶晶
            double shown = f.Rare || Glow ? 3 : f.Heavy == 2 ? 2.3 : 1.7;
            int hops = f.Rare || Glow ? 2 : rnd.Next(100) < (f.Heavy == 2 ? 60 : 35) ? 1 : 0;       // 有时高兴得蹦两下，稀有的一定蹦
            Rays = Glow;
            for (Shine = 0; Shine < shown; Shine += dt)
            {
                Cheer(Shine < 1.75 ? Shine - .35 : hops > 1 ? Shine - 1.75 : 9, hops > 0);
                yield return 0;
            }
            Hop = 0; Rays = false;
            foreach (var _ in PutAway()) yield return 0;
            Happy = false; tEye = 1; gazeX = tTurn = s;
            RodRest = false; Raise(.4);
            foreach (var _ in Wait(.15)) yield return 0;
            yield break;
        }

        Holding = false; reeling = true; tEye = 1; gazeY = 0;
        gazeX = tTurn = -s; tArmL = tArmR = .8;               // 往身后一扔，后面的事就归重力管了
        Toss(f, X + CatchX, Y + CatchY, -s);
        Catch = null; CatchTurn = 0;
        foreach (var _ in Wait(.5)) yield return 0;
        Hands(0); gazeX = tTurn = s;
        foreach (var _ in Wait(.35)) yield return 0;
        RodRest = false; Raise(.4);
        foreach (var _ in Wait(.15)) yield return 0;
    }

    // 一轮蹦两下，先低后高，每下之前蹲一蹲
    void Cheer(double t, bool on)
    {
        double hop = 0, sink = 0;
        foreach (double high in new[] { 5.0, 8.0 })
        {
            if (!on || t < 0) break;
            double v = Math.Sqrt(2 * Gravity * high), air = 2 * v / Gravity;
            if (t < .12) { sink = 4; break; }
            t -= .12;
            if (t < air) { hop = v * t - Gravity * t * t / 2; Sink = 0; break; }
            t -= air;
        }
        Hop = hop; tSink = sink;
    }

    // 太大了：线断了，往后一仰，看着空空的竿子
    IEnumerable<int> Lost(int s)
    {
        foreach (var _ in Pull(s, Fight(2), 78)) yield return 0;
        Line = 0; Sunk = false; Splash(s * PoolX, 8); tEye = 1.3; tTilt = -s * 3; Hands(.9);
        foreach (var _ in Swing(112, -14, .09)) yield return 0;
        foreach (var _ in Swing(74, 0, .3)) yield return 0;
        tTilt = 0; Raise(.2); if (s > 0) tArmL = 0; else tArmR = 0;
        foreach (var _ in Wait(.5)) yield return 0;
        tEye = .28; gazeY = 1; Nod = 2;
        foreach (var _ in Wait(1.1)) yield return 0;
        Nod = 0; tEye = 1; reeling = false;
    }

    // 下一条是什么：最近钓过的不重复，常见的多，稀有的少
    Fish Pick()
    {
        int sum = 0;
        foreach (var f in Fish.All) if (!lately.Contains(f)) sum += f.Chance;
        int r = rnd.Next(sum);
        foreach (var f in Fish.All)
        {
            if (lately.Contains(f) || (r -= f.Chance) >= 0) continue;
            lately.Add(f);
            while (lately.Count > 14) lately.RemoveAt(0);
            return f;
        }
        return Fish.All[0];
    }

    // 两只手轮流噼里啪啦敲，偶尔顿一下。gap 是两下之间隔多久
    IEnumerable<int> Type(double secs, double gap)
    {
        double next = 0;
        bool left = false;
        for (double t = 0; t < secs; t += dt)
        {
            if ((next -= dt) <= 0)
            {
                left = !left; next = gap + (rnd.Next(12) == 0 ? .22 : 0);
                ArmL = tArmL = left ? .1 : -.3; ArmR = tArmR = left ? -.3 : .1; LapText += 1.7;
            }
            bool up = t % 1.7 > 1.1;                          // 低头敲一会儿，抬眼看看窗口
            gazeX = up ? 0 : t % 1.1 < .55 ? -.8 : .8; gazeY = up ? -1 : 1; hatTip = up ? 2.6 : 0;
            yield return 0;
        }
        gazeX = 0; gazeY = 1; hatTip = 0;
    }

    // 键盘两边扬起一点灰
    void Puff()
    {
        foreach (int d in new[] { -1, 1 }) Bits.Add(new Bit { Dust = true, X = d * 20, Y = -2, VX = d * 26, VY = -14, Life = .3 });
    }

    // 靠床那边的手
    void Raise(double arm) { if (BedSide < 0) tArmL = arm; else tArmR = arm; }

    // 床上床下的跳：横着挪 dx，落到 to 那么高，中途拱起 hump。床的位置不变
    IEnumerable<int> Leap(double dx, double to, double hump, double secs)
    {
        double from = Rise, k = 0;
        while (k < 1)
        {
            double step = Math.Min(1 - k, dt / secs);
            k += step;
            X += dx * step; BedOff -= dx * step;
            Rise = tRise = k >= 1 ? to : from + (to - from) * k + Math.Sin(Math.PI * k) * hump;
            yield return 0;
        }
        if (Math.Abs(BedOff) < .01) BedOff = 0;
    }

    double BedL { get { return On != null ? Math.Max(Left, On.L) : RunEdge(-1); } }
    double BedR { get { return On != null ? Math.Min(Right, On.R) : RunEdge(1); } }

    // 踩上雪橇，一下一下发力越来越快，直到撞上屏幕边
    IEnumerable<int> Skate()
    {
        double l = X - Left, r = Right - X;
        int dir = l < 300 ? 1 : r < 300 ? -1 : rnd.Next(2) * 2 - 1;
        if (l < 300 && r < 300) dir = l > r ? -1 : 1;
        tTurn = 0; tSink = 5;
        foreach (var _ in Wait(.25)) yield return 0;
        tSink = 0; Skates = true; BedSide = -dir; tTurn = dir;
        foreach (var _ in Wait(.5)) yield return 0;

        skating = true; bonk = 0;
        double beat = 0; int kicks = 0;
        for (double t = 0; bonk == 0 && t < 40; t += dt, beat += dt)
        {
            double room = dir > 0 ? Right - HalfW - X : X - Left - HalfW;
            if (Airborne) { tArmL = tArmR = 1; tEye = 1.25; tPush = tLean = tTilt = 0; beat = 0; yield return 0; continue; }
            if (lastFall > HighFall) break;                   // 从很高的地方冲下来，站不住了
            if (rnd.NextDouble() < Math.Abs(VX) * dt * .12) Spray(dir);     // 滑得越快，扬起的雪越多
            if (room < Math.Abs(VX) * .45)                    // 要撞了！瞪大眼，往后仰，刹不住
            {
                tEye = 1.3; tLean = -dir; tTilt = -dir * 2; tPush = -.6;
                tArmL = .8 + .3 * Math.Sin(t * 34); tArmR = .8 - .3 * Math.Sin(t * 34);
            }
            else
            {
                double cycle = .62; bool kick = beat < .26;
                if (beat >= cycle) { beat = 0; kicks++; }
                tEye = 1; tLean = dir; tTilt = kick ? dir * 2 : dir;
                tPush = kick ? 1 : 0; tSink = kick ? 2 : 0;
                bool odd = kicks % 2 == 0;                    // 手臂左右交替摆
                tArmL = kick == odd ? .45 : -.35; tArmR = kick == odd ? -.35 : .45;
                if (kick)
                {
                    VX += dir * 330 * dt;
                    if (Math.Abs(VX) > TopSpeed) VX = dir * TopSpeed;
                    if (rnd.Next(5) == 0) Spray(dir);
                }
            }
            yield return 0;
        }
        foreach (var _ in Crash(dir)) yield return 0;
    }

    // 撞墙：脸贴上去，弹回来，仰面摔倒，颠一下再滑一段，躺着冒星星，爬起来晕头转向，最后甩甩脑袋
    IEnumerable<int> Crash(int dir)
    {
        bool wall = bonk != 0;
        skating = false; bonk = 0; tPush = 0;
        tTurn = 0; tArmL = tArmR = 1;
        if (wall)
        {
            VX = 0; Strain = true; tLean = dir; tSink = 3; pomPull = dir * 9;
            Bam = 0; BamX = X + dir * 20; BamY = Y - 30;
            Chips(6, -dir, dir * 20, -18);
            for (int i = 0; i < 16; i++)                      // 墙上震下来的雪
                Bits.Add(new Bit { Dust = true, Stay = true, White = i % 3 != 0, X = dir * (23 - rnd.NextDouble() * 5), Y = -20 - rnd.NextDouble() * 50, VX = -dir * (15 + rnd.NextDouble() * 75), VY = -50 + rnd.NextDouble() * 50, G = 230, Life = .9 });
            double from = Tilt;
            for (double t = 0; t < .1; t += dt)               // 身子收不住，一下子拍到墙上
            {
                Tilt = tTilt = from + (dir * 3 - from) * Math.Min(1, t / .05);
                yield return 0;
            }
            Strain = false;
        }
        Dizzy = true; DizzyT = 0; tEye = 1;
        tLean = 0; tTilt = 0; tSink = 0; pomPull = -dir * 6;
        Skates = false; Loosed = true;                        // 雪橇从脚下弹出去，在原地打着转
        SledX = X; SledY = Y; SledA = 0; sledHops = 0; sledFloor = Ground;
        double drop = Math.Max(0, Ground - Y), fly = (235 + Math.Sqrt(235 * 235 + 1520 * drop)) / 760;
        sledVX = drop > 30 ? (wall ? -dir * 150 : dir * 75) : wall ? -dir * 14 : dir * 60;       // 从高处掉下去的话跟人一起飞，免得离太远
        sledVY = -235; sledSpin = -dir * 360 * Math.Max(1, Math.Round(fly * 1.6)) / fly;         // 落地时正好转完整圈
        Y -= 4;                                               // 刚才站在雪橇上，本来就高两格
        On = null; air = thrown = true; apex = Y; bounce = lastFall = spinA = spinV = spun = 0;
        VX = wall ? -dir * 175 : dir * 90; VY = -200;
        BedSide = -dir; tLie = 1; lieRate = 2.3;
        do { DizzyT += dt; yield return 0; } while (Airborne);
        if (Lie > .5)                                         // 背着地，颠一下
        {
            Lie = 1; Puff();
            thrown = true; VX = -dir * (wall ? 95 : -60); VY = -80;
            do { DizzyT += dt; yield return 0; } while (Airborne);
        }
        if (VX == 0) VX = -dir * (wall ? 60 : -40);
        do { DizzyT += dt; yield return 0; } while (Airborne || Sliding || Lie < 1);
        Stars = true; tArmL = tArmR = 0; pomPull = 0;
        for (double t = 0; t < 1.7; t += dt) { DizzyT += dt; yield return 0; }
        tLie = 0; lieRate = 2.4;
        if (Loosed) { Loosed = false; SledPuff = 0; }
        while (Lie > 0) { DizzyT += dt; yield return 0; }
        foreach (var _ in Reel()) yield return 0;
        foreach (var _ in Shake()) yield return 0;
        tEye = 1;
        foreach (var _ in Wait(.4)) yield return 0;
    }

    void FlySled()
    {
        if (Bam >= 0) Bam += dt;
        if (Bam > .3) Bam = -1;
        if (SledPuff >= 0) SledPuff += dt;
        if (SledPuff > .5) SledPuff = -1;
        if (Loosed && Math.Abs(SledX - X) > 112) { Loosed = false; SledPuff = 0; }        // 离得太远，画不下了
        if (!Loosed || sledHops > 2) return;
        sledVY += 760 * dt; SledX += sledVX * dt; SledY += sledVY * dt; SledA += sledSpin * dt;
        if (sledVY < 0 || SledY < sledFloor) return;
        SledY = sledFloor; sledHops++;                        // 落地：转到最近的一面，再弹一下
        SledA = 0;
        if (sledHops == 1) { sledVY = -85; sledVX *= .6; sledSpin = 0; }
        else if (sledHops == 2) { sledVY = -36; sledVX *= .5; }
        for (int i = 0; i < 4 - sledHops; i++)
            Bits.Add(new Bit { Dust = true, White = i % 2 == 0, X = SledX - X + (i - 1) * 16, Y = -2, VX = (i - 1) * 40, VY = -20 - rnd.NextDouble() * 20, G = 190, Life = .4 });
    }

    // 雪橇尾巴后面扬起的雪粒
    void Spray(int dir)
    {
        for (int i = 0; i < 2; i++)
            Bits.Add(new Bit { Dust = true, White = rnd.Next(2) == 0, X = -dir * (20 + rnd.NextDouble() * 6), Y = -1 - rnd.NextDouble() * 3,
                               VX = -dir * (20 + rnd.NextDouble() * 50), VY = -25 - rnd.NextDouble() * 55, G = 190, Life = .35 + rnd.NextDouble() * .25 });
    }

    // 撞墙溅起的雪粒
    void Chips(int n, int side, double x, double y)
    {
        for (int i = 0; i < n; i++)
            Bits.Add(new Bit { Dust = true, X = x, Y = y - rnd.NextDouble() * (n > 1 ? 16 : 2), VX = side * (30 + rnd.NextDouble() * 70),
                               VY = -10 - rnd.NextDouble() * 40, Life = .4 });
    }

    // 忙着别的事（睡觉、堆雪人、滑雪橇、拿着时间、晕着、正戴耳机……）就先不理会
    bool Pettable { get { return greeted && !Dragging && !Airborne && !Hanging && !Building && !InBed && !Chair && Logs == 0 && Lap == 0 && Rod == 0 && VX == 0 && !Skates && !skating && !HasCard && !Strain
        && !Dizzy && !Shaking && Angle == 0 && HatDown < 1 && WipeSide == 0 && Drops == 0 && !(Phones > 0 && Phones < 1); } }

    // 手有没有在头上来回蹭：每次掉头算一下，隔太久就重新数
    void Feel()
    {
        double x = CursorX, v = double.IsNaN(handX) || double.IsNaN(x) || dt <= 0 ? 0 : (x - handX) / dt;
        handX = x; handV = Ease(handV, v, 12);
        sinceRub += dt;
        double up = Y - CursorY;
        bool on = !double.IsNaN(x) && !Pressed && !Dragging && Math.Abs(x - X) < 26 && up > 14 && up < (Hat < 0 ? 46 : 64);
        if (!on || sinceRub > .7) rubs = 0;
        if (!on) { rubDir = 0; return; }
        if (rubDir == 0) { rubDir = v < 0 ? -1 : 1; farX = x; }
        if ((x - farX) * rubDir > 0) farX = x;
        else if ((farX - x) * rubDir >= Stroke) { rubDir = -rubDir; farX = x; rubs++; sinceRub = 0; }
    }

    // 被摸头：眯着眼迎上去，摸久了整个人化下去；手停了就抬头找
    IEnumerable<int> Stroked()
    {
        Fond = true;
        double held = 0, lean = 0, press = 0, heart = .5;
        while (true)
        {
            Happy = true; tEye = 1; gazeX = gazeY = 0; hatTip = 0; LookY = 0;
            for (double k = 0; sinceRub < .7; )
            {
                held += dt; k = Math.Min(1, k + dt * 4);
                double side = Math.Max(-1, Math.Min(1, (CursorX - X) / 13)), melt = Smooth(Math.Max(0, Math.Min(1, (held - 3.5) / 2.5)));
                lean = Ease(lean, side, 13);                  // 脸跟着手走，慢半拍
                press = Ease(press, Math.Min(1, Math.Abs(handV) / 160), 10);
                tTilt = 0; tTurn = lean * 1.1;              // 身子不歪，只有脸跟着手转一点
                tSink = -2 + 6 * melt;                        // 先踮起来迎上去，舒服久了就软下来
                Nod = Ease(Nod, k * 2.6 * press * (1 - Math.Abs(side) * .8), 16);        // 手经过头顶时轻轻压下去一点
                pomPull = Math.Max(-4, Math.Min(4, handV * .02));
                tArmL = tArmR = .35 * (1 - melt);
                heart -= dt;
                if (heart < 0) { Hearts(1); heart = 1.3 + rnd.NextDouble() * .8; }
                yield return 0;
            }
            Happy = false; hatTip = 2.6; tEye = 1.1; tTilt = 0; tSink = -2; pomPull = 0; tArmL = tArmR = 0;                  // 咦，手呢？
            bool again = false;
            for (double t = 0; t < 1.7 && !again; t += dt)
            {
                double dx = CursorX - X, dy = CursorY - (Y - 30), d = Math.Sqrt(dx * dx + dy * dy);
                bool near = d < 260;                          // 手还在附近就盯着手，不在就左右张望
                double to = near ? Math.Max(-1, Math.Min(1, dx / 30)) : t < .5 ? 0 : t < 1.1 ? -1 : 1;
                gazeX = t < .3 ? to * .3 : to; gazeY = near && dy > 10 && t > .5 ? .5 : -1;
                tTurn = to * .6; tTilt = t < .3 ? 0 : to * 1.4;
                Nod = Ease(Nod, 0, 12);
                if (t > 1.25 && t < 1.37) tEye = .15; else tEye = 1.1;
                again = rubs >= 1;
                yield return 0;
            }
            if (!again) break;
            held = Math.Min(held, 2); sinceRub = 0;
        }
        gazeX = gazeY = 0; tTurn = 0; tTilt = 0; tEye = 1; tSink = 0; hatTip = 0;
        foreach (var _ in Wobble(2.5)) yield return 0;         // 心满意足地晃一下
        Rest();
        foreach (var _ in Wait(.5)) yield return 0;
    }

    IEnumerable<int> Petted()
    {
        Hearts(3); tEye = .3; tTurn = 0; tArmL = tArmR = .5;
        foreach (var _ in Jump(5)) yield return 0;
        foreach (var _ in Wait(1)) yield return 0;
    }

    IEnumerable<int> Landing()
    {
        tEye = 1.25; tArmL = tArmR = 1;
        do yield return 0; while (Airborne || Sliding);
        // 翻过跟头就只演晕乎，直直摔下来才会被帽子套住
        bool stuck = lastFall > HighFall && Hat >= 0 && spun < .5, dizzy = spun > 3.5;
        spun = 0;
        Rest();
        if (stuck) foreach (var _ in HatStuck()) yield return 0;
        if (dizzy) foreach (var _ in Reel()) yield return 0;
        if (stuck || dizzy)
        {
            foreach (var _ in Shake()) yield return 0;
            for (int i = 0; i < 2; i++)                       // 眨眨眼，回过神来
            {
                tEye = .15; foreach (var _ in Wait(.14)) yield return 0;
                tEye = 1; foreach (var _ in Wait(.22)) yield return 0;
            }
            yield break;
        }
        tEye = .15; tSink = 3;
        foreach (var _ in Wait(.6)) yield return 0;
    }

    // 摔得狠了：帽子套住半个身子，晃两下，扯不动，再猛地拽回去
    IEnumerable<int> HatStuck()
    {
        tHatDown = HatDown = 12; tSink = 4;
        foreach (var _ in Wait(.6)) yield return 0;
        tSink = 0;
        for (double t = 0; t < 1.3; t += dt)
        {
            tTilt = 1.6 * Math.Sin(t * 9);
            tArmL = .25 + .25 * Math.Sin(t * 15); tArmR = .25 - .25 * Math.Sin(t * 15);
            yield return 0;
        }
        tTilt = 0; tArmL = tArmR = .3;
        foreach (var _ in Wait(.3)) yield return 0;
        for (int i = 0; i < 2; i++)
        {
            tHatDown = 8; tArmL = tArmR = .6; tSink = 2;
            foreach (var _ in Wait(.22)) yield return 0;
            tHatDown = 12; tArmL = tArmR = .3; tSink = 0;
            foreach (var _ in Wait(.3)) yield return 0;
        }
        tSink = 4;
        foreach (var _ in Wait(.25)) yield return 0;
        tSink = 0; Sink = 0; tArmL = tArmR = 1; tHatDown = HatDown = 0; HatLift = 14;
        VY = -Math.Sqrt(2 * Gravity * 7);
        do yield return 0; while (Airborne);
        tArmL = tArmR = 0;
    }

    // 转晕了：眼冒金星，东倒西歪
    IEnumerable<int> Reel()
    {
        double t0 = Dizzy ? DizzyT : 0;
        const double secs = 3.2;
        Dizzy = Stars = true; tTurn = 0; tArmL = tArmR = 0; walking = false;
        for (double t = 0; t < secs; t += dt)
        {
            double amp = Math.Min(1, t / .3) * Math.Min(1, (secs - t) / .8);     // 慢慢转起来，快好的时候越转越小
            DizzyT = t0 + t;
            double a = DizzyT * 5;                            // 和头顶的星星同一个方向、同样快慢
            double x = Math.Cos(a) * amp, y = Math.Sin(a) * amp;
            tTilt = 1.7 * x;                                  // 脚不动，脑袋画小圈：左右歪加上前后低头抬头
            tSink = 1.4 + 2 * y;
            gazeX = x; gazeY = y;
            pomPull = 4 * Math.Cos(a - .9) * amp;             // 毛球慢半拍跟着转
            yield return 0;
        }
        Rest();
    }

    // 像小狗甩水一样甩甩自己，幅度越来越小
    IEnumerable<int> Shake()
    {
        tEye = Eye = .15; tSink = 3;
        foreach (var _ in Wait(.25)) yield return 0;
        Shaking = true;
        int dir = 1;
        const int swings = 14;
        for (int i = 0; i < swings; i++, dir = -dir)
        {
            double amp = i < 9 ? 3 : i < 12 ? 2 : 1;
            Tilt = tTilt = dir * amp;
            PomX = -dir * amp * 2; pomV = 0;                  // 毛球慢半拍，往反方向甩
            ArmL = tArmL = dir > 0 ? .5 : 0; ArmR = tArmR = dir > 0 ? 0 : .5;
            if (HatSnow > 0)                                  // 帽子上的雪也甩掉
            {
                HatSnow = Math.Max(0, HatSnow - .2);
                Bits.Add(new Bit { Dust = true, X = dir * 10, Y = -44, VX = dir * (30 + rnd.NextDouble() * 40), VY = -20 - rnd.NextDouble() * 20, Life = .5 });
            }
            if (i < 10)
                Bits.Add(new Bit { Dust = true, X = dir * 18, Y = -14 - rnd.NextDouble() * 22,
                                   VX = dir * (35 + rnd.NextDouble() * 30), VY = -8 - rnd.NextDouble() * 22, Life = .45 });
            foreach (var _ in Wait(.07)) yield return 0;
        }
        Rest();
        tEye = .15;
        foreach (var _ in Wait(.25)) yield return 0;
    }

    // ---------- 在窗口上探险 ----------
    bool Reachable(Plat p, int side)
    {
        return p.Open(side) && Fits(p.Edge(side) + side * 26, p.Y);
    }

    // 从现在站的地面能走到它侧边并爬上去
    bool CanClimb(Plat p, int side)
    {
        double x = p.Edge(side) + side * 20;
        return Reachable(p, side) && p.Y < Floor - 40 && p.Bottom > Floor - 160 && x > RunEdge(-1) + 12 && x < RunEdge(1) - 12;
    }

    Plat Side(long id, int side)
    {
        foreach (var p in Plats) if (p.Id == id && p.Open(side)) return p;
        foreach (var p in cliffs) if (p.Id == id && p.Open(side)) return p;
        return null;
    }

    // 扒在窗口侧边，脚在上沿下方 depth 处；窗口没了就松手
    bool Hold(int side, double depth)
    {
        var p = Side(HoldId, side);
        if (p == null || !Reachable(p, side) || p.Y + depth > FloorAt(p.Edge(side) + side * 20, p.Y + 1) + 1) { LetGo(); startle = true; return false; }
        X = p.Edge(side) + side * 20; Y = p.Y + depth; Ground = p.Y;
        return true;
    }

    void LetGo()
    {
        Hanging = false; HoldId = 0; air = true; apex = Y; VX = VY = 0; On = null;
    }

    IEnumerable<int> Explore()
    {
        if (On != null)
        {
            int d = rnd.Next(2) * 2 - 1;
            if (!Reachable(On, d)) d = -d;
            return Reachable(On, d) ? Edge(d, false) : Ok("walk") ? Stroll() : Idle(3);
        }
        var can = Plats.FindAll(p => CanClimb(p, -1) || CanClimb(p, 1));
        if (can.Count == 0) return Ok("walk") ? Stroll() : Idle(3);
        var t = can[rnd.Next(can.Count)];
        bool left = CanClimb(t, -1) && (!CanClimb(t, 1) || Math.Abs(t.L - X) < Math.Abs(t.R - X));
        return ClimbUp(t, left ? -1 : 1);
    }

    // 去隔壁屏幕
    IEnumerable<int> Cross()
    {
        foreach (var _ in Descend()) yield return 0;
        var z = ZoneAt(X, Y);
        if (On != null || z == null) yield break;
        int dir = rnd.Next(2) * 2 - 1;
        var n = Beside(z, dir);
        if (n == null) { dir = -dir; n = Beside(z, dir); }
        if (n == null) { foreach (var _ in Stroll()) yield return 0; yield break; }

        double edge = dir > 0 ? z.R : z.L;
        if (n.Floor > z.Floor + Step)                         // 隔壁低：到悬崖边，下去
        {
            On = cliffs[zones.IndexOf(z)];
            foreach (var _ in Edge(dir, true)) yield return 0;
        }
        else if (n.Floor < z.Floor - Step)                    // 隔壁高：爬上去
        {
            foreach (var _ in ClimbUp(cliffs[zones.IndexOf(n)], -dir)) yield return 0;
        }
        while (Airborne) yield return 0;
        if (On != null && On.Id < 0) On = null;
        if (On == null) foreach (var _ in WalkTo(edge + dir * (90 + rnd.Next(160)), WalkSpeed * 1.5)) yield return 0;
    }

    // ---------- 这块屏幕全屏了，换到别的屏幕 ----------
    // 从第 here 块屏幕该躲到哪一块：先挑紧挨着的，没有就挑最近的，都全屏了是 -1
    public int Refuge(int here)
    {
        if (here < 0 || here >= zones.Count) return -1;
        var z = zones[here];
        int best = -1;
        double near = double.MaxValue;
        for (int i = 0; i < zones.Count; i++)
        {
            var n = zones[i];
            if (i == here || n.Busy) continue;
            double d = Math.Max(0, Math.Max(n.L - z.R, z.L - n.R)) + Math.Max(0, Math.Max(n.Top - z.Floor, z.Top - n.Floor)) + 10000;
            if (Beside(z, 1) == n) d = z.R - X;
            if (Beside(z, -1) == n) d = X - z.L;
            if (d < near) { near = d; best = i; }
        }
        return best;
    }

    // 左右挨着的，从那条边上进来；不挨着的，从上面掉下来
    public void Flee(int here, int there)
    {
        if (here < 0 || there < 0 || here >= zones.Count || there >= zones.Count) return;
        var z = zones[here];
        var n = zones[there];
        int d = Beside(z, 1) == n ? 1 : Beside(z, -1) == n ? -1 : 0;
        Interrupt();
        On = null; HoldId = 0; Hanging = air = lost = startle = thrown = false;
        VX = VY = spinA = spinV = spun = lastFall = 0;
        Lie = Rise = Sink = Lean = Tilt = HatDown = ArmL = ArmR = WalkAmt = Kick = 0;
        Bits.Clear();
        Door = n;
        if (d == 0)
        {
            X = n.L + (n.R - n.L) * (.3 + .4 * rnd.NextDouble()); Y = n.Top + Step + 2;
            Shift = 0;
            Sense();
            Drop(0, 0);
        }
        else
        {
            X = d > 0 ? n.L + HalfW + 1 : n.R - HalfW - 1; Y = Ground = n.Floor;
            Shift = -d * (HalfW + 31);
            Sense();
            Coming = true;
            act = (rnd.Next(3) == 0 ? PeekIn(d) : RunIn(d)).GetEnumerator();
        }
        prevX = wasX = X + Shift; prevY = wasY = Y;
    }

    // 往里挪 s：先把露在外面的那截走完，再真的走
    void Enter(int d, double s)
    {
        double k = Math.Min(s, Math.Max(0, -Shift * d));
        Shift += d * k;
        if (Math.Abs(Shift) < .01) Shift = 0;
        X += d * (s - k);
    }

    // 从屏幕边上小跑进来，刹住，回头看一眼。d：往哪边跑
    IEnumerable<int> RunIn(int d)
    {
        Coming = true;
        tTurn = Turn = d; walking = true; tLean = d * 1.5; gazeX = d;
        double puff = 26;
        for (double gone = 0; gone < 112; )
        {
            double s = 84 * dt;
            Enter(d, s); gone += s; Phase += s * .3;
            tArmL = .3 + .25 * Math.Sin(Phase); tArmR = .3 - .25 * Math.Sin(Phase);
            if (gone > puff) { puff += 22; Bits.Add(new Bit { Dust = true, Stay = true, X = -d * 14, Y = -2, VX = -d * 14, VY = -12, Life = .35 }); }
            yield return 0;
        }
        walking = false; tLean = -d * 2; tArmL = tArmR = .6; tSink = 2;       // 刹车，往前滑一小段
        double n = 0;
        for (double v = 84; v > 0; v -= 260 * dt)
        {
            Enter(d, v * dt); n += dt;
            if (n > .06) { n = 0; Bits.Add(new Bit { Dust = true, Stay = true, X = d * 14, Y = -2, VX = d * 22, VY = -14 - rnd.NextDouble() * 8, Life = .3 }); }
            yield return 0;
        }
        tLean = 0; tSink = 0; tArmL = tArmR = 0; gazeX = 0;
        foreach (var _ in Wait(.35)) yield return 0;
        foreach (var _ in LookBack(d)) yield return 0;
    }

    // 先从屏幕边上探出半个身子左右看看，再蹦进来
    IEnumerable<int> PeekIn(int d)
    {
        Coming = true;
        tTurn = Turn = d; gazeX = d; walking = true;
        for (double gone = 0; gone < 34; ) { double s = 40 * dt; Enter(d, s); gone += s; Phase += s * .34; yield return 0; }
        walking = false; tEye = 1.2;
        foreach (var _ in Wait(.45)) yield return 0;
        gazeX = -d; foreach (var _ in Wait(.4)) yield return 0;
        gazeX = d; foreach (var _ in Wait(.5)) yield return 0;
        tEye = 1; tArmL = tArmR = .8; tSink = 4;
        foreach (var _ in Wait(.14)) yield return 0;
        tSink = 0; Sink = 0; VY = -Math.Sqrt(2 * Gravity * 16);
        do { Enter(d, 62 * dt); yield return 0; } while (Airborne);
        tArmL = tArmR = 0; gazeX = 0;
        foreach (var _ in Wait(.25)) yield return 0;
        foreach (var _ in WalkTo(X + d * 34, WalkSpeed * 1.6)) yield return 0;
        foreach (var _ in LookBack(d)) yield return 0;
    }

    // 回头看看那边，没事，转回来
    IEnumerable<int> LookBack(int d)
    {
        tTurn = -d; gazeX = -d; tEye = 1.2;
        foreach (var _ in Wait(1.3)) yield return 0;
        tTurn = 0; gazeX = 0; tEye = 1; tSink = 2;
        foreach (var _ in Wait(.3)) yield return 0;
        tSink = 0;
        foreach (var _ in Wait(.5)) yield return 0;
    }

    void ClimbPose()
    {
        Phase += dt * 11; walking = true;
        tArmL = .55 + .45 * Math.Sin(Phase); tArmR = .55 - .45 * Math.Sin(Phase);
    }

    IEnumerable<int> ClimbUp(Plat p, int side)
    {
        long id = p.Id;
        foreach (var _ in WalkTo(p.Edge(side) + side * 20, WalkSpeed * 1.5)) yield return 0;
        tTurn = -side;
        foreach (var _ in Wait(.4)) yield return 0;
        p = Side(id, side);
        if (p == null || !Reachable(p, side) || Math.Abs(p.Edge(side) + side * 20 - X) > 12) yield break;   // 窗口跑了
        double gap = Y - p.Bottom;
        if (gap > -10)                                        // 窗口悬空：先跳起来够到下沿
        {
            tArmL = tArmR = 1;
            tSink = 4; foreach (var _ in Wait(.2)) yield return 0;
            tSink = 0; Sink = 0;
            VY = -Math.Sqrt(2 * Gravity * (gap + 16));
            do yield return 0; while (VY < 0);
            p = Side(id, side);
            if (p == null) yield break;
        }
        double depth = Math.Max(0, Y - p.Y);
        HoldId = id; Hanging = true; On = null; VX = VY = 0;
        while (depth > 0)
        {
            ClimbPose(); tTurn = -side;
            depth -= 46 * dt * (.5 + Math.Abs(Math.Sin(Phase)));
            if (!Hold(side, Math.Max(0, depth))) yield break;
            yield return 0;
        }
        foreach (var _ in Mount(side)) yield return 0;
    }

    // 从侧边翻上去
    IEnumerable<int> Mount(int side)
    {
        Rest();
        Hanging = false; HoldId = 0;
        tArmL = tArmR = .8; tTurn = -side;
        VY = -Math.Sqrt(2 * Gravity * 12); VX = -side * 36 / .55;
        do yield return 0; while (Airborne);
        Rest();
        foreach (var _ in Wait(.5)) yield return 0;
    }

    // cross：打定主意要下去，不滑落、不反悔
    IEnumerable<int> Edge(int dir, bool cross)
    {
        long id = On.Id;
        foreach (var _ in WalkTo(On.Edge(dir) - dir * 15, WalkSpeed * 1.3)) yield return 0;
        if (On == null || On.Id != id || !Reachable(On, dir)) yield break;
        double drop = Below(On.Edge(dir) + dir * 20, Y + 1) - Y;
        if (drop <= LowDrop)
        {
            tTurn = dir;
            foreach (var _ in Wait(.4)) yield return 0;       // 探头看看，不高，跳下去
            if (On != null && On.Id == id && Reachable(On, dir)) foreach (var _ in HopOff(dir, drop)) yield return 0;
            yield break;
        }

        // 太高了，可它没看路：一脚踩到边上，猛地往外一栽
        foreach (var _ in WalkTo(On.Edge(dir) - dir * 2, WalkSpeed * 1.3)) yield return 0;
        if (On == null || On.Id != id) yield break;
        tTurn = dir; tEye = 1.3; gazeX = dir; gazeY = 1; Drops = -dir;
        Sweat(1, -34, -dir);
        for (double t = 0; t < .6; t += dt)
        {
            tTilt = dir * (t < .35 ? 2 : -1);
            tArmL = .5 + .5 * Math.Sin(t * 26); tArmR = .5 - .5 * Math.Sin(t * 26);
            yield return 0;
        }
        if (On == null || On.Id != id) yield break;
        if (!cross && rnd.Next(100) < 15) { foreach (var _ in Slip(dir)) yield return 0; yield break; }

        tTilt = -dir; tArmL = tArmR = .7;                     // 脸还朝着边上，小碎步往后退
        foreach (var _ in WalkTo(On.Edge(dir) - dir * 48, WalkSpeed * 1.8)) { tTurn = dir; yield return 0; }
        if (On == null || On.Id != id) yield break;
        foreach (var _ in Phew(dir)) yield return 0;
        if (On == null || On.Id != id) yield break;
        if ((cross || rnd.Next(100) < 40) && On != null && Reachable(On, dir))
            foreach (var _ in ClimbDown(dir)) yield return 0;
    }

    // 放歌了：拿出耳机戴上，跟着节奏点头。always：没在放歌也听（从菜单点的）
    IEnumerable<int> Listen(double secs, bool always)
    {
        if (!wearing) foreach (var _ in PutOn()) yield return 0;
        tTurn = 0; gazeX = gazeY = 0; Grooving = true;
        long hopped = (long)Beat + 6;
        double amp = .4;
        for (double t = 0, stop = -1; stop < .35; t += dt)
        {
            if (stop < 0 && (t >= secs || !always && !Music)) stop = 0;
            if (stop >= 0) stop += dt;                        // 快结束时动作慢慢收小，不突然停
            long n = (long)Math.Floor(Beat);
            amp += ((stop >= 0 ? 0 : .55 + .6 * Loud) - amp) * Math.Min(1, dt * (stop >= 0 ? 9 : 2));
            Sink = tSink = amp * 3.6 * Dip(Beat + .03);       // 身子和头正好在重音上沉到底，耳机慢一点弹一下。画出来要一点时间，所以稍微提前
            Nod = amp * 3.2 * Dip(Beat - .01);
            Bounce = amp * 2.4 * (Dip(Beat - .14) - Dip(Beat - .01));
            double sway = Math.Cos(Math.PI * (Beat + .02));   // 左右摇是一整条弧线，两拍一个来回
            Tilt = tTilt = amp * 2.1 * sway;
            pomPull = -4.5 * amp * Math.Cos(Math.PI * (Beat - .2));
            tTurn = sway * .5;
            tArmL = Math.Max(0, amp * .62 * Math.Cos(Math.PI * (Beat - .05))); tArmR = Math.Max(0, -amp * .62 * Math.Cos(Math.PI * (Beat - .05)));
            tEye = n / 8 % 2 == 1 ? .15 : 1;                  // 听入迷了，眯一会儿眼
            if (Loud > .75 && stop < 0 && n >= hopped && n % 8 == 0)      // 很响的时候偶尔踩着重音蹦一下
            {
                hopped = n + 16;
                Sink = tSink = Nod = Bounce = 0; tTilt = 0; tArmL = tArmR = .9; VY = -Math.Sqrt(2 * Gravity * 7);
                do { t += dt; yield return 0; } while (Airborne);
                amp = .3;
                foreach (var _ in Wobble(4)) yield return 0;
                continue;
            }
            yield return 0;
        }
        Rest();
        foreach (var _ in Wait(.3)) yield return 0;
    }

    // 一拍里沉下去多少：重音前就开始往下，过了再慢慢浮起来，没有硬拐弯
    static double Dip(double beat) { return Math.Pow(.5 + .5 * Math.Cos(2 * Math.PI * beat), 1.4); }

    // 软软地颤几下：头先压下去，耳机慢一点跟着弹
    IEnumerable<int> Wobble(double hard)
    {
        for (double t = 0; t < .5; t += dt)
        {
            double fade = Math.Exp(-7 * t);
            Nod = hard * fade * Math.Cos(17 * t);
            Sink = tSink = Math.Max(0, hard * .7 * fade * Math.Cos(17 * t - .5));
            Bounce = hard * .8 * fade * Math.Sin(17 * t) * -1;
            yield return 0;
        }
        Nod = Bounce = 0; tSink = 0;
    }

    static double Smooth(double k) { return k * k * (3 - 2 * k); }

    IEnumerable<int> PutOn()
    {
        PhonesSide = rnd.Next(2) * 2 - 1;
        tTurn = gazeX = PhonesSide; Reach(PhonesSide, .8); tSink = 2;      // 手一伸拿出来，划条弧线举过头顶，再往下一扣
        foreach (var _ in Wait(.15)) yield return 0;
        for (double t = 0; t < .34; t += dt)
        {
            Phones = Math.Max(.001, .5 * Smooth(t / .34));
            if (t > .15) { tArmL = tArmR = 1; tTurn = 0; gazeX = 0; tSink = -2; }     // 伸长了身子去够
            yield return 0;
        }
        Phones = .5;
        foreach (var _ in Wait(.09)) yield return 0;
        for (double t = 0; t < .16; t += dt) { Phones = .5 + .4999 * t / .16; yield return 0; }
        Phones = 1; wearing = true; tArmL = tArmR = 0; tEye = Eye = .15;
        foreach (var _ in Wobble(4.4)) yield return 0;                       // 扣上，软软颤两下
        tEye = 1;
    }

    IEnumerable<int> TakeOff()
    {
        tArmL = tArmR = 1; tTurn = 0; tSink = 2;
        foreach (var _ in Wait(.16)) yield return 0;
        wearing = false; tSink = -2;
        for (double t = 0; t < .2; t += dt) { Phones = 1 - .5 * Math.Max(.001, Smooth(t / .2)); yield return 0; }
        tTurn = gazeX = PhonesSide; Reach(PhonesSide, .8); Reach(-PhonesSide, 0); Reach(PhonesSide, .8); tSink = 0;
        for (double t = 0; t < .26; t += dt) { Phones = .5 - .499 * Smooth(t / .26); yield return 0; }
        Phones = 0;
        foreach (var _ in Wobble(2.4)) yield return 0;
        Rest();
        foreach (var _ in Wait(.2)) yield return 0;
    }

    // 好险：推起帽子抹一把额头，再把手上的汗甩掉
    IEnumerable<int> Phew(int side)
    {
        tTilt = 0; tArmL = tArmR = 0; tTurn = 0; gazeX = gazeY = 0; tEye = 1; tSink = 2;
        foreach (var _ in Wait(.15)) yield return 0;
        tEye = .15; WipeSide = side; Wipe = 1;
        for (double t = 0; t < .14; t += dt) { Wipe = 1 - t / .14; yield return 0; }
        Wipe = 0;
        foreach (var _ in Wait(.06)) yield return 0;
        for (double t = 0; t < .28; t += dt) { Wipe = t / .28; if (Wipe > .15) Drops = 0; yield return 0; }
        Drops = 0; WipeSide = 0; tSink = 0; tEye = 1; tTurn = gazeX = side;
        for (int i = 0; i < 2; i++)                           // 甩两下
        {
            if (side < 0) ArmL = tArmL = 1; else ArmR = tArmR = 1;
            foreach (var _ in Wait(.13)) yield return 0;
            if (side < 0) tArmL = -.5; else tArmR = -.5;
            foreach (var _ in Wait(.05)) yield return 0;
            Sweat(1, -24, side);
            foreach (var _ in Wait(.14)) yield return 0;
        }
        tArmL = tArmR = 0; tTurn = 0; gazeX = 0; tSink = 4; tEye = .15;    // 呼——
        foreach (var _ in Wait(.6)) yield return 0;
        Rest();
        foreach (var _ in Wait(.35)) yield return 0;
    }

    // 甩出 n 滴水。y 是从多高的地方出来
    void Sweat(int n, double y, int side)
    {
        for (int i = 0; i < n; i++)
            Bits.Add(new Bit { Sweat = true, X = side * (22 + rnd.NextDouble() * 6), Y = y - rnd.NextDouble() * 6,
                VX = side * (35 + rnd.NextDouble() * 60), VY = -30 - rnd.NextDouble() * 45, G = 260, Life = .45 + rnd.NextDouble() * .15 });
    }

    IEnumerable<int> HopOff(int dir, double drop)
    {
        tSink = 4; foreach (var _ in Wait(.15)) yield return 0;
        tSink = 0; Sink = 0; tArmL = tArmR = .9;
        double v = Math.Sqrt(2 * Gravity * 8), t = v / Gravity + Math.Sqrt(2 * (8 + Math.Max(0, drop)) / Gravity);
        VY = -v; VX = dir * 38 / t;
        do yield return 0; while (Airborne);
        Rest();
        foreach (var _ in Wait(.3)) yield return 0;
    }

    // 身子越过边沿，变成双手扒着
    IEnumerable<int> Over(int dir, double secs)
    {
        HoldId = On.Id; Hanging = true; On = null;
        Rest(); tArmL = tArmR = 1; walking = true;
        for (double t = 0; t < secs; t += dt)
        {
            double k = t / secs;
            if (!Hold(dir, Grip * k * k)) yield break;
            X -= dir * 22 * (1 - k);
            yield return 0;
        }
    }

    IEnumerable<int> Slip(int dir)
    {
        foreach (var _ in Over(dir, .28)) yield return 0;
        for (double t = 0; Hanging && t < 1.8; t += dt)       // 悬在半空蹬腿
        {
            Phase += dt * 15;
            if (!Hold(dir, Grip)) yield break;
            yield return 0;
        }
        for (double d = Grip; Hanging && d > 0; d -= 26 * dt)
        {
            ClimbPose(); tTurn = -dir;
            if (!Hold(dir, d)) yield break;
            yield return 0;
        }
        if (!Hanging) yield break;
        foreach (var _ in Mount(dir)) yield return 0;
        tSink = 5; tEye = .15;
        foreach (var _ in Wait(1.2)) yield return 0;
    }

    IEnumerable<int> ClimbDown(int dir)
    {
        foreach (var _ in WalkTo(On.Edge(dir) - dir * 2, WalkSpeed)) yield return 0;
        if (On == null || !Reachable(On, dir)) yield break;
        foreach (var _ in Over(dir, .5)) yield return 0;
        double depth = Grip;
        while (Hanging)
        {
            var p = Side(HoldId, dir);
            if (p != null && (depth > p.Bottom - p.Y + 24 || p.Y + depth >= Below(X, p.Y + 1) - 1)) { LetGo(); break; }
            ClimbPose(); tTurn = -dir;
            if (!Hold(dir, depth)) yield break;
            depth += 46 * dt * (.5 + Math.Abs(Math.Sin(Phase)));
            yield return 0;
        }
        Rest();
        foreach (var _ in Landing()) yield return 0;
    }

    // 回到屏幕底部（堆雪人之前）
    IEnumerable<int> Descend()
    {
        while (Airborne) yield return 0;
        if (On != null && On.Id < 0) On = null;
        for (int i = 0; i < 8 && On != null; i++)
        {
            int d = X - On.L < On.R - X ? -1 : 1;
            if (!Reachable(On, d)) d = -d;
            if (!Reachable(On, d))                            // 两头都下不去：直接往下掉
            {
                skipId = On.Id; On = null; air = true; apex = Y; VX = VY = 0;
                do yield return 0; while (Airborne);
                continue;
            }
            double drop = Below(On.Edge(d) + d * 20, Y + 1) - Y;
            if (drop > LowDrop) { foreach (var _ in ClimbDown(d)) yield return 0; continue; }
            foreach (var _ in WalkTo(On.Edge(d) - d * 15, WalkSpeed * 1.5)) yield return 0;
            foreach (var _ in HopOff(d, drop)) yield return 0;
        }
    }

    void Hearts(int n)
    {
        for (int i = 0; i < n; i++)
            Bits.Add(new Bit { X = (rnd.NextDouble() - .5) * 36, Y = (Hat < 0 ? -30 : -48) - rnd.NextDouble() * 6,
                               VX = (rnd.NextDouble() - .5) * 8, VY = -10 - rnd.NextDouble() * 10, Life = 1.3 });
    }

    // ---------- 堆雪人 ----------
    IEnumerable<int> BuildSnowman()
    {
        snowIn = 2700 + rnd.NextDouble() * 1800;              // 自己堆的话，45~75 分钟后才会再想堆
        foreach (var _ in Descend()) yield return 0;
        if (On != null) yield break;
        Building = true;
        double hw = SnowScene.HalfW;
        double site = Math.Max(RunEdge(-1) + hw, Math.Min(RunEdge(1) - hw, X));
        var sc = Scene = new SnowScene(site, Floor, rnd);
        double man = site + SnowScene.ManX;

        // 下雪，抬头看
        tTurn = 0; tArmL = tArmR = .6;
        foreach (var _ in Jump(6)) yield return 0;
        tArmL = tArmR = 0;
        foreach (var _ in Wait(2)) yield return 0;

        // 身子
        foreach (var _ in Roll(sc, true, -62, SnowScene.BaseR, SnowScene.ManX)) yield return 0;
        sc.Burst(SnowScene.ManX, -2, 10);
        foreach (var _ in Wait(.3)) yield return 0;
        for (int i = 0; i < 3; i++)                           // 拍拍实，拍成一层一层的
        {
            tArmR = 1; foreach (var _ in Wait(.16)) yield return 0;
            tArmR = 0; foreach (var _ in Wait(.12)) yield return 0;
            sc.Burst(SnowScene.ManX - 12, -24, 3);
            if (i == 1) sc.Base.Packed = true;
        }
        foreach (var _ in Wait(.3)) yield return 0;

        // 脑袋：滚好以后举起来放上去
        double stop = SnowScene.ManX - SnowScene.BaseR - SnowScene.HeadR - 2;
        foreach (var _ in Roll(sc, false, -58, SnowScene.HeadR, stop)) yield return 0;
        var h = sc.Head;
        tSink = 5;
        foreach (var _ in Wait(.35)) yield return 0;
        tSink = 0; tArmL = tArmR = 1; tEye = .3;
        double overY = -Tall - SnowScene.HeadR - (Hat < 0 ? 0 : 17);   // 顶在脑袋（帽子）上
        foreach (var _ in Arc(h, X - site, overY, 14, .5)) yield return 0;
        double target = man - SnowScene.BaseR - HalfW;
        IEnumerator<int> w = WalkTo(target, 16).GetEnumerator();
        while (w.MoveNext()) { h.X = X - site; h.Y = overY - Math.Abs(Math.Sin(Phase)) * 1.5; yield return 0; }
        foreach (var _ in Arc(h, SnowScene.ManX, SnowScene.HeadY, 14, .55)) yield return 0;
        h.Packed = true;
        sc.Burst(SnowScene.ManX, -24, 10); sc.Wobble = .5;
        Rest(); tTurn = 1;
        foreach (var _ in Wait(.7)) yield return 0;

        // 装饰：左边装几样，再绕到右边
        foreach (var it in new[] { Item.Eyes, Item.Nose, Item.Buttons, Item.TwigL })
            foreach (var _ in Place(sc, it, true)) yield return 0;
        foreach (var _ in WalkTo(man + SnowScene.BaseR + HalfW + 2, WalkSpeed * 1.4)) yield return 0;
        tTurn = -1;
        foreach (var it in new[] { Item.TwigR, Item.Scarf, Item.Hat })
            foreach (var _ in Place(sc, it, false)) yield return 0;

        // 庆祝
        foreach (var _ in Wait(.5)) yield return 0;
        tTurn = 0; tEye = .3; Hearts(3);
        foreach (var _ in Jumps(3)) yield return 0;
        sc.Fall = .25; Building = false; sc.Life = SnowmanLife;
        foreach (var _ in Wait(2)) yield return 0;
        sc.Fall = 0;
    }

    IEnumerable<int> Roll(SnowScene sc, bool isBase, double from, double finalR, double to)
    {
        const double r0 = 3;
        foreach (var _ in WalkTo(sc.X + from - r0 - HalfW, WalkSpeed * 1.6)) yield return 0;
        tTurn = 1; tSink = 5;                       // 蹲下捏一个小雪球
        foreach (var _ in Wait(.4)) yield return 0;
        var b = new Ball(from, .5) { Rolling = true };
        if (isBase) sc.Base = b; else sc.Head = b;
        while (b.R < r0) { b.R += dt * 5; b.Y = -b.R; tArmR = .15 * Math.Sin(b.R * 9); yield return 0; }
        tSink = 0; tArmR = 0; tLean = 1; walking = true;
        double puff = 0;
        while (b.X < to)
        {
            double k = (b.X - from) / (to - from);
            b.R = r0 + (finalR - r0) * Math.Sqrt(Math.Max(0, k));
            double s = (24 - 9 * k) * dt;
            b.RollTo(Math.Min(to, b.X + s));
            Phase += s * .55;
            X = sc.X + b.X - b.R - HalfW + 1;
            puff += dt; if (puff > .25) { puff = 0; sc.Burst(b.X + b.R * .5, -1, 2); }
            yield return 0;
        }
        b.R = finalR; b.Y = -finalR; b.Rolling = false;
        walking = false; tLean = 0;
    }

    IEnumerable<int> Arc(Ball b, double x1, double y1, double up, double secs)
    {
        double x0 = b.X, y0 = b.Y;
        for (double t = 0; t < secs; t += dt)
        {
            double k = t / secs;
            b.X = x0 + (x1 - x0) * k;
            b.Y = y0 + (y1 - y0) * k - up * 4 * k * (1 - k);
            yield return 0;
        }
        b.X = x1; b.Y = y1;
    }

    IEnumerable<int> Place(SnowScene sc, Item it, bool rightHand)
    {
        Held = it;
        if (rightHand) tArmR = .7; else tArmL = .7;
        foreach (var _ in Wait(.55)) yield return 0;
        bool low = it == Item.Buttons;
        if (rightHand) tArmR = low ? .2 : 1; else tArmL = 1;
        if (low) foreach (var _ in Wait(.25)) yield return 0;
        else
        {
            tSink = 4;
            foreach (var _ in Wait(.12)) yield return 0;
            tSink = 0; Sink = 0;
            VY = -Math.Sqrt(2 * Gravity * (it == Item.Hat ? 20 : it == Item.Eyes || it == Item.Nose ? 8 : 5));
            do yield return 0; while (VY < 0);      // 跳到最高点时装上
        }
        Held = Item.None; sc.Put(it); sc.Wobble = .3;
        while (Airborne) yield return 0;
        tArmL = tArmR = 0;
        foreach (var _ in Wait(.3)) yield return 0;
    }
}

// 由 tools/cs2swift.py 从 claudepet 的 src/Pet.cs 生成，不要直接改。
import Foundation

class Bit: Obj {
    var Stay: Bool = false
    var Bubble: Bool = false
    var Ember: Bool = false
    var Smoke: Bool = false
    var Ribbon: Bool = false
    var White: Bool = false
    var Sweat: Bool = false
    var Note: Bool = false
    var Kind: Int = 0
    var G: Double = 0
    var Z: Bool = false
    var Dust: Bool = false
    var X: Double = 0
    var Y: Double = 0
    var VX: Double = 0
    var VY: Double = 0
    var Age: Double = 0
    var Life: Double = 0
}

// 果冻：被压一下就扁，弹回来会过头，抖几下才停。S > 0 是压扁，< 0 是拉长
class Jelly: Obj {
    var S: Double = 0
    var v: Double = 0

    var Moving: Bool {
        return abs(self.S) > 0.015 || abs(self.v) > 0.3
    }

    func Hit(_ speed: Double) {
        self.v += speed
    }

    func Stop() {
        self.v = 0.0; self.S = 0.0
    }

    func Step(_ dt: Double) {
        self.v += (-430.0 * self.S - 18.0 * self.v) * dt
        self.S = max(-0.28, min(0.32, self.S + self.v * dt))
        if !self.Moving {
            self.Stop()
        }
    }
}

// 一段能站的窗口上边框。LOpen / ROpen：这一头是真正的窗口边角（不是被别的窗口挡住）
class Plat: Obj {
    static let Dock: Int = 4611686018427387904   // Mac 的 Dock 当成一个特殊的窗口
    var Id: Int = 0
    var L: Double = 0
    var R: Double = 0
    var Y: Double = 0
    var Bottom: Double = 0
    var WinL: Double = 0
    var WinR: Double = 0
    var LOpen: Bool = false
    var ROpen: Bool = false

    func Edge(_ side: Int) -> Double {
        return side > 0 ? self.R : self.L
    }

    func Open(_ side: Int) -> Bool {
        return side > 0 ? self.ROpen : self.LOpen
    }
}

// 一块屏幕的可用区域
class Zone: Obj {
    var L: Double = 0
    var R: Double = 0
    var Top: Double = 0
    var Floor: Double = 0
    var Busy: Bool = false
}

// 桌宠的动作和物理。只管数值，不碰窗口。
class Pet: Obj {
    static let HalfW: Double = 24.0
    static let Tall: Double = 32.0
    static let Gravity: Double = 320.0
    static let WalkSpeed: Double = 26.0
    static let LowDrop: Double = 90.0   // 低于这个高度直接跳下去
    var HighFall: Double = 130.0   // 摔得超过这个高度，帽子会套住身子（主程序按屏幕高度设置）
    static let Grip: Double = 34.0   // 双手扒住边沿时，脚在边沿下方多远
    var X: Double = 0
    var Y: Double = 0
    var VX: Double = 0
    var VY: Double = 0
    var Ground: Double = 0
    var Floor: Double = 0
    var Left: Double = 0
    var Right: Double = 0   // 当前位置的地面高度，以及这个高度上左右能到的范围（会跨过相连的屏幕）
    var Dragging: Bool = false
    var Calm: Bool = false
    var Shaking: Bool = false
    var Music: Bool = false   // 电脑正在放歌
    var Beat: Double = 0
    var Loud: Double = 0.5   // 走到第几拍（整数是重音），现在响还是轻
    var Phones: Double = 0   // 耳机：0 没有，0~1 正从手里拿到头上，1 戴好了
    var PhonesSide: Int = 1   // 哪只手拿出来的
    var Nod: Double = 0
    var Bounce: Double = 0   // 头比身子多沉多少，耳机又比头多沉多少

    var Loose: Bool {   // 软着动，要画得勤一点
        return self.Grooving || self.Nod != 0.0 || self.Bounce != 0.0 || self.Phones > 0.0 && self.Phones < 1.0 || self.Fond
    }
    var Grooving: Bool = false   // 正跟着节奏点头
    var wearing: Bool = false
    var free: Bool = false   // free：手头的事随时可以放下
    var noted: Int = 0
    var Grabbed: Double = 0   // 被鼠标拎着多久了

    var Puzzled: Bool {   // 拎太久：头上冒问号
        return self.Dragging && self.Grabbed > 2.0
    }
    // 窗口平台
    var Plats: [Plat] = [Plat]()
    var On: Plat!   // 正站在哪段上，null = 屏幕底部
    var Hanging: Bool = false   // 正扒在窗口侧边
    var HoldId: Int = 0   // 扒着哪个窗口
    var skipId: Int = 0
    // 多屏幕。相邻屏幕底部高度不同时，高的那块边上就是悬崖（Id 为负的平台）
    var zones: [Zone] = [Zone]()
    var cliffs: [Plat] = [Plat]()
    static let Step: Double = 10.0   // 高度差在这以内当作平地
    // 被扔出去
    static let ThrowGravity: Double = 960.0
    static let MaxThrow: Double = 1800.0
    var thrown: Bool = false
    var bounce: Double = 0
    var spinV: Double = 0
    var spinA: Double = 0
    var spun: Double = 0   // spun：这次一共翻了多少个四分之一圈
    var Dizzy: Bool = false   // 落地后晕头转向
    var DizzyT: Double = 0
    var Stars: Bool = false   // 头顶冒星星：摔到地上以后才有

    var DizzyEyes: Bool {
        return self.Dizzy || self.spun > 3.5
    }

    // 翻跟头的角度，15 度一档。spinA 的单位是四分之一圈
    var Angle: Int {
        return (Int(round2(self.spinA * 6.0)) * 15 % 360 + 360) % 360
    }

    var Sliding: Bool {
        return !self.air && !self.Hanging && !self.Dragging && self.VX != 0.0
    }
    var air: Bool = false
    var startle: Bool = false
    var lost: Bool = false
    var apex: Double = 0
    var lastFall: Double = 0
    var carried: Double = 0
    // 当前姿势（每帧平滑地靠近 t* 目标值）
    var Turn: Double = 0
    var WalkAmt: Double = 0
    var Phase: Double = 0
    var ArmL: Double = 0
    var ArmR: Double = 0
    var Eye: Double = 1.0
    var Sink: Double = 0
    var Lean: Double = 0
    var LookX: Double = 0
    var LookY: Double = 0
    // 腿：Kick 是腿悬空收起的程度，Crouch 是落地时被压下去多少（弹簧，会回弹）
    var Kick: Double = 0
    var LegPhase: Double = 0
    var Crouch: Double = 0
    // 帽子有自己的惯性：下落时离开脑袋，毛球往反方向甩再弹回来
    var HatLift: Double = 0
    var HatDown: Double = 0
    var PomX: Double = 0
    var Tilt: Double = 0
    var tHatDown: Double = 0
    var tTilt: Double = 0
    var pomV: Double = 0
    var prevX: Double = Double.nan
    var prevY: Double = 0
    var tTurn: Double = 0
    var tArmL: Double = 0
    var tArmR: Double = 0
    var tEye: Double = 1.0
    var tSink: Double = 0
    var tLean: Double = 0
    var crouchV: Double = 0
    var blink: Double = 2.0
    var walking: Bool = false
    var CursorX: Double = Double.nan
    var CursorY: Double = 0
    // 摸头：鼠标不按键，在头上来回蹭
    var Pressed: Bool = false   // 鼠标键正按着（主程序告诉它），那就不算摸
    var hatTip: Double = 0   // 仰起头来，帽檐往后抬多少
    var Fond: Bool = false
    var Happy: Bool = false   // 正在被摸（包括停手后找手的那一会儿）；Happy：眯成 ^ ^
    var handX: Double = Double.nan
    var handV: Double = 0
    var farX: Double = 0
    var sinceRub: Double = 99.0   // 手的位置、速度，这一下蹭到的最远处，多久没蹭了
    var rubDir: Int = 0
    var rubs: Int = 0   // 正往哪边蹭，连着来回了几下
    static let Stroke: Double = 7.0   // 一下至少要蹭这么远，手抖不算
    var Held: Item = Item.None
    var Hat: Int = 0   // 帽子颜色，-1 = 不戴
    var Bits: [Bit] = [Bit]()
    // 深夜提醒：Clocks 是各屏幕任务栏上时间的水平位置
    var Clocks: [Double] = [Double]()
    var Late: Bool = false
    var News: Bool = false   // 有新版本：过一阵收到一封信
    var Telling: Double = -1.0   // 不是 -1 就是正拿着信
    var Wind: Double = -1.0   // 刮了多久的风，-1 是没风
    var WindDir: Int = 1
    var Smack: Double = -1.0
    var Baffled: Double = -1.0   // 拍在脸上多久了；看不懂多久了
    var Rays: Bool = false   // 手里的东西周围有一圈放射线
    var CatchFlat: Double = 0   // 手里的东西被拍扁多少，负的是往高里弹
    var newsIn: Double = 0
    // 手里的时间照片。CardX / CardY 是中心；HasCard 手里有没有；CardSunk 下半截还插在任务栏里
    var CardX: Double = 0
    var CardY: Double = 0
    var CardW: Double = 38.0
    var CardH: Double = 18.0
    var Tap: Double = 0
    var HasCard: Bool = false
    var CardSunk: Bool = false
    var Knocking: Bool = false   // Knocking：两只手拿着，Tap 是右手抬起来准备拍的程度
    var Strain: Bool = false   // 使劲：眯眼、轻轻发颤
    var Caught: ((Fish) -> Void)! = { (f: Fish) -> Void in

    }   // 钓到一条，记进图鉴
    var Snap: ((Double) -> Void)!   // 主程序来截图，参数是时间的水平位置
    var sliding: Bool = false
    var tTap: Double = 0
    var WipeSide: Int = 0   // 正在用哪边的手抹额头（0 = 没在抹）
    var Wipe: Double = 0   // 手抹到哪了：0 在额头另一头，1 回到自己这边
    var Drops: Int = 0   // 哪边额角挂着冷汗（0 = 没有）

    var CardHeld: Double {   // 胸前，露出整张脸和脚
        return self.CardH / 2.0 - 22.0
    }
    var nudgeIn: Double = 60.0   // 还有多少秒该提醒一次
    var gazeX: Double = 0
    var gazeY: Double = 0   // 不为 0 时盯着某个方向看
    // 睡觉：Lie 躺倒的程度，Cover 被子拉上来的程度，都是 0~1。BedSide 是头朝哪边
    // Bed / Lamp 是床和台灯拿出来的进度（0 = 还没拿出来，1 = 摆好了），Rise 是站到床上有多高
    var Lie: Double = 0
    var Cover: Double = 0
    var Bed: Double = 0
    var Lamp: Double = 0
    var Rise: Double = 0
    var Breath: Double = 0
    var Soft: Jelly! = Jelly()
    var BedSoft: Jelly! = Jelly()
    var LampSoft: Jelly! = Jelly()   // 它自己、床、台灯
    var BedOff: Double = 0   // 床的中心离它多远：床摆在旁边，跳上去以后就是 0
    var LampOn: Bool = false
    var BedSide: Int = -1

    var InBed: Bool {
        return self.Lie > 0.0 || self.Cover > 0.0 || self.Bed > 0.0 || self.Lamp > 0.0 || self.Rise > 0.0
    }

    static func Part(_ v: Double, _ full: Double) -> Bool {
        return v > 0.0 && v < full
    }

    var Tucking: Bool {
        return Pet.Part(self.Lie, 1.0) || Pet.Part(self.Cover, 1.0) || Pet.Part(self.Bed, 1.0) || Pet.Part(self.Lamp, 1.0) || self.Rise > 0.0 && self.Rise != Pet.Mattress || self.InBed && (self.Soft.Moving || self.BedSoft.Moving || self.LampSoft.Moving) || self.sliding || self.reeling || self.Bam >= 0.0 || self.Loosed && self.sledHops < 3 || self.SledPuff >= 0.0 || self.Strain || self.Tap > 0.0 || self.WipeSide != 0
    }
    var tLie: Double = 0
    var tCover: Double = 0
    var tBed: Double = 0
    var tLamp: Double = 0
    var tRise: Double = 0
    static let BedHead: Double = 72.0
    static let BedFoot: Double = 40.0   // 床（连台灯）从床中心往头、往脚各伸出多远
    static let BedAway: Double = 66.0   // 床摆在旁边多远
    static let Mattress: Double = 14.0   // 床垫有多高
    // 写代码：Lap 键盘拿出来的进度，LapOpen 终端窗口展开多少，LapText 敲了多少个字，LapTime 当前画面显示了多久。从 BedSide 那边拿出来，摆在面前
    var Lap: Double = 0
    var LapOpen: Double = 0
    var LapText: Double = 0
    var LapTime: Double = 0
    var Toe: Int = 0
    var ToeUp: Int = 0   // 哪边的脚在打拍子（0 = 没有），脚抬多高
    var Stow: Double = 0   // 窗口往手里收了多少
    var LapShow: Int = 0   // 窗口里是什么：0 代码，1 敲命令，2 失败，3 进度条，4 成功
    var Thought: Double = -1.0
    var Idea: Double = -1.0   // 想了多久、有主意多久了，-1 没有。泡泡在 ThoughtSide 那边
    var ThoughtSide: Int = 1
    var LapBar: Double = 0   // 进度条走了多少，0~1
    var tLap: Double = 0
    var codeIn: Double = 90.0
    var snowIn: Double = 1200.0   // codeIn / snowIn：还有多久才可能再写代码 / 堆雪人
    // 钓鱼：站着朝 BedSide 那边甩竿。Both 是另一只手伸过来帮忙握竿的程度
    var Both: Double = 0
    var Rod: Double = 0
    var RodAngle: Double = 0
    var RodBend: Double = 0   // Rod 鱼竿拿出来多少，RodAngle 抬多高（度），RodBend 竿尖往下弯多少度
    var RodRest: Bool = false   // 鱼竿插在旁边（两只手要抱鱼）
    var Line: Int = 0   // 线：0 收着，1 连着浮漂，2 连着鱼
    var BobX: Double = 0
    var BobY: Double = 0
    var Pool: Double = 0
    var Ring: Double = 9.0   // 浮漂的位置，水面展开多少，上一圈水纹过了多久
    var Sunk: Bool = false   // 浮漂被拖下水了
    var Catch: Fish!   // 钓上来的东西
    var CatchX: Double = 0
    var CatchY: Double = 0   // 它的中心
    var Hop: Double = 0   // 举着鱼蹦起来有多高（水面和鱼竿留在地上）
    var Speechless: Double = -1.0   // 钓到垃圾，无语了多久，-1 没有
    var CatchTurn: Int = 0
    var Flop: Int = 0   // 转了几个四分之一圈，正往哪边扭
    var CatchSize: Double = 1.0
    var Shine: Double = -1.0   // 收起来时越来越小；举起来闪了多久，-1 是没在闪
    var Holding: Bool = false   // 抱在胸前
    var Tuck: Int = 0   // 正往哪边的口袋里收，0 是没在收
    var CatchBack: Bool = false   // 快收进去了，画在身子后面
    var TuckNear: Double = 0
    var TuckFar: Double = 0
    var TuckX: Double = 0   // 两只手的高度：靠外那只在身子侧面，另一只伸到身前（TuckX 是它在哪，大于 12 就还在原来那边举着）
    static let PoolX: Double = 80.0   // 水面中心离它多远
    var Wish: Fish! = nil   // 指定下一条钓到什么（试看用）
    var OddT: Double = -1.0
    var OddA: Double = 0   // 不是 -1 就是正在演古怪的上岸动画；OddA 转了多少度
    var Glow: Bool = false   // 这一条是炫彩的
    var GlowChance: Double = 0.01
    var Glitch: Bool = false   // 水面也坏掉了
    var reeling: Bool = false
    var tBoth: Double = 0
    var fishIn: Double = 240.0
    var roastIn: Double = 420.0
    var lately: [Fish] = [Fish]()   // 最近钓过的，先不重复
    // 烤棉花糖：火堆在 BedSide 那边。Logs 木头摆好的进度，Fire 火有多旺，Stick 树枝拿出来没有，Tip 是棉花糖的中心（X 朝火那边为正）
    var Logs: Double = 0
    var Fire: Double = 0
    var FireT: Double = 0
    var Stick: Double = 0
    var TipX: Double = 0
    var TipY: Double = 0
    var Roast: Double = 0
    var Out: Double = -1.0   // Roast 0 生的 ~ 4 焦的，Out 收走时那团烟过了多久
    var Twig: Double = 0
    var TwigX: Double = 0
    var TwigY: Double = 0
    var TwigTurn: Double = 0   // 抽出来的树枝：Twig 有多长，朝里那头在哪，往上翘多少度
    var Broke: Double = -1.0   // 心碎了多久，-1 没有
    var Bites: Int = 0   // 棉花糖还剩几口
    var Ablaze: Bool = false
    var Flip: Bool = false
    var AtMouth: Bool = false   // 着火了，翻过面了，拿在手里了
    static let FireX: Double = 54.0
    var emberIn: Double = 0
    // 看书：Chair 椅子在不在，Poof 椅子出现或收走时那团烟过了多久，Book 书拿出来多少，PageT 翻页翻到哪了（-1 没在翻），Lens 单片眼镜戴上多少，Glint 镜片反光多久了
    var Chair: Bool = false
    var Poof: Double = -1.0
    var Book: Double = 0
    var PageT: Double = -1.0
    var Lens: Double = 0
    var Glint: Double = -1.0
    var LensX: Double = 0
    var LensY: Double = 0
    var PawX: Double = 0
    var PawY: Double = 0   // 眼镜离眼睛多远（格），右手在哪
    var Paw: Bool = false
    var Pocket: Bool = false
    var LensOn: Bool = false   // 右手单独画；正在口袋里掏；戴好了（那只眼睛看起来大一圈）
    var BookBack: Bool = false
    var Turning: Double = 0   // 书拿反了；转书转到哪了，0~1
    var Dent: Double = 0   // 坐垫被压下去多少
    var Subject: Int = -1   // 0 一定拿数学书，1 一定拿编程书，-1 随便拿
    var Study: Double = 0.0   // 隔几秒冒一个气泡，0 就是平常的速度（一共看一分钟左右）
    var readIn: Double = 600.0
    // 滑雪橇：Skates 踩着雪橇，Push 发力的幅度，bonk 撞上了哪边的墙
    var Skates: Bool = false
    // 撞飞的雪橇：在屏幕上的位置、转了多少度。落地弹两下，躺在那儿，等它爬起来再收走
    var Loosed: Bool = false
    var Bam: Double = -1.0
    var BamX: Double = 0
    var BamY: Double = 0   // 撞墙那一下的星芒过了多久，在哪
    var SledX: Double = 0
    var SledY: Double = 0
    var SledA: Double = 0
    var SledPuff: Double = -1.0
    var sledVX: Double = 0
    var sledVY: Double = 0
    var sledSpin: Double = 0
    var sledFloor: Double = 0
    var sledHops: Int = 0
    var wasX: Double = 0
    var wasY: Double = 0
    // 从屏幕边上进来：Shift 是画出来的样子比真正的位置偏出去多少，Door 是只能在哪块屏幕里露面，都没有时是 0 和 null
    var Shift: Double = 0
    var Door: Zone!
    var Coming: Bool = false
    var walls: Int = 0   // 哪块屏幕能去变过几次

    var SledTop: Double {   // 斜着的时候抬高一点，两头不插进地里
        return min(self.SledY, self.sledFloor - 27.0 * abs(sin(self.SledA * Double.pi / 180.0)))
    }
    var Push: Double = 0

    var SledDir: Int {   // 雪橇头朝哪边（撞翻时脑袋正好朝反方向倒）
        return -self.BedSide
    }
    var skating: Bool = false
    var bonk: Int = 0
    var pomPull: Double = 0
    var tPush: Double = 0
    var lieRate: Double = 10.0
    static let TopSpeed: Double = 380.0
    var HatSnow: Double = 0   // 帽子上积了多少雪，0~1
    var Globe: SnowGlobe!
    var Litters: [Litter] = [Litter]()
    static let MaxLitter: Int = 3
    var Scene: SnowScene!
    var Building: Bool = false
    var SnowmanLife: Double = 180.0
    var rnd: Random!
    var act: Routine! { didSet { oldValue?.cancel() } }
    var dt: Double = 0
    var done: Int = 0
    var greeted: Bool = false

    init(_ seed: Int) {
        super.init()
        self.rnd = Random(seed)
    }

    var Airborne: Bool {
        return !self.Hanging && (self.air || self.VY < 0.0)
    }

    // ---------- 外部触发 ----------
    func Do(_ what: String) {
        self.Interrupt()
        self.spun = 0.0
        var a: Body! = nil
        switch what {
        case "snow":
            self.Scene = nil
            if self.Globe != nil && self.Globe.Bundle {
                self.Globe = nil
            }
            a = go { try self.BuildSnowman() }
        case "walk":
            a = go { try self.Stroll() }
        case "climb":
            a = self.Explore()
        case "cross":
            a = go { try self.Cross() }
        case "clock":
            a = go { try self.Nudge() }
        case "skate":
            a = go { try self.Skate() }
        case "jump":
            a = go { try self.Jumps(3) }
        case "sleep":
            a = go { try self.Sleep(40.0) }
        case "wave":
            a = go { try self.Wave() }
        case "listen":
            a = go { try self.Listen(14.0, true) }
        case "code":
            a = go { try self.Code() }
        case "fish":
            a = go { try self.GoFishing() }
        case "roast":
            a = go { try self.Roasting() }
        case "read":
            a = go { try self.Reading() }
        case "news":
            a = go { try self.Tell() }
        case "party":
            a = go { try self.Fireworks() }
        default: break
        }
        self.act = Routine(go { try self.AfterLanding(a) })
    }

    func AfterLanding(_ a: Body!) throws {
        while self.Airborne {
            try tick()
        }
        try a()
    }

    func Interrupt() {
        if self.Building && self.Scene != nil {
            self.Scene.StartMelt()
        }
        self.Building = false
        self.CutShort()
        if self.Cake != nil {
            self.Cake.Clear()   // 烟花筒收走，已经飞上天的让它放完
        }
        self.act = nil
        self.free = false
        if self.Hanging {
            self.LetGo()
        }
        if !self.air {
            self.VX = 0.0
        }
        if self.On != nil && self.On.Id < 0 {
            self.On = nil
        }
        self.tHatDown = 0.0
        self.Bits.RemoveAll({ (b: Bit) -> Bool in b.Z || b.Ribbon || b.Ember || b.Smoke || b.Bubble })   // 被叫醒，zzz 立刻消失
        self.lieRate = 10.0
        self.Lamp = 0.0; self.Bed = 0.0; self.Cover = 0.0
        self.LampOn = false
        self.Soft.Stop()
        self.BedSoft.Stop()
        self.LampSoft.Stop()   // 床和灯也立刻收走，人很快翻身起来
        self.Rest()
    }

    func Poke() {
        if self.Building {
            self.Hearts(3)
            return
        }
        self.Interrupt()
        self.spun = 0.0
        self.act = Routine(go { try self.AfterLanding(go { try self.Petted() }) })
    }

    func Grab() {
        self.Interrupt()
        self.spun = 0.0
        self.X += self.Shift
        self.Shift = 0.0
        self.Door = nil
        self.Dragging = true
        self.Grabbed = 0.0
        self.VY = 0.0; self.VX = 0.0
        self.On = nil
        self.thrown = false; self.startle = false; self.lost = false; self.air = false
        self.Settle()
    }

    func Drop(_ vx: Double, _ vy: Double) {
        self.Dragging = false
        self.air = true
        self.apex = self.Y
        self.VX = max(-Pet.MaxThrow, min(Pet.MaxThrow, vx))
        self.VY = max(-Pet.MaxThrow, min(Pet.MaxThrow, vy))
        var speed: Double = sqrt(self.VX * self.VX + self.VY * self.VY)
        self.thrown = true
        self.lastFall = 0.0
        self.spun = 0.0
        self.bounce = speed > 400.0 ? 0.45 : 0.0   // 直直放手不弹，甩出去才弹
        self.spinA = 0.0
        self.spinV = speed > 500.0 && abs(self.VX) > 150.0 ? Double(sgn(self.VX)) * max(3.0, min(9.0, abs(self.VX) / 160.0)) : 0.0
        self.act = Routine(go { try self.Landing() })
    }

    func Rest() {
        self.walking = false
        self.Coming = false
        self.Held = Item.None
        self.tArmR = 0.0; self.tArmL = 0.0
        self.tEye = 1.0
        self.tSink = 0.0
        self.tLean = 0.0
        self.tTilt = 0.0
        self.Stars = false; self.Dizzy = false; self.Shaking = false
        self.gazeY = 0.0; self.gazeX = 0.0
        self.tRise = 0.0; self.tLamp = 0.0; self.tBed = 0.0; self.tCover = 0.0; self.tLie = 0.0
        self.Grooving = false
        self.Bounce = 0.0; self.Nod = 0.0
        self.Phones = self.wearing ? 1.0 : 0.0
        self.Loosed = false; self.Skates = false; self.skating = false
        self.Bam = -1.0; self.SledPuff = -1.0
        self.pomPull = 0.0; self.tPush = 0.0
        self.Strain = false; self.sliding = false; self.Knocking = false; self.CardSunk = false; self.HasCard = false
        self.tTap = 0.0; self.Tap = 0.0
        self.WipeSide = 0
        self.Drops = 0
        self.Happy = false; self.Fond = false
        self.hatTip = 0.0
        self.Match = 0.0
        self.Grime = 0.0
        self.Shiver = -1.0; self.Wonder = -1.0
        self.ArmOut = 0.0
        self.Wince = 0
        self.BookBack = false; self.LensOn = false; self.Pocket = false; self.Paw = false; self.Chair = false
        self.Turning = 0.0; self.Dent = 0.0; self.Lens = 0.0; self.Book = 0.0
        self.Glint = -1.0; self.PageT = -1.0; self.Poof = -1.0
        self.Roast = 0.0; self.Twig = 0.0; self.Stick = 0.0; self.Fire = 0.0; self.Logs = 0.0
        self.Broke = -1.0
        self.Out = -1.0
        self.Bites = 0
        self.AtMouth = false; self.Flip = false; self.Ablaze = false
        self.Stow = 0.0; self.LapBar = 0.0; self.LapText = 0.0; self.LapOpen = 0.0; self.tLap = 0.0; self.Lap = 0.0
        self.Idea = -1.0; self.Thought = -1.0
        self.ToeUp = 0; self.Toe = 0
        self.LapShow = 0
        self.OddT = -1.0
        self.Glow = false; self.Glitch = false
        self.Pool = 0.0; self.Rod = 0.0; self.tBoth = 0.0; self.Both = 0.0
        self.Line = 0
        self.Catch = nil
        self.reeling = false; self.Holding = false; self.Sunk = false; self.RodRest = false
        self.Flop = 0; self.CatchTurn = 0
        self.CatchSize = 1.0
        self.Speechless = -1.0; self.Shine = -1.0
        self.Hop = 0.0
        self.Baffled = -1.0; self.Smack = -1.0; self.Wind = -1.0; self.Telling = -1.0
        self.CatchFlat = 0.0
        self.Rays = false
        self.Tuck = 0
        self.CatchBack = false
    }

    // ---------- 每帧 ----------
    func Update(_ step: Double) {
        self.dt = step
        self.Grabbed = self.Dragging ? self.Grabbed + self.dt : 0.0
        self.Sense()
        self.Feel()
        self.Welcome()
        if !self.Dragging {
            self.Footing()   // 先确认脚下还在，再继续动作
            if self.free && self.Music && !self.wearing && !self.Airborne && self.VX == 0.0 && self.greeted {
                self.Interrupt()
                self.act = Routine(go { try self.Listen(20.0, false) })
            }
            if self.rubs >= 3 && !self.Fond && self.Pettable {
                var nod: Double = self.Nod
                self.Interrupt()
                self.spun = 0.0
                self.Nod = nod
                self.act = Routine(go { try self.Stroked() })
            }
            if self.act == nil || !self.act.MoveNext() {
                self.Rest()
                self.act = Routine((self.Airborne ? go { try self.Landing() } : self.Next()))
            }
            self.Physics()
            self.Footing()
        } else {
            self.tArmR = 0.34; self.tArmL = 0.34
            self.tEye = 1.25
            self.Phase += self.dt * 14.0
        }
        if !self.Coming {
            self.Shift = self.Toward(self.Shift, 0.0, 200.0)   // 进来的半路被打断：剩下的一小段直接滑进来
        }
        if self.Door != nil && self.Shift == 0.0 && !self.Coming && !(self.Airborne && self.Y < self.Door.Top + 70.0) {
            self.Door = nil
        }
        self.Turn = self.Ease(self.Turn, self.tTurn, 9.0)
        self.WalkAmt = self.Ease(self.WalkAmt, self.walking || self.Dragging ? 1.0 : 0.0, 14.0)
        self.ArmL = self.Ease(self.ArmL, self.tArmL, 14.0)
        self.ArmR = self.Ease(self.ArmR, self.tArmR, 14.0)
        self.Sink = self.Ease(self.Sink, self.tSink, 6.0)
        self.Lean = self.Ease(self.Lean, self.tLean, 8.0)
        self.Tilt = self.Ease(self.Tilt, self.tTilt, 14.0)
        self.HatDown = self.Ease(self.HatDown, self.tHatDown, 24.0)
        self.Lie = self.Toward(self.Lie, self.tLie, self.lieRate)
        self.Cover = self.Toward(self.Cover, self.tCover, 3.0)
        self.Bed = self.Toward(self.Bed, self.tBed, 2.8)
        self.Lamp = self.Toward(self.Lamp, self.tLamp, 3.2)
        self.Rise = self.Toward(self.Rise, self.tRise, self.Bed > 0.0 ? 45.0 : 160.0)
        self.Lap = self.Toward(self.Lap, self.tLap, 3.6)
        self.LapTime += self.dt
        if self.Thought >= 0.0 {
            self.Thought += self.dt
        }
        if self.Idea >= 0.0 {
            self.Idea += self.dt
        }
        self.codeIn -= self.dt
        self.snowIn -= self.dt
        self.fishIn -= self.dt
        self.roastIn -= self.dt
        self.Ring += self.dt
        self.Both = self.Toward(self.Both, self.tBoth, 9.0)
        self.Soft.Step(self.dt)
        self.BedSoft.Step(self.dt)
        self.LampSoft.Step(self.dt)
        self.Breath += self.dt
        self.Tap = self.Toward(self.Tap, self.tTap, 16.0)
        self.Push = self.Ease(self.Push, self.tPush, 16.0)
        self.blink -= self.dt
        if self.blink < -0.12 {
            self.blink = 1.5 + self.rnd.NextDouble() * 4.0
        }
        self.Eye = self.Ease(self.Eye, self.blink < 0.0 ? min(0.15, self.tEye) : self.tEye, 28.0)
        if self.spinV == 0.0 && self.spinA != 0.0 {
            self.spinA -= Double(sgn(self.spinA)) * min(abs(self.spinA), 10.0 * self.dt)
        }
        self.crouchV += (-170.0 * self.Crouch - 18.0 * self.crouchV) * self.dt
        self.Crouch += self.crouchV * self.dt
        var reach: Bool = !self.Dragging && self.VY > 0.0 && self.Ground - self.Y < self.VY * 0.1   // 马上着地：腿伸直去够地面
        var loose: Bool = !self.Dragging && self.Airborne && (self.thrown || self.VY > 60.0)
        self.Kick = self.Ease(self.Kick, loose && !reach ? 1.0 : 0.0, 22.0)
        self.LegPhase += self.dt * 2.4
        var lx: Double = 0.0
        var ly: Double = 0.0
        if !self.CursorX.isNaN && !self.walking && !self.Building && !self.Dizzy && !self.Happy && self.tEye > 0.6 {
            var dx: Double = self.CursorX - self.X
            var dy: Double = self.CursorY - (self.Y - 26.0)
            var d: Double = sqrt(dx * dx + dy * dy)
            if d < 220.0 && d > 1.0 {
                lx = dx / d
                ly = dy / d
            }
        }
        if self.gazeX != 0.0 || self.gazeY != 0.0 {
            lx = self.gazeX
            ly = self.gazeY
        }
        self.newsIn = self.News ? self.newsIn - self.dt : 0.0
        self.nudgeIn = self.Late ? self.nudgeIn - self.dt : max(self.nudgeIn, 60.0)
        self.LookX = self.Ease(self.LookX, lx, 8.0)
        self.LookY = self.Ease(self.LookY, ly, 8.0)
        self.HatPhysics()
        var beat: Int = Int(floor(self.Beat))
        if beat != self.noted {
            self.noted = beat
            if self.wearing && (self.Music || self.Grooving) && !self.InBed && !self.Dragging && !self.Airborne && beat % (self.Grooving ? 3 : 8) == 0 {
                var s: Int = beat % 2 == 0 ? 1 : -1
                self.Bits.Add(with(Bit()) { o in o.Note = true; o.Kind = self.rnd.Next(2); o.X = Double(s * (20 + self.rnd.Next(4))); o.Y = -46.0; o.VX = Double(s * 4); o.VY = -13.0; o.Life = 1.7 })
            }
        }
        self.Embers()
        if self.Cake != nil {
            self.Cake.Update(self.dt)
            if self.Cake.Gone {
                self.Cake = nil
            }
        }
        self.fireIn -= self.dt
        self.FlySled()
        for b in self.Bits {
            if b.Stay {
                b.X -= self.X + self.Shift - self.wasX
                b.Y -= self.Y - self.wasY
            }
        }
        self.wasX = self.X + self.Shift
        self.wasY = self.Y
        for b in self.Bits {
            b.Age += self.dt
            b.VY += b.G * self.dt
            if b.Ribbon {
                b.VY = min(b.VY, Double(26 + b.Kind * 3))
                b.VX *= 1.0 - min(1.0, 2.2 * self.dt)
            }
            b.X += b.VX * self.dt
            b.Y += b.VY * self.dt
        }
        self.Bits.RemoveAll({ (b: Bit) -> Bool in b.Age > b.Life || (b.Dust || b.Ribbon) && b.G > 0.0 && b.VY > 0.0 && b.Y > -1.0 })   // 雪粒落地就没了
        if self.Scene != nil {
            self.Scene.Update(self.dt)
            if self.Scene.Gone {
                self.Scene = nil
            }
        }
        self.Props()
        var snowed: Bool = self.Scene != nil && self.Scene.Fall > 0.1 && !self.Dragging && abs(self.X - self.Scene.X) < SnowScene.HalfW - 10.0 && self.Y <= self.Scene.Ground + 1.0 && self.Y > self.Scene.Ground - 70.0
        self.HatSnow = max(0.0, min(1.0, self.HatSnow + self.dt * (snowed ? 0.06 * (0.4 + self.Scene.Fall) : -0.025)))
    }

    // ---------- 雪景和雪花球：也会站在窗口上、跟着窗口走、没了支撑就掉下去 ----------
    func Props() {
        for l in self.Litters {
            self.Tumble(l)
        }
        self.Litters.RemoveAll({ (l: Litter) -> Bool in l.Gone })
        if self.Globe != nil {
            var g: SnowGlobe! = self.Globe
            g.Swirl = max(0.25, g.Swirl - self.dt * 0.5)
            g.Phase += self.dt * g.Swirl * 4.0
            if !g.Held {
                g.Support = self.Rest(g.X, &g.Y, &g.VY, g.Support)
            } else {
                g.VY = 0.0
            }
            if g.Bundle {
                g.Sway = self.Ease(g.Sway, 0.0, 7.0)
                var down: Bool = !g.Held && g.VY == 0.0 && (g.Support != 0 || g.Y > self.FloorAt(g.X, g.Y) - 3.0)
                g.Open = down ? g.Open + self.dt : 0.0
                if g.Open > 0.36 {
                    self.Unwrap()
                }
            }
        }
        if self.Scene != nil && !self.Building {
            var y: Double = self.Scene.Ground
            var vy: Double = self.Scene.VY
            var was: Int = self.Scene.Support
            var at: Double = self.Scene.X + SnowScene.ManX
            self.Scene.Support = self.Rest(at, &y, &vy, was)
            if y != self.Scene.Ground {
                self.Scene.Dirty = true
            }
            if self.Scene.VY > 0.0 && vy == 0.0 {
                self.Scene.Burst(SnowScene.ManX, -4.0, 14)
                self.Scene.Wobble = 0.5
            }
            self.Scene.Ground = y
            self.Scene.VY = vy
            var p: Plat! = self.Scene.Support != 0 ? self.Under(self.Scene.Support, at) : nil
            self.Scene.ClipL = p != nil ? p.L - self.Scene.X : -Double.greatestFiniteMagnitude
            self.Scene.ClipR = p != nil ? p.R - self.Scene.X : Double.greatestFiniteMagnitude
        }
    }

    // 杂物：抛出去、弹两下、滑一小段停住，过一会儿噗的一下没了
    func Toss(_ f: Fish!, _ x: Double, _ y: Double, _ dir: Int) {
        if self.Litters.Count >= Pet.MaxLitter {
            self.Litters.RemoveAt(0)
        }
        self.Litters.Add(with(Litter()) { o in o.F = f; o.X = x; o.Y = y; o.VX = Double(dir) * (150.0 + self.rnd.NextDouble() * 60.0); o.VY = -290.0 - self.rnd.NextDouble() * 50.0; o.Spin = Double(dir) * (420.0 + self.rnd.NextDouble() * 240.0); o.Flip = self.BedSide < 0; o.Skip = self.On != nil && self.On.Id > 0 ? self.On.Id : 0 })
    }

    func Tumble(_ l: Litter!) {
        l.Life += self.dt
        if l.Down || l.Puff >= 0 {
            l.Age += self.dt
        }
        if l.Down {
            var p: Plat! = l.Support != 0 ? self.Under(l.Support, l.X) : nil
            var ground: Double = p != nil ? p.Y : self.FloorAt(l.X, l.Y)
            if p == nil && (l.Support != 0 || l.Y + l.Low < ground - 3.0) {
                l.Down = false
                l.Support = 0
                l.Spin = l.VX < 0.0 ? -200.0 : 200.0
            } else {
                var flat: Double = round2(l.Turn / 90.0) * 90.0   // 倒向最近的一面
                l.Turn = self.Toward(l.Turn, flat, 420.0)
                l.VX = self.Toward(l.VX, 0.0, 240.0)
                self.Slide(l)
                l.Y = ground - l.Low
                return
            }
        }
        l.Turn += l.Spin * self.dt
        var old: Double = l.Y + l.Low
        l.VY += Pet.ThrowGravity * self.dt
        l.Y += l.VY * self.dt
        self.Slide(l)
        var floor: Double = self.FloorAt(l.X, l.Y)
        var bottom: Double = l.Y + l.Low
        if l.VY < 0.0 {
            if bottom > floor {
                l.Y = floor - l.Low
            }
            return
        }
        var best: Plat! = nil
        for q in self.Plats {
            if q.Id != l.Skip && q.Y >= old - 3.0 && q.Y < floor && l.X > q.L && l.X < q.R && (best == nil || q.Y < best.Y) {
                best = q
            }
        }
        var land: Double = best != nil ? best.Y : floor
        if bottom < land {
            return
        }
        l.Y = land - l.Low
        if l.F.Odd == 3 {
            l.VY = 0.0; l.VX = 0.0
            l.Turn = 0.0; l.Spin = 0.0
            l.Skip = 0
            l.Down = true
            l.Y = land - l.Low
            l.Support = best != nil ? best.Id : 0
            return
        }
        l.VX *= 0.6
        if l.VY > 130.0 {
            l.VY = -min(230.0, l.VY * 0.34)
            l.Spin *= 0.55
            return
        }
        l.VY = 0.0
        l.Spin = 0.0
        l.Skip = 0
        l.Down = true
        l.Support = best != nil ? best.Id : 0
    }

    // 横着走一步，碰到屏幕边就弹回来
    func Slide(_ l: Litter!) {
        var x: Double = l.X + l.VX * self.dt
        var edge: Double = x + (l.VX < 0.0 ? -11.0 : 11.0)
        if l.VX != 0.0 && self.ZoneAt(edge, l.Y + l.Low) == nil && self.ZoneAt(l.X, l.Y + l.Low) != nil {
            l.VX *= -0.4
            l.Spin *= -0.5
        } else {
            l.X = x
        }
    }

    func Under(_ id: Int, _ x: Double) -> Plat! {
        return self.Plats.Find({ (p: Plat) -> Bool in p.Id == id && x > p.L - 4.0 && x < p.R + 4.0 })
    }

    func Rest(_ x: Double, _ y: inout Double, _ vy: inout Double, _ id: Int) -> Int {
        var p: Plat! = id != 0 ? self.Under(id, x) : nil
        if p != nil {
            y = p.Y
            vy = 0.0
            return id
        }
        var floor: Double = self.FloorAt(x, y)
        if id == 0 && vy == 0.0 && y > floor - 3.0 {
            y = floor
            return 0
        }
        var old: Double = y
        vy += Pet.ThrowGravity * self.dt
        y += vy * self.dt
        var best: Plat! = nil
        for q in self.Plats {
            if q.Y >= old - 0.01 && q.Y < floor && x > q.L && x < q.R && (best == nil || q.Y < best.Y) {
                best = q
            }
        }
        var land: Double = best != nil ? best.Y : floor
        if y < land {
            return 0
        }
        y = land
        vy = 0.0
        return best != nil ? best.Id : 0
    }

    var CanPack: Bool {
        return self.Scene != nil && !self.Building && self.Scene.Life > 0.0 && self.Scene.Melt < 0.0 && self.Globe == nil
    }

    var CanUnpack: Bool {
        return self.Globe != nil && !self.Globe.Bundle && self.Scene == nil && !self.Globe.Held
    }

    // 拖雪人：裹成包袱拎走
    func Lift() {
        if !self.CanPack {
            return
        }
        self.Pack0(true)
        self.Globe.Held = true
    }

    // 包袱落地打开，雪人一层一层冒出来
    func Unwrap() {
        var g: SnowGlobe! = self.Globe
        self.Globe = nil
        if self.Building || self.Scene != nil {
            return
        }
        self.Scene = with(SnowScene(g.X - SnowScene.ManX, g.Y, self.rnd)) { o in o.HatKind = g.HatKind; o.ScarfKind = g.ScarfKind; o.Support = g.Support }
        self.Scene.Grow(max(60.0, g.Life), g.Fall)
    }

    func Pack() {
        if self.CanPack {
            self.Pack0(false)
        }
    }

    func Pack0(_ bundle: Bool) {
        self.Globe = with(SnowGlobe()) { o in o.Bundle = bundle; o.Life = self.Scene.Life; o.Fall = self.Scene.Build >= 0.0 ? 0.0 : self.Scene.Fall; o.X = self.Scene.X + SnowScene.ManX; o.Y = self.Scene.Ground; o.Support = self.Scene.Support; o.Swirl = 3.0; o.HatKind = self.Scene.HatKind; o.ScarfKind = self.Scene.ScarfKind }
        self.Scene = nil
    }

    func Unpack() {
        if !self.CanUnpack {
            return
        }
        self.Scene = with(SnowScene(self.Globe.X - SnowScene.ManX, self.Globe.Y, self.rnd)) { o in o.HatKind = self.Globe.HatKind; o.ScarfKind = self.Globe.ScarfKind; o.Support = self.Globe.Support; o.VY = self.Globe.VY }
        self.Scene.Finish()
        self.Globe = nil
    }

    func DragGlobe(_ x: Double, _ y: Double) {
        self.Globe.Swirl = min(4.0, self.Globe.Swirl + (abs(x - self.Globe.X) + abs(y - self.Globe.Y)) * 0.02)
        self.Globe.Sway = max(-8.0, min(8.0, self.Globe.Sway - (x - self.Globe.X) * 0.25))
        self.Globe.Held = true
        self.Globe.Support = 0
        self.Globe.X = x
        self.Globe.Y = min(y, self.FloorAt(x, y))
    }

    // 需要盯着的窗口
    func Watched() -> Set<Int> {
        var ids: Set<Int> = Set<Int>()
        if self.On != nil {
            ids.Add(self.On.Id)
        }
        ids.Add(self.HoldId)
        if self.Globe != nil {
            ids.Add(self.Globe.Support)
        }
        for l in self.Litters {
            ids.Add(l.Support)
        }
        if self.Scene != nil {
            ids.Add(self.Scene.Support)
        }
        ids.RemoveWhere({ (i: Int) -> Bool in i <= 0 })
        return ids
    }

    func HatPhysics() {
        if self.prevX.isNaN {
            self.prevX = self.X + self.Shift
            self.prevY = self.Y
        }
        var y: Double = self.Y - self.Rise - self.Hop
        var vx: Double = (self.X + self.Shift - self.prevX) / self.dt
        var vy: Double = (y - self.prevY) / self.dt
        self.prevX = self.X + self.Shift
        self.prevY = y
        self.HatLift = self.Ease(self.HatLift, self.Lie > 0.3 ? 0.0 : max(self.WipeSide != 0 ? 4.4 : self.hatTip, min(9.0, vy * 0.04)), 10.0)
        var pull: Double = max(-4.0, min(4.0, -vx * 0.05)) + (self.Lie > 0.5 ? Double(self.BedSide * 3) : 0.0) + self.pomPull   // 躺下后毛球往地面垂
        self.pomV += (260.0 * (pull - self.PomX) - 9.0 * self.pomV) * self.dt
        self.PomX = max(-6.0, min(6.0, self.PomX + self.pomV * self.dt))
    }

    func Toward(_ v: Double, _ target: Double, _ rate: Double) -> Double {
        return v < target ? min(target, v + rate * self.dt) : max(target, v - rate * self.dt)
    }

    func Ease(_ v: Double, _ target: Double, _ rate: Double) -> Double {
        return v + (target - v) * min(1.0, rate * self.dt)
    }

    // ---------- 屏幕 ----------
    func SetZones(_ list: [Zone]) {
        var same: Bool = list.Count == self.zones.Count
        do {
            var i: Int = 0
            while same && i < list.Count {
                same = list[i].Busy == self.zones[i].Busy
                i += 1
            }
        }
        if !same {
            self.walls += 1
        }
        self.zones = list
        self.cliffs.Clear()
        do {
            var i: Int = 0
            while i < list.Count {
                var z: Zone! = list[i]
                var a: Zone! = self.Beside(z, -1)
                var b: Zone! = self.Beside(z, 1)
                var c: Plat! = with(Plat()) { o in o.Id = -1 - i; o.L = z.L; o.R = z.R; o.Y = z.Floor; o.WinL = z.L; o.WinR = z.R; o.LOpen = a != nil && a.Floor > z.Floor + Pet.Step; o.ROpen = b != nil && b.Floor > z.Floor + Pet.Step }
                if c.LOpen {
                    c.Bottom = a.Floor + 50.0
                }
                if c.ROpen {
                    c.Bottom = max(c.Bottom, b.Floor + 50.0)
                }
                self.cliffs.Add(c)
                i += 1
            }
        }
        if self.On != nil && self.On.Id < 0 {
            var id: Int = self.On.Id
            self.On = self.cliffs.Find({ (c: Plat) -> Bool in c.Id == id })
        }
        if self.Scene != nil && !self.Building {
            var x: Double = self.Seen(self.Scene.X + SnowScene.ManX) - SnowScene.ManX
            if x != self.Scene.X {
                self.Scene.X = x
                self.Scene.Dirty = true
            }
        }
        if self.Globe != nil && !self.Globe.Held {
            self.Globe.X = self.Seen(self.Globe.X)
        }
        for l in self.Litters {
            l.X = self.Seen(l.X)
        }
        self.Sense()
        if self.Dragging && self.Y > self.Floor {
            self.Y = self.Floor
        }
    }

    // 屏幕拔掉或变小了：把留在外面的东西挪回最近的屏幕里
    func Seen(_ x: Double) -> Double {
        var best: Double = x
        var near: Double = Double.greatestFiniteMagnitude
        for z in self.zones {
            if x >= z.L && x <= z.R {
                return x
            }
            var at: Double = max(z.L + 30.0, min(z.R - 30.0, x))
            if abs(at - x) < near {
                near = abs(at - x)
                best = at
            }
        }
        return best
    }

    // 左边或右边紧挨着、并且中间真的连通的屏幕。被全屏占着的当作没有
    func Beside(_ z: Zone!, _ side: Int) -> Zone! {
        for n in self.zones {
            if n != z && !n.Busy && abs(side > 0 ? n.L - z.R : n.R - z.L) < 4.0 && n.Top < z.Floor - 60.0 && z.Top < n.Floor - 60.0 {
                return n
            }
        }
        return nil
    }

    // x 处、高度 y 下面最近的屏幕底部
    func ZoneAt(_ x: Double, _ y: Double) -> Zone! {
        var best: Zone! = nil
        for z in self.zones {
            if x >= z.L && x <= z.R && z.Floor >= y - Pet.Step && (best == nil || z.Floor < best.Floor) {
                best = z
            }
        }
        return best
    }

    func FloorAt(_ x: Double, _ y: Double) -> Double {
        var z: Zone! = self.ZoneAt(x, y)
        if z != nil {
            return z.Floor
        }
        var best: Double = Double.nan
        var near: Double = Double.greatestFiniteMagnitude   // 跑到所有屏幕外面了：取最近那块的底部
        for n in self.zones {
            var d: Double = max(0.0, max(n.L - x, x - n.R))
            if d < near || (d == near && n.Floor > best) {
                near = d
                best = n.Floor
            }
        }
        return near == Double.greatestFiniteMagnitude ? self.Y : best
    }

    func Sense() {
        if self.zones.Count == 0 {
            return
        }
        self.Floor = self.FloorAt(self.X, self.Y)
        var z: Zone! = self.ZoneAt(self.X, self.Y)
        if z == nil {
            z = self.zones[0]
            for n in self.zones {
                if max(n.L - self.X, self.X - n.R) < max(z.L - self.X, self.X - z.R) {
                    z = n
                }
            }
        }
        self.Left = z.L
        self.Right = z.R
        do {
            var more: Bool = true
            while more {
                more = false
                for n in self.zones {
                    if n.Floor < self.Y - Pet.Step || n.Busy {
                        continue   // 比它高的屏幕底部，侧面就是墙；全屏的那块也不过去
                    }
                    if abs(n.R - self.Left) < 4.0 && n.L < self.Left {
                        self.Left = n.L
                        more = true
                    }
                    if abs(n.L - self.Right) < 4.0 && n.R > self.Right {
                        self.Right = n.R
                        more = true
                    }
                }
            }
        }
    }

    // 同一高度、能一直走过去的地面
    func RunEdge(_ side: Int) -> Double {
        var z: Zone! = self.ZoneAt(self.X, self.Y)
        if z == nil {
            return side > 0 ? self.Right : self.Left
        }
        do {
            var i: Int = 0
            while i < self.zones.Count {
                var n: Zone! = self.Beside(z, side)
                if n == nil || abs(n.Floor - z.Floor) > Pet.Step {
                    break
                }
                z = n
                i += 1
            }
        }
        return side > 0 ? z.R : z.L
    }

    func Fits(_ x: Double, _ y: Double) -> Bool {
        return self.ZoneAt(x - Pet.HalfW, y) != nil && self.ZoneAt(x + Pet.HalfW, y) != nil
    }

    // ---------- 物理 ----------
    // 站着的窗口突然没了：打断当前动作，往下掉
    func Footing() {
        if self.lost && self.On == nil && !self.air && !self.Hanging {
            self.startle = true; self.air = true
            self.apex = self.Y
            self.VY = 0.0; self.VX = 0.0
        }
        self.lost = false
        if !self.startle {
            return
        }
        self.startle = false
        self.Interrupt()
        self.act = Routine(go { try self.Landing() })
    }

    // (x, y) 正下方最近的落脚点
    func Below(_ x: Double, _ y: Double) -> Double {
        var p: Plat! = self.PlatBelow(x, y)
        return p != nil ? p.Y : self.FloorAt(x, y)
    }

    func PlatBelow(_ x: Double, _ y: Double) -> Plat! {
        var best: Plat! = nil
        if self.Building && self.Scene != nil {
            return nil   // 堆雪人时只认地面
        }
        var floor: Double = self.FloorAt(x, y)
        for p in self.Plats {
            if p.Id != self.skipId && p.Y >= y - 0.01 && p.Y < floor && x > p.L - 2.0 && x < p.R + 2.0 && (best == nil || p.Y < best.Y) {
                best = p
            }
        }
        return best
    }

    func Physics() {
        if self.Hanging {
            self.air = false
            return
        }
        if !self.air && self.VY < 0.0 {
            self.air = true
            self.apex = self.Y
            self.On = nil
        }
        self.Sense()
        if !self.air {
            self.Stand()
            return
        }
        var oldY: Double = self.Y
        self.VY += (self.thrown ? Pet.ThrowGravity : Pet.Gravity) * self.dt
        self.Y += self.VY * self.dt
        self.X += self.VX * self.dt
        if self.thrown {
            self.VX *= 1.0 - 0.12 * self.dt
            self.spinA += self.spinV * self.dt
            self.spun += abs(self.spinV) * self.dt
        }
        if self.skating && self.VX != 0.0 && (self.VX < 0.0 ? self.X < self.Left + Pet.HalfW : self.X > self.Right - Pet.HalfW) {
            self.bonk = sgn(self.VX)
            self.VX = 0.0
        }
        if self.X < self.Left + Pet.HalfW {
            self.X = self.Left + Pet.HalfW
            if self.VX < 0.0 {
                self.HitWall(1)
            }
        }
        if self.X > self.Right - Pet.HalfW {
            self.X = self.Right - Pet.HalfW
            if self.VX > 0.0 {
                self.HitWall(-1)
            }
        }
        if self.thrown && self.VY < 0.0 && self.Y - 50.0 < self.Ceiling() {
            self.VY = -self.VY * 0.4
        }
        self.apex = min(self.apex, self.Y)
        var land: Plat! = self.PlatBelow(self.X, oldY)
        self.Ground = land != nil ? land.Y : self.FloorAt(self.X, oldY)
        if self.VY < 0.0 || self.Y < self.Ground {
            return
        }
        var hit: Double = self.VY
        self.crouchV = min(220.0, hit * 0.5)
        self.lastFall = max(self.thrown ? self.lastFall : 0.0, self.Ground - self.apex)
        self.Y = self.Ground
        if self.thrown && self.bounce > 0.0 && hit > 260.0 {
            self.VY = -hit * self.bounce
            self.VX *= 0.72
            self.apex = self.Y
            self.AimSpin(2.0 * -self.VY / Pet.ThrowGravity)
            self.Dust(3)
            return
        }
        self.VY = 0.0
        self.air = false
        self.On = land
        self.skipId = 0
        self.Settle()
        if !self.thrown || abs(self.VX) < 40.0 {
            self.VX = 0.0   // 还有速度就贴地滑一段
        }
        self.thrown = false
    }

    func Stand() {
        if self.skating && self.VX != 0.0 && (self.On != nil ? self.X < self.On.L - 3.0 || self.X > self.On.R + 3.0 : self.Y < self.Floor - Pet.Step) {
            self.On = nil
            self.thrown = true; self.air = true   // 冲出边缘：带着速度飞出去，落地接着滑
            self.apex = self.Y
            self.VY = -50.0
            self.spun = 0.0; self.spinV = 0.0; self.spinA = 0.0; self.lastFall = 0.0; self.bounce = 0.0
            return
        }
        if self.On != nil && (self.X < self.On.L - 3.0 || self.X > self.On.R + 3.0 || self.On.Y > self.Floor + Pet.Step) {
            self.On = nil
            self.lost = true
        }
        if self.On == nil && (self.lost || self.Y < self.Floor - Pet.Step) {
            self.lost = true
            return
        }
        self.Ground = self.On != nil ? self.On.Y : self.Floor; self.Y = self.Ground
        if self.VX != 0.0 {
            self.X += self.VX * self.dt
            self.VX -= Double(sgn(self.VX)) * min(abs(self.VX), (self.skating ? 25.0 : 620.0) * self.dt)
            if !self.skating && self.rnd.Next(5) == 0 {
                self.Dust(1)
            }
        }
        if self.X < self.Left + Pet.HalfW || self.X > self.Right - Pet.HalfW {
            if self.skating && self.VX != 0.0 {
                self.bonk = sgn(self.VX)
            }
            self.VX = 0.0
        }
        self.X = max(self.Left + Pet.HalfW, min(self.Right - Pet.HalfW, self.X))
    }

    // 调整转速，让这一跳落地时正好头朝上
    func AimSpin(_ flight: Double) {
        if self.spinV == 0.0 {
            self.Settle()
            return
        }
        var dir: Int = sgn(self.spinV)
        var end: Double = round2((self.spinA + self.spinV * 0.8 * flight) / 4.0) * 4.0
        while (end - self.spinA) * Double(dir) < 0.5 {
            end += Double(4 * dir)
        }
        if abs(end - self.spinA) / flight > 11.0 {
            self.Settle()
            return
        }
        self.spinV = (end - self.spinA) / flight
    }

    // 不再翻了：从最近的方向平滑转正
    func Settle() {
        self.spinA -= 4.0 * round2(self.spinA / 4.0)
        self.spinV = 0.0
    }

    func HitWall(_ away: Int) {
        self.VX = Double(away) * abs(self.VX) * 0.6
        self.spinV = -self.spinV * 0.8
    }

    func Ceiling() -> Double {
        var top: Double = Double.greatestFiniteMagnitude
        for z in self.zones {
            if self.X >= z.L && self.X <= z.R {
                top = min(top, z.Top)
            }
        }
        return top == Double.greatestFiniteMagnitude ? -Double.greatestFiniteMagnitude : top
    }

    func Dust(_ n: Int) {
        do {
            var i: Int = 0
            while i < n {
                self.Bits.Add(with(Bit()) { o in o.Dust = true; o.X = (self.rnd.NextDouble() - 0.5) * 30.0; o.Y = -2.0; o.VX = (self.rnd.NextDouble() - 0.5) * 60.0; o.VY = -6.0 - self.rnd.NextDouble() * 16.0; o.Life = 0.35 })
                i += 1
            }
        }
    }

    // ---------- 窗口变化（由主程序通知） ----------
    func SetPlatforms(_ list: [Plat]) {
        self.Plats = list
        if self.On == nil || self.On.Id < 0 {
            return
        }
        var id: Int = self.On.Id
        self.On = nil
        for p in list {
            if p.Id == id && self.X >= p.L - 3.0 && self.X <= p.R + 3.0 {
                self.On = p
            }
        }
        self.lost = self.On == nil
    }

    func LoseWindow(_ id: Int) {
        self.Plats.RemoveAll({ (p: Plat) -> Bool in p.Id == id })
        if self.On != nil && self.On.Id == id {
            self.On = nil
            self.lost = true
        }
    }

    // 窗口被拖动或改变大小：站在上面就跟着走
    func MoveWindow(_ id: Int, _ l: Double, _ r: Double, _ t: Double, _ b: Double) -> Bool {
        var changed: Bool = false
        var moved: Bool = false
        for p in self.Plats {
            if p.Id != id {
                continue
            }
            var dl: Double = l - p.WinL
            var dr: Double = r - p.WinR
            if abs(dl) + abs(dr) + abs(t - p.Y) + abs(b - p.Bottom) < 0.01 {
                continue
            }
            changed = true
            if abs(dl - dr) < 0.01 {
                p.L += dl
                p.R += dl
                if p == self.On {
                    self.X += dl
                    self.carried += dl
                }
                if !moved {
                    moved = true
                    if self.Globe != nil && self.Globe.Support == id {
                        self.Globe.X += dl
                    }
                    for j in self.Litters {
                        if j.Support == id {
                            j.X += dl
                        }
                    }
                    if self.Scene != nil && self.Scene.Support == id {
                        self.Scene.X += dl
                        self.Scene.Dirty = true
                    }
                }
            } else {
                if p.LOpen {
                    p.L = l
                }
                if p.ROpen {
                    p.R = r
                }
            }
            p.WinL = l
            p.WinR = r
            p.Y = t
            p.Bottom = b
        }
        return changed
    }
    // ---------- 行为 ----------
    // 哪些动作不让它自己做：",snow,fish," 这样写。点了让它做还是会做
    var Off: String = ","

    func Ok(_ what: String) -> Bool {
        return self.Off.IndexOf("," + what + ",") < 0
    }

    // 0~41 散步，42~65 发呆，66~73 跳，74~81 发呆，82~87 睡，88~91 滑雪橇，后面是别的。抽到关掉的就重抽
    func Roll() -> Int {
        do {
            var i: Int = 0
            while i < 12 {
                var r: Int = self.rnd.Next(100)
                if r < 42 ? self.Ok("walk") : r < 66 ? true : r < 74 ? self.Ok("jump") : r < 82 ? true : r < 88 ? self.Ok("sleep") : r < 92 ? self.Ok("skate") : true {
                    return r
                }
                i += 1
            }
        }
        return 50
    }

    func Next() -> Body! {
        self.done += 1
        self.free = false
        if self.On != nil && self.On.Id < 0 {
            self.On = nil
        }
        if !self.greeted {
            self.greeted = true
            return go { try self.Wave() }
        }
        if self.News && self.newsIn <= 0.0 {
            return go { try self.Tell() }
        }
        if self.wearing && !self.Music {
            return go { try self.TakeOff() }
        }
        if self.Music && (!self.wearing || self.rnd.Next(100) < (self.Calm ? 85 : 28)) {
            return go { try self.Listen(12.0 + self.rnd.NextDouble() * 14.0, false) }
        }
        if self.Calm {
            if self.codeIn < 0.0 && self.Ok("code") && self.rnd.Next(6) == 0 {
                return go { try self.Code() }
            }
            if self.readIn < 0.0 && self.Ok("read") && self.rnd.Next(6) == 0 {
                return go { try self.Reading() }
            }
            if self.fishIn < 0.0 && self.Ok("fish") && self.rnd.Next(6) == 0 {
                return go { try self.GoFishing() }
            }
            if self.Ok("sleep") && self.rnd.Next(4) == 0 {
                return go { try self.Sleep(30.0) }
            }
            self.free = true
            return go { try self.Idle(4.0) }
        }
        if self.Late && self.nudgeIn <= 0.0 {
            return go { try self.Nudge() }
        }
        if self.Eve && self.Due {
            return go { try self.Fireworks() }
        }
        var r: Int = self.rnd.Next(100)
        if self.Ok("climb") && (self.done == 2 || self.done == 3 || r < (self.On != nil ? 40 : 22)) {
            return self.Explore()
        }
        if self.Ok("cross") && self.On == nil && self.rnd.Next(100) < 12 && (self.Beside(self.ZoneAt(self.X, self.Y), -1) ?? self.Beside(self.ZoneAt(self.X, self.Y), 1)) != nil {
            return go { try self.Cross() }
        }
        r = self.Roll()
        self.free = r < 82
        if r < 42 {
            return go { try self.Stroll() }
        }
        if r < 66 {
            return go { try self.Idle(2.0 + self.rnd.NextDouble() * 4.0) }
        }
        if r < 74 {
            return go { try self.Jumps(1 + self.rnd.Next(2)) }
        }
        if r < 82 {
            return go { try self.Idle(2.0 + self.rnd.NextDouble() * 4.0) }
        }
        if r < 88 {
            return go { try self.Sleep(15.0 + self.rnd.NextDouble() * 15.0) }
        }
        if r < 92 {
            return go { try self.Skate() }
        }
        if self.codeIn < 0.0 && self.Ok("code") && self.rnd.Next(100) < 45 {
            return go { try self.Code() }
        }
        if self.fishIn < 0.0 && self.Ok("fish") && self.rnd.Next(100) < 60 {
            return go { try self.GoFishing() }
        }
        if self.roastIn < 0.0 && self.Ok("roast") && self.rnd.Next(100) < 60 {
            return go { try self.Roasting() }
        }
        if self.readIn < 0.0 && self.Ok("read") && self.rnd.Next(100) < 60 {
            return go { try self.Reading() }
        }
        if self.Due && self.rnd.Next(100) < 60 {
            return go { try self.Fireworks() }
        }
        if self.snowIn < 0.0 && self.Ok("snow") && !self.Soon && self.Scene == nil && self.Globe == nil {
            return go { try self.BuildSnowman() }
        }
        if self.Ok("wave") {
            return go { try self.Wave() }
        }
        self.free = true
        return go { try self.Idle(3.0) }
    }

    // 有新版本：一阵风把一封信拍在脸上，掀开偷看，看不懂，塞回去举给你看，蹦几下，再收起来
    func Tell() throws {
        self.newsIn = 1800.0   // 半小时后再说
        self.Telling = 0.0
        self.tTurn = 0.0
        self.BedSide = 1
        self.reeling = true
        self.Catch = Fish.Letter
        self.CatchTurn = 0
        var hold: Double = Double(-2 - self.Catch.High)
        self.WindDir = self.X - self.ZoneAt(self.X, self.Y).L < 150.0 ? -1 : self.ZoneAt(self.X, self.Y).R - self.X < 150.0 ? 1 : self.rnd.Next(2) * 2 - 1
        var d: Int = self.WindDir   // 从宽敞的那边吹来
        self.CatchX = Double(-d * 170)
        self.CatchY = -60.0
        self.Wind = 0.0
        while self.Wind < 1.2 {
            var k: Double = pow(max(0.0, (self.Wind - 0.4) / 0.8), 1.7)
            self.tTilt = self.Wind > 0.15 ? Double(d * 2) : 0.0
            self.tLean = Double(d)
            self.pomPull = Double(d * 9)
            self.gazeX = -Double(d)
            self.gazeY = k > 0.0 && k < 0.4 ? -1.0 : 0.0
            self.tEye = k > 0.0 ? 1.25 : 1.0
            self.CatchX = Double(-d * 170) * (1.0 - k)
            self.CatchY = -60.0 + 36.0 * k - sin(k * 9.0) * 12.0 * (1.0 - k)
            self.CatchTurn = Int(k * 8.0) % 4
            try tick()
            self.Wind += self.dt
        }
        self.CatchX = 0.0
        self.CatchY = -24.0
        self.CatchTurn = 0   // 啪叽！拍扁在脸上，人往后一仰
        self.tTilt = Double(d * 4); self.Tilt = self.tTilt
        self.crouchV = 90.0
        self.ArmR = 1.0; self.ArmL = 1.0
        self.Hands(1.0)
        self.Smack = 0.0
        self.pomPull = Double(-d * 9)
        do {
            var n: Int = 0
            while n < 8 {
                self.Bits.Add(with(Bit()) { o in o.Dust = true; o.White = n % 2 == 0; o.X = (Double(n % 4) - 1.5) * 14.0; o.Y = n < 4 ? -34.0 : -18.0; o.VX = (Double(n % 4) - 1.5) * 60.0; o.VY = n < 4 ? -70.0 : -20.0; o.G = 300.0; o.Life = 0.5 })
                n += 1
            }
        }
        do {
            var t: Double = 0.0
            while t < 0.95 {
                self.Wind += self.dt
                self.Smack += self.dt
                self.CatchFlat = t < 0.1 ? 0.5 : t < 0.2 ? 0.3 : t < 0.28 ? -0.15 : t < 0.36 ? 0.12 : 0.0   // 扁，弹回来，再晃一下
                if t > 0.25 {
                    self.tTilt = 0.0
                    self.pomPull = 0.0
                    self.tLean = 0.0
                    self.Hands(0.3)
                }
                if t > 0.55 {
                    self.CatchY = -24.0 + Pet.Q2(10.0 * (t - 0.55) / 0.4)   // 顺着脸慢慢滑下来
                }
                try tick()
                t += self.dt
            }
        }
        self.Wind = -1.0; self.Smack = -1.0
        self.Hands(0.0)
        self.Holding = true
        self.gazeX = 0.0
        self.gazeY = 1.0
        self.tEye = 1.2
        self.Nod = 2.0
        var low: Double = self.CatchY
        do {
            var t: Double = 0.0
            while t < 0.12 {
                self.CatchY = low + (hold - low) * Pet.Smooth(t / 0.12)
                try tick()
                t += self.dt
            }
        }
        self.CatchY = hold
        self.Nod = 0.0
        self.tEye = 1.0
        try self.Wait(0.3)
        self.gazeY = 0.01   // 身子不动，眼睛左右瞄瞄有没有人
        for look in [-1, 1] {
            self.gazeX = Double(look) * 1.5
            try self.Wait(0.5)
        }
        self.gazeX = 0.0
        self.gazeY = 1.0
        try self.Swap(Fish.Opened, 0.25)
        self.Catch = Fish.Peek
        self.CatchY = Double(-2 - self.Catch.High)
        do {
            var t: Double = 0.0
            while t < 1.0 {
                self.gazeX = -0.8 + 1.6 * (fmod(t, 0.5) / 0.5)
                try tick()
                t += self.dt
            }
        }
        self.gazeX = -Double(d) * 1.5
        self.gazeY = 0.01   // 再瞄一眼旁边
        try self.Wait(0.4)
        self.gazeY = 1.0
        self.tEye = 1.15   // 还是看不懂
        self.Baffled = 0.0
        while self.Baffled < 1.5 {
            self.gazeX = self.Baffled < 0.7 ? -0.8 + 1.6 * (self.Baffled / 0.7) : 0.0
            try tick()
            self.Baffled += self.dt
        }
        self.Baffled = -1.0
        self.tEye = 1.0
        try self.Swap(Fish.Opened, 0.12)
        self.Catch = Fish.Letter
        self.CatchY = hold
        do {
            var n: Int = 0
            while n < 2 {
                self.CatchFlat = 0.12
                self.Nod = 2.0
                try self.Wait(0.09)
                self.CatchFlat = 0.0
                self.Nod = 0.0
                try self.Wait(0.09)
                n += 1
            }
        }
        try self.HoldUp(-34.0)
        self.Happy = false
        self.tEye = 1.1
        self.Rays = true   // 看着你：你瞅瞅，你瞅瞅嘛
        do {
            var i: Int = 0
            while i < 3 {
                do {
                    var n: Int = 0
                    while n < 2 {
                        try self.Jump(n == 0 ? 5.0 : 8.0)
                        n += 1
                    }
                }
                try self.Wait(i < 2 ? 0.9 : 1.4)
                i += 1
            }
        }
        self.Rays = false
        try self.PutAway()
        self.reeling = false; self.Happy = false
        self.Telling = -1.0
    }

    static func Q2(_ v: Double) -> Double {
        return round2(v / 2.0) * 2.0
    }

    // 手里换一样东西，底边不动
    func Swap(_ f: Fish!, _ secs: Double) throws {
        self.Catch = f
        self.CatchY = Double(-2 - f.High)
        try self.Wait(secs)
    }

    // 把怀里的东西举到头顶，底边在 bottom
    func HoldUp(_ bottom: Double) throws {
        self.reeling = true
        self.gazeX = 0.0
        self.gazeY = -1.0
        var from: Double = self.CatchY
        var top: Double = bottom - Double(self.Catch.High)
        self.tSink = 3.0
        try self.Wait(0.1)
        self.tSink = 0.0
        do {
            var t: Double = 0.0
            while t < 0.2 {
                self.CatchY = from + (top - from) * Pet.Smooth(t / 0.2)
                try tick()
                t += self.dt
            }
        }
        self.CatchY = top
        self.Happy = true
        self.gazeY = 0.0
    }
    // 收进侧边的口袋：往上一提，划条弧线越来越小地塞进去，低头掖几下，拍两下。鱼竿在一边就收到另一边
    static let FussAt: [Double] = [0.0, 0.10, 0.20, 0.30, 0.42, 0.52, 0.63, 0.73]
    static let FussDrop: [Double] = [6.0, 0.0, 6.0, 2.0, -4.0, 5.0, -4.0, 5.0]

    func PutAway() throws {
        var d: Int = self.Rod > 0.0 ? -self.BedSide : 1
        var top: Double = self.CatchY - 2.0
        self.Shine = -1.0
        self.CatchY = top
        self.tSink = -2.0; self.Sink = -2.0
        try self.Wait(0.11)
        self.tSink = 0.0
        self.Happy = false
        self.tEye = 1.0
        self.tTurn = Double(d)
        self.gazeX = 0.0
        self.gazeY = 0.01
        self.Tuck = d
        do {
            var t: Double = 0.0
            while t < 0.26 {
                var k: Double = t / 0.26
                k = k * k * (1.6 - 0.6 * k)
                self.CatchX = Double(d) * (2.0 * k * (1.0 - k) * 34.0 + k * k * 19.0)
                self.CatchY = (1.0 - k) * (1.0 - k) * top + 2.0 * k * (1.0 - k) * (top + 4.0) - k * k * 13.0
                self.CatchSize = 1.0 - 0.8 * k
                self.CatchBack = k > 0.86
                self.TuckNear = -34.0 + 16.0 * k
                self.TuckFar = k < 0.5 ? -34.0 + 16.0 * k : -20.0 + 2.0 * k
                self.TuckX = k < 0.5 ? 24.0 : -6.0 + 10.0 * k
                if k > 0.4 {
                    self.gazeY = 1.0
                }
                self.pomPull = Double(-3 * d) * k
                try tick()
                t += self.dt
            }
        }
        self.Catch = nil
        self.CatchX = 0.0
        self.CatchSize = 1.0
        self.CatchBack = false
        self.pomPull = 0.0
        self.gazeY = 1.0
        self.TuckX = 3.0
        var n: Int = 0
        do {
            var t: Double = 0.0
            while t < 0.85 {
                while n < Pet.FussAt.Length - 1 && t >= Pet.FussAt[n + 1] {
                    n += 1
                }
                var pat: Bool = n >= 4   // 前面是掖，两只手一上一下；最后两下是一起拍
                self.TuckNear = -24.0 + Pet.FussDrop[n]
                self.TuckFar = max(-20.0, min(-16.0, pat ? -22.0 + Pet.FussDrop[n] * 1.2 : -16.0 - Pet.FussDrop[n]))
                self.Nod = t < 0.08 || pat && Pet.FussDrop[n] > 0.0 ? 2.0 : 0.0
                try tick()
                t += self.dt
            }
        }
        self.Tuck = 0
        self.Holding = false
        self.Nod = 0.0
        self.Happy = true
        self.gazeY = 0.0
        self.tTurn = 0.0
        try self.Wait(0.4)
    }

    // 很晚了：手往旁边一伸掏出一块时间牌子，放在胸前拍一拍给你看，再收起来，伸个懒腰，示范一下睡觉（原版是从任务栏上拔，Mac 的时钟不在脚边）
    func Nudge() throws {
        self.nudgeIn = 1200.0 + self.rnd.NextDouble() * 900.0   // 20~35 分钟后再说
        var side: Int = self.rnd.Next(2) * 2 - 1
        self.tTurn = Double(side)
        self.gazeX = Double(side)
        self.gazeY = 1.0
        self.Reach(side, 0.9)
        try self.Wait(0.25)
        if self.Snap != nil {
            self.Snap(self.X)
        }
        var w: Double = self.CardW
        var h: Double = self.CardH
        var held: Double = self.CardHeld
        self.sliding = true; self.HasCard = true
        do {
            var t: Double = 0.0
            while t < 0.32 {
                var k: Double = Pet.Smooth(t / 0.32)
                self.CardW = w * (0.5 + 0.5 * k)
                self.CardH = h * (0.5 + 0.5 * k)
                self.CardX = Double(side * 28) * (1.0 - k)
                self.CardY = -22.0 + (held + 22.0) * k - sin(k * Double.pi) * 8.0
                try tick()
                t += self.dt
            }
        }
        self.CardW = w
        self.CardH = h
        self.CardX = 0.0
        self.CardY = held
        self.sliding = false
        self.tTurn = 0.0
        self.tArmR = -0.35; self.tArmL = -0.35
        self.Knocking = true   // 放在胸前，正对着你
        self.gazeX = 0.0
        self.gazeY = 0.01
        try self.Wait(0.45)
        do {
            var i: Int = 0
            while i < 2 {
                self.gazeY = 1.0
                try self.Wait(0.2)
                do {
                    var k: Int = 0
                    while k < 2 {
                        self.tTap = 1.0
                        try self.Wait(0.14)
                        self.tTap = 0.0
                        try self.Wait(0.07)
                        self.CardY = self.CardHeld + 1.0
                        try self.Wait(0.08)
                        self.CardY = self.CardHeld
                        try self.Wait(0.06)
                        k += 1
                    }
                }
                self.gazeY = 0.01
                try self.Wait(1.2)
                i += 1
            }
        }
        self.tEye = 0.28   // 看着看着自己先困了
        try self.Wait(0.9)
        self.tEye = 1.0
        try self.Wait(0.4)
        self.Knocking = false   // 收回身边
        self.tTurn = Double(side)
        self.gazeX = Double(side)
        self.gazeY = 1.0
        self.Reach(side, 0.9)
        self.sliding = true
        do {
            var t: Double = 0.0
            while t < 0.28 {
                var k: Double = 1.0 - Pet.Smooth(t / 0.28)
                self.CardW = w * (0.5 + 0.5 * k)
                self.CardH = h * (0.5 + 0.5 * k)
                self.CardX = Double(side * 28) * (1.0 - k)
                self.CardY = -22.0 + (held + 22.0) * k - sin(k * Double.pi) * 8.0
                try tick()
                t += self.dt
            }
        }
        self.sliding = false; self.HasCard = false
        self.CardW = w
        self.CardH = h
        try self.Wait(0.25)
        self.Rest()
        try self.Wait(0.4)
        self.tEye = 0.15
        self.tArmR = 1.0; self.tArmL = 1.0
        self.tTilt = Double(side)   // 伸个懒腰
        try self.Wait(1.3)
        self.Rest()
        try self.Wait(0.3)
        try self.Sleep(6.0)
    }

    func Reach(_ side: Int, _ arm: Double) {
        self.tArmL = side < 0 ? arm : 0.2
        self.tArmR = side > 0 ? arm : 0.2
    }

    // 憋着劲跟任务栏较劲，头上甩汗珠
    func Struggle(_ secs: Double, _ side: Int) throws {
        var sweat: Double = 0.05
        do {
            var t: Double = 0.0
            while t < secs {
                if t > sweat {
                    sweat += 0.2
                    var s: Int = self.rnd.Next(3) == 0 ? side : -side
                    self.Bits.Add(with(Bit()) { o in o.Sweat = true; o.X = Double(s * 20); o.Y = -34.0 - self.rnd.NextDouble() * 8.0; o.VX = Double(s) * (22.0 + self.rnd.NextDouble() * 20.0); o.VY = -45.0; o.G = 230.0; o.Life = 0.5 })
                }
                try tick()
                t += self.dt
            }
        }
    }

    // 照片从现在的位置挪到 (x, y)，中途往上拱 hump 那么高
    func Slide(_ x: Double, _ y: Double, _ secs: Double, _ hump: Double) throws {
        var x0: Double = self.CardX
        var y0: Double = self.CardY
        self.sliding = true
        do {
            var t: Double = 0.0
            while t < secs {
                var k: Double = t / secs
                self.CardX = x0 + (x - x0) * k
                self.CardY = y0 + (y - y0) * k - sin(k * Double.pi) * hump
                try tick()
                t += self.dt
            }
        }
        self.CardX = x
        self.CardY = y
        self.sliding = false
    }

    func Wait(_ secs: Double) throws {
        do {
            var t: Double = 0.0
            while t < secs {
                try tick()
                t += self.dt
            }
        }
    }

    func WalkTo(_ x: Double, _ speed: Double) throws {
        var x: Double = x
        var lo: Double = self.Lo
        var hi: Double = max(lo, self.Hi)
        var c: Double = self.carried
        var seen: Int = self.walls
        x = max(lo, min(hi, x))
        var dir: Double = Double(sgn(x - self.X))
        self.tTurn = dir
        self.walking = true
        while dir * (x - self.X) > 0.3 {
            var s: Double = min(speed * self.dt, abs(x - self.X))
            if self.On != nil && (dir < 0.0 ? self.X - s < self.On.L : self.X + s > self.On.R) {
                break   // 窗口被缩小了
            }
            self.X += dir * s
            self.Phase += s * 0.34
            try tick()
            x += self.carried - c
            c = self.carried
            if seen != self.walls {
                seen = self.walls
                x = max(self.Lo, min(max(self.Lo, self.Hi), x))
            }
        }
        self.walking = false
    }

    // 现在能走的左右范围
    var Lo: Double {
        return self.On != nil ? max(self.Left + Pet.HalfW, self.On.L + 2.0) : self.RunEdge(-1) + Pet.HalfW
    }

    var Hi: Double {
        return self.On != nil ? min(self.Right - Pet.HalfW, self.On.R - 2.0) : self.RunEdge(1) - Pet.HalfW
    }

    func Idle(_ secs: Double) throws {
        do {
            var t: Double = 0.0
            var next: Double = 0.0
            while t < secs {
                if t >= next {
                    self.tTurn = Double(self.rnd.Next(3) - 1)
                    next = t + 1.0 + self.rnd.NextDouble() * 2.0
                }
                try tick()
                t += self.dt
            }
        }
    }

    func Stroll() throws {
        var lo: Double = self.Lo
        var span: Double = max(0.0, self.Hi - lo)
        var x: Double
        repeat {
            x = lo + self.rnd.NextDouble() * span
        } while abs(x - self.X) < 40.0 && span > 120.0
        x = self.X + max(-260.0, min(260.0, x - self.X))
        try self.WalkTo(x, Pet.WalkSpeed * (self.rnd.Next(4) == 0 ? 2.0 : 1.0))
    }

    func Jump(_ height: Double) throws {
        self.tSink = 4.0
        try self.Wait(0.12)
        self.tSink = 0.0
        self.Sink = 0.0
        self.VY = -sqrt(2.0 * Pet.Gravity * height)
        repeat {
            try tick()
        } while self.Airborne
    }

    func Jumps(_ n: Int) throws {
        do {
            var i: Int = 0
            while i < n {
                self.tArmR = 1.0; self.tArmL = 1.0
                try self.Jump(12.0 + self.rnd.NextDouble() * 8.0)
                self.tArmR = 0.0; self.tArmL = 0.0
                try self.Wait(0.15)
                i += 1
            }
        }
    }

    func Wave() throws {
        self.tTurn = 0.0
        do {
            var t: Double = 0.0
            while t < 1.8 {
                self.tArmR = 0.75 + 0.35 * sin(t * 16.0)
                try tick()
                t += self.dt
            }
        }
        self.tArmR = 0.0
    }

    func Sleep(_ secs: Double) throws {
        if self.wearing {
            try self.TakeOff()
        }
        try self.Room(Pet.BedAway + Pet.BedHead)
        self.BedOff = Double(self.BedSide) * Pet.BedAway
        self.gazeX = Double(self.BedSide); self.tTurn = self.gazeX
        self.Raise(0.9)   // 手往旁边一伸，直接拿出一张床
        try self.Wait(0.15)
        self.tBed = 1.0
        while self.Bed < 1.0 {
            try tick()
        }
        self.Bits.Add(with(Bit()) { o in o.Dust = true; o.X = self.BedOff - 30.0; o.Y = -2.0; o.VX = -30.0; o.VY = -16.0; o.Life = 0.35 })
        self.Bits.Add(with(Bit()) { o in o.Dust = true; o.X = self.BedOff + 30.0; o.Y = -2.0; o.VX = 30.0; o.VY = -16.0; o.Life = 0.35 })
        self.BedSoft.Hit(2.0)
        self.Raise(0.2)   // 咚，床轻轻一颤
        try self.Wait(0.15)
        self.Raise(0.9)
        self.tLamp = 1.0   // 再拿一盏台灯，放到床头，一放就亮
        while self.Lamp < 1.0 {
            try tick()
        }
        self.LampOn = true
        self.LampSoft.Hit(2.0)
        self.gazeY = 0.0; self.gazeX = 0.0
        self.Soft.Hit(3.0)   // 微微一蹲，跳到床上
        try self.Wait(0.11)
        self.tArmR = 0.7; self.tArmL = 0.7
        self.Soft.Hit(-3.5)
        try self.Leap(self.BedOff, Pet.Mattress, 20.0, 0.36)
        self.Soft.Hit(3.5)
        self.BedSoft.Hit(2.5)   // 床垫软软地压下去一点
        self.tArmR = 0.0; self.tArmL = 0.0
        self.tTurn = 0.0
        try self.Wait(0.22)
        self.tEye = 0.28
        self.lieRate = 0.0   // 倒下去：越倒越快，噗地陷进床垫
        do {
            var t: Double = 0.0
            while t < 0.28 {
                self.tLie = min(0.99, t * t / 0.0784); self.Lie = self.tLie
                try tick()
                t += self.dt
            }
        }
        self.tLie = 1.0; self.Lie = 1.0
        self.lieRate = 2.4
        self.Soft.Hit(3.5)
        self.BedSoft.Hit(2.5)
        try self.Wait(0.25)
        self.tCover = 1.0
        while self.Cover < 1.0 {
            try tick()
        }
        self.Soft.Hit(1.5)   // 被子盖上来，轻轻鼓一下
        try self.Wait(0.35)
        self.LampOn = false
        self.LampSoft.Hit(1.2)
        do {
            var t: Double = 0.0
            var next: Double = 0.8
            while t < secs {
                if t >= next {
                    next = t + 1.2
                    self.Bits.Add(with(Bit()) { o in o.Z = true; o.X = Double(self.BedSide * 24 - 2); o.Y = -42.0 - Pet.Mattress; o.VX = 3.5; o.VY = -10.0; o.Life = 3.5 })
                }
                try tick()
                t += self.dt
            }
        }
        self.Bits.RemoveAll({ (b: Bit) -> Bool in b.Z })
        self.LampOn = true
        self.tEye = 1.0   // 开灯，掀被子，起来，跳回床边
        try self.Wait(0.4)
        self.tCover = 0.0
        try self.Wait(0.35)
        self.tLie = 0.0
        self.lieRate = 3.4
        while self.Lie > 0.0 {
            try tick()
        }
        self.Soft.Hit(3.0)
        self.BedSoft.Hit(2.0)
        try self.Wait(0.11)
        self.tArmR = 0.7; self.tArmL = 0.7
        self.Soft.Hit(-3.5)
        try self.Leap(-Double(self.BedSide) * Pet.BedAway, 0.0, 18.0, 0.34)
        self.tArmR = 0.0; self.tArmL = 0.0
        self.Soft.Hit(3.0)
        self.LampOn = false
        self.gazeX = Double(self.BedSide); self.tTurn = self.gazeX
        self.Raise(0.9)   // 伸手把台灯和床先后收回去
        self.tLamp = 0.0
        try self.Wait(0.18)
        self.tBed = 0.0
        while self.Bed > 0.0 || self.Lamp > 0.0 {
            try tick()
        }
        self.Raise(0.0)
        self.gazeY = 0.0; self.gazeX = 0.0
        self.tTurn = 0.0
        try self.Wait(0.25)
    }

    // 要在身边摆东西：选一边有 ahead 那么宽的地方（记在 BedSide），不够就挪一挪
    func Room(_ ahead: Double) throws {
        if self.BedR - self.BedL < ahead + Pet.HalfW {
            try self.Descend()
        }
        var l: Bool = self.X - ahead >= self.BedL && self.X + Pet.HalfW <= self.BedR
        var r: Bool = self.X + ahead <= self.BedR && self.X - Pet.HalfW >= self.BedL
        if !l && !r {
            r = self.X - self.BedL < self.BedR - self.X
            l = !r
            try self.WalkTo(r ? min(self.X, self.BedR - ahead) : max(self.X, self.BedL + ahead), Pet.WalkSpeed * 1.6)
        }
        self.BedSide = l && r ? self.rnd.Next(2) * 2 - 1 : l ? -1 : 1
    }

    // 敲着小键盘写代码，头顶浮着终端窗口，写写停停想一想。一运行，进度条慢慢走：
    // 打勾就蹦两下、飘点彩带；打叉就连窗口带键盘赶紧收走，望着别处吹口哨
    func Code() throws {
        self.codeIn = 300.0 + self.rnd.NextDouble() * 400.0
        var z: Zone! = self.ZoneAt(self.X, self.Y)   // 头顶要放得下终端窗口：太靠屏幕顶就先下来，太靠边就挪进来
        if self.On != nil && z != nil && self.Y - z.Top < 90.0 {
            try self.Descend()
        }
        var room: Double = max(self.BedL + Pet.HalfW, min(self.BedR - Pet.HalfW, max(self.Left + 38.0, min(self.Right - 38.0, self.X))))
        if abs(room - self.X) > 1.0 {
            try self.WalkTo(room, Pet.WalkSpeed * 1.6)
        }
        self.BedSide = self.rnd.Next(2) * 2 - 1
        var s: Int = self.BedSide
        self.gazeX = Double(s); self.tTurn = self.gazeX
        self.Raise(0.9)   // 手往旁边一伸，拿出来放在面前
        try self.Wait(0.15)
        self.tLap = 1.0
        while self.Lap < 1.0 {
            try tick()
        }
        self.Puff()
        self.tTurn = 0.0
        self.gazeX = 0.0
        self.gazeY = 1.0
        self.tSink = 5.0
        self.Hands(-0.1)   // 蹲下，头顶弹出终端窗口
        try self.Wait(0.25)
        self.Hands(0.25)
        do {
            var t: Double = 0.0
            while t < 0.2 {
                self.LapOpen = Pet.Smooth(t / 0.2)
                try tick()
                t += self.dt
            }
        }
        self.LapOpen = 1.0
        self.Hands(0.0)
        try self.Wait(0.3)
        var how: Int = self.rnd.Next(3)
        try self.Typing(1.8 + self.rnd.NextDouble() * 1.2, 0.1)
        try self.Ponder(s, how, false)
        if self.rnd.Next(5) < 2 {
            try self.Erase()
        }
        try self.Typing(1.2 + self.rnd.NextDouble(), 0.08)
        try self.Ponder(s, (how + 1 + self.rnd.Next(2)) % 3, true)
        try self.Typing(1.6 + self.rnd.NextDouble(), 0.06)
        self.LapShow = 1
        self.LapText = 0.0   // 一个字一个字敲下 build
        do {
            var i: Int = 0
            while i < 5 {
                var left: Bool = i % 2 == 0
                self.tArmL = left ? -0.3 : 0.1; self.ArmL = self.tArmL
                self.tArmR = left ? 0.1 : -0.3; self.ArmR = self.tArmR
                self.LapText += 1
                try self.Wait(0.11)
                i += 1
            }
        }
        self.Hands(0.0)
        self.Raise(0.7)   // 得意地重重一按：运行
        try self.Wait(0.22)
        self.Hands(-0.3)
        self.LapText = 6.0
        self.LapTime = 0.0
        self.Nod = 2.0
        try self.Wait(0.12)
        self.Nod = 0.0
        self.Hands(0.0)
        self.tEye = 1.1
        self.gazeY = -1.0
        self.hatTip = 2.6   // 抬头眼巴巴等结果
        try self.Wait(0.3)
        var good: Bool = self.rnd.Next(100) < 45
        try self.Load(good ? 1.0 : 0.6 + self.rnd.NextDouble() * 0.35)
        if good {
            try self.Passed(s)
            return
        }
        self.LapShow = 2
        self.LapTime = 0.0
        try self.Wait(0.35)
        self.tEye = 1.3
        self.tSink = 0.0
        self.Hands(0.8)
        self.Drops = -s
        try self.Wait(0.7)
        // 赶紧收回来：伸手一把抓走窗口，再抓走键盘
        self.hatTip = 0.0
        self.gazeX = Double(s); self.tTurn = self.gazeX
        self.gazeY = -1.0
        self.Hands(0.2)
        self.Raise(1.0)
        try self.Wait(0.06)
        do {
            var t: Double = 0.0
            while t < 0.24 {
                self.Stow = t / 0.24
                try tick()
                t += self.dt
            }
        }
        self.LapOpen = 0.0; self.Stow = 0.0
        self.LapShow = 0
        self.gazeY = 1.0
        self.Raise(0.3)
        try self.Wait(0.08)
        self.Raise(0.9)
        self.tLap = 0.0
        while self.Lap > 0.0 {
            try tick()
        }
        try self.Wait(0.12)
        self.Drops = 0
        self.tEye = 1.0
        self.Hands(0.0)   // 望向远处吹口哨，一只脚原地打拍子，身子跟着晃
        self.gazeX = -Double(s); self.tTurn = self.gazeX
        self.gazeY = -1.0
        self.hatTip = 2.6
        self.tSink = 0.0
        try self.Wait(0.25)
        self.Toe = -s
        var blown: Int = 0
        do {
            var t: Double = 0.0
            while t < 2.64 {
                var k: Double = fmod(t, 0.44)
                self.ToeUp = k < 0.05 ? 1 : k < 0.17 ? 2 : k < 0.2 ? 1 : 0
                self.tTilt = fmod(t, 0.88) < 0.44 ? 0.0 : -Double(s)
                if t >= Double(blown) * 0.62 {
                    self.Bits.Add(with(Bit()) { o in o.Note = true; o.Kind = blown % 2; o.X = Double(-s * (self.Phones > 0.0 ? 34 : 29)); o.Y = -32.0; o.VX = Double(-s * 5); o.VY = -13.0; o.Life = 1.3 })
                }
                if t >= Double(blown) * 0.62 {
                    blown += 1
                }
                try tick()
                t += self.dt
            }
        }
        self.ToeUp = 0; self.Toe = 0
        self.tTilt = 0.0
        self.hatTip = 0.0
        self.tSink = 0.0
        self.gazeY = 0.0; self.gazeX = 0.0
        self.tTurn = 0.0
        try self.Wait(0.3)
    }

    // 想一想，头边冒个泡泡：0 托着腮东看西看，1 挠头，2 闭上眼睛点着头想。idea：想到了，泡泡里亮起灯泡
    func Ponder(_ s: Int, _ how: Int, _ idea: Bool) throws {
        self.Hands(0.0)
        self.gazeY = -1.0
        self.ThoughtSide = self.X - Double(s * 80) > self.Left && self.X - Double(s * 80) < self.Right ? -s : s   // 放在不抬手的那边，屏幕边上放不下就换一边
        self.Thought = 0.0
        if how == 0 {
            self.gazeX = Double(s)
            self.hatTip = 2.6
            self.tTilt = -Double(s)
            do {
                var t: Double = 0.0
                while t < 1.7 {
                    self.gazeX = t < 0.8 ? Double(s) : -Double(s)
                    self.Raise(fmod(t, 0.44) < 0.22 ? 0.5 : 0.36)   // 手指一下一下点着
                    try tick()
                    t += self.dt
                }
            }
        } else if how == 1 {
            self.gazeX = -Double(s)
            self.hatTip = 2.6
            self.tTilt = Double(s)
            self.tEye = 0.28
            do {
                var t: Double = 0.0
                while t < 1.4 {
                    if t > 0.6 {
                        self.tEye = 1.0
                    }
                    self.Raise(t < 0.95 ? (fmod(t, 0.24) < 0.12 ? 1.05 : 0.8) : 0.3)
                    try tick()
                    t += self.dt
                }
            }
        } else {
            self.gazeY = 1.0
            self.tEye = 0.28
            do {
                var t: Double = 0.0
                while t < 1.5 {
                    self.Nod = fmod(t, 0.5) < 0.25 ? 0.0 : 2.0
                    try tick()
                    t += self.dt
                }
            }
            self.Nod = 0.0
            self.tEye = 1.0
            self.gazeY = -1.0
            try self.Wait(0.3)
        }
        if idea {
            self.Idea = 0.0
            self.tEye = 1.3
            self.tTilt = 0.0
            self.gazeX = Double(self.ThoughtSide) * 0.8
            self.gazeY = -1.0
            self.hatTip = 4.0
            self.Raise(1.0)
            try self.Wait(0.2)
            self.hatTip = 2.6
            self.Happy = true
            try self.Wait(0.9)
            self.Happy = false
        }
        self.Idea = -1.0; self.Thought = -1.0
        self.Hands(0.0)
        self.tEye = 1.0
        self.hatTip = 0.0
        self.tTilt = 0.0
        self.gazeX = 0.0
        self.gazeY = 1.0
        try self.Wait(0.12)
    }

    // 按住退格删掉一段
    func Erase() throws {
        self.Raise(-0.3)
        self.gazeY = -1.0
        var stop: Double = max(0.0, self.LapText - 16.0)
        try self.Wait(0.15)
        while self.LapText > stop {
            try tick()
            self.LapText -= self.dt * 24.0
        }
        self.LapText = stop
        self.Raise(0.0)
        self.gazeY = 1.0
        try self.Wait(0.2)
    }

    // 进度条：一段快一段慢，中间还会卡住。眼睛跟着它走
    func Load(_ end: Double) throws {
        self.LapShow = 3
        self.LapBar = 0.0
        self.LapTime = 0.0
        var at: [Double] = [0.0, 0.35 + self.rnd.NextDouble() * 0.15, 0.72, 0.9, 1.0]
        var secs: [Double] = [0.55, 0.5, 0.7, 0.2]
        var rest: [Double] = [0.3, 0.15, 0.45, 0.25]
        do {
            var i: Int = 0
            while i < 4 && self.LapBar < end {
                do {
                    var t: Double = 0.0
                    while t < secs[i] && self.LapBar < end {
                        self.LapBar = min(end, at[i] + (at[i + 1] - at[i]) * t / secs[i])
                        self.gazeX = self.LapBar * 1.8 - 0.9
                        try tick()
                        t += self.dt
                    }
                }
                self.LapBar = min(end, at[i + 1])
                if self.LapBar >= end && end < 1.0 {
                    break   // 卡在这儿不动了
                }
                try self.Wait(rest[i])
                i += 1
            }
        }
        if end < 1.0 {
            try self.Wait(0.6)
        }
        self.gazeX = 0.0
    }

    // 打勾了：蹦两下，窗口两边飘下一点彩带，然后不慌不忙收起来
    func Passed(_ s: Int) throws {
        self.LapShow = 4
        self.LapTime = 0.0
        self.tEye = 1.3
        try self.Wait(0.25)
        var top: Double = self.Hat >= 0 ? -62.0 : self.Phones > 0.0 ? -50.0 : -44.0
        do {
            var i: Int = 0
            while i < 18 {
                var d: Int = i % 2 * 2 - 1
                self.Bits.Add(with(Bit()) { o in o.Ribbon = true; o.Kind = i % 5; o.X = Double(d * (30 + self.rnd.Next(6))); o.Y = top - Double(self.rnd.Next(10)); o.VX = Double(d) * (self.rnd.NextDouble() * 75.0 - 45.0); o.VY = -55.0 - self.rnd.NextDouble() * 45.0; o.G = 170.0; o.Life = 4.0 })
                i += 1
            }
        }
        self.Happy = true; self.reeling = true
        self.tEye = 1.0
        self.gazeY = 0.0
        self.hatTip = 0.0
        self.tSink = 0.0
        self.Hands(0.9)
        do {
            var t: Double = 0.0
            while t < 1.9 {
                self.Cheer(t, true)
                try tick()
                t += self.dt
            }
        }
        self.Hop = 0.0
        self.tSink = 0.0
        self.Hands(0.2)
        self.reeling = false
        try self.Wait(0.9)
        self.Happy = false
        self.Hands(0.0)
        self.gazeY = -1.0
        do {
            var t: Double = 0.0
            while t < 0.2 {
                self.LapOpen = 1.0 - Pet.Smooth(t / 0.2)
                try tick()
                t += self.dt
            }
        }
        self.LapOpen = 0.0
        self.LapShow = 0
        self.gazeX = Double(s); self.tTurn = self.gazeX
        self.gazeY = 1.0
        self.Raise(0.9)
        self.tLap = 0.0
        while self.Lap > 0.0 {
            try tick()
        }
        self.Raise(0.0)
        self.gazeY = 0.0; self.gazeX = 0.0
        self.tTurn = 0.0
        try self.Wait(0.5)
        while self.Bits.Exists({ (b: Bit) -> Bool in b.Ribbon }) {
            try tick()   // 等彩带落完再走，不然会跟着一起挪
        }
    }

    func Hands(_ arm: Double) {
        self.tArmR = arm; self.tArmL = self.tArmR
    }
    // ---------- 看书 ----------
    static let Seat: Double = 8.0   // 坐在椅子上抬高多少
    // 冒出来的气泡。两本书随机拿一本：数学书从 1+1 学起，编程书从一只虫子学起，中间随便抽几样，
    // 学晕了，又想通了，结果想通的是 1+1=2，或者重启一下就好
    static let OneOne: Int = 0
    static let Two: Int = 1
    static let Bug: Int = 21
    static let Restart: Int = 22
    static let Symbols: Int = 36
    static let Muddle: Int = 100
    static let Ask: Int = 101
    static let Aha: Int = 102
    static let Bulb: Int = 103
    var Coding: Bool = false   // 拿的是编程书
    var unread: [[Int]] = [[Int](), [Int]()]   // 两本书各自还没抽到的，抽完再从头来

    func Lesson() -> [Int] {
        var all: [Int] = [self.Coding ? Pet.Bug : Pet.OneOne]
        var b: Int = self.Coding ? 1 : 0
        while all.Count < 7 {
            if self.unread[b].Count == 0 {
                do {
                    var i: Int = self.Coding ? Pet.Bug + 2 : 2
                    while i < (self.Coding ? Pet.Symbols : Pet.Bug) {
                        if !all.Contains(i) {
                            self.unread[b].Insert(self.rnd.Next(self.unread[b].Count + 1), i)
                        }
                        i += 1
                    }
                }
            }
            all.Add(self.unread[b][0])
            self.unread[b].RemoveAt(0)
        }
        for k in [Pet.Muddle, Pet.Ask, Pet.Aha, Pet.Bulb, self.Coding ? Pet.Restart : Pet.Two] {
            all.Add(k)
        }
        return all
    }

    func Learn(_ side: Int, _ kind: Int, _ life: Double) {
        self.Bits.Add(with(Bit()) { o in o.Bubble = true; o.Kind = kind; o.X = Double(side * 52); o.Y = -58.0; o.VX = Double(side); o.VY = -4.5; o.Life = life })
    }

    func HopTo(_ from: Double, _ to: Double, _ high: Double, _ secs: Double, _ mid: Double) throws {
        var done: Bool = false
        do {
            var t: Double = 0.0
            while t < secs {
                var k: Double = t / secs
                self.Hop = from + (to - from) * k + sin(Double.pi * k) * high
                if !done && k > mid {
                    done = true
                    self.Chair = !self.Chair
                    self.Poof = 0.0
                }
                try tick()
                t += self.dt
            }
        }
        self.Hop = to
    }

    func LensTo(_ x: Double, _ y: Double, _ secs: Double, _ hand: Bool) throws {
        var fx: Double = self.LensX
        var fy: Double = self.LensY
        do {
            var t: Double = 0.0
            while true {
                var k: Double = Pet.Smooth(min(1.0, t / secs))
                self.LensX = fx + (x - fx) * k
                self.LensY = fy + (y - fy) * k
                if hand {
                    self.PawX = 14.0 + self.LensX * 2.0
                    self.PawY = min(-18.0, -24.0 + self.LensY * 2.0)
                }
                if k >= 1.0 {
                    break
                }
                try tick()
                t += self.dt
            }
        }
    }

    // 在口袋里摸来摸去，掏出单片眼镜。第一次没夹住，滑下来挂在链子上晃，再戴一次
    func LensUp() throws {
        self.Pocket = true; self.Paw = true
        self.PawX = 16.0
        self.PawY = -18.0
        self.tEye = 1.0
        do {
            var t: Double = 0.0
            while t < 1.5 {
                var k: Double = min(1.0, t / 0.15)
                self.PawX = 16.0 - 7.0 * k + (t > 0.2 ? Double(Int(t / 0.13) % 2 * 2) : 0.0)
                self.PawY = -20.0 + 2.0 * k - (t > 0.2 ? Double(Int(t / 0.26) % 2 * 2) : 0.0)
                self.gazeX = t < 0.55 ? 1.0 : t < 1.05 ? -1.0 : 1.0
                self.gazeY = t < 1.05 ? -1.0 : 1.0   // 咦，放哪儿了
                try tick()
                t += self.dt
            }
        }
        self.tEye = 1.2
        self.hatTip = 4.4   // 找到了
        self.Lens = 1.0
        self.LensX = 1.0
        self.LensY = 9.0
        try self.LensTo(1.0, 3.0, 0.22, true)
        self.Pocket = false
        try self.LensTo(9.0, 2.0, 0.2, true)
        self.Glint = 0.0
        self.gazeX = 1.0
        self.gazeY = 0.0
        try self.Wait(0.55)
        self.tEye = 1.0
        self.gazeX = 0.0
        try self.LensTo(0.0, 0.0, 0.28, true)
        self.LensOn = true
        self.Nod = 2.0
        try self.Wait(0.12)
        self.Nod = 0.0
        self.Paw = false
        try self.Wait(0.5)
        self.LensOn = false
        self.tEye = 1.3   // 掉了
        var y: Double = 0.0
        do {
            var t: Double = 0.0
            while y < 9.0 {
                y = 160.0 * t * t
                self.LensY = min(9.0, y)
                self.LensX = y / 9.0 * 4.0
                try tick()
                t += self.dt
            }
        }
        do {
            var t: Double = 0.0
            while t < 1.15 {
                self.LensX = 4.0 + sin(t * 9.0) * 3.0 * (1.0 - t / 1.3)
                self.LensY = 9.0 - abs(sin(t * 9.0)) * (1.0 - t / 1.3)
                if t > 0.2 {
                    self.tEye = 1.0
                    self.gazeX = 0.8
                    self.gazeY = 1.0
                }
                try tick()
                t += self.dt
            }
        }
        self.Paw = true
        try self.LensTo(0.0, 0.0, 0.3, true)
        self.LensOn = true
        self.Nod = 2.0
        self.gazeY = 0.0; self.gazeX = 0.0   // 使劲按一按
        try self.Wait(0.12)
        self.Nod = 0.0
        try self.Wait(0.12)
        self.Nod = 2.0
        try self.Wait(0.12)
        self.Nod = 0.0
        self.Paw = false
        self.Glint = 0.0
        try self.Wait(0.55)
    }

    // 坐进扶手椅，戴上单片眼镜，看一分钟左右的书，身边不断冒出学到的东西
    func Reading() throws {
        self.readIn = 900.0 + self.rnd.NextDouble() * 900.0
        try self.Room(36.0)
        self.tSink = 5.0
        try self.Wait(0.16)
        self.Sink = 0.0; self.tSink = 0.0
        self.Hands(0.8)
        self.gazeY = 1.0
        try self.HopTo(0.0, Pet.Seat, 26.0, 0.52, 0.3)
        self.Happy = true
        self.gazeY = 0.0   // 垫子很软：陷下去，再慢慢弹回来
        var v: Double = -118.0
        var off: Double = 0.0
        do {
            var t: Double = 0.0
            while t < 1.15 {
                v += (-230.0 * off - 13.0 * v) * self.dt
                off += v * self.dt
                self.Hop = Pet.Seat + off
                self.Dent = max(0.0, -off)
                if t > 0.12 {
                    self.Hands(0.35)
                }
                if t > 0.4 {
                    self.Hands(0.0)
                }
                try tick()
                t += self.dt
            }
        }
        self.Hop = Pet.Seat
        self.Dent = 0.0
        self.Happy = false
        try self.Wait(0.2)
        try self.LensUp()
        var side: Int = self.rnd.Next(2) * 2 - 1
        self.Coding = self.Subject < 0 ? self.rnd.Next(2) == 0 : self.Subject == 1
        var upside: Bool = self.Study > 0.0 || self.rnd.Next(2) == 0
        self.gazeY = 1.0
        self.Holding = true
        self.BookBack = upside
        do {
            var t: Double = 0.0
            while t < 0.3 {
                self.Book = max(0.01, Pet.Smooth(t / 0.3))
                try tick()
                t += self.dt
            }
        }
        self.Book = 1.0
        if upside {
            do {
                var t: Double = 0.0
                while t < 1.7 {
                    self.gazeX = -1.0 + 2.0 * min(1.0, fmod(t, 0.8) / 0.7)
                    try tick()
                    t += self.dt
                }
            }
            self.Learn(side, Pet.Ask, 2.0)
            self.gazeX = Double(side)
            self.gazeY = -1.0
            try self.Wait(1.0)
            self.gazeX = 0.0
            self.gazeY = 1.0
            self.tEye = 0.28
            try self.Wait(0.45)
            self.tEye = 1.3
            self.Drops = -side
            try self.Wait(0.4)
            do {
                var t: Double = 0.0
                while t < 0.34 {
                    self.Turning = t / 0.34
                    self.BookBack = self.Turning < 0.5
                    try tick()
                    t += self.dt
                }
            }
            self.Turning = 0.0
            self.BookBack = false
            self.tEye = 1.0
            self.gazeX = 1.0
            self.gazeY = -1.0   // 没人看见吧
            try self.Wait(0.45)
            self.gazeX = -1.0
            try self.Wait(0.45)
            self.Drops = 0
        }
        try self.Wait(0.3)
        var gap: Double = self.Study > 0.0 ? self.Study : 4.2 + self.rnd.NextDouble() * 0.7
        var page: Double = 0.0
        var line: Double = 0.0
        var all: Double = 0.0
        var lesson: [Int] = self.Lesson()
        for kind in lesson {
            self.Learn(side, kind, min(3.4, gap - 0.35))
            if kind == Pet.Muddle {
                self.PageT = 0.0
                page = 0.0
            }
            if kind == Pet.Bulb {
                self.Glint = 0.0
            }
            var react: Double = kind == Pet.Muddle ? 1.9 : kind == Pet.Two || kind == Pet.Restart ? gap : kind >= Pet.Muddle ? 1.6 : 0.0
            do {
                var t: Double = 0.0
                while t < gap {
                    line += self.dt
                    page += self.dt
                    all += self.dt
                    self.tEye = 1.0
                    self.Happy = false
                    self.Drops = 0
                    self.ToeUp = 0; self.Toe = 0
                    self.Nod = 0.0
                    if t < react {
                        line = 0.0
                        if kind == Pet.Muddle {
                            self.tEye = 0.28
                            self.gazeX = Double(Int(t / 0.22) % 2 * 2 - 1)
                            self.gazeY = 1.0
                            self.Drops = side
                        } else if kind == Pet.Ask {
                            self.gazeX = Double(side)
                            self.gazeY = -1.0
                        } else if kind == Pet.Aha {
                            self.tEye = 1.3
                            self.gazeX = 0.0
                            self.gazeY = t < 0.3 ? 0.0 : 1.0
                            self.Nod = t < 0.1 ? 2.0 : 0.0
                        } else if kind == Pet.Bulb {
                            self.gazeY = 0.0; self.gazeX = 0.0
                            self.Happy = t > 0.4
                            self.tEye = t > 0.4 ? 1.0 : 1.3
                        } else {
                            self.gazeY = 0.0; self.gazeX = 0.0
                            self.Happy = true
                            self.Nod = t > 0.5 && t < 1.4 && fmod(t, 0.3) < 0.15 ? 2.0 : 0.0
                        }
                    } else {
                        self.gazeX = -1.0 + 2.0 * min(1.0, line / 1.5)
                        self.gazeY = 1.0   // 一行一行地看
                        if line > 1.62 {
                            line = 0.0
                        }
                        if (kind == lesson[0] || kind == lesson[1]) && t > 0.5 && t < 1.1 {
                            self.Nod = fmod(t, 0.3) < 0.15 ? 2.0 : 0.0   // 这个我会
                        }
                        if fmod(all, 9.0) > 7.0 {
                            self.Toe = Int(all / 0.5) % 2 * 2 - 1
                            self.ToeUp = 1
                        }
                        if self.PageT < 0.0 && page > 4.0 {
                            page = -self.rnd.NextDouble() * 2.0
                            self.PageT = 0.0
                            line = 0.0
                        }
                    }
                    if self.PageT >= 0.0 {
                        self.PageT += self.dt / 0.42
                    }
                    if self.PageT >= 1.0 {
                        self.PageT = -1.0
                    }
                    try tick()
                    t += self.dt
                }
            }
        }
        self.Nod = 0.0
        self.PageT = -1.0
        self.ToeUp = 0; self.Toe = 0
        self.Happy = false
        self.tEye = 1.0
        self.Drops = 0
        try self.Wait(0.2)
        do {
            var t: Double = 0.0
            while t < 0.22 {
                self.Book = 1.0 - Pet.Smooth(t / 0.22)
                try tick()
                t += self.dt
            }
        }
        self.Book = 0.0
        self.Holding = false
        self.gazeY = 0.0; self.gazeX = 0.0
        self.tEye = 1.1
        self.Glint = 0.0
        try self.Wait(0.8)
        self.Happy = true
        do {
            var i: Int = 0
            while i < 4 {
                self.Nod = i % 2 == 0 ? 2.0 : 0.0
                try self.Wait(0.16)
                i += 1
            }
        }
        try self.Wait(0.5)
        self.Happy = false
        self.tEye = 1.0
        self.Paw = true
        self.LensOn = false   // 眼镜塞回口袋
        try self.LensTo(1.0, 3.0, 0.25, true)
        self.Pocket = true
        self.gazeY = 1.0
        try self.LensTo(1.0, 9.0, 0.18, true)
        self.Lens = 0.0
        try self.Wait(0.15)
        self.Pocket = false; self.Paw = false
        self.hatTip = 0.0
        self.gazeY = 0.0
        self.Hands(0.0)
        try self.Wait(0.25)
        do {
            var t: Double = 0.0
            while t < 0.16 {
                self.Dent = 4.0 * sin(Double.pi * t / 0.16)
                self.Hop = Pet.Seat - self.Dent
                try tick()
                t += self.dt
            }
        }
        self.Dent = 0.0
        self.Hop = Pet.Seat
        self.Hands(0.8)
        try self.HopTo(Pet.Seat, 0.0, 22.0, 0.46, 0.4)
        self.Hands(0.0)
        self.Sink = 5.0
        self.Puff()
        try self.Wait(0.6)
    }
    // ---------- 烤棉花糖 ----------
    var Burn: Int = -1   // 0 一定烤好，1 一定烤焦，-1 看运气

    // 火星和烟，不管在演哪一段都照样冒
    func Embers() {
        self.FireT += self.dt
        self.emberIn -= self.dt
        self.readIn -= self.dt
        if self.Poof >= 0.0 {
            self.Poof += self.dt
        }
        if self.Poof > 0.5 {
            self.Poof = -1.0
        }
        if self.Glint >= 0.0 {
            self.Glint += self.dt
        }
        if self.Glint > 0.5 {
            self.Glint = -1.0
        }
        if self.Fire > 0.7 && self.emberIn < 0.0 {
            self.emberIn = 0.35 + self.rnd.NextDouble() * 0.5
            self.Bits.Add(with(Bit()) { o in o.Ember = true; o.X = Double(self.BedSide) * Pet.FireX + (self.rnd.NextDouble() - 0.5) * 12.0; o.Y = -24.0; o.VX = (self.rnd.NextDouble() - 0.5) * 12.0; o.VY = -26.0 - self.rnd.NextDouble() * 14.0; o.Life = 0.7 + self.rnd.NextDouble() * 0.4 })
        }
        if self.Out >= 0.0 {
            self.Out += self.dt
        }
        if self.Broke >= 0.0 {
            self.Broke += self.dt
        }
        if self.Broke > 2.0 {
            self.Broke = -1.0
        }
    }

    func Smoke(_ x: Double, _ y: Double, _ kind: Int) {
        self.Bits.Add(with(Bit()) { o in o.Smoke = true; o.Kind = kind; o.X = x; o.Y = y; o.VX = (self.rnd.NextDouble() - 0.5) * 10.0; o.VY = -22.0 - self.rnd.NextDouble() * 8.0; o.Life = 1.0 + self.rnd.NextDouble() * 0.4 })
    }

    func Blow(_ s: Int, _ y: Double, _ up: Double = 0.0) {
        do {
            var i: Int = 0
            while i < 3 {
                self.Bits.Add(with(Bit()) { o in o.Dust = true; o.X = Double(s * (18 + i * 3)); o.Y = y + Double((i - 1) * 4); o.VX = Double(s * (52 + i * 14)); o.VY = Double((i - 1) * 7) - up; o.Life = 0.3 })
                i += 1
            }
        }
    }

    func Tip(_ x: Double, _ y: Double, _ secs: Double) throws {
        var fx: Double = self.TipX
        var fy: Double = self.TipY
        do {
            var t: Double = 0.0
            while t < secs {
                var k: Double = Pet.Smooth(t / secs)
                self.TipX = fx + (x - fx) * k
                self.TipY = fy + (y - fy) * k
                try tick()
                t += self.dt
            }
        }
        self.TipX = x
        self.TipY = y
    }

    // 东西掉进火里，溅起一圈火星
    func Burst(_ s: Int, _ n: Int) {
        do {
            var i: Int = 0
            while i < n {
                var d: Double = Double(i) - (Double(n - 1)) / 2.0
                self.Bits.Add(with(Bit()) { o in o.Ember = true; o.X = Double(s) * Pet.FireX + d * 4.0; o.Y = -22.0; o.VX = d * 14.0; o.VY = -46.0 - self.rnd.NextDouble() * 24.0; o.G = 60.0; o.Life = 0.55 + self.rnd.NextDouble() * 0.3 })
                i += 1
            }
        }
    }

    // 从树枝上拿下来：收到手边，树枝往外一抽，顺手甩进火里，棉花糖留在手上
    func OffStick(_ s: Int) throws {
        self.Raise(0.1)
        self.gazeY = 0.5
        try self.Tip(32.0, -18.0, 0.3)
        self.AtMouth = true
        self.Stick = 0.0
        self.Twig = 22.0
        self.TwigTurn = 8.0
        self.TwigY = -18.0
        do {
            var t: Double = 0.0
            while t < 0.26 {
                var k: Double = t / 0.26
                self.TwigX = 20.0 + 14.0 * k * k
                try tick()
                t += self.dt
            }
        }
        self.Raise(0.3)
        self.gazeY = 0.0
        do {
            var t: Double = 0.0
            while t < 0.36 {
                var k: Double = t / 0.36
                if k > 0.4 {
                    self.Raise(0.1)
                }
                self.TipY = -18.0 - sin(Double.pi * min(1.0, k * 1.6)) * 4.0
                self.TwigX = 34.0 + (Pet.FireX - 44.0) * k
                self.TwigY = -18.0 - sin(Double.pi * k) * 20.0 + 6.0 * k
                self.TwigTurn = 8.0 - 60.0 * k
                try tick()
                t += self.dt
            }
        }
        self.Twig = 0.0
        self.TipY = -18.0
        self.Burst(s, 5)
        try self.Wait(0.35)
    }

    // 送到嘴边咬一口，放下来嚼
    func Bite(_ chews: Int) throws {
        try self.Tip(18.0, -15.0, 0.2)
        self.Bites -= 1
        self.Nod = 2.0
        try self.Wait(0.1)
        self.Nod = 0.0
        if self.Bites == 0 {
            return
        }
        try self.Tip(self.Bites == 2 ? 30.0 : 26.0, -18.0, 0.24)
        try self.Wait(0.06)
        try self.Chew(chews)
    }

    func Love(_ side: Int) {
        self.Bits.Add(with(Bit()) { o in o.X = Double(side * 17); o.Y = self.Hat < 0 ? -34.0 : -52.0; o.VX = Double(side * 4); o.VY = -14.0; o.Life = 1.4 })
    }

    func Chew(_ n: Int) throws {
        do {
            var i: Int = 0
            while i < n {
                self.Nod = i % 2 == 0 ? 2.0 : 0.0
                try self.Wait(0.13)
                i += 1
            }
        }
        self.Nod = 0.0
    }

    // 点一堆火，坐下来烤一串棉花糖。盯着烤就是金黄的，一走神就着了
    func Roasting() throws {
        self.roastIn = 700.0 + self.rnd.NextDouble() * 600.0
        try self.Room(Pet.FireX + 34.0)
        var s: Int = self.BedSide
        var other: Double = self.X - Double(s) * Pet.FireX   // 别把火生在雪人脚下
        if self.Scene != nil && abs(self.X + Double(s) * Pet.FireX - self.Scene.X - SnowScene.ManX) < 50.0 && other - 34.0 > self.BedL && other + 34.0 < self.BedR {
            self.BedSide = -s; s = self.BedSide
        }
        var burn: Bool = self.Burn < 0 ? self.rnd.Next(100) < 35 : self.Burn == 1
        self.gazeX = Double(s); self.tTurn = self.gazeX
        self.gazeY = 1.0
        self.Raise(0.7)
        try self.Wait(0.2)
        self.Raise(0.2)
        do {
            var t: Double = 0.0
            while t < 0.3 {
                self.Logs = max(0.01, t / 0.3)
                try tick()
                t += self.dt
            }
        }
        self.Logs = 1.0
        for d in [-1, 1] {
            self.Bits.Add(with(Bit()) { o in o.Dust = true; o.X = Double(s) * Pet.FireX + Double(d * 16); o.Y = -2.0; o.VX = Double(d * 26); o.VY = -14.0; o.Life = 0.3 })
        }
        try self.Wait(0.3)
        self.tSink = 5.0
        self.Raise(0.0)   // 坐下，吹两口气，火苗就起来了
        try self.Wait(0.25)
        do {
            var i: Int = 0
            while i < 2 {
                self.tEye = 0.28
                self.Nod = 2.0
                self.Blow(s, -14.0)
                try self.Wait(0.2)
                self.Nod = 0.0
                self.tEye = 1.0
                var from: Double = self.Fire
                var to: Double = i == 0 ? 0.3 : 1.0
                do {
                    var t: Double = 0.0
                    while t < 0.35 {
                        self.Fire = from + (to - from) * t / 0.35
                        try tick()
                        t += self.dt
                    }
                }
                self.Fire = to
                i += 1
            }
        }
        try self.Wait(0.25)
        self.Bites = 3
        self.Roast = 0.0
        self.Stick = 1.0
        self.TipX = 24.0
        self.TipY = -22.0
        self.Raise(0.25)   // 拿出来，伸到火上
        try self.Tip(Pet.FireX - 2.0, -34.0, 0.4)
        self.gazeY = 0.0
        if !burn {
            do {
                var t: Double = 0.0
                while t < 5.6 {
                    self.Roast = min(2.35, t * 0.42)
                    var turn: Bool = t > 2.7 && t < 2.98   // 烤一会儿翻个面
                    if t > 2.84 {
                        self.Flip = true
                    }
                    self.TipY = turn ? -38.0 : Double(-34 + (fmod(t, 1.6) < 0.8 ? 0 : 2))
                    self.Raise(turn ? 0.45 : 0.25)
                    self.hatTip = 0.0
                    try tick()
                    t += self.dt
                }
            }
            self.tEye = 1.1   // 好了
            try self.Tip(38.0, -30.0, 0.3)
            self.gazeY = 0.5
            do {
                var i: Int = 0
                while i < 2 {
                    self.tEye = 0.28
                    self.Nod = 2.0
                    self.Blow(s, -20.0, 26.0)
                    try self.Wait(0.22)
                    self.Nod = 0.0
                    self.tEye = 1.0
                    try self.Wait(0.24)
                    i += 1
                }
            }
            try self.OffStick(s)
            self.Happy = true
            self.gazeY = 0.0; self.gazeX = 0.0
            self.tTurn = Double(s) * 0.5
            try self.Bite(4)
            try self.Bite(4)
            try self.Bite(0)
            self.AtMouth = false
            self.Raise(0.0)
            self.tTurn = 0.0
            try self.Chew(6)
            self.tSink = 6.0   // 咽下去，回味一会儿，才开心得冒爱心
            try self.Wait(0.7)
            self.tSink = 2.0
            self.Hands(0.35)
            self.Love(-1)
            try self.Wait(0.4)
            self.Love(1)
            self.tSink = 0.0
            self.Hands(0.7)
            try self.Wait(0.3)
            do {
                var t: Double = 0.0
                while t < 0.95 {
                    self.Cheer(t, true)
                    try tick()
                    t += self.dt
                }
            }
            self.Hop = 0.0
            self.Hands(0.3)
            self.tSink = 2.0
            try self.Wait(0.25)
            self.Hands(0.0)
            self.tSink = 4.0
            try self.Wait(0.45)
            self.Happy = false
        } else {
            do {
                var t: Double = 0.0
                while t < 1.9 {
                    self.Roast = t * 0.5
                    self.TipY = Double(-34 + (fmod(t, 1.6) < 0.8 ? 0 : 2))
                    try tick()
                    t += self.dt
                }
            }
            self.gazeX = -Double(s); self.tTurn = self.gazeX
            self.gazeY = -1.0
            self.hatTip = 2.6   // 走神了，望着别处吹口哨
            var blown: Int = 0
            var smoke: Double = 0.0
            self.TipY = -32.0
            do {
                var t: Double = 0.0
                while t < 3.0 {
                    self.Roast = min(4.7, 0.95 + t * 1.5)
                    if t >= 0.3 + Double(blown) * 0.62 && blown < 4 {
                        self.Bits.Add(with(Bit()) { o in o.Note = true; o.Kind = blown % 2; o.X = Double(-s * (self.Phones > 0.0 ? 34 : 29)); o.Y = -28.0; o.VX = Double(-s * 5); o.VY = -13.0; o.Life = 1.3 })
                        blown += 1
                    }
                    if t > 1.9 {
                        self.Ablaze = true
                    }
                    smoke -= self.dt
                    if t > 1.3 && smoke < 0.0 {
                        smoke = 0.22
                        self.Smoke(Double(s) * self.TipX, self.TipY - (self.Ablaze ? 18.0 : 8.0), t > 2.2 ? 0 : 1)
                    }
                    try tick()
                    t += self.dt
                }
            }
            self.hatTip = 0.0
            self.gazeX = Double(s); self.tTurn = self.gazeX
            self.gazeY = 0.0
            self.tEye = 1.3
            self.tSink = 0.0
            self.Drops = -s
            self.Raise(0.6)   // 糟了
            try self.Tip(42.0, -40.0, 0.16)
            try self.Wait(0.3)
            do {
                var i: Int = 0
                while i < 3 {
                    self.tEye = 0.28
                    self.Nod = 2.0
                    self.Blow(s, -26.0, 34.0)
                    try self.Wait(0.14)
                    self.Nod = 0.0
                    self.tEye = 1.2
                    if i == 2 {
                        self.Ablaze = false
                        do {
                            var n: Int = 0
                            while n < 3 {
                                self.Smoke(Double(s) * self.TipX + Double((n - 1) * 5), self.TipY - 8.0 - Double(n * 3), n % 2)
                                n += 1
                            }
                        }
                    }
                    try self.Wait(0.16)
                    i += 1
                }
            }
            self.Drops = 0
            self.tEye = 1.0
            self.tSink = 5.0
            self.Raise(0.1)
            try self.Tip(32.0, -24.0, 0.35)
            self.gazeY = 0.5
            smoke = 0.2
            self.tEye = 1.1
            do {
                var t: Double = 0.0
                while t < 0.8 {
                    smoke -= self.dt
                    if smoke < 0.0 {
                        smoke = 0.45
                        self.Smoke(Double(s) * self.TipX, self.TipY - 8.0, 1)
                    }
                    try tick()
                    t += self.dt
                }
            }
            self.Broke = 0.0
            self.gazeX = 0.0; self.tTurn = 0.0
            self.gazeY = -1.0   // 心碎了
            try self.Wait(0.72)
            self.gazeY = 1.0
            self.tEye = 0.28
            self.tSink = 6.0
            self.Nod = 2.0
            try self.Wait(1.15)
            self.Nod = 0.0
            self.tEye = 1.0
            self.tSink = 3.0
            self.gazeX = Double(s); self.tTurn = self.gazeX
            self.gazeY = 0.0
            try self.Wait(0.2)
            self.Raise(0.9)   // 举起来，连树枝一起丢进火里
            try self.Tip(26.0, -44.0, 0.22)
            try self.Wait(0.1)
            self.Stick = 0.0
            self.Twig = 14.0
            self.Raise(0.1)
            self.tSink = 5.0
            do {
                var t: Double = 0.0
                while t < 0.42 {
                    var k: Double = t / 0.42
                    self.TwigTurn = 60.0 - 130.0 * k
                    self.TwigX = 18.0 + (Pet.FireX - 22.0) * k
                    self.TwigY = -32.0 - sin(Double.pi * k) * 18.0 + 10.0 * k
                    try tick()
                    t += self.dt
                }
            }
            self.Twig = 0.0
            self.Bites = 0
            self.Burst(s, 7)
            do {
                var i: Int = 0
                while i < 3 {
                    self.Smoke(Double(s) * Pet.FireX + Double((i - 1) * 6), Double(-30 - i * 4), i % 2)
                    i += 1
                }
            }
            try self.Wait(0.7)
            self.tEye = 0.28
            self.Nod = 2.0   // 叹口气
            try self.Wait(0.55)
            self.Nod = 0.0
            self.tEye = 1.0
            try self.Wait(0.25)
        }
        self.gazeX = Double(s); self.tTurn = self.gazeX
        self.gazeY = 1.0
        self.Raise(0.3)
        self.tSink = 4.0   // 吹灭，收走
        try self.Wait(0.2)
        self.tEye = 0.28
        self.Nod = 2.0
        self.Blow(s, -14.0)
        do {
            var t: Double = 0.0
            while t < 0.3 {
                self.Fire = 1.0 - t / 0.3
                try tick()
                t += self.dt
            }
        }
        self.Fire = 0.0
        self.Nod = 0.0
        self.tEye = 1.0
        self.Smoke(Double(s) * Pet.FireX, -10.0, 1)
        self.Smoke(Double(s) * Pet.FireX + 4.0, -14.0, 1)
        try self.Wait(0.5)
        self.Raise(0.7)
        self.Out = 0.0
        try self.Wait(0.09)
        self.Logs = 0.0
        try self.Wait(0.4)
        self.Out = -1.0
        self.Raise(0.0)
        self.tSink = 0.0
        self.gazeY = 0.0; self.gazeX = 0.0
        self.tTurn = 0.0
        try self.Wait(0.4)
    }

    // ---------- 钓鱼 ----------
    // 甩竿，等鱼上钩，拉上来举给你看，再收起来
    func GoFishing() throws {
        self.fishIn = 600.0 + self.rnd.NextDouble() * 500.0
        try self.Room(Pet.PoolX + 34.0)
        var s: Int = self.BedSide
        var other: Double = self.X - Double(s) * Pet.PoolX   // 别把水面开在雪人脚下
        if self.Scene != nil && abs(self.X + Double(s) * Pet.PoolX - self.Scene.X - SnowScene.ManX) < 50.0 && other - 34.0 > self.BedL && other + 34.0 < self.BedR {
            self.BedSide = -s; s = self.BedSide
        }
        self.gazeX = Double(s); self.tTurn = self.gazeX
        self.Raise(0.7)
        self.RodAngle = 60.0
        self.RodBend = 0.0
        try self.Wait(0.15)
        self.reeling = true
        do {
            var t: Double = 0.0
            while t < 0.25 {
                self.Rod = Pet.Smooth(t / 0.25)
                try tick()
                t += self.dt
            }
        }
        self.Rod = 1.0
        do {
            var i: Int = 2 + self.rnd.Next(2)
            while i > 0 {
                try self.Cast(s)
                var f: Fish! = self.Wish != nil ? self.Wish : self.Pick()
                self.Glow = self.rnd.NextDouble() < self.GlowChance
                try self.Nibble(s)
                if f.Heavy == 2 && self.rnd.Next(4) == 0 {
                    try self.Lost(s)
                    i -= 1
                    continue
                }
                if f.Odd > 0 {
                    try self.LandOdd(s, f)
                } else {
                    try self.Land(s, f)
                }
                try self.Show(s, f)
                i -= 1
            }
        }
        self.gazeY = 0.0
        self.tEye = 1.0
        self.reeling = true   // 收工
        self.Raise(0.7)
        do {
            var t: Double = 0.0
            while t < 0.25 {
                self.Rod = 1.0 - Pet.Smooth(t / 0.25)
                self.Pool = min(self.Pool, self.Rod)
                try tick()
                t += self.dt
            }
        }
        self.Pool = 0.0; self.Rod = 0.0
        self.reeling = false
        self.Raise(0.0)
        self.gazeX = 0.0
        self.tTurn = 0.0
        try self.Wait(0.4)
    }

    func Swing(_ angle: Double, _ bend: Double, _ secs: Double) throws {
        var a: Double = self.RodAngle
        var b: Double = self.RodBend
        do {
            var t: Double = 0.0
            while t < secs {
                var k: Double = Pet.Smooth(t / secs)
                self.RodAngle = a + (angle - a) * k
                self.RodBend = b + (bend - b) * k
                try tick()
                t += self.dt
            }
        }
        self.RodAngle = angle
        self.RodBend = bend
    }

    // 往后一扬，往前一甩，浮漂划一道弧落进水里
    func Cast(_ s: Int) throws {
        self.reeling = true
        self.RodRest = false
        self.Line = 0
        self.tEye = 1.0
        self.gazeX = Double(s)
        self.gazeY = 0.0
        self.tTurn = Double(s)
        self.Raise(0.9)
        self.tTilt = -Double(s)
        try self.Swing(118.0, 8.0, 0.3)
        try self.Wait(0.12)
        self.tTilt = Double(s)
        self.Raise(0.3)
        try self.Swing(38.0, -22.0, 0.11)
        var x0: Double = Double(s * 62)
        var y0: Double = -54.0
        self.Line = 1
        self.Sunk = false
        do {
            var t: Double = 0.0
            while t < 0.47 {
                var k: Double = t / 0.47
                self.BobX = x0 + (Double(s) * Pet.PoolX - x0) * k
                self.BobY = y0 * (1.0 - k * k) - sin(Double.pi * k) * 20.0
                self.RodAngle = 38.0 + 6.0 * k
                self.RodBend = -22.0 * (1.0 - k) + 10.0 * k
                try tick()
                t += self.dt
            }
        }
        self.BobX = Double(s) * Pet.PoolX
        self.BobY = 0.0
        self.tTilt = 0.0
        self.Splash(Double(s) * Pet.PoolX, 4)
        do {
            var t: Double = 0.0
            while t < 0.22 {
                self.Pool = max(self.Pool, Pet.Smooth(t / 0.22))
                try tick()
                t += self.dt
            }
        }
        self.Pool = 1.0
        self.reeling = false
        self.Raise(0.05)
    }

    func Splash(_ x: Double, _ n: Int) {
        self.Ring = 0.0
        do {
            var i: Int = 0
            while i < n {
                self.Bits.Add(with(Bit()) { o in o.Dust = true; o.White = i % 3 == 0; o.X = x + (self.rnd.NextDouble() - 0.5) * 14.0; o.Y = -4.0; o.VX = (self.rnd.NextDouble() - 0.5) * 60.0; o.VY = -40.0 - self.rnd.NextDouble() * 45.0; o.G = 260.0; o.Life = 0.8 })
                i += 1
            }
        }
    }

    // 有长有短：多半在 low 和 mid 之间，有时拖得很久，最久到 high
    func Vary(_ low: Double, _ mid: Double, _ high: Double) -> Double {
        var k: Double = self.rnd.NextDouble()
        return self.rnd.NextDouble() < 0.6 ? low + (mid - low) * k : mid + (high - mid) * k * k
    }

    // 盯着浮漂等，有时一甩下去就上钩，有时要等很久。有时等困了，有时哼两句，有时是假动静
    func Nibble(_ s: Int) throws {
        self.gazeX = Double(s)
        self.gazeY = 1.0
        self.tTurn = Double(s)
        var wait: Double = self.Vary(1.2, 5.0, 14.0)
        var note: Double = 0.5
        var sleepy: Double = max(1.2, wait * 0.35)
        var fake: Double = 1.4 + self.rnd.NextDouble()
        var mood: Int = self.rnd.Next(3)
        do {
            var t: Double = 0.0
            while t < wait {
                self.BobY = fmod(t, 1.6) < 0.8 ? 0.0 : Pet.Cell2
                if mood == 0 && t > sleepy {
                    self.tEye = 0.28
                    self.Nod = fmod(t, 1.6) < 1.1 ? 0.0 : 2.0
                }
                if mood == 1 && t > note {
                    note += fmod(note, 5.0) < 2.3 ? 0.6 : 2.6
                    self.Bits.Add(with(Bit()) { o in o.Note = true; o.Kind = self.rnd.Next(2); o.X = Double(-s * 26); o.Y = -30.0; o.VX = Double(-s * 5); o.VY = -13.0; o.Life = 1.3 })
                }
                if mood == 2 && t > fake && t < fake + 0.5 && fake + 0.9 < wait {
                    self.BobY = fmod(t, 0.2) < 0.1 ? Pet.Cell2 : 0.0
                    self.tEye = 1.1
                    self.tTilt = Double(s)
                    if self.Ring > 0.3 {
                        self.Ring = 0.0
                    }
                } else if mood == 2 {
                    self.tTilt = 0.0
                    self.tEye = 1.0
                    if t > fake + 0.5 {
                        fake = t + 1.8 + self.rnd.NextDouble() * 3.0
                    }
                }
                try tick()
                t += self.dt
            }
        }
        self.Nod = 0.0
        self.tTilt = 0.0
        self.tEye = 1.3
        self.Sunk = true
        self.Splash(Double(s) * Pet.PoolX, 5)   // 上钩了！
        try self.Wait(0.22)
    }
    static let Cell2: Double = -2.0

    // 拽多久：越大的鱼越久，每次都不一样
    func Fight(_ heavy: Int) -> Double {
        var k: Double = self.rnd.NextDouble()
        return heavy == 0 ? 1.0 + k : heavy == 1 ? 1.5 + 1.5 * k : 3.4 + 2.6 * k
    }

    // 拉扯：人被拽过去又拉回来
    func Pull(_ s: Int, _ secs: Double, _ bend: Double) throws {
        var hard: Bool = bend > 40.0
        self.reeling = true
        self.Strain = true
        self.tEye = 1.0
        self.Raise(0.45)
        if hard {
            self.tBoth = 1.0
            self.tSink = 3.0
            self.Raise(0.25)
        }
        var from: Double = self.RodAngle
        var splash: Double = 0.3
        var t: Double = 0.0
        try every({
            t += self.dt
            var k: Double = min(1.0, t / 0.15)
            var tug: Double = fmod(t, 0.7) < 0.42 ? 1.0 : 0.0
            self.RodAngle = from + ((hard ? 52.0 : 66.0) - from) * k
            self.RodBend = (bend + Double(Int(t * 14.0) % 2 * 5) - tug * 6.0) * k
            self.BobX = Double(s) * (Pet.PoolX + round2(sin(t * 9.0) * bend / 12.0))
            self.tTilt = hard && tug == 0.0 ? Double(s) : Double(-s * 3)
            if t > splash {
                splash += 0.32
                self.Splash(self.BobX, 3)
            }
        }) { try self.Struggle(secs, s) }
        self.Strain = false
        self.tBoth = 0.0
        self.tSink = 0.0
    }

    func Land(_ s: Int, _ f: Fish!) throws {
        try self.Pull(s, self.Fight(f.Heavy), Double(30 + f.Heavy * 22))
        self.Splash(Double(s) * Pet.PoolX, 6 + f.Heavy * 4)
        self.Catch = f
        self.Line = 2
        self.Sunk = false
        self.tTilt = -Double(s)
        self.tEye = 1.3
        self.Raise(0.8)
        self.gazeY = -1.0
        var from: Double = self.RodAngle
        var bend: Double = self.RodBend
        var low: Double = Double(f.Wide)
        var high: Double = Double(min(-18 + f.High, -f.High))
        let secs: Double = 0.63
        do {
            var t: Double = 0.0
            while t < secs {
                var k: Double = t / secs
                self.CatchX = Double(s) * Pet.PoolX * (1.0 - k)
                self.CatchY = low + (high - low) * k - sin(Double.pi * k) * (Double(46 + f.High))
                self.CatchTurn = k < 0.3 ? 1 : k < 0.5 ? 2 : k < 0.7 ? 3 : 0   // 1 是头朝上
                self.RodAngle = from + (88.0 - from) * min(1.0, k * 2.0)
                self.RodBend = bend * (1.0 - min(1.0, k * 2.5))
                if k > 0.5 {
                    self.Line = 0
                    self.RodRest = true
                    self.Raise(0.0)
                }
                try tick()
                t += self.dt
            }
        }
        self.CatchTurn = 0
        self.CatchX = 0.0
        self.CatchY = high
        self.Holding = true
        self.Caught(f)
        self.Line = 0
        self.RodRest = true
        self.Nod = 2.0
        self.tTilt = 0.0
        self.gazeX = 0.0
        self.gazeY = 1.0
        self.tTurn = 0.0
        do {
            var i: Int = 0
            while i < (f.Junk ? 0 : 5) {
                self.Flop = i % 2 * 2 - 1
                self.Nod = i == 0 ? 2.0 : 0.0
                if i < 3 {
                    self.Bits.Add(with(Bit()) { o in o.Dust = true; o.X = Double((i - 1) * 14); o.Y = -14.0; o.VX = Double((i - 1) * 40); o.VY = -50.0; o.G = 260.0; o.Life = 0.6 })
                }
                try self.Wait(0.1)
                i += 1
            }
        }
        self.Flop = 0
        self.Nod = 0.0
    }

    // 从一处飞到另一处，中途拱起 hump
    func Fly(_ x: Double, _ y: Double, _ hump: Double, _ secs: Double) throws {
        var fx: Double = self.CatchX
        var fy: Double = self.CatchY
        do {
            var t: Double = 0.0
            while t < secs {
                var k: Double = t / secs
                self.CatchX = fx + (x - fx) * k
                self.CatchY = fy + (y - fy) * k - sin(Double.pi * k) * hump
                self.Follow()
                try tick()
                t += self.dt
            }
        }
        self.CatchX = x
        self.CatchY = y
    }

    // 眼睛和脸都跟着它转；往上看的时候帽檐抬起来，不挡眼睛
    func Follow() {
        self.gazeX = max(-1.0, min(1.0, self.CatchX / 34.0))
        self.gazeY = max(-1.0, min(1.0, (self.CatchY + 30.0) / 22.0))
        if self.gazeX == 0.0 && self.gazeY == 0.0 {
            self.gazeY = 0.01
        }
        self.tTurn = self.gazeX
        self.hatTip = self.gazeY < -0.3 ? 4.4 : 0.0
    }

    // 古怪的东西各有各的上法，最后都抱在怀里
    func LandOdd(_ s: Int, _ f: Fish!) throws {
        var low: Double = Double(f.Wide)
        var high: Double = Double(min(-18 + f.High, -f.High))
        var pool: Double = Double(s) * Pet.PoolX
        self.CatchTurn = 0
        self.CatchSize = 1.0
        self.OddT = -1.0
        self.OddA = 0.0
        try self.Pull(s, self.Fight(0), 34.0)
        self.Splash(pool, 7)
        self.Catch = f
        self.Sunk = false
        self.Line = 0
        self.tTilt = 0.0
        self.tEye = 1.3
        self.CatchX = pool
        self.CatchY = low
        self.RodRest = true
        self.Raise(0.0)
        if f.Odd == 1 {
            self.OddT = 0.0
            self.CatchY = -4.0
            self.Follow()
            try self.Wait(0.4)
            self.tEye = 1.1
            var px: [Double] = [66.0, 52.0, 60.0, 30.0, -30.0, -24.0]
            var py: [Double] = [-44.0, -66.0, -58.0, -76.0, -72.0, -60.0]
            var secs: [Double] = [0.32, 0.24, 0.14, 0.34, 0.5, 0.16]
            do {
                var i: Int = 0
                while i < 6 {
                    var fx: Double = self.CatchX
                    var fy: Double = self.CatchY
                    do {
                        var t: Double = 0.0
                        while t < secs[i] {
                            var k: Double = Pet.Smooth(t / secs[i])
                            self.CatchX = fx + (Double(s) * px[i] - fx) * k
                            self.CatchY = fy + (py[i] - fy) * k
                            self.Follow()
                            try tick()
                            t += self.dt
                        }
                    }
                    try self.Wait(i == 2 ? 0.35 : i == 4 ? 0.3 : 0.12)
                    i += 1
                }
            }
            try self.Fly(0.0, high - 8.0, 0.0, 0.34)
            try self.Wait(0.25)
            self.OddT = -1.0   // 松开鼠标
            try self.Fly(0.0, high, 0.0, 0.08)
        } else if f.Odd == 2 {
            self.OddT = 0.0
            self.Hands(0.5)
            var top: Double = self.Hat >= 0 ? -58.0 : -44.0
            var g: Double = 470.0
            var peak: Double = -106.0
            var vy: Double = -sqrt(-2.0 * g * peak)
            var secs: Double = (-vy + sqrt(vy * vy + 2.0 * g * top)) / g
            do {
                var t: Double = 0.0
                while t < secs {
                    self.CatchX = pool * (1.0 - t / secs)
                    self.CatchY = vy * t + g * t * t / 2.0
                    self.OddA = Double(s * 720) * t / secs
                    if t < 0.3 && self.rnd.Next(4) == 0 {
                        self.Bits.Add(with(Bit()) { o in o.Dust = true; o.X = self.CatchX; o.Y = self.CatchY + 6.0; o.VX = (self.rnd.NextDouble() - 0.5) * 40.0; o.VY = -20.0; o.G = 260.0; o.Life = 0.6 })
                    }
                    self.Follow()
                    try tick()
                    t += self.dt
                }
            }
            self.OddA = Double(s * 720)
            self.CatchX = 0.0
            self.Strain = true
            self.hatTip = 0.0
            self.tTurn = 0.0
            self.Stars = true
            self.DizzyT = 0.0
            self.Hands(0.0)
            do {
                var t: Double = 0.0
                while t < 0.1 {
                    var k: Double = sin(Double.pi * min(1.0, t / 0.1))
                    self.CatchFlat = 0.35 * k
                    self.CatchY = top + 6.0 * k
                    self.Nod = 6.0 * k
                    self.tSink = 5.0
                    self.DizzyT += self.dt
                    try tick()
                    t += self.dt
                }
            }
            self.CatchFlat = 0.0
            self.tSink = 0.0
            self.Nod = 2.0
            self.Hands(0.3)
            vy = -sqrt(2.0 * g * 24.0)
            secs = (-vy + sqrt(vy * vy + 2.0 * g * (high - top))) / g
            do {
                var t: Double = 0.0
                while t < secs {
                    self.DizzyT += self.dt
                    self.CatchY = top + vy * t + g * t * t / 2.0
                    self.OddA = Double(s) * (720.0 + 360.0 * t / secs)
                    if t > 0.12 {
                        self.Nod = 0.0
                    }
                    if t > 0.28 {
                        self.Strain = false
                        self.tEye = 1.1
                    }
                    try tick()
                    t += self.dt
                }
            }
            self.Strain = false
            self.OddT = -1.0
            self.OddA = 0.0
            self.Stars = false
            self.tSink = 4.0
        } else {
            self.Glitch = true
            var px: [Double] = [80.0, 80.0, 46.0, 78.0, 20.0, 58.0, -40.0, 34.0]
            var py: [Double] = [-10.0, -34.0, -52.0, -16.0, -76.0, -36.0, -60.0, -50.0]
            var size: [Double] = [1.0, 1.7, 0.6, 1.0, 2.2, 0.8, 1.4, 1.0]
            do {
                var i: Int = 0
                while i < 8 {
                    self.CatchX = Double(s) * px[i]
                    self.CatchY = py[i]
                    self.CatchSize = size[i]
                    self.Follow()
                    try self.Wait(i % 3 == 0 ? 0.26 : 0.13)
                    self.CatchX = Double(s * 900)
                    try self.Wait(0.05)
                    i += 1
                }
            }
            self.CatchSize = 1.0
            self.Glitch = false
        }
        self.hatTip = 0.0
        self.tSink = 0.0
        self.OddT = -1.0
        self.CatchTurn = 0
        self.CatchX = 0.0
        self.CatchY = high
        self.Holding = true
        self.Caught(f)
        self.Line = 0
        self.RodRest = true
        self.tTilt = 0.0
        self.tEye = 1.0
        self.gazeX = 0.0
        self.gazeY = 1.0
        self.tTurn = 0.0
        self.Nod = 2.0
        if f.Odd == 3 && !self.Glow {
            self.Holding = false
            self.CatchX = Double(-s * 36)
            self.CatchY = -22.0
            self.gazeX = -Double(s); self.tTurn = self.gazeX
            self.gazeY = 0.01
            if s > 0 {
                self.ArmL = 0.15; self.tArmL = 0.15
            } else {
                self.ArmR = 0.15; self.tArmR = 0.15
            }
        }
        try self.Wait(0.12)
        self.Nod = 0.0
        try self.Wait(0.3)
    }

    func Show(_ s: Int, _ f: Fish!) throws {
        self.tEye = 1.0
        self.reeling = false
        if f.Junk && !self.Glow {
            if f.Odd == 3 {
                self.hatTip = 2.6
                self.Baffled = 0.0
                do {
                    var t: Double = 0.0
                    while t < 1.7 {
                        self.Baffled += self.dt
                        self.gazeX = t > 0.95 && t < 1.4 ? 0.0 : -Double(s); self.tTurn = self.gazeX
                        self.gazeY = 0.01
                        self.tEye = t < 0.4 ? 1.3 : t > 0.6 && t < 0.7 ? 0.15 : 1.0
                        try tick()
                        t += self.dt
                    }
                }
                self.Baffled = -1.0
                self.tEye = 1.0
                self.hatTip = 0.0
            } else {
                try self.Wait(0.55)
            }
            self.gazeY = 0.01
            if f.Odd != 3 {
                self.Speechless = 0.0
                while self.Speechless < 1.75 {
                    try tick()
                    self.Speechless += self.dt
                }
                self.Speechless = -1.0
            }
        } else {
            try self.Wait(0.25)
            try self.HoldUp(self.Hat >= 0 ? -30.0 : -32.0)
            var shown: Double = f.Rare || self.Glow ? 3.0 : f.Heavy == 2 ? 2.3 : 1.7
            var hops: Int = f.Rare || self.Glow ? 2 : self.rnd.Next(100) < (f.Heavy == 2 ? 60 : 35) ? 1 : 0   // 有时高兴得蹦两下，稀有的一定蹦
            self.Rays = self.Glow
            self.Shine = 0.0
            while self.Shine < shown {
                self.Cheer(self.Shine < 1.75 ? self.Shine - 0.35 : hops > 1 ? self.Shine - 1.75 : 9.0, hops > 0)
                try tick()
                self.Shine += self.dt
            }
            self.Hop = 0.0
            self.Rays = false
            try self.PutAway()
            self.Happy = false
            self.tEye = 1.0
            self.tTurn = Double(s); self.gazeX = self.tTurn
            self.RodRest = false
            self.Raise(0.4)
            try self.Wait(0.15)
            return
        }
        self.Holding = false
        self.reeling = true
        self.tEye = 1.0
        self.gazeY = 0.0
        self.tTurn = -Double(s); self.gazeX = self.tTurn
        self.tArmR = 0.8; self.tArmL = 0.8   // 往身后一扔，后面的事就归重力管了
        self.Toss(f, self.X + self.CatchX, self.Y + self.CatchY, -s)
        self.Catch = nil
        self.CatchTurn = 0
        try self.Wait(0.5)
        self.Hands(0.0)
        self.tTurn = Double(s); self.gazeX = self.tTurn
        try self.Wait(0.35)
        self.RodRest = false
        self.Raise(0.4)
        try self.Wait(0.15)
    }

    // 一轮蹦两下，先低后高，每下之前蹲一蹲
    func Cheer(_ t: Double, _ on: Bool) {
        var t: Double = t
        var hop: Double = 0.0
        var sink: Double = 0.0
        for high in [5.0, 8.0] {
            if !on || t < 0.0 {
                break
            }
            var v: Double = sqrt(2.0 * Pet.Gravity * high)
            var air: Double = 2.0 * v / Pet.Gravity
            if t < 0.12 {
                sink = 4.0
                break
            }
            t -= 0.12
            if t < air {
                hop = v * t - Pet.Gravity * t * t / 2.0
                self.Sink = 0.0
                break
            }
            t -= air
        }
        self.Hop = hop
        self.tSink = sink
    }

    // 太大了：线断了，往后一仰，看着空空的竿子
    func Lost(_ s: Int) throws {
        try self.Pull(s, self.Fight(2), 78.0)
        self.Line = 0
        self.Sunk = false
        self.Splash(Double(s) * Pet.PoolX, 8)
        self.tEye = 1.3
        self.tTilt = Double(-s * 3)
        self.Hands(0.9)
        try self.Swing(112.0, -14.0, 0.09)
        try self.Swing(74.0, 0.0, 0.3)
        self.tTilt = 0.0
        self.Raise(0.2)
        if s > 0 {
            self.tArmL = 0.0
        } else {
            self.tArmR = 0.0
        }
        try self.Wait(0.5)
        self.tEye = 0.28
        self.gazeY = 1.0
        self.Nod = 2.0
        try self.Wait(1.1)
        self.Nod = 0.0
        self.tEye = 1.0
        self.reeling = false
    }

    // 下一条是什么：最近钓过的不重复，常见的多，稀有的少
    func Pick() -> Fish! {
        var sum: Int = 0
        for f in Fish.All {
            if !self.lately.Contains(f) {
                sum += f.Chance
            }
        }
        var r: Int = self.rnd.Next(sum)
        for f in Fish.All {
            if self.lately.Contains(f) {
                continue
            }
            r -= f.Chance
            if r >= 0 {
                continue
            }
            self.lately.Add(f)
            while self.lately.Count > 14 {
                self.lately.RemoveAt(0)
            }
            return f
        }
        return Fish.All[0]
    }

    // 两只手轮流噼里啪啦敲，偶尔顿一下。gap 是两下之间隔多久
    func Typing(_ secs: Double, _ gap: Double) throws {
        var next: Double = 0.0
        var left: Bool = false
        do {
            var t: Double = 0.0
            while t < secs {
                next -= self.dt
                if next <= 0.0 {
                    left = !left
                    next = gap + (self.rnd.Next(12) == 0 ? 0.22 : 0.0)
                    self.tArmL = left ? 0.1 : -0.3; self.ArmL = self.tArmL
                    self.tArmR = left ? -0.3 : 0.1; self.ArmR = self.tArmR
                    self.LapText += 1.7
                }
                var up: Bool = fmod(t, 1.7) > 1.1   // 低头敲一会儿，抬眼看看窗口
                self.gazeX = up ? 0.0 : fmod(t, 1.1) < 0.55 ? -0.8 : 0.8
                self.gazeY = up ? -1.0 : 1.0
                self.hatTip = up ? 2.6 : 0.0
                try tick()
                t += self.dt
            }
        }
        self.gazeX = 0.0
        self.gazeY = 1.0
        self.hatTip = 0.0
    }

    // 键盘两边扬起一点灰
    func Puff() {
        for d in [-1, 1] {
            self.Bits.Add(with(Bit()) { o in o.Dust = true; o.X = Double(d * 20); o.Y = -2.0; o.VX = Double(d * 26); o.VY = -14.0; o.Life = 0.3 })
        }
    }

    // 靠床那边的手
    func Raise(_ arm: Double) {
        if self.BedSide < 0 {
            self.tArmL = arm
        } else {
            self.tArmR = arm
        }
    }

    // 床上床下的跳：横着挪 dx，落到 to 那么高，中途拱起 hump。床的位置不变
    func Leap(_ dx: Double, _ to: Double, _ hump: Double, _ secs: Double) throws {
        var from: Double = self.Rise
        var k: Double = 0.0
        while k < 1.0 {
            var step: Double = min(1.0 - k, self.dt / secs)
            k += step
            self.X += dx * step
            self.BedOff -= dx * step
            self.tRise = k >= 1.0 ? to : from + (to - from) * k + sin(Double.pi * k) * hump; self.Rise = self.tRise
            try tick()
        }
        if abs(self.BedOff) < 0.01 {
            self.BedOff = 0.0
        }
    }

    var BedL: Double {
        return self.On != nil ? max(self.Left, self.On.L) : self.RunEdge(-1)
    }

    var BedR: Double {
        return self.On != nil ? min(self.Right, self.On.R) : self.RunEdge(1)
    }

    // 踩上雪橇，一下一下发力越来越快，直到撞上屏幕边
    func Skate() throws {
        var l: Double = self.X - self.Left
        var r: Double = self.Right - self.X
        var dir: Int = l < 300.0 ? 1 : r < 300.0 ? -1 : self.rnd.Next(2) * 2 - 1
        if l < 300.0 && r < 300.0 {
            dir = l > r ? -1 : 1
        }
        self.tTurn = 0.0
        self.tSink = 5.0
        try self.Wait(0.25)
        self.tSink = 0.0
        self.Skates = true
        self.BedSide = -dir
        self.tTurn = Double(dir)
        try self.Wait(0.5)
        self.skating = true
        self.bonk = 0
        var beat: Double = 0.0
        var kicks: Int = 0
        do {
            var t: Double = 0.0
            while self.bonk == 0 && t < 40.0 {
                var room: Double = dir > 0 ? self.Right - Pet.HalfW - self.X : self.X - self.Left - Pet.HalfW
                if self.Airborne {
                    self.tArmR = 1.0; self.tArmL = 1.0
                    self.tEye = 1.25
                    self.tTilt = 0.0; self.tLean = 0.0; self.tPush = 0.0
                    beat = 0.0
                    try tick()
                    t += self.dt
                    beat += self.dt
                    continue
                }
                if self.lastFall > self.HighFall {
                    break   // 从很高的地方冲下来，站不住了
                }
                if self.rnd.NextDouble() < abs(self.VX) * self.dt * 0.12 {
                    self.Spray(dir)   // 滑得越快，扬起的雪越多
                }
                if room < abs(self.VX) * 0.45 {
                    self.tEye = 1.3
                    self.tLean = -Double(dir)
                    self.tTilt = Double(-dir * 2)
                    self.tPush = -0.6
                    self.tArmL = 0.8 + 0.3 * sin(t * 34.0)
                    self.tArmR = 0.8 - 0.3 * sin(t * 34.0)
                } else {
                    var cycle: Double = 0.62
                    var kick: Bool = beat < 0.26
                    if beat >= cycle {
                        beat = 0.0
                        kicks += 1
                    }
                    self.tEye = 1.0
                    self.tLean = Double(dir)
                    self.tTilt = kick ? Double(dir * 2) : Double(dir)
                    self.tPush = kick ? 1.0 : 0.0
                    self.tSink = kick ? 2.0 : 0.0
                    var odd: Bool = kicks % 2 == 0   // 手臂左右交替摆
                    self.tArmL = kick == odd ? 0.45 : -0.35
                    self.tArmR = kick == odd ? -0.35 : 0.45
                    if kick {
                        self.VX += Double(dir * 330) * self.dt
                        if abs(self.VX) > Pet.TopSpeed {
                            self.VX = Double(dir) * Pet.TopSpeed
                        }
                        if self.rnd.Next(5) == 0 {
                            self.Spray(dir)
                        }
                    }
                }
                try tick()
                t += self.dt
                beat += self.dt
            }
        }
        try self.Crash(dir)
    }

    // 撞墙：脸贴上去，弹回来，仰面摔倒，颠一下再滑一段，躺着冒星星，爬起来晕头转向，最后甩甩脑袋
    func Crash(_ dir: Int) throws {
        var wall: Bool = self.bonk != 0
        self.skating = false
        self.bonk = 0
        self.tPush = 0.0
        self.tTurn = 0.0
        self.tArmR = 1.0; self.tArmL = 1.0
        if wall {
            self.VX = 0.0
            self.Strain = true
            self.tLean = Double(dir)
            self.tSink = 3.0
            self.pomPull = Double(dir * 9)
            self.Bam = 0.0
            self.BamX = self.X + Double(dir * 20)
            self.BamY = self.Y - 30.0
            self.Chips(6, -dir, Double(dir * 20), -18.0)
            do {
                var i: Int = 0
                while i < 16 {
                    self.Bits.Add(with(Bit()) { o in o.Dust = true; o.Stay = true; o.White = i % 3 != 0; o.X = Double(dir) * (23.0 - self.rnd.NextDouble() * 5.0); o.Y = -20.0 - self.rnd.NextDouble() * 50.0; o.VX = -Double(dir) * (15.0 + self.rnd.NextDouble() * 75.0); o.VY = -50.0 + self.rnd.NextDouble() * 50.0; o.G = 230.0; o.Life = 0.9 })
                    i += 1
                }
            }
            var from: Double = self.Tilt
            do {
                var t: Double = 0.0
                while t < 0.1 {
                    self.tTilt = from + (Double(dir * 3) - from) * min(1.0, t / 0.05); self.Tilt = self.tTilt
                    try tick()
                    t += self.dt
                }
            }
            self.Strain = false
        }
        self.Dizzy = true
        self.DizzyT = 0.0
        self.tEye = 1.0
        self.tLean = 0.0
        self.tTilt = 0.0
        self.tSink = 0.0
        self.pomPull = Double(-dir * 6)
        self.Skates = false
        self.Loosed = true   // 雪橇从脚下弹出去，在原地打着转
        self.SledX = self.X
        self.SledY = self.Y
        self.SledA = 0.0
        self.sledHops = 0
        self.sledFloor = self.Ground
        var drop: Double = max(0.0, self.Ground - self.Y)
        var fly: Double = (235.0 + sqrt(Double(235 * 235) + 1520.0 * drop)) / 760.0
        self.sledVX = drop > 30.0 ? (wall ? Double(-dir * 150) : Double(dir * 75)) : wall ? Double(-dir * 14) : Double(dir * 60)   // 从高处掉下去的话跟人一起飞，免得离太远
        self.sledVY = -235.0
        self.sledSpin = Double(-dir * 360) * max(1.0, round2(fly * 1.6)) / fly   // 落地时正好转完整圈
        self.Y -= 4.0   // 刚才站在雪橇上，本来就高两格
        self.On = nil
        self.thrown = true; self.air = true
        self.apex = self.Y
        self.spun = 0.0; self.spinV = 0.0; self.spinA = 0.0; self.lastFall = 0.0; self.bounce = 0.0
        self.VX = wall ? Double(-dir * 175) : Double(dir * 90)
        self.VY = -200.0
        self.BedSide = -dir
        self.tLie = 1.0
        self.lieRate = 2.3
        repeat {
            self.DizzyT += self.dt
            try tick()
        } while self.Airborne
        if self.Lie > 0.5 {
            self.Lie = 1.0
            self.Puff()
            self.thrown = true
            self.VX = Double(-dir * (wall ? 95 : -60))
            self.VY = -80.0
            repeat {
                self.DizzyT += self.dt
                try tick()
            } while self.Airborne
        }
        if self.VX == 0.0 {
            self.VX = Double(-dir * (wall ? 60 : -40))
        }
        repeat {
            self.DizzyT += self.dt
            try tick()
        } while self.Airborne || self.Sliding || self.Lie < 1.0
        self.Stars = true
        self.tArmR = 0.0; self.tArmL = 0.0
        self.pomPull = 0.0
        do {
            var t: Double = 0.0
            while t < 1.7 {
                self.DizzyT += self.dt
                try tick()
                t += self.dt
            }
        }
        self.tLie = 0.0
        self.lieRate = 2.4
        if self.Loosed {
            self.Loosed = false
            self.SledPuff = 0.0
        }
        while self.Lie > 0.0 {
            self.DizzyT += self.dt
            try tick()
        }
        try self.Reel()
        try self.Shake()
        self.tEye = 1.0
        try self.Wait(0.4)
    }

    func FlySled() {
        if self.Bam >= 0.0 {
            self.Bam += self.dt
        }
        if self.Bam > 0.3 {
            self.Bam = -1.0
        }
        if self.SledPuff >= 0.0 {
            self.SledPuff += self.dt
        }
        if self.SledPuff > 0.5 {
            self.SledPuff = -1.0
        }
        if self.Loosed && abs(self.SledX - self.X) > 112.0 {
            self.Loosed = false
            self.SledPuff = 0.0
        }
        if !self.Loosed || self.sledHops > 2 {
            return
        }
        self.sledVY += 760.0 * self.dt
        self.SledX += self.sledVX * self.dt
        self.SledY += self.sledVY * self.dt
        self.SledA += self.sledSpin * self.dt
        if self.sledVY < 0.0 || self.SledY < self.sledFloor {
            return
        }
        self.SledY = self.sledFloor
        self.sledHops += 1   // 落地：转到最近的一面，再弹一下
        self.SledA = 0.0
        if self.sledHops == 1 {
            self.sledVY = -85.0
            self.sledVX *= 0.6
            self.sledSpin = 0.0
        } else if self.sledHops == 2 {
            self.sledVY = -36.0
            self.sledVX *= 0.5
        }
        do {
            var i: Int = 0
            while i < 4 - self.sledHops {
                self.Bits.Add(with(Bit()) { o in o.Dust = true; o.White = i % 2 == 0; o.X = self.SledX - self.X + Double((i - 1) * 16); o.Y = -2.0; o.VX = Double((i - 1) * 40); o.VY = -20.0 - self.rnd.NextDouble() * 20.0; o.G = 190.0; o.Life = 0.4 })
                i += 1
            }
        }
    }

    // 雪橇尾巴后面扬起的雪粒
    func Spray(_ dir: Int) {
        do {
            var i: Int = 0
            while i < 2 {
                self.Bits.Add(with(Bit()) { o in o.Dust = true; o.White = self.rnd.Next(2) == 0; o.X = -Double(dir) * (20.0 + self.rnd.NextDouble() * 6.0); o.Y = -1.0 - self.rnd.NextDouble() * 3.0; o.VX = -Double(dir) * (20.0 + self.rnd.NextDouble() * 50.0); o.VY = -25.0 - self.rnd.NextDouble() * 55.0; o.G = 190.0; o.Life = 0.35 + self.rnd.NextDouble() * 0.25 })
                i += 1
            }
        }
    }

    // 撞墙溅起的雪粒
    func Chips(_ n: Int, _ side: Int, _ x: Double, _ y: Double) {
        do {
            var i: Int = 0
            while i < n {
                self.Bits.Add(with(Bit()) { o in o.Dust = true; o.X = x; o.Y = y - self.rnd.NextDouble() * (n > 1 ? 16.0 : 2.0); o.VX = Double(side) * (30.0 + self.rnd.NextDouble() * 70.0); o.VY = -10.0 - self.rnd.NextDouble() * 40.0; o.Life = 0.4 })
                i += 1
            }
        }
    }

    // 忙着别的事（睡觉、堆雪人、滑雪橇、拿着时间、晕着、正戴耳机……）就先不理会
    var Pettable: Bool {
        return self.greeted && !self.Dragging && !self.Airborne && !self.Hanging && !self.Building && !self.InBed && !self.Chair && self.Logs == 0.0 && self.Lap == 0.0 && self.Rod == 0.0 && self.VX == 0.0 && !self.Skates && !self.skating && !self.HasCard && !self.Strain && !self.Dizzy && !self.Shaking && self.Angle == 0 && self.HatDown < 1.0 && self.WipeSide == 0 && self.Drops == 0 && !(self.Phones > 0.0 && self.Phones < 1.0)
    }

    // 手有没有在头上来回蹭：每次掉头算一下，隔太久就重新数
    func Feel() {
        var x: Double = self.CursorX
        var v: Double = self.handX.isNaN || x.isNaN || self.dt <= 0.0 ? 0.0 : (x - self.handX) / self.dt
        self.handX = x
        self.handV = self.Ease(self.handV, v, 12.0)
        self.sinceRub += self.dt
        var up: Double = self.Y - self.CursorY
        var on: Bool = !x.isNaN && !self.Pressed && !self.Dragging && abs(x - self.X) < 26.0 && up > 14.0 && up < (self.Hat < 0 ? 46.0 : 64.0)
        if !on || self.sinceRub > 0.7 {
            self.rubs = 0
        }
        if !on {
            self.rubDir = 0
            return
        }
        if self.rubDir == 0 {
            self.rubDir = v < 0.0 ? -1 : 1
            self.farX = x
        }
        if (x - self.farX) * Double(self.rubDir) > 0.0 {
            self.farX = x
        } else if (self.farX - x) * Double(self.rubDir) >= Pet.Stroke {
            self.rubDir = -self.rubDir
            self.farX = x
            self.rubs += 1
            self.sinceRub = 0.0
        }
    }

    // 被摸头：眯着眼迎上去，摸久了整个人化下去；手停了就抬头找
    func Stroked() throws {
        self.Fond = true
        var held: Double = 0.0
        var lean: Double = 0.0
        var press: Double = 0.0
        var heart: Double = 0.5
        while true {
            self.Happy = true
            self.tEye = 1.0
            self.gazeY = 0.0; self.gazeX = 0.0
            self.hatTip = 0.0
            self.LookY = 0.0
            do {
                var k: Double = 0.0
                while self.sinceRub < 0.7 {
                    held += self.dt
                    k = min(1.0, k + self.dt * 4.0)
                    var side: Double = max(-1.0, min(1.0, (self.CursorX - self.X) / 13.0))
                    var melt: Double = Pet.Smooth(max(0.0, min(1.0, (held - 3.5) / 2.5)))
                    lean = self.Ease(lean, side, 13.0)   // 脸跟着手走，慢半拍
                    press = self.Ease(press, min(1.0, abs(self.handV) / 160.0), 10.0)
                    self.tTilt = 0.0
                    self.tTurn = lean * 1.1   // 身子不歪，只有脸跟着手转一点
                    self.tSink = -2.0 + 6.0 * melt   // 先踮起来迎上去，舒服久了就软下来
                    self.Nod = self.Ease(self.Nod, k * 2.6 * press * (1.0 - abs(side) * 0.8), 16.0)   // 手经过头顶时轻轻压下去一点
                    self.pomPull = max(-4.0, min(4.0, self.handV * 0.02))
                    self.tArmR = 0.35 * (1.0 - melt); self.tArmL = self.tArmR
                    heart -= self.dt
                    if heart < 0.0 {
                        self.Hearts(1)
                        heart = 1.3 + self.rnd.NextDouble() * 0.8
                    }
                    try tick()
                }
            }
            self.Happy = false
            self.hatTip = 2.6
            self.tEye = 1.1
            self.tTilt = 0.0
            self.tSink = -2.0
            self.pomPull = 0.0
            self.tArmR = 0.0; self.tArmL = 0.0   // 咦，手呢？
            var again: Bool = false
            do {
                var t: Double = 0.0
                while t < 1.7 && !again {
                    var dx: Double = self.CursorX - self.X
                    var dy: Double = self.CursorY - (self.Y - 30.0)
                    var d: Double = sqrt(dx * dx + dy * dy)
                    var near: Bool = d < 260.0   // 手还在附近就盯着手，不在就左右张望
                    var to: Double = near ? max(-1.0, min(1.0, dx / 30.0)) : t < 0.5 ? 0.0 : t < 1.1 ? -1.0 : 1.0
                    self.gazeX = t < 0.3 ? to * 0.3 : to
                    self.gazeY = near && dy > 10.0 && t > 0.5 ? 0.5 : -1.0
                    self.tTurn = to * 0.6
                    self.tTilt = t < 0.3 ? 0.0 : to * 1.4
                    self.Nod = self.Ease(self.Nod, 0.0, 12.0)
                    if t > 1.25 && t < 1.37 {
                        self.tEye = 0.15
                    } else {
                        self.tEye = 1.1
                    }
                    again = self.rubs >= 1
                    try tick()
                    t += self.dt
                }
            }
            if !again {
                break
            }
            held = min(held, 2.0)
            self.sinceRub = 0.0
        }
        self.gazeY = 0.0; self.gazeX = 0.0
        self.tTurn = 0.0
        self.tTilt = 0.0
        self.tEye = 1.0
        self.tSink = 0.0
        self.hatTip = 0.0
        try self.Wobble(2.5)
        self.Rest()
        try self.Wait(0.5)
    }

    func Petted() throws {
        self.Hearts(3)
        self.tEye = 0.3
        self.tTurn = 0.0
        self.tArmR = 0.5; self.tArmL = 0.5
        try self.Jump(5.0)
        try self.Wait(1.0)
    }

    func Landing() throws {
        self.tEye = 1.25
        self.tArmR = 1.0; self.tArmL = 1.0
        repeat {
            try tick()
        } while self.Airborne || self.Sliding
        // 翻过跟头就只演晕乎，直直摔下来才会被帽子套住
        var stuck: Bool = self.lastFall > self.HighFall && self.Hat >= 0 && self.spun < 0.5
        var dizzy: Bool = self.spun > 3.5
        self.spun = 0.0
        self.Rest()
        if stuck {
            try self.HatStuck()
        }
        if dizzy {
            try self.Reel()
        }
        if stuck || dizzy {
            try self.Shake()
            do {
                var i: Int = 0
                while i < 2 {
                    self.tEye = 0.15
                    try self.Wait(0.14)
                    self.tEye = 1.0
                    try self.Wait(0.22)
                    i += 1
                }
            }
            return
        }
        self.tEye = 0.15
        self.tSink = 3.0
        try self.Wait(0.6)
    }

    // 摔得狠了：帽子套住半个身子，晃两下，扯不动，再猛地拽回去
    func HatStuck() throws {
        self.HatDown = 12.0; self.tHatDown = 12.0
        self.tSink = 4.0
        try self.Wait(0.6)
        self.tSink = 0.0
        do {
            var t: Double = 0.0
            while t < 1.3 {
                self.tTilt = 1.6 * sin(t * 9.0)
                self.tArmL = 0.25 + 0.25 * sin(t * 15.0)
                self.tArmR = 0.25 - 0.25 * sin(t * 15.0)
                try tick()
                t += self.dt
            }
        }
        self.tTilt = 0.0
        self.tArmR = 0.3; self.tArmL = 0.3
        try self.Wait(0.3)
        do {
            var i: Int = 0
            while i < 2 {
                self.tHatDown = 8.0
                self.tArmR = 0.6; self.tArmL = 0.6
                self.tSink = 2.0
                try self.Wait(0.22)
                self.tHatDown = 12.0
                self.tArmR = 0.3; self.tArmL = 0.3
                self.tSink = 0.0
                try self.Wait(0.3)
                i += 1
            }
        }
        self.tSink = 4.0
        try self.Wait(0.25)
        self.tSink = 0.0
        self.Sink = 0.0
        self.tArmR = 1.0; self.tArmL = 1.0
        self.HatDown = 0.0; self.tHatDown = 0.0
        self.HatLift = 14.0
        self.VY = -sqrt(2.0 * Pet.Gravity * 7.0)
        repeat {
            try tick()
        } while self.Airborne
        self.tArmR = 0.0; self.tArmL = 0.0
    }

    // 转晕了：眼冒金星，东倒西歪
    func Reel() throws {
        var t0: Double = self.Dizzy ? self.DizzyT : 0.0
        let secs: Double = 3.2
        self.Stars = true; self.Dizzy = true
        self.tTurn = 0.0
        self.tArmR = 0.0; self.tArmL = 0.0
        self.walking = false
        do {
            var t: Double = 0.0
            while t < secs {
                var amp: Double = min(1.0, t / 0.3) * min(1.0, (secs - t) / 0.8)   // 慢慢转起来，快好的时候越转越小
                self.DizzyT = t0 + t
                var a: Double = self.DizzyT * 5.0   // 和头顶的星星同一个方向、同样快慢
                var x: Double = cos(a) * amp
                var y: Double = sin(a) * amp
                self.tTilt = 1.7 * x   // 脚不动，脑袋画小圈：左右歪加上前后低头抬头
                self.tSink = 1.4 + 2.0 * y
                self.gazeX = x
                self.gazeY = y
                self.pomPull = 4.0 * cos(a - 0.9) * amp   // 毛球慢半拍跟着转
                try tick()
                t += self.dt
            }
        }
        self.Rest()
    }

    // 像小狗甩水一样甩甩自己，幅度越来越小
    func Shake() throws {
        self.Eye = 0.15; self.tEye = 0.15
        self.tSink = 3.0
        try self.Wait(0.25)
        self.Shaking = true
        var dir: Int = 1
        let swings: Int = 14
        do {
            var i: Int = 0
            while i < swings {
                var amp: Double = i < 9 ? 3.0 : i < 12 ? 2.0 : 1.0
                self.tTilt = Double(dir) * amp; self.Tilt = self.tTilt
                self.PomX = -Double(dir) * amp * 2.0
                self.pomV = 0.0   // 毛球慢半拍，往反方向甩
                self.tArmL = dir > 0 ? 0.5 : 0.0; self.ArmL = self.tArmL
                self.tArmR = dir > 0 ? 0.0 : 0.5; self.ArmR = self.tArmR
                if self.HatSnow > 0.0 {
                    self.HatSnow = max(0.0, self.HatSnow - 0.2)
                    self.Bits.Add(with(Bit()) { o in o.Dust = true; o.X = Double(dir * 10); o.Y = -44.0; o.VX = Double(dir) * (30.0 + self.rnd.NextDouble() * 40.0); o.VY = -20.0 - self.rnd.NextDouble() * 20.0; o.Life = 0.5 })
                }
                if i < 10 {
                    self.Bits.Add(with(Bit()) { o in o.Dust = true; o.X = Double(dir * 18); o.Y = -14.0 - self.rnd.NextDouble() * 22.0; o.VX = Double(dir) * (35.0 + self.rnd.NextDouble() * 30.0); o.VY = -8.0 - self.rnd.NextDouble() * 22.0; o.Life = 0.45 })
                }
                try self.Wait(0.07)
                i += 1
                dir = -dir
            }
        }
        self.Rest()
        self.tEye = 0.15
        try self.Wait(0.25)
    }

    // ---------- 在窗口上探险 ----------
    func Reachable(_ p: Plat!, _ side: Int) -> Bool {
        return p.Open(side) && self.Fits(p.Edge(side) + Double(side * 26), p.Y)
    }

    // 从现在站的地面能走到它侧边并爬上去
    func CanClimb(_ p: Plat!, _ side: Int) -> Bool {
        var x: Double = p.Edge(side) + Double(side * 20)
        return self.Reachable(p, side) && p.Y < self.Floor - (p.Id == Plat.Dock ? 12.0 : 40.0) && p.Bottom > self.Floor - 160.0 && x > self.RunEdge(-1) + 12.0 && x < self.RunEdge(1) - 12.0
    }

    func Side(_ id: Int, _ side: Int) -> Plat! {
        for p in self.Plats {
            if p.Id == id && p.Open(side) {
                return p
            }
        }
        for p in self.cliffs {
            if p.Id == id && p.Open(side) {
                return p
            }
        }
        return nil
    }

    // 扒在窗口侧边，脚在上沿下方 depth 处；窗口没了就松手
    func Hold(_ side: Int, _ depth: Double) -> Bool {
        var p: Plat! = self.Side(self.HoldId, side)
        if p == nil || !self.Reachable(p, side) || p.Y + depth > self.FloorAt(p.Edge(side) + Double(side * 20), p.Y + 1.0) + 1.0 {
            self.LetGo()
            self.startle = true
            return false
        }
        self.X = p.Edge(side) + Double(side * 20)
        self.Y = p.Y + depth
        self.Ground = p.Y
        return true
    }

    func LetGo() {
        self.Hanging = false
        self.HoldId = 0
        self.air = true
        self.apex = self.Y
        self.VY = 0.0; self.VX = 0.0
        self.On = nil
    }

    func Explore() -> Body! {
        if self.On != nil {
            var d: Int = self.rnd.Next(2) * 2 - 1
            if !self.Reachable(self.On, d) {
                d = -d
            }
            return self.Reachable(self.On, d) ? go { try self.Edge(d, false) } : self.Ok("walk") ? go { try self.Stroll() } : go { try self.Idle(3.0) }
        }
        var can: [Plat] = self.Plats.FindAll({ (p: Plat) -> Bool in self.CanClimb(p, -1) || self.CanClimb(p, 1) })
        if can.Count == 0 {
            return self.Ok("walk") ? go { try self.Stroll() } : go { try self.Idle(3.0) }
        }
        var t: Plat! = can[self.rnd.Next(can.Count)]
        var left: Bool = self.CanClimb(t, -1) && (!self.CanClimb(t, 1) || abs(t.L - self.X) < abs(t.R - self.X))
        return go { try self.ClimbUp(t, left ? -1 : 1) }
    }

    // 去隔壁屏幕
    func Cross() throws {
        try self.Descend()
        var z: Zone! = self.ZoneAt(self.X, self.Y)
        if self.On != nil || z == nil {
            return
        }
        var dir: Int = self.rnd.Next(2) * 2 - 1
        var n: Zone! = self.Beside(z, dir)
        if n == nil {
            dir = -dir
            n = self.Beside(z, dir)
        }
        if n == nil {
            try self.Stroll()
            return
        }
        var edge: Double = dir > 0 ? z.R : z.L
        if n.Floor > z.Floor + Pet.Step {
            self.On = self.cliffs[self.zones.IndexOf(z)]
            try self.Edge(dir, true)
        } else if n.Floor < z.Floor - Pet.Step {
            try self.ClimbUp(self.cliffs[self.zones.IndexOf(n)], -dir)
        }
        while self.Airborne {
            try tick()
        }
        if self.On != nil && self.On.Id < 0 {
            self.On = nil
        }
        if self.On == nil {
            try self.WalkTo(edge + Double(dir * (90 + self.rnd.Next(160))), Pet.WalkSpeed * 1.5)
        }
    }

    // ---------- 这块屏幕全屏了，换到别的屏幕 ----------
    // 从第 here 块屏幕该躲到哪一块：先挑紧挨着的，没有就挑最近的，都全屏了是 -1
    func Refuge(_ here: Int) -> Int {
        if here < 0 || here >= self.zones.Count {
            return -1
        }
        var z: Zone! = self.zones[here]
        var best: Int = -1
        var near: Double = Double.greatestFiniteMagnitude
        do {
            var i: Int = 0
            while i < self.zones.Count {
                var n: Zone! = self.zones[i]
                if i == here || n.Busy {
                    i += 1
                    continue
                }
                var d: Double = max(0.0, max(n.L - z.R, z.L - n.R)) + max(0.0, max(n.Top - z.Floor, z.Top - n.Floor)) + 10000.0
                if self.Beside(z, 1) == n {
                    d = z.R - self.X
                }
                if self.Beside(z, -1) == n {
                    d = self.X - z.L
                }
                if d < near {
                    near = d
                    best = i
                }
                i += 1
            }
        }
        return best
    }

    // 左右挨着的，从那条边上进来；不挨着的，从上面掉下来
    func Flee(_ here: Int, _ there: Int) {
        if here < 0 || there < 0 || here >= self.zones.Count || there >= self.zones.Count {
            return
        }
        var z: Zone! = self.zones[here]
        var n: Zone! = self.zones[there]
        var d: Int = self.Beside(z, 1) == n ? 1 : self.Beside(z, -1) == n ? -1 : 0
        self.Interrupt()
        self.On = nil
        self.HoldId = 0
        self.thrown = false; self.startle = false; self.lost = false; self.air = false; self.Hanging = false
        self.lastFall = 0.0; self.spun = 0.0; self.spinV = 0.0; self.spinA = 0.0; self.VY = 0.0; self.VX = 0.0
        self.Kick = 0.0; self.WalkAmt = 0.0; self.ArmR = 0.0; self.ArmL = 0.0; self.HatDown = 0.0; self.Tilt = 0.0; self.Lean = 0.0; self.Sink = 0.0; self.Rise = 0.0; self.Lie = 0.0
        self.Bits.Clear()
        self.Door = n
        if d == 0 {
            self.X = n.L + (n.R - n.L) * (0.3 + 0.4 * self.rnd.NextDouble())
            self.Y = n.Top + Pet.Step + 2.0
            self.Shift = 0.0
            self.Sense()
            self.Drop(0.0, 0.0)
        } else {
            self.X = d > 0 ? n.L + Pet.HalfW + 1.0 : n.R - Pet.HalfW - 1.0
            self.Ground = n.Floor; self.Y = self.Ground
            self.Shift = -Double(d) * (Pet.HalfW + 31.0)
            self.Sense()
            self.Coming = true
            self.act = Routine((self.rnd.Next(3) == 0 ? go { try self.PeekIn(d) } : go { try self.RunIn(d) }))
        }
        self.wasX = self.X + self.Shift; self.prevX = self.wasX
        self.wasY = self.Y; self.prevY = self.wasY
    }

    // 往里挪 s：先把露在外面的那截走完，再真的走
    func Enter(_ d: Int, _ s: Double) {
        var k: Double = min(s, max(0.0, -self.Shift * Double(d)))
        self.Shift += Double(d) * k
        if abs(self.Shift) < 0.01 {
            self.Shift = 0.0
        }
        self.X += Double(d) * (s - k)
    }

    // 从屏幕边上小跑进来，刹住，回头看一眼。d：往哪边跑
    func RunIn(_ d: Int) throws {
        self.Coming = true
        self.Turn = Double(d); self.tTurn = self.Turn
        self.walking = true
        self.tLean = Double(d) * 1.5
        self.gazeX = Double(d)
        var puff: Double = 26.0
        do {
            var gone: Double = 0.0
            while gone < 112.0 {
                var s: Double = 84.0 * self.dt
                self.Enter(d, s)
                gone += s
                self.Phase += s * 0.3
                self.tArmL = 0.3 + 0.25 * sin(self.Phase)
                self.tArmR = 0.3 - 0.25 * sin(self.Phase)
                if gone > puff {
                    puff += 22.0
                    self.Bits.Add(with(Bit()) { o in o.Dust = true; o.Stay = true; o.X = Double(-d * 14); o.Y = -2.0; o.VX = Double(-d * 14); o.VY = -12.0; o.Life = 0.35 })
                }
                try tick()
            }
        }
        self.walking = false
        self.tLean = Double(-d * 2)
        self.tArmR = 0.6; self.tArmL = 0.6
        self.tSink = 2.0   // 刹车，往前滑一小段
        var n: Double = 0.0
        do {
            var v: Double = 84.0
            while v > 0.0 {
                self.Enter(d, v * self.dt)
                n += self.dt
                if n > 0.06 {
                    n = 0.0
                    self.Bits.Add(with(Bit()) { o in o.Dust = true; o.Stay = true; o.X = Double(d * 14); o.Y = -2.0; o.VX = Double(d * 22); o.VY = -14.0 - self.rnd.NextDouble() * 8.0; o.Life = 0.3 })
                }
                try tick()
                v -= 260.0 * self.dt
            }
        }
        self.tLean = 0.0
        self.tSink = 0.0
        self.tArmR = 0.0; self.tArmL = 0.0
        self.gazeX = 0.0
        try self.Wait(0.35)
        try self.LookBack(d)
    }

    // 先从屏幕边上探出半个身子左右看看，再蹦进来
    func PeekIn(_ d: Int) throws {
        self.Coming = true
        self.Turn = Double(d); self.tTurn = self.Turn
        self.gazeX = Double(d)
        self.walking = true
        do {
            var gone: Double = 0.0
            while gone < 34.0 {
                var s: Double = 40.0 * self.dt
                self.Enter(d, s)
                gone += s
                self.Phase += s * 0.34
                try tick()
            }
        }
        self.walking = false
        self.tEye = 1.2
        try self.Wait(0.45)
        self.gazeX = -Double(d)
        try self.Wait(0.4)
        self.gazeX = Double(d)
        try self.Wait(0.5)
        self.tEye = 1.0
        self.tArmR = 0.8; self.tArmL = 0.8
        self.tSink = 4.0
        try self.Wait(0.14)
        self.tSink = 0.0
        self.Sink = 0.0
        self.VY = -sqrt(2.0 * Pet.Gravity * 16.0)
        repeat {
            self.Enter(d, 62.0 * self.dt)
            try tick()
        } while self.Airborne
        self.tArmR = 0.0; self.tArmL = 0.0
        self.gazeX = 0.0
        try self.Wait(0.25)
        try self.WalkTo(self.X + Double(d * 34), Pet.WalkSpeed * 1.6)
        try self.LookBack(d)
    }

    // 回头看看那边，没事，转回来
    func LookBack(_ d: Int) throws {
        self.tTurn = -Double(d)
        self.gazeX = -Double(d)
        self.tEye = 1.2
        try self.Wait(1.3)
        self.tTurn = 0.0
        self.gazeX = 0.0
        self.tEye = 1.0
        self.tSink = 2.0
        try self.Wait(0.3)
        self.tSink = 0.0
        try self.Wait(0.5)
    }

    func ClimbPose() {
        self.Phase += self.dt * 11.0
        self.walking = true
        self.tArmL = 0.55 + 0.45 * sin(self.Phase)
        self.tArmR = 0.55 - 0.45 * sin(self.Phase)
    }

    func ClimbUp(_ p: Plat!, _ side: Int) throws {
        var p: Plat! = p
        var id: Int = p.Id
        try self.WalkTo(p.Edge(side) + Double(side * 20), Pet.WalkSpeed * 1.5)
        self.tTurn = -Double(side)
        try self.Wait(0.4)
        p = self.Side(id, side)
        if p == nil || !self.Reachable(p, side) || abs(p.Edge(side) + Double(side * 20) - self.X) > 12.0 {
            return   // 窗口跑了
        }
        var gap: Double = self.Y - p.Bottom
        if gap > -10.0 {
            self.tArmR = 1.0; self.tArmL = 1.0
            self.tSink = 4.0
            try self.Wait(0.2)
            self.tSink = 0.0
            self.Sink = 0.0
            self.VY = -sqrt(2.0 * Pet.Gravity * (gap + 16.0))
            repeat {
                try tick()
            } while self.VY < 0.0
            p = self.Side(id, side)
            if p == nil {
                return
            }
        }
        var depth: Double = max(0.0, self.Y - p.Y)
        self.HoldId = id
        self.Hanging = true
        self.On = nil
        self.VY = 0.0; self.VX = 0.0
        while depth > 0.0 {
            self.ClimbPose()
            self.tTurn = -Double(side)
            depth -= 46.0 * self.dt * (0.5 + abs(sin(self.Phase)))
            if !self.Hold(side, max(0.0, depth)) {
                return
            }
            try tick()
        }
        try self.Mount(side)
    }

    // 从侧边翻上去
    func Mount(_ side: Int) throws {
        self.Rest()
        self.Hanging = false
        self.HoldId = 0
        self.tArmR = 0.8; self.tArmL = 0.8
        self.tTurn = -Double(side)
        self.VY = -sqrt(2.0 * Pet.Gravity * 12.0)
        self.VX = Double(-side * 36) / 0.55
        repeat {
            try tick()
        } while self.Airborne
        self.Rest()
        try self.Wait(0.5)
    }

    // cross：打定主意要下去，不滑落、不反悔
    func Edge(_ dir: Int, _ cross: Bool) throws {
        var id: Int = self.On.Id
        try self.WalkTo(self.On.Edge(dir) - Double(dir * 15), Pet.WalkSpeed * 1.3)
        if self.On == nil || self.On.Id != id || !self.Reachable(self.On, dir) {
            return
        }
        var drop: Double = self.Below(self.On.Edge(dir) + Double(dir * 20), self.Y + 1.0) - self.Y
        if drop <= Pet.LowDrop {
            self.tTurn = Double(dir)
            try self.Wait(0.4)
            if self.On != nil && self.On.Id == id && self.Reachable(self.On, dir) {
                try self.HopOff(dir, drop)
            }
            return
        }
        // 太高了，可它没看路：一脚踩到边上，猛地往外一栽
        try self.WalkTo(self.On.Edge(dir) - Double(dir * 2), Pet.WalkSpeed * 1.3)
        if self.On == nil || self.On.Id != id {
            return
        }
        self.tTurn = Double(dir)
        self.tEye = 1.3
        self.gazeX = Double(dir)
        self.gazeY = 1.0
        self.Drops = -dir
        self.Sweat(1, -34.0, -dir)
        do {
            var t: Double = 0.0
            while t < 0.6 {
                self.tTilt = Double(dir * (t < 0.35 ? 2 : -1))
                self.tArmL = 0.5 + 0.5 * sin(t * 26.0)
                self.tArmR = 0.5 - 0.5 * sin(t * 26.0)
                try tick()
                t += self.dt
            }
        }
        if self.On == nil || self.On.Id != id {
            return
        }
        if !cross && self.rnd.Next(100) < 15 {
            try self.Slip(dir)
            return
        }
        self.tTilt = -Double(dir)
        self.tArmR = 0.7; self.tArmL = 0.7   // 脸还朝着边上，小碎步往后退
        try every({
            self.tTurn = Double(dir)
        }) { try self.WalkTo(self.On.Edge(dir) - Double(dir * 48), Pet.WalkSpeed * 1.8) }
        if self.On == nil || self.On.Id != id {
            return
        }
        try self.Phew(dir)
        if self.On == nil || self.On.Id != id {
            return
        }
        if (cross || self.rnd.Next(100) < 40) && self.On != nil && self.Reachable(self.On, dir) {
            try self.ClimbDown(dir)
        }
    }

    // 放歌了：拿出耳机戴上，跟着节奏点头。always：没在放歌也听（从菜单点的）
    func Listen(_ secs: Double, _ always: Bool) throws {
        if !self.wearing {
            try self.PutOn()
        }
        self.tTurn = 0.0
        self.gazeY = 0.0; self.gazeX = 0.0
        self.Grooving = true
        var hopped: Int = Int(self.Beat) + 6
        var amp: Double = 0.4
        do {
            var t: Double = 0.0
            var stop: Double = -1.0
            while stop < 0.35 {
                if stop < 0.0 && (t >= secs || !always && !self.Music) {
                    stop = 0.0
                }
                if stop >= 0.0 {
                    stop += self.dt   // 快结束时动作慢慢收小，不突然停
                }
                var n: Int = Int(floor(self.Beat))
                amp += ((stop >= 0.0 ? 0.0 : 0.55 + 0.6 * self.Loud) - amp) * min(1.0, self.dt * (stop >= 0.0 ? 9.0 : 2.0))
                self.tSink = amp * 3.6 * Pet.Dip(self.Beat + 0.03); self.Sink = self.tSink   // 身子和头正好在重音上沉到底，耳机慢一点弹一下。画出来要一点时间，所以稍微提前
                self.Nod = amp * 3.2 * Pet.Dip(self.Beat - 0.01)
                self.Bounce = amp * 2.4 * (Pet.Dip(self.Beat - 0.14) - Pet.Dip(self.Beat - 0.01))
                var sway: Double = cos(Double.pi * (self.Beat + 0.02))   // 左右摇是一整条弧线，两拍一个来回
                self.tTilt = amp * 2.1 * sway; self.Tilt = self.tTilt
                self.pomPull = -4.5 * amp * cos(Double.pi * (self.Beat - 0.2))
                self.tTurn = sway * 0.5
                self.tArmL = max(0.0, amp * 0.62 * cos(Double.pi * (self.Beat - 0.05)))
                self.tArmR = max(0.0, -amp * 0.62 * cos(Double.pi * (self.Beat - 0.05)))
                self.tEye = n / 8 % 2 == 1 ? 0.15 : 1.0   // 听入迷了，眯一会儿眼
                if self.Loud > 0.75 && stop < 0.0 && n >= hopped && n % 8 == 0 {
                    hopped = n + 16
                    self.Bounce = 0.0; self.Nod = 0.0; self.tSink = 0.0; self.Sink = 0.0
                    self.tTilt = 0.0
                    self.tArmR = 0.9; self.tArmL = 0.9
                    self.VY = -sqrt(2.0 * Pet.Gravity * 7.0)
                    repeat {
                        t += self.dt
                        try tick()
                    } while self.Airborne
                    amp = 0.3
                    try self.Wobble(4.0)
                    t += self.dt
                    continue
                }
                try tick()
                t += self.dt
            }
        }
        self.Rest()
        try self.Wait(0.3)
    }

    // 一拍里沉下去多少：重音前就开始往下，过了再慢慢浮起来，没有硬拐弯
    static func Dip(_ beat: Double) -> Double {
        return pow(0.5 + 0.5 * cos(2.0 * Double.pi * beat), 1.4)
    }

    // 软软地颤几下：头先压下去，耳机慢一点跟着弹
    func Wobble(_ hard: Double) throws {
        do {
            var t: Double = 0.0
            while t < 0.5 {
                var fade: Double = exp(-7.0 * t)
                self.Nod = hard * fade * cos(17.0 * t)
                self.tSink = max(0.0, hard * 0.7 * fade * cos(17.0 * t - 0.5)); self.Sink = self.tSink
                self.Bounce = hard * 0.8 * fade * sin(17.0 * t) * -1.0
                try tick()
                t += self.dt
            }
        }
        self.Bounce = 0.0; self.Nod = 0.0
        self.tSink = 0.0
    }

    static func Smooth(_ k: Double) -> Double {
        return k * k * (3.0 - 2.0 * k)
    }

    func PutOn() throws {
        self.PhonesSide = self.rnd.Next(2) * 2 - 1
        self.gazeX = Double(self.PhonesSide); self.tTurn = self.gazeX
        self.Reach(self.PhonesSide, 0.8)
        self.tSink = 2.0   // 手一伸拿出来，划条弧线举过头顶，再往下一扣
        try self.Wait(0.15)
        do {
            var t: Double = 0.0
            while t < 0.34 {
                self.Phones = max(0.001, 0.5 * Pet.Smooth(t / 0.34))
                if t > 0.15 {
                    self.tArmR = 1.0; self.tArmL = 1.0
                    self.tTurn = 0.0
                    self.gazeX = 0.0
                    self.tSink = -2.0
                }
                try tick()
                t += self.dt
            }
        }
        self.Phones = 0.5
        try self.Wait(0.09)
        do {
            var t: Double = 0.0
            while t < 0.16 {
                self.Phones = 0.5 + 0.4999 * t / 0.16
                try tick()
                t += self.dt
            }
        }
        self.Phones = 1.0
        self.wearing = true
        self.tArmR = 0.0; self.tArmL = 0.0
        self.Eye = 0.15; self.tEye = 0.15
        try self.Wobble(4.4)
        self.tEye = 1.0
    }

    func TakeOff() throws {
        self.tArmR = 1.0; self.tArmL = 1.0
        self.tTurn = 0.0
        self.tSink = 2.0
        try self.Wait(0.16)
        self.wearing = false
        self.tSink = -2.0
        do {
            var t: Double = 0.0
            while t < 0.2 {
                self.Phones = 1.0 - 0.5 * max(0.001, Pet.Smooth(t / 0.2))
                try tick()
                t += self.dt
            }
        }
        self.gazeX = Double(self.PhonesSide); self.tTurn = self.gazeX
        self.Reach(self.PhonesSide, 0.8)
        self.Reach(-self.PhonesSide, 0.0)
        self.Reach(self.PhonesSide, 0.8)
        self.tSink = 0.0
        do {
            var t: Double = 0.0
            while t < 0.26 {
                self.Phones = 0.5 - 0.499 * Pet.Smooth(t / 0.26)
                try tick()
                t += self.dt
            }
        }
        self.Phones = 0.0
        try self.Wobble(2.4)
        self.Rest()
        try self.Wait(0.2)
    }

    // 好险：推起帽子抹一把额头，再把手上的汗甩掉
    func Phew(_ side: Int) throws {
        self.tTilt = 0.0
        self.tArmR = 0.0; self.tArmL = 0.0
        self.tTurn = 0.0
        self.gazeY = 0.0; self.gazeX = 0.0
        self.tEye = 1.0
        self.tSink = 2.0
        try self.Wait(0.15)
        self.tEye = 0.15
        self.WipeSide = side
        self.Wipe = 1.0
        do {
            var t: Double = 0.0
            while t < 0.14 {
                self.Wipe = 1.0 - t / 0.14
                try tick()
                t += self.dt
            }
        }
        self.Wipe = 0.0
        try self.Wait(0.06)
        do {
            var t: Double = 0.0
            while t < 0.28 {
                self.Wipe = t / 0.28
                if self.Wipe > 0.15 {
                    self.Drops = 0
                }
                try tick()
                t += self.dt
            }
        }
        self.Drops = 0
        self.WipeSide = 0
        self.tSink = 0.0
        self.tEye = 1.0
        self.gazeX = Double(side); self.tTurn = self.gazeX
        do {
            var i: Int = 0
            while i < 2 {
                if side < 0 {
                    self.tArmL = 1.0; self.ArmL = 1.0
                } else {
                    self.tArmR = 1.0; self.ArmR = 1.0
                }
                try self.Wait(0.13)
                if side < 0 {
                    self.tArmL = -0.5
                } else {
                    self.tArmR = -0.5
                }
                try self.Wait(0.05)
                self.Sweat(1, -24.0, side)
                try self.Wait(0.14)
                i += 1
            }
        }
        self.tArmR = 0.0; self.tArmL = 0.0
        self.tTurn = 0.0
        self.gazeX = 0.0
        self.tSink = 4.0
        self.tEye = 0.15   // 呼——
        try self.Wait(0.6)
        self.Rest()
        try self.Wait(0.35)
    }

    // 甩出 n 滴水。y 是从多高的地方出来
    func Sweat(_ n: Int, _ y: Double, _ side: Int) {
        do {
            var i: Int = 0
            while i < n {
                self.Bits.Add(with(Bit()) { o in o.Sweat = true; o.X = Double(side) * (22.0 + self.rnd.NextDouble() * 6.0); o.Y = y - self.rnd.NextDouble() * 6.0; o.VX = Double(side) * (35.0 + self.rnd.NextDouble() * 60.0); o.VY = -30.0 - self.rnd.NextDouble() * 45.0; o.G = 260.0; o.Life = 0.45 + self.rnd.NextDouble() * 0.15 })
                i += 1
            }
        }
    }

    func HopOff(_ dir: Int, _ drop: Double) throws {
        self.tSink = 4.0
        try self.Wait(0.15)
        self.tSink = 0.0
        self.Sink = 0.0
        self.tArmR = 0.9; self.tArmL = 0.9
        var v: Double = sqrt(2.0 * Pet.Gravity * 8.0)
        var t: Double = v / Pet.Gravity + sqrt(2.0 * (8.0 + max(0.0, drop)) / Pet.Gravity)
        self.VY = -v
        self.VX = Double(dir * 38) / t
        repeat {
            try tick()
        } while self.Airborne
        self.Rest()
        try self.Wait(0.3)
    }

    // 身子越过边沿，变成双手扒着
    func Over(_ dir: Int, _ secs: Double) throws {
        self.HoldId = self.On.Id
        self.Hanging = true
        self.On = nil
        self.Rest()
        self.tArmR = 1.0; self.tArmL = 1.0
        self.walking = true
        do {
            var t: Double = 0.0
            while t < secs {
                var k: Double = t / secs
                if !self.Hold(dir, Pet.Grip * k * k) {
                    return
                }
                self.X -= Double(dir * 22) * (1.0 - k)
                try tick()
                t += self.dt
            }
        }
    }

    func Slip(_ dir: Int) throws {
        try self.Over(dir, 0.28)
        do {
            var t: Double = 0.0
            while self.Hanging && t < 1.8 {
                self.Phase += self.dt * 15.0
                if !self.Hold(dir, Pet.Grip) {
                    return
                }
                try tick()
                t += self.dt
            }
        }
        do {
            var d: Double = Pet.Grip
            while self.Hanging && d > 0.0 {
                self.ClimbPose()
                self.tTurn = -Double(dir)
                if !self.Hold(dir, d) {
                    return
                }
                try tick()
                d -= 26.0 * self.dt
            }
        }
        if !self.Hanging {
            return
        }
        try self.Mount(dir)
        self.tSink = 5.0
        self.tEye = 0.15
        try self.Wait(1.2)
    }

    func ClimbDown(_ dir: Int) throws {
        try self.WalkTo(self.On.Edge(dir) - Double(dir * 2), Pet.WalkSpeed)
        if self.On == nil || !self.Reachable(self.On, dir) {
            return
        }
        try self.Over(dir, 0.5)
        var depth: Double = Pet.Grip
        while self.Hanging {
            var p: Plat! = self.Side(self.HoldId, dir)
            if p != nil && (depth > p.Bottom - p.Y + 24.0 || p.Y + depth >= self.Below(self.X, p.Y + 1.0) - 1.0) {
                self.LetGo()
                break
            }
            self.ClimbPose()
            self.tTurn = -Double(dir)
            if !self.Hold(dir, depth) {
                return
            }
            depth += 46.0 * self.dt * (0.5 + abs(sin(self.Phase)))
            try tick()
        }
        self.Rest()
        try self.Landing()
    }

    // 回到屏幕底部（堆雪人之前）
    func Descend() throws {
        while self.Airborne {
            try tick()
        }
        if self.On != nil && self.On.Id < 0 {
            self.On = nil
        }
        do {
            var i: Int = 0
            while i < 8 && self.On != nil {
                var d: Int = self.X - self.On.L < self.On.R - self.X ? -1 : 1
                if !self.Reachable(self.On, d) {
                    d = -d
                }
                if !self.Reachable(self.On, d) {
                    self.skipId = self.On.Id
                    self.On = nil
                    self.air = true
                    self.apex = self.Y
                    self.VY = 0.0; self.VX = 0.0
                    repeat {
                        try tick()
                    } while self.Airborne
                    i += 1
                    continue
                }
                var drop: Double = self.Below(self.On.Edge(d) + Double(d * 20), self.Y + 1.0) - self.Y
                if drop > Pet.LowDrop {
                    try self.ClimbDown(d)
                    i += 1
                    continue
                }
                try self.WalkTo(self.On.Edge(d) - Double(d * 15), Pet.WalkSpeed * 1.5)
                try self.HopOff(d, drop)
                i += 1
            }
        }
    }

    func Hearts(_ n: Int) {
        do {
            var i: Int = 0
            while i < n {
                self.Bits.Add(with(Bit()) { o in o.X = (self.rnd.NextDouble() - 0.5) * 36.0; o.Y = (self.Hat < 0 ? -30.0 : -48.0) - self.rnd.NextDouble() * 6.0; o.VX = (self.rnd.NextDouble() - 0.5) * 8.0; o.VY = -10.0 - self.rnd.NextDouble() * 10.0; o.Life = 1.3 })
                i += 1
            }
        }
    }

    // ---------- 堆雪人 ----------
    func BuildSnowman() throws {
        self.snowIn = 2700.0 + self.rnd.NextDouble() * 1800.0   // 自己堆的话，45~75 分钟后才会再想堆
        try self.Descend()
        if self.On != nil {
            return
        }
        self.Building = true
        var hw: Double = SnowScene.HalfW
        var site: Double = max(self.RunEdge(-1) + hw, min(self.RunEdge(1) - hw, self.X))
        self.Scene = SnowScene(site, self.Floor, self.rnd)
        var sc: SnowScene! = self.Scene
        var man: Double = site + SnowScene.ManX
        // 下雪，抬头看
        self.tTurn = 0.0
        self.tArmR = 0.6; self.tArmL = 0.6
        try self.Jump(6.0)
        self.tArmR = 0.0; self.tArmL = 0.0
        try self.Wait(2.0)
        // 身子
        try self.Roll(sc, true, -62.0, SnowScene.BaseR, SnowScene.ManX)
        sc.Burst(SnowScene.ManX, -2.0, 10)
        try self.Wait(0.3)
        do {
            var i: Int = 0
            while i < 3 {
                self.tArmR = 1.0
                try self.Wait(0.16)
                self.tArmR = 0.0
                try self.Wait(0.12)
                sc.Burst(SnowScene.ManX - 12.0, -24.0, 3)
                if i == 1 {
                    sc.Base.Packed = true
                }
                i += 1
            }
        }
        try self.Wait(0.3)
        // 脑袋：滚好以后举起来放上去
        var stop: Double = SnowScene.ManX - SnowScene.BaseR - SnowScene.HeadR - 2.0
        try self.Roll(sc, false, -58.0, SnowScene.HeadR, stop)
        var h: Ball! = sc.Head
        self.tSink = 5.0
        try self.Wait(0.35)
        self.tSink = 0.0
        self.tArmR = 1.0; self.tArmL = 1.0
        self.tEye = 0.3
        var overY: Double = -Pet.Tall - SnowScene.HeadR - (self.Hat < 0 ? 0.0 : 17.0)   // 顶在脑袋（帽子）上
        try self.Arc(h, self.X - site, overY, 14.0, 0.5)
        var target: Double = man - SnowScene.BaseR - Pet.HalfW
        try every({
            h.X = self.X - site
            h.Y = overY - abs(sin(self.Phase)) * 1.5
        }) { try self.WalkTo(target, 16.0) }
        try self.Arc(h, SnowScene.ManX, SnowScene.HeadY, 14.0, 0.55)
        h.Packed = true
        sc.Burst(SnowScene.ManX, -24.0, 10)
        sc.Wobble = 0.5
        self.Rest()
        self.tTurn = 1.0
        try self.Wait(0.7)
        // 装饰：左边装几样，再绕到右边
        for it in [Item.Eyes, Item.Nose, Item.Buttons, Item.TwigL] {
            try self.Place(sc, it, true)
        }
        try self.WalkTo(man + SnowScene.BaseR + Pet.HalfW + 2.0, Pet.WalkSpeed * 1.4)
        self.tTurn = -1.0
        for it in [Item.TwigR, Item.Scarf, Item.Hat] {
            try self.Place(sc, it, false)
        }
        // 庆祝
        try self.Wait(0.5)
        self.tTurn = 0.0
        self.tEye = 0.3
        self.Hearts(3)
        try self.Jumps(3)
        sc.Fall = 0.25
        self.Building = false
        sc.Life = self.SnowmanLife
        try self.Wait(2.0)
        sc.Fall = 0.0
    }

    func Roll(_ sc: SnowScene!, _ isBase: Bool, _ from: Double, _ finalR: Double, _ to: Double) throws {
        let r0: Double = 3.0
        try self.WalkTo(sc.X + from - r0 - Pet.HalfW, Pet.WalkSpeed * 1.6)
        self.tTurn = 1.0
        self.tSink = 5.0   // 蹲下捏一个小雪球
        try self.Wait(0.4)
        var b: Ball! = with(Ball(from, 0.5)) { o in o.Rolling = true }
        if isBase {
            sc.Base = b
        } else {
            sc.Head = b
        }
        while b.R < r0 {
            b.R += self.dt * 5.0
            b.Y = -b.R
            self.tArmR = 0.15 * sin(b.R * 9.0)
            try tick()
        }
        self.tSink = 0.0
        self.tArmR = 0.0
        self.tLean = 1.0
        self.walking = true
        var puff: Double = 0.0
        while b.X < to {
            var k: Double = (b.X - from) / (to - from)
            b.R = r0 + (finalR - r0) * sqrt(max(0.0, k))
            var s: Double = (24.0 - 9.0 * k) * self.dt
            b.RollTo(min(to, b.X + s))
            self.Phase += s * 0.55
            self.X = sc.X + b.X - b.R - Pet.HalfW + 1.0
            puff += self.dt
            if puff > 0.25 {
                puff = 0.0
                sc.Burst(b.X + b.R * 0.5, -1.0, 2)
            }
            try tick()
        }
        b.R = finalR
        b.Y = -finalR
        b.Rolling = false
        self.walking = false
        self.tLean = 0.0
    }

    func Arc(_ b: Ball!, _ x1: Double, _ y1: Double, _ up: Double, _ secs: Double) throws {
        var x0: Double = b.X
        var y0: Double = b.Y
        do {
            var t: Double = 0.0
            while t < secs {
                var k: Double = t / secs
                b.X = x0 + (x1 - x0) * k
                b.Y = y0 + (y1 - y0) * k - up * 4.0 * k * (1.0 - k)
                try tick()
                t += self.dt
            }
        }
        b.X = x1
        b.Y = y1
    }

    func Place(_ sc: SnowScene!, _ it: Item, _ rightHand: Bool) throws {
        self.Held = it
        if rightHand {
            self.tArmR = 0.7
        } else {
            self.tArmL = 0.7
        }
        try self.Wait(0.55)
        var low: Bool = it == Item.Buttons
        if rightHand {
            self.tArmR = low ? 0.2 : 1.0
        } else {
            self.tArmL = 1.0
        }
        if low {
            try self.Wait(0.25)
        } else {
            self.tSink = 4.0
            try self.Wait(0.12)
            self.tSink = 0.0
            self.Sink = 0.0
            self.VY = -sqrt(2.0 * Pet.Gravity * (it == Item.Hat ? 20.0 : it == Item.Eyes || it == Item.Nose ? 8.0 : 5.0))
            repeat {
                try tick()
            } while self.VY < 0.0   // 跳到最高点时装上
        }
        self.Held = Item.None
        sc.Put(it)
        sc.Wobble = 0.3
        while self.Airborne {
            try tick()
        }
        self.tArmR = 0.0; self.tArmL = 0.0
        try self.Wait(0.3)
    }
    var Cake: FireShow!
    var Match: Double = 0
    var MatchX: Double = 0
    var MatchY: Double = 0   // 点火的树枝拿出来没有，火头在哪（X 朝烟花筒那边为正）
    var ArmOut: Double = 0
    var Quake: Double = 0   // 点火那只手伸到离身子中心多远，0 是没在伸；哆嗦时往下掉多少
    var Grime: Double = 0   // 身上还有多少灰，1 是全黑
    var Shiver: Double = -1.0
    var Wonder: Double = -1.0   // 发抖多久了；冒问号多久了
    static let CakeX: Double = 52.0   // 烟花筒离它多远
    var Party: Int = -1   // 指定下一次放什么（试看用）：0 正常，1 哑炮，2 跨年，-1 自己定
    var FuseFor: Double = 0.0   // 引线烧多少秒，0 就是随机（试看用）
    var Sky: Double = 170.0   // 能放多高
    var fireIn: Double = 540.0   // 还有多久才可能再放
    var wished: Int = 0   // 哪一年的零点已经放过了
    // 12 月 31 日傍晚到 1 月 1 日：放得勤一点
    var ToNewYear: (() -> Double)! = { () -> Double in Mac.ToNewYear() }   // 离最近的跨年零点还有多少秒，过了就是负的

    var Eve: Bool {
        var n: Double = self.ToNewYear()
        return n <= 21600.0 && n > -86400.0
    }

    // 快到零点了（提前 25 秒开始准备），或者刚过不到十分钟：该放跨年的了。一年只放一次
    func Midnight() -> Bool {
        var n: Double = self.ToNewYear()
        return n <= 25.0 && n > -575.0 && self.wished != Mac.NewYear()
    }

    // 离跨年零点不到一分半：先别开始放普通的，也别堆雪人，免得撞上
    var Soon: Bool {
        var n: Double = self.ToNewYear()
        return n > 0.0 && n < 90.0 && self.wished != Mac.NewYear()
    }

    var Due: Bool {
        return self.fireIn < 0.0 && self.Ok("party") && !self.Soon
    }
    // 零点这一次只要程序开着就放：不乱走、关掉了放烟花、正在全屏，都不管。Gala：该放了，或者正在放
    var gala: Bool = false
    var popped: Bool = false   // popped：已经有飞上天的了

    var Gala: Bool {
        return self.gala || self.Midnight()
    }

    // 手头的事放下，去放跨年烟花。正被拎着、飞着、挂着、堆着雪人的时候等一等
    func Welcome() {
        if self.gala || !self.Midnight() || self.Dragging || self.Airborne || self.Hanging || self.Building || self.Shift != 0.0 {
            return
        }
        self.greeted = true
        var y: Int = Mac.NewYear()
        self.Party = 2
        self.Do("party")
        self.wished = y
        self.gala = true
        self.popped = false
    }

    // 还没飞上天就被打断：不算放过，待会儿重新来
    func CutShort() {
        if self.gala && !self.popped {
            self.wished = 0
        }
        self.gala = false
    }

    // 火头往引线那边够，手一直在哆嗦。胳膊最多伸到平时的两倍多一点
    func Grope(_ x: Double, _ secs: Double) throws {
        var from: Double = self.MatchX
        do {
            var t: Double = 0.0
            while t < secs {
                self.MatchX = from + (x - from) * Pet.Smooth(min(1.0, t / secs))
                self.Quake = Int(self.Breath / 0.09) % 2 == 0 ? 2.0 : 0.0
                self.MatchY = -17.0 + self.Quake
                self.ArmOut = max(20.0, min(34.0, self.MatchX - 12.0))
                self.blink = max(self.blink, 0.5)
                try tick()
                t += self.dt
            }
        }
        self.MatchX = x
    }
    var Miss: Int = -1   // 第一下：0 一定点着，1 一定没点着，-1 各一半

    // 掏出小火把，倒退两步，伸长了手去点，然后快跑。shy：中间吓得缩回来一次；hit：真的点着了，不然是闭着眼戳空了
    func Ignite(_ s: Int, _ shy: Bool, _ hit: Bool) throws {
        self.Match = 1.0
        self.MatchX = 26.0
        self.MatchY = -34.0
        self.Raise(0.5)
        self.gazeY = 0.0
        try self.Wait(0.45)
        if shy {
            self.Nod = 2.0
            try self.Wait(0.12)
            self.Nod = 0.0
            try self.Wait(0.25)
        }
        try every({
            self.gazeX = Double(s); self.tTurn = self.gazeX
        }) { try self.WalkTo(self.X - Double(s * 16), 26.0) }
        self.gazeX = Double(s); self.tTurn = self.gazeX
        self.Raise(0.0)
        var need: Double = abs(self.Cake.X - self.X) - 25.0   // 引线头离它多远
        self.tTilt = Double(-s * 3)
        self.tSink = 3.0   // 身子往后仰，眯着眼，另一只手不动
        self.ArmOut = 22.0
        self.MatchX = 32.0
        self.MatchY = -24.0
        self.tEye = 0.3
        if shy {
            try self.Grope(need - 9.0, 0.75)
            self.Wince = 3
            self.tLean = -Double(s)   // 差一点，吓得缩回来
            try self.Grope(need - 18.0, 0.13)
            self.Wince = 2
            try self.Grope(need - 18.0, 0.4)
            self.Wince = 0
            self.tEye = 0.3
            self.tLean = 0.0
            try self.Grope(need - 18.0, 0.35)
        }
        try self.Grope(need - (hit ? 3.0 : 12.0), 0.9)
        self.Wince = 2   // 最后一下不敢看
        try self.Grope(need - (hit ? 0.0 : 7.0), 0.4)
        if hit {
            self.Cake.Lit = true
            try self.Grope(need, 0.3)
            self.Wince = 0
            self.tEye = 1.3   // 睁眼一看：着了！
            try self.Grope(need, 0.22)
        } else {
            try self.Grope(need - 7.0, 0.3)
        }
        var mx: Double = Double(s) * self.MatchX
        var my: Double = self.MatchY
        self.Match = 0.0
        self.ArmOut = 0.0
        self.tTilt = 0.0
        self.tSink = 0.0
        self.tEye = 1.0
        self.Hands(0.7)
        if !hit {
            self.Bits.Add(with(Bit()) { o in o.Smoke = true; o.Stay = true; o.Kind = 1; o.X = mx; o.Y = my; o.VY = -18.0; o.Life = 0.9 })   // 小火把灭了
        }
        try self.WalkTo(self.X - Double(s * 32), 92.0)
        self.Wince = 0
        self.Dust(3)
    }

    // 躲在远处，缩着身子发抖，眼睛一直盯着烟花筒
    func Cower(_ s: Int, _ secs: Double, _ left: Double) throws {
        self.gazeX = Double(s); self.tTurn = self.gazeX
        self.gazeY = 0.4
        self.tSink = 6.0
        self.Hands(1.0)
        self.tEye = 1.1
        self.hatTip = 0.0
        var from: Double = self.Cake.Fuse
        if self.Shiver < 0.0 {
            self.Shiver = 0.0
            if self.fit > 0.0 {
                self.NextFit()
            }
        }
        do {
            var t: Double = 0.0
            while t < secs {
                self.Cake.Fuse = from + (left - from) * t / secs   // 引线烧到只剩 left
                self.Shiver += self.dt
                self.Tremble()
                try tick()
                t += self.dt
            }
        }
    }
    // 一轮：闭紧眼睛哆嗦 1.1 秒，睁一只眼偷看（最少 .6 秒），两只都睁开看（最少 .65 秒），赶紧又缩回去。偷看多久每轮都不一样
    static let Fit: Double = 1.1
    var fit: Double = 1.0
    var one: Double = 0.6
    var both: Double = 0.65

    var Shaky: Bool {
        return self.Shiver >= 0.0 && self.fit < Pet.Fit
    }
    var Wince: Int = 0   // 不在哆嗦时也可以用这些眼睛，编号同下

    // 眼睛：0 睁着，1 刚要闭上的一条线，2 使劲闭 > <，3 使劲那一下，往中间挤，4 只睁开靠烟花筒那只
    var Squeeze: Int {
        if self.Shiver < 0.0 {
            return self.Wince
        }
        if self.fit < 0.04 || self.fit >= Pet.Fit + self.one + self.both {
            return 1
        }
        return self.fit < 0.14 ? 3 : self.fit < Pet.Fit ? 2 : self.fit < Pet.Fit + self.one ? 4 : 0
    }

    func NextFit() {
        self.fit = 0.0
        self.one = 0.6 + self.rnd.NextDouble() * 0.9
        self.both = 0.65 + self.rnd.NextDouble() * 1.4
    }

    func Tremble() {
        self.fit += self.dt
        if self.fit >= Pet.Fit + self.one + self.both + 0.05 {
            self.NextFit()
        }
        self.blink = max(self.blink, 0.5)   // 偷看的时候别正好眨眼
        self.Lean = self.Shaky && Int(self.Shiver / 0.1) % 2 == 0 ? 0.5 : 0.0; self.tLean = self.Lean
        self.pomPull = self.Lean * 3.0
        self.tSink = self.Shaky ? 7.0 : self.fit < Pet.Fit + self.one ? 4.5 : 3.0
        self.tEye = 1.0   // 偷看时探起来一点，哆嗦时缩下去
    }

    func Calmly() {
        self.fit = 1.0
        self.Shiver = -1.0
        self.Lean = 0.0; self.tLean = 0.0
        self.pomPull = 0.0
    }

    // 像小狗一样甩：头和身子往两边拧，灰一边甩出来一边掉
    func ShakeOff(_ secs: Double, _ to: Double) throws {
        var from: Double = self.Grime
        var ash: Double = self.Cake.Ash
        var was: Int = -1
        do {
            var t: Double = 0.0
            while t < secs {
                var k: Double = t / secs
                var n: Int = Int(t / 0.1)
                var d: Int = n % 2 == 0 ? 1 : -1
                self.tTilt = Double(d * (k < 0.15 || k > 0.85 ? 2 : 3)); self.Tilt = self.tTilt
                self.tLean = -Double(d); self.Lean = self.tLean
                self.pomPull = Double(d * 12)
                self.tArmL = d > 0 ? 1.0 : -0.2; self.ArmL = self.tArmL
                self.tArmR = d > 0 ? -0.2 : 1.0; self.ArmR = self.tArmR
                self.tSink = 2.0; self.Sink = 2.0
                self.tEye = 0.2
                self.hatTip = n % 2 == 0 ? 3.0 : 0.0
                self.Grime = from + (to - from) * k
                self.Cake.Ash = min(1.0, ash + (from - to) * k)
                self.Cake.AshX = self.X
                if n != was {
                    was = n
                    do {
                        var i: Int = 0
                        while i < 6 {
                            self.Bits.Add(with(Bit()) { o in o.Smoke = true; o.Stay = true; o.Kind = 2; o.X = Double(d) * (12.0 + self.rnd.NextDouble() * 8.0); o.Y = Double(-12 - i * 6); o.VX = Double(d) * (50.0 + self.rnd.NextDouble() * 70.0); o.VY = -50.0 - self.rnd.NextDouble() * 50.0; o.G = 330.0; o.Life = 0.42 + Double(i) * 0.035 })
                            i += 1
                        }
                    }
                    self.Bits.Add(with(Bit()) { o in o.Smoke = true; o.Stay = true; o.Kind = n % 2; o.X = Double(d * 24); o.Y = -16.0 - self.rnd.NextDouble() * 24.0; o.VX = Double(d * 22); o.VY = -12.0; o.Life = 0.7 })
                }
                try tick()
                t += self.dt
            }
        }
        self.Grime = to
        self.Tilt = 0.0; self.tTilt = 0.0
        self.Lean = 0.0; self.tLean = 0.0
        self.pomPull = 0.0
        self.hatTip = 0.0
        self.Hands(0.0)
        self.tSink = 0.0
    }

    // 眼睛跟着那一发走
    func Watch(_ r: Rocket!) {
        var dx: Double = self.Cake.X + r.NowX - self.X
        var dy: Double = r.NowY + 26.0
        var d: Double = max(1.0, sqrt(dx * dx + dy * dy))
        self.tTurn = max(-1.0, min(1.0, dx / d * 1.4)); self.gazeX = self.tTurn
        self.gazeY = max(-1.0, min(1.0, dy / d * 1.4))
    }

    // 引线灭了它还不知道：把这一轮做完，正在偷看的话就再来一轮，最后睁着眼停下来
    func Doubt(_ s: Int) throws {
        var again: Bool = self.fit > Pet.Fit
        while again || self.fit < Pet.Fit + self.one + self.both - 0.06 {
            var was: Double = self.fit
            self.Shiver += self.dt
            self.Tremble()
            if self.fit < was {
                again = false
            }
            try tick()
        }
    }

    func Soot(_ x: Double, _ y: Double, _ n: Int, _ wide: Double) {
        do {
            var i: Int = 0
            while i < n {
                self.Bits.Add(with(Bit()) { o in o.Smoke = true; o.Kind = i % 3 == 0 ? 1 : 0; o.X = x + (self.rnd.NextDouble() - 0.5) * wide; o.Y = y - self.rnd.NextDouble() * 14.0; o.VX = (self.rnd.NextDouble() - 0.5) * 30.0; o.VY = -16.0 - self.rnd.NextDouble() * 20.0; o.Life = 0.8 + self.rnd.NextDouble() * 0.7 })
                i += 1
            }
        }
    }

    // 摆好烟花筒，点着，跑开捂住头。不响就凑过去看
    func Fireworks() throws {
        var kind: Int = self.Party < 0 ? self.rnd.Next(4) == 0 ? 1 : 0 : self.Party
        var miss: Int = self.Miss   // 四次里大概有一次是哑炮
        self.Miss = -1; self.Party = -1
        self.fireIn = self.Eve ? 240.0 + self.rnd.NextDouble() * 240.0 : 900.0 + self.rnd.NextDouble() * 900.0
        if self.On != nil && !self.gala {
            try self.Descend()
        }
        do {
            var i: Int = 0
            while i < 8 && self.On != nil {
                if self.On.Id < 0 {
                    self.On = nil
                    break
                }
                self.skipId = self.On.Id
                self.On = nil
                self.air = true
                self.apex = self.Y
                self.VY = 0.0; self.VX = 0.0
                repeat {
                    try tick()
                } while self.Airborne
                i += 1
            }
        }
        var lo: Double = self.BedL + 78.0
        var hi: Double = self.BedR - 78.0   // 贴着边就往里走走，不然点着了没地方跑
        if lo < hi && (self.X < lo || self.X > hi) {
            try self.WalkTo(max(lo, min(hi, self.X)), Pet.WalkSpeed * 1.6)
        }
        try self.Room(Pet.CakeX + 34.0)
        var s: Int = self.BedSide
        var other: Double = self.X - Double(s) * Pet.CakeX   // 别摆在雪人脚下
        if self.Scene != nil && abs(self.X + Double(s) * Pet.CakeX - self.Scene.X - SnowScene.ManX) < 50.0 && other - 34.0 > self.BedL && other + 34.0 < self.BedR {
            self.BedSide = -s; s = self.BedSide
        }
        self.Sky = max(70.0, min(kind == 2 ? 190.0 : 170.0, self.Y - self.ZoneAt(self.X, self.Y).Top - 56.0))
        var toGo: Double = self.ToNewYear()   // 离零点还有多久
        var count: Bool = kind == 2 && toGo > 0.0 && toGo < 30.0
        if count || self.gala {
            miss = 0
        }
        self.gazeX = Double(s); self.tTurn = self.gazeX
        self.gazeY = 1.0
        self.Raise(0.7)
        try self.Wait(0.25)
        self.Raise(0.2)
        self.Cake = with(FireShow(self.rnd)) { o in o.X = self.X + Double(s) * Pet.CakeX; o.Ground = self.Y; o.Side = -s; o.In = 0.01; o.Number = Mac.NewYear() }
        do {
            var t: Double = 0.0
            while t < 0.32 {
                self.Cake.In = max(0.01, t / 0.32)
                try tick()
                t += self.dt
            }
        }
        self.Cake.In = 1.0
        for d in [-1, 1] {
            self.Bits.Add(with(Bit()) { o in o.Dust = true; o.X = Double(s) * Pet.CakeX + Double(d * 14); o.Y = -2.0; o.VX = Double(d * 26); o.VY = -14.0; o.Life = 0.3 })
        }
        try self.Wait(0.4)
        if miss < 0 ? self.rnd.Next(2) == 0 : miss == 1 {
            try self.Ignite(s, true, false)
            self.NextFit()
            self.one = 0.7
            self.both = 0.9   // 躲好，哆嗦，偷看……怎么没火星
            try self.Cower(s, Pet.Fit + self.one + self.both, 1.0)
            self.Calmly()
            self.Hands(0.0)
            self.tSink = 1.0
            self.tEye = 1.0   // 探头凑近看：真的没着
            self.tTilt = Double(s * 2)
            self.tLean = Double(s)
            try self.Wait(0.7)
            do {
                var i: Int = 0
                while i < 2 {
                    self.tEye = 0.1
                    try self.Wait(0.12)
                    self.tEye = 1.0
                    try self.Wait(0.22)
                    i += 1
                }
            }
            self.tTilt = 0.0
            self.tLean = 0.0
            self.tSink = 0.0
            try self.Wait(0.25)
            self.tEye = 0.1
            self.tTurn = 0.0; self.gazeX = 0.0
            self.gazeY = 1.0
            self.Nod = 2.0
            self.tSink = 4.0   // 低下头，叹口气
            do {
                var t: Double = 0.0
                while t < 0.9 {
                    self.blink = 1.0
                    try tick()
                    t += self.dt
                }
            }
            self.Nod = 0.0
            self.tSink = 0.0
            self.tEye = 1.0
            self.gazeY = 0.0
            try self.Wait(0.3)
            try self.WalkTo(self.Cake.X - Double(s) * Pet.CakeX, 40.0)
            self.gazeX = Double(s); self.tTurn = self.gazeX
            try self.Wait(0.2)
            try self.Ignite(s, false, true)
        } else {
            try self.Ignite(s, true, true)
        }
        var dud: Bool = kind == 1
        var burn: Double = self.FuseFor > 0.0 ? self.FuseFor : 2.0 + self.rnd.NextDouble() * 6.0   // 2~8 秒，谁也不知道什么时候响
        if self.gala && !count {
            burn = 2.0   // 已经过了零点，别再磨蹭
        }
        if count {
            burn = max(2.0, self.ToNewYear())   // 正好烧到零点
        }
        try self.Cower(s, dud ? burn * 0.7 : burn, dud ? 0.3 : 0.0)
        if dud {
            self.Cake.Lit = false
            self.Cake.Fuse = 0.3   // 噗，灭了
            var hx: Double = self.Cake.X - self.X
            self.Bits.Add(with(Bit()) { o in o.Smoke = true; o.Stay = true; o.Kind = 1; o.X = hx - Double(s * 14); o.Y = -22.0; o.VY = -20.0; o.Life = 1.2 })
            try self.Doubt(s)
            self.Calmly()
            self.tSink = 3.0
            self.Hands(0.5)   // 不抖了：咦，怎么没响
            try self.Wait(0.35)
            do {
                var i: Int = 0
                while i < 2 {
                    self.tEye = 0.1
                    try self.Wait(0.12)
                    self.tEye = 1.1
                    try self.Wait(0.2)
                    i += 1
                }
            }
            self.Hands(0.0)
            self.tSink = 0.0
            self.tEye = 1.0
            self.gazeY = 0.0
            self.tTilt = Double(-s * 2)
            self.Wonder = 0.0   // 歪着头想
            do {
                var t: Double = 0.0
                while t < 1.7 {
                    self.Wonder += self.dt
                    if t > 0.85 {
                        self.tTilt = Double(s * 2)
                    }
                    try tick()
                    t += self.dt
                }
            }
            self.Wonder = -1.0
            self.tTilt = 0.0
            try self.WalkTo(self.Cake.X - Double(s * 34), 32.0)
            self.gazeX = Double(s); self.tTurn = self.gazeX
            self.gazeY = 1.0
            self.tTilt = Double(s * 2)
            self.tLean = Double(s)   // 凑近了看
            try self.Wait(0.9)
            self.Nod = 2.0
            try self.Wait(0.18)
            self.Nod = 0.0
            try self.Wait(0.5)
            self.Cake.Fuse = 0.0
            self.tEye = 1.3
            self.gazeY = 0.0
            try self.Wait(0.12)
            self.Cake.Blast = 0.0
            self.Grime = 1.0   // 砰！
            var bx: Double = self.Cake.X - self.X
            self.Soot(bx * 0.6, -14.0, 18, 80.0)
            self.Cake.Burnt = true
            self.hatTip = 40.0
            self.tTilt = Double(-s * 4); self.Tilt = self.tTilt
            self.tLean = -Double(s)
            self.Hands(1.0)
            self.ArmR = 1.0; self.ArmL = 1.0
            self.pomPull = Double(-s * 9)
            self.tEye = 1.3
            self.gazeY = 0.0; self.gazeX = 0.0
            do {
                var t: Double = 0.0
                while t < 0.3 {
                    self.X -= Double(s * 130) * self.dt * (1.0 - t / 0.3)
                    try tick()
                    t += self.dt
                }
            }
            self.tTilt = 0.0
            self.tLean = 0.0
            self.pomPull = 0.0
            self.hatTip = 0.0
            self.Hands(0.0)
            try self.Wait(0.3)
            self.tTurn = 0.0
            self.crouchV = 80.0   // 帽子掉回头上
            try self.Wait(0.9)
            do {
                var i: Int = 0
                while i < 2 {
                    self.tEye = 0.1
                    try self.Wait(0.13)
                    self.tEye = 1.0
                    try self.Wait(0.3)
                    i += 1
                }
            }
            self.Nod = 2.0
            self.tEye = 0.2   // 咳出一口烟
            do {
                var i: Int = 0
                while i < 4 {
                    self.Bits.Add(with(Bit()) { o in o.Smoke = true; o.Kind = 1; o.X = Double(s * (16 + i * 4)); o.Y = -12.0; o.VX = Double(s * (16 + i * 5)); o.VY = Double(-10 - i * 3); o.Life = 0.8 })
                    i += 1
                }
            }
            try self.Wait(0.25)
            self.Nod = 0.0
            self.tEye = 1.0
            try self.Wait(0.7)
            self.gazeY = 1.0
            self.gazeX = -1.0
            self.tArmL = 0.5   // 看看左手，看看右手：全黑了
            try self.Wait(0.55)
            self.tArmL = 0.0
            self.tArmR = 0.5
            self.gazeX = 1.0
            try self.Wait(0.55)
            self.Hands(0.0)
            self.gazeY = 0.0; self.gazeX = 0.0
            try self.Wait(0.25)
            self.tSink = 6.0
            self.tEye = 0.2   // 蹲下去攒劲，使劲甩
            try self.Wait(0.4)
            try self.ShakeOff(1.0, 0.42)
            self.tEye = 1.0
            self.crouchV = 60.0
            try self.Wait(0.35)
            self.gazeX = -1.0
            self.gazeY = 1.0   // 低头一看，还花着呢
            try self.Wait(0.4)
            self.gazeX = 1.0
            try self.Wait(0.35)
            self.gazeY = 0.0; self.gazeX = 0.0
            self.tSink = 6.0
            self.tEye = 0.2
            try self.Wait(0.25)
            try self.ShakeOff(0.8, 0.0)
            self.tEye = 1.0
            self.crouchV = 60.0
            try self.Wait(0.5)
            self.tTurn = Double(s)   // 鼻子里还有灰：吸气，吸气……阿嚏！
            do {
                var i: Int = 1
                while i <= 2 {
                    self.tEye = 0.5
                    self.tTilt = Double(-s * i)
                    self.hatTip = Double(i) * 1.6
                    self.tSink = -1.5
                    self.Hands(0.2 * Double(i))
                    try self.Wait(0.3)
                    self.tTilt = -Double(s) * (Double(i) - 0.5)
                    try self.Wait(0.12)
                    i += 1
                }
            }
            self.tEye = 0.1
            self.tTilt = Double(-s * 3)
            try self.Wait(0.28)
            self.tTilt = Double(s * 3); self.Tilt = self.tTilt
            self.tLean = Double(s); self.Lean = self.tLean
            self.tSink = 5.0; self.Sink = 5.0
            self.Hands(0.0)
            self.hatTip = 12.0
            self.pomPull = Double(s * 12)
            do {
                var i: Int = 0
                while i < 9 {
                    self.Bits.Add(with(Bit()) { o in o.Smoke = true; o.Stay = true; o.Kind = i % 3; o.X = Double(s * (20 + i)); o.Y = Double(-14 + (i % 3 - 1) * 3); o.VX = Double(s * (50 + i * 11)); o.VY = Double((i % 3 - 1) * 14 - 6); o.Life = 0.45 + Double(i) * 0.03 })
                    i += 1
                }
            }
            try self.Wait(0.16)
            self.hatTip = 0.0
            self.pomPull = 0.0
            self.Cake.Kick = 0.14   // 喷嚏一震，筒里最后一发飞出来了
            var late: Rocket! = self.Cake.Fire(Rocket.Heart, 0.0, -self.Sky * 0.74, 6, 6, 0.85)
            try self.Wait(0.12)
            self.tTilt = 0.0
            self.tLean = 0.0
            self.tSink = 0.0
            self.tEye = 1.3
            self.hatTip = 2.6
            while late.Age < 0.3 {
                self.Watch(late)
                try tick()
            }
            self.tEye = 1.0
            self.Happy = true
            self.Hands(0.6)
            try self.Wait(1.5)
        } else {
            self.Cake.Lit = false
            self.Cake.Fuse = 0.0
            var plan: [[Int]] = kind == 2 ? [[Rocket.Ball, -44, 78, 1, 0], [Rocket.Ball, 40, 92, 2, 7], [Rocket.Ring, -6, 66, 3, 0], [Rocket.Willow, -62, 96, 0, 0], [Rocket.Ball, 58, 74, 4, 6], [Rocket.Year, 0, 86, 0, 0], [Rocket.Me, -72, 56, 5, 7], [Rocket.Heart, 74, 56, 6, 6], [Rocket.Willow, 0, 100, 0, 0], [Rocket.Ball, -50, 86, 1, 0], [Rocket.Ball, 50, 86, 2, 7]] : [[Rocket.Ball, -8, 80, 1, 0], [Rocket.Ring, 34, 94, 2, 7], [Rocket.FishKind, -34, 72, 3, 7], [Rocket.Ball, 20, 84, 4, 6], [Rocket.Willow, -4, 98, 0, 0]]
            var gaps: [Double] = kind == 2 ? [0.5, 0.5, 0.45, 0.5, 1.3, 0.7, 0.5, 2.2, 0.35, 0.35, 0.0] : [1.25, 1.0, 1.7, 0.8, 0.0]
            var at: Int = 0
            var wait: Double = 0.0
            var cheer: Double = -1.0
            var all: Double = 0.0
            var first: Rocket! = nil
            while at < plan.Length || !self.Cake.Quiet {
                all += self.dt
                if at < plan.Length {
                    wait -= self.dt
                }
                if at < plan.Length && wait <= 0.0 {
                    var q: [Int] = plan[at]
                    var shell: Rocket! = self.Cake.Fire(q[0], Double(s * -26 + q[1]), -self.Sky * Double(q[2]) / 100.0, q[3], q[4])
                    if first == nil {
                        first = shell
                    }
                    self.popped = true
                    wait = gaps[at]
                    at += 1
                }
                if first.Age < 0.0 {
                    self.Watch(first)
                    self.tEye = 1.2
                    self.hatTip = 2.6
                    if all < 0.25 {
                        self.Shiver += self.dt
                        self.Tremble()
                    } else {
                        if self.Shiver >= 0.0 {
                            self.Calmly()
                        }
                        self.tSink = 2.0
                        self.Hands(0.5)
                    }
                } else if cheer < 0.0 {
                    cheer = 0.0
                    self.tSink = 0.0
                    self.tEye = 1.3
                    self.hatTip = 2.6
                    self.Hands(0.5)
                } else {
                    cheer += self.dt
                    var last: Rocket! = self.Cake.Shells.Count > 0 ? self.Cake.Shells[self.Cake.Shells.Count - 1] : nil
                    if last != nil {
                        self.Watch(last)
                    } else {
                        self.tTurn = 0.0; self.gazeX = 0.0
                        self.gazeY = -1.0
                    }
                    if cheer > 0.5 {
                        self.tEye = 1.1
                    }
                    var jump: Bool = cheer > 1.2 && fmod(cheer, 2.6) < 1.0   // 看高兴了就蹦两下
                    self.Happy = jump
                    self.Cheer(fmod(cheer, 2.6), jump)
                    self.Hands(jump ? 0.9 : 0.35)
                }
                try tick()
            }
            self.Hop = 0.0
            self.tSink = 0.0
        }
        self.hatTip = 0.0
        self.Happy = true
        self.gazeY = 0.0; self.gazeX = 0.0
        self.tTurn = 0.0
        self.Hands(0.3)
        self.Love(1)
        self.Love(-1)
        if self.Cake.Box {
            self.Cake.Box = false
            self.Cake.Out = 0.0
            self.Cake.Ash = 0.0
        }
        try self.Wait(1.2)
        self.Happy = false
        self.Hands(0.0)
        self.Cake = nil
        self.gala = false
        try self.Wait(0.4)
    }
}

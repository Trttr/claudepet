// 由 tools/cs2swift.py 从 claudepet 的 src/Fireworks.cs 生成，不要直接改。
import Foundation

// 一发烟花：先窜上去（Rise 秒），再炸开。位置全由时间算出来，不用每帧推
class Rocket: Obj {
    static let Ball: Int = 0
    static let Willow: Int = 1
    static let Ring: Int = 2
    static let Heart: Int = 3
    static let FishKind: Int = 4
    static let Me: Int = 5
    static let Year: Int = 6
    var X: Double = 0
    var Y: Double = 0
    var Rise: Double = 0.75
    var T: Double = 0
    var Life: Double = 1.7   // X / Y：在哪炸开，相对烟花筒底部
    var Kind: Int = 0
    var Hue: Int = 0
    var Hue2: Int = 0
    var Motes: [Mote] = [Mote]()

    var Age: Double {
        return self.T - self.Rise
    }

    var NowX: Double {   // 现在飞到哪了
        var k: Double = min(1.0, self.T / self.Rise)
        return self.X * (1.0 - (1.0 - k) * (1.0 - k))
    }

    var NowY: Double {
        var k: Double = min(1.0, self.T / self.Rise)
        return -20.0 + (self.Y + 20.0) * (1.0 - (1.0 - k) * (1.0 - k))
    }

    var Over: Bool {
        return self.Age > self.Life
    }

    var Shape: Bool {
        return self.Kind >= Rocket.Heart
    }
}

class Mote: Obj {
    var DX: Double = 0
    var DY: Double = 0
    var Late: Double = 0
    var Hue: Int = 0
}

// 地上的烟花筒和天上的烟花。坐标以 (X, Ground) 为原点，向上为负
class FireShow: Obj {
    var X: Double = 0
    var Ground: Double = 0
    var In: Double = 0
    var Fuse: Double = 1.0
    var T: Double = 0
    var Kick: Double = 0
    var Blast: Double = -1.0
    var Out: Double = -1.0   // In 从手边滑过去；Fuse 引线还剩多少；Blast 贴脸炸开过了多久；Out 收走时那团烟
    var Lit: Bool = false
    var Box: Bool = true
    var Stop: Bool = false
    var Burnt: Bool = false   // Burnt：炸剩下的半截黑筒
    var Ash: Double = 0
    var AshX: Double = 0   // 抖下来的灰堆了多少，在哪
    var Side: Int = 1   // 引线朝哪边（桌宠那边）
    var Shells: [Rocket] = [Rocket]()
    var rnd: Random!

    init(_ r: Random!) {
        super.init()
        self.rnd = r
    }

    var Moving: Bool {   // 画面在动，要一直重画
        return self.Shells.Count > 0 || self.Lit || self.In < 1.0 || self.Kick > 0.0 || self.Blast >= 0.0 || self.Out >= 0.0
    }

    var Quiet: Bool {
        return self.Shells.Count == 0
    }

    var Gone: Bool {
        return self.Stop && self.Quiet && !self.Box && self.Out < 0.0
    }

    func Update(_ dt: Double) {
        self.T += dt
        self.Kick = max(0.0, self.Kick - dt)
        if self.Blast >= 0.0 {
            self.Blast += dt
        }
        if self.Blast > 0.6 {
            self.Blast = -1.0
        }
        if self.Out >= 0.0 {
            self.Out += dt
        }
        if self.Out > 0.45 {
            self.Out = -1.0
        }
        for s in self.Shells {
            s.T += dt
        }
        self.Shells.RemoveAll({ (s: Rocket) -> Bool in s.Over })
    }

    func Clear() {
        if self.Box {
            self.Box = false
            self.Out = 0.0
        }
        self.Lit = false
        self.Stop = true
    }

    func Fire(_ kind: Int, _ x: Double, _ y: Double, _ hue: Int, _ hue2: Int, _ rise: Double = 0.75) -> Rocket! {
        var s: Rocket! = with(Rocket()) { o in o.Kind = kind; o.X = x; o.Y = y; o.Hue = hue; o.Hue2 = hue2; o.Rise = rise }
        if kind == Rocket.Willow {
            s.Life = 2.4
        }
        if s.Shape {
            s.Life = kind == Rocket.Year ? 3.6 : 2.3
        }
        self.Build(s)
        self.Shells.Add(s)
        self.Kick = 0.14
        return s
    }

    func Circle(_ s: Rocket!, _ n: Int, _ r: Double, _ hue: Int, _ late: Double = 0.0, _ wild: Double = 0.07) {
        var off: Double = self.rnd.NextDouble() * 6.28
        do {
            var i: Int = 0
            while i < n {
                var a: Double = off + Double(i) * Double.pi * 2.0 / Double(n)
                var k: Double = r * (1.0 + (self.rnd.NextDouble() - 0.5) * 2.0 * wild)
                s.Motes.Add(with(Mote()) { o in o.DX = cos(a) * k; o.DY = sin(a) * k; o.Hue = hue; o.Late = late })
                i += 1
            }
        }
    }
    static let Hearts: [String] = [".##.##.", "#######", "#######", ".#####.", "..###..", "...#..."]
    static let Fishes: [String] = ["...####...#", ".#######.##", "##o########", "###########", ".#######.##", "...####...#"]
    static let Mes: [String] = ["..########..", "..########..", "..#o####o#..", "###o####o###", "############", "..########..", "..########..", "..#.#..#.#..", "..#.#..#.#.."]
    static let Digits: [[String]] = [["####", "#..#", "#..#", "#..#", "#..#", "####"], ["..#.", ".##.", "..#.", "..#.", "..#.", ".###"], ["####", "...#", "####", "#...", "#...", "####"], ["####", "...#", ".###", "...#", "...#", "####"], ["#..#", "#..#", "####", "...#", "...#", "...#"], ["####", "#...", "####", "...#", "...#", "####"], ["####", "#...", "####", "#..#", "#..#", "####"], ["####", "...#", "..#.", "..#.", ".#..", ".#.."], ["####", "#..#", "####", "#..#", "#..#", "####"], ["####", "#..#", "####", "...#", "...#", "####"]]
    var Number: Int = 2027

    func Pattern(_ s: Rocket!, _ m: [String], _ left: Double, _ top: Double) {
        do {
            var r: Int = 0
            while r < m.Length {
                do {
                    var c: Int = 0
                    while c < m[r].Length {
                        if m[r][c] == chr("#") {
                            s.Motes.Add(with(Mote()) { o in o.DX = left + Double(c * 3); o.DY = top + Double(r * 3); o.Hue = s.Hue })
                        }
                        c += 1
                    }
                }
                r += 1
            }
        }
    }

    func Build(_ s: Rocket!) {
        switch s.Kind {
        case Rocket.Ball:
            self.Circle(s, 24, 25.0, s.Hue)
            self.Circle(s, 15, 16.0, s.Hue2)
            self.Circle(s, 8, 7.5, s.Hue2)
        case Rocket.Willow:
            self.Circle(s, 18, 22.0, s.Hue, 0.0, 0.16)
            self.Circle(s, 10, 11.0, s.Hue, 0.0, 0.2)
        case Rocket.Ring:
            self.Circle(s, 26, 23.0, s.Hue, 0.0, 0.0)
            self.Circle(s, 10, 9.0, s.Hue2, 0.12, 0.1)
        case Rocket.Heart:
            self.Pattern(s, FireShow.Hearts, -10.0, -8.0)
        case Rocket.FishKind:
            self.Pattern(s, FireShow.Fishes, -16.0, -8.0)
        case Rocket.Me:
            self.Pattern(s, FireShow.Mes, -17.0, -13.0)
        case Rocket.Year:
            var n: String = str(self.Number)
            do {
                var i: Int = 0
                while i < n.Length {
                    self.Pattern(s, FireShow.Digits[Int(n[i]) - Int(chr("0"))], Double(-n.Length * 7 + 1 + i * 14), -8.0)
                    i += 1
                }
            }
        default: break
        }
    }
}

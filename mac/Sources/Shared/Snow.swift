// 由 tools/cs2swift.py 从 claudepet 的 src/Snow.cs 生成，不要直接改。
import Foundation

// 雪景。坐标以 (X, 地面) 为原点，向上为负，单位和 pet.svg 一致。
class Ball: Obj {
    var X: Double = 0
    var Y: Double = 0
    var R: Double = 0
    var Angle: Double = 0
    var Rolling: Bool = false
    var Packed: Bool = false   // Packed：拍实成型，按像素图画

    init(_ x: Double, _ r: Double) {
        super.init()
        self.X = x
        self.R = r
        self.Y = -r
    }

    func RollTo(_ x: Double) {
        self.Angle += (x - self.X) / max(self.R, 2.0)
        self.X = x
        self.Y = -self.R
    }
}

class Flake: Obj {
    var X: Double = 0
    var Y: Double = 0
    var VY: Double = 0
    var Sway: Double = 0
    var Size: Double = 0
}

class Puff: Obj {
    var X: Double = 0
    var Y: Double = 0
    var VX: Double = 0
    var VY: Double = 0
    var Age: Double = 0
}

enum Item: Int { case None, Eyes, Nose, Buttons, TwigL, TwigR, Scarf, Hat }

class SnowScene: Obj {
    static let HalfW: Double = 112.0
    static let Height: Double = 108.0
    static let ManX: Double = 14.0
    static let BaseR: Double = 16.0
    static let HeadR: Double = 10.0
    static let HeadY: Double = -34.0
    var X: Double = 0
    var Ground: Double = 0
    var Base: Ball!
    var Head: Ball!
    var Snow: Double = 0
    var SnowTarget: Double = 1.0
    var Fall: Double = 1.0
    var Age: [Double] = [Double](repeating: 0, count: 8)   // 各装饰装上后经过的时间，-1 表示还没装
    var HatKind: Int = 0
    var ScarfKind: Int = 0
    var Melt: Double = -1.0
    var Life: Double = -1.0
    var Wobble: Double = 0
    var Flakes: [Flake] = [Flake]()
    var Puffs: [Puff] = [Puff]()
    var Support: Int = 0   // 摆在哪个窗口上，0 = 屏幕底部
    var VY: Double = 0
    var ClipL: Double = -Double.greatestFiniteMagnitude
    var ClipR: Double = Double.greatestFiniteMagnitude
    var Gone: Bool = false
    var Dirty: Bool = true
    var rnd: Random!
    var spawn: Double = 0

    init(_ x: Double, _ ground: Double, _ r: Random!) {
        super.init()
        self.X = x
        self.Ground = ground
        self.rnd = r
        do {
            var i: Int = 0
            while i < self.Age.Length {
                self.Age[i] = -1.0
                i += 1
            }
        }
        self.HatKind = r.Next(3)
        self.ScarfKind = r.Next(3)
    }

    // 雪花球展开：直接就是堆好的样子，一直飘小雪，不会自己融化
    func Finish() {
        self.Base = with(Ball(SnowScene.ManX, SnowScene.BaseR)) { o in o.Packed = true }
        self.Head = with(Ball(SnowScene.ManX, SnowScene.HeadR)) { o in o.Packed = true; o.Y = SnowScene.HeadY }
        do {
            var i: Int = 1
            while i < self.Age.Length {
                self.Age[i] = 1.0
                i += 1
            }
        }
        self.Life = Double.infinity
        self.Fall = 0.4
        self.Burst(SnowScene.ManX, -10.0, 16)
    }
    // 从包袱里放出来：雪人从下往上一层一层冒出来，再一样一样戴上东西。Build 是放出来以后过了多久，-1 = 已经是完整的
    var Build: Double = -1.0
    static let LayerAt: [Double] = [0.05, 0.17, 0.29, 0.41, 0.53]   // 身子三层，脑袋两层
    static let LayerY: [Double] = [-4.0, -14.0, -24.0, -32.0, -40.0]
    static let Order: [Item] = [Item.Buttons, Item.Scarf, Item.Eyes, Item.Nose, Item.TwigL, Item.TwigR, Item.Hat]
    var endFall: Double = 0

    var Layers: Int {
        if self.Build < 0.0 {
            return 5
        }
        var n: Int = 0
        while n < 5 && SnowScene.LayerAt[n] <= self.Build {
            n += 1
        }
        return n
    }

    var Fresh: Bool {   // 刚冒出来的那层先胖一圈
        var n: Int = self.Layers
        return self.Build >= 0.0 && n > 0 && self.Build - SnowScene.LayerAt[n - 1] < 0.07
    }

    var BodyFrom: Int {
        var n: Int = self.Layers
        return n > 2 ? 0 : n == 2 ? 5 : n == 1 ? 10 : 13
    }

    var HeadFrom: Int {
        var n: Int = self.Layers
        return n > 4 ? 0 : n == 4 ? 3 : 8
    }

    func Grow(_ life: Double, _ fall: Double) {
        self.Base = with(Ball(SnowScene.ManX, SnowScene.BaseR)) { o in o.Packed = true }
        self.Head = with(Ball(SnowScene.ManX, SnowScene.HeadR)) { o in o.Packed = true; o.Y = SnowScene.HeadY }
        self.Build = 0.0
        self.Life = life
        self.endFall = fall
        self.Fall = 0.5
        self.Burst(SnowScene.ManX, -4.0, 10)
    }

    func Growing(_ dt: Double) {
        var was: Int = self.Layers
        var had: Int = self.Worn
        self.Build += dt
        self.Dirty = true
        if self.Layers > was {
            self.Burst(SnowScene.ManX, SnowScene.LayerY[was], 6)
        }
        do {
            var i: Int = had
            while i < self.Worn {
                self.Put(SnowScene.Order[i])
                i += 1
            }
        }
        if self.Build < 1.35 {
            return
        }
        self.Build = -1.0
        self.Fall = self.endFall
        self.Wobble = 0.5
        self.Burst(SnowScene.ManX, -40.0, 10)
    }

    var Worn: Int {
        return max(0, min(SnowScene.Order.Length, Int(floor((self.Build - 0.57) / 0.08))))
    }

    func Put(_ it: Item) {
        self.Age[it.rawValue] = 0.0
    }

    func StartMelt() {
        if self.Melt < 0.0 {
            self.Melt = 0.0
            self.Fall = 0.0
            self.SnowTarget = 0.0
            self.Life = -1.0
        }
    }

    func Burst(_ x: Double, _ y: Double, _ n: Int) {
        do {
            var i: Int = 0
            while i < n {
                self.Puffs.Add(with(Puff()) { o in o.X = x; o.Y = y; o.VX = (self.rnd.NextDouble() - 0.5) * 50.0; o.VY = -15.0 - self.rnd.NextDouble() * 35.0 })
                i += 1
            }
        }
    }

    func Update(_ dt: Double) {
        self.Dirty = self.Flakes.Count > 0 || self.Puffs.Count > 0 || self.Life < 0.0 || self.Wobble > 0.0 || self.Fall > 0.0
        self.Snow += (self.SnowTarget - self.Snow) * min(1.0, dt * (self.Build >= 0.0 ? 3.0 : 0.5))
        if self.Build >= 0.0 && self.Melt < 0.0 {
            self.Growing(dt)
        }
        do {
            var i: Int = 0
            while i < self.Age.Length {
                if self.Age[i] >= 0.0 && self.Age[i] < 1.0 {
                    self.Age[i] += dt
                    self.Dirty = true
                }
                i += 1
            }
        }
        self.Wobble = max(0.0, self.Wobble - dt)
        self.spawn += dt * 18.0 * self.Fall
        while self.spawn > 1.0 {
            self.spawn -= 1.0
            self.Flakes.Add(with(Flake()) { o in o.X = (self.rnd.NextDouble() * 2.0 - 1.0) * SnowScene.HalfW; o.Y = -SnowScene.Height; o.VY = 16.0 + self.rnd.NextDouble() * 14.0; o.Sway = self.rnd.NextDouble() * 6.28; o.Size = self.rnd.Next(5) == 0 ? 2.0 : 1.0 })
        }
        for f in self.Flakes {
            f.Y += f.VY * dt
            f.Sway += dt * 1.6
            f.X += sin(f.Sway) * 5.0 * dt
        }
        self.Flakes.RemoveAll({ (f: Flake) -> Bool in f.Y > -2.0 })
        for p in self.Puffs {
            p.Age += dt
            p.VY += 130.0 * dt
            p.X += p.VX * dt
            p.Y = min(-1.0, p.Y + p.VY * dt)
        }
        self.Puffs.RemoveAll({ (p: Puff) -> Bool in p.Age > 0.6 })
        if self.Life > 0.0 {
            self.Life -= dt
            if self.Life <= 0.0 {
                self.StartMelt()
            }
        }
        if self.Melt >= 0.0 {
            self.Melt += dt / 9.0
            if self.Melt >= 1.0 {
                self.Gone = true
            }
        }
    }
}

// 打包好的雪景：一个可以拖来拖去的雪花球
class SnowGlobe: Obj {
    var X: Double = 0
    var Y: Double = 0
    var VY: Double = 0
    var Swirl: Double = 0
    var Phase: Double = 0   // Swirl：球里的雪被晃得多厉害
    var Held: Bool = false
    var Bundle: Bool = false   // 拖雪人时裹成的包袱，放下后自己打开
    var Open: Double = 0
    var Sway: Double = 0
    var Life: Double = 0
    var Fall: Double = 0   // Open：落地后过了多久；Sway：拎着时甩来甩去；Life、Fall：雪景原来的状态
    var Support: Int = 0
    var HatKind: Int = 0
    var ScarfKind: Int = 0
}

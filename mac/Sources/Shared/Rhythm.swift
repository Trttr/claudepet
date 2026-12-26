// 由 tools/cs2swift.py 从 claudepet 的 src/Rhythm.cs 生成，不要直接改。
import Foundation

// 从音量起伏里听出节拍：记下最近 12 秒「声音突然变大」的程度，找出它多久重复一次、重音落在哪
class Rhythm: Obj {
    static let Bin: Double = 0.02
    static let N: Int = 600
    static let Far: Int = 212
    var hit: [Double] = [Double](repeating: 0, count: Rhythm.N)
    var tap: [Double] = [Double](repeating: 0, count: Rhythm.N)
    var thud: [Double] = [Double](repeating: 0, count: Rhythm.N)   // 环形，每格 20 毫秒。tap 是突然变响，thud 是变响以后还拖着（鼓是这样，镲片一下就没了），hit 是两样加起来
    var ac: [Double] = [Double](repeating: 0, count: Rhythm.Far + 2)
    var head: Int = -1
    var low: Double = 1.0
    var cur: Double = 0
    var p1: Double = 0
    var p2: Double = 0
    var p3: Double = 0
    var p4: Double = 0
    var p5: Double = 0
    var p6: Double = 0
    var top: Double = 0.001
    var shortAvg: Double = 0
    var longAvg: Double = 0
    var nextLook: Double = 0
    var anchor: Double = 0
    var agree: Int = 0
    var bins: Int = 0
    var votes: Int = 0
    var heard: Int = 0
    var maybe: Double = 0
    var sound: Double = 0   // sound：上次有声音是什么时候
    var Period: Double = 0.6   // 一拍几秒
    var Beat: Double = 0   // 走到第几拍了，整数的时候正好是重音
    var Loud: Double = 0.5   // 现在这段比平时响还是轻，0~1
    var Locked: Bool = false   // 听出节拍了没有

    func Reset() {
        do {
            var i: Int = 0
            while i < Rhythm.N {
                self.hit[i] = 0.0
                i += 1
            }
        }
        self.head = -1
        self.longAvg = 0.0; self.shortAvg = 0.0; self.p6 = 0.0; self.p5 = 0.0; self.p4 = 0.0; self.p3 = 0.0; self.p2 = 0.0; self.p1 = 0.0; self.cur = 0.0
        self.top = 0.001
        self.Period = 0.6
        self.Loud = 0.5
        self.Locked = false
        self.heard = 0; self.votes = 0; self.bins = 0; self.agree = 0
        self.low = 1.0
        do {
            var i: Int = 0
            while i < Rhythm.N {
                self.tap[i] = 0.0
                self.thud[i] = 0.0
                i += 1
            }
        }
    }

    // t 秒时的音量峰值（0~1）
    func Add(_ t: Double, _ peak: Double) {
        var b: Int = Int(t / Rhythm.Bin)
        if self.head < 0 || b - self.head > Rhythm.N {
            self.Reset()
            self.head = b
            self.nextLook = t + 2.5
        }
        if peak > 0.0004 {
            if t - self.sound > 0.7 {
                self.heard = 0
                self.Locked = false
                self.agree = 0
                self.votes = 0
                self.nextLook = t + 2.0
            }
            self.sound = t
        }
        while self.head < b {
            self.Close()
            self.heard += 1
            self.head += 1
            self.hit[Int(self.head % Rhythm.N)] = 0.0
            self.cur = max(peak, 0.0)
        }
        self.cur = max(self.cur, peak)
        if t < self.nextLook {
            return
        }
        self.nextLook = t + 0.5
        self.Look(t)
    }

    func Close() {
        self.top = max(self.cur, self.top * 0.9995)
        self.low = min(self.cur, self.low + (self.top - self.low) * 0.002)   // 按这首歌自己最轻到最响的范围来看，录得很满的歌也看得出起伏
        var e: Double = sqrt(self.cur / max(self.top, 0.001))
        var x: Double = max(0.0, (self.cur - self.low) / max(self.top - self.low, 0.001))
        x *= sqrt(x)
        if self.head >= 3 {
            var k: Int = Int((self.head - 3) % Rhythm.N)
            var was: Double = (self.p4 + self.p5 + self.p6) / 3.0
            self.tap[k] = max(0.0, self.p3 - was)
            self.thud[k] = max(0.0, (x + self.p1 + self.p2 + self.p3) / 4.0 - was)
            self.hit[k] = self.tap[k] + self.thud[k]
        }
        self.p6 = self.p5
        self.p5 = self.p4
        self.p4 = self.p3
        self.p3 = self.p2
        self.p2 = self.p1
        self.p1 = x
        self.bins += 1
        self.shortAvg += (e - self.shortAvg) * Rhythm.Bin / 0.8
        self.longAvg += (e - self.longAvg) * max(Rhythm.Bin / 12.0, 1.0 / Double(self.bins))
        if self.bins < 60 {
            self.shortAvg = self.longAvg
        }
        self.Loud = max(0.0, min(1.0, 0.5 + (self.shortAvg / max(0.02, self.longAvg) - 1.0) * 2.0))
    }

    func At(_ v: [Double], _ ago: Double) -> Double {
        var i: Int = Int(ago)
        var f: Double = ago - Double(i)
        if i + 1 >= Rhythm.N - 5 {
            return 0.0
        }
        return self.Old(v, i) * (1.0 - f) + self.Old(v, i + 1) * f
    }

    func Old(_ v: [Double], _ i: Int) -> Double {
        var k: Int = self.head - 4 - i
        return k < 0 ? 0.0 : v[Int(k % Rhythm.N)]
    }

    // 一拍有 g 格说得通吗：隔一拍、两拍、三拍、四拍都要像。隔 4/3 拍也像的话，多半是把附点当成拍子了
    func Fit(_ g: Double) -> Double {
        return (self.Lag(g) + self.Lag(g * 2.0) + 0.3 * self.Lag(g * 3.0) + 1.6 * self.Lag(g * 4.0) - 0.8 * max(0.0, self.Lag(g * 4.0 / 3.0)) - 0.4 * max(0.0, self.Lag(g * 8.0 / 3.0))) / 3.9
    }

    func Lag(_ g: Double) -> Double {
        var i: Int = Int(g)
        var f: Double = g - Double(i)
        return i > Rhythm.Far ? 0.0 : self.ac[i] * (1.0 - f) + self.ac[i + 1] * f
    }

    func Look(_ t: Double) {
        var mean: Double = 0.0
        var power: Double = 0.0
        var n: Int = min(Rhythm.N - 5, self.heard)
        if n < 90 {
            return
        }
        do {
            var i: Int = 0
            while i < n {
                mean += self.Old(self.hit, i)
                i += 1
            }
        }
        mean /= Double(n)
        do {
            var i: Int = 0
            while i < n {
                power += (self.Old(self.hit, i) - mean) * (self.Old(self.hit, i) - mean)
                i += 1
            }
        }
        if power < 1e-6 {
            self.Locked = false
            return
        }
        do {
            var g: Int = 10
            while g < Rhythm.Far + 2 {
                self.ac[g] = 0.0
                if n - g < 40 {
                    g += 1
                    continue
                }
                do {
                    var i: Int = 0
                    while i + g < n {
                        self.ac[g] += (self.Old(self.hit, i) - mean) * (self.Old(self.hit, i + g) - mean)
                        i += 1
                    }
                }
                self.ac[g] /= power * (Double(n - g)) / Double(n)
                g += 1
            }
        }
        var best: Double = 0.0
        var score: Double = 0.0
        do {
            var g: Double = 21.0
            while g <= 52.0 {
                var o: Double = (log(g * Rhythm.Bin / 0.55) / log(2.0))
                var s: Double = self.Fit(g) * exp(-o * o * 0.9)   // 偏爱每分钟 110 拍左右，点头最舒服
                if s > score {
                    score = s
                    best = g
                }
                g += 0.25
            }
        }
        if self.Locked {
            var near: Double = 0.0
            var most: Double = 0.0
            var now: Double = self.Period / Rhythm.Bin
            do {
                var g: Double = max(21.0, now - 1.5)
                while g <= min(52.0, now + 1.5) {
                    var s: Double = self.Fit(g)
                    if s > most {
                        most = s
                        near = g
                    }
                    g += 0.125
                }
            }
            if near > 0.0 && most > self.Fit(best) * 0.7 {
                best = near
            }
        }
        if best == 0.0 || self.Fit(best) < 0.1 {
            self.agree = max(0, self.agree - 1)
            if self.agree == 0 {
                self.Locked = false
            }
            return
        }
        var p: Double = best * Rhythm.Bin
        if self.Locked && abs(p / self.Period - 1.0) < 0.06 {
            self.Period += (p - self.Period) * 0.25
            self.agree = min(8, self.agree + 1)
            self.votes = 0
        } else {
            self.votes = abs(p / max(0.01, self.maybe) - 1.0) < 0.06 ? self.votes + 1 : 0
            if self.votes >= (self.Locked ? 6 : 1) {
                self.Period = p
                self.Locked = true
                self.agree = 2
                self.votes = 0
            }
        }
        self.maybe = p
        if !self.Locked {
            return
        }
        var P: Double = self.Period / Rhythm.Bin
        var at: Double = 0.0
        var sum: Double = -1.0
        do {
            var o: Double = 0.0
            while o < P {
                var s: Double = 0.0
                var w: Double = 1.0
                do {
                    var a: Double = o
                    while a < Double(n) {
                        s += w * (self.At(self.thud, a) + 0.5 * self.At(self.thud, a + 1.0) + 0.5 * self.At(self.thud, max(0.0, a - 1.0)))
                        w *= 0.93
                        a += P
                    }
                }
                if s > sum {
                    sum = s
                    at = o
                }
                o += 0.5
            }
        }
        var mid: Double = at
        sum = -1.0
        do {
            var o: Double = max(0.0, mid - 3.0)
            while o <= mid + 3.0 {
                var s: Double = 0.0
                var w: Double = 1.0
                do {
                    var a: Double = o
                    while a < Double(n) {
                        s += w * self.At(self.tap, a)
                        w *= 0.93
                        a += P
                    }
                }
                if s > sum {
                    sum = s
                    at = o
                }
                o += 0.25
            }
        }
        self.anchor = (Double(self.head - 4) - at) * Rhythm.Bin
    }

    // 每帧走一步，慢慢对齐到听出来的重音，不会倒退
    func Step(_ t: Double, _ dt: Double) {
        var go: Double = dt / self.Period
        if self.Locked {
            var off: Double = (t - self.anchor) / self.Period - self.Beat
            off -= round2(off)
            go += (off - dt / self.Period) * min(1.0, dt * 5.0)
        }
        self.Beat += max(0.0, go)
    }
}

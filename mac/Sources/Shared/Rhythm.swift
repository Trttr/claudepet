// 由 tools/cs2swift.py 从 claudepet 的 src/Rhythm.cs 生成，不要直接改。
import Foundation

// 从音量起伏里听出节拍：记下最近 8 秒「声音突然变大」的程度，找出它多久重复一次、重音落在哪
class Rhythm: Obj {
    static let Bin: Double = 0.02
    static let N: Int = 400
    var hit: [Double] = [Double](repeating: 0, count: Rhythm.N)   // 环形，每格 20 毫秒
    var head: Int = -1
    var cur: Double = 0
    var p1: Double = 0
    var p2: Double = 0
    var p3: Double = 0
    var top: Double = 0.001
    var shortAvg: Double = 0
    var longAvg: Double = 0
    var nextLook: Double = 0
    var anchor: Double = 0
    var agree: Int = 0
    var bins: Int = 0
    var votes: Int = 0
    var maybe: Double = 0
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
        self.longAvg = 0.0; self.shortAvg = 0.0; self.p3 = 0.0; self.p2 = 0.0; self.p1 = 0.0; self.cur = 0.0
        self.top = 0.001
        self.Period = 0.6
        self.Loud = 0.5
        self.Locked = false
        self.votes = 0; self.bins = 0; self.agree = 0
    }

    // t 秒时的音量峰值（0~1）
    func Add(_ t: Double, _ peak: Double) {
        var b: Int = Int(t / Rhythm.Bin)
        if self.head < 0 || b - self.head > Rhythm.N {
            self.Reset()
            self.head = b
            self.nextLook = t + 2.5
        }
        while self.head < b {
            self.Close()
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
        var e: Double = sqrt(self.cur / max(self.top, 0.001))
        self.hit[Int(self.head % Rhythm.N)] = max(0.0, e - (self.p1 + self.p2 + self.p3) / 3.0)
        self.p3 = self.p2
        self.p2 = self.p1
        self.p1 = e
        self.bins += 1
        self.shortAvg += (e - self.shortAvg) * Rhythm.Bin / 0.8
        self.longAvg += (e - self.longAvg) * max(Rhythm.Bin / 12.0, 1.0 / Double(self.bins))
        if self.bins < 60 {
            self.shortAvg = self.longAvg
        }
        self.Loud = max(0.0, min(1.0, 0.5 + (self.shortAvg / max(0.02, self.longAvg) - 1.0) * 2.0))
    }

    func At(_ ago: Double) -> Double {
        var i: Int = Int(ago)
        var f: Double = ago - Double(i)
        if i + 1 >= Rhythm.N - 2 {
            return 0.0
        }
        return self.Old(i) * (1.0 - f) + self.Old(i + 1) * f
    }

    func Old(_ i: Int) -> Double {
        var k: Int = self.head - 1 - i
        return k < 0 ? 0.0 : self.hit[Int(k % Rhythm.N)]
    }

    func Look(_ t: Double) {
        var mean: Double = 0.0
        var power: Double = 0.0
        do {
            var i: Int = 0
            while i < Rhythm.N - 2 {
                mean += self.Old(i)
                i += 1
            }
        }
        mean /= Double(Rhythm.N - 2)
        do {
            var i: Int = 0
            while i < Rhythm.N - 2 {
                power += (self.Old(i) - mean) * (self.Old(i) - mean)
                i += 1
            }
        }
        if power < 1e-6 {
            self.Locked = false
            return
        }
        var ac: [Double] = [Double](repeating: 0, count: 54)
        do {
            var g: Int = 14
            while g < 54 {
                do {
                    var i: Int = 0
                    while i + g < Rhythm.N - 2 {
                        ac[g] += (self.Old(i) - mean) * (self.Old(i + g) - mean)
                        i += 1
                    }
                }
                ac[g] /= power * (Double(Rhythm.N - 2 - g)) / (Double(Rhythm.N - 2))
                g += 1
            }
        }
        var best: Int = 0
        var score: Double = 0.0
        do {
            var g: Int = 21
            while g < 53 {
                if ac[g] < ac[g - 1] || ac[g] < ac[g + 1] {
                    g += 1
                    continue
                }
                var o: Double = (log(Double(g) * Rhythm.Bin / 0.55) / log(2.0))
                var s: Double = ac[g] * exp(-o * o * 0.9)   // 偏爱每分钟 110 拍左右，点头最舒服
                if s > score {
                    score = s
                    best = g
                }
                g += 1
            }
        }
        if self.Locked {
            var near: Int = 0
            var now: Int = Int(round2(self.Period / Rhythm.Bin))
            do {
                var g: Int = max(21, now - 2)
                while g <= min(52, now + 2) {
                    if near == 0 || ac[g] > ac[near] {
                        near = g
                    }
                    g += 1
                }
            }
            if near > 0 && ac[near] > ac[best] * 0.5 {
                best = near
            }
        }
        if best == 0 || ac[best] < 0.13 {
            self.agree = max(0, self.agree - 1)
            if self.agree == 0 {
                self.Locked = false
            }
            return
        }
        var d: Double = ac[best - 1] - 2.0 * ac[best] + ac[best + 1]
        var p: Double = (Double(best) + (d < 0.0 ? 0.5 * (ac[best - 1] - ac[best + 1]) / d : 0.0)) * Rhythm.Bin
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
        var bestO: Double = 0.0
        var sum: Double = -1.0
        do {
            var o: Double = 0.0
            while o < P {
                var s: Double = 0.0
                var w: Double = 1.0
                do {
                    var a: Double = o
                    while a < Double(Rhythm.N - 4) {
                        s += w * self.At(a)
                        w *= 0.9
                        a += P
                    }
                }
                if s > sum {
                    sum = s
                    bestO = o
                }
                o += 0.5
            }
        }
        self.anchor = (Double(self.head) - bestO - 0.5) * Rhythm.Bin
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

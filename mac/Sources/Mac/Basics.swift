import Foundation

// C# 里有、Swift 里叫法不一样的东西。转换出来的代码（Sources/Shared）靠这些才能编译。

/// 所有转换出来的类的祖宗：按“是不是同一个”比较。
class Obj: Hashable {
    init() {}
    static func == (a: Obj, b: Obj) -> Bool { a === b }
    func hash(into h: inout Hasher) { h.combine(ObjectIdentifier(self)) }
}

@inline(__always) func with<T: AnyObject>(_ o: T, _ set: (T) -> Void) -> T { set(o); return o }
@inline(__always) func chr(_ c: Unicode.Scalar) -> UInt16 { UInt16(truncatingIfNeeded: c.value) }
@inline(__always) func sgn(_ v: Double) -> Int { v > 0 ? 1 : v < 0 ? -1 : 0 }
@inline(__always) func round2(_ v: Double) -> Double { v.rounded(.toNearestOrEven) }
func str<T>(_ v: T) -> String { "\(v)" }

/// 可以固定种子的随机数，测试时能重现。
final class Random: Obj {
    private var state: UInt64
    init(_ seed: Int) { state = UInt64(bitPattern: Int64(seed)) }

    private func bits() -> UInt64 {   // SplitMix64
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
    func NextDouble() -> Double { Double(bits() >> 11) / 9007199254740992 }
    func Next(_ n: Int) -> Int { min(n - 1, Int(NextDouble() * Double(n))) }
}

extension Array {
    var Length: Int { count }
    var Count: Int { count }
    mutating func Add(_ x: Element) { append(x) }
    mutating func Insert(_ i: Int, _ x: Element) { insert(x, at: i) }
    mutating func RemoveAt(_ i: Int) { remove(at: i) }
    mutating func RemoveAll(_ f: (Element) -> Bool) { removeAll(where: f) }
    mutating func Clear() { removeAll() }
    func Find(_ f: (Element) -> Bool) -> Element? { first(where: f) }
    func FindAll(_ f: (Element) -> Bool) -> [Element] { filter(f) }
    func Exists(_ f: (Element) -> Bool) -> Bool { contains(where: f) }
    func ToArray() -> [Element] { self }
}
extension Array where Element: Equatable {
    func Contains(_ x: Element?) -> Bool { x.map(contains) ?? false }
    func IndexOf(_ x: Element) -> Int { firstIndex(of: x) ?? -1 }
}
extension Set {
    mutating func Add(_ x: Element) { insert(x) }
    mutating func RemoveWhere(_ f: (Element) -> Bool) { self = filter { !f($0) } }
}
extension Dictionary {
    func ContainsKey(_ k: Key) -> Bool { self[k] != nil }
}

/// C# 的字符串按 UTF-16 数。
extension String {
    var Length: Int { utf16.count }
    private func at(_ i: Int) -> String.Index { utf16.index(utf16.startIndex, offsetBy: i) }
    subscript(_ i: Int) -> UInt16 { utf16[at(i)] }
    func Substring(_ from: Int) -> String { String(self[at(from)...]) }
    func Substring(_ from: Int, _ n: Int) -> String { String(self[at(from)..<at(from + n)]) }
    func Split(_ c: UInt16) -> [String] { components(separatedBy: String(UnicodeScalar(c)!)) }
    func IndexOf(_ c: UInt16) -> Int { utf16.firstIndex(of: c).map { utf16.distance(from: utf16.startIndex, to: $0) } ?? -1 }
    func IndexOf(_ s: String) -> Int { range(of: s).map { utf16.distance(from: utf16.startIndex, to: $0.lowerBound) } ?? -1 }
    func StartsWith(_ s: String) -> Bool { hasPrefix(s) }
    func Replace(_ a: String, _ b: String) -> String { replacingOccurrences(of: a, with: b) }
    func Trim() -> String { trimmingCharacters(in: .whitespacesAndNewlines) }
    func TrimStart() -> String { String(drop(while: \.isWhitespace)) }
}

struct Version: Comparable {
    var a = 0, b = 0, c = 0
    init() {}
    init(_ a: Int, _ b: Int, _ c: Int) { self.a = a; self.b = b; self.c = c }
    init?(_ s: String) {
        let p = s.drop { !$0.isNumber }.split(separator: ".").map { Int($0) }
        guard p.count >= 2, let a = p[0], let b = p[1] else { return nil }
        self.init(a, b, p.count > 2 ? p[2] ?? 0 : 0)
    }
    static func < (x: Version, y: Version) -> Bool { (x.a, x.b, x.c) < (y.a, y.b, y.c) }
}

struct DateTime {
    var Hour = 0, Minute = 0
    static var Now: DateTime {
        let c = Calendar.current.dateComponents([.hour, .minute], from: Date())
        return DateTime(Hour: c.hour ?? 0, Minute: c.minute ?? 0)
    }
}

// ---------- 动作：可以逐帧暂停的函数 ----------
typealias Body = () throws -> Void
func go(_ b: @escaping Body) -> Body { b }
func tick() throws { try Routine.tick() }
func every(_ each: @escaping () -> Void, _ run: Body) throws { try Routine.every(each, run) }

/// 一段动作，对应 C# 的 `IEnumerator<int>`。
///
/// 动作跑在自己的线程上，但和主线程严格轮流执行：`MoveNext()` 会一直等到动作
/// 执行到下一个 `tick()`（或结束）才返回，所以两边不会同时碰 `Pet` 的状态。
final class Routine {
    private struct Cancelled: Error {}
    private final class Worker: Thread {
        let routine: Routine
        init(_ routine: Routine) { self.routine = routine }
        override func main() { routine.run() }
    }

    private var body: Body?
    private let toBody = DispatchSemaphore(value: 0), toHost = DispatchSemaphore(value: 0)
    private var started = false, finished = false, cancelled = false
    private var hooks: [() -> Void] = []

    init(_ body: Body!) { self.body = body }

    /// 执行到下一帧。动作已经结束时返回 false。
    func MoveNext() -> Bool {
        if finished { return false }
        if started { toBody.signal() } else {
            started = true
            let w = Worker(self)
            w.qualityOfService = .userInteractive
            w.start()
        }
        toHost.wait()
        return !finished
    }

    /// 放弃剩下的动作，并等线程退出。
    func cancel() {
        guard started, !finished else { return }
        cancelled = true
        toBody.signal()
        toHost.wait()
    }

    private func run() {
        do { try body?() } catch {}
        body = nil
        finished = true
        toHost.signal()
    }

    private static var mine: Routine {
        guard let r = (Thread.current as? Worker)?.routine else { preconditionFailure("tick() 只能在动作里调用") }
        return r
    }

    /// 这一帧做完了，等下一帧。
    static func tick() throws {
        let r = mine
        for h in r.hooks.reversed() { h() }
        r.toHost.signal()
        r.toBody.wait()
        if r.cancelled { throw Cancelled() }
    }

    /// 做 run 的同时，每一帧再多做一点 each。
    static func every(_ each: @escaping () -> Void, _ run: Body) throws {
        let r = mine
        r.hooks.append(each)
        defer { r.hooks.removeLast() }
        try run()
    }
}

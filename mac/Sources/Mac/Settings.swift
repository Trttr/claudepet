import AppKit
import ServiceManagement

/// 记住选过的东西，存在系统的偏好设置里（defaults read local.brickpet）。
enum Settings {
    static var store = UserDefaults.standard
    static func Get(_ name: String, _ otherwise: String) -> String { store.string(forKey: name) ?? otherwise }
    static func GetInt(_ name: String, _ otherwise: Int) -> Int { Int(Get(name, "")) ?? otherwise }
    static func GetColor(_ name: String, _ otherwise: Color) -> Color { Color(hex: Get(name, "")) ?? otherwise }
    static func Set(_ name: String, _ v: String) { store.set(v, forKey: name) }
    static func Set(_ name: String, _ c: Color) { Set(name, String(format: "#%02X%02X%02X", c.R, c.G, c.B)) }
}

/// 钓到过一种鱼：几条、第一次是哪天。
final class Entry: Obj {
    var Count = 0, day = ""                                   // yyyy-MM-dd
    var Day: String { day.replacingOccurrences(of: "-", with: ".") }
    init(_ n: Int, _ day: String) { Count = n; self.day = day }
}

/// 鱼篓。和 Windows 版一样存成一行：名字:几条:哪天,……。shiny 是其中炫彩的，另存一行。
enum Basket {
    private static var all = read("fish"), shiny = read("shiny")
    private static func read(_ line: String) -> [String: Entry] {
        var r: [String: Entry] = [:]
        for s in Settings.Get(line, "").split(separator: ",") {
            let p = s.split(separator: ":").map(String.init)
            if p.count == 3, let n = Int(p[1]), n > 0 { r[p[0]] = Entry(n, p[2]) }
        }
        return r
    }
    static func Of(_ f: Fish!) -> Entry! { all[f.Name] }
    static func Shiny(_ f: Fish!) -> Entry! { shiny[f.Name] }
    static var Kinds: Int { Fish.All.filter { Of($0) != nil }.count }
    static var Shinies: Int { Fish.All.filter { Shiny($0) != nil }.count }
    static func Add(_ f: Fish, _ glow: Bool) {
        one("fish", &all, f)
        if glow { one("shiny", &shiny, f) }
    }
    private static func one(_ line: String, _ to: inout [String: Entry], _ f: Fish) {
        if let e = to[f.Name] { e.Count += 1 } else {
            let d = DateFormatter()
            d.locale = Locale(identifier: "en_US_POSIX"); d.dateFormat = "yyyy-MM-dd"
            to[f.Name] = Entry(1, d.string(from: Date()))
        }
        let list = to.keys.sorted().map { "\($0):\(to[$0]!.Count):\(to[$0]!.day)" }
        Settings.Set(line, list.joined(separator: ","))
    }
}

/// 登录时自动打开。
enum Startup {
    static var On: Bool {
        get { SMAppService.mainApp.status == .enabled }
        set {
            do { if newValue { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() } } catch { NSLog("开机启动没改成：\(error)") }
            Settings.Set("startup", On ? "1" : "0")
        }
    }

    /// 刚更新过：程序换了一个，系统可能不认原来的登记，重新登记一次。在系统设置里关掉的不动。
    static func Follow() {
        let v = Updates.Show(Updates.Mine), was = Settings.Get("version", v)
        Settings.Set("version", v)
        if was != v, Settings.GetInt("startup", 0) == 1, [.notRegistered, .notFound].contains(SMAppService.mainApp.status) { On = true }
    }
}

enum Mac {
    static func Language() -> String { (Locale.preferredLanguages.first ?? "").hasPrefix("zh") ? "zh" : "en" }
    static var Open: (String) -> Void = { if let u = URL(string: $0) { NSWorkspace.shared.open(u) } }   // 测试时可以换掉
    static func Two(_ n: Int) -> String { String(format: "%02d", n) }

    /// 离得最近的跨年零点：7 月以前算今年的，以后算明年的。
    static func NewYear() -> Int { Calendar(identifier: .gregorian).component(.year, from: Date().addingTimeInterval(183 * 86400)) }
    /// 离那个零点还有多少秒，过了就是负的。
    static func ToNewYear() -> Double {
        (Calendar(identifier: .gregorian).date(from: DateComponents(year: NewYear(), month: 1, day: 1)) ?? .distantFuture).timeIntervalSinceNow
    }
    /// 只留下 f 说要留的格子，别的擦掉。
    static func Keep(_ b: BitmapSource!, _ f: (Int, Int) -> Bool) {
        for j in 0..<b.PixelHeight { for i in 0..<b.PixelWidth where !f(i, j) { b.px[j * b.PixelWidth + i] = 0 } }
    }
}

// 由 tools/cs2swift.py 从 claudepet 的 src/Log.cs 生成，不要直接改。
import Foundation

// 每个版本改了什么。以前的写在这里，不联网也能看；还没装的新版本用 GitHub 上的说明
class Log: Obj {
    var V: Version = Version()
    var Day: String = ""
    var Zh: [String] = []
    var En: [String] = []
    var Joke: [String] = ["", ""]   // Joke：最下面一句小字的玩笑话，中文、英文
    var Fresh: Bool = false   // 有这个版本，但还没更新

    var Fun: String {
        return self.Joke[Words.Lang == "en" ? 1 : 0]
    }

    var Lines: [String] {
        return Words.Lang == "en" ? self.En : self.Zh
    }
    // ~~~~~~ 显示成一直在跳的乱码。发布新版本时在最上面加一条，版本号和 Updates.cs 里的一致。每条一行左右，小更新一两句带过
    static let all: [Log] = [with(Log()) { o in o.V = Version(1, 7, 1); o.Day = "2026.12.31"; o.Zh = ["修复跨年夜的惊喜可能迟到。"]; o.En = ["Fixed the New Year's Eve surprise sometimes being late."]; o.Joke = ["为了赶上零点，它放弃了优雅。", "To make it by midnight, it gave up on grace."] }, with(Log()) { o in o.V = Version(1, 7, 0); o.Day = "2026.12.30"; o.Zh = ["新增放烟花。", "跨年夜有惊喜。"]; o.En = ["New: fireworks.", "A surprise on New Year's Eve."]; o.Joke = ["烟花已通过安全测试，虽然会有一半的概率点不着。", "Fireworks passed safety testing, though half fail to light."] }, with(Log()) { o in o.V = Version(1, 6, 2); o.Day = "2026.12.27"; o.Zh = ["屏幕全屏时，宠物会换到别的屏幕。", "修复雪人等会盖在全屏画面上。"]; o.En = ["Moves to another screen when one goes full screen.", "Fixed the snowman showing over full-screen programs."]; o.Joke = ["只有一块屏幕的话，它只能假装不在。", "With only one screen, it can only pretend to be out."] }, with(Log()) { o in o.V = Version(1, 6, 1); o.Day = "2026.12.27"; o.Zh = ["每个动作都可以单独启用或关闭。"]; o.En = ["Each action can be turned on or off."]; o.Joke = ["被关掉的动作已经带薪休假。", "Actions you turn off are on paid leave."] }, with(Log()) { o in o.V = Version(1, 6, 0); o.Day = "2026.12.27"; o.Zh = ["新增手绘鱼、斗鸡眼鱼和 ~~~~~~。", "钓到的东西有 1% 的机会是炫彩的。"]; o.En = ["New catches: hand-drawn fish, cross-eyed fish and ~~~~~~", "Catches have a 1% chance to be shiny."]; o.Joke = ["「~~~~~~」不是 Bug，我们查过了。", "We checked. It is not a bug: ~~~~~~"] }, with(Log()) { o in o.V = Version(1, 5, 0); o.Day = "2026.12.26"; o.Zh = ["新增烤棉花糖。", "新增看书。", "听歌时节拍更准。", "滑雪橇撞墙更流畅。"]; o.En = ["New: roasting marshmallows.", "New: reading.", "Nods more accurately to music.", "Smoother sled crashes."]; o.Joke = ["书拿反了不影响理解，反正都没看懂。", "Holding the book upside down made no difference."] }, with(Log()) { o in o.V = Version(1, 4, 5); o.Day = "2026.12.26"; o.Zh = ["优化抚摸的动作。"]; o.En = ["Improved the stroking animation."]; o.Joke = ["脖子可以休息了，虽然它没有脖子。", "Its neck can rest now. It does not have one."] }, with(Log()) { o in o.V = Version(1, 4, 4); o.Day = "2026.12.26"; o.Zh = ["修复从 Gitee 下载较慢时更新失败。"]; o.En = ["Fixed updates failing when Gitee is slow."]; o.Joke = ["上一版的路绕得有点远。", "The last detour was a little too long."] }, with(Log()) { o in o.V = Version(1, 4, 3); o.Day = "2026.12.25"; o.Zh = ["连不上 GitHub 时，改用 Gitee 更新。", "更新文件增加签名检查。"]; o.En = ["Updates use Gitee when GitHub is unreachable.", "Update files are now signed."]; o.Joke = ["本次更新绕了一点路。", "This update took a small detour."] }, with(Log()) { o in o.V = Version(1, 4, 2); o.Day = "2026.12.25"; o.Zh = ["改名为 BrickPet。", "设置新增关于页，标签页重新排序。", "修复托盘菜单有时打不开。"]; o.En = ["Renamed to BrickPet.", "Settings: added an About page and new tab order.", "Fixed the tray menu closing by itself."]; o.Joke = ["托盘菜单已接受批评教育。", "The tray menu has been spoken to."] }, with(Log()) { o in o.V = Version(1, 4, 1); o.Day = "2026.12.25"; o.Zh = ["新增更新日志。", "优化性能，修复了一些小问题。"]; o.En = ["Added a changelog.", "Better performance and minor fixes."]; o.Joke = ["另外，开发者今晚吃的是寿司。", "Also, the developer had sushi tonight."] }, with(Log()) { o in o.V = Version(1, 4, 0); o.Day = "2026.12.25"; o.Zh = ["新增图鉴，记录钓到过的鱼。", "新增 19 种鱼，共 39 种。", "写代码会思考，构建有成功也有失败。", "优化钓鱼的动作和节奏。", "界面语言默认跟随系统。"]; o.En = ["Added a fish log.", "19 more kinds of fish, 39 in total.", "Coding builds can now pass or fail.", "Improved fishing animations and timing.", "The language follows Windows by default."]; o.Joke = ["修复了可能会被修复的问题。", "Fixed problems that might get fixed."] }, with(Log()) { o in o.V = Version(1, 3, 0); o.Day = "2026.12.25"; o.Zh = ["有新版本时，宠物会收到一封信。", "新的钓鱼姿势，钓到后会举起展示。"]; o.En = ["A letter arrives when there is an update.", "New fishing poses."]; o.Joke = ["信是风送的，省了邮费。", "The wind delivers the letters. No postage needed."] }, with(Log()) { o in o.V = Version(1, 2, 0); o.Day = "2026.12.25"; o.Zh = ["新增钓鱼，共 20 种鱼。"]; o.En = ["Added fishing, with 20 kinds of fish."]; o.Joke = ["没有鱼参与本次测试。", "No fish took part in testing."] }, with(Log()) { o in o.V = Version(1, 1, 0); o.Day = "2026.12.25"; o.Zh = ["新增检查更新和一键更新。", "新增开机启动。", "英文和数字换用新的像素字体。", "修复多显示器的一些问题。"]; o.En = ["Added update check and one-click update.", "Added an option to start with Windows.", "New pixel font for English text and numbers.", "Fixed some problems with multiple monitors."]; o.Joke = ["从这一版开始可以自动更新，除了更新到这一版。", "You can now update to any version except this one."] }, with(Log()) { o in o.V = Version(1, 0, 0); o.Day = "2026.12.24"; o.Zh = ["第一个版本。"]; o.En = ["First release."]; o.Joke = ["没有修复任何问题，因为之前没有问题。", "No bugs fixed, because there were none before."] }]

    // 从新到旧。比现在新的只有 GitHub 上那一个
    static func Pages() -> [Log] {
        var list: [Log] = [Log]()
        if Updates.Next != nil && Updates.Next > Updates.Mine {
            var l: Log! = Log.Read(Updates.Said)
            if l != nil {
                l.V = Updates.Next
                l.Fresh = true
                list.Add(l)
            }
        }
        for l in Log.all {
            if l.V <= Updates.Mine {
                list.Add(l)
            }
        }
        return list
    }

    // 发布说明的写法：先英文，一行 ---，再中文，每条以 - 开头，玩笑话以 > 开头。缺哪种就用另一种
    static func Read(_ text: String!) -> Log! {
        var both: [[String]] = [[String](), [String]()]
        var fun: [String] = ["", ""]
        var now: Int = 0
        for line in (text ?? "").Split(chr("\n")) {
            var s: String = line.Trim()
            if s == "---" {
                now = 1
                continue
            }
            if s.StartsWith("> ") {
                fun[now] = s.Length > 62 ? s.Substring(2, 60) + "..." : s.Substring(2)
            }
            if !s.StartsWith("- ") || both[now].Count >= 12 {
                continue
            }
            s = s.Substring(2).Replace("`", "").Replace("**", "").Trim()
            if s != "" {
                both[now].Add(s.Length > 240 ? s.Substring(0, 240) + "..." : s)
            }
        }
        if both[0].Count + both[1].Count == 0 {
            return nil
        }
        return with(Log()) { o in o.En = both[both[0].Count > 0 ? 0 : 1].ToArray(); o.Zh = both[both[1].Count > 0 ? 1 : 0].ToArray(); o.Joke = [fun[1] != "" ? fun[1] : fun[0], fun[0] != "" ? fun[0] : fun[1]] }
    }
}

// 更新日志窗口：一页一个版本
class PixelLog: PixelPage {
    static let Line: Int = 15
    static let Gap: Int = 4
    static let Head: Int = 52
    static let Most: Int = 20   // 太长的只显示前 20 行
    var pages: [Log] = []
    var page: Int = 0

    // 这一页有没有乱码在跳
    var Moving: Bool {
        for t in self.pages[self.page].Lines {
            if t.IndexOf("~~~~~~") >= 0 {
                return true
            }
        }
        return self.pages[self.page].Fun.IndexOf("~~~~~~") >= 0
    }

    init(_ dpi: Double) {
        super.init("更新日志", dpi)
        self.Wide = 300
        self.Refresh()
    }

    // 高度按最长的一页定，翻页时窗口不跳
    func Refresh() {
        self.pages = Log.Pages()
        self.page = min(self.page, self.pages.Count - 1)
        self.High = 90
        do {
            var g: Pix! = Pix(1, 1)
            for l in self.pages {
                self.High = max(self.High, self.Draw(g, l, false) + 24)
            }
        }
    }

    func Again() {   // 查到新版本了
        self.Refresh()
        self.Redraw()
    }

    override func Relabel() {
        self.Refresh()
        super.Relabel()
    }

    override func Paint(_ g: Pix!) {
        self.Frame(g)
        var l: Log! = self.pages[self.page]
        var v: String = Updates.Show(l.V)
        g.Block(Pix.Ink, 8, 25, 58, 19)
        g.Fill(Pix.Clay, 9, 26, 56, 17)
        g.Center(v, Pix.White, Rectangle(8, 25, 58, 19))
        g.Text(l.Fresh ? Words.T("新版本") : l.Day, l.Fresh ? Pix.Dark : Pix.Faint, 74, 28)
        var at: String = str(self.page + 1) + "/" + str(self.pages.Count)
        g.Text(at, Pix.Faint, self.Wide - 60 - g.Wide(at), 28)
        self.Button(g, "<", self.Wide - 54, 25, 21, 19, self.page > 0, { () -> Void in self.page -= 1 })
        self.Button(g, ">", self.Wide - 29, 25, 21, 19, self.page < self.pages.Count - 1, { () -> Void in self.page += 1 })
        self.Draw(g, l, true)
        if l.Fun == "" {
            return
        }
        g.Fill(Pix.Edge, 8, self.High - 21, self.Wide - 16, 1)
        self.Small(PixelBook.Mess(l.Fun, 40), Pix.Faint, 10, self.High - 15)
    }

    // 返回最下面到哪了
    func Draw(_ g: Pix!, _ l: Log!, _ ink: Bool) -> Int {
        var y: Int = PixelLog.Head
        var n: Int = 0
        for s in l.Lines {
            var lines: [String] = PixelBook.Wrap(g, PixelBook.Mess(s, 20), self.Wide - 32)
            if n + lines.Count > PixelLog.Most {
                break
            }
            n += lines.Count
            if ink {
                g.Fill(Pix.Clay, 10, y + 5, 3, 3)
            }
            for t in lines {
                if ink {
                    g.Text(t, Pix.Ink, 19, y)
                }
                y += PixelLog.Line
            }
            y += PixelLog.Gap
        }
        return y
    }
}

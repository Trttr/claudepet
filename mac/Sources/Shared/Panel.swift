// 由 tools/cs2swift.py 从 claudepet 的 src/Panel.cs 生成，不要直接改。
import Foundation

// 用户的选择，和界面能对桌宠做的事
class Choices: Obj {
    var Size: Int = 2
    var Hat: Int = 0
    var Remind: Bool = true
    var Tune: Bool = true
    var Calm: Bool = false
    var Startup: Bool = false
    var Updates: Bool = true
    var Phones: Color = Color.FromRgb(0xF0, 0xDF, 0xC2)
    var From: Int = 23 * 60
    var To: Int = 5 * 60   // 早睡提醒的时间段，从零点起多少分钟，可以跨过半夜
    var TwoScreens: Bool = false
    var Off: String = ","   // 哪些动作不让它自己做，写法见 Pet.Off
    var Can: ((String) -> Bool)! = { (s: String) -> Bool in true }
    var Do: ((String) -> Void)! = { (s: String) -> Void in

    }
    var Changed: ((String) -> Void)! = { (s: String) -> Void in

    }

    func Late(_ now: DateTime) -> Bool {
        var m: Int = now.Hour * 60 + now.Minute
        return self.Remind && (self.From < self.To ? m >= self.From && m < self.To : m >= self.From || m < self.To)
    }

    static func Minutes(_ name: String, _ otherwise: Int) -> Int {
        var m: Int = Settings.GetInt(name, otherwise)
        return m >= 0 && m < 1440 ? m : otherwise
    }

    func Load() {
        self.Size = max(1, min(4, Settings.GetInt("size", self.Size)))
        self.Hat = max(-1, min(2, Settings.GetInt("hat", self.Hat)))
        self.Remind = Settings.GetInt("remind", 1) != 0
        self.Tune = Settings.GetInt("tune", 1) != 0
        self.Calm = Settings.GetInt("calm", 0) != 0
        self.Updates = Settings.GetInt("update", 1) != 0
        self.From = Choices.Minutes("from", self.From)
        self.To = Choices.Minutes("to", self.To)
        if self.From == self.To {
            self.From = 23 * 60
            self.To = 5 * 60
        }
        self.Phones = Settings.GetColor("phones", self.Phones)
        self.Off = Settings.Get("off", ",")
        if self.Off == "" {
            self.Off = ","
        }
        var lang: String = Settings.Get("lang", Words.Lang)
        Words.Lang = lang == "en" ? "en" : "zh"
    }

    // 听歌和拔时间就是「跟听音乐」和「早睡提醒」，两边是同一个开关
    func Ok(_ what: String) -> Bool {
        return what == "listen" ? self.Tune : what == "clock" ? self.Remind : self.Off.IndexOf("," + what + ",") < 0
    }

    // 开关一个动作，返回改了哪一项设置
    func Flip(_ what: String) -> String {
        if what == "listen" {
            self.Tune = !self.Tune
            return "tune"
        }
        if what == "clock" {
            self.Remind = !self.Remind
            return "remind"
        }
        self.Off = self.Ok(what) ? self.Off + what + "," : self.Off.Replace("," + what + ",", ",")
        return "off"
    }

    func Save(_ name: String) {
        switch name {
        case "size":
            Settings.Set(name, str(self.Size))
        case "hat":
            Settings.Set(name, str(self.Hat))
        case "remind":
            Settings.Set(name, self.Remind ? "1" : "0")
        case "from":
            Settings.Set(name, str(self.From))
        case "to":
            Settings.Set(name, str(self.To))
        case "tune":
            Settings.Set(name, self.Tune ? "1" : "0")
        case "calm":
            Settings.Set(name, self.Calm ? "1" : "0")
        case "update":
            Settings.Set(name, self.Updates ? "1" : "0")
        case "phones":
            Settings.Set(name, self.Phones)
        case "lang":
            Settings.Set(name, Words.Lang)
        case "off":
            Settings.Set(name, self.Off)
        default: break
        }
    }
}

// 右键菜单：设置、图鉴、语言、退出
class PixelMenu: PixelWindow {
    static let Gear: [String] = ["...##....", ".#.##.#..", "..####...", "###..###.", "###..###.", "..####...", ".#.##.#..", "...##...."]
    static let Pages: [String] = ["###...###", "#..#.#..#", "#...#...#", "#...#...#", "#...#...#", "###.#.###", "...###..."]
    static let Globe: [String] = ["..####...", ".#.##.#..", "#..##..#.", "########.", "#..##..#.", "########.", ".#.##.#..", "..####..."]
    static let Door: [String] = ["######...", "#....#...", "#....#.#.", "#......##", "#....#.#.", "#....#...", "######..."]
    static let Right: [String] = ["#...", "##..", "###.", "##..", "#..."]
    static let Below: [String] = ["#####", ".###.", "..#.."]
    static let Tick: [String] = ["......#", ".....##", "#...##.", "##.##..", ".###...", "..#...."]
    var settings: (() -> Void)!
    var book: (() -> Void)!
    var quit: (() -> Void)!
    var relabel: (() -> Void)!
    var at: Point = Point()
    var open: Bool = false
    var closing: Bool = false
    var ready: Bool = false

    init(_ dpi: Double, _ at: Point, _ settings: (() -> Void)!, _ book: (() -> Void)!, _ relabel: (() -> Void)!, _ quit: (() -> Void)!) {
        super.init(Words.App + " menu", dpi)
        self.at = at
        self.settings = settings
        self.book = book
        self.relabel = relabel
        self.quit = quit
        self.Topmost = true
        self.Wide = 130
        self.High = 86
    }

    var Unfolded: Bool {
        get { fatalError() }
        set(value) {
            self.open = value
            self.High = self.open ? 122 : 86
        }
    }

    override func Paint(_ g: Pix!) {
        g.Block(Pix.Ink, 0, 0, self.Wide, self.High)
        g.Fill(Pix.Paper, 1, 1, self.Wide - 2, self.High - 2)
        var y: Int = 3
        self.Row(g, PixelMenu.Gear, Words.T("设置"), &y, { () -> Void in
            self.Shut()
            self.settings()
        })
        if Updates.Now == Is.Found {
            g.Block(Pix.Clay, self.Wide - 13, y - 13, 5, 5)   // 有新版本
        }
        self.Row(g, PixelMenu.Pages, Words.T("图鉴"), &y, { () -> Void in
            self.Shut()
            self.book()
        })
        self.Row(g, PixelMenu.Globe, "语言 Language", &y, { () -> Void in
            self.Unfolded = !self.open
            self.Place()
        })
        g.Map(self.open ? PixelMenu.Below : PixelMenu.Right, Pix.Faint, self.Wide - 12, y - 12)
        if self.open {
            self.Pick(g, "简体中文", "zh", &y)
            self.Pick(g, "English", "en", &y)
        }
        self.Row(g, PixelMenu.Door, Words.T("退出"), &y, { () -> Void in
            self.Shut()
            self.quit()
        })
    }

    func Row(_ g: Pix!, _ icon: [String], _ text: String, _ y: inout Int, _ click: (() -> Void)!) {
        var r: Rectangle = Rectangle(3, y, self.Wide - 6, 20)
        var over: Bool = self.Over(r)
        if over {
            g.Block(Pix.Clay, r.X, r.Y, r.Width, r.Height)
        }
        g.Map(icon, over ? Pix.White : Pix.Dark, r.X + 6, r.Y + (20 - icon.Length) / 2)
        g.Text(text, over ? Pix.White : Pix.Ink, r.X + 21, r.Y + 4)
        self.Hot(r, click)
        y += 20
    }

    func Pick(_ g: Pix!, _ text: String, _ lang: String, _ y: inout Int) {
        var r: Rectangle = Rectangle(3, y, self.Wide - 6, 18)
        var over: Bool = self.Over(r)
        g.Fill(over ? Pix.Light : Pix.Card, r.X, r.Y, r.Width, r.Height)
        g.Text(text, Pix.Ink, r.X + 21, r.Y + 3)
        if Words.Lang == lang {
            g.Map(PixelMenu.Tick, Pix.Dark, r.X + 8, r.Y + 6)
        }
        self.Hot(r, { () -> Void in
            Words.Lang = lang
            self.relabel()
        })
        y += 18
    }
}

// 有标题栏的窗口：设置和图鉴
class PixelPage: PixelWindow {
    static let Face: [String] = ["############", "############", "##.######.##", "##.######.##", "############", "############", ".#.#....#.#.", ".#.#....#.#."]
    static let Cross: [String] = ["#...#", ".#.#.", "..#..", ".#.#.", "#...#"]
    var name: String = ""

    override init(_ name: String, _ dpi: Double) {
        super.init(Words.App + " " + Words.T(name), dpi)
        self.name = name
    }

    func Relabel() {
        self.Title = Words.App + " " + Words.T(self.name)
        self.Redraw()
    }

    override func Grip(_ p: Point) {
        if p.Y < 20 {
            self.DragMove()
        }
    }

    func Frame(_ g: Pix!) {
        g.Block(Pix.Ink, 0, 0, self.Wide, self.High)
        g.Fill(Pix.Paper, 1, 1, self.Wide - 2, self.High - 2)
        g.Fill(Pix.Clay, 1, 1, self.Wide - 2, 18)
        g.Fill(Pix.Light, 1, 1, self.Wide - 2, 1)
        g.Fill(Pix.Dark, 1, 17, self.Wide - 2, 2)
        g.Fill(Pix.Ink, 1, 19, self.Wide - 2, 1)
        g.Map(PixelPage.Face, Pix.White, 7, 5)
        g.Text(Words.T(self.name), Pix.White, 25, 3)
        var x: Rectangle = Rectangle(self.Wide - 18, 3, 14, 13)
        if self.Over(x) {
            g.Block(Pix.Dark, x.X, x.Y, x.Width, x.Height)
        }
        g.Map(PixelPage.Cross, Pix.White, x.X + 5, x.Y + 4)
        self.Hot(x, self.Close)
    }
}

// 设置窗口
class PixelPanel: PixelPage {
    static let Shades: [Int] = [0xF0DFC2, 0xF2B632, 0xF0607F, 0x74D0AC, 0x559CE4, 0xA98BE0, 0x4A4F63]
    static let Hats: [Int] = [0x2C66AE, 0xCF4058, 0x35997C]
    var my: Choices!
    var sprite: Sprite!
    var doll: Pet! = Pet(1)
    var hue: Double = 0
    var sat: Double = 0
    var val: Double = 0
    var dirty: String!
    var tab: Int = 0

    var Tab: Int {
        get {
            return self.tab
        }
        set(value) {
            self.tab = value
            var h: Int = self.tab == 0 ? 238 : self.tab == 3 ? 194 : self.tab == 1 ? 120 + self.Rows * 24 : 216
            self.High = h
        }
    }

    init(_ dpi: Double, _ my: Choices!, _ sprite: Sprite!) {
        super.init("设置", dpi)
        self.my = my
        self.sprite = sprite
        self.Wide = 250
        self.Tab = 0
        self.doll.SetZones([with(Zone()) { o in o.L = -500.0; o.R = 500.0; o.Top = -900.0; o.Floor = 0.0 }])
        self.doll.Update(1.0 / 60.0)
        self.FromColor(my.Phones)
    }

    override func Paint(_ g: Pix!) {
        self.Frame(g)
        var tabs: [String] = ["通用", "动作", "外观", "关于"]
        var step: Int = 237 / tabs.Count
        do {
            var i: Int = 0
            while i < tabs.Count {
                var n: Int = i
                var r: Rectangle = Rectangle(8 + i * step, 25, step - 3, 18)
                var me: Bool = self.Tab == i
                g.Block(me ? Pix.Ink : Pix.Edge, r.X, r.Y, r.Width, r.Height)
                g.Fill(me ? Pix.Clay : self.Over(r) ? Pix.White : Pix.Card, r.X + 1, r.Y + 1, r.Width - 2, r.Height - 2)
                g.Center(Words.T(tabs[i]), me ? Pix.White : Pix.Ink, r)
                if i == 0 && Updates.Now == Is.Found {
                    g.Block(me ? Pix.White : Pix.Clay, r.Right - 9, r.Y + 4, 5, 5)
                }
                self.Hot(r, { () -> Void in self.Tab = n })
                i += 1
            }
        }
        if self.Tab == 0 {
            self.General(g)
        } else if self.Tab == 1 {
            self.Actions(g)
        } else if self.Tab == 2 {
            self.Looks(g)
        } else if self.Tab == 3 {
            self.About(g)
        }
    }

    var Rows: Int {
        return (self.Tasks().Count + 2) / 3
    }

    func Tasks() -> [[String]] {
        var list: [[String]] = [["堆雪人", "snow"], ["去散步", "walk"], ["爬窗口", "climb"], ["滑雪橇", "skate"], ["跳一跳", "jump"], ["打招呼", "wave"], ["睡一会儿", "sleep"], ["看时间", "clock"], ["听歌", "listen"], ["写代码", "code"], ["钓鱼", "fish"], ["烤棉花糖", "roast"], ["看书", "read"], ["放烟花", "party"]]
        if self.my.TwoScreens {
            list.Add(["去另一屏", "cross"])
        }
        return list
    }

    func Actions(_ g: Pix!) {
        if self.picking {
            g.Text(Words.T("启用的动作"), Pix.Faint, 9, 49)
        }
        self.Button(g, Words.T(self.picking ? "完成" : "管理"), self.Wide - 60, 46, 52, 17, true, { () -> Void in self.picking = !self.picking })
        if self.picking {
            self.Pick(g, self.Tasks(), 65)
        } else {
            self.Ask(g, self.Tasks(), 65)
        }
        var y: Int = 71 + self.Rows * 24
        g.Text(Words.T("雪人"), Pix.Faint, 9, y)
        self.Grid(g, [["融化", "melt"], ["打包", "pack"], ["展开", "unpack"]], y + 15)
    }
    // 选哪些动作它可以自己做：亮的会做，灰的不会
    var picking: Bool = false

    func Pick(_ g: Pix!, _ list: [[String]], _ top: Int) {
        do {
            var i: Int = 0
            while i < list.Count {
                var what: String = list[i][1]
                var r: Rectangle = Rectangle(8 + i % 3 * 79, top + i / 3 * 24, 76, 21)
                var on: Bool = self.my.Ok(what)
                g.Block(on ? Pix.Ink : Pix.Edge, r.X, r.Y, r.Width, r.Height)
                g.Fill(on ? Pix.Clay : self.Over(r) ? Pix.White : Pix.Card, r.X + 1, r.Y + 1, r.Width - 2, r.Height - 2)
                g.Center(Words.T(list[i][0]), on ? Pix.White : Pix.Faint, r)
                self.Hot(r, { () -> Void in self.Set(self.my.Flip(what)) })
                i += 1
            }
        }
    }

    // 点一下就做。启用的底边是橙色，没启用的灰着，点了也会做
    func Ask(_ g: Pix!, _ list: [[String]], _ top: Int) {
        do {
            var i: Int = 0
            while i < list.Count {
                var what: String = list[i][1]
                var r: Rectangle = Rectangle(8 + i % 3 * 79, top + i / 3 * 24, 76, 21)
                var on: Bool = self.my.Ok(what)
                var hot: Bool = self.Over(r)
                var low: Int = self.Down(r) ? 1 : 0   // 按下去矮一格
                g.Block(on || hot ? Pix.Ink : Pix.Edge, r.X, r.Y, r.Width, r.Height)
                g.Fill(on ? Pix.Clay : Pix.Edge, r.X + 1, r.Y + 1, r.Width - 2, r.Height - 2)
                g.Fill(on || hot ? Pix.White : Pix.Card, r.X + 1, r.Y + 1 + low, r.Width - 2, r.Height - 4)
                g.Center(Words.T(list[i][0]), on || hot ? Pix.Ink : Pix.Faint, Rectangle(r.X, r.Y + low, r.Width, r.Height - 2))
                self.Hot(r, { () -> Void in self.my.Do(what) })
                i += 1
            }
        }
    }

    func Grid(_ g: Pix!, _ list: [[String]], _ top: Int) {
        do {
            var i: Int = 0
            while i < list.Count {
                var what: String = list[i][1]
                self.Button(g, Words.T(list[i][0]), 8 + i % 3 * 79, top + i / 3 * 24, 76, 21, self.my.Can(what), { () -> Void in self.my.Do(what) })
                i += 1
            }
        }
    }

    // 现在的样子
    func Portrait(_ g: Pix!) {
        g.Block(Pix.Ink, 8, 49, 84, 80)
        g.Fill(Pix.C(0x8FA3B5), 9, 50, 82, 78)
        g.Fill(Pix.C(0x7C90A3), 9, 116, 82, 12)
        self.doll.Hat = self.my.Hat
        self.doll.Phones = 1.0
        var small: BitmapSource! = BitmapSource(40, 38)
        Art.Render(small, 40.0, 66.0, { (d: DrawingContext) -> Void in Art.DrawPet(d, self.sprite, self.doll) })
        var p: [Int] = small.Px
        do {
            var i: Int = 0
            while i < p.Length {
                if p[i] != 0 {
                    g.Fill(Color.FromArgb(p[i]), 10 + i % 40 * 2, 54 + i / 40 * 2, 2, 2)
                }
                i += 1
            }
        }
    }

    func About(_ g: Pix!) {
        self.Portrait(g)
        g.Text(Words.App, Pix.Ink, 103, 53)
        var facts: [String] = ["版本", Updates.Show(Updates.Mine) + " Mac", "作者", "Trttr", "许可证", "GPL v3"]
        var wide: Int = max(g.Wide(Words.T("版本")), max(g.Wide(Words.T("作者")), g.Wide(Words.T("许可证")))) + 10
        do {
            var i: Int = 0
            while i < 3 {
                g.Text(Words.T(facts[i * 2]), Pix.Faint, 103, 75 + i * 18)
                g.Text(facts[i * 2 + 1], Pix.Ink, 103 + wide, 75 + i * 18)
                i += 1
            }
        }
        self.Button(g, Words.T("项目主页"), 8, 137, 115, 21, true, { () -> Void in PixelPanel.Visit(Updates.Web) })
        self.Button(g, Words.T("反馈问题"), 127, 137, 115, 21, true, { () -> Void in PixelPanel.Visit(Updates.Web + "/issues") })
        self.Small(Words.T("非官方作品，与 Anthropic 无关。"), Pix.Faint, 10, 166)
        self.Small(Words.T("形象基于 Clawd，归 Anthropic 所有。"), Pix.Faint, 10, 177)
    }

    static func Visit(_ page: String) {   // 没装浏览器
        Mac.Open(page)
    }

    func Looks(_ g: Pix!) {
        self.Portrait(g)
        g.Text(Words.T("大小"), Pix.Faint, 101, 50)
        var names: [String] = ["迷你", "小", "中", "大"]
        do {
            var i: Int = 0
            while i < 4 {
                var n: Int = i + 1
                var r: Rectangle = Rectangle(100 + i * 36, 65, 33, 19)
                self.Choice(g, r, self.my.Size == n, { () -> Void in
                    self.my.Size = n
                    self.Set("size")
                })
                g.Center(Words.T(names[i]), self.my.Size == n ? Pix.White : Pix.Ink, r)
                i += 1
            }
        }
        g.Text(Words.T("帽子"), Pix.Faint, 101, 92)
        do {
            var i: Int = 0
            while i < 4 {
                var n: Int = i == 3 ? -1 : i
                var r: Rectangle = Rectangle(100 + i * 36, 107, 33, 19)
                self.Choice(g, r, self.my.Hat == n, { () -> Void in
                    self.my.Hat = n
                    self.Set("hat")
                })
                if n < 0 {
                    g.Map(PixelPage.Cross, self.my.Hat == n ? Pix.White : Pix.Faint, r.X + 14, r.Y + 7)
                } else {
                    g.Fill(Pix.Ink, r.X + 8, r.Y + 4, 17, 11)
                    g.Fill(Pix.C(PixelPanel.Hats[n]), r.X + 9, r.Y + 5, 15, 9)
                }
                i += 1
            }
        }
        g.Text(Words.T("耳机颜色"), Pix.Faint, 9, 135)
        do {
            var i: Int = 0
            while i < PixelPanel.Shades.Length {
                var c: Color = Pix.C(PixelPanel.Shades[i])
                var r: Rectangle = Rectangle(82 + i * 23, 133, 20, 16)
                var me: Bool = self.my.Phones.R == c.R && self.my.Phones.G == c.G && self.my.Phones.B == c.B
                g.Block(me ? Pix.Ink : self.Over(r) ? Pix.Clay : Pix.Edge, r.X, r.Y, r.Width, r.Height)
                g.Fill(me ? Pix.White : Pix.Paper, r.X + 1, r.Y + 1, 18, 14)
                g.Fill(c, r.X + 3, r.Y + 3, 14, 10)
                self.Hot(r, { () -> Void in
                    self.my.Phones = Color.FromRgb(c.R, c.G, c.B)
                    self.FromColor(self.my.Phones)
                    self.Set("phones")
                })
                i += 1
            }
        }
        // 自定义：左边选深浅，右边选颜色
        g.Text(Words.T("自定义"), Pix.Faint, 9, 154)
        let n1: Int = 26
        let n2: Int = 6
        let k: Int = 6
        var box: Rectangle = Rectangle(82, 154, n1 * k, n2 * k)
        g.Block(Pix.Ink, box.X - 1, box.Y - 1, box.Width + 2, box.Height + 2)
        do {
            var i: Int = 0
            while i < n1 {
                do {
                    var j: Int = 0
                    while j < n2 {
                        g.Fill(PixelPanel.Hsv(self.hue, Double(i) / (Double(n1) - 1.0), 1.0 - Double(j) / (Double(n2) - 1.0) * 0.9), box.X + i * k, box.Y + j * k, k, k)
                        j += 1
                    }
                }
                i += 1
            }
        }
        PixelPanel.Mark(g, box.X + Int(round2(self.sat * (Double(n1 - 1)))) * k, box.Y + Int(round2((1.0 - self.val) / 0.9 * (Double(n2 - 1)))) * k, k, k)
        self.Hot(box, nil).Drag = { (x: Int, y: Int) -> Void in
            self.sat = Double(x / k) / (Double(n1) - 1.0)
            self.val = 1.0 - Double(y / k) / (Double(n2) - 1.0) * 0.9
            self.Mixed()
        }
        var bar: Rectangle = Rectangle(82, 196, n1 * k, 10)
        g.Block(Pix.Ink, bar.X - 1, bar.Y - 1, bar.Width + 2, bar.Height + 2)
        do {
            var i: Int = 0
            while i < n1 {
                g.Fill(PixelPanel.Hsv(Double(i) * 360.0 / Double(n1), 0.8, 1.0), bar.X + i * k, bar.Y, k, bar.Height)
                i += 1
            }
        }
        PixelPanel.Mark(g, bar.X + Int(round2(self.hue / 360.0 * Double(n1))) % n1 * k, bar.Y, k, bar.Height)
        self.Hot(bar, nil).Drag = { (x: Int, y: Int) -> Void in
            self.hue = Double(x / k) * 360.0 / Double(n1)
            if self.sat < 0.1 {
                self.sat = 0.6
            }
            if self.val < 0.2 {
                self.val = 0.9
            }
            self.Mixed()
        }
        g.Block(Pix.Ink, 9, 172, 34, 34)
        g.Fill(Color.FromArgb(self.my.Phones.R, self.my.Phones.G, self.my.Phones.B), 10, 173, 32, 32)
    }

    static func Mark(_ g: Pix!, _ x: Int, _ y: Int, _ w: Int, _ h: Int) {
        g.Fill(Pix.Ink, x - 2, y - 2, w + 4, 1)
        g.Fill(Pix.Ink, x - 2, y + h + 1, w + 4, 1)
        g.Fill(Pix.Ink, x - 2, y - 2, 1, h + 4)
        g.Fill(Pix.Ink, x + w + 1, y - 2, 1, h + 4)
        g.Fill(Pix.White, x - 1, y - 1, w + 2, 1)
        g.Fill(Pix.White, x - 1, y + h, w + 2, 1)
        g.Fill(Pix.White, x - 1, y - 1, 1, h + 2)
        g.Fill(Pix.White, x + w, y - 1, 1, h + 2)
    }

    func Choice(_ g: Pix!, _ r: Rectangle, _ me: Bool, _ click: (() -> Void)!) {
        g.Block(me ? Pix.Ink : Pix.Edge, r.X, r.Y, r.Width, r.Height)
        g.Fill(me ? Pix.Clay : self.Over(r) ? Pix.Card : Pix.White, r.X + 1, r.Y + 1, r.Width - 2, r.Height - 2)
        self.Hot(r, click)
    }

    func General(_ g: Pix!) {
        var more: Int = self.my.Remind ? 22 : 0   // 打开时多一行：从几点到几点
        self.Toggle(g, 50, "早睡提醒", self.my.Remind, { () -> Void in
            self.my.Remind = !self.my.Remind
            self.Set("remind")
        }, more)
        if self.my.Remind {
            var x: Int = self.Clock(g, 16, 72, "从", self.my.From, { (by: Int) -> Void in
                self.my.From = PixelPanel.Turn(self.my.From, by, self.my.To)
                self.Set("from")
            })
            self.Clock(g, x + 10, 72, "到", self.my.To, { (by: Int) -> Void in
                self.my.To = PixelPanel.Turn(self.my.To, by, self.my.From)
                self.Set("to")
            })
        }
        self.Toggle(g, 78 + more, "跟听音乐", self.my.Tune, { () -> Void in
            self.my.Tune = !self.my.Tune
            self.Set("tune")
        })
        self.Toggle(g, 106 + more, "不乱走", self.my.Calm, { () -> Void in
            self.my.Calm = !self.my.Calm
            self.Set("calm")
        })
        self.Toggle(g, 134 + more, "开机启动", self.my.Startup, { () -> Void in
            self.my.Startup = !self.my.Startup
            self.Set("startup")
        })
        var y: Int = 162 + more
        self.Toggle(g, y, "检查更新", self.my.Updates, { () -> Void in
            self.my.Updates = !self.my.Updates
            self.Set("update")
        }, 22)
        g.Text(Updates.Show(Updates.Mine), Pix.Faint, 16 + g.Wide(Words.T("检查更新")) + 8, y + 6)
        self.Button(g, Words.T("更新日志"), 16, y + 23, 98, 19, true, { () -> Void in self.my.Do("log") })
        var now: Is = Updates.Now
        var say: String = now == Is.Found ? Words.T("更新到") + " " + Updates.Show(Updates.Next) : Words.T(now == Is.Checking ? "检查中" : now == Is.Loading ? "下载中" : now == Is.Latest ? "已是最新" : now == Is.Failed ? "连接失败" : "立即检查")
        self.Button(g, say, self.Wide - 114, y + 23, 98, 19, now != Is.Checking && now != Is.Loading, { () -> Void in self.my.Do("update") })
        if now == Is.Found {
            g.Block(Pix.Clay, self.Wide - 23, y + 26, 5, 5)
        }
    }

    // 每点一下半小时，转一圈回来；跳过和另一头一样的时间
    static func Turn(_ now: Int, _ by: Int, _ other: Int) -> Int {
        var now: Int = now
        repeat {
            now = (now + by * 30 + 1440) % 1440
        } while now == other
        return now
    }
    static let Less: [String] = ["..#", ".##", "###", ".##", "..#"]
    static let More: [String] = ["#..", "##.", "###", "##.", "#.."]

    // 「从 < 23:00 >」，返回右边界
    func Clock(_ g: Pix!, _ x: Int, _ y: Int, _ label: String, _ minutes: Int, _ turn: ((Int) -> Void)!) -> Int {
        var x: Int = x
        var s: String = Words.T(label)
        g.Text(s, Pix.Faint, x, y + 3)
        x += g.Wide(s) + 5
        g.Block(Pix.Ink, x, y, 66, 18)
        g.Fill(Pix.Paper, x + 1, y + 1, 64, 16)
        g.Center(Mac.Two(minutes / 60) + ":" + Mac.Two(minutes % 60), Pix.Ink, Rectangle(x, y, 66, 18))
        do {
            var i: Int = 0
            while i < 2 {
                var by: Int = i * 2 - 1
                var r: Rectangle = Rectangle(x + 1 + i * 49, y + 1, 15, 16)
                g.Fill(self.Over(r) ? Pix.Clay : Pix.Card, r.X, r.Y, r.Width, r.Height)
                g.Map(i == 0 ? PixelPanel.Less : PixelPanel.More, self.Over(r) ? Pix.White : Pix.Dark, r.X + 6, r.Y + 6)
                self.Hot(r, { () -> Void in turn(by) })
                i += 1
            }
        }
        return x + 66
    }

    func Toggle(_ g: Pix!, _ y: Int, _ name: String, _ on: Bool, _ click: (() -> Void)!, _ more: Int = 0) {
        var r: Rectangle = Rectangle(8, y, self.Wide - 16, 24 + more)
        g.Block(self.Over(r) ? Pix.Clay : Pix.Edge, r.X, r.Y, r.Width, r.Height)
        g.Fill(Pix.White, r.X + 1, r.Y + 1, r.Width - 2, r.Height - 2)
        g.Text(Words.T(name), Pix.Ink, r.X + 8, r.Y + 6)
        var sx: Int = r.Right - 32
        var sy: Int = r.Y + 5
        g.Block(Pix.Ink, sx, sy, 25, 13)
        g.Fill(on ? Pix.Clay : Pix.Edge, sx + 1, sy + 1, 23, 11)
        g.Block(Pix.Ink, on ? sx + 12 : sx, sy, 13, 13)
        g.Fill(Pix.White, (on ? sx + 12 : sx) + 1, sy + 1, 11, 11)
        self.Hot(r, click)
    }

    func Set(_ name: String) {
        self.my.Changed(name)
        self.dirty = name
    }

    func Mixed() {
        var c: Color = PixelPanel.Hsv(self.hue, self.sat, self.val)
        self.my.Phones = Color.FromRgb(c.R, c.G, c.B)
        self.Set("phones")
    }

    override func Released() {   // 松手才存，拖的时候不反复写文件
        if self.dirty != nil {
            self.my.Save(self.dirty)
        }
        self.dirty = nil
    }

    func FromColor(_ t: Color) {
        var c: Color = Color.FromArgb(t.R, t.G, t.B)
        var hi: Int = max(c.R, max(c.G, c.B))
        var lo: Int = min(c.R, min(c.G, c.B))
        self.hue = c.GetHue()
        self.sat = hi == 0 ? 0.0 : 1.0 - Double(lo) / Double(hi)
        self.val = max(0.1, Double(hi) / 255.0)
    }

    static func Hsv(_ h: Double, _ s: Double, _ v: Double) -> Color {
        var f: Double = fmod(h / 60.0, 6.0)
        var i: Int = Int(f)
        f -= Double(i)
        var p: Double = v * (1.0 - s)
        var q: Double = v * (1.0 - s * f)
        var t: Double = v * (1.0 - s * (1.0 - f))
        var r: Double = i == 0 || i == 5 ? v : i == 1 ? q : i == 4 ? t : p
        var g: Double = i == 1 || i == 2 ? v : i == 0 ? t : i == 3 ? q : p
        var b: Double = i == 3 || i == 4 ? v : i == 2 ? t : i == 5 ? q : p
        return Color.FromArgb(Int(r * 255.0), Int(g * 255.0), Int(b * 255.0))
    }
}

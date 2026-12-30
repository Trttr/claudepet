// 由 tools/cs2swift.py 从 claudepet 的 src/Art.cs 生成，不要直接改。
import Foundation

// 真像素绘制：先画到低分辨率画布（2 个 svg 单位 = 1 个像素），再整数倍放大。
// 所有位置都用 Q() 对齐到像素格；每样东西只用 2~3 个平涂色阶。
enum Art {
    static let Cell: Double = 2.0
    static var Pal: [UInt16: Color] = [chr("K"): Art.B("#3A4048"), chr("k"): Art.B("#565E68"), chr("J"): Art.B("#262A31"), chr("O"): Art.B("#F2923C"), chr("o"): Art.B("#C4601A"), chr("b"): Art.B("#7A5236"), chr("G"): Art.B("#A9B5C9"), chr("E"): Art.B("#74829B"), chr("p"): Art.B("#F6F8FF"), chr("s"): Art.B("#BCCBE6"), chr("e"): Art.B("#E6F3FD"), chr("f"): Art.B("#C6E0F4"), chr("h"): Art.B("#F0607F"), chr("z"): Art.B("#559CE4"), chr("y"): Art.B("#F2B632")]
    static let Cloth: [[Color]] = [[Art.B("#A6CDF6"), Art.B("#559CE4"), Art.B("#2C66AE"), Art.B("#154082")], [Art.B("#FBBDC1"), Art.B("#F07F88"), Art.B("#CF4058"), Art.B("#932A42")], [Art.B("#B4EAD3"), Art.B("#74D0AC"), Art.B("#35997C"), Art.B("#216556")], [Art.B("#8A8790"), Art.B("#625F69"), Art.B("#45434C"), Art.B("#2B2930")]]
    static let White: Color = Art.B("#FFFFFF")
    static let FlakeBlue: Color = Art.B("#B4CDF2")
    static let Water: Color = Art.B("#9CC6F0")
    static let HatShadow: Color = Art.B("#50401028")
    // 桌宠的毛线帽：三个独立部件，各自位移
    static let HatPom: [String] = [".0001.", "000011", "000011", "000112", ".1112."]
    static let HatDome: [String] = ["....22222222....", "..112222222233..", ".11222322232233.", ".12222222222233.", ".12322232223233."]
    static let HatCuff: [String] = ["112112112112112112", "112112112112112112", "333333333333333333"]
    static let Hats: [[String]] = [["...pps....", "..122223..", ".12222223.", ".12222223.", "pppppppppp"], ["..kkKKKJ..", "..kkKKKJ..", "..kkKKKJ..", "..112223..", "kkkKKKKKJJ"], ["..GGGGEE..", "..GGGGEE..", ".GGGGGGEE.", ".GGGGGGEE.", "GGGGGGGGEE"]]
    static let EyesMap: [String] = ["K..K", "K..K"]
    static let NoseMap: [String] = ["OOOo"]
    static let ButtonsMap: [String] = ["K", ".", ".", "K"]
    // 雪人：矮墩墩的两层身子加一个方脑袋，a 最亮 d 最暗
    static let BodyMap: [String] = ["....aaaaaabbcc....", "...aaaaaaabbccc...", "...aaaaaaabbccc...", "...aaaaaabbbccc...", "...bbbbbbbcccdd...", "..aaaaaaaabbbccc..", ".aaaaaaaaabbbcccc.", ".aaaaaaaaabbbcccc.", ".aaaaaaaabbbbcccc.", ".bbbbbbbbbcccccdd.", "aaaaaaaaabbbbbcccc", "aaaaaaaabbbbbccccc", "bbbbbbbbbbccccccdd"]
    static let HeadMap: [String] = ["..aaaaabb.", ".aaaaaabbc", "aaaaaaabbc", "aaaaaaabbc", "aaaaaaabbc", "aaaaaabbcc", "aaaaabbbcc", ".bbbbbccc."]
    static let Tone: [Color] = [Art.B("#E6F3FD"), Art.B("#C6E0F4"), Art.B("#9FC4E4"), Art.B("#789FCB")]
    static let TwigMap: [String] = ["b.b....", ".bb....", "...b...", "....bb.", "......b"]
    static let ScarfMap: [String] = ["122222222223", "233333333333", ".......122..", ".......122..", ".......2.3.."]
    static let ZMaps: [[String]] = [["zzzz", "..z.", ".z..", "zzzz"], ["zzzzz", "...z.", "..z..", ".z...", "zzzzz"]]
    static let StarMap: [String] = [".y.", "yyy", ".y."]
    static let AskMap: [String] = [".yyy.", "yy.yy", "...yy", "..yy.", "..y..", ".....", "..y.."]
    static let AskEdge: Color = Art.B("#5A3A12")
    // 耳机：深色头梁，两边各一个描边的圆盘耳罩。0 高光 1 主色 2 暗 3 头梁和描边 4 头梁亮边。第二张是不戴帽子时用的
    static let PhonesMap: [String] = ["........3344443333........", "......33333333333333......", ".....333..........333.....", "....333............333....", "...3333............3333...", ".3333................3333.", "300113..............300113", "301113..............301113", "311113..............311113", "311123..............311123", "311223..............311223", ".3333................3333."]
    static let BarePhonesMap: [String] = ["........3444433333........", "......33333333333333......", ".333333333333333333333333.", "300113..............300113", "301113..............301113", "311113..............311113", "311123..............311123", "311223..............311223", ".3333................3333."]
    static var Shell: [Color] = [Art.B("#FFFFFF"), Art.B("#F0DFC2"), Art.B("#CDB491"), Art.B("#2E3242"), Art.B("#666E90")]
    static let NoteMaps: [[String]] = [["..z..", "..zz.", "..z.z", ".zz..", "zzz..", ".z..."], [".yyyyy", ".y...y", ".y...y", "yy..yy", "yy..yy"]]
    static let HeartMap: [String] = ["h.h", "hhh", ".h."]

    static func Q(_ v: Double) -> Double {
        return floor(v / Art.Cell + 0.5) * Art.Cell
    }

    static func Map(_ dc: DrawingContext!, _ m: [String], _ cx: Double, _ cy: Double, _ cloth: Int, _ flip: Bool) {
        var w: Int = m[0].Length
        var x0: Double = Art.Q(cx - Double(w) * Art.Cell / 2.0)
        var y0: Double = Art.Q(cy - Double(m.Length) * Art.Cell / 2.0)
        do {
            var r: Int = 0
            while r < m.Length {
                do {
                    var c: Int = 0
                    while c < w {
                        var ch: UInt16 = m[r][flip ? w - 1 - c : c]
                        if ch == chr(".") {
                            c += 1
                            continue
                        }
                        var b: Color = ch <= chr("3") ? Art.Cloth[cloth][Int(ch) - Int(chr("0"))] : Art.Pal[ch]!
                        dc.DrawRectangle(b, nil, Rect(x0 + Double(c) * Art.Cell, y0 + Double(r) * Art.Cell, Art.Cell, Art.Cell))
                        c += 1
                    }
                }
                r += 1
            }
        }
    }

    static func MapOf(_ it: Item, _ s: SnowScene!) -> [String] {
        switch it {
        case Item.Eyes:
            return Art.EyesMap
        case Item.Nose:
            return Art.NoseMap
        case Item.Buttons:
            return Art.ButtonsMap
        case Item.Scarf:
            return Art.ScarfMap
        case Item.Hat:
            return Art.Hats[s.HatKind]
        default:
            return Art.TwigMap
        }
    }

    // ---------- 桌宠：部件来自 pet.svg，只做整像素位移 ----------
    static func DrawPet(_ dc: DrawingContext!, _ s: Sprite!, _ p: Pet!) {
        if p.Loosed {
            Art.SpinSled(dc, Art.Q(p.SledX - p.X), Art.Q(p.SledTop - p.Y), p.SledDir, p.SledA)   // 撞飞的雪橇，在身后
        }
        if p.SledPuff >= 0.0 {
            Art.DrawSledPuff(dc, p)
        }
        if p.Stars {
            Art.Stars(dc, p, false)
        }
        if p.Wind >= 0.0 {
            Art.DrawWind(dc, p)
        }
        if p.Pool > 0.0 {
            Art.DrawPool(dc, p)
        }
        if p.Rod > 0.0 {
            Art.DrawRod(dc, p)
        }
        if p.Logs > 0.0 || p.Out >= 0.0 {
            Art.DrawFire(dc, p)
        }
        if p.Stick > 0.0 {
            Art.DrawStick(dc, p)
        }
        if p.Match > 0.0 {
            Art.DrawMatch(dc, s, p)
        }
        if p.Chair {
            Art.DrawChair(dc, p)
        }
        var hop: Double = Art.Q(p.Hop)
        if hop > 0.0 {
            dc.PushTransform(TranslateTransform(0.0, -hop))
        }
        if p.Catch != nil && p.CatchBack {
            Art.DrawCatch(dc, s, p)
        }
        if p.InBed {
            Art.DrawBed(dc, s, p)
        } else if p.Grime > 0.0 {
            Art.DrawGrimy(dc, s, p)
        } else {
            Art.DrawFigure(dc, s, p)
        }
        if p.Lap > 0.0 {
            if hop > 0.0 {
                dc.Pop()
            }
            Art.DrawKeys(dc, p)
            if hop > 0.0 {
                dc.PushTransform(TranslateTransform(0.0, -hop))
            }
            if p.Thought >= 0.0 {
                Art.DrawThought(dc, p)
            }
        }
        if p.Both > 0.0 {
            Art.DrawGrip(dc, s, p)
        }
        if p.Catch != nil && !p.CatchBack {
            Art.DrawCatch(dc, s, p)
        }
        if p.Tuck != 0 {
            Art.DrawTuck(dc, s, p)
        }
        if p.Lens > 0.0 || p.Paw {
            Art.DrawLens(dc, s, p)
        }
        if p.Book > 0.0 {
            Art.DrawBook(dc, s, p)
        }
        if p.Twig > 0.0 {
            Art.DrawTwig(dc, p)
        }
        if p.AtMouth {
            Art.DrawMallow(dc, p, round2(Double(p.BedSide) * p.TipX / Art.Cell), round2(p.TipY / Art.Cell))
        }
        if p.Broke >= 0.0 {
            Art.DrawBroken(dc, p)
        }
        if p.Bam >= 0.0 {
            Art.DrawBam(dc, p)
        }
        if p.Poof >= 0.0 {
            Art.DrawChairPuff(dc, p)
        }
        if hop > 0.0 {
            dc.Pop()
        }
        if p.Stars {
            Art.Stars(dc, p, true)
        }
        for b in p.Bits {
            if b.Ribbon {
                Art.DrawRibbon(dc, b)
            } else if b.Ember {
                Art.Dot(dc, b.Age < b.Life * 0.5 ? Art.Flame[chr("y")]! : Art.Flame[chr("o")]!, b.X, b.Y)
            } else if b.Smoke {
                Art.DrawSmoke(dc, b)
            } else if b.Bubble {
                Art.DrawBubble(dc, b)
            } else if b.Sweat {
                dc.DrawRectangle(Art.Pal[chr("z")]!, nil, Rect(Art.Q(b.X), Art.Q(b.Y), Art.Cell, Art.Cell * 2.0))
                dc.DrawRectangle(Art.Water, nil, Rect(Art.Q(b.X), Art.Q(b.Y) - Art.Cell, Art.Cell, Art.Cell))
            } else if b.Note {
                Art.Map(dc, Art.NoteMaps[b.Kind], b.X + sin(b.Age * 5.0) * 3.0, b.Y, 0, false)
            } else if b.Dust {
                dc.DrawRectangle(b.White ? Art.White : Art.FlakeBlue, nil, Rect(Art.Q(b.X), Art.Q(b.Y), Art.Cell, Art.Cell))
            } else {
                Art.Map(dc, !b.Z ? Art.HeartMap : Art.ZMaps[b.Age < 2.0 ? 0 : 1], b.X, b.Y, 0, false)
            }
        }
        if p.Phones > 0.0 && p.Phones < 1.0 {
            Art.DrawPutOn(dc, p)
        }
        if p.Puzzled {
            Art.DrawAsk(dc, p.Grabbed - 2.0, -74.0)
        }
        if p.Shiver >= 0.0 {
            Art.DrawShiver(dc, p)
        }
        if p.Wonder >= 0.0 {
            Art.DrawWonder(dc, p)
        }
        if p.Baffled >= 0.0 {
            Art.DrawAsk(dc, p.Baffled, p.Hat >= 0 ? -76.0 : -52.0)
        }
        if p.Smack >= 0.0 && p.Smack < 0.15 {
            Art.DrawSmack(dc, p.Smack)
        }
    }

    // 换耳罩颜色：亮面和暗面由主色推出来
    static func PaintPhones(_ c: Color) {
        Art.Shell[0] = Art.Mix(c, Colors.White, 0.7)
        Art.Shell[1] = Art.Mix(c, c, 0.0)
        Art.Shell[2] = Art.Mix(c, Color.FromRgb(40, 24, 48), 0.28)
    }

    // brim 是帽檐下沿（不戴帽子时是头顶往下 4）。耳罩挂在眼睛两边
    static func DrawPhones(_ dc: DrawingContext!, _ p: Pet!, _ cx: Double, _ brim: Double) {
        var m: [String] = p.Hat >= 0 ? Art.PhonesMap : Art.BarePhonesMap
        var x0: Double = Art.Q(cx) - 13.0 * Art.Cell
        var y0: Double = Art.Q(brim) - (p.Hat >= 0 ? 9.0 : 5.0) * Art.Cell
        do {
            var r: Int = 0
            while r < m.Length {
                do {
                    var c: Int = 0
                    while c < 26 {
                        if m[r][c] != chr(".") {
                            dc.DrawRectangle(Art.Shell[Int(m[r][c]) - Int(chr("0"))], nil, Rect(x0 + Double(c) * Art.Cell, y0 + Double(r) * Art.Cell, Art.Cell, Art.Cell))
                        }
                        c += 1
                    }
                }
                r += 1
            }
        }
    }

    // 从手边举到头顶，再往下扣到头上
    static func DrawPutOn(_ dc: DrawingContext!, _ p: Pet!) {
        var a: Double = min(1.0, p.Phones * 2.0)
        var b: Double = max(0.0, p.Phones * 2.0 - 1.0)
        var head: Double = -28.0
        var x: Double = Art.Q(Double(p.PhonesSide * 28) * (1.0 - a))
        var y: Double = Art.Q((-22.0) * (1.0 - a) + (head - 22.0) * a + 22.0 * b * b)
        Art.DrawPhones(dc, p, x, y)
    }
    // ---------- 写代码 ----------
    static let Ink: [Color] = [Art.B("#1D2330"), Art.B("#6FB7F0"), Art.B("#F2A65A"), Art.B("#8FD694"), Art.B("#D9DEE8"), Art.B("#C08BE8"), Art.B("#D23B45"), Art.B("#FFF3EC"), Art.B("#D97757"), Art.B("#4A5468"), Art.B("#3F9A62")]   // 0 底色 1~5 代码 6 失败的红 7 字 8 提示符 9 边框 10 成功的绿
    static let CodeLines: [[Int]] = [[0, 4, 5, 6, 1, 3, 4], [2, 3, 5, 5, 4, 4, 2], [2, 6, 1, 8, 3], [4, 5, 4, 3, 2], [4, 3, 5, 7, 1, 2, 4], [2, 9, 4], [2, 5, 5, 4, 2], [0, 3, 4], [0, 4, 5, 8, 1], [2, 4, 1, 3, 4, 5, 3], [4, 6, 5, 3, 2], [4, 7, 4, 5, 3], [2, 3, 5]]
    static let BuildMap: [String] = ["#......#.......#.#...#", ".#.....#.........#...#", "..#....###.#.#.#.#.###", ".#.....#.#.#.#.#.#.#.#", "#......###.###.#.#.###"]
    static let BuildEnds: [Int] = [5, 11, 15, 17, 19, 22]   // 敲到第几个字母时露出多少格
    static let CrossMap: [String] = ["##...##", "###.###", ".#####.", "..###..", ".#####.", "###.###", "##...##"]
    static let TickMap: [String] = [".......##", "......###", "##...###.", "###.###..", ".#####...", "..###....", "...#....."]
    static let CloudMap: [String] = ["...###..####.....", "..#ooo##oooo#....", ".#oooooooooooo#..", ".#ooooooooooooo#.", "#ooooooooooooooo#", "#ooooooooooooooo#", "#ooooooooooooooo#", ".#oooooooooooooo#", "#ooooooooooooooo#", "#oooooooooooooo#.", ".#ooooooooooooo#.", "..###oooo##ooo#..", ".....####..###..."]
    static let BulbMap: [String] = ["..eee..", ".eyyye.", "eywyyye", "eyyyyye", ".eyyye.", "..eye..", "..ggg..", "..ggg.."]
    static let BulbInk: Color = Art.B("#FFD23A")
    static let BulbEdge: Color = Art.B("#C98A12")
    static let BulbOff: Color = Art.B("#D9DEE8")
    static let BulbOffEdge: Color = Art.B("#8A93A3")
    static let BulbCap: Color = Art.B("#6B7484")

    // 头边的思考泡泡：先冒两个小圆点，再冒出一朵云。里面三个点轮着出，想到了就换成亮起来的灯泡
    static func DrawThought(_ dc: DrawingContext!, _ p: Pet!) {
        var top: Double = p.Hat >= 0 ? -29.0 : p.Phones > 0.0 ? -23.0 : -20.0
        var d: Int = p.ThoughtSide
        var put: ((Color, Double, Double, Double, Double) -> Void)! = { (b: Color, x: Double, y: Double, wide: Double, high: Double) -> Void in Art.Box(dc, b, d > 0 ? x : -x - wide, y, wide, high) }
        put(Art.FishEdge, 12.0, top + 5.0, 2.0, 2.0)
        if p.Thought < 0.1 {
            return
        }
        put(Art.FishEdge, 15.0, top + 1.0, 3.0, 4.0)
        put(Art.FishEdge, 14.0, top + 2.0, 5.0, 2.0)
        put(Art.White, 15.0, top + 2.0, 3.0, 2.0)
        if p.Thought < 0.2 {
            return
        }
        let w: Int = 17
        let h: Int = 13
        var x0: Double = d > 0 ? 19.0 : Double(-19 - w)
        var y0: Double = top - Double(h) - (p.Idea >= 0.0 && p.Idea < 0.12 ? 1.0 : 0.0)
        do {
            var r: Int = 0
            while r < Art.CloudMap.Length {
                do {
                    var c: Int = 0
                    while c < w {
                        if Art.CloudMap[r][c] != chr(".") {
                            Art.Box(dc, Art.CloudMap[r][c] == chr("#") ? Art.FishEdge : Art.White, x0 + Double(c), y0 + Double(r), 1.0, 1.0)
                        }
                        c += 1
                    }
                }
                r += 1
            }
        }
        if p.Idea < 0.0 {
            var n: Int = (Int((p.Thought - 0.2) / 0.28) + 1) % 4
            do {
                var i: Int = 0
                while i < n {
                    Art.Box(dc, Art.FishEdge, x0 + 3.0 + Double(i * 4), y0 + 5.0, 2.0, 2.0)
                    i += 1
                }
            }
            return
        }
        var lit: Bool = p.Idea > 0.14
        do {
            var r: Int = 0
            while r < Art.BulbMap.Length {
                do {
                    var c: Int = 0
                    while c < 7 {
                        var ch: UInt16 = Art.BulbMap[r][c]
                        if ch != chr(".") {
                            Art.Box(dc, ch == chr("g") ? Art.BulbCap : ch == chr("e") ? lit ? Art.BulbEdge : Art.BulbOffEdge : ch == chr("w") ? Art.White : lit ? Art.BulbInk : Art.BulbOff, x0 + 5.0 + Double(c), y0 + 2.0 + Double(r), 1.0, 1.0)
                        }
                        c += 1
                    }
                }
                r += 1
            }
        }
        if !lit {
            return
        }
        var far: Double = Double(Int(p.Idea / 0.16) % 2)   // 泡泡外面一圈小短线，一长一短地闪
        Art.Box(dc, Art.RayInk, x0 + Double(w / 2), y0 - 3.0 - far, 1.0, 2.0)
        Art.Box(dc, Art.RayInk, x0 + 1.0 - far, y0 - 1.0 - far, 1.0, 1.0)
        Art.Box(dc, Art.RayInk, x0 - far, y0 - 2.0 - far, 1.0, 1.0)
        Art.Box(dc, Art.RayInk, x0 + Double(w) - 2.0 + far, y0 - 1.0 - far, 1.0, 1.0)
        Art.Box(dc, Art.RayInk, x0 + Double(w) - 1.0 + far, y0 - 2.0 - far, 1.0, 1.0)
        if d > 0 {
            Art.Box(dc, Art.RayInk, x0 + Double(w) + 1.0 + far, y0 + Double(h / 2), 2.0, 1.0)
        } else {
            Art.Box(dc, Art.RayInk, x0 - 3.0 - far, y0 + Double(h / 2), 2.0, 1.0)
        }
    }
    static let RibbonInk: [Color] = [Art.B("#F7B928"), Art.B("#F0607F"), Art.B("#74D0AC"), Art.B("#559CE4"), Art.B("#A98BE0")]

    // 一片彩带：边落边左右晃，一会儿横一会儿竖
    static func DrawRibbon(_ dc: DrawingContext!, _ b: Bit!) {
        var x: Double = round2((b.X + sin(b.Age * 4.0 + Double(b.Kind * 2)) * 4.0) / Art.Cell)
        var y: Double = round2(b.Y / Art.Cell)
        var turn: Int = Int(b.Age * 7.0 + Double(b.Kind)) % 4
        var ink: Color = Art.RibbonInk[b.Kind]
        if turn == 0 {
            Art.Box(dc, ink, x, y, 2.0, 1.0)
        } else if turn == 2 {
            Art.Box(dc, ink, x, y, 1.0, 2.0)
        } else {
            Art.Box(dc, ink, x, y, 1.0, 1.0)
            Art.Box(dc, ink, x + (turn == 1 ? 1.0 : -1.0), y + 1.0, 1.0, 1.0)
        }
    }

    static func Box(_ dc: DrawingContext!, _ b: Color, _ x: Double, _ y: Double, _ w: Double, _ h: Double) {
        dc.DrawRectangle(b, nil, Rect(x * Art.Cell, y * Art.Cell, w * Art.Cell, h * Art.Cell))
    }

    static func Glyphs(_ dc: DrawingContext!, _ m: [String], _ x: Double, _ y: Double, _ from: Int, _ to: Int, _ b: Color) {
        do {
            var r: Int = 0
            while r < m.Length {
                do {
                    var c: Int = from
                    while c < to {
                        if m[r][c] == chr("#") {
                            Art.Box(dc, b, x + Double(c), y + Double(r), 1.0, 1.0)
                        }
                        c += 1
                    }
                }
                r += 1
            }
        }
    }

    // 面前的小键盘。没放好的时候是一小条，在手边和面前之间沿弧线飞
    static func DrawKeys(_ dc: DrawingContext!, _ p: Pet!) {
        var k: Double = p.Lap
        var half: Double = round2(9.0 * (0.3 + 0.7 * min(1.0, k * 1.3)))
        var x: Double = round2(Double(p.BedSide * 14) * (1.0 - k))
        var y: Double = round2(-11.0 * (1.0 - k) - sin(Double.pi * k) * 3.0)
        Art.Box(dc, Art.Pal[chr("p")]!, x - half, y - 3.0, half * 2.0, 2.0)
        Art.Box(dc, Art.Pal[chr("s")]!, x - half, y - 1.0, half * 2.0, 1.0)
        do {
            var i: Double = -half + 1.0
            while i < half - 1.0 {
                Art.Box(dc, Art.Pal[chr("E")]!, x + i, y - 2.0, 1.0, 1.0)
                i += 2.0
            }
        }
        if p.LapOpen <= 0.0 {
            return
        }
        if p.Stow <= 0.0 {
            dc.PushTransform(TranslateTransform(0.0, -Art.Q(p.Hop)))
            Art.DrawTerminal(dc, p)
            dc.Pop()
            return
        }
        var size: Double = 1.0 - 0.85 * p.Stow
        var top: Double = p.Hat >= 0 ? -35.0 : p.Phones > 0.0 ? -29.0 : -26.0   // 窗口从头顶缩回手里
        Art.Render(Art.prop, 80.0, (20.0 - top) * Art.Cell, { (d: DrawingContext) -> Void in Art.DrawTerminal(d, p) })
        var mx: Double = round2(Double(p.BedSide * 14) * p.Stow) * Art.Cell
        var my: Double = round2(top + (-14.0 - top) * p.Stow * p.Stow) * Art.Cell
        dc.DrawImage(Art.Stretch(Art.prop, size, size, 40.0, 20.0), Rect(mx - 80.0, my - 40.0, 160.0, 80.0))
    }

    // 头顶的终端窗口：从一条线展开，关掉时又压成一条线
    static func DrawTerminal(_ dc: DrawingContext!, _ p: Pet!) {
        let w: Int = 34
        let h: Int = 11
        var bad: Bool = p.LapShow == 2
        var good: Bool = p.LapShow == 4
        var flip: Bool = (bad || good) && p.LapTime < 0.5 && Int(p.LapTime * 10.0) % 2 == 1
        var tall: Double = max(1.0, round2(Double(h) * p.LapOpen))
        var top: Double = p.Hat >= 0 ? -29.0 : p.Phones > 0.0 ? -23.0 : -20.0
        var shake: Double = bad && p.LapTime < 0.4 ? Double(Int(p.LapTime * 16.0) % 2 * 2 - 1) : 0.0
        dc.PushTransform(TranslateTransform((Double(-w / 2) + shake) * Art.Cell, (top - Double(h / 2) - 1.0 - floor(tall / 2.0)) * Art.Cell))
        Art.Box(dc, bad ? Art.Pal[chr("J")]! : Art.Ink[9], 0.0, 0.0, Double(w), tall)
        if tall > 2.0 {
            Art.Box(dc, Art.Ink[!bad && !good ? 0 : flip ? 7 : bad ? 6 : 10], 1.0, 1.0, Double(w - 2), tall - 2.0)
        }
        if tall >= Double(h) {
            if bad {
                Art.Glyphs(dc, Art.CrossMap, 13.0, 2.0, 0, 7, Art.Ink[flip ? 6 : 7])
            } else if good {
                Art.Glyphs(dc, Art.TickMap, 12.0, 2.0, 0, 9, Art.Ink[flip ? 10 : 7])
            } else if p.LapShow == 3 {
                Art.Box(dc, Art.Ink[4], 3.0, 3.0, Double(w - 6), 5.0)
                Art.Box(dc, Art.Ink[0], 4.0, 4.0, Double(w - 8), 3.0)
                Art.Box(dc, Art.Ink[3], 4.0, 4.0, floor((Double(w - 8)) * p.LapBar), 3.0)
            } else if p.LapShow == 1 {
                var n: Int = Int(p.LapText)
                var end: Int = Art.BuildEnds[min(5, n)]
                Art.Glyphs(dc, Art.BuildMap, 3.0, 3.0, 0, 3, Art.Ink[8])
                Art.Glyphs(dc, Art.BuildMap, 3.0, 3.0, 3, end, Art.Ink[7])
                if n < 6 {
                    Art.Box(dc, Art.Ink[4], Double(3 + end + 1), 3.0, n < 5 ? 3.0 : 2.0, 5.0)
                } else {
                    do {
                        var i: Int = 0
                        while i < Int(p.LapTime / 0.22) % 4 {
                            Art.Box(dc, Art.Ink[4], Double(26 + i * 2), 7.0, 1.0, 1.0)   // 跑着：一个点一个点冒
                            i += 1
                        }
                    }
                }
            } else {
                Art.DrawCode(dc, p)
            }
        }
        dc.Pop()
    }

    static func DrawCode(_ dc: DrawingContext!, _ p: Pet!) {
        var line: Int = 0
        var text: Double = floor(p.LapText)
        while text > Double(Art.Length(line)) {
            text -= Double(Art.Length(line) + 1)
            line += 1
        }
        var first: Int = max(0, line - 3)
        do {
            var i: Int = first
            while i <= line {
                var m: [Int] = Art.CodeLines[i % Art.CodeLines.Length]
                var y: Double = Double(2 + (i - first) * 2)
                var x: Double = Double(3 + m[0])
                var room: Double = i < line ? 99.0 : max(0.0, text)
                do {
                    var n: Int = 1
                    while n < m.Length && room > 0.0 {
                        var len: Double = min(room, Double(m[n]))
                        Art.Box(dc, Art.Ink[m[n + 1]], x, y, len, 1.0)
                        room -= Double(m[n])
                        x += len + (room > 0.0 ? 1.0 : 0.0)
                        n += 2
                    }
                }
                if i == line && fmod(p.LapTime, 0.6) < 0.4 {
                    Art.Box(dc, Art.Ink[7], x, y, 1.0, 1.0)   // 光标
                }
                i += 1
            }
        }
    }

    static func Length(_ line: Int) -> Int {
        var sum: Int = 0
        var m: [Int] = Art.CodeLines[line % Art.CodeLines.Length]
        do {
            var n: Int = 1
            while n < m.Length {
                sum += m[n]
                n += 2
            }
        }
        return sum
    }
    // ---------- 看书 ----------
    static var Study: [UInt16: Color] = [chr("k"): Art.B("#16352C"), chr("g"): Art.B("#2C6A56"), chr("l"): Art.B("#45917A"), chr("s"): Art.B("#1F4E40"), chr("n"): Art.B("#E0B04A"), chr("w"): Art.B("#5E3B24"), chr("c"): Art.B("#8C2F3C"), chr("C"): Art.B("#A8424E"), chr("q"): Art.B("#4E1922"), chr("a"): Art.B("#2B5C96"), chr("A"): Art.B("#4580BE"), chr("z"): Art.B("#17335A"), chr("y"): Art.B("#F2C14E"), chr("p"): Art.B("#FFFAF0"), chr("P"): Art.B("#D9CDB8")]

    static func Boxes(_ dc: DrawingContext!, _ c: UInt16, _ a: [Double]) {
        do {
            var i: Int = 0
            while i < a.Length {
                Art.Box(dc, Art.Study[c]!, a[i], a[i + 1], a[i + 2], a[i + 3])
                i += 4
            }
        }
    }

    // 一把扶手椅，正对着前面。左右对称，只写右半边
    static func DrawChair(_ dc: DrawingContext!, _ p: Pet!) {
        Art.Boxes(dc, chr("w"), [-13.0, -2.0, 3.0, 2.0, 10.0, -2.0, 3.0, 2.0])
        Art.Boxes(dc, chr("k"), [-10.0, -29.0, 20.0, 1.0, -12.0, -28.0, 24.0, 1.0, -13.0, -27.0, 26.0, 25.0])   // 靠背
        Art.Boxes(dc, chr("g"), [-10.0, -28.0, 20.0, 1.0, -12.0, -27.0, 24.0, 22.0])
        Art.Boxes(dc, chr("l"), [-10.0, -28.0, 20.0, 1.0, -12.0, -27.0, 2.0, 1.0, 10.0, -27.0, 2.0, 1.0])
        Art.Boxes(dc, chr("s"), [-12.0, -13.0, 24.0, 8.0])
        do {
            var i: Int = 0
            while i < 4 {
                Art.Boxes(dc, chr("n"), [-12.0, Double(-25 + i * 3), 1.0, 1.0, 11.0, Double(-25 + i * 3), 1.0, 1.0])
                i += 1
            }
        }
        var low: Double = round2(p.Dent / Art.Cell)
        var top: Double = -10.0 + low   // 坐垫：中间压下去，两边鼓起来
        Art.Boxes(dc, chr("k"), [-11.0, top - 1.0, 22.0, 9.0 - low])
        Art.Boxes(dc, chr("g"), [-10.0, top, 20.0, 5.0 - low + 1.0])
        Art.Boxes(dc, chr("l"), [-10.0, top, 20.0, 1.0])
        Art.Boxes(dc, chr("s"), [-10.0, -4.0, 20.0, 1.0])
        Art.Boxes(dc, chr("g"), [-10.0, -3.0, 20.0, 1.0])
        if low > 0.0 {
            for x in [-11, 9] {
                Art.Boxes(dc, chr("k"), [Double(x), top - 2.0, 2.0, 1.0])
                Art.Boxes(dc, chr("l"), [Double(x), top - 1.0, 2.0, 1.0])
            }
        }
        for d in [-1, 1] {
            var x: Double = d < 0 ? -17.0 : 10.0
            Art.Boxes(dc, chr("k"), [x + 1.0, -14.0, 5.0, 1.0, x, -13.0, 7.0, 11.0])
            Art.Boxes(dc, chr("g"), [x + 1.0, -13.0, 5.0, 10.0])
            Art.Boxes(dc, chr("l"), [x + 1.0, -13.0, 5.0, 1.0])
            Art.Boxes(dc, chr("s"), [x + 1.0, -9.0, 5.0, 1.0, d < 0 ? x + 5.0 : x + 1.0, -8.0, 1.0, 5.0])
            Art.Boxes(dc, chr("n"), [x + 3.0, -11.0, 1.0, 1.0, x + 3.0, -5.0, 1.0, 1.0])
        }
    }

    static func DrawChairPuff(_ dc: DrawingContext!, _ p: Pet!) {
        var n: Int = Int(p.Poof / 0.07)
        if n >= Art.PuffSize.Length {
            return
        }
        for x in [-9, 9, 0] {
            dc.PushTransform(TranslateTransform(Double(x) * Art.Cell, 0.0))
            Art.DrawPuff(dc, n, x == 0 ? -10.0 : 0.0)
            dc.Pop()
        }
    }

    // 单片眼镜：右眼外面一圈金边，链子拴在身子侧面。戴好以后镜片里的眼睛大一圈
    static func DrawLens(_ dc: DrawingContext!, _ s: Sprite!, _ p: Pet!) {
        var sink: Double = round2((p.Nod + max(0.0, p.Sink * 0.9)) / Art.Cell)
        var x: Double = 2.0 + round2(p.LensX)
        var y: Double = -16.0 + round2(p.LensY) + sink
        if p.Lens > 0.0 {
            if p.Pocket {
                dc.PushClip(RectangleGeometry(Rect(-80.0, -200.0, 160.0, 200.0 + (-8.0 + sink) * Art.Cell)))
            }
            var ax: Double = 8.0
            var ay: Double = -12.0 + sink
            var bx: Double = x + 5.0
            var by: Double = y + (p.LensY > 6.0 ? 0.0 : 5.0)
            var sag: Double = max(0.0, 6.0 - abs(by - ay))
            do {
                var i: Int = 0
                while i <= 6 {
                    var k: Double = Double(i) / 6.0
                    if i % 2 == 0 || p.LensY > 6.0 {
                        Art.Boxes(dc, chr("n"), [round2(ax + (bx - ax) * k), round2(ay + (by - ay) * k + sin(Double.pi * k) * sag), 1.0, 1.0])
                    }
                    i += 1
                }
            }
            if p.LensOn {
                Art.Box(dc, s.Body.Fills[0], x + 1.0, y + 1.0, 4.0, 4.0)
                var ex: Double = x + 1.0 + (p.Turn * 2.0 + p.LookX * 1.4 > 0.9 ? 1.0 : 0.0)
                var ey: Double = y + 1.0 + (p.LookY * 1.4 > 0.9 ? 1.0 : 0.0)
                var ink: Color = s.Eyes.Fills[0]
                if p.Happy {
                    Art.Box(dc, ink, x + 2.0, y + 2.0, 2.0, 1.0)
                    Art.Box(dc, ink, x + 1.0, y + 3.0, 1.0, 1.0)
                    Art.Box(dc, ink, x + 4.0, y + 3.0, 1.0, 1.0)
                } else if p.Eye > 0.6 {
                    Art.Box(dc, ink, ex, ey, 3.0, p.Eye > 1.27 ? 4.0 - (ey - y - 1.0) : 3.0)
                } else {
                    Art.Box(dc, ink, x + 1.0, y + 3.0, 4.0, 1.0)
                }
            }
            Art.Boxes(dc, chr("y"), [x + 1.0, y, 4.0, 1.0, x + 1.0, y + 5.0, 4.0, 1.0, x, y + 1.0, 1.0, 4.0, x + 5.0, y + 1.0, 1.0, 4.0])
            if p.Glint >= 0.0 {
                var at: Int = Int(p.Glint / 0.06)
                do {
                    var r: Int = 0
                    while r < 4 {
                        do {
                            var i: Int = 0
                            while i < 2 {
                                var c: Int = at - r + i - 1
                                if c >= 0 && c < 4 {
                                    Art.Box(dc, Art.White, x + 1.0 + Double(c), y + 1.0 + Double(r), 1.0, 1.0)
                                }
                                i += 1
                            }
                        }
                        r += 1
                    }
                }
                if at > 3 && at < 8 {
                    Art.Box(dc, Art.White, x + 5.0, y - 2.0, 1.0, 3.0)
                    Art.Box(dc, Art.White, x + 4.0, y - 1.0, 3.0, 1.0)
                }
            }
            if p.Pocket {
                dc.Pop()
            }
        }
        if p.Paw {
            Art.Hand(dc, s, p.PawX, Art.Q(p.PawY) + sink * Art.Cell)
        }
    }
    // 摊开的书，封面朝外，两只手托着两边。翻页时一张纸从右边翻到左边
    static let CodeCover: [String] = ["........y.....", ".yyyy....y....", "..........y...", ".yyyy....y....", "........y.yyy."]
    static let Cover: [String] = [".........yy...", ".yyyy...y..y..", "........yyyy..", ".yyyy...y..y..", "........y..y.."]

    static func DrawBook(_ dc: DrawingContext!, _ s: Sprite!, _ p: Pet!) {
        var w: Double = round2(8.0 * min(1.0, 0.3 + 0.7 * p.Book))
        var y: Double = round2(-9.0 + (1.0 - p.Book) * 4.0 + (p.Sink * 0.9 + p.Nod) / Art.Cell)
        var high: Double = 8.0
        if p.Turning <= 0.0 {
            Art.Boxes(dc, chr("p"), [1.0 - w, y - 1.0, w * 2.0 - 2.0, 1.0])
            Art.Boxes(dc, chr("P"), [-1.0, y - 1.0, 2.0, 1.0])
            if p.PageT >= 0.0 {
                var n: Int = min(4, Int(p.PageT * 5.0))
                if n == 0 {
                    Art.Boxes(dc, chr("p"), [2.0, y - 2.0, 5.0, 1.0])
                } else if n == 1 {
                    Art.Boxes(dc, chr("p"), [1.0, y - 4.0, 3.0, 3.0])
                    Art.Boxes(dc, chr("P"), [4.0, y - 4.0, 1.0, 3.0])
                } else if n == 2 {
                    Art.Boxes(dc, chr("p"), [-1.0, y - 5.0, 2.0, 4.0])
                    Art.Boxes(dc, chr("P"), [1.0, y - 5.0, 1.0, 4.0])
                } else if n == 3 {
                    Art.Boxes(dc, chr("p"), [-4.0, y - 4.0, 3.0, 3.0])
                    Art.Boxes(dc, chr("P"), [-5.0, y - 4.0, 1.0, 3.0])
                } else {
                    Art.Boxes(dc, chr("p"), [-7.0, y - 2.0, 5.0, 1.0])
                }
            }
        }
        if p.Turning > 0.0 {
            var k: Double = abs(cos(Double.pi * p.Turning))
            high = max(1.0, round2(8.0 * k))
            y += round2((8.0 - high) / 2.0)
        }
        Art.Boxes(dc, p.Coding ? chr("z") : chr("q"), [-w, y, w * 2.0, high])
        if high > 1.0 {
            Art.Boxes(dc, p.Coding ? chr("a") : chr("c"), [1.0 - w, y, w * 2.0 - 2.0, high - 1.0])
        }
        Art.Boxes(dc, p.Coding ? chr("A") : chr("C"), [1.0 - w, y, w * 2.0 - 2.0, 1.0])
        Art.Boxes(dc, p.Coding ? chr("z") : chr("q"), [-1.0, y, 2.0, high])
        if w > 6.0 && high > 6.0 {
            do {
                var r: Int = 0
                while r < 5 {
                    do {
                        var i: Int = 0
                        while i < 14 {
                            if (p.Coding ? Art.CodeCover : Art.Cover)[r][i] == chr("y") {
                                Art.Boxes(dc, chr("y"), [p.BookBack ? Double(6 - i) : Double(i - 7), p.BookBack ? y + 5.0 - Double(r) : y + 1.0 + Double(r), 1.0, 1.0])
                            }
                            i += 1
                        }
                    }
                    r += 1
                }
            }
        }
        Art.Hand(dc, s, -w * Art.Cell - 4.0, y * Art.Cell + 6.0)
        Art.Hand(dc, s, w * Art.Cell - 4.0, y * Art.Cell + 6.0)
    }
    // 气泡里的东西，每种宽 11 格
    static var Ideas: [UInt16: Color] = [chr("k"): Art.B("#2A2F3D"), chr("b"): Art.B("#3F86C2"), chr("B"): Art.B("#8CC4EC"), chr("r"): Art.B("#E0523F"), chr("g"): Art.B("#3F9A62"), chr("G"): Art.B("#8FD694"), chr("y"): Art.B("#F2B632"), chr("Y"): Art.B("#FFE08A"), chr("p"): Art.B("#8E6BD1"), chr("o"): Art.B("#F08A3C"), chr("e"): Art.B("#8A93A3")]
    static let IdeaMaps: [[String]] = [[".kk.....kk.", "kkk....kkk.", ".kk..r..kk.", ".kk.rrr.kk.", ".kk..r..kk.", ".kk.....kk.", "kkkk...kkkk"], [".......ggg.", "......ggggg", "gggg..gg.gg", "gggg.....gg", "........gg.", "gggg...gg..", "gggg..gg...", "......ggggg", "......ggggg"], ["....ooo....", "....ooo....", "...........", "ooooooooooo", "ooooooooooo", "...........", "....ooo....", "....ooo...."], ["bb.........", "bbb........", "bbbb.......", "bb.bb......", "bb..bb.....", "bb...bb....", "bb....bb...", "bbbbbbbbbb.", "bbbbbbbbbbb"], [".....bbbbbb", ".....bbbbbb", ".....bb....", "....bb.....", "....bb.r..r", "bb..bb..rr.", ".bbbb...rr.", "..bbb..r..r", "...b......."], ["..kkkkkkkkk", ".kkkkkkkkkk", "kk.kk..kk..", "...kk..kk..", "...kk..kk..", "...kk..kk..", "..kkk..kk.k", "..kk...kkkk", "..kk....kk."], ["pppppppppp.", "pppppppppp.", ".ppp....pp.", "...ppp.....", "....ppp....", "...ppp.....", ".ppp....pp.", "pppppppppp.", "pppppppppp."], [".rr.....rr.", ".rrr...rrr.", "..rrr.rrr..", "...rrrrr...", "....rrr....", "...rrrrr...", "..rrr.rrr..", ".rrr...rrr.", ".rr.....rr."], [".bb.....bb.", "bbbb...bb..", "bbbb..bb...", ".bb..bb....", "....bb.....", "...bb..bb..", "..bb..bbbb.", ".bb...bbbb.", "bb.....bb.."], ["..ppp.ppp..", ".pp.ppp.pp.", "pp...p...pp", "pp...p...pp", ".pp.ppp.pp.", "..ppp.ppp.."], ["......kkk..", ".....kk.kk.", ".....kk....", ".....kk....", "....kkk....", "....kk.....", "....kk.....", ".kk.kk.....", "..kkk......"], ["........rrr", "..........r", "bb...bb.rrr", ".bb.bb..r..", "..bbb...rrr", "..bbb......", ".bb.bb.....", "bb...bb...."], ["........oo.", ".......oo..", "ooooooooooo", "ooooooooooo", ".....oo....", "ooooooooooo", "ooooooooooo", "..oo.......", ".oo........"], ["...ppppp...", "..ppppppp..", ".ppp...ppp.", ".pp.....pp.", ".pp.....pp.", ".pp.....pp.", "..pp...pp..", "pppp...pppp", "pppp...pppp"], [".gg........", ".ggg.......", "...gg......", "...gg......", "....gg.....", "...gggg....", "..gg..gg...", ".gg...gg...", "gg.....ggg."], ["...bbbbb...", "..bb...bb..", ".bb.....bb.", ".bb.....bb.", ".bbbbbbbbb.", ".bb.....bb.", ".bb.....bb.", "..bb...bb..", "...bbbbb..."], ["...YYYYYYYY", "..YYYYYYYYo", ".YYYYYYYYoo", "yyyyyyyyooo", "yyyyyyyyooo", "yyyyyyyyooo", "yyyyyyyyooo", "yyyyyyyyoo.", "yyyyyyyyo.."], ["...rrr.yy..", ".rrrrr.yyy.", ".rrrrr.yyyy", "rrrrrr.....", "rrrrrrrrrr.", "rrrrrrrrrr.", ".rrrrrrrr..", ".rrrrrrrr..", "...rrrr...."], ["........ggg", "........ggg", "....yyy.ggg", "....yyy.ggg", "rrr.yyy.ggg", "rrr.yyy.ggg", "rrr.yyy.ggg", "...........", "kkkkkkkkkkk"], ["....ggg....", "....ggg....", ".ggggggggg.", ".ggggggggg.", "....ggg....", "....ggg....", "...........", ".ggggggggg.", ".ggggggggg."], ["kk.......rr", "kk.......rr", "kk......rr.", "kk.....rrr.", "kk....rrr..", "kkrrrrrr...", "kk.rrrr....", "kkkkkkkkkkk", "kkkkkkkkkkk"], ["..k.....k..", "...k...k...", "...rrrrr...", "kk.rrkrr.kk", "..rrrkrrr..", "kkrrrkrrrkk", "..rrrkrrr..", "kk.rrkrr.kk", "...rrrrr..."], ["....ggg....", ".gg.ggg.gg.", "ggg.ggg.ggg", "gg..ggg..gg", "gg..ggg..gg", "gg.......gg", "gg.......gg", "ggg.....ggg", ".ggggggggg.", "...ggggg..."], ["gggg...g...", "g..g..gg...", "g..g.ggggg.", "gggg..gg.gg", ".gg....g.gg", ".gg.....gg.", ".gg.....gg.", "gggg...gggg", "g..g...g..g", "g..g...g..g", "gggg...gggg"], ["bbbb...oooo", "b..b...o..o", "b..b...o..o", "bbbb...oooo", ".bb.....oo.", ".bb....ooo.", ".bboooooo..", "bbbbooo....", "b..b.......", "b..b.......", "bbbb......."], ["pppp.......", "p..p.......", "p..p.......", "pppp.......", ".ppp...pppp", ".pppp..p..p", ".pp.pppp..p", "pppp...pppp", "p..p.......", "p..p.......", "pppp......."], ["...ooooo...", "..ooooooo..", "..oo...oo..", "oooo...oooo", "oooo...oooo", "..oo...oo..", "..ooooooo..", "...ooooo..."], ["..bb...bb..", ".bb.....bb.", ".bb.....bb.", ".bb.....bb.", "bb.......bb", ".bb.....bb.", ".bb.....bb.", ".bb.....bb.", "..bb...bb.."], ["......oo...", "..k...oo.k.", ".kk..oo..kk", "kk...oo...k", "kk...oo...k", ".kk..oo..kk", "..k.oo...k.", "....oo....."], ["kkkkkkkkkkk", "kGkkkkkkkkk", "kGGkkkkkkkk", "kkGGkkkkkkk", "kGGkkkkkkkk", "kGkkkGGGGkk", "kkkkkkkkkkk", "kkkkkkkkkkk"], ["....bbbb...", "..bbbbbbb..", ".bbbbbbbbb.", "bbbbbbbbbbb", "bbbbbbbbbbb", "BBBBBBBBBBB", ".BBBBBBBBB."], [".bbbbbbbbb.", "bbbbbbbbbbb", ".BBBBBBBBB.", "bbbbbbbbbbb", "bbbbbbbbbbb", ".BBBBBBBBB.", "bbbbbbbbbbb", "bbbbbbbbbbb", ".bbbbbbbbb."], ["...eeeee...", "..ee...ee..", "..ee...ee..", ".yyyyyyyyy.", ".yyyykyyyy.", ".yyyykyyyy.", ".yyyyyyyyy.", ".yyyyyyyyy."], ["yyyyy......", "yyyyyyyyyyy", "yyyyyyyyyyy", "YYYYYYYYYYY", "yyyyyyyyyyy", "yyyyyyyyyyy", "yyyyyyyyyyy", "yyyyyyyyyyy"], [".kkk....kk.", "kk.kk..kkk.", "kk.kk...kk.", "kk.kk...kk.", "kk.kk...kk.", "kk.kk...kk.", ".kkk...kkkk"], ["...e..e....", "....e..e...", "...........", "rrrrrrrr...", "rrrrrrrrrr.", "rrrrrrrr.rr", "rrrrrrrr.rr", "rrrrrrrrrr.", ".rrrrrr...."]]
    static let Swirl: [String] = ["...ppppp...", ".ppppppppp.", ".pp.....ppp", "pp.......pp", "pp..ppp..pp", "pp..pppp.pp", "pp..pp..ppp", "pp..ppppppp", ".pp..pppp..", ".ppp.......", "..ppp......"]
    static let WhyMap: [String] = ["..bbbbbbb..", ".bbbbbbbbb.", ".bbb...bbb.", ".......bbb.", ".....bbbb..", "....bbb....", "....bbb....", "...........", "....bbb....", "....bbb...."]
    static let AhaMap: [String] = ["...rrrrr...", "...rrrrr...", "...rrrrr...", "....rrr....", "....rrr....", "....rrr....", "...........", "....rrr....", "....rrr...."]
    static let LampMap: [String] = ["..eeeee..", ".eyyyyye.", "eywwyyyye", "eywyyyyye", "eyyyyyyye", ".eyyyyye.", "..eyyye..", "..ggggg..", "..ggggg..", "...ggg..."]

    static func DrawBubble(_ dc: DrawingContext!, _ b: Bit!) {
        var left: Double = b.Life - b.Age
        var x: Double = round2((b.X + sin(b.Age * 2.2) * 2.0) / Art.Cell)
        var y: Double = round2(b.Y / Art.Cell)
        if left < 0.14 {
            var f: Double = left < 0.07 ? 10.0 : 9.0
            for dx in [-1, 1] {
                for dy in [-1, 1] {
                    Art.Box(dc, Art.FishEdge, x + Double(dx) * round2(f * 0.8), y + Double(dy) * round2(f * 0.7), 1.0, 1.0)
                }
            }
            Art.Box(dc, Art.FishEdge, x, y - f, 1.0, 1.0)
            Art.Box(dc, Art.FishEdge, x, y + f, 1.0, 1.0)
            Art.Box(dc, Art.FishEdge, x - f - 1.0, y, 1.0, 1.0)
            Art.Box(dc, Art.FishEdge, x + f + 1.0, y, 1.0, 1.0)
            return
        }
        var rad: Double = b.Age < 0.05 ? 2.0 : b.Age < 0.1 ? 4.4 : b.Age < 0.15 ? 7.0 : b.Age < 0.22 ? 9.3 : 8.5
        var R: Int = 10
        do {
            var j: Int = -R
            while j <= R {
                do {
                    var i: Int = -R
                    while i <= R {
                        var q: Double = sqrt(Double(i * i) * 0.82 + Double(j * j))
                        if q > rad {
                            i += 1
                            continue
                        }
                        var edge: Bool = sqrt(Double((abs(i) + 1) * (abs(i) + 1)) * 0.82 + Double(j * j)) > rad || sqrt(Double(i * i) * 0.82 + Double((abs(j) + 1) * (abs(j) + 1))) > rad
                        Art.Box(dc, edge ? Art.FishEdge : Art.White, x + Double(i), y + Double(j), 1.0, 1.0)
                        i += 1
                    }
                }
                j += 1
            }
        }
        if b.Age < 0.15 {
            return
        }
        if b.Kind == Pet.Bulb {
            var lit: Bool = b.Age > 0.55 || b.Age > 0.4 && b.Age < 0.47
            do {
                var r: Int = 0
                while r < Art.LampMap.Length {
                    do {
                        var c: Int = 0
                        while c < 9 {
                            var ch: UInt16 = Art.LampMap[r][c]
                            if ch != chr(".") {
                                Art.Box(dc, ch == chr("g") ? Art.BulbCap : ch == chr("e") ? lit ? Art.BulbEdge : Art.BulbOffEdge : ch == chr("w") ? Art.White : lit ? Art.BulbInk : Art.BulbOff, x - 4.0 + Double(c), y - 5.0 + Double(r), 1.0, 1.0)
                            }
                            c += 1
                        }
                    }
                    r += 1
                }
            }
            if !lit {
                return
            }
            var far: Double = Double(11 + Int(b.Age / 0.16) % 2)
            Art.Box(dc, Art.RayInk, x, y - far - 1.0, 1.0, 2.0)
            for d in [-1, 1] {
                Art.Box(dc, Art.RayInk, d < 0 ? x - far - 2.0 : x + far + 1.0, y, 2.0, 1.0)
                for e in [-1, 1] {
                    Art.Box(dc, Art.RayInk, x + Double(d) * (far - 2.0), y + Double(e) * (far - 3.0), 1.0, 1.0)
                    Art.Box(dc, Art.RayInk, x + Double(d) * (far - 1.0), y + Double(e) * (far - 2.0), 1.0, 1.0)
                }
            }
            return
        }
        var m: [String] = b.Kind == Pet.Muddle ? Art.Swirl : b.Kind == Pet.Ask ? Art.WhyMap : b.Kind == Pet.Aha ? Art.AhaMap : Art.IdeaMaps[b.Kind]
        var turn: Int = b.Kind == Pet.Muddle ? Int(b.Age / 0.13) % 4 : 0
        var h: Int = m.Length
        do {
            var r: Int = 0
            while r < h {
                do {
                    var c: Int = 0
                    while c < 11 {
                        if m[r][c] == chr(".") {
                            c += 1
                            continue
                        }
                        var i: Int = c - 5
                        var j: Int = r - h / 2
                        var q: Int
                        do {
                            var k: Int = 0
                            while k < turn {
                                q = i
                                i = -j
                                j = q
                                k += 1
                            }
                        }
                        Art.Box(dc, Art.Ideas[m[r][c]]!, x + Double(i), y + Double(j), 1.0, 1.0)
                        c += 1
                    }
                }
                r += 1
            }
        }
    }
    // ---------- 烤棉花糖 ----------
    static var Flame: [UInt16: Color] = [chr("r"): Art.B("#E2482D"), chr("o"): Art.B("#F8982A"), chr("y"): Art.B("#FFD84F"), chr("w"): Art.B("#FFF6CF"), chr("d"): Art.B("#4A2F20"), chr("b"): Art.B("#6E4527"), chr("B"): Art.B("#94623A"), chr("e"): Art.B("#D9A86C"), chr("E"): Art.B("#F0CB94"), chr("h"): Art.B("#F8982A")]
    static let Fires: [[String]] = [["....r....", "....rr...", "..r.orr..", "..rrooor.", ".rrooyor.", ".royyyorr", "rooyyyoor", "royywyyor", "royywwyor", ".oyywwyo."], ["...r.....", "...rr..r.", "..rror.r.", "..roorrr.", ".rrooyor.", "rroyyyor.", "rooyyyoor", "royywyyor", "royywwyor", ".oyywwyo."], [".....r...", "..r.rr...", "..r.rorr.", ".rrroor..", ".rooyorr.", ".royyyorr", "rooyyyoor", "royywyyor", "rowwyyyor", ".oywwyyo."], ["...r.....", "...rr....", ".r.roor..", ".rrooor..", ".rroyoorr", "rroyyyor.", "rooyyyoor", "royywyyor", "royywwyor", ".oyywwyo."]]
    static let MidFires: [[String]] = [["...r.", "..rr.", ".roor", "royor", "oywyo"], [".r...", ".rr..", "roor.", "royor", "oywyo"]]
    static let LowFires: [[String]] = [[".r.", "roo", "oyo"], ["..r", "oor", "oyo"]]
    static let LogsMap: [String] = ["...db.....bd...", "..dbBb...bBbd..", ".dEebBbbbBbeEd.", ".deEbBBBBBbEed.", "..ddbbbbbbbdd.."]
    static let Toast: [Color] = [Art.B("#FFFAF0"), Art.B("#FBE6BC"), Art.B("#F0BC68"), Art.B("#D08A3C"), Art.B("#4B3A36"), Art.B("#33282A")]
    static let ToastEdge: Color = Art.B("#6B4A36")
    static let CharEdge: Color = Art.B("#1E1819")
    static let Twig: Color = Art.B("#7A5232")
    static let SmokeInk: [Color] = [Art.B("#3C3A42"), Art.B("#6A6873"), Art.B("#33282A")]

    static func Sprite1(_ dc: DrawingContext!, _ m: [String], _ x: Double, _ y: Double) {
        do {
            var r: Int = 0
            while r < m.Length {
                do {
                    var c: Int = 0
                    while c < m[r].Length {
                        if m[r][c] != chr(".") {
                            Art.Box(dc, Art.Flame[m[r][c]]!, x + Double(c), y + Double(r), 1.0, 1.0)
                        }
                        c += 1
                    }
                }
                r += 1
            }
        }
    }

    static func DrawFire(_ dc: DrawingContext!, _ p: Pet!) {
        var cx: Double = round2(Double(p.BedSide) * Pet.FireX / Art.Cell)
        if p.Logs > 0.0 {
            var k: Double = p.Logs
            var x: Double = round2(Double(p.BedSide * 12) + (cx - Double(p.BedSide * 12)) * k)
            var y: Double = round2(-5.0 - sin(Double.pi * k) * 9.0 - 5.0 * (1.0 - k))
            Art.Sprite1(dc, Art.LogsMap, x - 7.0, y)
            if p.Fire > 0.0 {
                var set: [[String]] = p.Fire < 0.35 ? Art.LowFires : p.Fire < 0.75 ? Art.MidFires : Art.Fires
                var m: [String] = set[Int(p.FireT * 8.0) % set.Length]
                Art.Sprite1(dc, m, cx - Double(m[0].Length / 2), Double(-3 - m.Length))
                if p.Fire > 0.35 {
                    do {
                        var i: Int = 0
                        while i < 3 {
                            Art.Box(dc, Art.Flame[(Int(p.FireT * 5.0) + i) % 3 == 0 ? chr("y") : chr("h")]!, cx - 3.0 + Double(i * 3), -3.0, 1.0, 1.0)   // 木头上烧红的地方
                            i += 1
                        }
                    }
                }
            }
        }
        if p.Out >= 0.0 {
            var n: Int = Int(p.Out / 0.07)
            if n < Art.PuffSize.Length {
                dc.PushTransform(TranslateTransform(cx * Art.Cell, 0.0))
                Art.DrawPuff(dc, n, 0.0)
                dc.Pop()
            }
        }
    }

    static func DrawSmoke(_ dc: DrawingContext!, _ b: Bit!) {
        var k: Double = b.Age / b.Life
        var x: Double = round2((b.X + sin(b.Age * 5.0 + Double(b.Kind)) * 2.0) / Art.Cell)
        var y: Double = round2(b.Y / Art.Cell)
        var n: Int = b.Kind == 2 ? 1 : k < 0.2 ? 1 : k < 0.55 ? 3 : k < 0.8 ? 2 : 1
        if n == 3 {
            Art.Box(dc, Art.SmokeInk[b.Kind], x - 1.0, y, 3.0, 1.0)
            Art.Box(dc, Art.SmokeInk[b.Kind], x, y - 1.0, 1.0, 3.0)
            Art.Box(dc, Art.SmokeInk[b.Kind], x - 1.0, y - 1.0, 2.0, 2.0)
        } else {
            Art.Box(dc, Art.SmokeInk[b.Kind], x, y, Double(n), Double(n))
        }
    }

    static func Line(_ dc: DrawingContext!, _ b: Color, _ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double) {
        var n: Int = Int(max(abs(x1 - x0), abs(y1 - y0)) / Art.Cell) + 1
        do {
            var i: Int = 0
            while i <= n {
                Art.Dot(dc, b, x0 + (x1 - x0) * Double(i) / Double(n), y0 + (y1 - y0) * Double(i) / Double(n))
                i += 1
            }
        }
    }
    // 头顶冒出一颗心，裂开，两半往两边掉
    static let BigHeart: [String] = [".hh...hh.", "hwhh.hhhd", "hwhhhhhhd", "hhhhhhhhd", ".hhhhhhd.", "..hhhhd..", "...hhd...", "....d...."]
    static let Crack: [Int] = [4, 5, 4, 5, 4, 3, 4, 5]
    static let HeartDark: Color = Art.B("#B8385A")
    static let HeartLight: Color = Art.B("#FFC2CF")

    static func DrawBroken(_ dc: DrawingContext!, _ p: Pet!) {
        var t: Double = p.Broke
        var low: Double = p.Hat >= 0 ? -31.0 : p.Phones > 0.0 ? -24.0 : -20.0
        if t < 0.08 {
            Art.Map(dc, Art.HeartMap, 0.0, (low - 4.0) * Art.Cell, 0, false)
            return
        }
        var apart: Double = t < 0.5 ? 0.0 : t < 0.8 ? 1.0 : 1.0 + (t - 0.8) * 9.0
        var fall: Double = t < 0.8 ? 0.0 : (t - 0.8) * (t - 0.8) * 60.0
        var y0: Double = low - 8.0 - (t < 0.16 ? 1.0 : 0.0)
        var shake: Double = t > 0.4 && t < 0.8 ? Double(Int(t * 20.0) % 2) : 0.0
        if y0 + fall > -7.0 {
            return
        }
        do {
            var r: Int = 0
            while r < 8 {
                do {
                    var c: Int = 0
                    while c < 9 {
                        var ch: UInt16 = Art.BigHeart[r][c]
                        if ch == chr(".") {
                            c += 1
                            continue
                        }
                        var side: Int = c < Art.Crack[r] ? -1 : 1
                        Art.Box(dc, ch == chr("h") ? Art.Pal[chr("h")]! : ch == chr("w") ? Art.HeartLight : Art.HeartDark, round2(Double(c - 4) + (side < 0 ? -apart : apart - (t < 0.8 ? 1.0 : 0.0)) + shake), round2(y0 + Double(r) + fall), 1.0, 1.0)
                        c += 1
                    }
                }
                r += 1
            }
        }
    }

    static func DrawTwig(_ dc: DrawingContext!, _ p: Pet!) {
        var a: Double = p.TwigTurn * Double.pi / 180.0
        Art.Line(dc, Art.Twig, Double(p.BedSide) * p.TwigX, p.TwigY, Double(p.BedSide) * (p.TwigX + cos(a) * p.Twig), p.TwigY - sin(a) * p.Twig)
        if !p.AtMouth {
            Art.DrawMallow(dc, p, round2(Double(p.BedSide) * (p.TwigX + cos(a) * p.Twig) / Art.Cell), round2((p.TwigY - sin(a) * p.Twig) / Art.Cell))   // 连棉花糖一起丢
        }
    }
    static let Mallows: [[String]] = [["#w...", "#....", "#....", "#w..."], ["###w.", "##w..", "##w..", "###w."], ["#####", "#####", "#####", "#####"]]

    static func DrawMallow(_ dc: DrawingContext!, _ p: Pet!, _ cx: Double, _ cy: Double) {
        if p.Bites == 0 {
            return
        }
        var m: [String] = Art.Mallows[p.Bites - 1]
        var left: Double = cx - 2.0
        var edge: Color = p.Roast > 3.4 ? Art.CharEdge : Art.ToastEdge
        do {
            var pass: Int = 0
            while pass < 2 {
                do {
                    var r: Int = 0
                    while r < 4 {
                        do {
                            var c: Int = 0
                            while c < 5 {
                                var ch: UInt16 = m[r][p.BedSide > 0 ? 4 - c : c]   // 从靠身子那边咬掉
                                if ch == chr(".") {
                                    c += 1
                                    continue
                                }
                                if pass == 0 {
                                    Art.Box(dc, edge, left + Double(c) - 1.0, cy - 2.0 + Double(r), 3.0, 1.0)
                                    Art.Box(dc, edge, left + Double(c), cy - 3.0 + Double(r), 1.0, 3.0)
                                    c += 1
                                    continue
                                }
                                var heat: Double = p.Roast + (p.Flip ? 1.5 - Double(r) : Double(r) - 1.5) * (p.Roast < 0.3 ? 0.0 : p.Flip ? 0.15 : 0.35)
                                var t: Int = max(0, min(4, Int(floor(heat))))
                                Art.Box(dc, Art.Toast[ch == chr("w") ? 0 : c == (p.BedSide > 0 ? 4 : 0) ? t + 1 : t], left + Double(c), cy - 2.0 + Double(r), 1.0, 1.0)
                                c += 1
                            }
                        }
                        r += 1
                    }
                }
                pass += 1
            }
        }
    }

    // 树枝和上面的棉花糖。朝火那面先变色，翻过来再烤另一面
    static func DrawStick(_ dc: DrawingContext!, _ p: Pet!) {
        var s: Int = p.BedSide
        var cx: Double = round2(Double(s) * p.TipX / Art.Cell)
        var cy: Double = round2(p.TipY / Art.Cell)
        Art.Line(dc, Art.Twig, Double(s * 20), Art.Hold(p), Double(s) * (p.TipX + 8.0), p.TipY - 2.0)
        Art.DrawMallow(dc, p, cx, cy)
        if p.Ablaze {
            var m: [String] = Art.MidFires[Int(p.FireT * 9.0) % 2]
            Art.Sprite1(dc, m, cx - 2.0, cy - 2.0 - Double(m.Length))
            Art.Box(dc, Art.Flame[chr("o")]!, cx - 3.0, cy - 3.0, 1.0, 2.0)
            Art.Box(dc, Art.Flame[chr("o")]!, cx + 3.0, cy - 2.0, 1.0, 2.0)
        }
    }
    // ---------- 钓鱼 ----------
    static let Pond: [Color] = [Art.B("#CFE8FA"), Art.B("#5FA8DC"), Art.B("#3F86C2"), Art.B("#8CC4EC")]   // 边上的亮线、水、深水、水纹
    static let Cane: Color = Art.B("#8A5A34")
    static let CaneTip: Color = Art.B("#C08A55")
    static let Cork: Color = Art.B("#5E4029")
    static let Thread: Color = Art.B("#F1F5FB")
    static let Thread2: Color = Art.B("#4E596C")
    static let FishEdge: Color = Art.B("#2A2F3D")

    // 一小片水面，从中间往两边展开
    static func DrawPool(_ dc: DrawingContext!, _ p: Pet!) {
        var cx: Double = round2(Double(p.BedSide) * Pet.PoolX / Art.Cell)
        var half: Double = round2(13.0 * p.Pool)
        if half < 1.0 {
            return
        }
        if p.Glitch {
            Art.Missing(dc, cx - half - 1.0, -1.0, Int(half) * 2 + 2, 4, 2)
            return
        }
        Art.Box(dc, Art.Pond[0], cx - half, -1.0, half * 2.0, 1.0)
        Art.Box(dc, Art.Pond[1], cx - half - 1.0, 0.0, half * 2.0 + 2.0, 2.0)
        if half > 3.0 {
            Art.Box(dc, Art.Pond[2], cx - half + 1.0, 2.0, half * 2.0 - 2.0, 1.0)
            Art.Box(dc, Art.Pond[3], cx - half + 3.0, 1.0, 4.0, 1.0)
            Art.Box(dc, Art.Pond[3], cx + half - 6.0, 0.0, 3.0, 1.0)
        }
        var r: Double = round2(2.0 + p.Ring * 14.0)   // 水纹往外荡
        if r < half - 1.0 {
            for d in [-1, 1] {
                Art.Box(dc, Art.White, cx + Double(d) * r - 1.0, r < 6.0 ? -1.0 : 0.0, 2.0, 1.0)
            }
        }
    }
    // 一阵风：几道线扫过去，有的末尾打个卷。{离地几格, 什么时候来, 走多远才打卷, 卷多大（0 不打卷）}
    static let Gusts: [[Double]] = [[34.0, 0.0, 62.0, 4.0], [22.0, 0.12, 200.0, 0.0], [46.0, 0.3, 200.0, 0.0], [12.0, 0.42, 96.0, 3.0], [40.0, 0.62, 104.0, 5.0], [28.0, 0.8, 200.0, 0.0], [8.0, 0.9, 200.0, 0.0]]
    static let Breeze: Color = Art.B("#A9C4DE")

    static func DrawWind(_ dc: DrawingContext!, _ p: Pet!) {
        do {
            var i: Int = 0
            while i < Art.Gusts.Count {
                var head: Double = (p.Wind - Art.Gusts[i][1]) * 210.0
                var turn: Double = Art.Gusts[i][2]
                var r: Double = Art.Gusts[i][3]
                var end: Double = r > 0.0 ? turn + r * 5.0 : 170.0
                do {
                    var k: Double = max(0.0, head - 34.0)
                    while k <= min(head, end) {
                        var a: Double = k > turn ? (k - turn) / r : 0.0
                        var x: Double = -72.0 + min(k, turn) + sin(a) * r
                        var y: Double = -Art.Gusts[i][0] - (1.0 - cos(a)) * r
                        Art.Box(dc, Art.Breeze, round2(Double(p.WindDir) * x), round2(y), 1.0, 1.0)
                        k += 0.5
                    }
                }
                i += 1
            }
        }
    }

    static func Hold(_ p: Pet!) -> Double {
        return -20.0 - Art.Q((p.BedSide < 0 ? p.ArmL : p.ArmR) * 12.0) + Art.Q(max(0.0, min(7.0, p.Sink * 0.9)))
    }

    // 鱼竿：握把粗，越往尖越细，鱼一拉就弯。线从竿尖连到浮漂或鱼嘴
    static func DrawRod(_ dc: DrawingContext!, _ p: Pet!) {
        var s: Int = p.BedSide
        var x0: Double = p.RodRest ? 34.0 : 20.0
        var y0: Double = p.RodRest ? 0.0 : Art.Hold(p)
        var len: Double = 50.0 * p.Rod
        var a: Double = (p.RodRest ? 68.0 : p.RodAngle) * Double.pi / 180.0
        var b: Double = p.RodRest ? a : (p.RodAngle - p.RodBend) * Double.pi / 180.0
        var x1: Double = x0 + cos(a) * len * 0.55
        var y1: Double = y0 - sin(a) * len * 0.55
        var x2: Double = x1 + cos(b) * len * 0.45
        var y2: Double = y1 - sin(b) * len * 0.45
        var mx: Double = x0 + cos(a) * len * 0.7
        var my: Double = y0 - sin(a) * len * 0.7
        if p.Line == 1 {
            Art.Cord(dc, Double(s) * x2, y2, p.BobX, p.BobY - (p.Sunk ? 0.0 : 4.0), p.Strain || p.Sunk ? 0.0 : 7.0)
        } else if p.Line == 2 && p.Catch != nil {
            Art.Cord(dc, Double(s) * x2, y2, p.CatchX, p.CatchY - (p.CatchTurn == 1 ? Double(p.Catch.Wide) : 0.0), 0.0)
        }
        let n: Int = 40
        do {
            var i: Int = 0
            while i <= n {
                var k: Double = Double(i) / Double(n)
                var u: Double = 1.0 - k
                var x: Double = u * u * x0 + 2.0 * u * k * mx + k * k * x2
                var y: Double = u * u * y0 + 2.0 * u * k * my + k * k * y2
                Art.Dot(dc, k < 0.2 ? Art.Cork : k < 0.62 ? Art.Cane : Art.CaneTip, Double(s) * x, y)
                if k < 0.2 {
                    Art.Dot(dc, Art.Cork, Double(s) * x, y + Art.Cell)
                }
                i += 1
            }
        }
        if p.Line == 1 && !p.Sunk {
            var fx: Double = floor(p.BobX / Art.Cell)
            var fy: Double = round2(p.BobY / Art.Cell)
            Art.Box(dc, Art.Pal[chr("h")]!, fx, fy - 2.0, 1.0, 1.0)
            Art.Box(dc, Art.SledInk[chr("R")]!, fx - 1.0, fy - 1.0, 3.0, 1.0)
            Art.Box(dc, Art.White, fx - 1.0, fy, 3.0, 1.0)
        }
    }

    // 两只手握竿：近的手在前面，竿把斜着收到胸前，另一只手横过来抓住末端。都在眼睛下面
    static func DrawGrip(_ dc: DrawingContext!, _ s: Sprite!, _ p: Pet!) {
        var side: Int = -p.BedSide   // Side() 的方向是反的
        var y: Double = Art.Hold(p)
        var to: Double = Art.Q(-10.0 + 16.0 * p.Both)
        var arm: Double = y + 6.0
        do {
            var k: Int = 0
            while k < 8 {
                Art.Side(dc, Art.Cork, side, 18.0 - Double(k) * Art.Cell, y - 2.0 + Double(k) * Art.Cell, Art.Cell * 2.0, Art.Cell)
                k += 1
            }
        }
        Art.Side(dc, s.Body.Fills[0], side, 16.0, y - 4.0, 8.0, 6.0)
        Art.Side(dc, s.Body.Fills[1], side, 16.0, y + 2.0, 8.0, 2.0)
        Art.Side(dc, s.Body.Fills[1], side, -14.0, arm - 2.0, to + 14.0, 2.0)
        Art.Side(dc, s.Body.Fills[0], side, -14.0, arm, to + 14.0, 4.0)
        Art.Side(dc, s.Body.Fills[1], side, -14.0, arm + 4.0, to + 14.0, 2.0)
        Art.Side(dc, s.Body.Fills[1], side, to, arm, Art.Cell, 4.0)   // 手的边，跟身子分开
    }
    static let Glow: Color = Art.B("#FFC93D")

    static func Dot(_ dc: DrawingContext!, _ b: Color, _ x: Double, _ y: Double) {
        Art.Box(dc, b, floor(x / Art.Cell), floor(y / Art.Cell), 1.0, 1.0)
    }

    static func Cord(_ dc: DrawingContext!, _ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double, _ sag: Double) {
        var n: Int = Int(max(abs(x1 - x0), abs(y1 - y0) + sag * 2.0) / Art.Cell) + 1
        do {
            var i: Int = 0
            while i <= n {
                var k: Double = Double(i) / Double(n)
                Art.Dot(dc, i % 4 < 2 ? Art.Thread : Art.Thread2, x0 + (x1 - x0) * k, y0 + (y1 - y0) * k + sin(Double.pi * k) * sag * (abs(x1 - x0) > 6.0 ? 1.0 : 0.0))
                i += 1
            }
        }
    }

    // 钓上来的东西：描一圈深边。抱着的时候两只手托在两头
    // 扔出去的杂物，中心在 (0, -20)。整四分之一圈在这里转，剩下的角度由窗口去转
    static func DrawLitter(_ dc: DrawingContext!, _ l: Litter!) {
        if l.F.Odd == 3 && l.Puff >= 0 {
            Art.DrawBad(dc, l)
            return
        }
        if l.Puff <= 0 {
            Art.DrawJunk(dc, l)
        }
        if l.Puff >= 0 {
            Art.DrawPuff(dc, min(l.Puff, Litter.Puffs - 1), l.Low / Art.Cell - 10.0)
        }
    }
    // 噗的一团白烟：先鼓起来盖住，再散成几小团
    static let PuffSize: [Int] = [3, 4, 3, 2, 2, 1]
    static let PuffFar: [Int] = [1, 2, 4, 5, 6, 7]
    static let SmokeShade: Color = Art.B("#D5DEE8")
    static let SmokeEdge: Color = Art.B("#A3B2C4")

    static func DrawPuff(_ dc: DrawingContext!, _ n: Int, _ ground: Double) {
        var mid: Double = ground - 5.0
        do {
            var pass: Int = 0
            while pass < 2 {
                do {
                    var i: Int = 0
                    while i < 6 {
                        var a: Double = Double(i) * Double.pi / 3.0 + 0.4
                        Art.Cloud(dc, round2(cos(a) * Double(Art.PuffFar[n])), round2(min(ground - 2.0 - Double(Art.PuffSize[n]), mid + sin(a) * Double(Art.PuffFar[n]) * 0.7 - Double(n) * 0.5)), Art.PuffSize[n] - i % 2, pass == 0)
                        i += 1
                    }
                }
                if n < 2 {
                    Art.Cloud(dc, 0.0, round2(min(ground - 2.0 - Double(Art.PuffSize[n]), mid)), Art.PuffSize[n], pass == 0)
                }
                pass += 1
            }
        }
    }

    static func Cloud(_ dc: DrawingContext!, _ x: Double, _ y: Double, _ r: Int, _ edge: Bool) {
        do {
            var j: Int = -r
            while j <= r {
                do {
                    var i: Int = -r
                    while r > 0 && i <= r {
                        if Double(i * i + j * j) > Double(r * r) + Double(r) * 0.6 {
                            i += 1
                            continue
                        }
                        if edge {
                            Art.Box(dc, Art.SmokeEdge, x + Double(i) - 1.0, y + Double(j), 3.0, 1.0)
                            Art.Box(dc, Art.SmokeEdge, x + Double(i), y + Double(j) - 1.0, 1.0, 3.0)
                        } else {
                            Art.Box(dc, Double(j) > Double(r) * 0.35 ? Art.SmokeShade : Art.White, x + Double(i), y + Double(j), 1.0, 1.0)
                        }
                        i += 1
                    }
                }
                j += 1
            }
        }
    }
    // 炫彩：一条条糖果色斜着流过去，明暗跟原来一样，黑的（眼睛、描边）不变
    static let Candy: [Color] = Art.Sweets()

    static func Sweets() -> [Color] {
        var hue: [Color] = [Color.FromRgb(242, 112, 143), Color.FromRgb(247, 149, 90), Color.FromRgb(247, 203, 87), Color.FromRgb(134, 214, 138), Color.FromRgb(79, 203, 196), Color.FromRgb(88, 166, 240), Color.FromRgb(142, 134, 240), Color.FromRgb(210, 123, 226)]
        var deep: Color = Color.FromRgb(58, 42, 120)
        var all: [Color] = [Color]()
        do {
            var i: Int = 0
            while i < 8 {
                all.Add(Art.Mix(hue[i], deep, 0.42))
                all.Add(Art.Mix(hue[i], deep, 0.2))
                all.Add(Art.Mix(hue[i], hue[i], 0.0))
                all.Add(Art.Mix(hue[i], Colors.White, 0.38))
                all.Add(Art.Mix(hue[i], Colors.White, 0.74))
                i += 1
            }
        }
        return all
    }

    // 在 Candy 里是第几个，-1 是不变
    static func Sweet(_ f: Fish!, _ ch: UInt16, _ c: Int, _ r: Int, _ t: Double) -> Int {
        var k: Color = f.Ink[ch]!
        var l: Double = (0.299 * Double(k.R) + 0.587 * Double(k.G) + 0.114 * Double(k.B)) / 255.0
        if l < 0.2 {
            return -1
        }
        var n: Int = l < 0.38 ? 0 : l < 0.55 ? 1 : l < 0.72 ? 2 : l < 0.88 ? 3 : 4
        return (Int(floor((Double(c) + Double(r) * 0.6 - t * 9.0) / 3.0)) % 8 + 8) % 8 * 5 + n
    }

    static func Skin(_ f: Fish!, _ ch: UInt16, _ c: Int, _ r: Int, _ t: Double) -> Color {
        var n: Int = t < 0.0 ? -1 : Art.Sweet(f, ch, c, r, t)
        return n < 0 ? f.Ink[ch]! : Art.Candy[n]
    }

    static func Sugar(_ n: Int) -> Color {
        return Art.Candy[n]
    }

    static func DrawJunk(_ dc: DrawingContext!, _ l: Litter!) {
        var f: Fish! = l.F
        var w: Int = f.Wide
        var h: Int = f.High
        var turns: Int = l.Step / 90
        var W: Int = turns % 2 == 0 ? w : h
        var H: Int = turns % 2 == 0 ? h : w
        do {
            var pass: Int = 0
            while pass < 2 {
                do {
                    var r: Int = 0
                    while r < h {
                        do {
                            var c: Int = 0
                            while c < w {
                                var ch: UInt16 = f.Map[r][l.Flip ? w - 1 - c : c]
                                if ch == chr(".") {
                                    c += 1
                                    continue
                                }
                                var a: Int = c
                                var b: Int = r
                                var n: Int = h
                                var t: Int
                                do {
                                    var i: Int = 0
                                    while i < turns {
                                        t = a
                                        a = n - 1 - b
                                        b = t
                                        n = n == h ? w : h
                                        i += 1
                                    }
                                }
                                var x: Double = Double(a - W / 2)
                                var y: Double = Double(b - H / 2 - 10)
                                if pass == 1 {
                                    Art.Box(dc, f.Ink[ch]!, x, y, 1.0, 1.0)
                                } else {
                                    var rim: Color = f.Ink.ContainsKey(chr("!")) ? f.Ink[chr("!")]! : Art.FishEdge
                                    Art.Box(dc, rim, x - 1.0, y, 3.0, 1.0)
                                    Art.Box(dc, rim, x, y - 1.0, 1.0, 3.0)
                                }
                                c += 1
                            }
                        }
                        r += 1
                    }
                }
                pass += 1
            }
        }
    }

    static func DrawCatch(_ dc: DrawingContext!, _ s: Sprite!, _ p: Pet!) {
        var f: Fish! = p.Catch
        if p.OddT >= 0.0 {
            Art.DrawOdd(dc, p)
            return
        }
        var rim: Color = f.Ink.ContainsKey(chr("!")) ? f.Ink[chr("!")]! : Art.FishEdge
        var w: Int = max(1, Int(round2(Double(f.Wide) * p.CatchSize * (1.0 + p.CatchFlat))))
        var h: Int = max(1, Int(round2(Double(f.High) * p.CatchSize * (1.0 - p.CatchFlat))))
        var flip: Bool = p.BedSide < 0
        var water: Bool = !p.Holding && abs(p.CatchX) > Pet.PoolX * 0.6
        var under: Double = Art.Q(p.CatchY + Double(h) - 2.0)
        var side: Double = p.Holding && under < -22.0 ? round2(p.Tilt) * Art.Cell : 0.0   // 举在头顶时跟着头一起歪
        var glint: Double = p.Shine < 0.0 ? -99.0 : (fmod(p.Shine, 1.1)) * 60.0 - 6.0   // 一道亮光斜着扫过去
        if water {
            dc.PushClip(RectangleGeometry(Rect(-200.0, -200.0, 400.0, 200.0)))   // 水面以下看不见
        }
        do {
            var pass: Int = 0
            while pass < 2 {
                do {
                    var r: Int = 0
                    while r < h {
                        do {
                            var c: Int = 0
                            while c < w {
                                var ch: UInt16 = f.Map[r * f.High / h][c * f.Wide / w]
                                if ch == chr(".") {
                                    c += 1
                                    continue
                                }
                                var a: Int = c - w / 2
                                var b: Int = r - h / 2
                                var t: Int
                                if p.Flop != 0 {
                                    b += a < -w / 6 ? p.Flop : a > w / 6 ? -p.Flop : 0   // 扑腾：一头翘一头沉
                                }
                                do {
                                    var i: Int = 0
                                    while i < p.CatchTurn {
                                        t = a
                                        a = b
                                        b = -t - 1
                                        i += 1
                                    }
                                }
                                if flip {
                                    a = -a - 1
                                }
                                var x: Double = round2((p.CatchX + side) / Art.Cell) + Double(a)
                                var y: Double = round2(p.CatchY / Art.Cell) + Double(b)
                                var band: Double = Double(c + r) - glint
                                if pass == 1 {
                                    Art.Box(dc, band >= 0.0 && band < 2.0 ? Art.White : Art.Skin(f, ch, c, r, p.Glow ? p.Breath : -1.0), x, y, 1.0, 1.0)
                                } else {
                                    Art.Box(dc, rim, x - 1.0, y, 3.0, 1.0)
                                    Art.Box(dc, rim, x, y - 1.0, 1.0, 3.0)
                                }
                                c += 1
                            }
                        }
                        r += 1
                    }
                }
                pass += 1
            }
        }
        if water {
            dc.Pop()
        }
        if !p.Holding || p.Tuck != 0 {
            return
        }
        if under < -22.0 {
            var hy: Double = max(-34.0, under - 2.0)
            Art.Hand(dc, s, side - 24.0, hy)
            Art.Hand(dc, s, side + 16.0, hy)
        } else {
            var reach: Double = Art.Q(max(Double(w), 9.0 * p.CatchSize))
            var lift: Double = Double(p.Flop) * Art.Cell
            Art.Hand(dc, s, -reach - 6.0, Art.Q(p.CatchY) - 4.0 + (flip ? -lift : lift))
            Art.Hand(dc, s, reach - 2.0, Art.Q(p.CatchY) - 4.0 - (flip ? -lift : lift))
        }
        if p.Shine >= 0.0 {
            Art.Sparkle(dc, p, w, h)
        }
        if p.Rays {
            Art.DrawRays(dc, p, side, w, h)
        }
    }
    static let NoTexture: [Color] = [Art.B("#FF00DC"), Art.B("#000000")]

    // 贴图丢了的地方：紫黑格子
    static func Missing(_ dc: DrawingContext!, _ x: Double, _ y: Double, _ w: Int, _ h: Int, _ cell: Int) {
        do {
            var r: Int = 0
            while r < h {
                do {
                    var c: Int = 0
                    while c < w {
                        Art.Box(dc, Art.NoTexture[(r / cell + c / cell) % 2], x + Double(c), y + Double(r), Double(min(cell, w - c)), Double(min(cell, h - r)))
                        c += cell
                    }
                }
                r += cell
            }
        }
    }

    // 地面上坏掉的一块：从落点往两边铺开，过一会儿一格一格恢复，边上的先好
    static func DrawBad(_ dc: DrawingContext!, _ l: Litter!) {
        var t: Double = Double(l.Puff) * 0.07
        var ground: Double = round2(l.Low / Art.Cell) - 10.0
        var wide: Double = 5.0 + 13.0 * min(1.0, t / 0.3)
        do {
            var r: Int = -4
            while r < 3 {
                do {
                    var c: Int = -9
                    while c < 9 {
                        var far: Double = abs(Double(c) + 0.5) * 2.0
                        var dice: Int = (c * 37 + r * 91 + 1000) * 53 % 97   // 每格有自己的随机数
                        if far > wide || r < 0 && Double(-r * 2) > 9.0 * (1.0 - t / 0.5) + Double((dice % 3) * 2) - far * 0.35 {
                            c += 1
                            continue   // 地面以上只有薄薄一层，方块自己塌进去
                        }
                        var heal: Double = 1.1 + 2.7 * (0.5 * Double(dice) / 97.0 + 0.5 * (1.0 - far / 18.0))
                        if t > heal {
                            c += 1
                            continue
                        }
                        var flip: Int = t > heal - 0.22 ? 1 : 0   // 恢复前闪一下
                        Art.Box(dc, Art.NoTexture[(r + c + 40 + flip) % 2], Double(c * 2), ground + Double(r * 2), 2.0, 2.0)
                        c += 1
                    }
                }
                r += 1
            }
        }
    }

    // 被鼠标拖着走的，和打着转的
    static func DrawOdd(_ dc: DrawingContext!, _ p: Pet!) {
        var f: Fish! = p.Catch
        var w: Int = f.Wide
        var h: Int = f.High
        var cx: Double = round2(p.CatchX / Art.Cell)
        var cy: Double = round2(p.CatchY / Art.Cell)
        var rim: Color = f.Ink.ContainsKey(chr("!")) ? f.Ink[chr("!")]! : Art.FishEdge
        if f.Odd == 2 {
            var a: Double = round2(p.OddA / 15.0) * 15.0 * Double.pi / 180.0
            var cos: Double = cos(a)
            var sin: Double = sin(a)
            var sx: Double = 1.0 + p.CatchFlat
            var sy: Double = 1.0 - p.CatchFlat
            var far: Int = w / 2 + 4
            var side: Int = p.BedSide < 0 ? -1 : 1
            do {
                var pass: Int = 0
                while pass < 2 {
                    do {
                        var r: Int = -far
                        while r <= far {
                            do {
                                var c: Int = -far
                                while c <= far {
                                    var u: Double = (Double(c) + 0.5) / sx
                                    var v: Double = (Double(r) + 0.5) / sy
                                    var i: Int = Int(floor(Double(side) * (cos * u + sin * v) + Double(w) / 2.0))
                                    var j: Int = Int(floor(cos * v - sin * u + Double(h) / 2.0))
                                    if i < 0 || i >= w || j < 0 || j >= h || f.Map[j][i] == chr(".") {
                                        c += 1
                                        continue
                                    }
                                    if pass == 1 {
                                        Art.Box(dc, Art.Skin(f, f.Map[j][i], i, j, p.Glow ? p.Breath : -1.0), cx + Double(c), cy + Double(r), 1.0, 1.0)
                                    } else {
                                        Art.Box(dc, rim, cx + Double(c) - 1.0, cy + Double(r), 3.0, 1.0)
                                        Art.Box(dc, rim, cx + Double(c), cy + Double(r) - 1.0, 1.0, 3.0)
                                    }
                                    c += 1
                                }
                            }
                            r += 1
                        }
                    }
                    pass += 1
                }
            }
            return
        }
        do {
            var pass: Int = 0
            while pass < 2 {
                do {
                    var r: Int = 0
                    while r < h {
                        do {
                            var c: Int = 0
                            while c < w {
                                var ch: UInt16 = f.Map[r][c]
                                if ch == chr(".") {
                                    c += 1
                                    continue
                                }
                                var x: Double = cx + (p.BedSide < 0 ? Double(-(c - w / 2) - 1) : Double(c - w / 2))
                                var y: Double = cy + Double(r) - Double(h / 2)
                                if pass == 1 {
                                    Art.Box(dc, Art.Skin(f, ch, c, r, p.Glow ? p.Breath : -1.0), x, y, 1.0, 1.0)
                                } else {
                                    Art.Box(dc, rim, x - 1.0, y, 3.0, 1.0)
                                    Art.Box(dc, rim, x, y - 1.0, 1.0, 3.0)
                                }
                                c += 1
                            }
                        }
                        r += 1
                    }
                }
                pass += 1
            }
        }
        var l: Double = cx - Double(w / 2) - 2.0
        var t: Double = cy - Double(h / 2) - 2.0   // 虚线框和鼠标
        var run: Int = Int(p.Breath * 8.0)
        var W: Int = w + 4
        var H: Int = h + 4
        do {
            var i: Int = 0
            while i < W {
                var on: Bool = (i + run) % 4 < 2
                Art.Box(dc, on ? Art.FishEdge : Art.White, l + Double(i), t, 1.0, 1.0)
                Art.Box(dc, on ? Art.White : Art.FishEdge, l + Double(i), t + Double(H) - 1.0, 1.0, 1.0)
                i += 1
            }
        }
        do {
            var i: Int = 0
            while i < H {
                var on: Bool = (i + run) % 4 < 2
                Art.Box(dc, on ? Art.White : Art.FishEdge, l, t + Double(i), 1.0, 1.0)
                Art.Box(dc, on ? Art.FishEdge : Art.White, l + Double(W) - 1.0, t + Double(i), 1.0, 1.0)
                i += 1
            }
        }
        do {
            var r: Int = 0
            while r < Art.Arrow.Length {
                do {
                    var c: Int = 0
                    while c < Art.Arrow[r].Length {
                        if Art.Arrow[r][c] != chr(".") {
                            Art.Box(dc, Art.Arrow[r][c] == chr("#") ? Art.FishEdge : Art.White, cx + 2.0 + Double(c), cy + 1.0 + Double(r), 1.0, 1.0)
                        }
                        c += 1
                    }
                }
                r += 1
            }
        }
    }
    static let Arrow: [String] = ["#......", "##.....", "#o#....", "#oo#...", "#ooo#..", "#oooo#.", "#ooooo#", "#ooo###", "#o#oo#.", "##.#oo#", "....##."]
    // 信周围半圈放射线，长短交替着闪：快看这个
    static let RayInk: Color = Art.B("#F7B928")

    static func DrawRays(_ dc: DrawingContext!, _ p: Pet!, _ side: Double, _ w: Int, _ h: Int) {
        var cx: Double = round2((p.CatchX + side) / Art.Cell)
        var cy: Double = round2(p.CatchY / Art.Cell)
        var beat: Int = Int(p.Breath / 0.18) % 2
        do {
            var i: Int = 0
            while i < 9 {
                var a: Double = (180.0 + Double(i) * 22.5) * Double.pi / 180.0
                var c: Double = cos(a)
                var s: Double = sin(a)
                var from: Double = 1.0 / sqrt(c * c / ((Double(w) / 2.0 + 4.0) * (Double(w) / 2.0 + 4.0)) + s * s / ((Double(h) / 2.0 + 4.0) * (Double(h) / 2.0 + 4.0))) + (i % 2 == beat ? 0.0 : 1.0)
                do {
                    var k: Double = 0.0
                    while k < (i % 2 == beat ? 5.0 : 3.0) {
                        Art.Box(dc, Art.RayInk, round2(cx + c * (from + k)), round2(cy + s * (from + k)), 1.0, 1.0)
                        k += 0.5
                    }
                }
                i += 1
            }
        }
    }
    // 鱼边上一闪一闪的星星：点、十字、大十字，再收回去
    static let Glitter: [[Double]] = [[-1.0, -0.9, 0.0], [1.05, -0.6, 0.3], [0.2, -1.35, 0.55], [-1.15, 0.5, 0.75], [1.1, 0.7, 1.0], [-0.45, -1.25, 1.2], [0.7, -1.2, 0.1], [-0.7, 0.1, 0.45], [0.5, 0.3, 0.9]]

    static func Sparkle(_ dc: DrawingContext!, _ p: Pet!, _ w: Int, _ h: Int) {
        do {
            var i: Int = 0
            while i < (p.Catch.Rare ? 9 : 5) {
                var t: Double = fmod((p.Shine - Art.Glitter[i][2]), 1.3)
                if t < 0.0 || t >= 0.5 {
                    i += 1
                    continue
                }
                var n: Int = t < 0.1 || t >= 0.4 ? 0 : t < 0.2 || t >= 0.3 ? 1 : 2
                var x: Double = round2(p.CatchX / Art.Cell + Art.Glitter[i][0] * (Double(w) / 2.0 + 3.0))
                var y: Double = round2(p.CatchY / Art.Cell + Art.Glitter[i][1] * (Double(h) / 2.0 + 2.0))
                Art.Box(dc, Art.Glow, x - Double(n), y, Double(n * 2 + 1), 1.0)
                Art.Box(dc, Art.Glow, x, y - Double(n), 1.0, Double(n * 2 + 1))
                if n > 0 {
                    Art.Box(dc, Art.White, x, y, 1.0, 1.0)
                }
                i += 1
            }
        }
    }

    // 拍在脸上那一下：四角几道浅浅的短线
    static func DrawSmack(_ dc: DrawingContext!, _ t: Double) {
        var r: Double = 11.0 + floor(t / 0.05)
        for sx in [-1, 1] {
            for sy in [-1, 1] {
                do {
                    var k: Int = 0
                    while k < (t < 0.1 ? 3 : 2) {
                        Art.Box(dc, Art.Breeze, Double(sx) * (r + Double(k)) - (sx < 0 ? 1.0 : 0.0), -12.0 + Double(sy) * (6.0 + (r - 11.0) + Double(k)), 1.0, 1.0)
                        k += 1
                    }
                }
            }
        }
    }

    // 头顶的问号：蹦出来，然后轻轻上下浮。描一圈深边，什么背景上都看得清
    static func DrawAsk(_ dc: DrawingContext!, _ t: Double, _ top: Double) {
        var y: Double = top + (t < 0.08 ? 8.0 : t < 0.16 ? 2.0 : t < 0.26 ? -4.0 : fmod(t, 1.0) < 0.5 ? 0.0 : -Art.Cell)
        do {
            var pass: Int = 0
            while pass < 2 {
                do {
                    var r: Int = 0
                    while r < Art.AskMap.Length {
                        do {
                            var c: Int = 0
                            while c < Art.AskMap[r].Length {
                                if Art.AskMap[r][c] == chr(".") {
                                    c += 1
                                    continue
                                }
                                var x: Double = (Double(c - 2)) * Art.Cell
                                var yy: Double = y + Double(r) * Art.Cell
                                if pass == 0 {
                                    dc.DrawRectangle(Art.AskEdge, nil, Rect(x - Art.Cell, yy - Art.Cell, Art.Cell * 3.0, Art.Cell * 3.0))
                                } else {
                                    dc.DrawRectangle(Art.Pal[chr("y")]!, nil, Rect(x, yy, Art.Cell, Art.Cell))
                                }
                                c += 1
                            }
                        }
                        r += 1
                    }
                }
                pass += 1
            }
        }
    }
    // ---------- 从任务栏上拔下来的时间 ----------
    static let Digits: [[String]] = [[".##.", "#..#", "#..#", "#..#", "#..#", ".##."], ["..#.", ".##.", "..#.", "..#.", "..#.", ".###"], [".##.", "#..#", "...#", "..#.", ".#..", "####"], ["###.", "...#", ".##.", "...#", "...#", "###."], ["#..#", "#..#", "####", "...#", "...#", "...#"], ["####", "#...", "###.", "...#", "...#", "###."], [".##.", "#...", "###.", "#..#", "#..#", ".##."], ["####", "...#", "..#.", "..#.", ".#..", ".#.."], [".##.", "#..#", ".##.", "#..#", "#..#", ".##."], [".##.", "#..#", "#..#", ".###", "...#", ".##."]]

    // 画在照片前面的两只手：一左一右捏着边，右手抬起一点再拍下去
    static func DrawHands(_ dc: DrawingContext!, _ s: Sprite!, _ p: Pet!) {
        if !p.HasCard || !p.Knocking {
            return
        }
        var reach: Double = Art.Q(p.CardW / 2.0 + 4.0)
        var lift: Double = Art.Q(p.Tap * 6.0)
        Art.Hand(dc, s, p.CardX - reach, -20.0)
        Art.Hand(dc, s, p.CardX + reach - 8.0, -20.0 - lift)
    }

    // 往口袋里收：靠外的手在身子侧面，另一只伸到身前，三边描一道暗边才看得出来
    static func DrawTuck(_ dc: DrawingContext!, _ s: Sprite!, _ p: Pet!) {
        if p.TuckX > 12.0 {
            Art.Hand(dc, s, p.Tuck > 0 ? -24.0 : 16.0, Art.Q(p.TuckFar))
        } else {
            var x: Double = Art.Q(p.TuckX)
            var y: Double = Art.Q(p.TuckFar)
            if p.Tuck < 0 {
                x = -x - 8.0
            }
            dc.DrawRectangle(s.Body.Fills[1], nil, Rect(x - 2.0, y, 12.0, 8.0))
            dc.DrawRectangle(s.Body.Fills[0], nil, Rect(x, y, 8.0, 6.0))
        }
        Art.Hand(dc, s, p.Tuck > 0 ? 16.0 : -24.0, Art.Q(p.TuckNear))
    }

    static func Hand(_ dc: DrawingContext!, _ s: Sprite!, _ x: Double, _ y: Double) {
        dc.DrawRectangle(s.Body.Fills[0], nil, Rect(Art.Q(x), y, 8.0, 6.0))
        dc.DrawRectangle(s.Body.Fills[1], nil, Rect(Art.Q(x), y + 6.0, 8.0, 2.0))
    }
    // ---------- 睡觉：随手拿出来的床和台灯，侧躺着盖被子 ----------
    static let LieSize: Int = 80   // 躺倒时先画到这张小画布上再转，单位是像素
    static let LieX: Double = 80.0
    static let LieY: Double = 112.0   // 脚底中心在小画布里的位置（svg 单位）
    static var lying: BitmapSource! = BitmapSource(Art.LieSize, Art.LieSize)
    static let QuiltTop: [Int] = [38, 38, 38, 38, 38, 36, 36, 34, 32, 28, 22, 14, 10, 8, 8]   // 被子每一列多高，往脚那头塌下去
    static let QuiltX: Double = 4.0

    static func Deeper(_ p: Pet!) -> Int {   // 没有帽子占着枕头：人往床头多躺几格，被子也多盖几格
        return p.Hat < 0 ? 10 : 0
    }

    static func DrawBed(_ dc: DrawingContext!, _ s: Sprite!, _ p: Pet!) {
        var side: Int = p.BedSide
        var asleep: Bool = p.Lie >= 1.0
        var breath: Double = asleep && fmod(p.Breath, 3.0) < 1.5 ? Art.Cell : 0.0
        var quilt: Double = Art.Q(Art.QuiltX - Double(Art.Deeper(p)) * Art.Cell + (Double(Art.QuiltTop.Length + Art.Deeper(p))) * Art.Cell * (1.0 - p.Cover))
        var soft: Double = p.Bed >= 1.0 && p.Rise >= Pet.Mattress - 1.0 ? 2.0 : 0.0   // 陷进床垫一点
        if p.Bed >= 1.0 {
            Art.DrawProp(dc, p, true)
        }
        var sag: Double = p.Rise >= Pet.Mattress ? Art.Q(Pet.Mattress * 1.3 * p.BedSoft.S) : 0.0   // 床垫被压低，它也跟着低
        dc.PushTransform(TranslateTransform(0.0, sag - Art.Q(p.Rise)))
        Art.Render(Art.lying, Art.LieX, Art.LieY, { (d: DrawingContext) -> Void in
            Art.DrawFigure(d, s, p)
            if !asleep {
                return
            }
            var b: Rect = s.Body.Box   // 朝上的那侧随呼吸鼓起来，暗边换到贴地的那侧
            for part in p.Bed < 1.0 ? [Rect(0.0, -26.0, 0.0, 16.0)] : [Rect(-Double(side) * Art.Cell * 2.0, -26.0, 0.0, 6.0), Rect(-Double(side) * Art.Cell, -20.0, 0.0, 6.0), Rect(0.0, -14.0, 0.0, 4.0)] {
                var y: Double = part.Y
                var h: Double = part.Height
                var o: Double = part.X
                d.DrawRectangle(s.Body.Fills[0], nil, side < 0 ? Rect(b.Right - Art.Cell + o, y, Art.Cell + breath, h) : Rect(b.X - breath + o, y, Art.Cell + breath, h))
                if side < 0 {
                    d.DrawRectangle(s.Body.Fills[1], nil, Rect(b.X + o, y, Art.Cell, h))
                }
            }
            if p.Bed < 1.0 {
                return
            }
            var ax: Double = side < 0 ? -10.0 : -8.0   // 上面那只手软软地搭在身前
            d.DrawRectangle(s.Body.Fills[1], nil, Rect(ax, -20.0, 18.0, 8.0))
            d.DrawRectangle(s.Body.Fills[0], nil, Rect(side < 0 ? ax + 2.0 : ax, -20.0, 16.0, 6.0))
        })
        var deg: Int = (Int(round2(p.Lie * 9.0)) * 10 * side + 360) % 360
        var img: BitmapSource! = Art.Rotate(Art.lying, deg, Art.LieX / Art.Cell, (Art.LieY - 16.0) / Art.Cell)
        if p.Soft.Moving {
            img = Art.Stretch(img, 1.0 + p.Soft.S * 0.9, 1.0 - p.Soft.S, Art.LieX / Art.Cell, Double(Art.LowestRow(img) + 1))
        }
        var bottom: Double = (Double(Art.LowestRow(img) + 1)) * Art.Cell - Art.LieY   // 转到哪个角度都让最低点挨着地
        var dx: Double = Art.Q((Double(-side * 4) + Double(side) * (Double(Art.Deeper(p)) * Art.Cell)) * p.Lie)
        var dy: Double = -bottom + soft
        var show: Double = quilt + 4.0   // 被子底下的部分不画
        if p.Cover > 0.0 {
            dc.PushClip(RectangleGeometry(side < 0 ? Rect(-90.0, -120.0, 90.0 + show, 130.0) : Rect(-show, -120.0, 90.0 + show, 130.0)))
        }
        dc.DrawImage(img, Rect(dx - Art.LieX, dy - Art.LieY, Double(Art.LieSize) * Art.Cell, Double(Art.LieSize) * Art.Cell))
        if p.Cover > 0.0 {
            dc.Pop()
        }
        dc.Pop()
        if soft > 0.0 && p.Rise < Pet.Mattress + 2.0 {
            dc.PushTransform(TranslateTransform(Art.Q(p.X + p.BedOff) - Art.Q(p.X), sag))
            Art.Side(dc, Art.Tone[0], side, -40.0, -12.0, 74.0, 2.0)
            dc.Pop()
        }
        if p.Cover > 0.0 {
            dc.PushTransform(TranslateTransform(0.0, sag - Pet.Mattress))
            Art.DrawQuilt(dc, p, side, quilt, breath)
            dc.Pop()
        }
        if p.Bed > 0.0 && p.Bed < 1.0 {
            Art.DrawProp(dc, p, true)
        }
        if p.Lamp > 0.0 {
            Art.DrawProp(dc, p, false)
        }
    }
    // 床或台灯：在手边和摆放位置之间飞，边飞边变大
    static var prop: BitmapSource! = BitmapSource(80, 40)

    static func DrawProp(_ dc: DrawingContext!, _ p: Pet!, _ bed: Bool) {
        var k: Double = bed ? p.Bed : p.Lamp
        var x1: Double = Art.Q(p.X + p.BedOff) - Art.Q(p.X) + (bed ? 0.0 : Double(p.BedSide * 56))   // 摆好后的中心
        var x0: Double = Double(p.BedSide * 28)
        var y0: Double = -22.0   // 手边
        var soft: Jelly! = bed ? p.BedSoft : p.LampSoft
        if k >= 1.0 && !soft.Moving {
            dc.PushTransform(TranslateTransform(x1, 0.0))
            if bed {
                Art.DrawFrame(dc, p)
            } else {
                Art.DrawLamp(dc, p)
            }
            dc.Pop()
            return
        }
        Art.Render(Art.prop, 80.0, 76.0, { (d: DrawingContext) -> Void in
            if bed {
                Art.DrawFrame(d, p)
            } else {
                Art.DrawLamp(d, p)
            }
        })
        if k >= 1.0 {
            dc.DrawImage(Art.Stretch(Art.prop, 1.0 + soft.S * (bed ? 0.25 : 0.9), 1.0 - soft.S, 40.0, 38.0), Rect(x1 - 80.0, -76.0, 160.0, 80.0))
            return
        }
        var size: Double = 0.12 + 0.88 * min(1.0, k * 1.35)
        var x: Double = Art.Q(x0 + (x1 - x0) * k)
        var y: Double = Art.Q(y0 * (1.0 - k) - sin(Double.pi * k) * (bed ? 26.0 : 24.0))
        dc.DrawImage(Art.Stretch(Art.prop, size, size, 40.0, 38.0), Rect(x - 80.0, y - 76.0, 160.0, 80.0))
    }

    // 木头床：床头板、床尾板、床垫、枕头，没盖的时候被子叠在床尾
    static func DrawFrame(_ dc: DrawingContext!, _ p: Pet!) {
        var s: Int = p.BedSide
        Art.Side(dc, Art.Wood, s, -46.0, -32.0, 6.0, 32.0)
        Art.Side(dc, Art.WoodLite, s, -46.0, -34.0, 6.0, 2.0)
        Art.Side(dc, Art.WoodDark, s, -42.0, -32.0, 2.0, 32.0)
        Art.Side(dc, Art.Wood, s, 34.0, -20.0, 6.0, 20.0)
        Art.Side(dc, Art.WoodLite, s, 34.0, -22.0, 6.0, 2.0)
        Art.Side(dc, Art.WoodDark, s, 38.0, -20.0, 2.0, 20.0)
        Art.Side(dc, Art.Wood, s, -40.0, -8.0, 74.0, 4.0)
        Art.Side(dc, Art.WoodDark, s, -40.0, -4.0, 74.0, 2.0)
        Art.Side(dc, Art.Tone[0], s, -40.0, -14.0, 74.0, 4.0)
        Art.Side(dc, Art.Tone[1], s, -40.0, -10.0, 74.0, 2.0)
        Art.Side(dc, Art.White, s, -36.0, -20.0, 36.0, 2.0)
        Art.Side(dc, Art.Tone[0], s, -38.0, -18.0, 42.0, 2.0)
        Art.Side(dc, Art.Tone[1], s, -38.0, -16.0, 44.0, 2.0)
        if p.Cover > 0.0 {
            return
        }
        var c: [Color] = Art.Cloth[p.Hat == 1 ? 0 : 1]
        Art.Side(dc, c[1], s, 16.0, -22.0, 16.0, 2.0)
        Art.Side(dc, c[2], s, 14.0, -20.0, 20.0, 4.0)
        Art.Side(dc, c[3], s, 14.0, -16.0, 20.0, 2.0)
        Art.Side(dc, Art.Tone[0], s, 14.0, -20.0, 2.0, 6.0)
    }
    // 台灯：细杆，上窄下宽的灯罩，亮和灭两种颜色
    static let ShadeOn: [Color] = [Art.B("#FFF3C2"), Art.B("#FFD766"), Art.B("#EDB23A")]
    static let ShadeOff: [Color] = [Art.B("#B9A98A"), Art.B("#94846A"), Art.B("#6F624E")]

    static func DrawLamp(_ dc: DrawingContext!, _ p: Pet!) {
        var c: [Color] = p.LampOn ? Art.ShadeOn : Art.ShadeOff
        dc.DrawRectangle(Art.Pal[chr("K")]!, nil, Rect(-6.0, -2.0, 12.0, 2.0))
        dc.DrawRectangle(Art.Pal[chr("k")]!, nil, Rect(-4.0, -4.0, 8.0, 2.0))
        dc.DrawRectangle(Art.Pal[chr("K")]!, nil, Rect(Double(-1 - 1), -34.0, 2.0, 30.0))
        do {
            var i: Int = 0
            while i < 6 {
                var w: Double = Double(4 + i / 2 * 2 + 2)
                var y: Double = Double(-46 + i * 2)
                dc.DrawRectangle(c[1], nil, Rect(-w, y, w * 2.0, 2.0))
                dc.DrawRectangle(c[0], nil, Rect(-w + 2.0, y, 4.0, 2.0))
                dc.DrawRectangle(c[2], nil, Rect(w - 2.0, y, 2.0, 2.0))
                i += 1
            }
        }
        dc.DrawRectangle(c[2], nil, Rect(-10.0, -34.0, 20.0, 2.0))
        if !p.LampOn {
            return
        }
        dc.DrawRectangle(Art.ShadeOn[0], nil, Rect(-4.0, -32.0, 8.0, 2.0))   // 灯泡，和几道短短的光
        for d in [-1, 1] {
            dc.DrawRectangle(Art.ShadeOn[1], nil, Rect(d < 0 ? -16.0 : 12.0, -40.0, 4.0, 2.0))
            dc.DrawRectangle(Art.ShadeOn[1], nil, Rect(d < 0 ? -14.0 : 12.0, -30.0, 2.0, 2.0))
            dc.DrawRectangle(Art.ShadeOn[1], nil, Rect(d < 0 ? -14.0 : 12.0, -50.0, 2.0, 2.0))
        }
    }

    static func DrawQuilt(_ dc: DrawingContext!, _ p: Pet!, _ side: Int, _ left: Double, _ breath: Double) {
        var c: [Color] = Art.Cloth[p.Hat == 1 ? 0 : 1]   // 红帽子配蓝被子，其余配红被子
        var edge: Double = 0.0
        do {
            var i: Int = -Art.Deeper(p)
            while i < Art.QuiltTop.Length {
                var x: Double = Art.QuiltX + Double(i) * Art.Cell
                var h: Double = Art.Q(Double(Art.QuiltTop[min(Art.QuiltTop.Length - 1, i + Art.Deeper(p))]) * (1.0 - p.Soft.S) + (i + Art.Deeper(p) < 8 ? breath : 0.0))
                if x < left {
                    i += 1
                    continue
                }
                if edge == 0.0 {
                    edge = h
                }
                Art.Side(dc, c[2], side, x, -h, Art.Cell, h + 8.0)
                Art.Side(dc, c[1], side, x, -h, Art.Cell, Art.Cell)   // 上沿一条亮边
                Art.Side(dc, c[3], side, x, 6.0, Art.Cell, Art.Cell)
                if (i + Art.Deeper(p)) % 3 == 1 {
                    do {
                        var y: Double = Double(8 + (i + Art.Deeper(p)) % 2 * 4)
                        while y < h - 6.0 {
                            Art.Side(dc, c[1], side, x, -y, Art.Cell, Art.Cell)
                            y += 8.0
                        }
                    }
                }
                i += 1
            }
        }
        if edge == 0.0 {
            return
        }
        Art.Side(dc, Art.Tone[0], side, left, -edge, 4.0, edge + 8.0)   // 翻过来的白边
        Art.Side(dc, Art.Tone[2], side, left + 4.0, -edge, Art.Cell, edge + 8.0)
    }

    // 按头朝左摆的位置画一块，头朝右时左右对调
    static func Side(_ dc: DrawingContext!, _ b: Color, _ side: Int, _ x: Double, _ y: Double, _ w: Double, _ h: Double) {
        dc.DrawRectangle(b, nil, Rect(side < 0 ? x : -x - w, y, w, h))
    }

    static func DrawFigure(_ dc: DrawingContext!, _ s: Sprite!, _ p: Pet!) {
        var moving: Bool = p.WalkAmt > 0.5
        var swing: Double = sin(p.Phase)
        var bob: Double = moving && !p.Dragging && abs(swing) > 0.6 ? -Art.Cell : 0.0
        var sink: Double = Art.Q(max(-2.0, min(7.0, p.Sink * 0.9 + p.Crouch)))
        var lean: Double = Art.Q(p.Lean * 2.0) + (p.Strain && Int(p.Breath * 12.0) % 4 == 0 ? Art.Cell : 0.0)   // 使劲时上半身偶尔颤一下
        if p.Skates {
            Art.DrawSled(dc, 0.0, 0.0, p.SledDir, 0)
            dc.PushTransform(TranslateTransform(0.0, -Art.Cell * 2.0))
        }
        dc.PushTransform(TranslateTransform(0.0, sink))
        do {
            var i: Int = 0
            while i < s.Feet.Count {
                if p.Dragging || p.Kick > 0.5 {
                    var f: Rect = s.Feet[i].Box
                    var knee: Double = f.Y + Art.Cell * 2.0
                    var lift: Double = p.Dragging ? 0.0 : Art.Q(min(4.0, max(0.0, p.VY) * 0.01))   // 掉得越快，腿一起往上收
                    var sway: Double = Art.Q(p.PomX * 0.6 + (p.Dragging ? sin(p.LegPhase) * 1.2 : 0.0))   // 横着飞时小腿一起往后摆
                    dc.PushTransform(TranslateTransform(0.0, -lift - max(0.0, sink)))
                    dc.PushClip(RectangleGeometry(Rect(-80.0, f.Y, 160.0, Art.Cell * 2.0)))
                    Art.Moved(dc, s.Feet[i], 0.0, 0.0)
                    dc.Pop()
                    dc.PushClip(RectangleGeometry(Rect(-80.0, knee, 160.0, f.Bottom - knee)))
                    Art.Moved(dc, s.Feet[i], sway, 0.0)
                    dc.Pop()
                    dc.Pop()
                    i += 1
                    continue
                }
                if p.Bed >= 1.0 && p.Lie > 0.4 {
                    var f: Rect = s.Feet[i].Box
                    var knee: Double = f.Y + Art.Cell
                    dc.PushClip(RectangleGeometry(Rect(-80.0, f.Y, 160.0, Art.Cell)))
                    Art.Moved(dc, s.Feet[i], 0.0, 0.0)
                    dc.Pop()
                    dc.PushClip(RectangleGeometry(Rect(-80.0, knee, 160.0, Art.Cell * 2.0)))
                    Art.Moved(dc, s.Feet[i], i == (p.BedSide < 0 ? 0 : s.Feet.Count - 1) ? 0.0 : Double(p.BedSide) * Art.Cell, -Art.Cell)
                    dc.Pop()
                    i += 1
                    continue
                }
                if p.Skates && abs(p.Push) > 0.2 {
                    var f: Rect = s.Feet[i].Box
                    Art.Moved(dc, s.Feet[i], 0.0, -max(0.0, sink) - Art.Cell * 2.0)
                    dc.PushClip(RectangleGeometry(Rect(-80.0, f.Y + Art.Cell * 2.0 - sink, 160.0, 20.0)))
                    Art.Moved(dc, s.Feet[i], Art.Q(-p.Turn * p.Push * 4.0), -sink)
                    dc.Pop()
                    i += 1
                    continue
                }
                if p.ToeUp > 0 && i == (p.Toe < 0 ? 0 : s.Feet.Count - 1) {
                    Art.Moved(dc, s.Feet[i], 0.0, -sink - Double(p.ToeUp) * Art.Cell)
                    i += 1
                    continue
                }
                if sink < 0.0 {
                    Art.Moved(dc, s.Feet[i], 0.0, 0.0)   // 回弹时腿被拉长一点
                }
                var a: Double = i % 2 == 0 ? swing : -swing
                var fy: Double = moving && a > 0.3 ? -Art.Cell : 0.0
                Art.Moved(dc, s.Feet[i], 0.0, bob - sink)   // 垫一层，身体抬起时脚不脱节
                if fy == 0.0 {
                    Art.Moved(dc, s.Feet[i], 0.0, -sink)
                }
                i += 1
            }
        }
        dc.PushTransform(TranslateTransform(lean, bob))
        var pillow: Bool = p.Bed >= 1.0 && p.Lie > 0.6
        var tilt: Int = pillow ? -p.BedSide * 2 : Int(round2(p.Tilt))
        var bands: Int = abs(tilt) + 1
        var nod: Double = Art.Q(p.Nod)
        var jump: Double = p.Hat < 0 ? nod : Art.Q(p.Nod + p.Bounce)   // 肩膀以上整个往下沉，肚子那截被压短
        var soft: Bool = p.Loose && !pillow && abs(tilt) < 3
        if soft {
            bands = max(2, bands)
        }
        if tilt == 0 && !soft {
            Art.DrawUpper(dc, s, p, bob != 0.0, true)
        } else {
            // 歪身子：越往上错开越多，保持整像素。切口避开帽子、眼睛和手，帽子永远是完整的一块
            var cut: [Double] = pillow ? Art.PillowCuts : soft ? Art.Cuts[1] : Art.Cuts[min(bands - 2, Art.Cuts.Length - 1)]
            var brim: Double = p.Hat >= 0 ? s.Body.Box.Y + Art.Cell * 2.0 - Art.Q(p.HatLift) + Art.Q(p.HatDown) : -200.0
            do {
                var i: Int = 0
                while i < bands {
                    var bottom: Double = i == 0 ? 0.0 : Art.Cut(cut, i - 1, brim)
                    var top: Double = i == bands - 1 ? -120.0 : Art.Cut(cut, i, brim)
                    if bottom <= top {
                        i += 1
                        continue
                    }
                    if i == 0 && nod < 0.0 {
                        top += nod   // 头抬高时脖子补上，不露缝
                    }
                    dc.PushTransform(TranslateTransform(Double(sgn(Double(tilt)) * i) * Art.Cell, i == 0 ? 0.0 : nod))
                    dc.PushClip(RectangleGeometry(Rect(-80.0, top, 160.0, bottom - top)))
                    Art.DrawUpper(dc, s, p, bob != 0.0, false)
                    dc.Pop()
                    dc.Pop()
                    i += 1
                }
            }
            var at: Int = 0
            while at < bands - 1 && Art.Cut(cut, at, -200.0) > -26.0 {
                at += 1
            }
            dc.PushTransform(TranslateTransform(Double(sgn(Double(tilt)) * at) * Art.Cell, nod))
            dc.PushClip(RectangleGeometry(Rect(-80.0, max(-120.0, brim), 160.0, 200.0)))   // 帽檐以上的看不见
            Art.DrawFace(dc, s, p)
            dc.Pop()
            dc.Pop()
            if p.Phones >= 1.0 {
                Art.Moved(dc, { (d: DrawingContext) -> Void in Art.DrawPhones(d, p, s.Body.Box.X + s.Body.Box.Width / 2.0, p.Hat >= 0 ? brim : s.Body.Box.Y + Art.Cell * 2.0) }, Double(tilt) * Art.Cell, jump)
            }
        }
        dc.Pop()
        dc.Pop()
        if p.Skates {
            dc.Pop()
        }
    }
    static let Cuts: [[Double]] = [[-24.0], [-16.0, -24.0], [-16.0, -24.0, -28.0], [-12.0, -16.0, -24.0, -28.0]]
    static let PillowCuts: [Double] = [-14.0, -20.0]   // 枕着枕头：从肩膀往上慢慢垫高

    static func Cut(_ cut: [Double], _ i: Int, _ brim: Double) -> Double {
        return max(brim, cut[min(i, cut.Length - 1)])
    }
    // 雪橇：黄色木板、红色滑轨，头上高高翘起一个卷。头朝右画，turn 是翻到第几个四分之一圈
    static let SledMap: [String] = ["..........................RR.", ".........................R..R", "............................R", "YYYYYYYYYYYYYYYYYYYYYYYYYYyRR", "RRRRRRRRRRRRRRRRRRRRRRRRRRRr."]
    static var SledInk: [UInt16: Color] = [chr("Y"): Art.B("#F2B632"), chr("y"): Art.B("#C98A1E"), chr("R"): Art.B("#D8343F"), chr("r"): Art.B("#9C2230")]

    static func DrawSled(_ dc: DrawingContext!, _ x: Double, _ y: Double, _ dir: Int, _ turn: Int) {
        var h: Int = Art.SledMap.Length
        var w: Int = Art.SledMap[0].Length
        do {
            var r: Int = 0
            while r < h {
                do {
                    var c: Int = 0
                    while c < w {
                        var ch: UInt16 = Art.SledMap[r][c]
                        if ch == chr(".") {
                            c += 1
                            continue
                        }
                        var a: Int = c - 13
                        var b: Int = r - h
                        var t: Int   // 相对木板中间
                        do {
                            var i: Int = 0
                            while i < turn {
                                t = a
                                a = b
                                b = -t - 1
                                i += 1
                            }
                        }
                        dc.DrawRectangle(Art.SledInk[ch]!, nil, Rect(Art.Q(x) + (dir > 0 ? Double(a) : Double(-a - 1)) * Art.Cell, Art.Q(y) + Double(b) * Art.Cell, Art.Cell, Art.Cell))
                        c += 1
                    }
                }
                r += 1
            }
        }
    }

    // 打着转的雪橇：每 15 度一个样子，一格一格找它对着原图的哪里，所以边还是整齐的。转起来时绕着木板中间
    static func SpinSled(_ dc: DrawingContext!, _ x: Double, _ y: Double, _ dir: Int, _ angle: Double) {
        var a: Double = round2(angle * Double(dir) / 15.0) * 15.0 * Double.pi / 180.0
        var cos: Double = cos(a)
        var sin: Double = sin(a)
        var h: Int = Art.SledMap.Length
        var w: Int = Art.SledMap[0].Length
        do {
            var r: Int = -16
            while r <= 16 {
                do {
                    var c: Int = -16
                    while c <= 16 {
                        var i: Int = Int(floor(cos * Double(c) + sin * Double(r) + 14.5))
                        var j: Int = Int(floor(cos * Double(r) - sin * Double(c) + 3.5))
                        if i < 0 || i >= w || j < 0 || j >= h || Art.SledMap[j][i] == chr(".") {
                            c += 1
                            continue
                        }
                        dc.DrawRectangle(Art.SledInk[Art.SledMap[j][i]]!, nil, Rect(x + (dir > 0 ? Double(c + 1) : Double(-c - 2)) * Art.Cell, y + (Double(r - 2)) * Art.Cell, Art.Cell, Art.Cell))
                        c += 1
                    }
                }
                r += 1
            }
        }
    }
    // 撞上那一下：先是一个小点，炸成一颗大星芒，再散成一圈短线
    static let BamMap: [String] = [".......y.......", ".......y.......", "..y...yyy...y..", "...yy.yoy.yy...", "...yyyowoyyy...", "....yowwwoy....", "..yyowwwwwoyy..", "yyyowwwwwwwoyyy", "..yyowwwwwoyy..", "....yowwwoy....", "...yyyowoyyy...", "...yy.yoy.yy...", "..y...yyy...y..", ".......y.......", ".......y......."]

    static func DrawBam(_ dc: DrawingContext!, _ p: Pet!) {
        var x: Double = round2((p.BamX - p.X) / Art.Cell)
        var y: Double = round2((p.BamY - p.Y) / Art.Cell)
        if p.Bam < 0.035 {
            Art.Box(dc, Art.White, x - 2.0, y - 1.0, 5.0, 3.0)
            Art.Box(dc, Art.White, x - 1.0, y - 2.0, 3.0, 5.0)
            return
        }
        if p.Bam < 0.13 {
            do {
                var r: Int = 0
                while r < 15 {
                    do {
                        var c: Int = 0
                        while c < 15 {
                            if Art.BamMap[r][c] != chr(".") {
                                Art.Box(dc, Art.BamMap[r][c] == chr("w") ? Art.White : Art.BamMap[r][c] == chr("o") ? Art.Flame[chr("w")]! : Art.RayInk, x - 7.0 + Double(c), y - 7.0 + Double(r), 1.0, 1.0)
                            }
                            c += 1
                        }
                    }
                    r += 1
                }
            }
            return
        }
        var far: Double = 7.0 + floor((p.Bam - 0.13) / 0.035) * 1.5
        var size: Double = p.Bam < 0.23 ? 3.0 : 2.0
        do {
            var i: Int = 0
            while i < 8 {
                var a: Double = (Double(i) + 0.5) * Double.pi / 4.0
                var cos: Double = cos(a)
                var sin: Double = sin(a)
                do {
                    var k: Double = 0.0
                    while k < size {
                        Art.Box(dc, Art.RayInk, round2(x + cos * (far + k)), round2(y + sin * (far + k)), 1.0, 1.0)
                        k += 1
                    }
                }
                i += 1
            }
        }
    }

    static func DrawSledPuff(_ dc: DrawingContext!, _ p: Pet!) {
        var n: Int = Int(p.SledPuff / 0.07)
        if n >= Art.PuffSize.Length {
            return
        }
        dc.PushTransform(TranslateTransform(Art.Q(p.SledX - p.X), Art.Q(p.SledY - p.Y)))
        for x in [-7, 7] {
            dc.PushTransform(TranslateTransform(Double(x) * Art.Cell, 0.0))
            Art.DrawPuff(dc, n, 0.0)
            dc.Pop()
        }
        dc.Pop()
    }

    // 头顶绕圈的小星星，前半圈在帽子前面，后半圈在后面
    static func Stars(_ dc: DrawingContext!, _ p: Pet!, _ front: Bool) {
        var cx: Double = Double(p.BedSide * 24) * p.Lie
        var cy: Double = (p.Hat >= 0 ? -48.0 : -36.0) * (1.0 - p.Lie) - 40.0 * p.Lie   // 躺着时绕着脑袋上方转
        do {
            var i: Int = 0
            while i < 3 {
                var a: Double = p.DizzyT * 5.0 + Double(i) * Double.pi * 2.0 / 3.0
                if (sin(a) >= 0.0) == front {
                    Art.Map(dc, Art.StarMap, cx + cos(a) * (24.0 - 6.0 * p.Lie), cy + sin(a) * 5.0, 0, false)
                }
                i += 1
            }
        }
    }

    // 晕眼：3x3 的圈，缺口一直在转
    static func DizzyEye(_ dc: DrawingContext!, _ e: Rect, _ ink: Color, _ p: Pet!) {
        var left: Bool = e.X < 0.0
        var x0: Double = left ? e.X : e.Right - Art.Cell * 3.0
        var y0: Double = e.Y
        var gap: Int = Int((p.Dizzy ? p.DizzyT * 11.0 : Double(p.Angle) / 45.0)) % 8
        if !left {
            gap = 7 - gap
        }
        do {
            var i: Int = 0
            while i < 8 {
                if i != gap {
                    dc.DrawRectangle(ink, nil, Rect(x0 + Double(Art.RingX[i]) * Art.Cell, y0 + Double(Art.RingY[i]) * Art.Cell, Art.Cell, Art.Cell))
                }
                i += 1
            }
        }
    }

    // 使劲眼：左边 >，右边 <
    static func StrainEye(_ dc: DrawingContext!, _ e: Rect, _ ink: Color) {
        var left: Bool = e.X < 0.0
        var x0: Double = left ? e.X : e.Right - Art.Cell * 3.0
        do {
            var r: Int = 0
            while r < 3 {
                do {
                    var c: Int = 0
                    while c < 2 {
                        dc.DrawRectangle(ink, nil, Rect(x0 + (left ? Double((r == 1 ? 1 : 0) + c) : Double((r == 1 ? 0 : 1) + c)) * Art.Cell, e.Y + Double(r) * Art.Cell, Art.Cell, Art.Cell))
                        c += 1
                    }
                }
                r += 1
            }
        }
    }

    // 眯眯眼：两边都是 ^，顶上平一点才显得软
    static func HappyEye(_ dc: DrawingContext!, _ e: Rect, _ ink: Color) {
        dc.DrawRectangle(ink, nil, Rect(e.X, e.Y, Art.Cell * 2.0, Art.Cell))
        dc.DrawRectangle(ink, nil, Rect(e.X - Art.Cell, e.Y + Art.Cell, Art.Cell, Art.Cell))
        dc.DrawRectangle(ink, nil, Rect(e.X + Art.Cell * 2.0, e.Y + Art.Cell, Art.Cell, Art.Cell))
    }
    static let RingX: [Int] = [0, 1, 2, 2, 2, 1, 0, 0]
    static let RingY: [Int] = [0, 0, 0, 1, 2, 2, 2, 1]

    // 眼睛和额角的冷汗。身子歪的时候整块跟着挪，不会被切口切斜
    static func DrawFace(_ dc: DrawingContext!, _ s: Sprite!, _ p: Pet!) {
        if s.Eyes != nil {
            var ex: Double = Art.Q(p.Turn * 2.0 + p.LookX * 1.4)
            var ey: Double = Art.Q(p.LookY * 1.4)
            if p.Squeeze > 0 {
                ex = max(-Art.Cell, min(Art.Cell, ex))
                ey = 0.0
            }
            dc.PushTransform(TranslateTransform(ex, ey))
            if p.Squeeze > 0 {
                Art.DrawScared(dc, s, p)
            } else if p.Strain {
                for e in s.Eyes.Rects {
                    Art.StrainEye(dc, e, s.Eyes.Fills[0])
                }
            } else if p.Speechless >= 0.0 {
                for e in s.Eyes.Rects {
                    var more: Double = p.Speechless < 0.07 ? 0.0 : Art.Cell
                    dc.DrawRectangle(s.Eyes.Fills[0], nil, Rect(e.X < 0.0 ? e.X - more : e.X, e.Y + (p.Hat >= 0 ? Art.Cell * 2.0 : Art.Cell), e.Width + more, Art.Cell))
                }
            } else if p.Happy {
                for e in s.Eyes.Rects {
                    Art.HappyEye(dc, p.Hat < 0 ? e : Rect(e.X, e.Y + Art.Cell, e.Width, e.Height), s.Eyes.Fills[0])   // 戴帽子时低一格，不跟帽檐糊在一起
                }
            } else if p.DizzyEyes {
                for e in s.Eyes.Rects {
                    Art.DizzyEye(dc, e, s.Eyes.Fills[0], p)
                }
            } else if p.Eye > 0.6 {
                s.Eyes.Draw(dc)
                if p.Eye > 1.27 {
                    for e in s.Eyes.Rects {
                        dc.DrawRectangle(s.Eyes.Fills[0], nil, Rect(e.X, e.Bottom, e.Width, Art.Cell))
                    }
                }
            } else {
                do {
                    var i: Int = 0
                    while i < s.Eyes.Rects.Count {
                        var e: Rect = s.Eyes.Rects[i]
                        dc.DrawRectangle(s.Eyes.Fills[i], nil, Rect(e.X, e.Bottom - Art.Cell, e.Width, Art.Cell))
                        i += 1
                    }
                }
            }
            dc.Pop()
        }
        if p.Speechless > 0.25 && p.Speechless < 1.65 {
            var k: Double = max(0.0, min(1.0, (p.Speechless - 0.5) / 1.1))
            var y: Double = Art.Q(-26.0 + k * k * 16.0)
            var d: Int = p.BedSide
            Art.Side(dc, Art.Water, d, 16.0, y, Art.Cell, Art.Cell)
            Art.Side(dc, Art.Water, d, 14.0, y + Art.Cell, 6.0, 6.0)
            Art.Side(dc, Art.Pal[chr("z")]!, d, 18.0, y + Art.Cell, Art.Cell, 4.0)
            Art.Side(dc, Art.Pal[chr("z")]!, d, 14.0, y + Art.Cell * 3.0, 6.0, Art.Cell)
            Art.Side(dc, Art.White, d, 16.0, y + Art.Cell * 2.0, Art.Cell, Art.Cell)
        }
        if p.Drops != 0 {
            var y: Double = -28.0 + (fmod(p.Breath, 0.8) < 0.4 ? 0.0 : Art.Cell)
            Art.Side(dc, Art.Water, -p.Drops, 14.0, y, Art.Cell, Art.Cell)
            Art.Side(dc, Art.Water, -p.Drops, 12.0, y + Art.Cell, 4.0, 4.0)
            Art.Side(dc, Art.Pal[chr("z")]!, -p.Drops, 14.0, y + Art.Cell, Art.Cell, 4.0)
            Art.Side(dc, Art.Pal[chr("z")]!, -p.Drops, 12.0, y + Art.Cell * 2.0, 4.0, Art.Cell)
        }
    }

    static func DrawUpper(_ dc: DrawingContext!, _ s: Sprite!, _ p: Pet!, _ bouncing: Bool, _ face: Bool) {
        var tuck: Double = Art.Q(8.0 * min(1.0, p.Lie * 3.0))   // 躺下时手收到身子后面
        if s.ArmL != nil && p.WipeSide >= 0 && !p.Holding && !(p.Both > 0.0 && p.BedSide > 0) && !(p.ArmOut > 0.0 && p.BedSide < 0) {
            Art.Moved(dc, s.ArmL, tuck, Art.Q(-p.ArmL * 12.0))
        }
        if s.ArmR != nil && !p.Paw && !p.Knocking && !p.Holding && p.WipeSide <= 0 && !(p.Both > 0.0 && p.BedSide < 0) && !(p.ArmOut > 0.0 && p.BedSide > 0) {
            Art.Moved(dc, s.ArmR, -tuck, Art.Q(-p.ArmR * 12.0))   // 拍的那只手画在照片前面
        }
        var t: Rect = s.Body.Box
        var down: Double = p.Hat >= 0 ? Art.Q(p.HatDown) : 0.0
        var brim: Double = t.Y + Art.Cell * 2.0 - Art.Q(p.HatLift) + down
        if down > 0.0 {
            dc.PushClip(RectangleGeometry(Rect(-80.0, brim - Art.Cell, 160.0, 80.0)))   // 套在帽子里的部分看不见
        }
        s.Body.Draw(dc)
        for o in s.Others {
            o.Draw(dc)
        }
        if p.Hat >= 0 && p.HatLift < 1.0 && down == 0.0 {
            dc.DrawRectangle(Art.HatShadow, nil, Rect(t.X, t.Y + Art.Cell * 2.0, t.Width, Art.Cell))   // 帽檐的影子
        }
        if face {
            Art.DrawFace(dc, s, p)
        }
        if down > 0.0 {
            dc.Pop()
        }
        if p.Hat < 0 {
            Art.Drift(dc, Art.HeadSnow, p.HatSnow, t.X, t.Y)
        }
        if p.Hat >= 0 {
            Art.DrawHat(dc, p, t.X + t.Width / 2.0, brim, bouncing)
        }
        if face && p.Phones >= 1.0 {
            Art.DrawPhones(dc, p, t.X + t.Width / 2.0, brim)
        }
        if p.WipeSide != 0 {
            var hx: Double = Art.Q(-14.0 + 24.0 * p.Wipe)
            Art.Side(dc, s.Body.Fills[0], -p.WipeSide, 16.0, -30.0, 6.0, 10.0)
            Art.Side(dc, s.Body.Fills[1], -p.WipeSide, 16.0, -20.0, 6.0, 2.0)
            Art.Side(dc, s.Body.Fills[0], -p.WipeSide, hx, -34.0, 22.0 - hx, 6.0)
            Art.Side(dc, s.Body.Fills[1], -p.WipeSide, hx, -28.0, 16.0 - hx, 2.0)
        }
        if p.Held != Item.None && p.Scene != nil {
            var right: Bool = p.ArmR > p.ArmL
            var arm: Part! = right ? s.ArmR : s.ArmL
            var a: Rect = arm != nil ? arm.Box : t
            var m: [String] = Art.MapOf(p.Held, p.Scene)
            Art.Map(dc, m, a.X + a.Width / 2.0 + (right ? 2.0 : -2.0), a.Y + Art.Q(-(right ? p.ArmR : p.ArmL) * 12.0) - Double(m.Length), p.Scene.ScarfKind, p.Held == Item.TwigR)
        }
    }
    // 积雪：{列, 行, 积到多少才出现}，相对部件左上角
    static let PomSnow: [[Double]] = [[2.0, 0.0, 0.06], [3.0, 0.0, 0.12], [1.0, 0.0, 0.3], [4.0, 0.0, 0.36], [2.0, -1.0, 0.62], [3.0, -1.0, 0.7]]
    static let DomeSnow: [[Double]] = [[4.0, 0.0, 0.1], [12.0, 1.0, 0.16], [3.0, 1.0, 0.22], [11.0, 0.0, 0.28], [2.0, 1.0, 0.4], [13.0, 1.0, 0.44], [1.0, 2.0, 0.52], [14.0, 2.0, 0.56], [-1.0, 5.0, 0.6], [16.0, 5.0, 0.64], [0.0, 5.0, 0.72], [15.0, 5.0, 0.76], [4.0, -1.0, 0.8], [3.0, 0.0, 0.84], [12.0, 0.0, 0.88], [11.0, -1.0, 0.92]]
    static let HeadSnow: [[Double]] = [[3.0, 0.0, 0.06], [9.0, 0.0, 0.12], [4.0, 0.0, 0.2], [12.0, 0.0, 0.26], [10.0, 0.0, 0.32], [6.0, 0.0, 0.4], [1.0, 0.0, 0.46], [5.0, 0.0, 0.52], [11.0, 0.0, 0.58], [14.0, 0.0, 0.64], [2.0, 0.0, 0.7], [7.0, 0.0, 0.74], [8.0, 0.0, 0.78], [13.0, 0.0, 0.82], [4.0, -1.0, 0.86], [5.0, -1.0, 0.9], [10.0, -1.0, 0.94]]

    static func Drift(_ dc: DrawingContext!, _ cells: [[Double]], _ amount: Double, _ x: Double, _ y: Double) {
        do {
            var i: Int = 0
            while i < cells.Count {
                if amount > cells[i][2] {
                    dc.DrawRectangle(i % 4 == 3 ? Art.Tone[1] : Art.White, nil, Rect(x + cells[i][0] * Art.Cell, y + cells[i][1] * Art.Cell, Art.Cell, Art.Cell))
                }
                i += 1
            }
        }
    }

    // bottom 是翻边的下沿。从后往前：毛球、帽身、翻边
    static func DrawHat(_ dc: DrawingContext!, _ p: Pet!, _ cx: Double, _ bottom: Double, _ bouncing: Bool) {
        var cuff: Double = bottom - Double(Art.HatCuff.Length) * Art.Cell
        var dome: Double = cuff - Double(Art.HatDome.Length) * Art.Cell
        var swing: Double = Art.Q(p.PomX)
        var lag: Double = Art.Q(p.PomX * 0.45)
        var hat: Int = Art.grimy ? 3 : p.Hat
        var pomY: Double = dome - (Double(Art.HatPom.Length - 1)) * Art.Cell + (bouncing ? Art.Cell : 0.0)
        Art.Map(dc, Art.HatPom, cx + swing, pomY + Double(Art.HatPom.Length), hat, false)
        do {
            var i: Int = 0
            while i < Art.HatDome.Length {
                Art.Map(dc, [Art.HatDome[i]], cx + (i < 2 ? lag : 0.0), dome + Double(i) * Art.Cell + 1.0, hat, false)
                i += 1
            }
        }
        Art.Map(dc, Art.HatCuff, cx, cuff + Double(Art.HatCuff.Length), hat, false)
        Art.Drift(dc, Art.PomSnow, p.HatSnow, Art.Q(cx + swing - 6.0), Art.Q(pomY))
        Art.Drift(dc, Art.DomeSnow, p.HatSnow, Art.Q(cx - 16.0), dome)
    }

    static func Moved(_ dc: DrawingContext!, _ draw: ((DrawingContext) -> Void)!, _ x: Double, _ y: Double) {
        dc.PushTransform(TranslateTransform(x, y))
        draw(dc)
        dc.Pop()
    }

    static func Moved(_ dc: DrawingContext!, _ p: Part!, _ x: Double, _ y: Double) {
        dc.PushTransform(TranslateTransform(x, y))
        p.Draw(dc)
        dc.Pop()
    }

    // ---------- 雪景 ----------
    static func DrawScene(_ dc: DrawingContext!, _ s: SnowScene!) {
        var m: Double = max(0.0, s.Melt)
        var mx: Double = SnowScene.ManX
        var rows: Int = Int(round2(s.Snow * 3.0))
        do {
            var i: Int = 0
            while i < rows {
                var hw: Double = Art.Q(Double(100 - i * 14))
                dc.DrawRectangle(i == 0 ? Art.Tone[1] : Art.Tone[0], nil, Art.Strip(s, -hw, hw, -(Double(i + 1)) * Art.Cell))
                i += 1
            }
        }
        if m > 0.0 && s.Base != nil {
            var pw: Double = Art.Q(30.0 * min(1.0, m * 2.0) * (m > 0.8 ? (1.0 - m) * 5.0 : 1.0))
            dc.DrawRectangle(Art.Water, nil, Art.Strip(s, mx - pw, mx + pw, -Art.Cell))
        }
        if m > 0.85 {
            return   // 最后只剩水洼慢慢缩小
        }
        var k: Double = max(0.05, 1.0 - m * 1.15)   // 融化：一格一格往下塌
        var shake: Double = s.Wobble > 0.0 && Int(s.Wobble * 14.0) % 2 == 1 ? Art.Cell : 0.0
        var stacked: Bool = s.Age[Item.Eyes.rawValue] >= 0.0
        if s.Base != nil {
            if s.Base.Packed {
                Art.DrawPacked(dc, Art.BodyMap, mx, 0.0, k, 1.0 + m * 0.4, s.BodyFrom, s.Fresh && s.Layers < 4 ? s.BodyFrom + (s.Layers == 1 ? 3 : 5) : 0)
            } else {
                Art.DrawBall(dc, s.Base, 0.0, k, m)
            }
        }
        if s.Head != nil {
            if s.Head.Packed {
                Art.DrawPacked(dc, Art.HeadMap, mx + (stacked ? shake : 0.0), -24.0 * k, k, 1.0 + m * 0.4, s.HeadFrom, s.Fresh && s.Layers > 3 ? s.HeadFrom + (s.Layers == 4 ? 5 : 3) : 0)
            } else {
                Art.DrawBall(dc, s.Head, 0.0, k, m)
            }
        }
        var hx: Double = mx + shake
        if m < 0.35 {
            Art.Deco(dc, s, Item.Buttons, mx, -11.0 * k)
            Art.Deco(dc, s, Item.TwigL, mx - 17.0, -20.0 * k)
            Art.Deco(dc, s, Item.TwigR, mx + 17.0, -20.0 * k)
            Art.Deco(dc, s, Item.Eyes, hx, -33.0 * k)
            Art.Deco(dc, s, Item.Nose, hx + 4.0, -29.0 * k)
        }
        var n: Int = Art.Hats[s.HatKind].Length
        Art.Deco(dc, s, Item.Scarf, mx, min(-5.0, -21.0 * k))
        Art.Deco(dc, s, Item.Hat, hx, min(-Double(n), -37.0 * k - Double(n)))
        for p in s.Puffs {
            dc.DrawRectangle(Art.FlakeBlue, nil, Rect(Art.Q(p.X), Art.Q(p.Y - 2.0), Art.Cell, Art.Cell))
        }
        for f in s.Flakes {
            var x: Double = Art.Q(f.X)
            var y: Double = Art.Q(f.Y)
            if f.Size > 1.0 {
                dc.DrawRectangle(Art.FlakeBlue, nil, Rect(x - 2.0, y, 6.0, 2.0))
                dc.DrawRectangle(Art.FlakeBlue, nil, Rect(x, y - 2.0, 2.0, 6.0))
                dc.DrawRectangle(Art.White, nil, Rect(x, y, 2.0, 2.0))
            } else {
                dc.DrawRectangle(f.VY > 23.0 ? Art.White : Art.FlakeBlue, nil, Rect(x, y, 2.0, 2.0))
            }
        }
    }

    // 地上的一条雪，摆在窗口上时不超出窗口
    static func Strip(_ s: SnowScene!, _ l: Double, _ right: Double, _ y: Double) -> Rect {
        var l: Double = l
        var right: Double = right
        l = Art.Q(max(l, s.ClipL))
        right = Art.Q(min(right, s.ClipR))
        return Rect(l, y, max(0.0, right - l), Art.Cell)
    }

    // 拍实的雪块；k 是融化时的高度比例，wide 是变宽的比例
    // from 以上的行还没冒出来；from 到 fat 之间是刚冒出来的，左右各胖一格
    static func DrawPacked(_ dc: DrawingContext!, _ map: [String], _ cx: Double, _ bottom: Double, _ k: Double, _ wide: Double, _ from: Int, _ fat: Int) {
        var sh: Int = map.Length
        var sw: Int = map[0].Length
        var h: Int = max(1, Int(round2(Double(sh) * k)))
        var w: Int = Int(round2(Double(sw) * wide / 2.0)) * 2
        var x0: Double = Art.Q(cx - Double(w))
        var y0: Double = Art.Q(bottom) - Double(h) * Art.Cell
        do {
            var j: Int = 0
            while j < h {
                var row: Int = Int((Double(j) + 0.5) * Double(sh) / Double(h))
                if row < from {
                    j += 1
                    continue
                }
                var more: Int = row < fat ? 1 : 0
                var rw: Int = w + more * 2
                do {
                    var i: Int = 0
                    while i < rw {
                        var ch: UInt16 = map[row][Int((Double(i) + 0.5) * Double(sw) / Double(rw))]
                        if ch != chr(".") {
                            dc.DrawRectangle(Art.Tone[Int(ch) - Int(chr("a"))], nil, Rect(x0 + (Double(i - more)) * Art.Cell, y0 + Double(j) * Art.Cell, Art.Cell, Art.Cell))
                        }
                        i += 1
                    }
                }
                j += 1
            }
        }
    }
    // ---------- 雪花球 ----------
    static let MiniMan: [String] = [".KKK.", "KKKKK", ".aab.", ".aab.", "RRRRR", "aaabb", "aaabb", "aabbb"]
    static let Glass: Color = Art.B("#7FA9D6")
    static let Night: Color = Art.B("#2F4A78")
    static let Night2: Color = Art.B("#3C5C92")
    static let Shine: Color = Art.B("#D8ECFB")
    static let Wood: Color = Art.B("#8A5A3C")
    static let WoodDark: Color = Art.B("#6A4029")
    static let WoodLite: Color = Art.B("#A8744F")
    // 包袱：花布裹着雪人，露出两根树枝；落地压扁一下，松开结，摊平
    static let BundleMap: [String] = [".....11........22.....", "....1122......2233....", ".....1222....2233.....", "......11222.2233......", "........112233........", ".........1223.........", ".......12233223.......", ".....112232222333.....", "b.b.11222322223233.b.b", ".bb1122023222202233bb.", "..b1222222222222233b..", "..112202222022220233..", "..112222222222222233..", "..112222022220222233..", "..122022222222222033..", "...12222202222022233..", "....33333333333333...."]
    static let LooseMap: [String] = ["...11..............22...", "..1122....eeff....2233..", "...12222eeeeefff22233...", "..122022222222222022233.", "..112222202222202222233.", "...33333333333333333333."]
    static let FlatMap: [String] = [".11......................22.", "1122222222022222022222222233", ".33333333333333333333333333."]
    static let Touch: Color = Art.B("#01000000")   // 几乎看不见，只用来接住鼠标

    static func DrawBundle(_ dc: DrawingContext!, _ g: SnowGlobe!) {
        var m: [String] = g.Open < 0.16 ? Art.BundleMap : g.Open < 0.27 ? Art.LooseMap : Art.FlatMap
        var squash: Bool = g.Open > 0.0 && g.Open < 0.1
        var n: Int = m.Length
        var y: Int = 0
        do {
            var r: Int = n - 1
            while r >= 0 {
                if squash && (r == 12 || r == 7) {
                    r -= 1
                    continue
                }
                Art.Map(dc, [m[r]], Art.Q(g.Sway * Double(r) / Double(n)), -Double(y) * Art.Cell - 1.0, g.ScarfKind, false)
                y += 1
                r -= 1
            }
        }
    }

    // 盖在雪人上面、接住鼠标的区域
    static func DrawTouch(_ dc: DrawingContext!) {
        dc.DrawRectangle(Art.Touch, nil, Rect(-18.0, -26.0, 36.0, 26.0))
        dc.DrawRectangle(Art.Touch, nil, Rect(-12.0, -50.0, 24.0, 24.0))
    }

    static func DrawGlobe(_ dc: DrawingContext!, _ g: SnowGlobe!) {
        if g.Bundle {
            Art.DrawBundle(dc, g)
            return
        }
        let d: Int = 18
        var x0: Double = -Double(d)
        var y0: Double = -8.0 - Double(d) * Art.Cell + Art.Cell
        do {
            var j: Int = 0
            while j < d {
                do {
                    var i: Int = 0
                    while i < d {
                        if !Art.Inside(i, j, d, d) {
                            i += 1
                            continue
                        }
                        var edge: Bool = !Art.Inside(i - 1, j, d, d) || !Art.Inside(i + 1, j, d, d) || !Art.Inside(i, j - 1, d, d) || !Art.Inside(i, j + 1, d, d)
                        var c: Color = edge ? Art.Glass : j >= d - 4 ? Art.Tone[j == d - 4 ? 0 : 1] : j > 8 ? Art.Night2 : Art.Night
                        dc.DrawRectangle(c, nil, Rect(x0 + Double(i) * Art.Cell, y0 + Double(j) * Art.Cell, Art.Cell, Art.Cell))
                        i += 1
                    }
                }
                j += 1
            }
        }
        do {
            var r: Int = 0
            while r < Art.MiniMan.Length {
                do {
                    var c: Int = 0
                    while c < 5 {
                        var ch: UInt16 = Art.MiniMan[r][c]
                        if ch == chr(".") {
                            c += 1
                            continue
                        }
                        var b: Color = ch == chr("K") ? Art.Pal[chr("K")]! : ch == chr("R") ? Art.Cloth[g.ScarfKind][2] : Art.Tone[Int(ch) - Int(chr("a"))]
                        dc.DrawRectangle(b, nil, Rect(-6.0 + Double(c) * Art.Cell, y0 + (Double(d - 3 - Art.MiniMan.Length + r)) * Art.Cell, Art.Cell, Art.Cell))
                        c += 1
                    }
                }
                r += 1
            }
        }
        do {
            var i: Int = 0
            while i < 9 {
                var a: Double = Double(i) * 2.4 + g.Phase * 0.35
                var fall: Double = fmod((Double(i) * 0.37 + g.Phase * 0.12), 1.0)
                var fx: Int = Int(Double(d / 2) + sin(a) * 6.0)
                var fy: Int = 2 + Int(fall * (Double(d - 6)))
                if Art.Inside(fx - 1, fy, d, d) && Art.Inside(fx + 1, fy, d, d) {
                    dc.DrawRectangle(Art.White, nil, Rect(x0 + Double(fx) * Art.Cell, y0 + Double(fy) * Art.Cell, Art.Cell, Art.Cell))
                }
                i += 1
            }
        }
        dc.DrawRectangle(Art.Shine, nil, Rect(x0 + 4.0 * Art.Cell, y0 + 3.0 * Art.Cell, 2.0 * Art.Cell, Art.Cell))
        dc.DrawRectangle(Art.Shine, nil, Rect(x0 + 3.0 * Art.Cell, y0 + 4.0 * Art.Cell, Art.Cell, 2.0 * Art.Cell))
        dc.DrawRectangle(Art.WoodLite, nil, Rect(-12.0, -8.0, 24.0, 2.0))
        dc.DrawRectangle(Art.Wood, nil, Rect(-14.0, -6.0, 28.0, 4.0))
        dc.DrawRectangle(Art.WoodDark, nil, Rect(-14.0, -2.0, 28.0, 2.0))
    }

    static func Deco(_ dc: DrawingContext!, _ s: SnowScene!, _ it: Item, _ x: Double, _ y: Double) {
        var age: Double = s.Age[it.rawValue]
        if age < 0.0 {
            return
        }
        Art.Map(dc, Art.MapOf(it, s), x, y - (age < 0.1 ? Art.Cell : 0.0), s.ScarfKind, it == Item.TwigR)
    }

    // 像素圆：1 像素描边 + 白色 + 右下角一块阴影
    static func DrawBall(_ dc: DrawingContext!, _ b: Ball!, _ shake: Double, _ k: Double, _ melt: Double) {
        var w: Int = max(1, Int(round2(b.R * (1.0 + melt * 0.4))))
        var h: Int = max(1, Int(round2(b.R * k)))
        var x0: Double = Art.Q(b.X + shake - Double(w))
        var y0: Double = Art.Q((b.Y + b.R) * k) - Double(h) * Art.Cell
        do {
            var j: Int = 0
            while j < h {
                do {
                    var i: Int = 0
                    while i < w {
                        if !Art.Inside(i, j, w, h) {
                            i += 1
                            continue
                        }
                        var edge: Bool = !Art.Inside(i - 1, j, w, h) || !Art.Inside(i + 1, j, w, h) || !Art.Inside(i, j - 1, w, h) || !Art.Inside(i, j + 1, w, h)
                        var u: Double = (Double(i) + 0.5) / Double(w) - 0.42
                        var v: Double = (Double(j) + 0.5) / Double(h) - 0.4
                        var c: Color = edge ? Art.Tone[2] : u * u + v * v > 0.185 ? Art.Tone[1] : Art.Tone[0]
                        dc.DrawRectangle(c, nil, Rect(x0 + Double(i) * Art.Cell, y0 + Double(j) * Art.Cell, Art.Cell, Art.Cell))
                        i += 1
                    }
                }
                j += 1
            }
        }
        if !b.Rolling || w < 5 {
            return
        }
        do {
            var i: Int = 0
            while i < 3 {
                var a: Double = b.Angle + Double(i) * 2.1
                var r: Double = Double(w) * 0.27
                var cx: Int = Int(Double(w) * 0.5 + cos(a) * r)
                var cy: Int = Int(Double(h) * 0.5 + sin(a) * r)
                dc.DrawRectangle(Art.Tone[3], nil, Rect(x0 + Double(cx) * Art.Cell, y0 + Double(cy) * Art.Cell, Art.Cell, Art.Cell))
                i += 1
            }
        }
    }

    static func Inside(_ i: Int, _ j: Int, _ w: Int, _ h: Int) -> Bool {
        var u: Double = (Double(i) + 0.5 - Double(w) / 2.0) / (Double(w) / 2.0 - 0.08)
        var v: Double = (Double(j) + 0.5 - Double(h) / 2.0) / (Double(h) / 2.0 - 0.08)
        return u * u + v * v <= 1.0
    }
    // 每种颜色从亮到暗：刚炸开、亮、主色、快灭了
    static let Sparks: [[Color]] = [[Art.B("#FFF3D6"), Art.B("#FFD84F"), Art.B("#F2A62E"), Art.B("#A8641C")], [Art.B("#FFE3E3"), Art.B("#FF7A7F"), Art.B("#E23B4E"), Art.B("#8E2338")], [Art.B("#DDF3FF"), Art.B("#6FC3FF"), Art.B("#2F86E0"), Art.B("#1E4C94")], [Art.B("#E2FFE9"), Art.B("#74E09A"), Art.B("#2FAE6C"), Art.B("#1D6B4A")], [Art.B("#F6E4FF"), Art.B("#C98BFF"), Art.B("#9350DE"), Art.B("#56308A")], [Art.B("#FFE9DD"), Art.B("#F0A182"), Art.B("#D97757"), Art.B("#8C4630")], [Art.B("#FFE4F0"), Art.B("#FF92BC"), Art.B("#F0607F"), Art.B("#932A4E")], [Art.B("#FFFFFF"), Art.B("#FFFFFF"), Art.B("#DCE6F5"), Art.B("#8FA0BC")]]   // 7 白
    static var CakeInk: [UInt16: Color] = [chr("R"): Art.B("#D8343F"), chr("r"): Art.B("#9C2230"), chr("Y"): Art.B("#F6C343"), chr("y"): Art.B("#C98A1E"), chr("K"): Art.B("#3A1D22"), chr("P"): Art.B("#F07F88")]
    static let CakeMap: [String] = ["RKKRKKRKKRKKr", "PRRRRRRRRRRRr", "YYYYYYYYYYYYy", "PRRRRRYRRRRRr", "PRRRRYYYRRRRr", "PRRRYYYYYRRRr", "PRRRRYYYRRRRr", "PRRRRRYRRRRRr", "YYYYYYYYYYYYy", "rrrrrrrrrrrrr"]
    static let Fuses: [[Int]] = [[6, -11], [7, -12], [8, -12], [9, -11], [9, -10], [9, -9], [10, -8], [11, -8], [12, -8]]
    static let Jag: [Int] = [4, 3, 5, 6, 5, 7, 6, 4, 5, 3, 2, 4, 3]
    static let FuseInk: Color = Art.B("#5B4A3C")

    static func Hash(_ a: Double, _ b: Double) -> Double {
        var v: Double = sin(a * 127.1 + b * 311.7) * 43758.5453
        return v - floor(v)
    }

    // 画在原点：地上的烟花筒，和它上方的天空
    static func DrawShow(_ dc: DrawingContext!, _ w: FireShow!) {
        for s in w.Shells {
            if s.Age < 0.0 {
                Art.DrawRise(dc, s)
            } else {
                Art.DrawBurst(dc, s)
            }
        }
        if w.Box && w.In > 0.0 {
            var k: Double = w.In
            var x: Double = round2(Double(w.Side * 21) * (1.0 - k))
            var y: Double = -10.0 - round2(sin(Double.pi * k) * 5.0) + (w.Kick > 0.07 ? 1.0 : 0.0)
            do {
                var r: Int = 0
                while r < 10 {
                    do {
                        var c: Int = 0
                        while c < 13 {
                            if y + Double(r) >= 0.0 || w.Burnt && r < Art.Jag[c] {
                                c += 1
                                continue
                            }
                            var dark: Int = r < Art.Jag[c] + 1 || c == 12 || r == 9 ? 2 : (r * 5 + c * 3) % 7 == 0 ? 1 : 0
                            var ink: Color = w.Burnt ? Art.SmokeInk[dark] : Art.CakeInk[Art.CakeMap[r][c]]!
                            Art.Box(dc, ink, x - 6.0 + Double(c), y + Double(r), 1.0, 1.0)
                            c += 1
                        }
                    }
                    r += 1
                }
            }
            var n: Int = Int(ceil(w.Fuse * 9.0))
            do {
                var i: Int = 0
                while i < n {
                    Art.Box(dc, Art.FuseInk, w.Side > 0 ? x + Double(Art.Fuses[i][0]) : x - Double(Art.Fuses[i][0]), y + 10.0 + Double(Art.Fuses[i][1]), 1.0, 1.0)
                    i += 1
                }
            }
            if w.Lit && n > 0 {
                Art.DrawFizz(dc, x + Double(w.Side * Art.Fuses[n - 1][0]), y + 10.0 + Double(Art.Fuses[n - 1][1]), w.T)
            }
            if w.Kick > 0.0 {
                do {
                    var i: Int = 0
                    while i < 5 {
                        Art.Box(dc, Art.Sparks[0][i % 3], x - 3.0 + floor(Art.Hash(Double(i), 3.0) * 7.0), y - 1.0 - floor(Art.Hash(Double(i), 9.0) * 5.0), 1.0, 1.0)
                        i += 1
                    }
                }
            }
        }
        if w.Ash > 0.0 {
            Art.DrawAsh(dc, w)
        }
        if w.Blast >= 0.0 {
            Art.DrawBlast(dc, w.Blast)
        }
        if w.Out >= 0.0 {
            Art.DrawPuff(dc, min(5, Int(w.Out / 0.075)), 0.0)
        }
    }

    // 引线头上滋滋冒的火花
    static func DrawFizz(_ dc: DrawingContext!, _ x: Double, _ y: Double, _ t: Double) {
        var f: Int = Int(t * 16.0)
        Art.Box(dc, Art.Sparks[0][1], x - 1.0, y, 3.0, 1.0)
        Art.Box(dc, Art.Sparks[0][1], x, y - 1.0, 1.0, 3.0)
        Art.Box(dc, Art.Sparks[0][0], x, y, 1.0, 1.0)
        do {
            var i: Int = 0
            while i < 5 {
                var a: Double = Art.Hash(Double(f), Double(i)) * 6.28
                var r: Double = 2.0 + floor(Art.Hash(Double(i), Double(f)) * 3.0)
                Art.Box(dc, Art.Sparks[0][1 + i % 2], x + round2(cos(a) * r), y + round2(sin(a) * r), 1.0, 1.0)
                i += 1
            }
        }
    }

    // 窜上去：越往上越慢，身后拖一道火星
    static func DrawRise(_ dc: DrawingContext!, _ s: Rocket!) {
        do {
            var i: Int = 9
            while i >= 0 {
                var k: Double = (s.T - Double(i) * 0.022) / s.Rise
                if k < 0.0 {
                    i -= 1
                    continue
                }
                var e: Double = 1.0 - (1.0 - k) * (1.0 - k)
                var wob: Double = sin(k * 14.0 + Double(s.Hue)) * (i > 0 ? 1.0 : 0.6)
                var x: Double = round2(s.X * e / Art.Cell + wob * 0.6)
                var y: Double = round2((-20.0 + (s.Y + 20.0) * e) / Art.Cell) + (i > 5 ? Double(i - 5) : 0.0)
                if i > 3 && Art.Hash(Double(i), Double(Int(s.T * 20.0))) < 0.4 {
                    i -= 1
                    continue
                }
                Art.Box(dc, Art.Sparks[i == 0 ? 7 : 0][min(3, i / 3)], x, y, 1.0, i == 0 ? 2.0 : 1.0)
                i -= 1
            }
        }
    }

    static func DrawBurst(_ dc: DrawingContext!, _ s: Rocket!) {
        var cx: Double = round2(s.X / Art.Cell)
        var cy: Double = round2(s.Y / Art.Cell)
        var t: Double = s.Age
        if t < 0.1 {
            var r: Int = t < 0.05 ? 3 : 5
            Art.Box(dc, Art.White, cx - Double(r), cy, Double(r * 2 + 1), 1.0)
            Art.Box(dc, Art.White, cx, cy - Double(r), 1.0, Double(r * 2 + 1))
            Art.Box(dc, Art.White, cx - 2.0, cy - 2.0, 5.0, 5.0)
            Art.Box(dc, Art.White, cx - 3.0, cy - 1.0, 7.0, 3.0)
            Art.Box(dc, Art.White, cx - 1.0, cy - 3.0, 3.0, 7.0)
        }
        var tail: Int = s.Shape ? 1 : s.Kind == Rocket.Willow ? 7 : s.Kind == Rocket.Ball ? 4 : 2
        var step: Double = s.Kind == Rocket.Willow ? 0.07 : 0.045
        do {
            var j: Int = tail - 1
            while j >= 0 {
                do {
                    var i: Int = 0
                    while i < s.Motes.Count {
                        var m: Mote! = s.Motes[i]
                        var u: Double = t - m.Late - Double(j) * step
                        if u < 0.0 {
                            i += 1
                            continue
                        }
                        var k: Double = u / (s.Life - m.Late)
                        var x: Double
                        var y: Double
                        if s.Shape {
                            var e: Double = 1.0 - exp(-9.0 * u)
                            var hold: Double = s.Life - 1.1
                            var fall: Double = max(0.0, u - hold - Art.Hash(Double(i), 5.0) * 0.35)
                            x = m.DX * e + (Art.Hash(Double(i), 2.0) - 0.5) * fall * 7.0
                            y = m.DY * e + 9.0 * fall * fall + (fmod(u, 0.9) < 0.45 ? 0.0 : 0.0)
                            k = u < 0.12 ? 0.04 : fall > 0.0 ? 0.6 + fall * 0.7 : Art.Hash(Double(i), Double(Int(u * 7.0))) < 0.1 ? 0.04 : 0.3
                        } else {
                            var drag: Double = s.Kind == Rocket.Willow ? 2.6 : 4.2
                            var e: Double = 1.0 - exp(-drag * u)
                            x = m.DX * e
                            y = m.DY * e + (s.Kind == Rocket.Willow ? 5.2 : 3.2) * u * u
                            k += Double(j) * 0.11
                        }
                        if k >= 1.0 {
                            i += 1
                            continue
                        }
                        if k > 0.62 && Art.Hash(Double(i), Double(Int(t * 14.0) + j)) < (k - 0.62) * 2.2 {
                            i += 1
                            continue   // 快灭的时候一闪一闪
                        }
                        var tone: Int = k < 0.07 ? 0 : k < 0.34 ? 1 : k < 0.68 ? 2 : 3
                        if s.Kind == Rocket.Ring && k > 0.55 && Art.Hash(Double(i), Double(Int(t * 12.0))) > 0.7 {
                            tone = 0
                        }
                        if cy + round2(y) >= -1.0 {
                            i += 1
                            continue
                        }
                        var big: Int = j == 0 && k < (s.Shape ? 0.72 : 0.6) ? 2 : 1   // 火星头两格大，快灭时缩成一格
                        Art.Box(dc, Art.Sparks[m.Hue][tone], cx + round2(x), cy + round2(y), Double(big), Double(big))
                        i += 1
                    }
                }
                j -= 1
            }
        }
    }

    // 贴脸炸开：一团尖角的火光，再散成黑烟
    static func DrawBlast(_ dc: DrawingContext!, _ t: Double) {
        var n: Int = Int(t / 0.06)
        if n > 4 {
            return
        }
        var size: [Double] = [12.0, 21.0, 24.0, 22.0, 17.0]
        do {
            var pass: Int = 0
            while pass < 4 {
                var r: Double = size[n] * (1.0 - Double(pass) * 0.24) - Double(n)
                if r <= 1.0 {
                    pass += 1
                    continue
                }
                var b: Color = pass == 0 ? Art.Flame[chr("r")]! : pass == 1 ? Art.Flame[chr("o")]! : pass == 2 ? Art.Flame[chr("y")]! : Art.Flame[chr("w")]!
                do {
                    var y: Int = -25
                    while y <= 25 {
                        var from: Int = 99
                        var to: Int = -99
                        do {
                            var x: Int = -25
                            while x <= 25 {
                                var a: Double = atan2(Double(y), Double(x))
                                var edge: Double = r * (0.78 + 0.22 * cos(a * 9.0 + Double(n)))
                                if Double(x * x + y * y) <= edge * edge {
                                    from = min(from, x)
                                    to = max(to, x)
                                }
                                x += 1
                            }
                        }
                        if to >= from && y - 9 < 0 {
                            Art.Box(dc, b, Double(from), Double(y - 9), Double(to - from + 1), 1.0)
                        }
                        y += 1
                    }
                }
                pass += 1
            }
        }
    }
    // 抖下来的灰，在脚两边堆成两小堆
    static let AshL: [String] = [".....#....", "...##+#...", ".#+####+#."]
    static let AshR: [String] = ["..........", "....#+....", "..+####+.."]

    static func DrawAsh(_ dc: DrawingContext!, _ w: FireShow!) {
        var x: Double = round2((w.AshX - w.X) / Art.Cell)
        do {
            var side: Int = 0
            while side < 2 {
                var m: [String] = side == 0 ? Art.AshL : Art.AshR
                do {
                    var r: Int = 0
                    while r < 3 {
                        do {
                            var c: Int = 0
                            while c < 10 {
                                if m[r][c] != chr(".") && w.Ash > (Double(2 - r)) * 0.3 + abs(Double(c) - 4.5) * 0.07 {
                                    Art.Box(dc, Art.SmokeInk[m[r][c] == chr("+") ? 1 : 0], x + (side == 0 ? -17.0 : 7.0) + Double(c), Double(r - 3), 1.0, 1.0)
                                }
                                c += 1
                            }
                        }
                        r += 1
                    }
                }
                side += 1
            }
        }
    }
    // 身上还剩一部分灰：干净的画一遍，再把没抖掉的那几块盖上去。眼睛整只一起变
    static var grimy: Bool = false
    static var soot: BitmapSource! = BitmapSource(80, 80)

    static func Dirty(_ x: Int, _ y: Int, _ grime: Double) -> Bool {
        if x < -15 || x > 14 || y < -30 || y > -1 {
            return false
        }
        var eye: Bool = y >= -16 && y < -10 && (x >= -8 && x < -2 || x >= 2 && x < 8)
        return (eye ? 0.5 : Art.Stain(x, y)) < grime
    }

    // 哪里的灰先掉（大的先掉）：一团一团的，不规则
    static func Stain(_ x: Int, _ y: Int) -> Double {
        var u: Double = (Double(x + 100)) / 4.5
        var v: Double = (Double(y + 100)) / 3.7
        var i: Double = floor(u)
        var j: Double = floor(v)
        var a: Double = u - i
        var b: Double = v - j
        a = a * a * (3.0 - 2.0 * a)
        b = b * b * (3.0 - 2.0 * b)
        var up: Double = Art.Hash(i, j) * (1.0 - a) + Art.Hash(i + 1.0, j) * a
        var dn: Double = Art.Hash(i, j + 1.0) * (1.0 - a) + Art.Hash(i + 1.0, j + 1.0) * a
        var n: Double = up * (1.0 - b) + dn * b
        return max(0.03, min(0.97, n * 0.88 + Art.Hash(Double(x), Double(y)) * 0.12))
    }

    static func DrawGrimy(_ dc: DrawingContext!, _ s: Sprite!, _ p: Pet!) {
        Art.grimy = true
        if p.Grime >= 1.0 {
            Art.DrawFigure(dc, s.Black, p)
        } else {
            Art.grimy = false
            Art.DrawFigure(dc, s, p)
            Art.grimy = true
            Art.Render(Art.soot, 80.0, 120.0, { (d: DrawingContext) -> Void in Art.DrawFigure(d, s.Black, p) })
            var lean: Double = round2(p.Lean)   // 先画到小图上，把已经掉了灰的格子擦掉
            Mac.Keep(Art.soot, { (i: Int, j: Int) -> Bool in Art.Dirty(i - 40 - Int(lean), j - 60, p.Grime) })
            dc.DrawImage(Art.soot, Rect(-80.0, -120.0, 160.0, 160.0))
        }
        Art.grimy = false
    }
    // 吓得紧紧闭上：小小的 > <，跟平时的眼睛差不多大。刚闭上时先是条线，使劲那一下往中间挤一格
    static let Scared: [[String]] = [["...", "###", "..."], ["##.", ".##", "##."]]

    static func DrawScared(_ dc: DrawingContext!, _ s: Sprite!, _ p: Pet!) {
        for e in s.Eyes.Rects {
            var left: Bool = e.X < 0.0
            var x: Double = round2(e.X / Art.Cell) - (left ? 0.0 : 1.0)
            var y: Double = round2(e.Y / Art.Cell) + 1.0
            if p.Squeeze == 4 && left == (p.BedSide < 0) {
                Art.Box(dc, s.Eyes.Fills[0], left ? x : x + 1.0, y, 2.0, 2.0)
                continue
            }
            if p.Squeeze == 3 {
                x += left ? 1.0 : -1.0
            }
            var m: [String] = Art.Scared[p.Squeeze == 1 ? 0 : 1]
            do {
                var r: Int = 0
                while r < 3 {
                    do {
                        var c: Int = 0
                        while c < 3 {
                            if m[r][left ? c : 2 - c] == chr("#") {
                                Art.Box(dc, s.Eyes.Fills[0], x + Double(c), y + Double(r), 1.0, 1.0)
                            }
                            c += 1
                        }
                    }
                    r += 1
                }
            }
        }
    }
    // 哆嗦那一阵，头两边各迸两道斜线
    static let Pale: Color = Art.B("#E8EEF6")

    static func DrawShiver(_ dc: DrawingContext!, _ p: Pet!) {
        if !p.Shaky {
            return
        }
        var f: Int = Int(p.Shiver / 0.1) % 2
        for d in [-1, 1] {
            var o: Double = d < 0 ? -1.0 : 0.0
            do {
                var i: Int = 0
                while i < 3 {
                    Art.Box(dc, Art.Pale, Double(d * (11 + f + i)) + o, Double(-21 - i), 1.0, 1.0)
                    i += 1
                }
            }
            do {
                var i: Int = 0
                while i < 2 {
                    Art.Box(dc, Art.Pale, Double(d * (13 + f + i)) + o, -18.0, 1.0, 1.0)
                    i += 1
                }
            }
        }
    }
    // 头顶的大问号：从头顶弹出来，拉长、压扁、站稳，然后跟着脑袋左右晃
    static let WonderMap: [String] = ["..yyyyy..", ".wwyyyyy.", "wwyyyyyyo", "wyo..yyyo", ".o...yyyo", "....yyyo.", "...yyyo..", "...yyo...", "...yyo...", "....o....", "...wy....", "...yyo...", "....o...."]
    static let WonderShade: Color = Art.B("#D98A1F")
    static let WonderLight: Color = Art.B("#FFF0B0")
    static let WonderInk: Color = Art.B("#FFC93C")

    static func DrawWonder(_ dc: DrawingContext!, _ p: Pet!) {
        var t: Double = p.Wonder
        var low: Double = p.Hat >= 0 ? -29.0 : -18.0
        var h: Int = Art.WonderMap.Length
        var from: Int = t < 0.06 ? 10 : t < 0.12 ? 5 : 0   // 先是一个点，再长出弯钩
        var up: Double = t < 0.12 ? 0.0 : t < 0.2 ? 3.0 : t < 0.27 ? -1.0 : t < 0.34 ? 1.0 : 0.0
        var sway: Double = t < 0.4 ? 0.0 : sin((t - 0.4) * 7.0)
        if t > 0.12 && t < 0.32 {
            for d in [-1, 1] {
                do {
                    var i: Int = 0
                    while i < 2 {
                        var r: Double = 8.0 + floor((t - 0.12) / 0.07) + Double(i)
                        Art.Box(dc, Art.WonderInk, Double(d) * r, low - 7.0 - Double(i) - up, 1.0, 1.0)
                        Art.Box(dc, Art.WonderInk, Double(d) * r, low - 2.0 - up, 1.0, 1.0)
                        i += 1
                    }
                }
            }
        }
        do {
            var pass: Int = 0
            while pass < 2 {
                do {
                    var r: Int = from
                    while r < h {
                        do {
                            var c: Int = 0
                            while c < 9 {
                                var ch: UInt16 = Art.WonderMap[r][c]
                                if ch == chr(".") {
                                    c += 1
                                    continue
                                }
                                var x: Double = Double(c - 4) + round2(sway * (Double(h - 1 - r)) / 6.5)
                                var y: Double = low - Double(h) + Double(r) - up + (r > 9 ? up * 0.67 : 0.0)
                                y = round2(y)
                                if pass == 0 {
                                    Art.Box(dc, Art.AskEdge, x - 1.0, y, 3.0, 1.0)
                                    Art.Box(dc, Art.AskEdge, x, y - 1.0, 1.0, 3.0)
                                } else {
                                    Art.Box(dc, ch == chr("w") ? Art.WonderLight : ch == chr("o") ? Art.WonderShade : Art.WonderInk, x, y, 1.0, 1.0)
                                }
                                c += 1
                            }
                        }
                        r += 1
                    }
                }
                pass += 1
            }
        }
    }

    // 点火用的树枝，头上一小团火
    static func DrawMatch(_ dc: DrawingContext!, _ s0: Sprite!, _ p: Pet!) {
        var s: Int = p.BedSide
        if p.ArmOut > 0.0 {
            var end: Double = Art.Q(p.ArmOut)
            var y: Double = -22.0
            Art.Line(dc, Art.Twig, Double(s) * (end - 2.0), y + 4.0 + p.Quake, Double(s) * p.MatchX, p.MatchY)
            Art.Side(dc, s0.Body.Fills[0], -s, 8.0, y, end - 14.0, 6.0)
            Art.Side(dc, s0.Body.Fills[1], -s, 8.0, y + 6.0, end - 14.0, 2.0)
            Art.Side(dc, s0.Body.Fills[0], -s, end - 6.0, y + p.Quake, 6.0, 6.0)
            Art.Side(dc, s0.Body.Fills[1], -s, end - 6.0, y + 6.0 + p.Quake, 6.0, 2.0)
        } else {
            Art.Line(dc, Art.Twig, Double(s * 20), Art.Hold(p), Double(s) * p.MatchX, p.MatchY)
        }
        var m: [String] = Art.LowFires[Int(p.FireT * 9.0) % 2]
        Art.Sprite1(dc, m, round2(Double(s) * p.MatchX / Art.Cell) - 1.0, round2(p.MatchY / Art.Cell) - 3.0)
    }
}

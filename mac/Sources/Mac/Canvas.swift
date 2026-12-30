import CoreGraphics
import Foundation

struct Color: Equatable {
    var a: UInt8 = 0, r: UInt8 = 0, g: UInt8 = 0, b: UInt8 = 0
    var R: Int { Int(r) }
    var G: Int { Int(g) }
    var B: Int { Int(b) }

    static func FromArgb(_ v: Int) -> Color { Color(a: UInt8(v >> 24 & 255), r: UInt8(v >> 16 & 255), g: UInt8(v >> 8 & 255), b: UInt8(v & 255)) }
    static func FromRgb(_ r: Int, _ g: Int, _ b: Int) -> Color { Color(a: 255, r: UInt8(r), g: UInt8(g), b: UInt8(b)) }
    static func FromArgb(_ r: Int, _ g: Int, _ b: Int) -> Color { FromRgb(r, g, b) }

    /// `#RRGGBB` 或 `#AARRGGBB`。
    init?(hex: String) {
        guard hex.hasPrefix("#"), hex.count == 7 || hex.count == 9, let v = Int(hex.dropFirst(), radix: 16) else { return nil }
        self = Color.FromArgb(hex.count == 7 ? v | 0xFF00_0000 : v)
    }
    init(a: UInt8 = 0, r: UInt8 = 0, g: UInt8 = 0, b: UInt8 = 0) { self.a = a; self.r = r; self.g = g; self.b = b }

    var premultiplied: UInt32 {
        func m(_ c: UInt8) -> UInt32 { (UInt32(c) * UInt32(a) + 127) / 255 }
        return UInt32(a) << 24 | m(r) << 16 | m(g) << 8 | m(b)
    }

    func GetHue() -> Double {
        let hi = max(R, G, B), lo = min(R, G, B), d = Double(hi - lo)
        if d == 0 { return 0 }
        let h = hi == R ? Double(G - B) / d : hi == G ? Double(B - R) / d + 2 : Double(R - G) / d + 4
        return h < 0 ? h * 60 + 360 : h * 60
    }
}
enum Colors { static let White = Color.FromRgb(255, 255, 255) }

struct Rect: Equatable {
    var X = 0.0, Y = 0.0, Width = 0.0, Height = 0.0
    init() {}
    init(_ x: Double, _ y: Double, _ w: Double, _ h: Double) { X = x; Y = y; Width = w; Height = h }
    var Left: Double { X }
    var Top: Double { Y }
    var Right: Double { X + Width }
    var Bottom: Double { Y + Height }
    func union(_ o: Rect) -> Rect {
        let l = min(X, o.X), t = min(Y, o.Y)
        return Rect(l, t, max(Right, o.Right) - l, max(Bottom, o.Bottom) - t)
    }
}
struct Point: Equatable {
    var X = 0, Y = 0
    init() {}
    init(_ x: Int, _ y: Int) { X = x; Y = y }
}
struct Rectangle: Equatable {
    var X = 0, Y = 0, Width = 0, Height = 0
    init() {}
    init(_ x: Int, _ y: Int, _ w: Int, _ h: Int) { X = x; Y = y; Width = w; Height = h }
    var Right: Int { X + Width }
    var Bottom: Int { Y + Height }
    func Contains(_ p: Point) -> Bool { p.X >= X && p.X < Right && p.Y >= Y && p.Y < Bottom }
}

/// 一张小图，预乘 ARGB。
final class BitmapSource: Obj {
    let PixelWidth, PixelHeight: Int
    var px: [UInt32]
    var Px: [Int] { px.map(Int.init) }

    init(_ w: Int, _ h: Int) { PixelWidth = w; PixelHeight = h; px = Array(repeating: 0, count: w * h) }
    init(_ w: Int, _ px: [UInt32]) { PixelWidth = w; PixelHeight = px.count / w; self.px = px }

    func clear() { px.withUnsafeMutableBufferPointer { $0.update(repeating: 0) } }

    var image: CGImage? {
        let data = px.withUnsafeBytes { Data($0) }
        guard let provider = CGDataProvider(data: data as CFData) else { return nil }
        let info = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)
        return CGImage(width: PixelWidth, height: PixelHeight, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: PixelWidth * 4,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: info, provider: provider, decode: nil,
                       shouldInterpolate: false, intent: .defaultIntent)
    }
}

struct TranslateTransform { let x, y: Double; init(_ x: Double, _ y: Double) { self.x = x; self.y = y } }
struct RectangleGeometry { let r: Rect; init(_ r: Rect) { self.r = r } }

/// 画笔：每个像素是 2×2 个单位（`Art.Cell`），y 向下。
final class DrawingContext {
    private struct State { var tx, ty: Double; var x0, y0, x1, y1: Int }
    private let to: BitmapSource
    private var now: State
    private var saved: [State] = []

    init(_ to: BitmapSource, _ ox: Double, _ oy: Double) {
        self.to = to
        now = State(tx: ox, ty: oy, x0: 0, y0: 0, x1: to.PixelWidth, y1: to.PixelHeight)
    }

    func PushTransform(_ t: TranslateTransform) { saved.append(now); now.tx += t.x; now.ty += t.y }
    func PushClip(_ g: RectangleGeometry) { saved.append(now); now = covered(g.r) }
    func Pop() { now = saved.removeLast() }

    // 像素中心落在矩形里才算盖住，和 WPF 关掉抗锯齿一样
    @inline(__always) private func edge(_ v: Double, _ limit: Int) -> Int { Int(max(0, min(Double(limit), (v / 2 - 0.5).rounded(.up)))) }
    private func covered(_ r: Rect) -> State {
        var s = now
        s.x0 = max(now.x0, edge(r.X + now.tx, to.PixelWidth)); s.x1 = min(now.x1, edge(r.Right + now.tx, to.PixelWidth))
        s.y0 = max(now.y0, edge(r.Y + now.ty, to.PixelHeight)); s.y1 = min(now.y1, edge(r.Bottom + now.ty, to.PixelHeight))
        return s
    }

    @inline(__always) private func blend(_ src: UInt32, _ i: Int) {
        let a = src >> 24
        if a == 255 { to.px[i] = src; return }
        if a == 0 { return }
        let d = to.px[i], k = 255 - a
        func ch(_ s: UInt32) -> UInt32 { min(255, (src >> s & 255) + ((d >> s & 255) * k + 127) / 255) << s }
        to.px[i] = ch(24) | ch(16) | ch(8) | ch(0)
    }

    func DrawRectangle(_ c: Color, _ pen: Any!, _ r: Rect) {
        let p = covered(r), src = c.premultiplied
        guard p.x0 < p.x1, p.y0 < p.y1 else { return }
        for y in p.y0..<p.y1 { for x in p.x0..<p.x1 { blend(src, y * to.PixelWidth + x) } }
    }

    /// 原样贴一张同样格子大小的图，只看 r 的左上角。
    func DrawImage(_ b: BitmapSource!, _ r: Rect) {
        let dx = Int(((r.X + now.tx) / 2).rounded()), dy = Int(((r.Y + now.ty) / 2).rounded())
        for j in 0..<b.PixelHeight where j + dy >= now.y0 && j + dy < now.y1 {
            for i in 0..<b.PixelWidth where i + dx >= now.x0 && i + dx < now.x1 {
                blend(b.px[j * b.PixelWidth + i], (j + dy) * to.PixelWidth + i + dx)
            }
        }
    }
}

extension Art {
    static func B(_ hex: String) -> Color { Color(hex: hex)! }

    static func Mix(_ a: Color, _ b: Color, _ k: Double) -> Color {
        func m(_ x: Int, _ y: Int) -> Int { Int(Double(x) + Double(y - x) * k) }
        return Color.FromRgb(m(a.R, b.R), m(a.G, b.G), m(a.B, b.B))
    }

    /// (ox, oy) 是原点在画布里的位置（单位）。
    static func Render(_ to: BitmapSource!, _ ox: Double, _ oy: Double, _ paint: ((DrawingContext) -> Void)!) {
        to.clear()
        paint(DrawingContext(to, ox, oy))
    }

    /// 翻跟头：绕 (cx, cy) 逐像素旋转，不混色。斜着转时先把轮廓补圆滑放大四倍再取样。
    static func Rotate(_ src: BitmapSource!, _ degrees: Int, _ cx: Double, _ cy: Double) -> BitmapSource! {
        if degrees == 0 { return src }
        let w = src.PixelWidth, h = src.PixelHeight, n = degrees % 90 == 0 ? 1 : 4
        let a = n == 1 ? src.px : twice(twice(src.px, w), w * 2)
        let out = BitmapSource(w, h)
        let t = Double(degrees) * .pi / 180, c = cos(t), s = sin(t), k = Double(n)
        for y in 0..<h {
            for x in 0..<w {
                let dx = Double(x) + 0.5 - cx, dy = Double(y) + 0.5 - cy
                let sx = Int(((cx + dx * c + dy * s) * k).rounded(.down)), sy = Int(((cy - dx * s + dy * c) * k).rounded(.down))
                if sx >= 0, sx < w * n, sy >= 0, sy < h * n { out.px[y * w + x] = a[sy * w * n + sx] }
            }
        }
        return out
    }

    /// 放大两倍，斜边按邻居补角（Scale2x），只用原有的颜色。
    private static func twice(_ a: [UInt32], _ w: Int) -> [UInt32] {
        let h = a.count / w
        var b = [UInt32](repeating: 0, count: a.count * 4)
        for y in 0..<h {
            for x in 0..<w {
                let i = y * w + x, c = a[i], o = y * 4 * w + x * 2, q = o + w * 2
                let up = y > 0 ? a[i - w] : 0, dn = y < h - 1 ? a[i + w] : 0, lf = x > 0 ? a[i - 1] : 0, rt = x < w - 1 ? a[i + 1] : 0
                let mix = up != dn && lf != rt
                b[o] = mix && lf == up ? lf : c; b[o + 1] = mix && up == rt ? rt : c
                b[q] = mix && lf == dn ? lf : c; b[q + 1] = mix && dn == rt ? rt : c
            }
        }
        return b
    }

    /// 以 (cx, cy) 为中心缩放，每格只取原图一个像素。
    static func Stretch(_ src: BitmapSource!, _ kx: Double, _ ky: Double, _ cx: Double, _ cy: Double) -> BitmapSource! {
        let w = src.PixelWidth, h = src.PixelHeight, out = BitmapSource(w, h)
        for y in 0..<h {
            let sy = Int((cy + (Double(y) + 0.5 - cy) / ky).rounded(.down))
            guard sy >= 0, sy < h else { continue }
            for x in 0..<w {
                let sx = Int((cx + (Double(x) + 0.5 - cx) / kx).rounded(.down))
                if sx >= 0, sx < w { out.px[y * w + x] = src.px[sy * w + sx] }
            }
        }
        return out
    }

    static func LowestRow(_ b: BitmapSource!) -> Int { b.px.lastIndex { $0 != 0 }.map { $0 / b.PixelWidth } ?? b.PixelHeight - 1 }

    /// 自己画的时间牌子。Mac 上截屏要“屏幕录制”权限，所以不截，总是用画的。
    static func FakeClock(_ now: DateTime) -> BitmapSource {
        let w = 26, b = BitmapSource(w, 10)
        for i in b.px.indices { b.px[i] = 0xFF20_242C }
        for (d, at) in zip([now.Hour / 10, now.Hour % 10, now.Minute / 10, now.Minute % 10], [2, 7, 15, 20]) {
            for r in 0..<6 { for c in 0..<4 where Digits[d][r][c] == chr("#") { b.px[(2 + r) * w + at + c] = 0xFFFF_FFFF } }
        }
        for r in [3, 6] { b.px[r * w + 12] = 0xFFFF_FFFF; b.px[r * w + 13] = 0xFFFF_FFFF }
        return b
    }
}

// ---------- 小人的造型 ----------
final class Part: Obj {
    let Name: String
    var Rects: [Rect] = [], Fills: [Color] = []
    var Box = Rect()
    init(_ name: String) { Name = name }
    func Draw(_ dc: DrawingContext!) { for i in Rects.indices { dc.DrawRectangle(Fills[i], nil, Rects[i]) } }
    func add(_ r: Rect, _ c: Color) { Rects.append(r); Fills.append(c) }
}

struct SpriteError: LocalizedError {
    let errorDescription: String?
    init(_ text: String) { errorDescription = text }
}

/// 读取 pet.svg：每个带 id 的 <g> 是一个可以单独动的部件（只支持 <rect>）。原点在两脚中间的地面上。
final class Sprite: Obj {
    private(set) var Body: Part!, ArmL: Part!, ArmR: Part!, Eyes: Part!
    private(set) var Feet: [Part] = [], Others: [Part] = []
    private var burnt: Sprite?
    /// 被炸黑的样子：身上全是灰，只剩两只白眼睛。
    var Black: Sprite { if let b = burnt { return b }; let b = Sprite(burning: self); burnt = b; return b }

    init(data: Data) throws {
        super.init()
        let doc = try XMLDocument(data: data, options: .nodeLoadExternalEntitiesNever)
        let view = (doc.rootElement()?.attribute(forName: "viewBox")?.stringValue ?? "").split { " ,\n\t".contains($0) }.compactMap { Double($0) }
        guard view.count == 4 else { throw SpriteError("pet.svg 缺少 viewBox") }
        var parts: [Part] = []
        for case let rect as XMLElement in try doc.nodes(forXPath: "//*[local-name()='rect']") {
            var id = "", fill = "", node: XMLNode? = rect
            while let e = node as? XMLElement {
                if id.isEmpty, e.localName == "g" { id = e.attribute(forName: "id")?.stringValue ?? "" }
                if fill.isEmpty { fill = e.attribute(forName: "fill")?.stringValue ?? "" }
                node = e.parent
            }
            func num(_ key: String) throws -> Double {
                guard let s = rect.attribute(forName: key)?.stringValue, !s.isEmpty else { return 0 }
                guard let v = Double(s) else { throw SpriteError("pet.svg 里的 \(key)=\"\(s)\" 不是数字") }
                return v
            }
            guard let c = Color(hex: fill.isEmpty ? "#000000" : fill) else { throw SpriteError("pet.svg 里的颜色 \"\(fill)\" 请写成 #RRGGBB") }
            let r = Rect(try num("x") - view[0] - view[2] / 2, try num("y") - view[1] - view[3], try num("width"), try num("height"))
            if let p = parts.first(where: { $0.Name == id }) { p.Box = p.Box.union(r); p.add(r, c) } else {
                let p = Part(id); p.Box = r; p.add(r, c); parts.append(p)
            }
        }
        for p in parts {
            switch p.Name {
            case "body": Body = p
            case "arm-left": ArmL = p
            case "arm-right": ArmR = p
            case "eyes": Eyes = p
            case let n where n.hasPrefix("foot"): Feet.append(p)
            default: Others.append(p)
            }
        }
        guard Body != nil else { throw SpriteError("pet.svg 里没有 id=\"body\" 的分组") }
        // 平涂两个色阶：下沿和右侧暗，中间两只脚暗（当作后脚）
        let b = Body.Box, dark = Art.Mix(Body.Fills[0], Color.FromRgb(90, 50, 40), 0.25)
        Body.add(Rect(b.X, b.Bottom - 2, b.Width, 2), dark)
        Body.add(Rect(b.Right - 2, b.Y + 2, 2, b.Height - 2), dark)
        for a in [ArmL, ArmR].compactMap({ $0 }) { a.add(Rect(a.Box.X, a.Box.Bottom - 2, a.Box.Width, 2), dark) }
        for f in Feet.dropFirst().dropLast() { f.add(f.Box, dark) }
    }

    private init(burning s: Sprite) {
        super.init()
        func burn(_ p: Part) -> Part {
            let n = Part(p.Name); n.Box = p.Box
            for (r, c) in zip(p.Rects, p.Fills) { n.add(r, Art.Mix(c, Color.FromRgb(40, 38, 46), 0.84)) }
            return n
        }
        Body = burn(s.Body); ArmL = s.ArmL.map(burn); ArmR = s.ArmR.map(burn)
        Feet = s.Feet.map(burn); Others = s.Others.map(burn)
        if let e = s.Eyes { Eyes = Part(e.Name); Eyes.Box = e.Box; for r in e.Rects { Eyes.add(r, Colors.White) } }
        burnt = nil
    }
}

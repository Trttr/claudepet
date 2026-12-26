import AppKit
import CoreText

/// 像素字体。中文和没有自带字形的字用它画，一个字格正好一个像素。
enum PixelFont {
    static let normal = load("fusion-pixel-12px-proportional-zh_hans", 12)
    static var folder = Bundle.main.resourceURL   // 测试时换成 Resources 文件夹

    private static func load(_ name: String, _ size: CGFloat) -> CTFont {
        if let u = folder?.appendingPathComponent(name + ".ttf"), let p = CGDataProvider(url: u as CFURL), let f = CGFont(p) {
            return CTFontCreateWithGraphicsFont(f, size, nil, nil)
        }
        return CTFontCreateUIFontForLanguage(.system, size, nil)!
    }

    struct Mask { let wide, w, h: Int; let on: [Bool] }
    private static var seen: [String: Mask] = [:]

    /// 一行字的点阵，基线在第 h - 4 行。
    static func mask(_ s: String, _ font: CTFont) -> Mask {
        let size = Int(CTFontGetSize(font)), key = "\(size)|\(s)"
        if let m = seen[key] { return m }
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: s, attributes: [kCTFontAttributeName as NSAttributedString.Key: font, kCTForegroundColorFromContextAttributeName as NSAttributedString.Key: true]))
        let wide = Int(CTLineGetTypographicBounds(line, nil, nil, nil).rounded(.up)), w = wide + 4, h = size + 6
        var bytes = [UInt8](repeating: 0, count: w * h)
        bytes.withUnsafeMutableBytes {
            let c = CGContext(data: $0.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)!
            c.setAllowsAntialiasing(false); c.setShouldAntialias(false); c.setShouldSmoothFonts(false)
            c.setShouldSubpixelPositionFonts(false); c.setShouldSubpixelQuantizeFonts(false)
            c.setFillColor(gray: 1, alpha: 1)
            c.textPosition = CGPoint(x: 0, y: 4)
            CTLineDraw(line, c)
        }
        let m = Mask(wide: wide, w: w, h: h, on: bytes.map { $0 > 127 })
        if seen.count > 800 { seen.removeAll() }
        seen[key] = m
        return m
    }
}

/// 像素画笔：在一张小画布上画界面，再整数倍放大。
final class Pix: Obj {
    static let Ink = C(0x3B2A26), Paper = C(0xFBF1E1), Card = C(0xF0DEC4), Edge = C(0xD9BF9C), Faint = C(0x9A7F6C),
        Clay = C(0xD97757), Dark = C(0xB5593C), Light = C(0xF0A586), White = C(0xFFFDF8)
    static func C(_ rgb: Int) -> Color { Color.FromArgb(rgb | 0xFF00_0000) }
    let to: BitmapSource

    init(_ w: Int, _ h: Int) { to = BitmapSource(w, h) }

    func Fill(_ c: Color, _ x: Int, _ y: Int, _ w: Int, _ h: Int) {
        let x0 = max(0, x), x1 = min(to.PixelWidth, x + w), v = c.premultiplied
        guard x0 < x1 else { return }
        for j in max(0, y)..<max(0, y, min(to.PixelHeight, y + h)) { for i in x0..<x1 { to.px[j * to.PixelWidth + i] = v } }
    }

    /// 四个角缺一格的方块。
    func Block(_ c: Color, _ x: Int, _ y: Int, _ w: Int, _ h: Int) { Fill(c, x + 1, y, w - 2, h); Fill(c, x, y + 1, w, h - 2) }

    /// 中文用像素字体，英文和数字用自己画的。
    func Wide(_ s: String) -> Int { write(s, nil, 0, 0) - 1 }
    func Text(_ s: String, _ c: Color, _ x: Int, _ y: Int) { _ = write(s, c, x, y) }

    private func write(_ s: String, _ c: Color?, _ x0: Int, _ y: Int) -> Int {
        var x = x0, rest = Substring(s)
        while let first = rest.first {
            if let u = first.utf16.first, first.utf16.count == 1, let g = Letters.Of(u) {
                if let c { Map(g, c, x, y + 2); Map(g, c, x + 1, y + 2) }
                x += Letters.Step(g)
                rest = rest.dropFirst()
                continue
            }
            let part = rest.prefix { !($0.utf16.count == 1 && Letters.Of($0.utf16.first!) != nil) }
            rest = rest.dropFirst(part.count)
            let m = PixelFont.mask(String(part), PixelFont.normal)
            if let c { stamp(m, c, x, y + 11) }
            x += m.wide + (rest.isEmpty ? 1 : 2)
        }
        return x
    }

    /// base 是基线那一行。
    func stamp(_ m: PixelFont.Mask, _ c: Color, _ x: Int, _ base: Int) {
        for r in 0..<m.h { for i in 0..<m.w where m.on[r * m.w + i] { Fill(c, x + i, base - (m.h - 4) + r, 1, 1) } }
    }

    func Center(_ s: String, _ c: Color, _ r: Rectangle) { Text(s, c, r.X + (r.Width - Wide(s) + 1) / 2, r.Y + (r.Height - 12) / 2) }

    func Map(_ m: [String], _ c: Color, _ x: Int, _ y: Int) {
        for (r, line) in m.enumerated() { for (i, ch) in line.utf8.enumerated() where ch != 46 { Fill(c, x + i, y + r, 1, 1) } }
    }
}

/// 能点的一块。Drag 是按住拖动（调色盘用）。
final class Spot: Obj {
    var R = Rectangle()
    var Click: (() -> Void)!
    var Drag: ((Int, Int) -> Void)!
}

/// 自己画的像素界面窗口：设置、图鉴、更新日志、右键菜单。
class PixelWindow: Obj {
    var Wide = 0, High = 0
    let Scale = 2                       // 一格是几个点
    var Title: String { didSet { panel.title = Title } }
    var Topmost = false { didSet { panel.level = Topmost ? .popUpMenu : .normal } }
    var Closed: (() -> Void)?
    private var small: [(m: PixelFont.Mask, c: Color, x: Int, y: Int)] = []   // 小字，按点画在上面一层
    private(set) var isOpen = false
    let panel = Holder(contentRect: .zero, styleMask: [.borderless], backing: .buffered, defer: false)
    private var spots: [Spot] = []
    private var mouse = Point(-1, -1)
    private var held: Spot?

    init(_ title: String, _ dpi: Double) {
        Title = title
        super.init()
        panel.title = title; panel.owner = self
        panel.isOpaque = false; panel.backgroundColor = .clear; panel.hasShadow = true
        panel.isReleasedWhenClosed = false; panel.animationBehavior = .none
        panel.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        let v = Face()
        v.layer = CALayer(); v.wantsLayer = true
        v.layer!.magnificationFilter = .nearest; v.layer!.contentsGravity = .resize
        panel.contentView = v
    }

    func Paint(_ g: Pix!) {}
    func Grip(_ p: Point) {}            // 按在空白处
    func Released() {}

    func Picture() -> BitmapSource {
        spots = []; small = []
        let low = Pix(Wide, High)
        Paint(low)
        let k = Scale, big = Pix(Wide * k, High * k), w = Wide * k
        for y in 0..<High * k { for x in 0..<w { big.to.px[y * w + x] = low.to.px[y / k * Wide + x / k] } }
        for s in small { big.stamp(s.m, s.c, s.x, s.y) }
        return big.to
    }

    /// 重画，窗口大小跟着变，左上角不动。
    func Redraw() {
        let b = Picture(), size = CGSize(width: Wide * Scale, height: High * Scale)
        if panel.frame.size != size { panel.setFrame(CGRect(x: panel.frame.minX, y: panel.frame.maxY - size.height, width: size.width, height: size.height), display: false) }
        CATransaction.begin(); CATransaction.setDisableActions(true)
        panel.contentView!.layer!.contents = b.image
        CATransaction.commit()
        panel.invalidateShadow()
    }

    /// 一行小字：一个字格是一个点，正文的一半大。
    func Small(_ s: String, _ c: Color, _ x: Int, _ y: Int) {
        if s != "" { small.append((PixelFont.mask(s, PixelFont.normal), c, x * Scale, y * Scale + 13)) }
    }

    @discardableResult func Hot(_ r: Rectangle, _ click: (() -> Void)!) -> Spot! {
        let s = Spot(); s.R = r; s.Click = click; spots.append(s); return s
    }
    func Over(_ r: Rectangle) -> Bool { r.Contains(mouse) && (held == nil || held!.R == r) }
    func Down(_ r: Rectangle) -> Bool { held?.R == r && r.Contains(mouse) }

    func Button(_ g: Pix!, _ text: String, _ x: Int, _ y: Int, _ w: Int, _ h: Int, _ on: Bool, _ click: (() -> Void)!) {
        let r = Rectangle(x, y, w, h), over = on && Over(r), down = on && Down(r)
        g.Block(on ? Pix.Ink : Pix.Edge, x, y, w, h)
        g.Fill(!on ? Pix.Card : over ? Pix.Light : Pix.White, x + 1, y + 1, w - 2, h - 2)
        if on, !down { g.Fill(over ? Pix.Clay : Pix.Edge, x + 1, y + h - 3, w - 2, 2) }
        g.Center(text, on ? Pix.Ink : Pix.Edge, Rectangle(x, y + (down ? 1 : 0), w, h - 2))
        if on { Hot(r, click) }
    }

    // ---------- 开关和移动 ----------
    func Show() { isOpen = true; Redraw(); Activate() }
    func Activate() { NSApp.activate(ignoringOtherApps: true); panel.makeKeyAndOrderFront(nil) }
    func Close() {
        guard isOpen else { return }
        isOpen = false
        panel.orderOut(nil)
        spots = []; held = nil
        Closed?()
    }
    func DragMove() { if let e = NSApp.currentEvent { panel.performDrag(with: e) } }
    /// (x, y) 是左上角，y 向下，单位是点。
    func MoveTo(_ x: Int, _ y: Int) {
        panel.setFrameOrigin(Display.flip(CGRect(x: CGFloat(x), y: CGFloat(y), width: panel.frame.width, height: panel.frame.height)).origin)
    }

    // ---------- 鼠标 ----------
    private func hit(_ p: Point) -> Spot? { spots.last { $0.R.Contains(p) } }
    private func pull(_ s: Spot) { s.Drag(max(0, min(s.R.Width - 1, mouse.X - s.R.X)), max(0, min(s.R.Height - 1, mouse.Y - s.R.Y))) }

    fileprivate func moved(_ p: Point) {
        let was = hit(mouse)?.R
        mouse = p
        if let h = held, h.Drag != nil { pull(h); Redraw(); return }
        let now = hit(mouse)
        if was != now?.R { Redraw() }
        (now != nil ? NSCursor.pointingHand : NSCursor.arrow).set()
    }
    fileprivate func left() { if held == nil, isOpen { mouse = Point(-1, -1); Redraw(); NSCursor.arrow.set() } }
    fileprivate func pressed(_ p: Point) {
        mouse = p
        held = hit(p)
        guard let h = held else { Grip(p); return }
        if h.Drag != nil { pull(h) }
        Redraw()
    }
    fileprivate func released(_ p: Point) {
        let s = held; held = nil
        mouse = p
        if let s, s.R.Contains(p) { s.Click?() }
        if s != nil { Released() }
        if isOpen { Redraw() }
    }

    final class Holder: NSPanel {
        weak var owner: PixelWindow?
        override var canBecomeKey: Bool { true }
        override var canBecomeMain: Bool { true }
        override func cancelOperation(_ sender: Any?) { owner?.Close() }
        override func keyDown(with e: NSEvent) { if e.keyCode == 53 || e.modifierFlags.contains(.command) && e.charactersIgnoringModifiers == "w" { owner?.Close() } }
        override func constrainFrameRect(_ r: NSRect, to screen: NSScreen?) -> NSRect { r }
    }

    private final class Face: NSView {
        private var owner: PixelWindow? { (window as? Holder)?.owner }
        override var isFlipped: Bool { true }
        override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
        override func updateTrackingAreas() {
            trackingAreas.forEach(removeTrackingArea)
            addTrackingArea(NSTrackingArea(rect: .zero, options: [.mouseMoved, .mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self))
        }
        private func at(_ e: NSEvent) -> Point {
            let p = convert(e.locationInWindow, from: nil), k = CGFloat(owner?.Scale ?? 2)
            return Point(Int((p.x / k).rounded(.down)), Int((p.y / k).rounded(.down)))
        }
        override func mouseMoved(with e: NSEvent) { owner?.moved(at(e)) }
        override func mouseDragged(with e: NSEvent) { owner?.moved(at(e)) }
        override func mouseExited(with e: NSEvent) { owner?.left() }
        override func mouseDown(with e: NSEvent) { owner?.pressed(at(e)) }
        override func mouseUp(with e: NSEvent) { owner?.released(at(e)) }
    }
}

extension PixelPage {
    /// 在鼠标所在的屏幕正中打开。
    func Open() {
        Redraw()
        if let a = Display.nearest(to: Display.flip(NSEvent.mouseLocation), in: Display.all())?.open {
            MoveTo(Int(a.midX) - Wide * Scale / 2, Int(a.midY) - High * Scale / 2)
        }
        Show()
    }
}

extension PixelMenu {
    /// 贴着鼠标，放不下就往上、往左挪。
    func Place() {
        Redraw()
        guard let a = Display.nearest(to: CGPoint(x: at.X, y: at.Y), in: Display.all())?.open else { return }
        let w = Wide * Scale, h = High * Scale
        MoveTo(max(Int(a.minX), at.X + w > Int(a.maxX) ? at.X - w : at.X), max(Int(a.minY), min(at.Y, Int(a.maxY) - h)))
    }
    func Shut() { if closing { return }; closing = true; Close() }
    /// 点了别处就收起来。打开时按着的那一下不算。
    func Watch() {
        if NSEvent.pressedMouseButtons == 0 { ready = true; return }
        if ready, !panel.frame.contains(NSEvent.mouseLocation) { Shut() }
    }
}

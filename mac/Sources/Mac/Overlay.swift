import AppKit

/// 一个透明、置顶、不抢焦点的小窗口，里面是一块像素画布。
final class Overlay: NSPanel {
    var paint: (DrawingContext) -> Void = { _ in }
    var paintFront: ((DrawingContext) -> Void)?   // 画在照片前面
    var onDown: ((NSEvent) -> Void)?
    var onUp: (() -> Void)?
    var onMenu: (() -> Void)?

    /// 手里举着的时间牌子：不经过低分辨率画布，单独画。at 是窗口里的位置（点，左上角为原点），floor 以下看不见。
    struct Photo { let image: BitmapSource; let at: CGRect; let floor: CGFloat; let border: CGFloat }
    var photo: Photo?
    /// 只在这一块里露面（屏幕坐标，y 向下），nil 是不限。
    var door: CGRect?

    private let canvas: BitmapSource
    private let units: CGSize, origin: CGPoint
    private let picture = CALayer(), front = CALayer(), card = CALayer(), white = CALayer(), time = CALayer(), window = CALayer()
    private(set) var shown: BitmapSource?

    init(_ w: Double, _ h: Double, _ ox: Double, _ oy: Double, order: Int) {
        canvas = BitmapSource(Int(w / 2), Int(h / 2))
        units = CGSize(width: w, height: h); origin = CGPoint(x: ox, y: oy)
        super.init(contentRect: CGRect(x: -5000, y: -5000, width: w, height: h), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        title = Words.App
        isOpaque = false; backgroundColor = .clear; hasShadow = false
        hidesOnDeactivate = false; ignoresMouseEvents = true; isReleasedWhenClosed = false
        animationBehavior = .none
        level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + order)
        collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]

        let view = Surface(), root = CALayer()
        view.layer = root
        view.wantsLayer = true
        for l in [picture, front, time] { l.magnificationFilter = .nearest; l.contentsGravity = .resize }
        card.backgroundColor = .black; white.backgroundColor = .white
        window.masksToBounds = true
        window.sublayers = [card, white, time]
        root.sublayers = [picture, window, front]
        contentView = view
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect { frameRect }

    /// (x, y) 是左上角，y 向下。
    func move(_ x: Double, _ y: Double) {
        let r = Display.flip(CGRect(x: x.rounded(), y: y.rounded(), width: frame.width, height: frame.height))
        if r.origin != frame.origin { setFrameOrigin(r.origin) }
    }

    func resize(unit: Double) {
        setContentSize(CGSize(width: units.width * unit, height: units.height * unit))
        CATransaction.begin(); CATransaction.setDisableActions(true)
        picture.frame = CGRect(origin: .zero, size: frame.size); front.frame = picture.frame
        CATransaction.commit()
    }

    func redraw(angle: Int = 0) {
        Art.Render(canvas, origin.x, origin.y) { [paint] in paint($0) }
        let turned = Art.Rotate(canvas, angle, origin.x / 2, (origin.y - 20) / 2)!
        CATransaction.begin(); CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        if shown?.px != turned.px {
            shown = turned === canvas ? BitmapSource(canvas.PixelWidth, canvas.px) : turned
            picture.contents = shown!.image
        }
        if let door {
            let f = Display.flip(frame), mask = contentView!.layer!.mask ?? CALayer()
            mask.backgroundColor = .black
            mask.frame = CGRect(x: door.minX - f.minX, y: f.height - (door.maxY - f.minY), width: door.width, height: door.height)
            contentView!.layer!.mask = mask
        } else { contentView!.layer!.mask = nil }
        window.isHidden = photo == nil; front.isHidden = photo == nil
        guard let p = photo else { return }
        let H = frame.height, f = min(H, max(0, p.floor))
        window.frame = CGRect(x: 0, y: H - f, width: frame.width, height: f)
        func inset(_ n: CGFloat) -> CGRect { let r = p.at.insetBy(dx: n, dy: n); return CGRect(x: r.minX, y: f - r.maxY, width: r.width, height: r.height) }
        card.frame = inset(0); white.frame = inset(1); time.frame = inset(1 + p.border)
        time.contents = p.image.image
        if let paintFront {
            Art.Render(canvas, origin.x, origin.y) { paintFront($0) }
            front.contents = canvas.image
        }
    }

    /// 鼠标是不是正指着画出来的像素（透明的地方要让点击穿过去）。
    func hit(_ p: CGPoint) -> Bool {
        let f = Display.flip(frame)
        guard f.contains(p), let s = shown else { return false }
        let i = Int((p.x - f.minX) / f.width * CGFloat(s.PixelWidth)), j = Int((p.y - f.minY) / f.height * CGFloat(s.PixelHeight))
        return i < s.PixelWidth && j < s.PixelHeight && s.px[j * s.PixelWidth + i] >> 24 > 0
    }

    private final class Surface: NSView {
        private var overlay: Overlay? { window as? Overlay }
        override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
        override func mouseDown(with event: NSEvent) {
            if event.modifierFlags.contains(.control) { overlay?.onMenu?() } else { overlay?.onDown?(event) }
        }
        override func mouseUp(with event: NSEvent) { overlay?.onUp?() }
        override func rightMouseUp(with event: NSEvent) { overlay?.onMenu?() }
        override func rightMouseDown(with event: NSEvent) {}
    }
}

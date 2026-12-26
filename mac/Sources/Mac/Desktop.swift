import AppKit

/// 读取其他窗口的位置。只用到边框和层级，不需要“屏幕录制”或“辅助功能”权限。
/// 所有坐标都是左上角为原点、y 向下的全局坐标，单位是点。
struct Desktop {
    struct Win {
        let id: CGWindowID
        let pid: pid_t
        let layer: Int
        let owner: String
        let frame: CGRect
    }

    /// 屏幕上可见的窗口，从前到后。
    let windows: [Win]

    init() {
        let me = getpid()
        let info = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
        windows = (info as? [[String: Any]] ?? []).compactMap(Desktop.parse).filter { $0.pid != me || $0.layer == 0 }   // 自己的设置窗口也能站，小人和雪景的不算
    }

    private static func parse(_ d: [String: Any]) -> Win? {
        guard let id = d[kCGWindowNumber as String] as? CGWindowID,
              let pid = d[kCGWindowOwnerPID as String] as? pid_t,
              let layer = d[kCGWindowLayer as String] as? Int,
              (d[kCGWindowAlpha as String] as? Double ?? 1) > 0.01,
              let bounds = d[kCGWindowBounds as String] as? NSDictionary,
              let frame = CGRect(dictionaryRepresentation: bounds) else { return nil }
        return Win(id: id, pid: pid, layer: layer, owner: d[kCGWindowOwnerName as String] as? String ?? "", frame: frame)
    }

    /// 某个窗口现在的位置；已经关闭、最小化或不在当前桌面时返回 nil。
    static func frame(of id: Int) -> CGRect? {
        if id == Plat.Dock { return Display.all().lazy.compactMap(\.dock).first }
        var value = UnsafeRawPointer(bitPattern: UInt(id))
        guard let ids = CFArrayCreate(nil, &value, 1, nil),
              let info = CGWindowListCreateDescriptionFromArray(ids) as? [[String: Any]],
              let d = info.first, d[kCGWindowIsOnscreen as String] as? Bool == true else { return nil }
        return parse(d)?.frame
    }

    /// 所有能站的窗口上沿，减去被前面窗口挡住的部分。`unit` 是一个单位等于多少点。
    func platforms(unit: Double, screens: [Display]) -> [Plat] {
        // Dock 总在所有窗口前面，所以排第一个
        let wins = screens.compactMap(\.dock).map { (id: Plat.Dock, frame: $0) }
            + windows.filter { $0.layer == 0 }.map { (id: Int($0.id), frame: $0.frame) }
        var out: [Plat] = []
        for (i, win) in wins.enumerated() {
            let r = win.frame
            if r.width < 60 * unit || r.height < 20 * unit { continue }
            guard let area = Display.nearest(to: CGPoint(x: r.midX, y: r.minY), in: screens)?.area,
                  r.minY - area.minY >= 40 * unit, area.maxY - r.minY >= 16 * unit else { continue }
            var spans = [(l: r.minX, r: r.maxX, lOpen: true, rOpen: true)]
            for front in wins[..<i].map(\.frame) where front.minY <= r.minY && front.maxY > r.minY {
                spans = spans.flatMap { s -> [(l: CGFloat, r: CGFloat, lOpen: Bool, rOpen: Bool)] in
                    if front.maxX <= s.l || front.minX >= s.r { return [s] }
                    var rest: [(l: CGFloat, r: CGFloat, lOpen: Bool, rOpen: Bool)] = []
                    if front.minX > s.l { rest.append((s.l, front.minX, s.lOpen, false)) }
                    if front.maxX < s.r { rest.append((front.maxX, s.r, false, s.rOpen)) }
                    return rest
                }
            }
            for s in spans where s.r - s.l >= 44 * unit {
                let p = Plat()
                p.Id = win.id
                p.L = s.l / unit; p.R = s.r / unit
                p.Y = r.minY / unit; p.Bottom = r.maxY / unit
                p.WinL = r.minX / unit; p.WinR = r.maxX / unit
                p.LOpen = s.lOpen; p.ROpen = s.rOpen
                out.append(p)
            }
        }
        return out
    }

    /// 前台程序是不是全屏占着这块屏幕（全屏时系统菜单栏不在）。
    func fullscreen(on s: Display) -> Bool {
        let menuBar = windows.contains {
            $0.owner == "Window Server" && $0.layer == Int(CGWindowLevelForKey(.mainMenuWindow)) && $0.frame.intersects(s.frame)
        }
        guard !menuBar, let front = NSWorkspace.shared.frontmostApplication?.processIdentifier else { return false }
        return windows.contains {
            $0.pid == front && $0.layer == 0 && $0.frame.minX <= s.frame.minX && $0.frame.maxX >= s.frame.maxX
                && $0.frame.minY <= s.frame.minY + s.notch + 1 && $0.frame.maxY >= s.frame.maxY
        }
    }
}

/// 一块屏幕，坐标已经翻成 y 向下。
struct Display {
    let frame: CGRect
    let open: CGRect    // 除去菜单栏和 Dock，放设置窗口用
    let area: CGRect    // 除去菜单栏；底边是屏幕最底下，Dock 另算
    let dock: CGRect?   // 这块屏幕底部的 Dock
    let notch: CGFloat

    static func all() -> [Display] {
        NSScreen.screens.map {
            let frame = flip($0.frame)
            var area = flip($0.visibleFrame)
            let open = area
            var dock: CGRect?
            // Dock 自动隐藏或在两侧时，底下没有留空，就不用管它
            if frame.maxY - area.maxY > 10, let r = dockRect(), r.midY > frame.midY, frame.contains(CGPoint(x: r.midX, y: r.midY)) {
                area.size.height = frame.maxY - area.minY
                dock = CGRect(x: r.minX, y: r.minY + 1, width: r.width, height: frame.maxY - r.minY - 1)   // 1 是边框外的空隙
            }
            return Display(frame: frame, open: open, area: area, dock: dock, notch: $0.safeAreaInsets.top)
        }
    }

    /// Dock 看得见的那一条。系统没有公开的接口，用的是 CoreDockGetRect；
    /// 哪天系统把它去掉了就返回 nil，退回到站在 Dock 上沿的高度。
    private static let coreDockGetRect: (@convention(c) (UnsafeMutablePointer<CGRect>) -> Void)? = {
        guard let f = dlsym(dlopen(nil, RTLD_NOW), "CoreDockGetRect") else { return nil }
        return unsafeBitCast(f, to: (@convention(c) (UnsafeMutablePointer<CGRect>) -> Void).self)
    }()

    private static func dockRect() -> CGRect? {
        var r = CGRect.zero
        coreDockGetRect?(&r)
        return r.width > 40 && r.height > 10 ? r : nil
    }

    static func nearest(to p: CGPoint, in list: [Display]) -> Display? {
        func gap(_ r: CGRect) -> CGFloat {
            max(r.minX - p.x, p.x - r.maxX, 0) + max(r.minY - p.y, p.y - r.maxY, 0)
        }
        return list.min { gap($0.frame) < gap($1.frame) }
    }

    private static var top: CGFloat { NSScreen.screens.first?.frame.maxY ?? 0 }
    static func flip(_ r: CGRect) -> CGRect { CGRect(x: r.minX, y: top - r.maxY, width: r.width, height: r.height) }
    static func flip(_ p: CGPoint) -> CGPoint { CGPoint(x: p.x, y: top - p.y) }
}

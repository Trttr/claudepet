import AppKit

/// 把 Pet 接到桌面上：定时推进、摆窗口、处理鼠标。对应 Windows 版的 Program.cs。
final class Program: NSObject, NSApplicationDelegate {
    private static let winW = 288.0, winH = 160.0, footY = 136.0, globeW = 64.0, globeH = 60.0, sceneBelow = 4.0, litterW = 80.0, litterH = 64.0, fireW = 320.0, fireH = 264.0
    private static let grip = 30.0            // 拎包袱时，手（鼠标）在包袱底部上方多高
    private static let frame = 1.0 / 12       // 像素动画：每秒 12 帧

    private let sprite: Sprite
    let pet = Pet(Int.random(in: 0 ... .max))
    let my = Choices()
    private let snowWin = Overlay(SnowScene.HalfW * 2, SnowScene.Height + sceneBelow, SnowScene.HalfW, SnowScene.Height, order: 0)
    private let fireWin = Overlay(fireW, fireH, fireW / 2, fireH - 4, order: 1)      // 烟花筒和天上的烟花
    private let globeWin = Overlay(globeW, globeH, globeW / 2, globeH - 4, order: 2)
    private let petWin = Overlay(winW, winH, winW / 2, footY, order: 3)
    private let litterWins = (0..<Pet.MaxLitter).map { _ in Overlay(litterW, litterH, litterW / 2, litterH / 2 + 20, order: 1) }   // 扔掉的杂物，一件一个窗口
    private var littered = [Litter?](repeating: nil, count: Pet.MaxLitter), litterLook = [Int](repeating: -1, count: Pet.MaxLitter)
    private var windows: [Overlay] { [snowWin, fireWin] + litterWins + [globeWin, petWin] }

    private var tray: NSStatusItem?, timer: Timer?, checker: Timer?, activity: NSObjectProtocol?
    private var menu: PixelMenu?, panel: PixelPanel?, book: PixelBook?, log: PixelLog?

    private var px = 2                        // 1 个画布像素 = 几个点
    private var u: Double { Double(px) / 2 }  // 1 个 svg 单位 = 几个点
    private let ear = Ear()
    private var displays = Display.all()
    private var photo: BitmapSource?
    private var last = CACurrentMediaTime(), sincePaint = 0.0, ticks = 0, followUntil = 0.0
    private var taken: [Bool] = [], hiddenAt = 0.0      // 哪块屏幕正被全屏的程序占着；从什么时候开始躲的
    private var hidden = false, pressed = false, hadScene = false, hadFire = false, globePressed = false
    private var fireStill = 0                 // 烟花停下来以后再画几次，最后的样子才画得上
    private var handle = 0                    // globeWin 现在是什么：0 空，1 盖在雪人上接鼠标，2 雪花球或包袱
    private var downAt = CGPoint.zero, lastCur = CGPoint.zero, grab = CGPoint.zero, velX = 0.0, velY = 0.0

    init(sprite: Sprite) { self.sprite = sprite }

    func applicationDidFinishLaunching(_ note: Notification) {
        petWin.paint = { [unowned self] in Art.DrawPet($0, sprite, pet) }
        petWin.paintFront = { [unowned self] in Art.DrawHands($0, sprite, pet) }
        snowWin.paint = { [unowned self] in if pet.Scene != nil { Art.DrawScene($0, pet.Scene) } }
        fireWin.paint = { [unowned self] in if pet.Cake != nil { Art.DrawShow($0, pet.Cake) } }
        globeWin.paint = { [unowned self] in if pet.Globe != nil { Art.DrawGlobe($0, pet.Globe) } else if pet.CanPack { Art.DrawTouch($0) } }
        for (i, w) in litterWins.enumerated() { w.paint = { [unowned self] in if let l = littered[i] { Art.DrawLitter($0, l) } } }
        pet.Snap = { [unowned self] _ in shoot() }
        pet.Caught = { [unowned self] f in Basket.Add(f, pet.Glow); book?.Redraw() }
        loadChoices()
        ear.Start()

        petWin.onDown = { [unowned self] _ in press() }
        petWin.onUp = { [unowned self] in release() }
        globeWin.onDown = { [unowned self] in pressGlobe($0) }
        globeWin.onUp = { [unowned self] in releaseGlobe() }
        for w in [petWin, globeWin] { w.onMenu = { [unowned self] in showMenu() } }

        resize()
        let a = displays.first?.area ?? .zero
        pet.X = (a.minX + a.width * 0.6) / u
        pet.Y = (a.minY + a.height * 0.5) / u   // 从半空掉下来登场
        updateBounds()
        buildTray()
        watchUpdates()
        for w in windows { w.orderFrontRegardless() }

        // 没有这个，后台程序的定时器会被系统放慢
        activity = ProcessInfo.processInfo.beginActivity(options: .userInitiatedAllowingIdleSystemSleep, reason: "桌面宠物动画")
        let t = Timer(timeInterval: 1.0 / 60, repeats: true) { [unowned self] _ in step() }
        t.tolerance = 0.002
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    /// 已经开着一个，又双击了一次：打开设置。
    func applicationShouldHandleReopen(_ app: NSApplication, hasVisibleWindows: Bool) -> Bool { showPanel(); return false }

    // MARK: - 每一帧

    private func step() {
        let now = CACurrentMediaTime(), dt = min(0.05, now - last)
        last = now
        menu?.Watch()
        if ticks % 15 == 0 { survey() }
        ticks += 1
        if hidden || dt <= 0 { return }

        let cur = Display.flip(NSEvent.mouseLocation)
        petWin.ignoresMouseEvents = !(pressed || petWin.hit(cur))
        globeWin.ignoresMouseEvents = !(globePressed || handle != 0 && globeWin.alphaValue > 0 && globeWin.hit(cur))
        if pressed { drag(cur, dt) }
        if globePressed, pet.Globe == nil, travelled(cur) {      // 按住雪人拖动了才裹成包袱
            pet.Lift()
            grab = CGPoint(x: 0, y: Self.grip)
            if pet.Globe == nil { releaseGlobe() }
        }
        if globePressed, let g = pet.Globe, g.Held || travelled(cur) { pet.DragGlobe(cur.x / u + grab.x, cur.y / u + grab.y) }
        pet.CursorX = cur.x / u; pet.CursorY = cur.y / u
        pet.Pressed = pressed || globePressed || menu != nil || NSEvent.pressedMouseButtons != 0
        // 查窗口位置要问系统，比较贵：平时每 4 帧查一次，窗口正在动时才逐帧跟
        let carried = (ticks % 4 == 0 || now < followUntil) && follow()
        if carried { followUntil = now + 0.5 }
        ear.Step(dt)
        pet.Music = ear.Music; pet.Beat = ear.Beat; pet.Loud = ear.Loud
        pet.Update(dt)
        placeLitter()
        let fast = book?.Fast == true || log?.Moving == true      // 图鉴里的炫彩慢慢流动，乱码跳得快
        if fast || book != nil, PixelBook.Flow(dt, fast) {
            if let b = book, b.Moving { b.Redraw() }
            if let l = log, l.Moving { l.Redraw() }
        }

        // 拖拽和下落要跟手，其余时候按像素动画的帧率刷新
        sincePaint += dt
        let smooth = pet.Dragging || pet.Airborne || pet.Shaking || pet.Sliding || pet.Tucking || pet.Angle != 0 || carried
            || (pet.Globe != nil && (pet.Globe.Held || pet.Globe.VY > 0)) || (pet.Scene != nil && pet.Scene.VY > 0)
        if !smooth, sincePaint < (pet.Loose || pet.Coming || pet.Shift != 0 || pet.Lap > 0 || pet.Logs > 0 || pet.Out >= 0 || pet.Cake != nil || pet.Grime > 0 || pet.Chair || pet.Poof >= 0 || pet.Toe != 0 ? 1 / 30.0 : Self.frame) { return }
        sincePaint = 0
        paint()
    }

    private func paint() {
        let fly = pet.Airborne || pet.Dragging || pet.Sliding    // 飞的时候按屏幕像素移动，更顺
        let at: Double = pet.X + pet.Shift, x: Double = fly ? at : Art.Q(at), y = pet.Y - pet.Ground
        petWin.door = pet.Door.map { CGRect(x: $0.L * u, y: $0.Top * u, width: ($0.R - $0.L) * u, height: 9999) }   // 正从屏幕边上进来：伸到隔壁屏幕的那截不画
        petWin.move((x - Self.winW / 2) * u, (pet.Ground + (fly ? y : Art.Q(y)) - Self.footY) * u)
        placePhoto()
        petWin.redraw(angle: pet.Angle)

        let sc = pet.Scene
        if let sc { snowWin.move((Art.Q(sc.X) - SnowScene.HalfW) * u, (sc.Ground - SnowScene.Height) * u) }
        if sc?.Dirty ?? hadScene || (sc != nil) != hadScene { snowWin.redraw() }
        hadScene = sc != nil

        let w = pet.Cake
        if let w { fireWin.move((Art.Q(w.X) - Self.fireW / 2) * u, (w.Ground - Self.fireH + 4) * u) }
        let moving = w?.Moving ?? true
        if w == nil ? hadFire : moving || !hadFire || fireStill < 3 { fireWin.redraw() }
        fireStill = moving ? 0 : fireStill + 1
        hadFire = w != nil

        let g = pet.Globe, kind = g != nil ? 2 : pet.CanPack ? 1 : 0
        if let g { globeWin.move((g.X - Self.globeW / 2) * u, (g.Y - Self.globeH + 4) * u) }
        else if kind == 1, let sc { globeWin.move((Art.Q(sc.X) + SnowScene.ManX - Self.globeW / 2) * u, (sc.Ground - Self.globeH + 4) * u) }
        if g != nil || kind != handle { globeWin.redraw() }
        handle = kind
    }

    private func placeLitter() {
        let all: [Litter] = pet.Litters
        for i in littered.indices { if let l = littered[i], !all.contains(l) { littered[i] = nil } }
        for l in all where !littered.contains(l) { if let i = littered.firstIndex(of: nil) { littered[i] = l; litterLook[i] = -1 } }
        for (i, w) in litterWins.enumerated() {
            let l = littered[i], look = l.map { $0.Step + ($0.Puff + 1) * 360 } ?? -2
            if let l { w.move((l.X - Self.litterW / 2) * u, (l.Y - Self.litterH / 2) * u) }
            if look != litterLook[i] { w.redraw(angle: max(0, look) % 90) }
            litterLook[i] = look
        }
    }

    /// 桌宠伸手掏时间牌子的那一刻，按现在的时间画一块。
    private func shoot() {
        let b = Art.FakeClock(DateTime.Now), k = max(1, px / 2), edge = 2 * (1 + px)
        photo = b
        pet.CardW = Double(b.PixelWidth * k + edge) / u
        pet.CardH = Double(b.PixelHeight * k + edge) / u
    }

    private func placePhoto() {
        guard let b = photo, pet.HasCard else { photo = nil; petWin.photo = nil; return }
        let w = (pet.CardW * u).rounded(), h = (pet.CardH * u).rounded()
        let at = CGRect(x: ((Self.winW / 2 + pet.CardX) * u - w / 2).rounded(), y: ((Self.footY + pet.CardY) * u - h / 2).rounded(), width: w, height: h)
        petWin.photo = Overlay.Photo(image: b, at: at, floor: pet.CardSunk ? Self.footY * u : 4000, border: CGFloat(px))
    }

    /// 每秒几次：看看桌面变成什么样了。
    private func survey() {
        if let p = panel, p.Tab == 1 { p.Redraw() }              // 雪人能不能打包、展开会变
        let desktop = Desktop()
        displays = Display.all()                                 // Dock 移动或自动隐藏时没有通知
        taken = displays.map(desktop.fullscreen)
        let now = CACurrentMediaTime(), here = displayIndex(pet.X, pet.Y)
        var full = !pet.Dragging && !pet.Gala && here >= 0 && taken[here], there = -1   // 全屏的游戏、视频：先躲起来，过一会儿还没退出就换一块屏幕
        if full, !hidden { hiddenAt = now }
        if full, now - hiddenAt > 1.2, !my.Calm {
            updateBounds()
            there = pet.Refuge(here)
            full = there < 0
        }
        hidden = full
        hideThings()
        if hidden { return }
        updateBounds()
        pet.Late = my.Late(DateTime.Now)
        pet.SetPlatforms(desktop.platforms(unit: u, screens: displays))
        if there >= 0 { pet.Flee(here, there); updateBounds(); sincePaint = 1 }
    }

    /// 雪人、雪花球、杂物所在的屏幕全屏了，也要藏起来。
    private func hideThings() {
        func alpha(_ x: Double, _ y: Double) -> CGFloat {
            let i = displayIndex(x, y)
            return hidden || i >= 0 && taken[i] ? 0 : 1
        }
        let all: CGFloat = hidden ? 0 : 1
        petWin.alphaValue = all
        snowWin.alphaValue = pet.Scene.map { alpha($0.X, $0.Ground) } ?? all
        fireWin.alphaValue = pet.Gala ? 1 : pet.Cake.map { alpha($0.X, $0.Ground) } ?? all
        globeWin.alphaValue = pet.Globe.map { $0.Held ? 1 : alpha($0.X, $0.Y) } ?? snowWin.alphaValue
        for (i, w) in litterWins.enumerated() { w.alphaValue = littered[i].map { alpha($0.X, $0.Y) } ?? all }
        if hidden { for w in windows { w.ignoresMouseEvents = true } }
    }

    /// 脚下或手上的窗口有没有被移动、关闭。
    private func follow() -> Bool {
        var any = false
        for id in pet.Watched() {
            if let r = Desktop.frame(of: id) {
                if pet.MoveWindow(id, r.minX / u, r.maxX / u, r.minY / u, r.maxY / u) { any = true }
            } else { pet.LoseWindow(id); any = true }
        }
        if any { updateBounds() }
        return any
    }

    private func displayIndex(_ x: Double, _ y: Double) -> Int {
        guard let d = Display.nearest(to: CGPoint(x: x * u, y: (y - 10) * u), in: displays) else { return -1 }
        return displays.firstIndex { $0.frame == d.frame } ?? -1
    }

    private func currentDisplay() -> Display? { Display.nearest(to: CGPoint(x: pet.X * u, y: (pet.Y - 10) * u), in: displays) }

    private func updateBounds() {
        if let d = currentDisplay() { pet.HighFall = d.area.height * 0.4 / u }
        pet.SetZones(displays.enumerated().map { i, d in
            with(Zone()) { $0.L = d.area.minX / u; $0.R = d.area.maxX / u; $0.Top = d.area.minY / u; $0.Floor = d.area.maxY / u; $0.Busy = i < taken.count && taken[i] }
        })
        my.TwoScreens = displays.count > 1
    }

    private func resize() {
        for w in windows { w.resize(unit: u) }
        litterLook = litterLook.map { _ in -1 }
    }

    private func setSize(_ new: Int) {
        let k = Double(px) / Double(new)
        px = new
        pet.X *= k; pet.Y *= k
        if pet.Building { pet.Interrupt(); pet.Scene = nil }
        if pet.Cake != nil { pet.Interrupt(); pet.Cake = nil }
        if let s = pet.Scene { s.X *= k; s.Ground *= k; s.Dirty = true }
        if let g = pet.Globe { g.X *= k; g.Y *= k }
        for l in pet.Litters { l.X *= k; l.Y *= k }
        resize(); updateBounds()
        pet.SetPlatforms(Desktop().platforms(unit: u, screens: displays))
    }

    // MARK: - 鼠标

    private func travelled(_ cur: CGPoint) -> Bool { abs(cur.x - downAt.x) + abs(cur.y - downAt.y) >= 6 }

    private func press() {
        pressed = true
        downAt = Display.flip(NSEvent.mouseLocation); lastCur = downAt
        velX = 0; velY = 0
        grab = CGPoint(x: pet.X + pet.Shift - downAt.x / u, y: pet.Y - downAt.y / u)
    }

    private func drag(_ cur: CGPoint, _ dt: Double) {
        if !pet.Dragging {
            if !travelled(cur) { return }
            pet.Grab()
        }
        // 原版每 10 毫秒取一次样、平滑系数 .3；按实际间隔换算，甩出去的手感才一样
        let k = 1 - pow(0.7, dt / 0.01)
        velX += ((cur.x - lastCur.x) / u / dt - velX) * k
        velY += ((cur.y - lastCur.y) / u / dt - velY) * k
        lastCur = cur
        pet.X = cur.x / u + grab.x; pet.Y = cur.y / u + grab.y
        updateBounds()
    }

    private func release() {
        guard pressed else { return }
        pressed = false
        if pet.Dragging { pet.Drop(velX, velY) }
        else if pet.Telling >= 0 { pet.Interrupt(); showPanel(); panel?.Tab = 0; panel?.Redraw() }   // 正在说有新版本：点它就去更新
        else { pet.Poke() }
    }

    private func pressGlobe(_ e: NSEvent) {
        downAt = Display.flip(NSEvent.mouseLocation)
        guard let g = pet.Globe else { globePressed = pet.CanPack; return }
        if e.clickCount == 2, !g.Bundle { globePressed = false; g.Held = false; pet.Unpack(); return }
        globePressed = true
        grab = CGPoint(x: g.X - downAt.x / u, y: g.Y - downAt.y / u)
    }

    private func releaseGlobe() { globePressed = false; pet.Globe?.Held = false }

    // MARK: - 菜单和设置

    private func loadChoices() {
        my.Load()
        my.Startup = Startup.On
        my.Can = { [unowned self] what in
            switch what {
            case "pack": return pet.CanPack
            case "unpack": return pet.CanUnpack
            case "melt": return pet.Building || pet.Scene != nil
            default: return true
            }
        }
        my.Do = { [unowned self] what in
            switch what {
            case "pack": pet.Pack()
            case "unpack": pet.Unpack()
            case "melt": if pet.Building { pet.Interrupt() } else { pet.Scene?.StartMelt() }
            case "log": showLog()
            case "update": if Updates.Now == .Found { Updates.Install() } else { Updates.Check() }
            default: pet.Do(what)
            }
        }
        my.Changed = { [unowned self] in apply($0) }
        px = my.Size
        for s in ["hat", "tune", "phones"] { apply(s) }
        pet.Calm = my.Calm; pet.Off = my.Off
    }

    private func apply(_ what: String) {
        switch what {
        case "size": if px != my.Size { setSize(my.Size) }
        case "hat": pet.Hat = my.Hat
        case "tune": ear.On = my.Tune
        case "calm": pet.Calm = my.Calm; pet.Interrupt()
        case "off": pet.Off = my.Off
        case "phones": Art.PaintPhones(my.Phones)
        case "startup": Startup.On = my.Startup; my.Startup = Startup.On
        default: break
        }
    }

    private func watchUpdates() {
        Updates.Changed = { [unowned self] in
            if Updates.Now == .Failed { schedule(600) }
            pet.News = Updates.Now == .Found
            panel?.Redraw(); log?.Again()
        }
        Updates.Restart = { NSApp.terminate(nil) }
        Startup.Follow()
        schedule(30)                                             // 启动半分钟后看一次，以后每四小时一次；连接失败就过十分钟再试
    }
    private func schedule(_ secs: Double) {
        checker?.invalidate()
        checker = Timer.scheduledTimer(withTimeInterval: secs, repeats: false) { [unowned self] _ in
            schedule(4 * 3600)
            if my.Updates, Updates.Now != .Found { Updates.Check() }
        }
    }

    private func buildTray() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.image = icon()
        item.button?.setAccessibilityLabel(Words.App)
        item.button?.target = self
        item.button?.action = #selector(trayClicked)
        item.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
        tray = item
    }
    @objc private func trayClicked() { showMenu() }

    private func showMenu() {
        menu?.Shut()
        let p = Display.flip(NSEvent.mouseLocation)
        let m = PixelMenu(1, Point(Int(p.x), Int(p.y)), { [unowned self] in showPanel() }, { [unowned self] in showBook() },
                          { [unowned self] in my.Save("lang"); panel?.Relabel(); book?.Relabel(); log?.Relabel() }, { NSApp.terminate(nil) })
        menu = m
        m.Closed = { [unowned self, unowned m] in if menu === m { menu = nil } }
        m.Place()
        m.Show()
    }

    private func showPanel() {
        if let p = panel { p.Activate(); return }
        my.Startup = Startup.On                                  // 可能在系统设置里改过
        let p = PixelPanel(1, my, sprite)
        p.Closed = { [unowned self] in panel?.doll.Retire(); panel = nil }
        panel = p
        p.Open()
    }

    private func showBook() {
        if let b = book { b.Activate(); return }
        let b = PixelBook(1)
        b.Closed = { [unowned self] in book = nil }
        book = b
        b.Open()
    }

    private func showLog() {
        if let l = log { l.Activate(); return }
        let l = PixelLog(1)
        l.Closed = { [unowned self] in log = nil }
        log = l
        l.Open()
    }

    /// 菜单栏图标：不戴帽子的小人。
    private func icon() -> NSImage? {
        let still = Pet(0), b = BitmapSource(24, 16), k = 4      // 先放大，免得高分屏上糊掉
        still.Hat = -1
        Art.Render(b, 24, 32) { [sprite] in Art.DrawPet($0, sprite, still) }
        let big = BitmapSource(24 * k, 16 * k)
        for y in 0..<16 * k { for x in 0..<24 * k { big.px[y * 24 * k + x] = b.px[y / k * 24 + x / k] } }
        return big.image.map { NSImage(cgImage: $0, size: CGSize(width: 21, height: 14)) }
    }
}

extension Pet {
    /// 不用了：停掉手头的动作，收回它的线程。
    func Retire() { act = nil }
}

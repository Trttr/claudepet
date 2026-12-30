import AppKit

// 不开窗口，直接推进 Pet 来检查行为。用法见 test.sh。
var failures = 0
func check(_ ok: Bool, _ what: @autoclosure () -> String) { if !ok { failures += 1; print("✗ \(what())") } }

func plat(_ id: Int, _ l: Double, _ r: Double, _ y: Double, _ bottom: Double) -> Plat {
    with(Plat()) { $0.Id = id; $0.L = l; $0.R = r; $0.Y = y; $0.Bottom = bottom; $0.WinL = l; $0.WinR = r; $0.LOpen = true; $0.ROpen = true }
}
func zone(_ l: Double, _ r: Double, _ top: Double, _ floor: Double) -> Zone { with(Zone()) { $0.L = l; $0.R = r; $0.Top = top; $0.Floor = floor } }
let one = [zone(0, 1512, 33, 918)], two = one + [zone(1512, 3432, -100, 1080)]   // 右边的屏幕更低
var now = one

func world(_ seed: Int, _ zones: [Zone] = one, windows: Bool = true) -> Pet {
    let p = Pet(seed)
    p.ToNewYear = { 1e7 }                                      // 哪天测都一样，不碰上真的跨年
    p.X = 900; p.Y = 450; p.HighFall = 354; now = zones
    p.SetZones(zones)
    if windows { p.SetPlatforms([plat(11, 200, 700, 500, 890), plat(12, 1000, 1300, 700, 918)]) }
    return p
}
let dt = 1.0 / 60
@discardableResult func run(_ p: Pet, _ secs: Double, until done: () -> Bool = { false }, each: () -> Void = {}) -> Bool {
    var t = 0.0
    while t < secs { p.Beat += dt / 0.6; p.Update(dt); each(); t += dt; if done() { return true } }
    return false
}
/// 落地站好，不乱走。
func fresh(_ seed: Int, _ hat: Int = 0) -> Pet { let p = world(seed, windows: false); p.Hat = hat; run(p, 7); p.Calm = true; p.Interrupt(); run(p, 0.6); return p }

func actions() {
    var p = world(1, windows: false)
    run(p, 6); check(p.Y == 918 && !p.Airborne, "开场应该落到地面，y=\(p.Y)")

    // 堆雪人 → 打包 → 展开 → 拎走 → 融化
    p.Do("snow")
    check(run(p, 90, until: { !p.Building && p.Scene != nil && p.Scene.Age[Item.Hat.rawValue] >= 1 }), "雪人没堆完")
    check((1...7).allSatisfy { p.Scene.Age[$0] >= 0 }, "雪人缺零件")
    p.Pack(); check(p.Globe != nil && p.Scene == nil, "打包失败")
    p.DragGlobe(400, 300); p.Globe.Held = false; run(p, 3); check(p.Globe.Y == 918, "雪花球没落地")
    p.Unpack(); check(p.Scene != nil && p.Globe == nil, "展开失败")
    p.Lift(); check(p.Globe?.Bundle == true, "没变成包袱")
    p.DragGlobe(860, 600); p.Globe.Held = false
    check(run(p, 4, until: { p.Scene != nil }) && abs(p.Scene.X + SnowScene.ManX - 860) < 0.01, "包袱没展开")
    run(p, 3); p.Scene.StartMelt(); check(run(p, 12, until: { p.Scene == nil }), "雪人没化完")

    // 睡觉、戳醒
    p = fresh(9); p.Do("sleep"); check(run(p, 20, until: { p.Lie == 1 && p.Cover == 1 && !p.LampOn }), "没睡下")
    p.Poke(); run(p, 1); check(!p.InBed, "戳了没醒")

    // 写代码：成功和失败都要出现过，最后收好键盘
    var shows = Set<Int>()
    for seed in 1...8 { p = fresh(seed); p.Do("code"); run(p, 40, each: { shows.insert(p.LapShow) }); check(p.Lap == 0 && p.LapOpen == 0, "键盘没收起来") }
    check(shows == [0, 1, 2, 3, 4], "写代码的画面不全 \(shows)")

    // 钓鱼：有收获，记得下来，最后收竿
    var caught: [Fish] = []
    for seed in 1...6 { p = fresh(seed); p.Caught = { caught.append($0) }; p.Do("fish"); run(p, 5); check(p.Rod == 1, "没拿出鱼竿"); check(run(p, 200, until: { p.Rod == 0 }), "没收竿") }
    check(caught.count >= 8, "只钓到 \(caught.count) 条")

    // 画风古怪的三种：各自上岸，前两种收进口袋，贴图丢了的扔掉，弄坏的地面会恢复；炫彩的杂物不扔
    for f in Fish.All where f.Odd > 0 {
        for glow in [0.0, 1.0] {
            p = fresh(f.Odd); p.Wish = f; p.GlowChance = glow; var got = 0, tossed = false; p.Caught = { _ in got += 1 }; p.Do("fish")
            check(run(p, 200, until: { p.Rod == 1 }) && run(p, 200, until: { p.Rod == 0 }, each: { tossed = tossed || !p.Litters.isEmpty }), "\(f.Name) 没收竿")
            check(got >= 2 && tossed == (f.Odd == 3 && glow == 0) && p.OddT < 0 && !p.Glitch && p.Catch == nil, "\(f.Name) 没演好 \(got) \(tossed)")
            check(run(p, 8, until: { p.Litters.isEmpty }), "地面没恢复")
        }
    }

    // 关掉的动作不会自己做，点了还是会做
    p = world(8); p.Off = ",walk,climb,cross,skate,jump,sleep,wave,code,fish,roast,read,snow,party,"; var busy = false
    run(p, 10); run(p, 3600, each: { busy = busy || p.Cake != nil || p.Rod > 0 || p.Lap > 0 || p.InBed || p.Skates || p.Chair || p.Logs > 0 || p.Building || p.Hanging }); check(!busy, "关掉的动作还在做")
    p.Do("fish"); check(run(p, 20, until: { p.Rod > 0 }), "关掉以后点了也不做")

    // 屏幕全屏了：从边上进到隔壁那块，不越界，以后也不自己走回去
    let busy2 = [with(zone(0, 1512, 33, 918)) { $0.Busy = true }, zone(1512, 3432, -100, 1080)]
    for seed in 1...8 {
        p = world(seed, two, windows: false); run(p, 5); p.SetZones(busy2)
        check(p.Refuge(0) == 1 && p.Refuge(1) == -1, "躲错了屏幕"); p.Flee(0, 1)
        check(p.Coming && p.Shift < 0 && p.Door != nil, "没从边上进来"); var least = Double.greatestFiniteMagnitude
        run(p, 8, each: { least = min(least, p.X) }); check(p.Shift == 0 && p.Door == nil, "没进来 \(p.Shift)")
        run(p, 300, each: { least = min(least, p.X) }); check(least > 1512, "走进了全屏的屏幕 \(least)")
    }

    // 烤棉花糖：两种结局，最后火堆收走
    for burn in 0...1 {
        for seed in 1...3 {
            p = fresh(seed); p.Burn = burn; p.Do("roast"); var broke = false, bites = 9
            check(run(p, 10, until: { p.Fire >= 1 }), "火没点着")
            check(run(p, 40, until: { p.Logs == 0 && p.Out < 0 }, each: { broke = broke || p.Broke >= 0; bites = min(bites, p.Stick > 0 || p.AtMouth ? p.Bites : bites) }), "火堆没收走")
            check(broke == (burn == 1) && bites == (burn == 1 ? 3 : 0) && !p.Ablaze && p.Twig == 0, "烤棉花糖的结局不对 \(burn) \(broke) \(bites)")
        }
    }
    p = fresh(2); p.Do("roast"); run(p, 8); p.Grab(); run(p, 0.1); check(p.Logs == 0 && p.Fire == 0 && !p.Bits.contains { $0.Ember || $0.Smoke }, "抓起来火堆还在"); p.Drop(0, 0); run(p, 3)

    // 放烟花：正常、哑炮、跨年，第一下点着或没点着，最后都收干净
    for kind in 0...2 {
        for miss in 0...1 {
            p = fresh(kind * 2 + miss); p.Party = kind; p.Miss = miss; p.Do("party"); var lights = 0, had = false, black = false, kinds: [Int] = []
            check(run(p, 5, until: { p.Cake != nil }), "烟花筒没摆出来")
            check(run(p, 120, until: { p.Cake == nil }, each: {
                if p.Match > 0 && !had { lights += 1 }; had = p.Match > 0; black = black || p.Grime == 1
                if let c = p.Cake { for r in c.Shells where r.T < 0.02 { kinds.append(r.Kind) } }
            }), "烟花没放完 \(kind) \(miss)")
            check(lights == miss + 1 && black == (kind == 1) && kinds.count == [5, 1, 11][kind] && kinds.contains(Rocket.Year) == (kind == 2), "烟花不对 \(kind) \(miss)：点了 \(lights) 次，\(kinds)")
            check(p.Grime == 0 && p.Match == 0 && p.ArmOut == 0 && p.Shiver < 0 && p.Wonder < 0 && p.Hop == 0, "放完烟花没收拾好")
        }
    }
    p = fresh(2); p.Do("party"); run(p, 6); p.Poke(); run(p, 1); check(p.Cake == nil && p.Match == 0 && p.Shiver < 0, "戳了烟花筒还在")
    // 零点那次：不乱走、关掉了也放，第一发正好在零点，只放一次；提前被打断就重新来
    for (calm, poke) in [(false, false), (true, false), (true, true)] {
        p = fresh(3); p.Calm = calm; p.Off = ",party,"; var left = 60.0, shot = Double.nan, years = 0, was = false, poked = false; p.ToNewYear = { left }
        run(p, 160, each: {
            left -= dt; if poke && !poked && left < 12 { poked = true; p.Poke() }
            let c = p.Cake; if shot.isNaN, c?.Shells.isEmpty == false { shot = left }
            let y = c?.Shells.contains { $0.Kind == Rocket.Year } == true; if y && !was { years += 1 }; was = y
        })
        check(abs(shot) < 0.1 && years == 1 && !p.Gala, "零点的烟花不对 \(calm) \(poke) \(shot) \(years)")
    }
    // 很慢的机器（每秒 20 帧），站在很宽的 Dock 中间：也要下得来，零点准时
    for step in [dt, 0.05] {
        for seed in 1...3 {
            p = Pet(seed); p.X = 1152; p.Y = 540; p.HighFall = 400; p.SetZones([zone(0, 1920, 25, 1080)]); p.SetPlatforms([plat(Plat.Dock, 297, 1623, 1000, 1080)])
            var left = 38.0, shot = Double.nan; p.ToNewYear = { left }
            while left > -5 { p.Update(step); left -= step; if shot.isNaN, p.Cake?.Shells.isEmpty == false { shot = left } }
            check(abs(shot) < 0.15 && p.On == nil, "从 Dock 上赶零点没赶上 \(step) \(seed) \(shot)")
        }
    }
    check(Mac.ToNewYear() < 184 * 86400 && Mac.ToNewYear() > -184 * 86400 && Mac.NewYear() >= 2027, "跨年的日子算错了 \(Mac.ToNewYear()) \(Mac.NewYear())")

    // 看书：两本书各从自己的第一课学到最后一课，中间的东西不重复，最后椅子收走
    for book in 0...1 {
        p = fresh(3); p.Subject = book; p.Do("read"); var seen: [Int] = [], dent = 0.0
        check(run(p, 5, until: { p.Chair }), "椅子没出来")
        check(run(p, 100, until: { !p.Chair }, each: { dent = max(dent, p.Dent); for b in p.Bits where b.Bubble && b.Age < 0.02 { seen.append(b.Kind) } }), "书没看完")
        if seen.first == Pet.Ask { seen.removeFirst() }           // 书拿反了
        check(seen.count == 12 && Set(seen).count == 12 && seen.first == (book == 0 ? Pet.OneOne : Pet.Bug) && seen.last == (book == 0 ? Pet.Two : Pet.Restart), "看书冒的气泡不对 \(seen)")
        run(p, 1); check(dent > 1 && p.Lens == 0 && p.Book == 0 && !p.Paw && p.Hop == 0, "看完书没收拾好")
    }
    p = fresh(2); p.Do("read"); run(p, 20); p.Poke(); run(p, 0.1); check(!p.Chair && p.Book == 0 && p.Lens == 0 && !p.Bits.contains { $0.Bubble }, "戳了椅子还在")

    // 听歌：放歌就戴耳机，停了就摘
    p = fresh(3); p.Music = true; check(run(p, 70, until: { p.Phones == 1 && p.Grooving }), "没戴耳机")
    p.Music = false; check(run(p, 70, until: { p.Phones == 0 }), "没摘耳机")

    // 滑雪橇：撞墙、晕、站稳
    p = fresh(4); p.Do("skate"); var fast = 0.0, stars = false
    run(p, 40, each: { fast = max(fast, abs(p.VX)); stars = stars || p.Stars }); check(fast > 200 && stars && !p.Skates, "滑雪橇不对 \(fast) \(stars)")

    // 摸头：来回蹭
    p = fresh(5); var fond = false, t = 0.0
    run(p, 4, each: { t += dt; p.CursorX = p.X + 14 * sin(t * 12); p.CursorY = p.Y - 34; fond = fond || p.Happy }); check(fond, "摸头没反应")
    p.CursorX = 0; run(p, 6); check(!p.Fond, "摸完没停")

    // 新版本的信
    p = fresh(6); p.Do("news"); var letter = false
    run(p, 40, each: { letter = letter || p.Catch === Fish.Letter }); check(letter && p.Telling < 0 && p.Catch == nil, "信没演完")

    // 看时间：原地掏出牌子，拍两下，收回去；站在窗口上也行
    for on in [false, true] {
        p = on ? world(3) : fresh(6); if on { p.X = 400; run(p, 5); p.Calm = true; p.Interrupt() }
        var snapped = 0, held = false; p.Snap = { _ in snapped += 1 }; let from: Double = p.X, w: Double = p.CardW
        p.Do("clock"); check(run(p, 3, until: { p.Knocking }) && p.X == from && p.CardX == 0 && p.CardW == w, "没在原地掏出牌子")
        check(run(p, 10, until: { !p.HasCard }) && p.X == from && p.CardW == w, "牌子没收回去")
        run(p, 1, each: { held = held || p.HasCard }); check(snapped == 1 && !held, "看时间不对")
    }
    p = fresh(6); p.Calm = false; p.Late = true; check(run(p, 400, until: { p.HasCard }), "很晚了却没提醒")

    // 爬窗口；站在上面跟着走；窗口关了掉下来
    var climbed = 0
    for seed in 1...6 { let q = world(seed); q.X = 850; run(q, 5); q.Do("climb"); if run(q, 60, until: { q.On != nil && !q.Airborne }) { climbed += 1 } }
    check(climbed == 6, "爬窗口只成功 \(climbed)/6")
    p = world(3); p.X = 400; run(p, 5); check(p.On?.Id == 11 && p.Y == 500, "没站在窗口上")
    p.Calm = true; p.Interrupt(); let x0: Double = p.X; _ = p.MoveWindow(11, 260, 760, 480, 870); check(abs(p.X - x0 - 60) < 0.01, "没跟着窗口走")
    p.LoseWindow(11); run(p, 4); check(p.Y == 918, "窗口关了没掉下来")

    // Dock：能上去也能下来；三种大小（Dock 相对越来越矮）
    for (k, name) in [(0.5, "迷你"), (1.0, "小"), (2.0, "大")] {
        var up = 0, down = 0
        for seed in 1...6 {
            let q = Pet(seed); q.ToNewYear = { 1e7 }; q.HighFall = 1e9; q.Calm = true; q.X = 100 / k; q.Y = 800 / k
            q.SetZones([zone(0, 1512 / k, 33 / k, 982 / k)]); q.SetPlatforms([plat(Plat.Dock, 226 / k, 1286 / k, 919 / k, 982 / k)])
            run(q, 6); q.Do("climb"); if run(q, 90, until: { q.On?.Id == Plat.Dock && !q.Airborne }) { up += 1 }
            run(q, 1); q.Do("snow"); if run(q, 90, until: { q.Building }) && q.On == nil && q.Y == 982 / k { down += 1 }
        }
        check(up == 6 && down == 6, "\(name)：上 Dock \(up)/6，下 Dock \(down)/6")
    }

    // 甩出去头晕；高处松手帽子扣住
    p = fresh(4); p.Grab(); p.Y = 500; p.Drop(1500, -900); var dizzy = false
    run(p, 10, each: { dizzy = dizzy || p.Dizzy }); check(dizzy && p.Y == 918 && p.Angle == 0, "甩出去不对")
    p = fresh(5); p.Grab(); p.Y = 200; p.Drop(0, 0); var stuck = false
    run(p, 10, each: { stuck = stuck || p.HatDown > 10 }); check(stuck && p.HatDown < 1, "帽子没扣住或没拔出来")

    // 去另一块屏幕，来回各一次
    p = world(7, two, windows: false); run(p, 5)
    for (goal, name) in [(true, "去右边"), (false, "回左边")] {
        var there = false
        for _ in 0..<4 where !there { p.Do("cross"); there = run(p, 120, until: { (p.X > 1560) == goal && !p.Hanging && !p.Airborne && p.On == nil }) }
        check(there, "\(name)失败 x=\(p.X)")
    }

    // 数据：每种鱼都有介绍；看得懂发布说明；哪些算音乐软件
    check(Fish.All.count == 45 && Fish.All.allSatisfy { Notes.Of($0) != "" }, "鱼的资料不全 \(Fish.All.count)")
    let l = Log.Read("- New `fish`\n> Joke\n---\n- 新的鱼\n> 玩笑")
    check(l?.En == ["New fish"] && l?.Zh == ["新的鱼"] && l?.Joke == ["玩笑", "Joke"], "发布说明没读对")
    check(Version("v9.9")! > Updates.Mine && Version("1.4.5")! == Version(1, 4, 5), "版本号比较不对")
    check(["com.apple.music", "com.netease.163music", "com.spotify.client.helper"].allSatisfy(Ear.isPlayer) && !["com.google.chrome.helper", "com.apple.safari"].contains(where: Ear.isPlayer), "音乐软件认错了")
}

/// 随机折腾 20 分钟（模拟时间），看会不会卡死或跑飞。
func soak(_ seed: Int) {
    let r = Random(seed &* 977), p = world(seed, seed % 2 == 0 ? one : two), what = ["snow", "walk", "climb", "cross", "clock", "skate", "jump", "sleep", "wave", "listen", "code", "fish", "news", "roast", "read", "party"]
    if seed % 3 == 0 { p.SetPlatforms([plat(Plat.Dock, 226, 1286, 855, 918)] + p.Plats) }
    var quiet = 0.0, seen = p.done, ids = 100
    for i in 0..<(60 * 1200) {
        p.Beat += dt / 0.6; p.Update(dt)
        if i % 60 == 0 {
            let nums: [Double] = [p.X, p.Y, p.VX, p.VY, p.ArmL, p.ArmR, p.Sink, p.Crouch, p.PomX, p.Tilt, p.Lie, p.Cover, p.HatDown, p.CatchX, p.CatchY, p.Hop, p.TipX, p.TipY, p.LensX, p.LensY, p.MatchX, p.ArmOut, p.Grime]
            let ok = nums.allSatisfy(\.isFinite) && p.X >= 0 && p.X <= now.last!.R && p.Y <= now.last!.Floor + 1 && abs(p.Crouch) < 40 && p.Bits.count < 200
            check(ok, "种子 \(seed) 第 \(i / 60) 秒：状态异常 \(nums)"); if !ok { return }
        }
        if p.done != seen { seen = p.done; quiet = 0 } else { quiet += dt }
        if quiet > 400 { check(false, "种子 \(seed)：太久没换动作 x=\(p.X) y=\(p.Y)"); return }
        guard r.Next(500) == 0 else { continue }
        switch r.Next(11) {
        case 0: p.Poke()
        case 1: p.Grab(); p.X = r.NextDouble() * 1500; p.Y = 60 + r.NextDouble() * 800; p.SetZones(now); p.Update(dt); p.Drop((r.NextDouble() - 0.5) * 4000, (r.NextDouble() - 0.5) * 3000)
        case 2, 3: p.Do(what[r.Next(what.count)])
        case 4: if let w = p.Plats.first { p.LoseWindow(w.Id) }
        case 5: ids += 1; let l = r.NextDouble() * 1100, y = 150 + r.NextDouble() * 600
            p.SetPlatforms(Array(p.Plats.suffix(3)) + [plat(ids, l, l + 100 + r.NextDouble() * 500, y, y + 150 + r.NextDouble() * 300)])
        case 6: if let w = p.Plats.last { let d = (r.NextDouble() - 0.5) * 200; _ = p.MoveWindow(w.Id, w.WinL + d, w.WinR + d, w.Y + d / 4, w.Bottom + d / 4) }
        case 7: p.Hat = r.Next(4) - 1; p.Late = r.Next(2) == 0; p.Music = r.Next(2) == 0; p.News = r.Next(4) == 0
        case 8: p.Pack()
        case 9: if p.Globe == nil { p.Lift() } else { p.DragGlobe(r.NextDouble() * 1500, 60 + r.NextDouble() * 900); p.Globe.Held = false }
        default: p.Unpack()
        }
    }
    print("种子 \(seed)：模拟了 20 分钟，做了 \(p.done) 个动作")
}

func save(_ i: CGImage, _ to: String) throws { try NSBitmapImageRep(cgImage: i).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: to)) }
let sprite = try Sprite(data: Data(contentsOf: URL(fileURLWithPath: "../pet.svg")))

/// 把各个动作画成一张图，供人看。
func sheet(_ out: String) throws {
    let k = 2, cols = 6, W = 288, H = 176
    var tiles: [(String, BitmapSource)] = []
    func snap(_ name: String, _ p: Pet) {
        let b = BitmapSource(W / 2, H / 2), dc = DrawingContext(b, Double(W / 2), 150)
        func at(_ x: Double, _ y: Double, _ f: () -> Void) { dc.PushTransform(TranslateTransform(Art.Q(x - p.X), Art.Q(y - p.Ground))); f(); dc.Pop() }
        if let s = p.Scene { at(s.X, s.Ground) { Art.DrawScene(dc, s) } }
        if let c = p.Cake { at(c.X, c.Ground) { Art.DrawShow(dc, c) } }
        if let g = p.Globe { at(g.X, g.Y) { Art.DrawGlobe(dc, g) } }
        for l in p.Litters { at(l.X, l.Y + 20) { Art.DrawLitter(dc, l) } }
        let me = BitmapSource(144, 80)
        Art.Render(me, 144, 136) { Art.DrawPet($0, sprite, p) }
        dc.DrawImage(Art.Rotate(me, p.Angle, 72, 58), Rect(-144, Art.Q(p.Y - p.Ground) - 136, 288, 160))
        Art.DrawHands(dc, sprite, p)
        tiles.append((name, b))
    }
    func when(_ name: String, _ p: Pet, _ secs: Double = 60, plus: Double = 0, _ c: @escaping () -> Bool) { check(run(p, secs, until: c), "没等到「\(name)」"); run(p, plus); snap(name, p) }
    var p = fresh(1); snap("站着", p)
    p = fresh(1, 1); p.Do("walk"); run(p, 0.8); snap("散步", p)
    p = fresh(1, -1); p.Poke(); run(p, 0.5); snap("戳", p)
    p = fresh(1); p.Do("sleep"); when("跳上床", p) { p.Rise > 20 }; when("睡着", p, plus: 3) { p.Cover == 1 }
    p = fresh(1); p.Do("code"); when("写代码", p, plus: 1.4) { p.LapOpen == 1 }; when("想一想", p, plus: 1) { p.Thought > 0 }; when("有主意", p, plus: 0.4) { p.Idea > 0 }; when("进度条", p, plus: 0.8) { p.LapShow == 3 }
    for s in 1...30 { p = fresh(s, 2); p.Do("code"); if run(p, 40, until: { p.LapShow == 4 }) { run(p, 0.6); snap("成功", p); break } }
    for s in 1...30 { p = fresh(s, 1); p.Do("code"); if run(p, 40, until: { p.LapShow == 2 }) { run(p, 0.6); snap("失败", p); break } }
    p = fresh(2); p.Do("fish"); when("甩竿", p) { p.Line == 1 && p.BobY < -40 }; when("等鱼", p, plus: 0.8) { p.Pool == 1 }; when("拉扯", p, plus: 0.6) { p.Strain }; when("出水", p, plus: 0.3) { p.Catch != nil }; when("举起来", p, plus: 0.5) { p.Shine > 0 }; when("收进口袋", p, 20) { p.Tuck != 0 && p.CatchSize < 0.6 }
    for s in 1...60 { p = fresh(s); p.Do("fish"); if run(p, 90, until: { p.Speechless > 0.9 }) { snap("钓到垃圾", p); when("扔掉", p, 5, plus: 0.2) { !p.Litters.isEmpty }; break } }
    for (odd, name) in [(1, "拖上来"), (2, "转着飞"), (3, "忽大忽小")] { p = fresh(3); p.Wish = Fish.All.first { $0.Odd == odd }; p.GlowChance = 0; p.Do("fish"); when(name, p, plus: 0.6) { p.Catch != nil } }
    when("看不懂", p, plus: 0.8) { p.Baffled > 0 }; when("弄坏了地面", p, plus: 0.5) { p.Litters.contains { $0.Down } }
    p = fresh(3); p.Wish = Fish.All[4]; p.GlowChance = 1; p.Do("fish"); when("炫彩", p, plus: 0.5) { p.Shine > 0 }
    p = fresh(2); p.Burn = 0; p.Do("roast"); when("烤棉花糖", p, plus: 2) { p.Stick > 0 }; when("抽树枝", p) { p.Twig > 0 && p.TwigX > 40 }; when("咬一口", p, plus: 0.4) { p.AtMouth && p.Bites == 2 }
    p = fresh(2); p.Burn = 1; p.Do("roast"); when("烤着了", p, plus: 0.5) { p.Ablaze }; when("心碎", p) { p.Broke > 0.6 }
    p = fresh(2); p.Subject = 0; p.Do("read"); when("坐下", p) { p.Dent > 3 }; when("掏眼镜", p, plus: 0.6) { p.Pocket }; when("眼镜掉了", p, plus: 0.3) { p.LensY > 8 && !p.Pocket }
    for (kind, name) in [(Pet.OneOne, "数学书"), (Pet.Muddle, "晕了"), (Pet.Bulb, "想通了"), (Pet.Two, "等于二")] { when(name, p, plus: 1) { p.Bits.contains { $0.Bubble && $0.Kind == kind } } }
    p = fresh(4); p.Subject = 1; p.Do("read"); when("编程书", p, plus: 1) { p.Bits.contains { $0.Bubble && $0.Kind > Pet.Restart && $0.Kind < Pet.Symbols } }
    p = fresh(2); p.Party = 0; p.Miss = 1; p.Do("party"); when("伸手去点", p, plus: 0.3) { p.ArmOut > 30 }; when("哆嗦", p, plus: 0.6) { p.Shiver > 0 }; when("偷看", p) { p.Squeeze == 4 }; when("放烟花", p, 90, plus: 0.5) { p.Cake.Shells.contains { $0.Age > 0 } }
    p = fresh(3); p.Party = 1; p.Miss = 0; p.Do("party"); when("怎么没响", p, plus: 1) { p.Wonder > 0 }; when("炸了", p, plus: 0.1) { p.Cake.Blast >= 0 }; when("炸黑了", p, plus: 1.5) { p.Grime == 1 }; when("抖灰", p) { p.Grime < 0.6 }; when("还花着", p, plus: 0.5) { p.Grime <= 0.42 }
    p = fresh(4); p.Party = 2; p.Miss = 0; p.Do("party"); when("跨年", p, plus: 1.4) { p.Cake?.Shells.contains { $0.Kind == Rocket.Year && $0.Age > 0 } == true }
    p = fresh(3); p.Do("listen"); when("戴耳机", p) { p.Phones > 0.4 }; when("听歌", p, plus: 1.7) { p.Grooving }
    p = fresh(4); p.Do("skate"); when("滑雪橇", p) { abs(p.VX) > 200 }; when("撞墙", p, plus: 0.3) { p.Dizzy }; when("冒星星", p, plus: 0.5) { p.Stars }
    p = fresh(5); var t = 0.0; run(p, 2, each: { t += dt; p.CursorX = p.X + 14 * sin(t * 12); p.CursorY = p.Y - 34 }); snap("抚摸", p)
    p = fresh(6); p.Do("news"); when("起风", p) { p.Wind > 0.9 }; when("拍脸上", p) { p.Smack > 0.05 }; when("看不懂", p, plus: 0.5) { p.Baffled > 0 }; when("举给你看", p, plus: 0.5) { p.Rays }
    p = fresh(6); p.Do("clock"); when("掏时间", p, plus: 0.1) { p.HasCard }; when("拍牌子", p) { p.Knocking && p.Tap > 0.8 }
    p = fresh(1); p.Grab(); p.Y -= 40; run(p, 2.6); snap("拎太久", p)
    p = fresh(1); p.Grab(); p.Y = 500; p.Drop(1500, -900); run(p, 0.25); snap("甩飞", p)
    p = fresh(5); p.Grab(); p.Y = 200; p.Drop(0, 0); when("帽子扣住", p, plus: 0.5) { p.HatDown > 11 }
    p = fresh(1); p.Do("snow"); when("滚雪球", p) { p.Scene?.Base != nil && p.Scene.Base.R > 10 }; when("堆好", p, 90) { !p.Building && p.CanPack }
    p.Lift(); p.DragGlobe(p.X + 40, p.Y - 30); snap("包袱", p); p.Globe.Held = false; when("展开", p, plus: 0.25) { p.Scene != nil }; run(p, 3); p.Pack(); run(p, 1); snap("雪花球", p)
    p = fresh(1); p.HatSnow = 1; snap("帽子积雪", p)

    let rows = (tiles.count + cols - 1) / cols, w = cols * W / 2 * k * 2, h = rows * H / 2 * k * 2
    let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setFillColor(CGColor(gray: 0.6, alpha: 1)); c.fill(CGRect(x: 0, y: 0, width: w, height: h))
    c.interpolationQuality = .none
    NSGraphicsContext.current = NSGraphicsContext(cgContext: c, flipped: false)
    for (i, t) in tiles.enumerated() {
        let r = CGRect(x: i % cols * W * k, y: h - (i / cols + 1) * H * k, width: W * k, height: H * k)
        c.draw(t.1.image!, in: r)
        (t.0 as NSString).draw(at: CGPoint(x: r.minX + 8, y: r.maxY - 26), withAttributes: [.font: NSFont.systemFont(ofSize: 18), .foregroundColor: NSColor.white])
    }
    try save(c.makeImage()!, out)
}

/// 把设置、图鉴、更新日志、菜单各画一张。
func pages(_ dir: String) throws {
    PixelFont.folder = URL(fileURLWithPath: "Resources")
    Settings.store = UserDefaults(suiteName: "brickpet-tests")!      // 不碰真正的设置
    Settings.store.removePersistentDomain(forName: "brickpet-tests")
    for f in Fish.All where f.Chance != 5 { Basket.Add(f, f.Chance == 8) }
    for lang in ["zh", "en"] {
        Words.Lang = lang
        let my = Choices(), panel = PixelPanel(1, my, sprite), menu = PixelMenu(1, Point(0, 0), {}, {}, {}, {})
        menu.Unfolded = true
        var shots: [BitmapSource] = []
        for t in 0..<4 { panel.Tab = t; shots.append(panel.Picture()) }
        let garbled = PixelBook(1); garbled.chosen = Fish.All.firstIndex { $0.Odd == 3 }!
        shots += [menu.Picture(), PixelBook(1).Picture(), garbled.Picture(), PixelLog(1).Picture()]
        let k = 1, w = shots.map { $0.PixelWidth + 8 }.reduce(0, +) * k, h = (shots.map(\.PixelHeight).max()! + 8) * k
        let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        c.setFillColor(CGColor(gray: 0.6, alpha: 1)); c.fill(CGRect(x: 0, y: 0, width: w, height: h)); c.interpolationQuality = .none
        var x = 4 * k
        for s in shots { c.draw(s.image!, in: CGRect(x: x, y: h - (s.PixelHeight + 4) * k, width: s.PixelWidth * k, height: s.PixelHeight * k)); x += (s.PixelWidth + 8) * k }
        try save(c.makeImage()!, "\(dir)/pages-\(lang).png")
    }
    Settings.store.removePersistentDomain(forName: "brickpet-tests")
}

/// 更新：看得懂发布信息，签名对不上就不认。整个更新过程在 Tests/update.sh 里试。
func updates() {
    let s = Site(api: "", from: "https://a/dl/", web: ""), v = Updates.Mine
    func json(_ tag: String, _ files: [String], _ from: String = "https://a/dl/") -> Data {
        try! JSONSerialization.data(withJSONObject: ["tag_name": tag, "body": "- x", "assets": files.map { ["name": $0, "browser_download_url": from + $0] }])
    }
    func new(_ d: Data) -> Version? { (try? Updates.read(d, s))?.new?.version }
    let next = "v\(v.a).\(v.b + 1)", both = [Updates.zipName, Updates.sigName]
    check(new(json(next, both + ["claudepet.exe"])) == Version(v.a, v.b + 1, 0), "没看出新版本")
    check(new(json(next, ["claudepet.exe", "claudepet.sig"])) == nil && new(json(next, [Updates.zipName])) == nil, "没有 Mac 安装包也说有新版本")
    check(new(json(next, both, "https://b/dl/")) == nil, "别处的下载地址也认了")
    check(new(json("v\(Updates.Show(v))", both)) == nil && new(json("v0.9", both)) == nil, "旧版本当成新的了")
    check((try? Updates.read(Data("<html>".utf8), s)) == nil, "看不懂的内容应该报错")

    let k = SecKeyCreateRandomKey([kSecAttrKeyType: kSecAttrKeyTypeRSA, kSecAttrKeySizeInBits: 3072] as CFDictionary, nil)!
    let pub = [UInt8](SecKeyCopyExternalRepresentation(SecKeyCopyPublicKey(k)!, nil)! as Data)                   // 30 82 .. 02 82 01 81 00 <384 字节> 02 03 01 00 01
    let xml = "<RSAKeyValue><Modulus>\(Data(pub[9..<393]).base64EncodedString())</Modulus><Exponent>AQAB</Exponent></RSAKeyValue>"
    let file = Data("hello".utf8), sig = Data((SecKeyCreateSignature(k, .rsaSignatureMessagePKCS1v15SHA256, file as CFData, nil)! as Data).base64EncodedString().utf8)
    check(Updates.verify(file, sig, xml), "对的签名不认")
    check(!Updates.verify(Data("hellO".utf8), sig, xml) && !Updates.verify(file, Data("abcd".utf8), xml) && !Updates.verify(file, sig, upstreamKey), "错的签名也认了")
}

let args = CommandLine.arguments
switch args.count > 1 ? args[1] : "actions" {
case "soak": soak(Int(args[2])!)
case "sheet": try sheet(args[2])
case "pages": try pages(args[2])
case "updates": updates()
case "signed": check(Updates.verify(try Data(contentsOf: URL(fileURLWithPath: args[2])), try Data(contentsOf: URL(fileURLWithPath: args[3])), upstreamKey), "签名和程序里的公钥对不上")
default: actions()
}
print("\(args.dropFirst().joined(separator: " "))：\(failures == 0 ? "通过" : "\(failures) 处失败")")
exit(failures == 0 ? 0 : 1)

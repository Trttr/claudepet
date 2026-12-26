import AppKit

// 只有更新功能的小程序，给 Tests/update.sh 用：旧的把自己换成新的，新的报个到就退出。
let folder = Bundle.main.bundleURL.deletingLastPathComponent()
let plan = try! String(contentsOf: folder.appendingPathComponent("plan.txt"), encoding: .utf8).split(separator: "\n").map(String.init)
func say(_ s: String) {
    let h = FileHandle(forWritingAtPath: plan[0])!
    h.seekToEndOfFile(); h.write(Data((s + "\n").utf8)); try? h.close()
}
if Updates.Mine > Version(1, 4, 5) { say("新版已启动 \(Updates.Show(Updates.Mine))"); exit(0) }

Updates.Key = plan[1]
Updates.Sites = plan[2...].map { Site(api: $0 + "/latest.json", from: $0 + "/", web: $0) }
Updates.Patience = 3
Mac.Open = { _ in say("打开网页") }
Updates.Changed = {
    say("\(Updates.Now)")
    switch Updates.Now {
    case .Found: DispatchQueue.main.async { Updates.Install() }
    case .Latest, .Failed: exit(0)
    default: break
    }
}
Updates.Restart = { say("重启"); exit(0) }
DispatchQueue.main.async { Updates.Check() }
DispatchQueue.main.asyncAfter(deadline: .now() + 40) { say("太久了"); exit(1) }
NSApplication.shared.setActivationPolicy(.prohibited)
NSApplication.shared.run()

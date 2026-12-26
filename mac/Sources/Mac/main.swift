import AppKit

let app = NSApplication.shared
app.setActivationPolicy(.accessory)   // 不占 Dock

// 已经有一只了就不再开
let twins = Bundle.main.bundleIdentifier.map(NSRunningApplication.runningApplications(withBundleIdentifier:)) ?? []
if twins.contains(where: { $0.processIdentifier != getpid() }) { exit(0) }

do {
    guard let url = Bundle.main.url(forResource: "pet", withExtension: "svg") else { throw SpriteError("找不到 pet.svg") }
    let program = Program(sprite: try Sprite(data: Data(contentsOf: url)))
    app.delegate = program
    withExtendedLifetime(program) { app.run() }
} catch {
    let alert = NSAlert()
    alert.messageText = Words.App + " " + Words.T("出错了")
    alert.informativeText = error.localizedDescription
    app.activate(ignoringOtherApps: true)
    alert.runModal()
    exit(1)
}

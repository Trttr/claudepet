import CoreAudio
import Foundation

/// 听歌：看有没有音乐软件正在出声。只问系统“哪个程序在往喇叭送声音”，不录音，不读歌名，不需要权限。
///
/// Windows 版还会读喇叭音量的起伏来找节拍；Mac 上那要“系统录音”权限，所以这里不读，
/// 点头用固定的每分钟 100 拍。
final class Ear {
    private let rhythm = Rhythm()
    private let queue = DispatchQueue(label: "ear", qos: .utility)
    private var timer: DispatchSourceTimer?
    private var since = -1.0, lost = -1.0, time = 0.0
    private var playing = false, said: [String: Bool] = [:]
    private(set) var Music = false
    var On = true { didSet { if !On { Music = false; playing = false; since = -1 } } }
    var Beat: Double { rhythm.Beat }
    var Loud: Double { rhythm.Loud }

    func Start() {
        // “音乐”和 Spotify 换歌、暂停时会发通知：旧系统靠它，新系统用它更快知道暂停了
        for name in ["com.apple.Music.playerInfo", "com.spotify.client.PlaybackStateChanged"] {
            DistributedNotificationCenter.default().addObserver(forName: .init(name), object: nil, queue: .main) { [weak self] n in
                self?.said[name] = (n.userInfo?["Player State"] as? String) == "Playing"
            }
        }
        let t = DispatchSource.makeTimerSource(queue: queue)
        t.schedule(deadline: .now() + 1, repeating: 1, leeway: .milliseconds(200))
        t.setEventHandler { [weak self] in
            let loud = Ear.sounding()
            DispatchQueue.main.async { self?.heard(loud) }
        }
        t.resume()
        timer = t
    }

    private func heard(_ apps: [String]?) {
        guard On else { return }
        guard let apps else { playing = said.values.contains(true); return }
        playing = apps.contains { app in
            if app == "com.apple.music" { return said["com.apple.Music.playerInfo"] != false }
            if app.contains("spotify") { return said["com.spotify.client.PlaybackStateChanged"] != false }
            return true
        }
    }

    func Step(_ dt: Double) {
        time += dt
        rhythm.Step(time, dt)
        guard On else { return }
        if playing { lost = -1; if since < 0 { since = time }; if time - since > 1.5 { Music = true } }
        else { since = -1; if lost < 0 { lost = time }; if time - lost > 2.5 { Music = false } }   // 换歌的空档不摘耳机
    }

    /// 是不是音乐软件。浏览器里分不清是歌还是视频，不算。
    static func isPlayer(_ id: String) -> Bool {
        ["music", "spotify", "kugou", "kuwo", "tidal", "deezer", "swinsian", "foobar2000", "plexamp", "coppertino.vox"].contains { id.contains($0) }
            && !["chrome", "safari", "firefox", "edgemac", "brave", "opera", "arc"].contains { id.contains($0) }
    }

    /// 正在出声的音乐软件（小写的 bundle id）。系统太旧、问不到就返回 nil。
    static func sounding() -> [String]? {
        guard #available(macOS 14.2, *) else { return nil }
        func at(_ s: AudioObjectPropertySelector) -> AudioObjectPropertyAddress {
            AudioObjectPropertyAddress(mSelector: s, mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
        }
        var a = at(kAudioHardwarePropertyProcessObjectList), size = UInt32(0)
        let sys = AudioObjectID(kAudioObjectSystemObject)
        guard AudioObjectGetPropertyDataSize(sys, &a, 0, nil, &size) == noErr else { return nil }
        var ids = [AudioObjectID](repeating: 0, count: Int(size) / MemoryLayout<AudioObjectID>.size)
        guard AudioObjectGetPropertyData(sys, &a, 0, nil, &size, &ids) == noErr else { return nil }
        return ids.prefix(Int(size) / MemoryLayout<AudioObjectID>.size).compactMap { id in
            var on = UInt32(0), n = UInt32(4), p = at(kAudioProcessPropertyIsRunningOutput)
            guard AudioObjectGetPropertyData(id, &p, 0, nil, &n, &on) == noErr, on != 0 else { return nil }
            var name: Unmanaged<CFString>?, m = UInt32(MemoryLayout<Unmanaged<CFString>?>.size), b = at(kAudioProcessPropertyBundleID)
            guard AudioObjectGetPropertyData(id, &b, 0, nil, &m, &name) == noErr, let s = name?.takeRetainedValue() as String? else { return nil }
            return isPlayer(s.lowercased()) ? s.lowercased() : nil
        }
    }
}

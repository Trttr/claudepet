import AppKit
import Security

enum Is { case Idle, Checking, Latest, Found, Loading, Failed }

/// 能下载更新的网站。api 查最新版本；只从 from 开头的地址下载；web 是给人看的网页。
struct Site { let api, from, web: String }

/// 更新：去 GitHub 看最新发布的版本号，连不上就去 Gitee，点了才下载。除了普通的网页请求，不发送任何东西。
/// 和 Windows 版的 Updates.cs 一个做法，只是换的是整个 .app。
enum Updates {
    static var Sites = [
        Site(api: "https://api.github.com/repos/Trttr/claudepet/releases/latest", from: "https://github.com/Trttr/claudepet/releases/download/", web: "https://github.com/Trttr/claudepet"),
        Site(api: "https://gitee.com/api/v5/repos/Trttr/brickpet/releases/latest", from: "https://gitee.com/Trttr/brickpet/releases/download/", web: "https://gitee.com/Trttr/brickpet")]
    static let zipName = "BrickPet-mac.zip", sigName = "BrickPet-mac.sig"
    static var Patience = 30.0                       // GitHub 下载超过这么多秒，就换 Gitee
    /// 只装用自己的私钥签过名的程序，放在哪个网站上都一样。这是公钥，和 Windows 版同一把。
    static var Key = upstreamKey
    static var App = Bundle.main.bundleURL
    static let Mine = (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String).flatMap { Version($0) } ?? upstreamVersion

    private static var at = 0                        // 上一次连得上的那个网站
    static var Web: String { Sites[at].web }
    private(set) static var Now = Is.Idle { didSet { Changed() } }
    private(set) static var Next: Version!
    private(set) static var Said: String!            // 新版本的说明，原文
    static var Changed: () -> Void = {}, Restart: () -> Void = {}      // 都在主线程里叫
    private static var found: Release?

    struct Release { let version: Version, zip, sig: URL, said: String? }
    struct Wrong: LocalizedError { let errorDescription: String?; init(_ s: String) { errorDescription = s } }

    static func Show(_ v: Version) -> String { v.c > 0 ? "\(v.a).\(v.b).\(v.c)" : "\(v.a).\(v.b)" }

    private static func work(_ doing: Is, _ a: @escaping @MainActor () async throws -> Void) {
        if Now == .Checking || Now == .Loading { return }
        Now = doing
        Task { @MainActor in
            do { try await a() } catch {             // 没联网、被墙、文件不对：什么都不改
                NSLog("BrickPet 更新没成功：%@", error.localizedDescription)
                Now = .Failed
            }
        }
    }

    static func Check() {
        work(.Checking) {
            for (i, s) in Sites.enumerated() {
                guard let text = try? await fetch(s.api, i == 0 ? 12 : 30), let r = try? read(text, s) else { continue }   // 这个连不上，试下一个
                at = i
                found = r.new
                if let n = r.new { Next = n.version; Said = n.said }
                Now = r.new != nil ? .Found : .Latest
                return
            }
            throw Wrong("两个网站都连不上")
        }
    }

    /// 有没有比现在新、并且带着 Mac 安装包的版本。读不懂就报错。
    static func read(_ text: Data, _ s: Site) throws -> (new: Release?, Void) {
        guard let all = try JSONSerialization.jsonObject(with: text) as? [String: Any],
              let v = (all["tag_name"] as? String).flatMap({ Version($0) }) else { throw Wrong("看不懂 \(s.api)") }
        if v <= Mine { return (nil, ()) }
        func file(_ name: String) -> URL? {
            (all["assets"] as? [[String: Any]] ?? []).lazy.filter { $0["name"] as? String == name }
                .compactMap { $0["browser_download_url"] as? String }.first { $0.hasPrefix(s.from) }.flatMap(URL.init)
        }
        guard let zip = file(zipName), let sig = file(sigName) else { return (nil, ()) }      // 这一版没有 Mac 的，就当没有新版本
        return (Release(version: v, zip: zip, sig: sig, said: all["body"] as? String), ())
    }

    static func Install() {
        guard Now == .Found, let r = found else { return }
        work(.Loading) {
            let home = App.deletingLastPathComponent(), files = FileManager.default
            // 放在不能写的地方，或者刚下载、还没挪过位置（系统会从一个临时的只读位置运行它）：打开网页，让人自己下
            if App.path.contains("/AppTranslocation/") || !files.isWritableFile(atPath: home.path) || !files.isWritableFile(atPath: App.path) {
                Mac.Open(Web + "/releases")
                throw Wrong("程序所在的文件夹不能写")
            }
            let work = try files.url(for: .itemReplacementDirectory, in: .userDomainMask, appropriateFor: App, create: true)
            defer { try? files.removeItem(at: work) }
            let (fresh, from) = try await load(r, at, work)
            at = from
            let old = work.appendingPathComponent("old.app")
            try files.moveItem(at: App, to: old)     // 正在运行的程序可以改名
            do { try files.moveItem(at: fresh, to: App) } catch { try files.moveItem(at: old, to: App); throw error }
            try reopen()
            Restart()
        }
    }

    /// 先从查到新版本的那个网站下，下不动或者文件不对就换另一个；都不行，再回来试一次，这次多等一会儿。
    private static func load(_ first: Release, _ at: Int, _ work: URL) async throws -> (URL, Int) {
        let order = [at] + Sites.indices.filter { $0 != at } + [at]
        var why: Error = Wrong("没有可以下载的地方")
        for (i, n) in order.enumerated() {
            do {
                var r = first
                if i > 0 {
                    guard let again = try read(try await fetch(Sites[n].api, 30), Sites[n]).new else { throw Wrong("那边还没有新版本") }
                    r = again
                }
                let zip = try await fetch(r.zip.absoluteString, i == 0 && n == 0 ? Patience : 300)
                guard verify(zip, try await fetch(r.sig.absoluteString, 30), Key) else { throw Wrong("签名不对") }
                return (try unpack(zip, r.version, work.appendingPathComponent("\(i)")), n)
            } catch { why = error; NSLog("BrickPet 从 %@ 更新没成功：%@", Sites[n].web, error.localizedDescription) }
        }
        throw why
    }

    static func fetch(_ address: String, _ seconds: Double) async throws -> Data {
        guard let url = URL(string: address) else { throw Wrong("地址不对") }
        var ask = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: min(seconds, 60))
        ask.setValue("claudepet", forHTTPHeaderField: "User-Agent")
        let end = Date().addingTimeInterval(seconds), most = 50 << 20
        let (bytes, answer) = try await URLSession.shared.bytes(for: ask)
        guard (answer as? HTTPURLResponse)?.statusCode == 200, answer.expectedContentLength <= most else { throw Wrong("下载不了 \(address)") }
        var all = Data()
        all.reserveCapacity(max(0, Int(answer.expectedContentLength)))
        for try await b in bytes {
            all.append(b)
            if all.count & 0x3FFF == 0, all.count > most || Date() > end { throw Wrong("太大或者太慢") }
        }
        return all
    }

    /// 签名是对整个文件的 RSA + SHA-256，写成 base64。公钥是 .NET 的 XML 写法。
    static func verify(_ file: Data, _ signature: Data, _ key: String) -> Bool {
        func part(_ tag: String) -> [UInt8]? {
            guard let a = key.range(of: "<\(tag)>"), let b = key.range(of: "</\(tag)>") else { return nil }
            return Data(base64Encoded: String(key[a.upperBound..<b.lowerBound])).map(Array.init)
        }
        func der(_ tag: UInt8, _ body: [UInt8]) -> [UInt8] {
            let n = body.count
            return [tag] + (n < 128 ? [UInt8(n)] : n < 256 ? [0x81, UInt8(n)] : [0x82, UInt8(n >> 8), UInt8(n & 255)]) + body
        }
        func int(_ b: [UInt8]) -> [UInt8] { der(2, (b.first ?? 0) > 127 ? [0] + b : b) }
        guard let m = part("Modulus"), let e = part("Exponent"),
              let text = String(data: signature, encoding: .utf8), let sig = Data(base64Encoded: text.trimmingCharacters(in: .whitespacesAndNewlines)),
              let k = SecKeyCreateWithData(Data(der(0x30, int(m) + int(e))) as CFData, [kSecAttrKeyType: kSecAttrKeyTypeRSA, kSecAttrKeyClass: kSecAttrKeyClassPublic] as CFDictionary, nil) else { return false }
        return SecKeyVerifySignature(k, .rsaSignatureMessagePKCS1v15SHA256, file as CFData, sig as CFData, nil)
    }

    /// 解开，看看是不是这个程序、是不是说好的版本、有没有缺东西。
    private static func unpack(_ zip: Data, _ v: Version, _ dir: URL) throws -> URL {
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let file = dir.appendingPathComponent("new.zip"), out = dir.appendingPathComponent("new")
        try zip.write(to: file)
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
        p.arguments = ["-x", "-k", file.path, out.path]
        try p.run(); p.waitUntilExit()
        let app = out.appendingPathComponent("BrickPet.app"), info = NSDictionary(contentsOf: app.appendingPathComponent("Contents/Info.plist"))
        var code: SecStaticCode?
        guard p.terminationStatus == 0, info?["CFBundleIdentifier"] as? String == Bundle.main.bundleIdentifier,
              (info?["CFBundleShortVersionString"] as? String).flatMap({ Version($0) }) == v,
              SecStaticCodeCreateWithPath(app as CFURL, [], &code) == errSecSuccess, let code,
              SecStaticCodeCheckValidity(code, SecCSFlags(rawValue: kSecCSCheckAllArchitectures | kSecCSStrictValidate), nil) == errSecSuccess else { throw Wrong("安装包不对") }
        return app
    }

    /// 等这一个退出，再打开新的。
    private static func reopen() throws {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/sh")
        p.arguments = ["-c", "i=0; while kill -0 \"$1\" 2>/dev/null && [ $i -lt 75 ]; do sleep 0.2; i=$((i+1)); done; exec /usr/bin/open \"$2\"", "sh", "\(getpid())", App.path]
        try p.run()
    }
}

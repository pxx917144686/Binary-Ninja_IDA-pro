import Foundation
import CommonCrypto

enum BinaryNinjaActivator {

    private static let xorKey: UInt32 = 0x553E071F
    private static let dataMarker = Data([0x9c,0x2a,0xaa,0x09,0xa4,0xe2,0x25,0x2b,0x0b,0xa1,0x25,0xdb,0x1e,0x1c,0xd2,0x72,
                                           0x20,0x7d,0x97,0xcc,0xa8,0x44,0x68,0x99])
    private static let originalPublicDERHash = "8ce4389e25ed2b3e084dfdfc88321faff82e072d5b92db602ed236825942de7f"
    private static let lowAddresses: [UInt32] = [0x75e1ec, 0x75e1f8, 0x75e204, 0x75e210, 0x75e21c, 0x75e228, 0x75e234, 0x75e240, 0x75e24c, 0x75e258, 0x75e264, 0x75e270, 0x75e27c, 0x75e288, 0x75e294, 0x75e2a0, 0x75e2ac, 0x75e2b8, 0x75e2c4, 0x75e2d0, 0x75e2dc, 0x75e2e8, 0x75e2f4, 0x75e300, 0x75e30c, 0x75e318, 0x75e324, 0x75e330, 0x75e33c, 0x75e348, 0x75e354, 0x75e360, 0x75e36c, 0x75e378, 0x75e384, 0x75e390, 0x75e39c, 0x75e3a8, 0x75e3b4, 0x75e3c0, 0x75e3cc, 0x75e3d8, 0x75e3e4, 0x75e3f0, 0x75e3fc, 0x75e408, 0x75e414, 0x75e420, 0x75e42c, 0x75e438, 0x75e444, 0x75e450, 0x75e45c, 0x75e468, 0x75e474, 0x75e480, 0x75e48c, 0x75e498, 0x75e4a4, 0x75e4b0, 0x75e4bc, 0x75e4c8, 0x75e4d4, 0x75e4e0, 0x75e4ec, 0x75e4f8, 0x75e504, 0x75e510, 0x75e51c, 0x75e528, 0x75e534, 0x75e540, 0x75e54c, 0x75e558, 0x760a40, 0x760a4c, 0x760a58, 0x760a64, 0x760a78, 0x760a84, 0x760a90, 0x760a9c, 0x760aa8, 0x760ab4, 0x760ac0, 0x760acc, 0x760ad8, 0x760ae4, 0x760af0, 0x760afc, 0x760b08, 0x760b14, 0x760b20, 0x760b2c, 0x760b38, 0x760b44, 0x760b50, 0x760b5c, 0x760b68, 0x760b74, 0x760b80, 0x760b8c, 0x760b98, 0x760ba4, 0x760bb0, 0x760bbc, 0x760bc8, 0x760bd4, 0x760be0, 0x760bec, 0x760bf8, 0x760c04, 0x760c10, 0x760c1c, 0x760c28, 0x760c34, 0x760c40, 0x760c4c, 0x760c58, 0x760c64, 0x760c70, 0x760c7c, 0x760c88, 0x760c94, 0x760ca0, 0x760cac, 0x760cb8, 0x760cc4, 0x760cd0, 0x760cdc, 0x760ce8, 0x760cf4, 0x760d00, 0x760d0c, 0x760d18, 0x760d24, 0x760d30, 0x760d3c, 0x760d48, 0x760d54, 0x760d60, 0x760d6c, 0x760d78, 0x760d84, 0x760d90, 0x760d9c, 0x760da8, 0x760a70]
    private static let highAddresses: [UInt32] = [0x75e1f0, 0x75e1fc, 0x75e208, 0x75e214, 0x75e220, 0x75e22c, 0x75e238, 0x75e244, 0x75e250, 0x75e25c, 0x75e268, 0x75e274, 0x75e280, 0x75e28c, 0x75e298, 0x75e2a4, 0x75e2b0, 0x75e2bc, 0x75e2c8, 0x75e2d4, 0x75e2e0, 0x75e2ec, 0x75e2f8, 0x75e304, 0x75e310, 0x75e31c, 0x75e328, 0x75e334, 0x75e340, 0x75e34c, 0x75e358, 0x75e364, 0x75e370, 0x75e37c, 0x75e388, 0x75e394, 0x75e3a0, 0x75e3ac, 0x75e3b8, 0x75e3c4, 0x75e3d0, 0x75e3dc, 0x75e3e8, 0x75e3f4, 0x75e400, 0x75e40c, 0x75e418, 0x75e424, 0x75e430, 0x75e43c, 0x75e448, 0x75e454, 0x75e460, 0x75e46c, 0x75e478, 0x75e484, 0x75e490, 0x75e49c, 0x75e4a8, 0x75e4b4, 0x75e4c0, 0x75e4cc, 0x75e4d8, 0x75e4e4, 0x75e4f0, 0x75e4fc, 0x75e508, 0x75e514, 0x75e520, 0x75e52c, 0x75e538, 0x75e544, 0x75e550, 0x75e55c, 0x760a44, 0x760a50, 0x760a5c, 0x760a68, 0x760a7c, 0x760a88, 0x760a94, 0x760aa0, 0x760aac, 0x760ab8, 0x760ac4, 0x760ad0, 0x760adc, 0x760ae8, 0x760af4, 0x760b00, 0x760b0c, 0x760b18, 0x760b24, 0x760b30, 0x760b3c, 0x760b48, 0x760b54, 0x760b60, 0x760b6c, 0x760b78, 0x760b84, 0x760b90, 0x760b9c, 0x760ba8, 0x760bb4, 0x760bc0, 0x760bcc, 0x760bd8, 0x760be4, 0x760bf0, 0x760bfc, 0x760c08, 0x760c14, 0x760c20, 0x760c2c, 0x760c38, 0x760c44, 0x760c50, 0x760c5c, 0x760c68, 0x760c74, 0x760c80, 0x760c8c, 0x760c98, 0x760ca4, 0x760cb0, 0x760cbc, 0x760cc8, 0x760cd4, 0x760ce0, 0x760cec, 0x760cf8, 0x760d04, 0x760d10, 0x760d1c, 0x760d28, 0x760d34, 0x760d40, 0x760d4c, 0x760d58, 0x760d64, 0x760d70, 0x760d7c, 0x760d88, 0x760d94, 0x760da0, 0x760dac, 0x760a74]

    private struct PatchError: LocalizedError {
        let message: String
        var errorDescription: String? { message }
    }

    private static func fail(_ m: String) throws -> Never { throw PatchError(message: m) }

    private static func run(_ exe: String, _ args: [String]) throws -> String {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: exe)
        p.arguments = args
        let out = Pipe(); let err = Pipe()
        p.standardOutput = out; p.standardError = err
        do { try p.run() } catch { throw PatchError(message: "无法启动 \(exe): \(error.localizedDescription)") }
        p.waitUntilExit()
        let so = String(data: out.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        let se = String(data: err.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        if p.terminationStatus != 0 {
            throw PatchError(message: "\(exe) 失败(\(p.terminationStatus)): \((se.isEmpty ? so : se).trimmingCharacters(in: .whitespacesAndNewlines))")
        }
        return so
    }

    private static func u32(_ d: Data, _ off: Int) -> UInt32 {
        return UInt32(d[off]) | UInt32(d[off+1]) << 8 | UInt32(d[off+2]) << 16 | UInt32(d[off+3]) << 24
    }

    private static func putU32(_ d: inout Data, _ off: Int, _ v: UInt32) {
        d[off] = UInt8(v & 0xff); d[off+1] = UInt8((v >> 8) & 0xff)
        d[off+2] = UInt8((v >> 16) & 0xff); d[off+3] = UInt8((v >> 24) & 0xff)
    }

    private static func sha256(_ data: Data) -> [UInt8] {
        var h = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        data.withUnsafeBytes { buf in
            _ = CC_SHA256(buf.baseAddress, CC_LONG(data.count), &h)
        }
        return h
    }

    private static func md5(_ data: Data) -> [UInt8] {
        var h = [UInt8](repeating: 0, count: Int(CC_MD5_DIGEST_LENGTH))
        data.withUnsafeBytes { buf in
            _ = CC_MD5(buf.baseAddress, CC_LONG(data.count), &h)
        }
        return h
    }

    private static func rc4(key: [UInt8], data: [UInt8]) -> [UInt8] {
        var s = Array(0..<256)
        var j = 0
        for i in 0..<256 { j = (j + s[i] + Int(key[i % key.count])) & 0xff; s.swapAt(i, j) }
        var out = [UInt8](repeating: 0, count: data.count)
        var i = 0; j = 0
        for k in 0..<data.count {
            i = (i + 1) & 0xff; j = (j + s[i]) & 0xff; s.swapAt(i, j)
            out[k] = data[k] ^ UInt8(s[(s[i] + s[j]) & 0xff])
        }
        return out
    }

    private static func makeLicenseData() -> String {
        var prefix = [UInt8](repeating: 0, count: 256)
        for i in 0..<256 { prefix[i] = UInt8.random(in: 0...255) }
        let key = md5(Data(prefix))
        let tail = rc4(key: key, data: Array(dataMarker))
        return Data(prefix + tail).base64EncodedString()
    }

    private static func hex16(_ data: Data) -> String { data.map { String(format: "%02x", $0) }.joined() }

    private static func keyWords(from der: Data) -> [UInt32] {
        var pad = der
        pad.append(contentsOf: [0, 0])
        return (0..<74).map { u32(pad, $0 * 4) ^ xorKey }
    }

    private static func patchTables(_ data: inout Data, newWords: [UInt32]) throws {
        guard newWords.count == 74 else { throw PatchError(message: "new key word count") }
        for t in 0..<2 {
            let base = t * 74
            for i in 0..<74 {
                let word = newWords[i]
                let la = Int(lowAddresses[base + i])
                let ha = Int(highAddresses[base + i])
                guard la + 4 <= data.count, ha + 4 <= data.count else { throw PatchError(message: "公钥表地址越界") }
                let lw = u32(data, la), hw = u32(data, ha)
                guard (lw & 0xFFE00000) == 0x52800000, (hw & 0xFFE00000) == 0x72A00000 else {
                    throw PatchError(message: "不是 Binary Ninja 6.0.10601 的 arm64 core（公钥表指令不符）")
                }
                let nl = (lw & ~(0xffff << 5)) | ((word & 0xffff) << 5)
                let nh = (hw & ~(0xffff << 5)) | (((word >> 16) & 0xffff) << 5)
                putU32(&data, la, nl); putU32(&data, ha, nh)
            }
        }
    }

    private static func stripInjectedFrameworkLoads(_ data: inout Data) -> [String] {
        guard data.count >= 32 else { return [] }
        let ncmds = Int(u32(data, 16)); let sizeofcmds = Int(u32(data, 20))
        guard 32 + sizeofcmds <= data.count else { return [] }
        let start = 32; let end = 32 + sizeofcmds
        var off = start; var kept = Data(); var removed = 0
        var removedNames: [String] = []
        for _ in 0..<ncmds {
            guard off + 8 <= end else { break }
            let cmd = u32(data, off); let sz = Int(u32(data, off + 4))
            guard sz >= 8, off + sz <= end else { break }
            var drop = false
            if cmd == 0x0C || cmd == 0x80000018 {
                let no = Int(u32(data, off + 8))
                if no >= 0 && off + no < off + sz {
                    let nd = data.subdata(in: (off + no)..<(off + sz))
                    let n = String(data: nd, encoding: .utf8)?.split(separator: "\0").first.map(String.init) ?? ""
                    let isInjectedFrameworkDylib = n.hasPrefix("@executable_path/../Frameworks/") && !n.contains(".framework/")
                    if isInjectedFrameworkDylib {
                        drop = true
                        removed += 1
                        removedNames.append((n as NSString).lastPathComponent)
                    }
                }
            }
            if !drop { kept.append(data.subdata(in: off..<(off + sz))) }
            off += sz
        }
        if removed == 0 { return [] }
        var newCmds = kept
        if newCmds.count < sizeofcmds { newCmds.append(Data(count: sizeofcmds - newCmds.count)) }
        data.replaceSubrange(start..<end, with: newCmds)
        putU32(&data, 16, UInt32(ncmds - removed))
        putU32(&data, 20, UInt32(kept.count))
        return removedNames
    }

    private static func thinWithLipo(_ source: URL, arch: String, out: URL) throws {
        _ = try run("/usr/bin/lipo", ["-thin", arch, "-output", out.path, source.path])
    }

    private static func extractArm64(_ source: URL, out: URL) throws {
        let arches = try run("/usr/bin/lipo", ["-archs", source.path])
            .split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == "\t" })
            .map(String.init)
        guard arches.contains("arm64") else {
            throw PatchError(message: "\(source.lastPathComponent) 不含 arm64 架构，找不到需要处理的程序")
        }
        try? FileManager.default.removeItem(at: out)
        if arches.count == 1 {
            try FileManager.default.copyItem(at: source, to: out)
        } else {
            try thinWithLipo(source, arch: "arm64", out: out)
        }
    }

    private static func codesignAdhoc(_ path: URL) throws {
        _ = try run("/usr/bin/codesign", ["--force", "--sign", "-", "--timestamp=none", path.path])
    }

    private static func dateStringNow() -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(secondsFromGMT: 0)
        f.dateFormat = "EEE, dd MMM yyyy HH:mm:ss 'GMT'"
        return f.string(from: Date())
    }

    private static var licenseURL: URL {
        let env = ProcessInfo.processInfo.environment["BN_USER_DIRECTORY"]
        let dir = env ?? (NSHomeDirectory() as NSString).appendingPathComponent("Library/Application Support/Binary Ninja")
        return URL(fileURLWithPath: (dir as NSString).appendingPathComponent("license.dat"))
    }

    private static var backupDir: URL {
        let dir = (NSHomeDirectory() as NSString).appendingPathComponent("Library/Application Support/Binary Ninja/bn_activation_backup")
        return URL(fileURLWithPath: dir)
    }

    private static func backupIfNeeded(_ src: URL, _ name: String) throws -> URL? {
        guard FileManager.default.fileExists(atPath: src.path) else { return nil }
        try FileManager.default.createDirectory(at: backupDir, withIntermediateDirectories: true)
        let dst = backupDir.appendingPathComponent(name)
        if !FileManager.default.fileExists(atPath: dst.path) {
            try FileManager.default.copyItem(at: src, to: dst)
        }
        return dst
    }

    static func activate(app: IDAAppInfo,
                         userName: String = "pxx",
                         userEmail: String = "pxx917144686@pxx.com",
                         progress: @escaping (String) -> Void,
                         completion: @escaping (Bool, String) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            var messages: [String] = []
            func log(_ s: String) { messages.append(s); DispatchQueue.main.async { progress(s) } }
            let fm = FileManager.default
            let work = fm.temporaryDirectory.appendingPathComponent("bn_activate_\(UUID().uuidString)")
            do {
                try fm.createDirectory(at: work, withIntermediateDirectories: true)
                defer { try? fm.removeItem(at: work) }

                let appURL = URL(fileURLWithPath: app.path)
                let plistURL = appURL.appendingPathComponent("Contents/Info.plist")
                if let plist = NSDictionary(contentsOf: plistURL) as? [String: Any],
                   let rawVersion = plist["CFBundleShortVersionString"] as? String {
                    let lower = rawVersion.lowercased()
                    if lower.contains("free") {
                        let shown = rawVersion.replacingOccurrences(of: "_free", with: "")
                        throw PatchError(message: "这是官方 Binary Ninja Free \(shown)（免费版），本身不需要激活。\n请改选 Binary Ninja 后再激活。")
                    }
                }
                let coreURL = appURL.appendingPathComponent("Contents/MacOS/libbinaryninjacore.1.dylib")
                let mainURL = appURL.appendingPathComponent("Contents/MacOS/binaryninja")
                guard fm.fileExists(atPath: coreURL.path), fm.fileExists(atPath: mainURL.path) else {
                    throw PatchError(message: "未找到 Binary Ninja 6.0.10601 的 core/main\n检查目录: \(appURL.path)/Contents/MacOS")
                }

                log("正在生成 RSA-2048 密钥...")
                let priv = work.appendingPathComponent("priv.pem")
                let pubDer = work.appendingPathComponent("pub.der")
                let msg = work.appendingPathComponent("msg.bin")
                let sig = work.appendingPathComponent("sig.bin")
                _ = try run("/usr/bin/openssl", ["genrsa", "-out", priv.path, "2048"])
                _ = try run("/usr/bin/openssl", ["rsa", "-in", priv.path, "-pubout", "-outform", "DER", "-out", pubDer.path])
                let der = try Data(contentsOf: pubDer)
                guard der.count == 294, der.prefix(4) == Data([0x30,0x82,0x01,0x22]) else {
                    throw PatchError(message: "生成的 RSA-2048 公钥 DER 不符合期望")
                }
                let newWords = keyWords(from: der)

                log("正在生成并签署 license...")
                let serial = hex16(Data((0..<16).map { _ in UInt8.random(in: 0...255) }))
                let created = dateStringNow()
                let dataField = makeLicenseData()
                let count = 32
                let product = "Binary Ninja Personal"
                let type = "User"
                let msgString = [product, userEmail, serial, created, type, String(count), dataField].joined(separator: "\0")
                try Data(msgString.utf8).write(to: msg)
                _ = try run("/usr/bin/openssl", ["dgst", "-sha256", "-sign", priv.path, "-out", sig.path, msg.path])
                let sigData = try Data(contentsOf: sig)
                guard sigData.count == 256 else { throw PatchError(message: "签名长度异常") }
                var license: [String: Any] = [
                    "product": product, "email": userEmail, "serial": serial, "created": created,
                    "type": type, "count": count, "data": dataField,
                    "signature": sigData.base64EncodedString()
                ]
                let licData = try JSONSerialization.data(withJSONObject: [license], options: [.prettyPrinted, .sortedKeys])

                log("正在备份原始 core / main / license...")
                _ = try backupIfNeeded(coreURL, "libbinaryninjacore.1.dylib.orig")
                _ = try backupIfNeeded(mainURL, "binaryninja.orig")
                _ = try backupIfNeeded(licenseURL, "license.dat.orig")

                log("正在替换 core 中的 2 份公钥表并生成 arm64 core...")
                let arm = work.appendingPathComponent("core.arm64")
                try extractArm64(coreURL, out: arm)
                var armBytes = try Data(contentsOf: arm)
                try patchTables(&armBytes, newWords: newWords)
                try armBytes.write(to: coreURL, options: .atomic)
                try codesignAdhoc(coreURL)

                log("正在清理第三方注入依赖并生成 arm64-only main...")
                let marm = work.appendingPathComponent("main.arm64")
                try extractArm64(mainURL, out: marm)
                var ma = try Data(contentsOf: marm)
                let removedLoads = stripInjectedFrameworkLoads(&ma)
                if !removedLoads.isEmpty {
                    log("已移除 \(removedLoads.count) 个第三方注入 dylib 的加载命令并重签 main")
                } else {
                    log("main arm64 未发现第三方注入 dylib")
                }
                try ma.write(to: mainURL, options: .atomic)
                try codesignAdhoc(mainURL)

                var removedFiles = 0
                for name in removedLoads {
                    let injectedURL = appURL.appendingPathComponent("Contents/Frameworks/\(name)")
                    if fm.fileExists(atPath: injectedURL.path) {
                        try fm.removeItem(at: injectedURL)
                        removedFiles += 1
                    }
                }
                if removedFiles > 0 {
                    log("已删除 \(removedFiles) 个第三方注入 dylib 文件")
                }

                log("正在写入 license...")
                let dir = licenseURL.deletingLastPathComponent()
                try fm.createDirectory(at: dir, withIntermediateDirectories: true)
                try licData.write(to: licenseURL, options: .atomic)
                let ok = fm.fileExists(atPath: licenseURL.path)
                if !ok { throw PatchError(message: "license 写入失败") }
                log("license 已写入: \(licenseURL.path)")
                log("序列号: \(serial)")
                log("完成。请完全退出并重新启动 Binary Ninja。")
                DispatchQueue.main.async { completion(true, messages.joined(separator: "\n")) }
            } catch {
                DispatchQueue.main.async { completion(false, "激活失败: \(error.localizedDescription)\n" + messages.joined(separator: "\n")) }
            }
        }
    }
}

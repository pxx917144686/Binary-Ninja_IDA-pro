import Foundation

enum BinaryNinjaLocalizer {
    static let payloadDirName = "bn_translate"
    static let dylibName = "bn_translate.dylib"
    static let dobbyName = "libdobby.dylib"
    static let jsonName = "bn_translations.json"
    static let pluginFileName = "bn_hanhua.py"

    static var bnSupportDir: String {
        (NSHomeDirectory() as NSString).appendingPathComponent("Library/Application Support/Binary Ninja")
    }

    static var payloadDir: String {
        (bnSupportDir as NSString).appendingPathComponent(payloadDirName)
    }

    static var pluginPath: String {
        (bnSupportDir as NSString).appendingPathComponent("plugins/\(pluginFileName)")
    }

    static func detectApps() -> [IDAAppInfo] {
        var results: [IDAAppInfo] = []
        var seenPaths = Set<String>()

        let searchDirs = [
            "/Applications",
            (NSHomeDirectory() as NSString).appendingPathComponent("Applications"),
            (NSHomeDirectory() as NSString).appendingPathComponent("Desktop"),
            (NSHomeDirectory() as NSString).appendingPathComponent("Downloads")
        ]

        let fm = FileManager.default

        for dir in searchDirs {
            guard let contents = try? fm.contentsOfDirectory(atPath: dir) else { continue }
            for name in contents {
                if name.hasPrefix("Binary Ninja") && name.hasSuffix(".app") {
                    let appPath = (dir as NSString).appendingPathComponent(name)
                    let realPath = (appPath as NSString).resolvingSymlinksInPath
                    if seenPaths.contains(realPath) { continue }
                    seenPaths.insert(realPath)

                    let macosDir = (realPath as NSString).appendingPathComponent("Contents/MacOS")
                    guard fm.fileExists(atPath: (macosDir as NSString).appendingPathComponent("binaryninja")) else { continue }

                    var version = name
                        .replacingOccurrences(of: "Binary Ninja", with: "")
                        .replacingOccurrences(of: ".app", with: "")
                        .trimmingCharacters(in: .whitespaces)

                    if version.isEmpty {
                        let plistPath = (realPath as NSString).appendingPathComponent("Contents/Info.plist")
                        if let dict = NSDictionary(contentsOfFile: plistPath),
                           let v = dict["CFBundleShortVersionString"] as? String {
                            version = v
                        }
                    }

                    let isPatched = fm.fileExists(atPath: (payloadDir as NSString).appendingPathComponent(dylibName))
                        && fm.fileExists(atPath: pluginPath)

                    results.append(IDAAppInfo(
                        path: realPath,
                        version: version,
                        isPatched: isPatched,
                        isActivated: true,
                        kind: .binaryNinja
                    ))
                }
            }
        }

        return results
    }

    static func install(app: IDAAppInfo, progress: @escaping (String) -> Void, completion: @escaping (Bool, String) -> Void) {
        let fm = FileManager.default

        DispatchQueue.global(qos: .userInitiated).async {
            var messages: [String] = []

            progress("正在准备汉化文件...")
            do {
                try fm.createDirectory(atPath: payloadDir, withIntermediateDirectories: true)

                let payloads: [(data: Data, name: String)] = [
                    (Data(BNBundle.translateDylibData), dylibName),
                    (Data(BNBundle.dobbyDylibData), dobbyName),
                    (Data(BNBundle.translationsData), jsonName)
                ]
                for payload in payloads {
                    let dest = (payloadDir as NSString).appendingPathComponent(payload.name)
                    try payload.data.write(to: URL(fileURLWithPath: dest))
                    try fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: dest)
                }
                messages.append("汉化文件已写入")

                progress("正在安装加载插件...")
                let pluginDir = (pluginPath as NSString).deletingLastPathComponent
                try fm.createDirectory(atPath: pluginDir, withIntermediateDirectories: true)

                let pluginCode = """
import ctypes
import os
try:
    _dylib = os.path.expanduser("~/Library/Application Support/Binary Ninja/\(payloadDirName)/\(dylibName)")
    ctypes.CDLL(_dylib, mode=ctypes.RTLD_GLOBAL)
except Exception as _e:
    print("[bn_hanhua] load failed:", _e)
"""
                try pluginCode.write(toFile: pluginPath, atomically: true, encoding: .utf8)
                messages.append("加载插件已安装")

                DispatchQueue.main.async {
                    completion(true, messages.joined(separator: "\n"))
                }
            } catch {
                completion(false, "安装失败: \(error.localizedDescription)\n" + messages.joined(separator: "\n"))
            }
        }
    }

    static func uninstall(app: IDAAppInfo, progress: @escaping (String) -> Void, completion: @escaping (Bool, String) -> Void) {
        let fm = FileManager.default

        DispatchQueue.global(qos: .userInitiated).async {
            var messages: [String] = []

            progress("正在删除加载插件...")
            if fm.fileExists(atPath: pluginPath) {
                try? fm.removeItem(atPath: pluginPath)
                messages.append("已删除加载插件")
            }

            progress("正在删除汉化文件...")
            if fm.fileExists(atPath: payloadDir) {
                try? fm.removeItem(atPath: payloadDir)
                messages.append("已删除汉化文件")
            }

            DispatchQueue.main.async {
                completion(true, messages.joined(separator: "\n"))
            }
        }
    }
}

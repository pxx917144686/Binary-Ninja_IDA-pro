import Foundation

enum AppKind: Equatable {
    case ida
    case binaryNinja
}

struct IDAAppInfo: Identifiable {
    let id = UUID()
    let path: String
    let version: String
    let isPatched: Bool
    let isActivated: Bool
    var kind: AppKind = .ida
    var macosDir: String {
        (path as NSString).appendingPathComponent("Contents/MacOS")
    }
    var displayName: String {
        switch kind {
        case .ida:
            return "IDA Pro \(version)"
        case .binaryNinja:
            if version.lowercased().contains("free") {
                return "Binary Ninja Free \(version.replacingOccurrences(of: "_free", with: ""))"
            }
            return "Binary Ninja \(version)"
        }
    }
}

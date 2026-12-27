import Foundation
import SwiftUI
import Combine

enum AppSection: String, CaseIterable, Identifiable {
    case localization = "汉化管理"
    case translation = "翻译管理"
    case activation = "激活"
    case about = "关于"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .localization: return "globe"
        case .translation: return "character.book.closed.fill"
        case .activation: return "key.fill"
        case .about: return "info.circle"
        }
    }
}

struct IDAAppModel: Identifiable, Equatable {
    let id = UUID()
    let path: String
    let version: String
    let kind: AppKind
    let localizationStatus: String
    let activationStatus: String

    init(path: String, version: String, kind: AppKind = .ida, localizationStatus: String, activationStatus: String) {
        self.path = path
        self.version = version
        self.kind = kind
        self.localizationStatus = localizationStatus
        self.activationStatus = activationStatus
    }

    var name: String {
        (path as NSString).lastPathComponent
    }

    var displayName: String {
        switch kind {
        case .ida:
            return "IDA Professional \(version)"
        case .binaryNinja:
            if version.lowercased().contains("free") {
                return "Binary Ninja Free \(version.replacingOccurrences(of: "_free", with: ""))"
            }
            return "Binary Ninja \(version)"
        }
    }

    static func == (lhs: IDAAppModel, rhs: IDAAppModel) -> Bool {
        lhs.path == rhs.path
    }
}

@MainActor
class AppState: ObservableObject {
    @Published var currentSection: AppSection = .localization
    @Published var idaApps: [IDAAppModel] = []
    @Published var selectedApp: IDAAppModel?
    @Published var isProcessing = false
    @Published var logOutput = ""
    @Published var showAlert = false
    @Published var alertTitle = ""
    @Published var alertMessage = ""

    let audioManager = AudioManager.shared

    
    @Published var userName = "auth"
    @Published var userEmail = "pxx917144686@pxx.com"
    @Published var expiryDate = "2033-12-31 23:59:59"

    init() {
        scanIDAApps()
        audioManager.play()
        applyAppIcon()
    }
    
    private func applyAppIcon() {
        guard let icon = NSImage(named: "AppIcon"), let styled = icon.asMacOSAppIcon() else { return }
        NSWorkspace.shared.setIcon(styled, forFile: Bundle.main.bundlePath)
        NSApp.applicationIconImage = styled
    }

    func selectApp(_ app: IDAAppModel) {
        selectedApp = app
    }

    func scanIDAApps() {
        isProcessing = true
        logOutput = "正在扫描应用..."

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let apps = IDALocalizer.detectApps() + BinaryNinjaLocalizer.detectApps()
            let models = apps.map { info in
                IDAAppModel(
                    path: info.path,
                    version: info.version,
                    kind: info.kind,
                    localizationStatus: info.isPatched ? "已安装汉化" : "未安装汉化",
                    activationStatus: info.isActivated ? "已激活" : "未激活"
                )
            }

            DispatchQueue.main.async {
                guard let self = self else { return }
                self.idaApps = models
                if let selectedPath = self.selectedApp?.path,
                   let updated = models.first(where: { $0.path == selectedPath }) {
                    self.selectedApp = updated
                } else {
                    self.selectedApp = models.first
                }
                self.logOutput += "\n✅ 找到 \(models.count) 个应用"
                self.isProcessing = false
            }
        }
    }

    private func findIDAAppInfo(from model: IDAAppModel) -> IDAAppInfo? {
        let all = IDALocalizer.detectApps() + BinaryNinjaLocalizer.detectApps()
        return all.first { $0.path == model.path }
    }

    func installLocalization() {
        guard let app = selectedApp else { return }
        isProcessing = true
        logOutput = "正在为 \(app.displayName) 安装汉化..."
        let appPath = app.path
        
        DispatchQueue.global(qos: .userInitiated).async {
            let allApps = IDALocalizer.detectApps() + BinaryNinjaLocalizer.detectApps()
            let info = allApps.first { $0.path == appPath }
            
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                guard let info = info else {
                    self.logOutput += "\n❌ 未找到对应应用"
                    self.isProcessing = false
                    return
                }
                self.runLocalizationInstall(app: info)
            }
        }
    }
    
    private func runLocalizationInstall(app: IDAAppInfo) {
        DispatchQueue.global(qos: .userInitiated).async {
            let progress: (String) -> Void = { msg in
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    self.logOutput += "\n\(msg)"
                }
            }
            let completion: (Bool, String) -> Void = { success, message in
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    if success {
                        self.logOutput += "\n✅ 汉化安装成功\n\(message)"
                        self.showSuccess(title: "汉化安装成功", message: message)
                    } else {
                        self.logOutput += "\n❌ 安装失败\n\(message)"
                        self.showError(title: "安装失败", message: message)
                    }
                    self.scanIDAApps()
                }
            }
            switch app.kind {
            case .ida:
                IDALocalizer.install(app: app, progress: progress, completion: completion)
            case .binaryNinja:
                BinaryNinjaLocalizer.install(app: app, progress: progress, completion: completion)
            }
        }
    }

    func uninstallLocalization() {
        guard let app = selectedApp else { return }
        isProcessing = true
        logOutput = "正在为 \(app.displayName) 卸载汉化..."
        let appPath = app.path
        
        DispatchQueue.global(qos: .userInitiated).async {
            let allApps = IDALocalizer.detectApps() + BinaryNinjaLocalizer.detectApps()
            let info = allApps.first { $0.path == appPath }
            
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                guard let info = info else {
                    self.logOutput += "\n❌ 未找到对应应用"
                    self.isProcessing = false
                    return
                }
                self.runLocalizationUninstall(app: info)
            }
        }
    }
    
    private func runLocalizationUninstall(app: IDAAppInfo) {
        DispatchQueue.global(qos: .userInitiated).async {
            let progress: (String) -> Void = { msg in
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    self.logOutput += "\n\(msg)"
                }
            }
            let completion: (Bool, String) -> Void = { success, message in
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    if success {
                        self.logOutput += "\n✅ 汉化已卸载\n\(message)"
                        self.showSuccess(title: "汉化已卸载", message: message)
                    } else {
                        self.logOutput += "\n❌ 卸载失败\n\(message)"
                        self.showError(title: "卸载失败", message: message)
                    }
                    self.scanIDAApps()
                }
            }
            switch app.kind {
            case .ida:
                IDALocalizer.uninstall(app: app, progress: progress, completion: completion)
            case .binaryNinja:
                BinaryNinjaLocalizer.uninstall(app: app, progress: progress, completion: completion)
            }
        }
    }

    func activate() {
        guard let app = selectedApp else { return }
        isProcessing = true
        logOutput = "正在激活 \(app.displayName)..."
        let appPath = app.path
        let name = userName
        let email = userEmail
        let expiry = expiryDate
        
        DispatchQueue.global(qos: .userInitiated).async {
            let allApps = IDALocalizer.detectApps() + BinaryNinjaLocalizer.detectApps()
            let info = allApps.first { $0.path == appPath }
            
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                guard let info = info else {
                    self.logOutput += "\n❌ 未找到对应应用"
                    self.isProcessing = false
                    return
                }
                self.runActivation(app: info, userName: name, userEmail: email, expiryDate: expiry)
            }
        }
    }
    
    private func runActivation(app: IDAAppInfo, userName: String, userEmail: String, expiryDate: String) {
        DispatchQueue.global(qos: .userInitiated).async {
            let progress: (String) -> Void = { msg in
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    self.logOutput += "\n\(msg)"
                }
            }
            let completion: (Bool, String) -> Void = { success, message in
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    if success {
                        self.logOutput += "\n✅ 激活成功\n\(message)"
                        self.showSuccess(title: "激活成功", message: message)
                    } else {
                        self.logOutput += "\n❌ 激活失败\n\(message)"
                        self.showError(title: "激活失败", message: message)
                    }
                    self.scanIDAApps()
                }
            }
            switch app.kind {
            case .ida:
                IDAActivator.activate(app: app, userName: userName, userEmail: userEmail,
                                      expiryDate: expiryDate, progress: progress, completion: completion)
            case .binaryNinja:
                BinaryNinjaActivator.activate(app: app, userName: userName, userEmail: userEmail,
                                             progress: progress, completion: completion)
            }
        }
    }

    private func showSuccess(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }

    private func showError(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

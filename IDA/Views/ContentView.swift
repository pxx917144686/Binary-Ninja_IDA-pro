import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        rootView
            .alert(appState.alertTitle, isPresented: $appState.showAlert) {
                Button("确定", role: .cancel) { }
            } message: {
                Text(appState.alertMessage)
            }
    }

    private var rootView: some View {
        splitView
    }

    private var splitView: some View {
        NavigationSplitView {
            SidebarView()
                .navigationSplitViewColumnWidth(min: 230, ideal: 270, max: 320)
        } detail: {
            DetailView()
        }
    }
}

struct SidebarView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        List(selection: $appState.currentSection) {
            Section("功能") {
                ForEach(AppSection.allCases) { section in
                    NavigationLink(value: section) {
                        HStack(spacing: 10) {
                            IDAColorfulIcon(systemName: section.icon, size: 14)
                                .frame(width: 20, height: 20)
                            Text(section.rawValue)
                                .font(.system(size: 14, weight: .medium))
                        }
                        .padding(.vertical, 4)
                    }
                }
            }

            Section("检测到的应用") {
                if appState.idaApps.isEmpty {
                    Text("未检测到应用")
                        .foregroundColor(.secondary)
                        .font(.system(size: 12))
                        .padding(.vertical, 8)
                } else {
                    ForEach(appState.idaApps) { app in
                        DetectedAppRow(
                            app: app,
                            isSelected: appState.selectedApp?.path == app.path
                        ) {
                            appState.selectApp(app)
                        }
                    }
                }

                Button {
                    appState.scanIDAApps()
                } label: {
                    HStack(spacing: 6) {
                        IDAColorfulIcon(systemName: "arrow.clockwise", size: 12)
                        Text("重新扫描")
                            .font(.system(size: 12))
                    }
                }
                .buttonStyle(.plain)
                .foregroundColor(.accentColor)
                .padding(.top, 4)
            }
        }
        .listStyle(.sidebar)
        .navigationTitle("测试工具 · Binary Ninja 工具箱")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    appState.audioManager.toggle()
                } label: {
                    IDAColorfulIcon(systemName: appState.audioManager.isPlaying ? "speaker.wave.2.fill" : "speaker.slash.fill", size: 14)
                }
            }
        }
    }
}

/// 检测到的应用卡片：图标始终保持与 app.path 一致，名称允许换行，不再截断。
struct DetectedAppRow: View {
    let app: IDAAppModel
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: 10) {
                Image(nsImage: NSWorkspace.shared.icon(forFile: app.path))
                    .resizable()
                    .scaledToFit()
                    .frame(width: 34, height: 34)
                    .cornerRadius(7)
                    .frame(width: 40, height: 40)

                VStack(alignment: .leading, spacing: 4) {
                    Text(app.displayName)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.primary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 8) {
                        statusText(app.localizationStatus == "已安装汉化" ? "已汉化" : "未汉化",
                                   active: app.localizationStatus == "已安装汉化")
                        statusText(app.activationStatus, active: app.activationStatus == "已激活")
                    }
                }

                Spacer(minLength: 0)
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color.accentColor.opacity(0.16) : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.accentColor.opacity(0.45) : Color.clear, lineWidth: 1)
            )
            .contentShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .id(app.path)
    }

    private func statusText(_ text: String, active: Bool) -> some View {
        Text(active ? "✓ \(text)" : text)
            .font(.system(size: 11))
            .foregroundColor(active ? .green : .secondary)
    }
}

struct DetailView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Group {
            switch appState.currentSection {
            case .localization:
                LocalizationView()
            case .translation:
                TranslationView()
            case .activation:
                ActivationView()
            case .about:
                AboutView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .windowBackgroundColor))
    }
}


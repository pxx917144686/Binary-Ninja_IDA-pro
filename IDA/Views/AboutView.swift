import SwiftUI

struct AboutView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                VStack(spacing: 16) {
                    if let icon = NSImage(named: "AppIcon")?.asMacOSAppIcon() {
                        Image(nsImage: icon)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 80, height: 80)
                    }

                    VStack(spacing: 6) {
                        Text("测试工具")
                            .font(.system(size: 28, weight: .bold))

                        Text("macOS 工具箱")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.top, 40)

                VStack(alignment: .leading, spacing: 16) {
                    Text("👉看看源代码")
                        .font(.system(size: 16, weight: .semibold))

                    Link(destination: URL(string: "https://github.com/pxx917144686")!) {
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.accentColor.opacity(0.12))
                                    .frame(width: 36, height: 36)

                                IDAColorfulIcon(systemName: "person.fill", size: 16)
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text("pxx917144686")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.primary)

                                Text("github.com/pxx917144686")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            IDAColorfulIcon(systemName: "arrow.up.right.square", size: 14)
                        }
                    }
                }
                .padding(24)
                .frame(maxWidth: 480, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(nsColor: .controlBackgroundColor))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.secondary.opacity(0.15), lineWidth: 1)
                )

                Text("仅供学习")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 28)
        }
    }

    private func downloadRow(systemName: String, title: String, detail: String) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.accentColor.opacity(0.12))
                    .frame(width: 36, height: 36)

                IDAColorfulIcon(systemName: systemName, size: 16)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)

                Text(detail)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }

            Spacer(minLength: 0)

            IDAColorfulIcon(systemName: "arrow.up.right.square", size: 14)
        }
    }

}

import SwiftUI

struct AppSelectionSheet: View {
    let association: FileAssociation
    let onChoose: (AppInfo) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var apps: [AppInfo] = []
    @State private var searchText = ""
    @State private var isLoading = true

    private var filteredApps: [AppInfo] {
        let keyword = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !keyword.isEmpty else { return apps }

        return apps.filter { app in
            app.name.lowercased().contains(keyword)
            || app.bundleIdentifier.lowercased().contains(keyword)
            || (app.path?.lowercased().contains(keyword) ?? false)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("选择 .\(association.ext) 的默认打开 App")
                        .font(.title3.bold())
                        .lineLimit(1)
                        .truncationMode(.middle)

                    if let currentApp = association.currentApp {
                        Text("当前：\(currentApp.name)  ·  \(currentApp.bundleIdentifier)")
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    } else {
                        Text("当前没有默认打开 App")
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)

                Spacer(minLength: 8)

                Button("关闭") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
            }
            .padding()

            Divider()

            TextField("搜索 App、bundle identifier 或路径", text: $searchText)
                .textFieldStyle(.roundedBorder)
                .padding()

            if isLoading {
                VStack(spacing: 12) {
                    ProgressView()
                    Text("正在读取可打开 .\(association.ext) 的 App…")
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .truncationMode(.tail)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if filteredApps.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "app.badge")
                        .font(.system(size: 42))
                        .foregroundStyle(.secondary)

                    Text("没有找到可打开 .\(association.ext) 的 App")
                        .font(.headline)
                        .lineLimit(2)
                        .truncationMode(.tail)
                        .multilineTextAlignment(.center)

                    Text("LaunchServices 没有返回该后缀的处理程序。")
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding()
            } else {
                List(filteredApps) { app in
                    AppSelectionRow(
                        app: app,
                        isCurrent: app.bundleIdentifier == association.currentApp?.bundleIdentifier
                    )
                    .contentShape(Rectangle())
                    .onTapGesture {
                        onChoose(app)
                        dismiss()
                    }
                    .padding(.vertical, 6)
                }
                .listStyle(.inset)
            }
        }
        .frame(minWidth: 600, idealWidth: 680, minHeight: 460, idealHeight: 520)
        .task {
            await loadApps()
        }
    }

    @MainActor
    private func loadApps() async {
        isLoading = true

        let foundApps = await Task.detached(priority: .userInitiated) {
            getAllAppsWithExt(association.ext)
        }.value

        apps = foundApps
        isLoading = false
    }
}

private struct AppSelectionRow: View {
    let app: AppInfo
    let isCurrent: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(nsImage: getIcon(for: app))
                .resizable()
                .frame(width: 32, height: 32)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(app.name)
                    .font(.headline)
                    .lineLimit(1)
                    .truncationMode(.tail)

                Text(app.bundleIdentifier)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)

                if let path = app.path {
                    Text(path)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
            }
            .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)

            if isCurrent {
                Label("当前", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .lineLimit(1)
                    .fixedSize()
            } else {
                Text("设为默认")
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .fixedSize()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

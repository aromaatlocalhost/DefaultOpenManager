import SwiftUI

struct AllAppsView: View {
    @StateObject private var viewModel = AllAppsViewModel()
    @State private var searchText = ""
    @State private var selectedApp: AppInfo?

    private var filteredApps: [AppInfo] {
        let keyword = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !keyword.isEmpty else { return viewModel.apps }

        return viewModel.apps.filter { app in
            app.name.lowercased().contains(keyword)
            || app.bundleIdentifier.lowercased().contains(keyword)
            || (app.path?.lowercased().contains(keyword) ?? false)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            Divider()

            if viewModel.isLoading {
                VStack(spacing: 12) {
                    ProgressView()
                    Text("正在查找所有能打开文件的 App…")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if filteredApps.isEmpty {
                emptyState
            } else {
                List(filteredApps) { app in
                    AppRowView(app: app)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedApp = app
                        }
                        .padding(.vertical, 4)
                }
                .listStyle(.inset)
            }

            footer
        }
        .searchable(text: $searchText, prompt: "搜索 App 名称、bundle identifier 或路径")
        .toolbar {
            ToolbarItem {
                Button {
                    viewModel.refresh()
                } label: {
                    Label("刷新", systemImage: "arrow.clockwise")
                }
                .disabled(viewModel.isLoading)
            }
        }
        .sheet(item: $selectedApp) { app in
            AppSupportedTypesSheet(app: app)
        }
        .alert("提示", isPresented: Binding(
            get: { viewModel.alertMessage != nil },
            set: { newValue in
                if !newValue { viewModel.alertMessage = nil }
            }
        )) {
            Button("好") { viewModel.alertMessage = nil }
        } message: {
            Text(viewModel.alertMessage ?? "")
        }
        .task {
            viewModel.refreshIfNeeded()
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 6) {
                Text("所有可打开文件的 App")
                    .font(.title2.bold())
                    .lineLimit(1)
                    .truncationMode(.tail)

                Text("点击某个 App 后，可以查看它声明支持的所有文件类型，并直接更改这些类型的默认打开方式。")
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .truncationMode(.tail)
            }
            .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)

            Spacer(minLength: 8)
        }
        .padding()
    }

    private var footer: some View {
        HStack {
            Text("显示 \(filteredApps.count) / \(viewModel.apps.count) 个 App")
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.tail)

            Spacer(minLength: 8)

            if let status = viewModel.statusMessage {
                Text(status)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .font(.footnote)
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.bar)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "app.dashed")
                .font(.system(size: 44))
                .foregroundStyle(.secondary)

            Text(searchText.isEmpty ? "没有找到可打开文件的 App" : "没有匹配的 App")
                .font(.headline)
                .lineLimit(1)
                .truncationMode(.tail)

            Text(searchText.isEmpty ? "请确认 /Applications 或 ~/Applications 中存在可打开文件的 App。" : "请调整搜索条件后再试。")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

private struct AppRowView: View {
    let app: AppInfo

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

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityLabel("\(app.name)，\(app.bundleIdentifier)")
    }
}

import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct ContentView: View {
    var body: some View {
        TabView {
            ExtensionAssociationsView()
                .tabItem {
                    Label("按文件类型", systemImage: "doc.on.doc")
                }

            AllAppsView()
                .tabItem {
                    Label("按 App", systemImage: "app.connected.to.app.below.fill")
                }
        }
        .frame(minWidth: 720, minHeight: 560)
    }
}

private struct ExtensionAssociationsView: View {
    @StateObject private var viewModel = FileAssociationViewModel()
    @State private var selectedAssociation: FileAssociation?
    @State private var searchText = ""

    private var filteredAssociations: [FileAssociation] {
        let keyword = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !keyword.isEmpty else { return viewModel.associations }

        return viewModel.associations.filter { association in
            association.ext.lowercased().contains(keyword)
            || (association.currentApp?.name.lowercased().contains(keyword) ?? false)
            || (association.currentApp?.bundleIdentifier.lowercased().contains(keyword) ?? false)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            Divider()

            if viewModel.isLoading {
                VStack(spacing: 12) {
                    ProgressView()
                    Text("正在扫描用户目录中的文件后缀，并读取当前默认打开 App…")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                FileAssociationListView(
                    associations: filteredAssociations,
                    emptyTitle: searchText.isEmpty ? "未扫描到文件后缀" : "没有匹配的文件后缀",
                    emptyDescription: searchText.isEmpty ? "请确认当前用户目录下存在带后缀的文件，或点击工具栏刷新。" : "请调整搜索条件后再试。",
                    assignedSectionTitle: "已有默认打开方式",
                    unassignedSectionTitle: "没有打开方式的文件后缀",
                    showsUnassignedByDefault: false
                ) { association in
                    selectedAssociation = association
                }
            }

            footer
        }
        .searchable(text: $searchText, prompt: "搜索后缀、App 名称或 bundle identifier")
        .toolbar {
            ToolbarItemGroup {
                Button {
                    viewModel.refresh()
                } label: {
                    Label("刷新", systemImage: "arrow.clockwise")
                }
                .disabled(viewModel.isLoading)

                Button {
                    importConfig()
                } label: {
                    Label("恢复 JSON", systemImage: "square.and.arrow.down")
                }
                .disabled(viewModel.isLoading)

                Button {
                    exportConfig()
                } label: {
                    Label("保存 JSON", systemImage: "square.and.arrow.up")
                }
                .disabled(viewModel.associations.isEmpty)
            }
        }
        .sheet(item: $selectedAssociation) { association in
            AppSelectionSheet(association: association) { app in
                viewModel.setDefault(app, for: association)
            }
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
                Text("默认打开方式管理器")
                    .font(.title2.bold())
                    .lineLimit(1)
                    .truncationMode(.tail)

                Text("默认只显示已有打开方式的文件后缀；没有打开方式的后缀会折叠在下方。点击任意行可更改。")
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .truncationMode(.tail)
            }

            Spacer()
        }
        .padding()
    }

    private var footer: some View {
        HStack {
            Text("显示 \(filteredAssociations.count) / \(viewModel.associations.count) 个后缀")
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.tail)

            Spacer()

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

    private func exportConfig() {
        let panel = NSSavePanel()
        panel.canCreateDirectories = true
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "DefaultOpenManagerConfig.json"

        guard panel.runModal() == .OK, let url = panel.url else { return }
        viewModel.exportConfig(to: url)
    }

    private func importConfig() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true

        guard panel.runModal() == .OK, let url = panel.url else { return }
        viewModel.restoreConfig(from: url)
    }
}

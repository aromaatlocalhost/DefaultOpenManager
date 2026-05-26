import SwiftUI

struct AppSupportedTypesSheet: View {
    let app: AppInfo

    @Environment(\.dismiss) private var dismiss
    @State private var associations: [FileAssociation] = []
    @State private var selectedAssociation: FileAssociation?
    @State private var searchText = ""
    @State private var isLoading = true
    @State private var alertMessage: String?

    private var filteredAssociations: [FileAssociation] {
        let keyword = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !keyword.isEmpty else { return associations }

        return associations.filter { association in
            association.ext.lowercased().contains(keyword)
            || (association.currentApp?.name.lowercased().contains(keyword) ?? false)
            || (association.currentApp?.bundleIdentifier.lowercased().contains(keyword) ?? false)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            Divider()

            TextField("搜索文件类型、当前打开 App 或 bundle identifier", text: $searchText)
                .textFieldStyle(.roundedBorder)
                .padding()

            if isLoading {
                VStack(spacing: 12) {
                    ProgressView()
                    Text("正在读取 \(app.name) 能打开的文件类型…")
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .truncationMode(.tail)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                FileAssociationListView(
                    associations: filteredAssociations,
                    emptyTitle: searchText.isEmpty ? "没有找到 \(app.name) 声明支持的文件类型" : "没有匹配的文件类型",
                    emptyDescription: searchText.isEmpty ? "该 App 可能没有在 Info.plist 中声明 CFBundleDocumentTypes。" : "请调整搜索条件后再试。",
                    assignedSectionTitle: "当前已有打开方式",
                    unassignedSectionTitle: "当前没有打开方式的文件类型",
                    showsUnassignedByDefault: true
                ) { association in
                    selectedAssociation = association
                }
            }

            footer
        }
        .frame(minWidth: 620, idealWidth: 760, minHeight: 520, idealHeight: 580)
        .task {
            await loadAssociations()
        }
        .sheet(item: $selectedAssociation) { association in
            AppSelectionSheet(association: association) { chosenApp in
                setDefault(chosenApp, for: association)
            }
        }
        .alert("提示", isPresented: Binding(
            get: { alertMessage != nil },
            set: { newValue in
                if !newValue { alertMessage = nil }
            }
        )) {
            Button("好") { alertMessage = nil }
        } message: {
            Text(alertMessage ?? "")
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(nsImage: getIcon(for: app))
                .resizable()
                .frame(width: 40, height: 40)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(app.name)
                    .font(.title3.bold())
                    .lineLimit(1)
                    .truncationMode(.tail)

                Text(app.bundleIdentifier)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)

            Spacer(minLength: 8)

            Button("关闭") {
                dismiss()
            }
            .keyboardShortcut(.cancelAction)
        }
        .padding()
    }

    private var footer: some View {
        HStack(spacing: 8) {
            Text("显示 \(filteredAssociations.count) / \(associations.count) 个文件类型")
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.tail)

            Spacer(minLength: 8)

            Text("点击任意文件类型可更改默认打开方式")
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.tail)
        }
        .font(.footnote)
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.bar)
    }

    private func loadAssociations() async {
        isLoading = true

        associations = await Task.detached(priority: .userInitiated) {
            getAllExtsWithApp(app.bundleIdentifier).map { ext in
                FileAssociation(ext: ext, currentApp: getAppWithExt(ext))
            }
        }.value

        isLoading = false
    }

    private func setDefault(_ chosenApp: AppInfo, for association: FileAssociation) {
        do {
            try setDefaultApp(bundleIdentifier: chosenApp.bundleIdentifier, forExtension: association.ext)

            if let index = associations.firstIndex(where: { $0.ext == association.ext }) {
                associations[index].currentApp = chosenApp
            }

            alertMessage = ".\(association.ext) 已设置为 \(chosenApp.name)"
        } catch {
            alertMessage = "设置 .\(association.ext) 的默认打开方式失败：\(error.localizedDescription)"
        }
    }
}

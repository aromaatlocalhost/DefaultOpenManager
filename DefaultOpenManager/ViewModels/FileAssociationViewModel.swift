import Foundation

@MainActor
final class FileAssociationViewModel: ObservableObject {
    @Published var associations: [FileAssociation] = []
    @Published var isLoading = false
    @Published var statusMessage: String?
    @Published var alertMessage: String?

    private var hasLoaded = false

    func refreshIfNeeded() {
        guard !hasLoaded else { return }
        refresh()
    }

    func refresh() {
        hasLoaded = true
        isLoading = true
        statusMessage = nil

        Task {
            let loadedAssociations = await Self.loadAssociations()
            associations = loadedAssociations
            isLoading = false
            statusMessage = "上次刷新：\(Date.now.formatted(date: .omitted, time: .shortened))"
        }
    }

    func setDefault(_ app: AppInfo, for association: FileAssociation) {
        do {
            try setDefaultApp(bundleIdentifier: app.bundleIdentifier, forExtension: association.ext)

            if let index = associations.firstIndex(where: { $0.ext == association.ext }) {
                associations[index].currentApp = app
            }

            statusMessage = ".\(association.ext) 已设置为 \(app.name)"
        } catch {
            alertMessage = "设置 .\(association.ext) 的默认打开方式失败：\(error.localizedDescription)"
        }
    }

    func exportConfig(to url: URL) {
        do {
            try storeConfig(associations, to: url)
            alertMessage = "已保存当前配置到：\n\(url.path)"
        } catch {
            alertMessage = "保存配置失败：\(error.localizedDescription)"
        }
    }

    func restoreConfig(from url: URL) {
        isLoading = true

        Task {
            do {
                let results = try await Task.detached(priority: .userInitiated) {
                    try ConfigStorage.restoreConfig(from: url)
                }.value

                let loadedAssociations = await Self.loadAssociations()
                associations = loadedAssociations

                let successCount = results.filter(\.success).count
                let failedResults = results.filter { !$0.success }

                if failedResults.isEmpty {
                    alertMessage = "已恢复 \(successCount) 项默认打开方式。"
                } else {
                    let failedText = failedResults.prefix(5).map { ".\($0.ext): \($0.errorMessage ?? "未知错误")" }.joined(separator: "\n")
                    alertMessage = "已恢复 \(successCount) 项，失败 \(failedResults.count) 项。\n\n\(failedText)"
                }

                statusMessage = "恢复完成：\(Date.now.formatted(date: .omitted, time: .shortened))"
            } catch {
                alertMessage = "恢复配置失败：\(error.localizedDescription)"
            }

            isLoading = false
        }
    }

    private static func loadAssociations() async -> [FileAssociation] {
        await Task.detached(priority: .userInitiated) {
            getAllExts().map { ext in
                FileAssociation(ext: ext, currentApp: getAppWithExt(ext))
            }
        }.value
    }
}

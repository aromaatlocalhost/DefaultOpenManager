import Foundation

@MainActor
final class AllAppsViewModel: ObservableObject {
    @Published var apps: [AppInfo] = []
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
            apps = await Task.detached(priority: .userInitiated) {
                getAllApp()
            }.value

            isLoading = false
            statusMessage = "上次刷新：\(Date.now.formatted(date: .omitted, time: .shortened))"
        }
    }
}

import Foundation

func getAllExts() -> [String] {
    let fileManager = FileManager.default
    let homeURL = fileManager.homeDirectoryForCurrentUser.standardizedFileURL
    let libraryPath = homeURL.appendingPathComponent("Library").standardizedFileURL.path

    guard let enumerator = fileManager.enumerator(
        at: homeURL,
        includingPropertiesForKeys: [.isDirectoryKey, .isPackageKey],
        options: [.skipsHiddenFiles, .skipsPackageDescendants],
        errorHandler: { _, _ in true }
    ) else {
        return []
    }

    var extensions = Set<String>()

    for case let url as URL in enumerator {
        let standardizedPath = url.standardizedFileURL.path

        if standardizedPath == libraryPath || standardizedPath.hasPrefix(libraryPath + "/") {
            enumerator.skipDescendants()
            continue
        }

        let values = try? url.resourceValues(forKeys: [.isDirectoryKey])
        if values?.isDirectory == true {
            continue
        }

        let ext = UTTypeHelper.normalizedExtension(url.pathExtension)
        if UTTypeHelper.isUsefulFilenameExtension(ext) {
            extensions.insert(ext)
        }
    }

    return extensions.sorted {
        $0.localizedStandardCompare($1) == .orderedAscending
    }
}

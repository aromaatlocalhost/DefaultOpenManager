import Foundation
import AppKit

func getAllApp() -> [AppInfo] {
    let fileManager = FileManager.default
    let searchRoots = [
        URL(fileURLWithPath: "/Applications"),
        URL(fileURLWithPath: "/System/Applications"),
        fileManager.homeDirectoryForCurrentUser.appendingPathComponent("Applications")
    ]

    var appsByBundleIdentifier: [String: AppInfo] = [:]

    for root in searchRoots {
        guard fileManager.fileExists(atPath: root.path),
              let enumerator = fileManager.enumerator(
                at: root,
                includingPropertiesForKeys: [.isDirectoryKey, .isPackageKey],
                options: [.skipsHiddenFiles],
                errorHandler: { _, _ in true }
              ) else {
            continue
        }

        for case let url as URL in enumerator {
            guard url.pathExtension == "app" else { continue }
            enumerator.skipDescendants()

            guard let appInfo = AppInfo.fromAppURL(url),
                  appDeclaresDocumentTypes(url) else {
                continue
            }

            appsByBundleIdentifier[appInfo.bundleIdentifier] = appInfo
        }
    }

    return appsByBundleIdentifier.values.sorted {
        $0.name.localizedStandardCompare($1.name) == .orderedAscending
    }
}

private func appDeclaresDocumentTypes(_ url: URL) -> Bool {
    guard let bundle = Bundle(url: url),
          let documentTypes = bundle.object(forInfoDictionaryKey: "CFBundleDocumentTypes") as? [[String: Any]] else {
        return false
    }

    return documentTypes.isEmpty == false
}

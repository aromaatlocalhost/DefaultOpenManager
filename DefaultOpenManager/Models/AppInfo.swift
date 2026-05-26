import Foundation
import AppKit

struct AppInfo: Identifiable, Codable, Hashable {
    var id: String { bundleIdentifier }

    let bundleIdentifier: String
    let name: String
    let path: String?

    var appURL: URL? {
        if let path {
            return URL(fileURLWithPath: path)
        }

        return NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleIdentifier)
    }
}

extension AppInfo {
    static func fromBundleIdentifier(_ bundleIdentifier: String) -> AppInfo? {
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleIdentifier) else {
            return nil
        }

        return fromAppURL(url)
    }

    static func placeholder(bundleIdentifier: String) -> AppInfo {
        AppInfo(bundleIdentifier: bundleIdentifier, name: bundleIdentifier, path: nil)
    }

    static func fromAppURL(_ url: URL) -> AppInfo? {
        guard let bundle = Bundle(url: url),
              let bundleIdentifier = bundle.bundleIdentifier else {
            return nil
        }

        let displayName =
            bundle.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
            ?? bundle.object(forInfoDictionaryKey: "CFBundleName") as? String
            ?? url.deletingPathExtension().lastPathComponent

        return AppInfo(
            bundleIdentifier: bundleIdentifier,
            name: displayName,
            path: url.path
        )
    }
}

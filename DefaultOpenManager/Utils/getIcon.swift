import Foundation
import AppKit

func getIcon(for app: AppInfo) -> NSImage {
    if let appURL = app.appURL {
        return NSWorkspace.shared.icon(forFile: appURL.path)
    }

    return NSWorkspace.shared.icon(forFileType: "app")
}

func getIcon(bundleIdentifier: String) -> NSImage {
    if let app = AppInfo.fromBundleIdentifier(bundleIdentifier) {
        return getIcon(for: app)
    }

    return NSWorkspace.shared.icon(forFileType: "app")
}

import Foundation
import AppKit
import UniformTypeIdentifiers

func getAllExtsWithApp(_ bundleIdentifier: String) -> [String] {
    guard let appURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleIdentifier),
          let bundle = Bundle(url: appURL),
          let documentTypes = bundle.object(forInfoDictionaryKey: "CFBundleDocumentTypes") as? [[String: Any]] else {
        return []
    }

    var extensions = Set<String>()

    for documentType in documentTypes {
        if let declaredExtensions = documentType["CFBundleTypeExtensions"] as? [String] {
            for ext in declaredExtensions {
                let normalized = UTTypeHelper.normalizedExtension(ext)
                if UTTypeHelper.isUsefulFilenameExtension(normalized) {
                    extensions.insert(normalized)
                }
            }
        }

        if let contentTypes = documentType["LSItemContentTypes"] as? [String] {
            for contentType in contentTypes {
                for ext in UTTypeHelper.filenameExtensions(fromContentTypeIdentifier: contentType) {
                    if UTTypeHelper.isUsefulFilenameExtension(ext) {
                        extensions.insert(ext)
                    }
                }
            }
        }
    }

    return extensions.sorted {
        $0.localizedStandardCompare($1) == .orderedAscending
    }
}

import Foundation
import CoreServices

func getAllAppsWithExt(_ ext: String) -> [AppInfo] {
    guard let contentType = UTTypeHelper.contentTypeIdentifier(forExtension: ext),
          let unmanagedHandlers = LSCopyAllRoleHandlersForContentType(contentType as CFString, .all),
          let bundleIdentifiers = unmanagedHandlers.takeRetainedValue() as? [String] else {
        return []
    }

    var seen = Set<String>()

    return bundleIdentifiers
        .filter { seen.insert($0).inserted }
        .map { bundleIdentifier in
            AppInfo.fromBundleIdentifier(bundleIdentifier)
            ?? AppInfo.placeholder(bundleIdentifier: bundleIdentifier)
        }
        .sorted { lhs, rhs in
            lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
        }
}

import Foundation
import CoreServices

func getAppWithExt(_ ext: String) -> AppInfo? {
    guard let contentType = UTTypeHelper.contentTypeIdentifier(forExtension: ext),
          let unmanagedHandler = LSCopyDefaultRoleHandlerForContentType(contentType as CFString, .all) else {
        return nil
    }

    let bundleIdentifier = unmanagedHandler.takeRetainedValue() as String

    return AppInfo.fromBundleIdentifier(bundleIdentifier)
    ?? AppInfo.placeholder(bundleIdentifier: bundleIdentifier)
}

import Foundation
import CoreServices

enum DefaultAppSetterError: LocalizedError {
    case invalidExtension(String)
    case launchServicesFailure(OSStatus)
    case urlSchemeFailure(OSStatus)

    var errorDescription: String? {
        switch self {
        case .invalidExtension(let ext):
            return "无法为 .\(ext) 生成内容类型标识符"
        case .launchServicesFailure(let status):
            return "LaunchServices 返回错误码 \(status)"
        case .urlSchemeFailure(let status):
            return "设置 URL Scheme 处理程序失败，错误码 \(status)"
        }
    }
}

func setDefaultApp(bundleIdentifier: String, forExtension ext: String) throws {
    guard let contentType = UTTypeHelper.contentTypeIdentifier(forExtension: ext) else {
        throw DefaultAppSetterError.invalidExtension(ext)
    }

    let status = LSSetDefaultRoleHandlerForContentType(
        contentType as CFString,
        .all,
        bundleIdentifier as CFString
    )

    guard status == noErr else {
        throw DefaultAppSetterError.launchServicesFailure(status)
    }
}

func setDefaultHandler(bundleIdentifier: String, forURLScheme scheme: String) throws {
    let status = LSSetDefaultHandlerForURLScheme(
        scheme as CFString,
        bundleIdentifier as CFString
    )

    guard status == noErr else {
        throw DefaultAppSetterError.urlSchemeFailure(status)
    }
}

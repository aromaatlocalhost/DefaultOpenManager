import Foundation
import UniformTypeIdentifiers

enum UTTypeHelper {
    static func normalizedExtension(_ ext: String) -> String {
        ext
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "."))
            .lowercased()
    }

    static func contentTypeIdentifier(forExtension ext: String) -> String? {
        let normalized = normalizedExtension(ext)
        guard !normalized.isEmpty else { return nil }

        return UTType(filenameExtension: normalized)?.identifier
    }

    static func filenameExtensions(fromContentTypeIdentifier identifier: String) -> Set<String> {
        guard let type = UTType(identifier) else { return [] }

        var result = Set<String>()

        if let preferred = type.preferredFilenameExtension {
            result.insert(normalizedExtension(preferred))
        }

        let tags = type.tags[.filenameExtension] ?? []
        for tag in tags {
            let normalized = normalizedExtension(tag)
            if !normalized.isEmpty {
                result.insert(normalized)
            }
        }

        return result
    }

    static func isUsefulFilenameExtension(_ ext: String) -> Bool {
        let normalized = normalizedExtension(ext)

        guard !normalized.isEmpty,
              normalized != "*",
              normalized.count <= 32 else {
            return false
        }

        return normalized.range(
            of: #"^[a-z0-9][a-z0-9_+\-]*$"#,
            options: .regularExpression
        ) != nil
    }
}

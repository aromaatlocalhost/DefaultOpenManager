import Foundation

struct DefaultOpenConfig: Codable {
    let version: Int
    let createdAt: Date
    let associations: [StoredAssociation]
}

struct StoredAssociation: Codable, Hashable {
    let ext: String
    let bundleIdentifier: String
}

enum ConfigStorage {
    static func storeConfig(_ associations: [FileAssociation], to url: URL) throws {
        let storedAssociations = associations.compactMap { association -> StoredAssociation? in
            guard let bundleIdentifier = association.currentApp?.bundleIdentifier else {
                return nil
            }

            return StoredAssociation(
                ext: association.ext,
                bundleIdentifier: bundleIdentifier
            )
        }

        let config = DefaultOpenConfig(
            version: 1,
            createdAt: Date(),
            associations: storedAssociations
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601

        let data = try encoder.encode(config)
        try data.write(to: url, options: [.atomic])
    }
}

func storeConfig(_ associations: [FileAssociation], to url: URL) throws {
    try ConfigStorage.storeConfig(associations, to: url)
}

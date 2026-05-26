import Foundation

struct RestoreResult: Hashable {
    let ext: String
    let bundleIdentifier: String
    let success: Bool
    let errorMessage: String?
}

extension ConfigStorage {
    @discardableResult
    static func restoreConfig(from url: URL) throws -> [RestoreResult] {
        let data = try Data(contentsOf: url)

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let config = try decoder.decode(DefaultOpenConfig.self, from: data)

        return config.associations.map { association in
            do {
                try setDefaultApp(
                    bundleIdentifier: association.bundleIdentifier,
                    forExtension: association.ext
                )

                return RestoreResult(
                    ext: association.ext,
                    bundleIdentifier: association.bundleIdentifier,
                    success: true,
                    errorMessage: nil
                )
            } catch {
                return RestoreResult(
                    ext: association.ext,
                    bundleIdentifier: association.bundleIdentifier,
                    success: false,
                    errorMessage: error.localizedDescription
                )
            }
        }
    }
}

@discardableResult
func restoreConfig(from url: URL) throws -> [RestoreResult] {
    try ConfigStorage.restoreConfig(from: url)
}

import Foundation

struct FileAssociation: Identifiable, Hashable {
    var id: String { ext }

    let ext: String
    var currentApp: AppInfo?
}

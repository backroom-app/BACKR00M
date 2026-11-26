import Foundation

enum AppleStorefront {
    static var code: String { code(region: Locale.current.region?.identifier) }

    static func code(region: String?) -> String {
        "us"
    }
}

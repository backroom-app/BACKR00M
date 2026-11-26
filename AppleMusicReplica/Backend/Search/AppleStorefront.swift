import Foundation

enum AppleStorefront {
    static var code: String { code(region: Locale.current.region?.identifier) }

    static func code(region: String?) -> String {
        guard let region, region.count == 2, region.allSatisfy(\.isLetter) else { return "us" }
        return region.lowercased()
    }
}

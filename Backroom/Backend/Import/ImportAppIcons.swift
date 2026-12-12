import Foundation

@MainActor
final class ImportAppIcons: ObservableObject {
    static let shared = ImportAppIcons()

    @Published private(set) var icons: [ImportService: URL] = [:]
    private var asked = false

    func load() async {
        guard !asked else { return }
        asked = true
        let ids = ImportService.allCases.map(\.appStoreID).joined(separator: ",")
        guard let rows = try? await ITunesProvider.results(.lookup, ["id": ids], what: "import app icons") else {
            asked = false
            return
        }
        var found: [ImportService: URL] = [:]
        for row in rows {
            guard let icon = ITunesProvider.appIcon(row, side: 120), let service = ImportService(appStoreID: icon.id) else { continue }
            found[service] = icon.url
        }
        icons = found
    }
}

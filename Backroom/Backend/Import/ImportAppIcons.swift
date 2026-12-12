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
            guard let id = row.int("trackId").map(String.init), let service = ImportService(appStoreID: id),
                  let url = SearchHTTP.artworkSized(row.string("artworkUrl512") ?? row.string("artworkUrl100"), to: 120) else { continue }
            found[service] = url
        }
        icons = found
    }
}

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
            let number = (row["trackId"] as? Int) ?? (row["trackId"] as? Double).map { Int($0) }
            let art = (row["artworkUrl512"] as? String) ?? (row["artworkUrl100"] as? String)
            guard let id = number.map(String.init), let service = ImportService(appStoreID: id),
                  let url = SearchHTTP.artworkSized(art, to: 120) else { continue }
            found[service] = url
        }
        icons = found
    }
}

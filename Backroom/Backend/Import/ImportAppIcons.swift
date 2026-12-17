import Foundation

@MainActor
final class ImportAppIcons: ObservableObject {
    static let shared = ImportAppIcons()

    private struct Unanswered: Error {}

    private static let key = "icons"

    private let store = Store<String, [String: URL]>(StorePolicy(
        name: "ImportAppIcons",
        version: 1,
        memoryLimit: 1,
        isFresh: { _, _ in true },
        persistence: .memory
    ))

    var icons: [ImportService: URL] {
        let found = store.cached(Self.key).value ?? [:]
        return Dictionary(uniqueKeysWithValues: found.compactMap { id, url in ImportService(rawValue: id).map { ($0, url) } })
    }

    func load() async {
        if case .fresh = store.peek(Self.key) { return }
        let ids = ImportService.allCases.map(\.appStoreID).joined(separator: ",")
        let loaded = try? await store.value(Self.key, subject: "Import app icons") { _ in
            guard let rows = try? await ITunesProvider.results(.lookup, ["id": ids], what: "import app icons") else {
                throw Unanswered()
            }
            var found: [String: URL] = [:]
            for row in rows {
                guard let icon = ITunesProvider.appIcon(row, side: 120), let service = ImportService(appStoreID: icon.id) else { continue }
                found[service.rawValue] = icon.url
            }
            return found
        }
        guard loaded != nil else { return }
        objectWillChange.send()
    }
}

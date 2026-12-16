import Foundation

@MainActor
final class CommunityModuleSearch: ObservableObject {
    static let shared = CommunityModuleSearch()

    @Published private(set) var entries: [CommunityModules.Entry] = []
    @Published private(set) var note: String?
    @Published private(set) var isLoading = false

    private struct Limited: Error {
        let until: Date?
    }

    private struct Unanswered: Error {}

    private static let key = "list"
    private var waitUntil: Date?

    private let store = Store<String, [CommunityModules.Entry]>(StorePolicy(
        name: "CommunityModules",
        version: 1,
        memoryLimit: 1,
        isFresh: { _, age in age < CommunityModules.freshFor },
        persistence: .memory
    ))

    private init() {}

    func load() async {
        if case .fresh(let found) = store.peek(Self.key) {
            entries = found
            return
        }
        if let waitUntil, waitUntil > Date() {
            note = CommunityModules.waitText(until: waitUntil, now: Date())
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            entries = try await store.value(Self.key, subject: "Modules made by people") { _ in try await Self.fetch() }
            waitUntil = nil
            note = entries.isEmpty ? "No modules from other people yet." : nil
        } catch let limited as Limited {
            waitUntil = limited.until ?? Date().addingTimeInterval(60)
            note = CommunityModules.waitText(until: limited.until, now: Date())
        } catch {
            guard !error.isCancellation else { return }
            note = "Couldn't reach GitHub. Open Modules again later to see them."
        }
    }

    private static func fetch() async throws -> [CommunityModules.Entry] {
        let url = CommunityModules.searchURL
        NetworkActivity.note(url, "Modules made by people")
        var request = URLRequest(url: url)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("2022-11-28", forHTTPHeaderField: "X-GitHub-Api-Version")
        let (data, response) = try await ModuleRegistry.scriptSession.data(for: request)
        let http = response as? HTTPURLResponse
        switch CommunityModules.answer(status: http?.statusCode ?? 0,
                                       header: { http?.value(forHTTPHeaderField: $0) },
                                       body: data, now: Date()) {
        case .found(let entries): return entries
        case .limited(let until): throw Limited(until: until)
        case .failed: throw Unanswered()
        }
    }
}

@MainActor final class Importer {
    private var lookups: [Int: Task<Int??, Never>] = [:]
    func item(for song: String) async -> Int?? { nil }
    func work(_ songs: [String]) async {
        for index in songs.indices {
            let song = songs[index]
            lookups[index] = Task { await self.item(for: song) }
        }
        for index in songs.indices {
            _ = await lookups.removeValue(forKey: index)?.value
        }
    }
}

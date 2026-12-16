@MainActor final class Importer {
    func item(for song: String) async -> Int?? { nil }
    func work(_ songs: [String]) async {
        _ = await withTaskGroup(of: (Int, Int??).self) { group -> Bool in
            for index in songs.indices {
                group.addTask { @MainActor in (index, await self.item(for: songs[index])) }
            }
            while await group.next() != nil {}
            return true
        }
    }
}

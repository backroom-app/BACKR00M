import Foundation

extension Store {
    func adoptSavedFile<Old: Decodable & Sendable>(_ name: String,
                                                   as old: Old.Type,
                                                   entries: @escaping @Sendable (Old) -> [Key: Value]) async {
        await adopt(DatabaseStore.folder.appendingPathComponent(name),
                    backup: AppDataRegistry.backupURL(name),
                    as: old,
                    entries: entries)
    }
}

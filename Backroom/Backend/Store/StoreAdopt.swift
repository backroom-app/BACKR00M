import Foundation

extension Store where Key == String {
    func adoptSavedFile(_ name: String, keeping keep: (String, Value) -> Bool) async {
        let file = DatabaseStore.folder.appendingPathComponent(name)
        let backup = AppDataRegistry.backupURL(name)
        let found = await Work.io.read { () -> [String: Value] in
            let data = try? Data(contentsOf: file)
            try? FileManager.default.removeItem(at: file)
            try? FileManager.default.removeItem(at: backup)
            guard let data else { return [:] }
            return (try? JSONDecoder().decode([String: Value].self, from: data)) ?? [:]
        }
        for (key, value) in found where keep(key, value) && peek(key).value == nil {
            put(value, for: key)
        }
    }
}

import Foundation
import SwiftUI

final class FileDefaults: @unchecked Sendable {
    static let shared = FileDefaults()
    static let didChangeNotification = Notification.Name("FileDefaultsDidChange")

    private static let format = SavedFileFormat<[String: Any]>(
        encode: { values in
            let snapshot = values.mapValues(FileDefaults.encode)
            guard JSONSerialization.isValidJSONObject(snapshot) else { throw SavedFileUnreadable() }
            return try JSONSerialization.data(withJSONObject: snapshot, options: [.prettyPrinted, .sortedKeys])
        },
        decode: { data in
            guard let root = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { throw SavedFileUnreadable() }
            return root.mapValues(FileDefaults.decode)
        })

    private let file: SavedFile<[String: Any]>
    private let legacy: UserDefaults?

    private init() {
        file = SavedFile("settings.json", format: Self.format)
        legacy = .standard
    }

    init(url: URL, backupURL: URL) {
        file = SavedFile(url: url, backupURL: backupURL, format: Self.format)
        legacy = nil
    }

    // Data can't be JSON, so it travels as {"$data": base64} (also nested).
    private static func decode(_ v: Any) -> Any {
        if let d = v as? [String: Any] {
            if d.count == 1, let s = d["$data"] as? String, let data = Data(base64Encoded: s) { return data }
            return d.mapValues(decode)
        }
        if let a = v as? [Any] { return a.map(decode) }
        return v
    }
    private static func encode(_ v: Any) -> Any {
        if let data = v as? Data { return ["$data": data.base64EncodedString()] }
        if let d = v as? [String: Any] { return d.mapValues(encode) }
        if let a = v as? [Any] { return a.map(encode) }
        return v
    }

    /// A key this file doesn't have yet is moved over from UserDefaults once
    /// (so an existing install keeps its data), then removed there.
    private func get(_ key: String) -> Any? {
        if let v = file.value?[key] { return v }
        guard let legacy, let old = legacy.object(forKey: key) else { return nil }
        file.update(default: [:]) { $0[key] = old }
        legacy.removeObject(forKey: key)
        return old
    }

    func reload() {
        file.reload()
    }

    func object(forKey key: String) -> Any? { get(key) }
    func string(forKey key: String) -> String? { get(key) as? String }
    func stringArray(forKey key: String) -> [String]? { get(key) as? [String] }
    func dictionary(forKey key: String) -> [String: Any]? { get(key) as? [String: Any] }
    func data(forKey key: String) -> Data? { get(key) as? Data }
    func bool(forKey key: String) -> Bool { (get(key) as? Bool) ?? false }
    func integer(forKey key: String) -> Int { (get(key) as? Int) ?? 0 }
    func double(forKey key: String) -> Double { (get(key) as? Double) ?? 0 }

    func set(_ value: Any?, forKey key: String) {
        file.update(default: [:]) { $0[key] = value }
        NotificationCenter.default.post(name: Self.didChangeNotification, object: self)
    }
    func removeObject(forKey key: String) { set(nil, forKey: key) }

    func flush() { file.flush() }
}

/// Drop-in for `@AppStorage` on a String, stored in settings.json.
@propertyWrapper
struct FileStorage: DynamicProperty {
    private let key: String
    @State private var value: String

    init(wrappedValue: String, _ key: String) {
        self.key = key
        _value = State(initialValue: FileDefaults.shared.string(forKey: key) ?? wrappedValue)
    }

    var wrappedValue: String {
        get { value }
        nonmutating set { value = newValue; FileDefaults.shared.set(newValue, forKey: key) }
    }
    var projectedValue: Binding<String> {
        Binding(get: { value }, set: { wrappedValue = $0 })
    }
}

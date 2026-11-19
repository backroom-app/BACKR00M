import Foundation
import SwiftUI

/// A UserDefaults look-alike that keeps its values in `settings.json` in the
/// Files folder, so deleting the app's files really deletes them. Only the
/// calls the app uses are mirrored. Secrets (Spotify, Last.fm, Create login)
/// stay out of here on purpose: this file is readable in Files.
final class FileDefaults: @unchecked Sendable {
    static let shared = FileDefaults()
    static let didChangeNotification = Notification.Name("FileDefaultsDidChange")

    private let lock = NSLock()
    private var values: [String: Any] = [:]
    private var pending: DispatchWorkItem?
    private let url = DatabaseStore.folder.appendingPathComponent("settings.json")

    private init() {
        if let data = try? Data(contentsOf: url),
           let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] {
            values = root.mapValues(Self.decode)
        }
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
        lock.lock()
        if let v = values[key] { lock.unlock(); return v }
        lock.unlock()
        guard let old = UserDefaults.standard.object(forKey: key) else { return nil }
        lock.lock(); values[key] = old; lock.unlock()
        UserDefaults.standard.removeObject(forKey: key)
        scheduleSave()
        return old
    }

    /// Re-read settings.json (after a revert put an older copy back).
    func reload() {
        guard let data = try? Data(contentsOf: url),
              let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return }
        lock.lock(); values = root.mapValues(Self.decode); lock.unlock()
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
        lock.lock(); values[key] = value; lock.unlock()
        scheduleSave()
        NotificationCenter.default.post(name: Self.didChangeNotification, object: self)
    }
    func removeObject(forKey key: String) { set(nil, forKey: key) }

    // shortcut: 0.5 s debounce, a kill inside that window loses the last change.
    private func scheduleSave() {
        lock.lock(); defer { lock.unlock() }
        pending?.cancel()
        let item = DispatchWorkItem { [weak self] in self?.save() }
        pending = item
        DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + 0.5, execute: item)
    }

    func save() {
        lock.lock(); let snapshot = values.mapValues(Self.encode); lock.unlock()
        guard JSONSerialization.isValidJSONObject(snapshot),
              let data = try? JSONSerialization.data(withJSONObject: snapshot, options: [.prettyPrinted, .sortedKeys])
        else { return }
        try? data.write(to: url, options: .atomic)
    }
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

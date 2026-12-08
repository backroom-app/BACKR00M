import Foundation
import SwiftUI

final class FileDefaults: @unchecked Sendable {
    static let shared = FileDefaults()
    static let didChangeNotification = Notification.Name("FileDefaultsDidChange")

    private static let format = SavedFileFormat<[String: Any]>(
        encode: { values in
            let snapshot = values.mapValues(FileDefaults.wrapData(forJSON:))
            guard JSONSerialization.isValidJSONObject(snapshot) else { throw SavedFileUnreadable() }
            return try JSONSerialization.data(withJSONObject: snapshot, options: [.prettyPrinted, .sortedKeys])
        },
        decode: { data in
            guard let root = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { throw SavedFileUnreadable() }
            return root.mapValues(FileDefaults.unwrapData(fromJSON:))
        })

    private let file: SavedFile<[String: Any]>
    private let userDefaultsToDrain: UserDefaults?

    private init() {
        file = SavedFile("settings.json", format: Self.format)
        userDefaultsToDrain = .standard
    }

    init(url: URL, backupURL: URL) {
        file = SavedFile(url: url, backupURL: backupURL, format: Self.format)
        userDefaultsToDrain = nil
    }

    private static let base64Key = "$data"

    private static func unwrapData(fromJSON v: Any) -> Any {
        if let d = v as? [String: Any] {
            if d.count == 1, let s = d[base64Key] as? String, let data = Data(base64Encoded: s) { return data }
            return d.mapValues(unwrapData(fromJSON:))
        }
        if let a = v as? [Any] { return a.map(unwrapData(fromJSON:)) }
        return v
    }
    private static func wrapData(forJSON v: Any) -> Any {
        if let data = v as? Data { return [base64Key: data.base64EncodedString()] }
        if let d = v as? [String: Any] { return d.mapValues(wrapData(forJSON:)) }
        if let a = v as? [Any] { return a.map(wrapData(forJSON:)) }
        return v
    }

    private func valueMovingFromUserDefaults(_ key: String) -> Any? {
        if let v = file.value?[key] { return v }
        guard let userDefaultsToDrain, let old = userDefaultsToDrain.object(forKey: key) else { return nil }
        file.update(default: [:]) { $0[key] = old }
        userDefaultsToDrain.removeObject(forKey: key)
        return old
    }

    func reload() {
        file.reload()
    }

    var keys: [String] { file.value.map { Array($0.keys) } ?? [] }

    func object(forKey key: String) -> Any? { valueMovingFromUserDefaults(key) }
    func string(forKey key: String) -> String? { valueMovingFromUserDefaults(key) as? String }
    func stringArray(forKey key: String) -> [String]? { valueMovingFromUserDefaults(key) as? [String] }
    func dictionary(forKey key: String) -> [String: Any]? { valueMovingFromUserDefaults(key) as? [String: Any] }
    func data(forKey key: String) -> Data? { valueMovingFromUserDefaults(key) as? Data }
    func bool(forKey key: String) -> Bool { (valueMovingFromUserDefaults(key) as? Bool) ?? false }
    func integer(forKey key: String) -> Int { (valueMovingFromUserDefaults(key) as? Int) ?? 0 }
    func double(forKey key: String) -> Double { (valueMovingFromUserDefaults(key) as? Double) ?? 0 }

    func set(_ value: Any?, forKey key: String) {
        if value == nil, file.value?[key] == nil { return }
        file.update(default: [:]) { $0[key] = value }
        NotificationCenter.default.post(name: Self.didChangeNotification, object: self)
    }
    func removeObject(forKey key: String) { set(nil, forKey: key) }

}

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

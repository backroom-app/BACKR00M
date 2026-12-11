import Foundation

@MainActor
final class VersionedMemo<Value> {
    private var version: Int?
    private var values: [String: Value] = [:]

    func value(version current: Int, key: String = "", build: () -> Value) -> Value {
        if version != current {
            version = current
            values = [:]
        }
        if let hit = values[key] { return hit }
        let built = build()
        values[key] = built
        return built
    }

    func peek(version current: Int, key: String = "") -> Value? {
        version == current ? values[key] : nil
    }
}

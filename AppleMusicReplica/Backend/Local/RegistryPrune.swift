import Foundation

enum RegistryPrune {
    static func keepingLive<Value>(_ registry: [String: Value], liveKeys: Set<String>) -> [String: Value] {
        guard !liveKeys.isEmpty else { return registry }
        return registry.filter { liveKeys.contains($0.key) }
    }
}

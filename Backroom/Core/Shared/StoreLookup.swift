import Foundation

enum StoreLookup<Value> {
    case fresh(Value)
    case stale(Value)
    case notReady

    var value: Value? {
        switch self {
        case .fresh(let value), .stale(let value): value
        case .notReady: nil
        }
    }
}

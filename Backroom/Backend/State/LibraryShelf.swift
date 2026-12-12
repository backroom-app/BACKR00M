import Combine
import Foundation

final class SavedRead<Value>: Sendable {
    fileprivate let file: SavedFile<Value>

    init(_ name: String, format: SavedFileFormat<Value>) {
        file = SavedFile(name, format: format)
    }

    var value: Value? { file.value }
}

extension SavedRead: CustomReflectable {
    var customMirror: Mirror { Mirror(self, children: KeyValuePairs<String, Any>()) }
}

@MainActor
final class LibraryShelf<Value: Equatable & Sendable>: ObservableObject {
    @Published private var stored: Value
    private let saved: SavedRead<Value>?

    init(_: borrowing LibraryWrite, _ value: Value, saved: SavedRead<Value>?) {
        stored = value
        self.saved = saved
    }

    var value: Value { stored }

    func watch(_ receive: @escaping (Value) -> Void) -> AnyCancellable {
        $stored.sink(receiveValue: receive)
    }

    func watchChanges(_ receive: @escaping (Value) -> Void) -> AnyCancellable {
        $stored.dropFirst().sink(receiveValue: receive)
    }

    static func watch<Other>(_ first: LibraryShelf<Value>, and second: LibraryShelf<Other>,
                             _ receive: @escaping (Value, Other) -> Void) -> [AnyCancellable] {
        let latest = LatestPair<Value, Other>()
        return [first.watch { latest.first = $0; latest.send(receive) },
                second.watch { latest.second = $0; latest.send(receive) }]
    }

    func set(_: borrowing LibraryWrite, _ next: Value) {
        stored = next
        saved?.file.save(next)
    }
}

extension LibraryShelf: CustomReflectable {
    nonisolated var customMirror: Mirror { Mirror(self, children: KeyValuePairs<String, Any>()) }
}

@MainActor
private final class LatestPair<First, Second> {
    var first: First?
    var second: Second?

    func send(_ receive: (First, Second) -> Void) {
        guard let first, let second else { return }
        receive(first, second)
    }
}

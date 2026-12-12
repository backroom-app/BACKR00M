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

    var values: Published<Value>.Publisher { $stored }

    func set(_: borrowing LibraryWrite, _ next: Value) {
        stored = next
        saved?.file.save(next)
    }
}

extension LibraryShelf: CustomReflectable {
    nonisolated var customMirror: Mirror { Mirror(self, children: KeyValuePairs<String, Any>()) }
}

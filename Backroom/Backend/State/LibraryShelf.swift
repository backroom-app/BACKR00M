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
    @Published private(set) var value: Value
    private let saved: SavedRead<Value>?

    init(_: borrowing LibraryWrite, _ value: Value, saved: SavedRead<Value>?) {
        self.value = value
        self.saved = saved
    }

    func set(_: borrowing LibraryWrite, _ next: Value) {
        value = next
        saved?.file.save(next)
    }
}

extension LibraryShelf: CustomReflectable {
    nonisolated var customMirror: Mirror { Mirror(self, children: KeyValuePairs<String, Any>()) }
}

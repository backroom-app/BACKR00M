@testable import Backroom

extension SavedFile {
    func flush() { Work.io.flushBlocking() }
}

extension FileDefaults {
    func flush() { Work.io.flushBlocking() }
}

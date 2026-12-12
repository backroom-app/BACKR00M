import Foundation

struct ClipHold<View: AnyObject> {
    private struct Held {
        weak var view: View?
    }

    private var release = ClipRelease<ObjectIdentifier>()
    private var held: [Held] = []
    private let clips: ReferenceWritableKeyPath<View, Bool>
    private let parent: (View) -> View?
    private let isCell: (View) -> Bool

    init(clips: ReferenceWritableKeyPath<View, Bool>, parent: @escaping (View) -> View?, isCell: @escaping (View) -> Bool) {
        self.clips = clips
        self.parent = parent
        self.isCell = isCell
    }

    mutating func unclip(from start: View?) -> [View] {
        let (clips, isCell) = (clips, isCell)
        let chain = ClipRelease<ObjectIdentifier>.chain(from: start, parent: parent)
        let now = release.release(up: chain, link: {
            ClipRelease<ObjectIdentifier>.Link(id: ObjectIdentifier($0), clips: $0[keyPath: clips], isCell: isCell($0))
        }, unclip: { $0[keyPath: clips] = false })
        held += now.map { Held(view: $0) }
        return now
    }

    mutating func moved(inWindow: Bool, from start: View?) -> [View] {
        putBack()
        guard inWindow else { return [] }
        return unclip(from: start)
    }

    mutating func putBack() {
        let clips = clips
        release.putBack(held.compactMap(\.view), id: { ObjectIdentifier($0) }, clip: { $0[keyPath: clips] = true })
        held = []
    }
}

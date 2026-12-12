import Foundation

struct ClipRelease<ID: Hashable & Sendable>: Sendable {
    struct Link: Sendable {
        let id: ID
        let clips: Bool
        let isCell: Bool
    }

    private(set) var released: [ID] = []

    mutating func release(up chain: [Link]) -> [ID] {
        guard let cell = chain.firstIndex(where: \.isCell) else { return [] }
        let now = chain[...cell].filter(\.clips).map(\.id)
        for id in now where !released.contains(id) { released.append(id) }
        return now
    }

    static func chain<View>(from start: View?, parent: (View) -> View?) -> [View] {
        var chain: [View] = []
        var next = start
        while let view = next {
            chain.append(view)
            next = parent(view)
        }
        return chain
    }

    mutating func release<View>(up chain: [View], link: (View) -> Link, unclip: (View) -> Void) -> [View] {
        let links = chain.map(link)
        let now = Set(release(up: links))
        let views = zip(chain, links).filter { now.contains($0.1.id) }.map { $0.0 }
        views.forEach(unclip)
        return views
    }

    mutating func putBack<View>(_ held: [View], id: (View) -> ID, clip: (View) -> Void) {
        let back = Set(restore())
        held.filter { back.contains(id($0)) }.forEach(clip)
    }

    mutating func restore() -> [ID] {
        defer { released = [] }
        return released
    }
}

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

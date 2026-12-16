import Foundation

enum QueueScrollAnchor {
    static func keep<ID: Hashable>(old: [ID], new: [ID], topVisible: ID?) -> ID? {
        guard let topVisible else { return nil }
        let kept = Set(new)
        if kept.contains(topVisible) { return topVisible }
        if let at = old.firstIndex(of: topVisible),
           let next = old[old.index(after: at)...].first(where: { kept.contains($0) }) {
            return next
        }
        return new.first
    }
}

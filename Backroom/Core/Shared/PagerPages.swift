import Foundation

enum PagerPages {
    static func shown(_ page: Int, count: Int) -> Int {
        min(max(page, 0), max(count - 1, 0))
    }

    static func built(around page: Int, count: Int) -> [Int] {
        guard count > 0 else { return [] }
        let shown = shown(page, count: count)
        return Array(max(0, shown - 1)...min(count - 1, shown + 1))
    }
}

enum ListRowIDs {
    static func distinct(_ ids: [String]) -> [String] {
        var taken = Set(ids)
        var seen = Set<String>()
        return ids.map { id in
            if seen.insert(id).inserted { return id }
            var copy = 2
            while taken.contains("\(id)#\(copy)") { copy += 1 }
            let made = "\(id)#\(copy)"
            taken.insert(made)
            return made
        }
    }
}

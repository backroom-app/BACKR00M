struct SearchRepeat {
    private(set) var shown: String?

    mutating func begin(_ query: String) -> Bool {
        if !query.isEmpty, query == shown { return false }
        shown = nil
        return true
    }

    mutating func finish(_ query: String, answered: Bool) {
        shown = answered ? query : nil
    }
}

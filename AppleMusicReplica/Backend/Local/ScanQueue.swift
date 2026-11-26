struct ScanQueue {
    private(set) var isRunning = false

    mutating func request(forced: Bool) -> Bool {
        guard !isRunning else { return false }
        isRunning = true
        return true
    }

    mutating func finish() -> Bool {
        isRunning = false
        return false
    }
}

struct ScanQueue {
    private(set) var isRunning = false
    private var again = false

    mutating func request(forced: Bool) -> Bool {
        if isRunning {
            again = again || forced
            return false
        }
        isRunning = true
        return true
    }

    mutating func finish() -> Bool {
        let rerun = again
        again = false
        isRunning = rerun
        return rerun
    }
}

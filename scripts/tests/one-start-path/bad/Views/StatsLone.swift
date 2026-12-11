struct StatsLone {
    func tap(_ entry: Entry) {
        playStatsSong(entry.item, queue: [entry.item])
    }
}

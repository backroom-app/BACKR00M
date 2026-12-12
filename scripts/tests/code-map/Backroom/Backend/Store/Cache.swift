enum TuneCache {
    static func keep(_ tune: Tune) {}
    static func slot() -> TuneDisk.Slot { TuneDisk.Slot() }
}

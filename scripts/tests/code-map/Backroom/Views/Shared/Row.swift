struct TuneRow {
    let player = SongPlayer()
    func tap(_ tune: Tune) {
        player.play(tune)
        TuneCache.keep(tune)
        TuneDisk().write(tune)
    }
}

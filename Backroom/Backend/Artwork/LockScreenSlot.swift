enum LockScreenSlot<Art> {
    case lyricVideo(Art)
    case cover(Art)
    case pendingLyrics
    case empty

    static func resolve(motionReady: Bool,
                        lyricsOwn: Bool,
                        lyricsPending: Bool,
                        lyricVideo: () -> Art?,
                        cover: () -> Art?) -> LockScreenSlot {
        var asked: Art??
        func video() -> Art? {
            if let asked { return asked }
            let made = lyricsOwn ? lyricVideo() : nil
            asked = .some(made)
            return made
        }
        if motionReady, let art = video() { return .lyricVideo(art) }
        if let art = cover() { return .cover(art) }
        if let art = video() { return .lyricVideo(art) }
        return lyricsPending ? .pendingLyrics : .empty
    }
}

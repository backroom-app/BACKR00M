import Foundation

enum BakeSelfTest {
    static func runIfFlagged() async {
        #if DEBUG
        let docs = DatabaseStore.folder
        guard FileManager.default.fileExists(atPath: docs.appendingPathComponent("bake-test.txt").path) else { return }
        let caches = URL.cachesDirectory
        let motion = caches
            .appendingPathComponent("AnimatedArtwork", isDirectory: true)
            .appendingPathComponent("motion_test.mp4")
        guard FileManager.default.fileExists(atPath: motion.path) else {
            ArtworkDiary.note("baketest no motion_test.mp4")
            return
        }
        ArtworkDiary.note("baketest start")
        let texts = [
            ("We gon' be alright, do you hear me, do you feel me? We gon' be alright", "我们会好起来的，你听到了吗，你感觉到了吗？"),
            ("Pain, but I got that ice on me, it don't faze me", nil),
            ("They tryna take my life, they 'bout to violate, they see the ice", nil),
        ]
        let lyrics = Lyrics(lines: texts.enumerated().map { i, pair in
            LyricLine(time: Double(i) * 4.0, text: pair.0, translation: pair.1)
        })
        for i in 0..<3 {
            let dest = caches.appendingPathComponent("baketest-\(i).m4v")
            try? FileManager.default.removeItem(at: dest)
            let t0 = Date()
            let (url, _) = await LyricVideoRenderer.render(
                lyrics: lyrics,
                duration: 6,
                background: LyricVideoRenderer.Background.motion(motion),
                to: dest,
                cancel: LyricVideoRenderer.CancellationHandle())
            ArtworkDiary.note("baketest clip \(i) ok=\(url != nil) wall=\(String(format: "%.1f", Date().timeIntervalSince(t0)))s")
        }
        ArtworkDiary.note("baketest done")
        #endif
    }
}

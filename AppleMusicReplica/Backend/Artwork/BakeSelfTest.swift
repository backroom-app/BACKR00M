import Foundation

/// Headless motion-bake benchmark: no playback, no lock screen, no user.
/// If `Documents/bake-test.txt` exists at launch, bakes three line-length
/// motion clips against the pushed `motion_test.mp4` and diaries the stage
/// split. Every install auto-benchmarks while the flag lives on the device,
/// so bake speed is measured on every build without anyone pressing play.
///
/// Setup (Mac): push a motion asset and the flag into the app container, then
/// install — the install launch runs the test:
///   devicectl copy to ... --destination Library/Caches/AnimatedArtwork/motion_test.mp4
///   devicectl copy to ... --destination Documents/bake-test.txt
enum BakeSelfTest {
    static func runIfFlagged() async {
        #if DEBUG
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        guard FileManager.default.fileExists(atPath: docs.appendingPathComponent("bake-test.txt").path) else { return }
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        let motion = caches
            .appendingPathComponent("AnimatedArtwork", isDirectory: true)
            .appendingPathComponent("motion_test.mp4")
        guard FileManager.default.fileExists(atPath: motion.path) else {
            ArtworkDiary.note("baketest no motion_test.mp4")
            return
        }
        ArtworkDiary.note("baketest start")
        // Realistic line shapes: wrapped lines, a translation, staggered times.
        let texts = [
            ("We gon' be alright, do you hear me, do you feel me? We gon' be alright", "我们会好起来的，你听到了吗，你感觉到了吗？"),
            ("Pain, but I got that ice on me, it don't faze me", nil),
            ("They tryna take my life, they 'bout to violate, they see the ice", nil),
            ("I remember nights I was starin' at the ceiling, couldn't sleep", "我记得那些夜晚，我盯着天花板，无法入睡"),
            ("Now we up, now we flexin' on 'em every single season", nil),
            ("Haters talkin' down but we never gon' stop believin'", nil),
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

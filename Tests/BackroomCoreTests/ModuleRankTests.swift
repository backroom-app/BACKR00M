import Foundation
import Testing
@testable import BackroomCore

struct ModuleRankTests {
    @Test func youTubeMusicStreamsFirstByDefault() {
        let installed = ["apple-previews", "soundcloud", "youtube-music-direct"]
        #expect(ModuleRank.ordered(installed, saved: [], streaming: true).first == "youtube-music-direct",
                "with nothing saved, YouTube Music is the first streaming source on the Modules screen and in the player")
        #expect(ModuleRank.ordered(["a", "my-ytm-mirror", "b"], saved: [], streaming: true) == ["my-ytm-mirror", "a", "b"],
                "a YouTube-shaped module comes before the rest, which keep their install order")
        #expect(ModuleRank.ordered(["ytm-instant", "youtube-music-direct"], saved: [], streaming: true) == ["youtube-music-direct", "ytm-instant"],
                "the preferred YouTube Music modules keep their own order")
    }

    @Test func savedOrderWins() {
        let installed = ["apple-previews", "youtube-music-direct", "soundcloud"]
        #expect(ModuleRank.ordered(installed, saved: ["soundcloud", "apple-previews", "youtube-music-direct"], streaming: true)
                == ["soundcloud", "apple-previews", "youtube-music-direct"], "an order the user saved is kept")
        #expect(ModuleRank.ordered(installed, saved: ["soundcloud"], streaming: true) == ["soundcloud", "youtube-music-direct", "apple-previews"],
                "saved modules come first, newer ones after them with YouTube Music leading")
        #expect(ModuleRank.ordered(installed, saved: [], streaming: false) == installed,
                "other roles keep install order")
    }
}

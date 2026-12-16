import Foundation
import Testing
@testable import BackroomCore

struct SourceBlockTests {
    static let saved = "It answered with an error: Error: [YTMusicDirect] Playback blocked: Sign in to confirm you're not a bot"

    @Test func youTubesBotCheckIsABlock() {
        #expect(SourceBlock.isBotCheck(Self.saved), "the owner's saved error (Dec 16) is YouTube blocking playback")
        #expect(SourceBlock.isBotCheck("Sign in to confirm you’re not a bot"), "the curly apostrophe YouTube also sends")
        #expect(!SourceBlock.isBotCheck("It answered with an error: No playable audio format found"),
                "another module failure is not a block")
        #expect(!SourceBlock.isBotCheck("It needs you to sign in again."))
    }

    @Test func theNextModulesAreTriedInTheUsersOrder() {
        #expect(SourceBlock.fallbacks(order: ["youtube-music-direct", "soundcloud", "audius"], blocked: "youtube-music-direct")
                == ["soundcloud", "audius"], "the blocked module is skipped, the rest keep their order")
        #expect(SourceBlock.fallbacks(order: ["soundcloud", "youtube-music-direct", "audius"], blocked: "youtube-music-direct")
                == ["soundcloud", "audius"], "modules above the blocked one are tried too")
        #expect(SourceBlock.fallbacks(order: ["youtube-music-direct"], blocked: "youtube-music-direct").isEmpty,
                "with one module there is nothing else to try")
    }

    @Test func theNoticeSaysYouTubeIsBlocking() {
        #expect(PlainReason.playFailure(SourceBlock.Blocked(triedOthers: false), provider: "YouTube Music Direct", online: true)
                == "YouTube is blocking playback on this network right now. Add another streaming module in Settings › Modules, or try again later.",
                "said plainly, never as the module's raw error")
        #expect(PlainReason.playFailure(SourceBlock.Blocked(triedOthers: true), provider: "YouTube Music Direct", online: true)
                == "YouTube is blocking playback on this network right now, and your other modules didn't have this song. Try again later.")
        #expect(!OfflineCopyHint.shows(SourceBlock.Blocked(triedOthers: true), hasStreams: true))
    }
}

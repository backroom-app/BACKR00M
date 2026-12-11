import Foundation
import Testing
@testable import BackroomCore

struct ModuleMovesTests {
    @Test func youtubeMusicDirect() {
        #expect(ModuleMoves.current("https://raw.githubusercontent.com/gliddd4/backroom-ytmusic/main/modules/youtubeMusicDirect.js")
                == "https://raw.githubusercontent.com/backroom-app/streaming/main/modules/youtubeMusicDirect.js",
                "YouTube Music Direct installed from the personal account moves to the Backroom account")
        #expect(ModuleMoves.current("https://example.com/other.js") == "https://example.com/other.js", "other modules keep their address")
        #expect(ModuleMoves.current("https://raw.githubusercontent.com/gliddd4/backroom-ytmusic/main/modules/youtubeMusicDirect.js")
                == ModuleMoves.youtubeMusicDirect, "the move lands on the catalog's YouTube address")
    }

    @Test func blockedAndHidden() {
        #expect(ModuleMoves.blocked(url: "https://raw.githubusercontent.com/gliddd4/audius-module/main/audius.js", moduleID: "audius"), "Audius stays removed")
        #expect(ModuleMoves.blocked(url: "https://example.com/m.js", moduleID: "torrentio-music"), "Torrentio stays removed")
        #expect(!ModuleMoves.blocked(url: "https://raw.githubusercontent.com/backroom-app/streaming/main/modules/youtubeMusicDirect.js", moduleID: "youtube-music-direct"), "YouTube Music Direct is allowed")
        #expect(ModuleMoves.hiddenFromSearch.contains("internet-archive-audio"), "the retired archive module stays out of search")
    }

    @Test func otherMoves() {
        #expect(ModuleMoves.current("https://raw.githubusercontent.com/gliddd4/web-catalog/main/modules/web.js")
                == "https://raw.githubusercontent.com/backroom-app/web-catalog/main/modules/web.js",
                "Web Catalog installed from the personal account moves to the Backroom account")
        #expect(ModuleMoves.current("https://raw.githubusercontent.com/gliddd4/trackers/main/modules/trackers.js")
                == "https://raw.githubusercontent.com/backroom-app/trackers/main/modules/trackers.js",
                "Trackers installed from the personal account moves to the Backroom account")
    }
}

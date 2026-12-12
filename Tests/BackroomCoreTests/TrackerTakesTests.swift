import Foundation
import Testing
@testable import BackroomCore

struct TrackerTakesTests {
    private func song(_ title: String, provider: String = "tracker", duration: TimeInterval? = 200) -> MediaItem {
        let id = UUID().uuidString
        return MediaItem(id: "\(provider).\(id)", title: title, artistName: "Flume", albumTitle: "Skin", albumArtistName: nil,
                         duration: duration, artworkURL: nil,
                         source: .catalogTrack(provider: provider, trackID: id, streamURL: URL(string: "https://example.com/\(id)")!))
    }

    @Test func theVersionKeyIsTheCleanTitleLowerCased() {
        #expect(TrackerTakes.versionBaseKey("Bloom [v2]") == TrackerTakes.versionBaseKey("bloom"), "takes of one song share a key")
        #expect(TrackerTakes.versionBaseKey("Bloom v1") == "bloom")
    }

    @Test func aWordEndingInVIsNotAVersion() {
        #expect(TrackerTakes.versionNumber("Live in Kyiv 2019") == 0, "Kyiv is not v2019")
        #expect(TrackerTakes.versionNumber("Song [v3]") == 3)
        #expect(TrackerTakes.versionNumber("Song v2-v4") == 4, "a range counts as its higher end")
        #expect(TrackerTakes.versionNumber("Song V 7") == 7, "a spaced upper-case mark counts")
        #expect(TrackerTakes.versionNumber("Song") == 0)
    }

    @Test func theGoldenMedalMarksAPreferredTake() {
        #expect(TrackerTakes.hasPreferredMarker("Song \u{1F947}"))
        #expect(TrackerTakes.hasPreferredMarker("Song \u{1F3C6}"))
        #expect(TrackerTakes.hasPreferredMarker("Song \u{2B50}"))
        #expect(TrackerTakes.hasPreferredMarker("Song \u{2728}"))
        #expect(!TrackerTakes.hasPreferredMarker("Song"))
    }

    @Test func aBinOrRobotMarksATrashTake() {
        #expect(TrackerTakes.isTrashTake("Song \u{1F5D1}"))
        #expect(TrackerTakes.isTrashTake("Song \u{1F916}"))
        #expect(!TrackerTakes.isTrashTake("Song \u{1F947}"))
    }

    @Test func aTakeUnderAMinuteIsASnippet() {
        #expect(TrackerTakes.isSnippetTake(song("A", duration: 59)))
        #expect(!TrackerTakes.isSnippetTake(song("A", duration: 60)), "a full minute is not a snippet")
        #expect(!TrackerTakes.isSnippetTake(song("A", duration: nil)), "an unknown length is not a snippet")
    }

    @Test func titleTokensDropStopWordsBracketsAndPlurals() {
        #expect(TrackerTakes.titleTokens("The Lights (Remix) [OG] feat Someone") == ["light", "someone"], "stop words, parentheses and one-word brackets go, a plural s goes")
        #expect(TrackerTakes.titleTokens("Glass Boss") == ["glass", "boss"], "a double s stays")
        #expect(TrackerTakes.titleTokens("Bus") == ["bus"], "a short word keeps its s")
    }

    @Test func theArtistPrefixIsBeforeTheFirstDash() {
        #expect(TrackerTakes.titleArtistPrefix("Flume - Bloom [v2]") == "flume")
        #expect(TrackerTakes.titleArtistPrefix("Bloom") == "")
    }

    @Test func theSwitchOffKeepsEveryTake() {
        let songs = [song("Bloom [v1]"), song("Bloom [v2]")]
        #expect(TrackerTakes.filterLatestVersions(songs, latestOnly: false).count == 2, "with Download Latest Version off every take downloads")
        #expect(TrackerTakes.filterLatestVersions(songs, latestOnly: true).map(\.title) == ["Bloom [v2]"], "with it on only the newest take downloads")
    }

    @Test func albumsAndPlaylistsKeepEverySong() {
        let songs = [song("Never Be Like You", provider: "apple"), song("Never Be Like You (Remix)", provider: "apple"),
                     song("Lose It", provider: "apple")]
        #expect(TrackerTakes.latestTrackerVersions(songs).map(\.title) == songs.map(\.title), "catalog songs are never thinned")
    }

    @Test func trackerTakesKeepTheNewestVersionOnly() {
        let songs = [song("Bloom [v1]"), song("Bloom [v2]"), song("Lose It", provider: "apple")]
        let kept = TrackerTakes.latestTrackerVersions(songs).map(\.title)
        #expect(kept == ["Bloom [v2]", "Lose It"], "the newest take wins and keeps its place")
    }

    @Test func theWinnerIsMarkedThenNewestThenFirst() {
        #expect(TrackerTakes.winningTakes([song("Bloom v3"), song("Bloom v1 \u{1F947}")]).map(\.title) == ["Bloom v1 \u{1F947}"], "a preferred mark beats a higher version")
        #expect(TrackerTakes.winningTakes([song("Bloom"), song("Bloom")]).count == 1, "equal takes keep one")
        #expect(TrackerTakes.winningTakes([song("Bloom v2", duration: 30), song("Bloom v1")]).map(\.title) == ["Bloom v1"], "a snippet loses to a full take")
        #expect(TrackerTakes.winningTakes([song("Bloom v2", duration: 30)]).map(\.title) == ["Bloom v2"], "a lone snippet still wins")
        #expect(TrackerTakes.winningTakes([song("Bloom \u{1F5D1}")]).isEmpty, "trash takes never win")
    }

    @Test func takesGroupByTheirWords() {
        let grouped = TrackerTakes.winningTakes([song("Bloom Again"), song("Bloom Again (Live) v2"), song("Other Song")])
        #expect(grouped.map(\.title) == ["Bloom Again (Live) v2", "Other Song"], "a take whose words hold the other's joins its group")
        let short = TrackerTakes.winningTakes([song("Go"), song("Go Away")])
        #expect(short.count == 2, "one short shared word does not join two songs")
        let long = TrackerTakes.winningTakes([song("Bloom"), song("Bloom Forever v2")])
        #expect(long.map(\.title) == ["Bloom Forever v2"], "one long shared word joins them")
        let artists = TrackerTakes.winningTakes([song("Flume - Bloom Again"), song("Other - Bloom Again v2")])
        #expect(artists.count == 2, "different artist prefixes stay apart")
    }
}

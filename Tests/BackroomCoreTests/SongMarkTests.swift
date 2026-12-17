import Testing
@testable import BackroomCore

struct SongMarkTests {
    @Test func aSongStillLoadingShowsOnlyTheRing() {
        #expect(SongMark.of(loading: true, active: true) == .ring)
        #expect(SongMark.of(loading: true, active: false) == .ring)
    }

    @Test func aPlayableActiveSongShowsTheBars() {
        #expect(SongMark.of(loading: false, active: true) == .bars)
    }

    @Test func anyOtherSongShowsItsNumber() {
        #expect(SongMark.of(loading: false, active: false) == .number)
    }
}

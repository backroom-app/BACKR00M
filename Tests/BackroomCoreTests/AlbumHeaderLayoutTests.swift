import Foundation
import Testing
@testable import BackroomCore

struct AlbumHeaderLayoutTests {

    @Test func tallCoverWithSettingOnIsFullBleed() {
        #expect(AlbumHeaderLayout.choose(hasTallCover: true, animatedCoversOn: true, isPlaylist: false) == .fullBleed)
    }

    @Test func noTallCoverStaysSquare() {
        #expect(AlbumHeaderLayout.choose(hasTallCover: false, animatedCoversOn: true, isPlaylist: false) == .square)
    }

    @Test func settingOffStaysSquare() {
        #expect(AlbumHeaderLayout.choose(hasTallCover: true, animatedCoversOn: false, isPlaylist: false) == .square)
    }

    @Test func playlistStaysSquare() {
        #expect(AlbumHeaderLayout.choose(hasTallCover: true, animatedCoversOn: true, isPlaylist: true) == .square)
    }

    @Test func tallHeaderIsAboutSquare() {
        #expect(AlbumHeaderLayout.coverHeight(width: 393, titleBlockHeight: 120) == 393, "owner #38: the tall cover header is about square, not taller")
        #expect(AlbumHeaderLayout.coverHeight(width: 100, titleBlockHeight: 120) == 120, "the title block always fits")
    }

    @Test func fadeStartsBelowTitleBlock() {
        #expect(AlbumHeaderLayout.fadeStart(coverHeight: 600) < 600 && AlbumHeaderLayout.fadeStart(coverHeight: 600) > 0)
    }
}

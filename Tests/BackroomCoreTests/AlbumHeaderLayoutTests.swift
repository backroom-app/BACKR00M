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

    @Test func fadeStartsBelowTitleBlock() {
        #expect(AlbumHeaderLayout.coverHeight(width: 400, titleBlockHeight: 120) > 400)
        #expect(AlbumHeaderLayout.fadeStart(coverHeight: 600) < 600 && AlbumHeaderLayout.fadeStart(coverHeight: 600) > 0)
    }
}

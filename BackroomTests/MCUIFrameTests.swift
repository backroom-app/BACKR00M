#if MCUI_LIVE
import Combine
import Observation
import XCTest
@testable import Backroom

@MainActor
final class MCUIFrameTests: XCTestCase {

    private func frame(
        title: String? = "Nights",
        artist: String? = "Frank Ocean",
        playing: Bool = false,
        back: Bool = true,
        forward: Bool = true,
        volume: Float = 0.5,
        elapsed: TimeInterval = 10
    ) -> MCUIFrame {
        let track = title.map {
            MCUIFrame.Track(id: "local.\($0)", title: $0, subtitle: artist, artworkURL: nil)
        }
        let time = track.map { _ in
            MCUIFrame.Time(elapsed: elapsed, duration: 300, rate: playing ? 1 : 0, stampedAt: Date(timeIntervalSinceReferenceDate: 1000))
        }
        return MCUIFrame(track: track, isPlaying: playing, canSkipBack: back, canSkipForward: forward, volume: volume, time: time)
    }

    func testProjectMatchesPlayerState() {
        let player = PlaybackCoordinator(scrobbles: ScrobbleService())
        let projected = MCUIFrame.project(player, elapsed: 12)
        XCTAssertEqual(projected.track?.id, player.currentTrack?.id)
        XCTAssertEqual(projected.isPlaying, player.isPlaying)
        XCTAssertEqual(projected.volume, player.volume)
        XCTAssertEqual(projected.canSkipForward, player.canSkipNext())
        XCTAssertEqual(projected.canSkipBack, player.canSkipPrevious())
        XCTAssertEqual(projected.time == nil, projected.track == nil)
    }

    func testProjectIsPureForSameInputs() {
        let player = PlaybackCoordinator(scrobbles: ScrobbleService())
        let now = Date(timeIntervalSinceReferenceDate: 5)
        XCTAssertEqual(MCUIFrame.project(player, elapsed: 3, at: now), MCUIFrame.project(player, elapsed: 3, at: now))
    }

    func testCenterButtonFollowsIsPlaying() {
        XCTAssertEqual(MCUIFrame.centerButton(isPlaying: true), .pause)
        XCTAssertEqual(MCUIFrame.centerButton(isPlaying: false), .play)
    }

    func testArtworkIDUsesTrackOrPlaceholder() {
        XCTAssertEqual(MCUIFrame.artworkID(for: nil), MCUIFrame.placeholderArtworkID)
        XCTAssertEqual(MCUIFrame.artworkID(for: frame().track).id, .external("local.Nights"))
    }

    func testMiniContentStateIsEmptyWithoutTrack() {
        XCTAssertEqual(MCUIFrame.miniContentState(nil), .empty)
        XCTAssertEqual(MCUIFrame.miniContentState(frame().track), .populated)
    }

    func testTimeExtrapolatesWhilePlayingAndHoldsWhilePaused() {
        let stamp = Date(timeIntervalSinceReferenceDate: 100)
        let playing = MCUIFrame.Time(elapsed: 10, duration: 300, rate: 1, stampedAt: stamp)
        let paused = MCUIFrame.Time(elapsed: 10, duration: 300, rate: 0, stampedAt: stamp)
        XCTAssertEqual(playing.extrapolated(at: stamp.addingTimeInterval(5)), 15, accuracy: 0.001)
        XCTAssertEqual(paused.extrapolated(at: stamp.addingTimeInterval(5)), 10, accuracy: 0.001)
    }

    func testApplyWritesTrackIntoBothMetadataObjects() {
        let vm = MCUI.NPVM.NowPlayingViewModel()
        MCUIFeed.apply(frame(title: "Nights", artist: "Frank Ocean"), to: vm)
        XCTAssertEqual(vm.primaryMetadata.title, "Nights")
        XCTAssertEqual(vm.primaryMetadata.subtitle, "Frank Ocean")
        XCTAssertEqual(vm.miniPlayerMetadata.title, "Nights")
        XCTAssertEqual(vm.miniPlayerMetadata.subtitle, .text("Frank Ocean"))
        XCTAssertEqual(vm.miniPlayerMetadata.contentState, .populated)
        XCTAssertEqual(vm.currentItem.id, AnyHashable("local.Nights"))

        MCUIFeed.apply(frame(title: "Pink + White", artist: "Frank Ocean"), to: vm)
        XCTAssertEqual(vm.primaryMetadata.title, "Pink + White")
        XCTAssertEqual(vm.miniPlayerMetadata.title, "Pink + White")
        XCTAssertEqual(vm.currentItem.id, AnyHashable("local.Pink + White"))
    }

    func testApplyWithoutTrackShowsNotPlaying() {
        let vm = MCUI.NPVM.NowPlayingViewModel()
        MCUIFeed.apply(frame(), to: vm)
        MCUIFeed.apply(frame(title: nil), to: vm)
        XCTAssertEqual(vm.primaryMetadata.title, MCUI.NPVM.notPlayingTitle)
        XCTAssertNil(vm.primaryMetadata.subtitle)
        XCTAssertEqual(vm.miniPlayerMetadata.contentState, .empty)
        XCTAssertNil(vm.currentItem.id)
        XCTAssertFalse(vm.transportControls.hasCurrentItem)
        XCTAssertNil(vm.timeControl.snapshot)
    }

    func testIsPlayingMapsToCenterButton() {
        let vm = MCUI.NPVM.NowPlayingViewModel()
        MCUIFeed.apply(frame(playing: true), to: vm)
        XCTAssertTrue(vm.isPlaying)
        XCTAssertEqual(vm.transportControls.center, .pause)
        MCUIFeed.apply(frame(playing: false), to: vm)
        XCTAssertFalse(vm.isPlaying)
        XCTAssertEqual(vm.transportControls.center, .play)
    }

    func testFailedPlayIsCorrectedByNextFrame() {
        let vm = MCUI.NPVM.NowPlayingViewModel()
        MCUIFeed.apply(frame(playing: false), to: vm)
        vm.isPlaying = true
        XCTAssertEqual(vm.transportControls.center, .pause)
        MCUIFeed.apply(frame(playing: false), to: vm)
        XCTAssertFalse(vm.isPlaying)
        XCTAssertEqual(vm.transportControls.center, .play)
    }

    func testApplyWritesTransportVolumeAndTime() {
        let vm = MCUI.NPVM.NowPlayingViewModel()
        MCUIFeed.apply(frame(playing: true, back: false, forward: true, volume: 0.25, elapsed: 42), to: vm)
        XCTAssertTrue(vm.transportControls.hasCurrentItem)
        XCTAssertEqual(vm.transportControls.availabilityOverride?.leading, false)
        XCTAssertEqual(vm.transportControls.availabilityOverride?.trailing, true)
        XCTAssertEqual(vm.volumeControl.volume, 0.25)
        XCTAssertEqual(vm.timeControl.snapshot?.elapsedDuration, 42)
        XCTAssertEqual(vm.timeControl.snapshot?.duration, 300)
        XCTAssertEqual(vm.timeControl.snapshot?.rate, 1)
    }

    func testApplyWritesArtworkTreatment() {
        let vm = MCUI.NPVM.NowPlayingViewModel()
        MCUIFeed.apply(frame(), to: vm)
        let treatment = vm.artwork.baseTreatment as? MCUI.NPVM.NowPlayingStandardArtworkTreatment
        XCTAssertEqual(treatment?.primaryArtwork, MCUIFrame.artworkID(for: frame().track))
        XCTAssertEqual(treatment?.miniPlayerArtwork, MCUIFrame.artworkID(for: frame().track))
        MCUIFeed.apply(frame(title: nil), to: vm)
        let cleared = vm.artwork.baseTreatment as? MCUI.NPVM.NowPlayingStandardArtworkTreatment
        XCTAssertEqual(cleared?.primaryArtwork, MCUIFrame.placeholderArtworkID)
    }

    func testApplyTwiceChangesNothing() {
        let vm = MCUI.NPVM.NowPlayingViewModel()
        let input = frame(playing: true, volume: 0.7)
        MCUIFeed.apply(input, to: vm)

        var fired = false
        withObservationTracking {
            _ = vm.transportControls.center
            _ = vm.transportControls.hasCurrentItem
            _ = vm.transportControls.availabilityOverride
            _ = vm.volumeControl.volume
            _ = vm.timeControl.snapshot
            _ = vm.artwork.baseTreatment
        } onChange: {
            fired = true
        }
        MCUIFeed.apply(input, to: vm)
        XCTAssertFalse(fired)

        var titleChanges = 0
        let cancel = vm.primaryMetadata.objectWillChange.sink { _ in titleChanges += 1 }
        MCUIFeed.apply(input, to: vm)
        cancel.cancel()
        XCTAssertEqual(titleChanges, 0)
    }
}
#endif

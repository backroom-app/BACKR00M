#if MCUI_NEEDS_NPVM
import UIKit
import SwiftUI

extension MCUI.NowPlayingViewController {
    // 0x1ce1b5660
    func fn_1ce1b5660(_ previousTraitCollection: UITraitCollection) {
        let lifecycle = nowPlayingController.viewModel.lifecycle         // 0x1ce1b5684
        guard lifecycle.transitionPhase == .expanded else { return }     // 0x1ce1b5754
        if traitCollection.userInterfaceStyle != previousTraitCollection.userInterfaceStyle {  // 0x1ce1b575c
            fn_1cdeec340(true)                                     // 0x1ce1b5794
        }
    }

    // 0x1ce1c19c8
    func fn_1ce1c19c8() {
        let artwork = nowPlayingController.viewModel.artwork             // 0x1ce1c19f8
        artwork.fn_1cded617c(traitCollection.accessibilityContrast)      // 0x1ce1c1a48
        setSystemGlass()                                                 // 0x1ce1c1a74
    }

    // 0x1ce1c1a8c
    func fn_1ce1c1a8c() {
        let artwork = nowPlayingController.viewModel.artwork             // 0x1ce1c1abc
        let isAccessibilityCategory = traitCollection.preferredContentSizeCategory.isAccessibilityCategory  // 0x1ce1c1b14
        artwork.fn_1cdeec1e4(isAccessibilityCategory)                    // 0x1ce1c1b48
    }
}

extension MCUI.NPVM.Artwork {
    // 0x1cded617c
    func fn_1cded617c(_ newContrast: UIAccessibilityContrast) {
        guard contrast != newContrast else { return }                    // 0x1cded61a0
        fn_1cded61ac(newContrast)
    }

    // 0x1cded61ac
    func fn_1cded61ac(_ newContrast: UIAccessibilityContrast) {
        fn_1cded6c74(baseTreatment, baseTreatment, newContrast, isAccessibilityTextSize)   // 0x1cded6280
        contrast = newContrast                                           // 0x1cded6294
    }

    // 0x1cdeec1e4
    func fn_1cdeec1e4(_ isAccessibilityCategory: Bool) {
        guard isAccessibilityTextSize != isAccessibilityCategory else { return }  // 0x1cdeec208
        fn_1cdeec214(isAccessibilityCategory)
    }

    // 0x1cdeec214
    func fn_1cdeec214(_ isAccessibilityCategory: Bool) {
        fn_1cded6c74(baseTreatment, baseTreatment, contrast, isAccessibilityCategory)      // 0x1cdeec2e8
        isAccessibilityTextSize = isAccessibilityCategory                // 0x1cdeec2fc
    }

    // 0x1cded6c74
    func fn_1cded6c74(_ a: any MCUI.NPVM.NowPlayingArtworkTreatment, _ b: any MCUI.NPVM.NowPlayingArtworkTreatment, _ contrast: UIAccessibilityContrast, _ isAccessibilityTextSize: Bool) {
        let base: any MCUI.NPVM.NowPlayingArtworkTreatment
        if let video = b as? MCUI.NPVM.NowPlayingMPCVideoOutputArtworkTreatment,   // 0x1cded6e64
           let videoOff = video.videoOffTreatment {                                // 0x1cded6e94
            base = videoOff.value                                                   // 0x1cded6ec4
        } else {
            base = b                                                                // 0x1cded6f08
        }
        if let videoA = a as? MCUI.NPVM.NowPlayingMPCVideoOutputArtworkTreatment,  // 0x1cded6f2c
           let videoB = b as? MCUI.NPVM.NowPlayingMPCVideoOutputArtworkTreatment,  // 0x1cded6f68
           videoA.fn_1cdfcc588(videoB),                                         // 0x1cded6f84
           videoA.fn_1cdfcc72c() != videoB.fn_1cdfcc72c() {                         // 0x1cded6fa8
            transition.context = .videoVisibilityChange                             // 0x1cded6fb0
        } else {
            transition.context = .none                                              // 0x1cded7008
        }
        let target: any MCUI.NPVM.NowPlayingArtworkTreatment
        if contrast == .high || isAccessibilityTextSize,                            // 0x1cded70b8
           let s = base as? MCUI.NPVM.NowPlayingBackgroundStaticArtworkTreatment {  // 0x1cded70f0
            target = MCUI.NPVM.NowPlayingStandardArtworkTreatment(
                primaryArtwork: s.nonOptionalPrimaryArtwork,
                miniPlayerArtwork: s.nonOptionalPrimaryArtwork,
                metadataArtwork: nil,
                primaryArtworkIdealAspectRatio: 1.0)                                // 0x1cded71e8
        } else {
            target = base                                                           // 0x1cded722c
        }
        if transition.context == .videoVisibilityChange {                           // 0x1cded7298
            withAnimation(.spring(response: 0.25, dampingFraction: 1, blendDuration: 0), completionCriteria: .removed) {   // 0x1cded733c
                self.displayedTreatment = target                                    // 0x1ce00f6a4
            } completion: { [weak self] in
                guard let self else { return }                                      // 0x1ce00f790
                self.transition.context = .none
            }
        } else {
            displayedTreatment = target                                             // 0x1cded7408
        }
    }

}

extension MCUI.NPVM.NowPlayingMPCVideoOutputArtworkTreatment {
    // 0x1cdfcc588
    func fn_1cdfcc588(_ other: MCUI.NPVM.NowPlayingMPCVideoOutputArtworkTreatment) -> Bool {
        switch (videoSource, other.videoSource) {
        case let (.media(a), .media(b)):
            return a.mediaID == b.mediaID // 0x1cdfcc680
        case let (.videoOutput(a), .videoOutput(b)):
            return a === b // 0x1cdfcc6c4
        default:
            return false // 0x1cdfcc6ac
        }
    }
}

extension MCUI.NPVM {
    // 0x1ce23cebc
    struct NowPlayingBackgroundStaticArtworkTreatment: NowPlayingArtworkTreatment, NowPlayingLookupArtworkTreatment {
        var image: UIImage?
        var nonOptionalPrimaryArtwork: MCUI.NowPlayingLookupID
        var _miniPlayerArtwork: MCUI.NowPlayingLookupID?
        var _metadataArtwork: MCUI.NowPlayingLookupID?
        var placements: Set<MCUI.ArtworkPlacement>

        // 0x1cdfcc420
        func placements(for deviceMetrics: DeviceMetrics) -> Set<MCUI.ArtworkPlacement> {
            if Self.unread_1cdfcc2dc(deviceMetrics) {                     // 0x1cdfcc454
                return placements
            }
            return Self.unread_1ee6a36f8()                                // 0x1cdfcc4a4
        }

        // 0x1cdfcc4a8
        var primaryArtwork: MCUI.NowPlayingLookupID? {
            nonOptionalPrimaryArtwork
        }

        // 0x1cdfcc4bc
        var miniPlayerArtwork: MCUI.NowPlayingLookupID? {
            _miniPlayerArtwork
        }

        // 0x1cdfcc4d0
        var metadataArtwork: MCUI.NowPlayingLookupID? {
            _metadataArtwork
        }

        // 0x1cdfcc4e4
        static func == (lhs: Self, rhs: Self) -> Bool {
            unread_1cdfcd9f0(lhs, rhs)
        }

        // UNREAD 0x1cdfcc2dc
        static func unread_1cdfcc2dc(_ deviceMetrics: DeviceMetrics) -> Bool {
            fatalError("UNREAD 0x1cdfcc2dc")
        }

        // UNREAD 0x1ee6a36f8
        static func unread_1ee6a36f8() -> Set<MCUI.ArtworkPlacement> {
            fatalError("UNREAD 0x1ee6a36f8")
        }

        // UNREAD 0x1cdfcd9f0
        static func unread_1cdfcd9f0(_ lhs: Self, _ rhs: Self) -> Bool {
            fatalError("UNREAD 0x1cdfcd9f0")
        }
    }
}
#endif

#if MCUI_NEEDS_NPVM
import UIKit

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
        unread_1cded61ac(newContrast)                                    // UNREAD 0x1cded61ac
        contrast = newContrast                                           // 0x1cded6294
    }

    func unread_1cded61ac(_ newContrast: UIAccessibilityContrast) {
        // UNREAD 0x1cded6210, 0x1cded6258
        unread_1cded6c74(newContrast, isAccessibilityTextSize)           // 0x1cded6280
        contrast = newContrast                                           // 0x1cded6294
    }

    // 0x1cdeec1e4
    func fn_1cdeec1e4(_ isAccessibilityCategory: Bool) {
        guard isAccessibilityTextSize != isAccessibilityCategory else { return }  // 0x1cdeec208
        unread_1cdeec214(isAccessibilityCategory)                        // UNREAD 0x1cdeec214
        isAccessibilityTextSize = isAccessibilityCategory                // 0x1cdeec2fc
    }

    func unread_1cdeec214(_ isAccessibilityCategory: Bool) {
        // UNREAD 0x1cdeec2c0
        unread_1cded6c74(contrast, isAccessibilityCategory)              // 0x1cdeec2e8
    }

    // UNREAD 0x1cded6c74
    func unread_1cded6c74(_ contrast: UIAccessibilityContrast, _ isAccessibilityTextSize: Bool) {
        preconditionFailure("UNREAD 0x1cded6c74")
    }
}
#endif

#if MCUI_NEEDS_NPVM
import Combine
import Observation
import os
import UIKit

// 0x1ce24c8ec
@Observable
final class SheetUIStyle {
    var isHighContrast: Bool = false
    var isDarkMode: Bool = false
    var isShowingVideo: Bool = false
}

extension MCUI.NowPlayingViewController {
    // 0x1ce1b4094
    func fn_1ce1b4094() {
        // 0x1ce1b4630
        let logger = fn_1cdeb13fc()
        // 0x1ce1b42d0 - 0x1ce1b42e0
        guard let hostingController = hostingViewController else {
            logNoWindow(logger)
            return
        }
        // 0x1ce1b42e8 - 0x1ce1b42fc
        let view = hostingController.view!
        // 0x1ce1b4300 - 0x1ce1b4318
        guard let window = view.window else {
            logNoWindow(logger)
            return
        }
        // 0x1ce1b431c - 0x1ce1b4374
        fn_1ce1b4340(window)
    }

    // 0x1ce1b4620 - 0x1ce1b46cc
    private func logNoWindow(_ logger: Logger) {
        logger.error("Unable set up AX invert colors suppression because no window was found.")
    }

    // 0x1cdeb13fc
    private func fn_1cdeb13fc() -> Logger {
        MCUI.nowPlayingLogger
    }

    // 0x1ce1b4340
    private func fn_1ce1b4340(_ window: UIWindow) {
        // 0x1ce1b4340 - 0x1ce1b4374
        let lifecycle = nowPlayingController.viewModel.lifecycle
        // 0x1ce1b4374 - 0x1ce1b4404
        let phaseIsBelowFour = Observations { [.expanding, .expandingAfterCancelledDismissal, .expanded, .dismissingInteractively].contains(lifecycle.transitionPhase) }
        // 0x1ce1b4404 - 0x1ce1b4820
        let phaseTask = Task { @MainActor [weak self] in
            // 0x1ce217e58
            await fn_1ce217e58(phaseIsBelowFour)
        }
        // 0x1ce1b4840 - 0x1ce1b4890
        fn_1ce074d08(&subscriptions, AnyCancellable { phaseTask.cancel() })
        // 0x1ce1b48b8 - 0x1ce1b48d4
        let style = fn_1ce1c14b4()
        // 0x1ce1b48d8 - 0x1ce1b4920
        let traits: [any UITraitDefinition.Type] = [UITraitUserInterfaceStyle.self, UITraitAccessibilityContrast.self]
        // 0x1ce1b4924 - 0x1ce1b498c
        _ = window.registerForTraitChanges(traits) { (view: UIWindow, _: UITraitCollection) in
            // 0x1ce1c2e9c - 0x1ce1c08f8
            fn_1ce1c0948(style, view.traitCollection)
        }
        // 0x1ce1b4994 - 0x1ce1b49d0
        fn_1ce1c0948(style, window.traitCollection)
        // 0x1ce1b49d4 - 0x1ce1b4a08
        let displayedTreatmentSubject = nowPlayingController.viewModel.artwork.displayedTreatmentSubject
        // 0x1ce1b4a0c - 0x1ce1b4aa8
        displayedTreatmentSubject
            .sink { treatment in
                // 0x1ce1c2ea4
                fn_1ce1c0998(treatment, style)
            }
            .store(in: &subscriptions)
        // 0x1ce1b4ab8 - 0x1ce1b4b28
        let observations = Observations { [self] in
            // 0x1ce1c2eac
            !fn_1ce1c0ae0(self)
        }
        // 0x1ce1b4b2c - 0x1ce1b4d58
        let task = Task { @MainActor [weak self] in
            // 0x1ce217e80
            await unread_1ce1c0b18(observations)
        }
        // 0x1ce1b4d58 - 0x1ce1b4dbc
        fn_1ce074d08(&subscriptions, AnyCancellable { task.cancel() })
    }
}

// 0x1ce217e58
private func fn_1ce217e58(_ phaseIsBelowFour: Observations<Bool, Never>) async {
    // 0x1ce1c0108
    await unread_1ce1c0108(phaseIsBelowFour)
}

// UNREAD 0x1ce1c0108
private func unread_1ce1c0108(_ observations: Observations<Bool, Never>) async {
    fatalError("UNREAD 0x1ce1c0108")
}

// UNREAD 0x1ce1c0b18
private func unread_1ce1c0b18(_ observations: Observations<Bool, Never>) async {
    fatalError("UNREAD 0x1ce1c0b18")
}

// 0x1ce1c0ae0
private func fn_1ce1c0ae0(_ controller: MCUI.NowPlayingViewController<some MCUI.NowPlayingController>) -> Bool {
    // 0x1ce1c0aec - 0x1ce1c0af0
    guard unread_1ce1c0f94(controller) else {
        return false
    }
    // 0x1ce1c0af4 - 0x1ce1c0af8
    if unread_1ce1c1248(controller) {
        return false
    }
    // 0x1ce1c0b04 - 0x1ce1c0b08
    return !fn_1ce1c13ac(controller)
}

// UNREAD 0x1ce1c0f94
private func unread_1ce1c0f94(_ controller: MCUI.NowPlayingViewController<some MCUI.NowPlayingController>) -> Bool {
    fatalError("UNREAD 0x1ce1c0f94")
}

// UNREAD 0x1ce1c1248
private func unread_1ce1c1248(_ controller: MCUI.NowPlayingViewController<some MCUI.NowPlayingController>) -> Bool {
    fatalError("UNREAD 0x1ce1c1248")
}

// 0x1ce1c13ac
private func fn_1ce1c13ac<C: MCUI.NowPlayingController>(_ controller: MCUI.NowPlayingViewController<C>) -> Bool {
    // 0x1ce217e90
    let keyPath = fn_1ce217e90()
    // UNREAD 0x1ce1c10f8
    unread_1ce1c10f8(keyPath, controller)
    // UNREAD 0x1ce1c1408
    return unread_1ce1c1408(controller)
}

// 0x1ce217e90
private func fn_1ce217e90() -> KeyPath<SheetUIStyle, Bool> {
    \SheetUIStyle.isShowingVideo
}

// 0x1ce217ec8
private func fn_1ce217ec8() -> KeyPath<SheetUIStyle, Bool> {
    \SheetUIStyle.isDarkMode
}

// 0x1ce217f00
private func fn_1ce217f00() -> KeyPath<SheetUIStyle, Bool> {
    \SheetUIStyle.isHighContrast
}

// UNREAD 0x1ce1c10f8
private func unread_1ce1c10f8<C: MCUI.NowPlayingController>(_ keyPath: KeyPath<SheetUIStyle, Bool>, _ controller: MCUI.NowPlayingViewController<C>) {
    fatalError("UNREAD 0x1ce1c10f8")
}

// UNREAD 0x1ce1c1408
private func unread_1ce1c1408<C: MCUI.NowPlayingController>(_ controller: MCUI.NowPlayingViewController<C>) -> Bool {
    fatalError("UNREAD 0x1ce1c1408")
}

// 0x1ce1c0998
private func fn_1ce1c0998(_ treatment: any MCUI.NPVM.NowPlayingArtworkTreatment, _ style: SheetUIStyle) {
    // 0x1ce1c09b0 - 0x1ce1c09d0
    let isMPCVideoOutput = treatment is MCUI.NPVM.NowPlayingMPCVideoOutputArtworkTreatment   // 0x1cdfcca24
    // 0x1ce1c09d4 - 0x1ce1c09d8
    fn_1ce1c09ec(isMPCVideoOutput, style)
}

// 0x1ce1c09ec
private func fn_1ce1c09ec(_ isShowingVideo: Bool, _ style: SheetUIStyle) {
    // 0x1ce1c0a34 - 0x1ce1c0a64
    if style.isShowingVideo != isShowingVideo {
        // 0x1ce1c0a70 - 0x1ce1c0ac4
        style.isShowingVideo = isShowingVideo
    }
}

// 0x1ce074d08
private func fn_1ce074d08(_ set: inout Set<AnyCancellable>, _ element: AnyCancellable) {
    _ = set.insert(element)
}

// 0x1ce1c14b4 - 0x1ce1c08ac
private func fn_1ce1c14b4() -> SheetUIStyle {
    SheetUIStyle()
}

// 0x1ce1c0948
private func fn_1ce1c0948(_ style: SheetUIStyle, _ traitCollection: UITraitCollection) {
    // 0x1ce1c095c - 0x1ce1c0968
    style.isHighContrast = traitCollection.accessibilityContrast == .high
    // 0x1ce1c096c - 0x1ce1c0994
    style.isDarkMode = traitCollection.userInterfaceStyle == .dark
}
#endif

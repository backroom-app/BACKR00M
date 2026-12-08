import SwiftUI
import Combine
import Observation
import os
import _SwiftMedia_SwiftUI

#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM
extension MCUI {
    class NowPlayingViewControllerProxy<A: NowPlayingController>: ObservableObject {
        weak var viewController: NowPlayingViewController<A>?                   // 0x1ce24c67c

        // 0x1ce1b3c54
        init() {}

        // 0x1ce1c1970
        init(viewController: NowPlayingViewController<A>) {
            self.viewController = viewController
        }
    }

    // 0x1ce24ba6c
    protocol UIWindowSceneProviding: AnyObject {
        var fn_1ce1bdb58: UIWindowScene? { get }
    }

    // 0x1ce24bc4c
    enum VideoEnablementContext {
        case explicitlyDisabled(isVideoVisibilityChangeAnimating: Bool)
        case visibilityDependent(isPictureInPictureEngaged: Bool, isExternalPlaybackActive: Bool, isPlayerCollapsed: Bool, isSceneBackgrounded: Bool)
    }

    // 0x1ce24ba98
    @MainActor class NowPlayingVideoPlayerDelegate: NSObject {
        var becomeFirstResponder: (@MainActor () -> Void)?                     // 0x1ce1ad880
        var isVideoFullscreenSubject = CurrentValueSubject<Bool, Never>(false)  // 0x1ce1ad7cc
        var isVideoObscuringContentSubject = CurrentValueSubject<Bool, Never>(false) // 0x1ce1ad7f8
        var subscriptions: Set<AnyCancellable> = []                             // 0x1ce1ad810
        unowned var viewModel: NPVM.NowPlayingViewModel                         // 0x1ce1ad82c
        var observableState: ObservableState                                    // 0x1ce1ad870
        var previousVideoEnablementContext: VideoEnablementContext? = nil       // 0x1ce1ad820

        // 0x1ce1ad8dc
        // 0x1ce1ad748
        init<P: UIWindowSceneProviding>(viewModel: NPVM.NowPlayingViewModel, windowSceneProvider: P, becomeFirstResponder: (@MainActor () -> Void)?) {
            self.viewModel = viewModel
            self.observableState = ObservableState(windowSceneProvider: windowSceneProvider)   // 0x1ce1ad864
            self.becomeFirstResponder = becomeFirstResponder
            super.init()                                                        // 0x1ce1ad8a4
            fn_1ce1a7258()                                                      // 0x1ce1ad8ac
            fn_1ce1a757c()                                                      // 0x1ce1ad8b0
            fn_1ce1a7918()                                                      // 0x1ce1ad8b4
        }

        // 0x1ce1a7258
        func fn_1ce1a7258() {
            let task = Task { @MainActor [weak self] in                         // 0x1ce1a74d8
                // 0x1ce1aa62c
                let observations = Observations { self?.fn_1cded12f8() }    // 0x1ce1aa850, 0x1ce1aac74
                var previous: AnyObject? = nil                                  // 0x1ce1aa878
                for await videoOutput in observations {                         // 0x1ce1aa914, 0x1ce1aac70
                    guard let self else { return }                              // 0x1ce1aaaa8
                    if previous !== ((videoOutput as AnyObject?) ?? NSNull()) {   // 0x1ce1aab68, 0x1ce1aaac0
                        self.observableState.fn_1cded0260(videoOutput)          // 0x1ce1aabc0
                        previous = (videoOutput as AnyObject?) ?? NSNull()      // 0x1ce1aabd0
                    }
                }
            }
            _ = subscriptions.insert(AnyCancellable { task.cancel() })         // 0x1ce1a752c, 0x1cdf5fb44, 0x1ce074d08
        }

        // 0x1cded12f8
        func fn_1cded12f8() -> (any MPCVideoOutput)? {
            let artwork = viewModel.artwork                                     // 0x1cded13e4
            guard let treatment = artwork.baseTreatment as? NPVM.NowPlayingMPCVideoOutputArtworkTreatment else { return nil }   // 0x1cded1450, 0x1cded1474, 0x1cded14a4
            switch treatment.videoSource {                                      // 0x1cded14c8, 0x1cded14e8, 0x1cded1510
            case .videoOutput(let videoOutput):
                return videoOutput                                              // 0x1cded1540
            case .media:
                return nil                                                      // 0x1cded1538
            }
        }

        // 0x1ce1a757c
        func fn_1ce1a757c() {
            guard MCUI.Features(domain: "Podcasts", feature: "HLSRSS").isEnabled else { return }   // 0x1ce1a7648, 0x1cdeea610
            fn_1cded1568(fn_1cded0bb8())                                        // 0x1ce1a7660, 0x1ce1a7664
            let task = Task { @MainActor [weak self] in                         // 0x1ce1a7874, 0x1ce2168c8, 0x1ce1adb98
                // 0x1ce1acb94
                let observations = Observations { self?.fn_1cded0bb8() }        // 0x1ce1acdb8, 0x1ce1adc40, 0x1ce1ad110
                for await context in observations {                             // 0x1ce1acdc8, 0x1ce1ace78, 0x1ce1acfac
                    self?.fn_1cded1568(context)                                 // 0x1ce1ad058, 0x1ce1ad06c
                }
            }
            _ = subscriptions.insert(AnyCancellable { task.cancel() })         // 0x1ce1a78c8, 0x1cdf5fb44, 0x1ce074d08
        }

        // 0x1cded0bb8
        func fn_1cded0bb8() -> VideoEnablementContext? {
            let artwork = viewModel.artwork                                     // 0x1cded0cd8
            guard let treatment = artwork.baseTreatment as? NPVM.NowPlayingMPCVideoOutputArtworkTreatment else { return nil }   // 0x1cded0d44, 0x1cded0d98, 0x1cded1128
            guard treatment.fn_1cdfcc72c() else {                               // 0x1cded0dc4
                return .explicitlyDisabled(isVideoVisibilityChangeAnimating: viewModel.artwork.transition.context == .videoVisibilityChange)   // 0x1cded1148, 0x1cded11b4, 0x1cded11e0
            }
            let context = VideoEnablementContext.visibilityDependent(
                isPictureInPictureEngaged: observableState.isPictureInPictureEngaged,     // 0x1cded0e4c
                isExternalPlaybackActive: observableState.isExternalPlaybackActive,       // 0x1cded0e7c
                isPlayerCollapsed: viewModel.lifecycle.transitionPhase == .collapsed,     // 0x1cded0f04, 0x1cded0f4c
                isSceneBackgrounded: observableState.isSceneBackgrounded)                 // 0x1cded0f38
            MCUI.nowPlayingLogger.log(level: .default, "Built VideoEnablementContext: \(context, privacy: .public). ObservableState instance: \(String(describing: self.observableState), privacy: .public)")   // 0x1cded10c4, 0x1ce1a3a94, 0x1cded1078
            return context
        }

        // 0x1cded1568
        func fn_1cded1568(_ context: VideoEnablementContext?) {
            let artwork = viewModel.artwork                                     // 0x1cded165c
            guard let treatment = artwork.baseTreatment as? NPVM.NowPlayingMPCVideoOutputArtworkTreatment else {   // 0x1cded16c8, 0x1cded171c
                if let context {                                                // 0x1cded176c
                    previousVideoEnablementContext = context                    // 0x1cded177c
                }
                return
            }
            guard let context else { return }                                   // 0x1cded1744
            let reason = fn_1ce1a3cc8(previousVideoEnablementContext, context) ?? .unknown   // 0x1cded1798, 0x1cded17e4
            switch treatment.videoSource {                                      // 0x1cded17b0
            case .media(let item):
                item.fn_1ce1a44f8(previousVideoEnablementContext, context, reason)   // 0x1cded17f8
            case .videoOutput(let videoOutput):
                videoOutput.fn_1ce1a3e18(context, reason)                       // 0x1cded184c
            }
            previousVideoEnablementContext = context                            // 0x1cded1874
        }

        // 0x1ce1a7918
        func fn_1ce1a7918() {
            let task = Task { @MainActor [weak self] in                         // 0x1ce1a7b98, 0x1ce2167d8, 0x1ce1ad954
                // 0x1ce1ab030
                let observations = Observations { self?.fn_1ce1aacec() }        // 0x1ce1ab41c, 0x1ce1ad9fc, 0x1ce1ac97c
                let predicate: @Sendable (MCUI.NowPlayingVideoMediaItem?, MCUI.NowPlayingVideoMediaItem?) async -> Bool = { lhs, rhs in   // 0x1ce1ab47c, 0x1ce1aca44
                    switch (lhs, rhs) {
                    case (nil, nil):
                        return true                                             // 0x1ce1acaf0
                    case let (lhs?, rhs?):
                        return lhs.mediaID == rhs.mediaID && lhs.currentViewingExperience == rhs.currentViewingExperience && lhs.isExternalPlaybackActive == rhs.isExternalPlaybackActive   // 0x1ce1acb0c, 0x1ce1acb24, 0x1ce1acb48
                    default:
                        return false                                            // 0x1ce1acb50
                    }
                }
                var iterator = observations.makeAsyncIterator()                 // 0x1ce1ab4c4
                var last: MCUI.NowPlayingVideoMediaItem?? = nil                 // 0x1ce1ab514
                while true {
                    var next: MCUI.NowPlayingVideoMediaItem?? = nil
                    if let previous = last {                                    // 0x1ce1ab5f8
                        while let element = await iterator.next() {             // 0x1ce1ab75c, 0x1ce1ab9cc
                            if await !predicate(previous, element) {            // 0x1ce1abb2c, 0x1ce1abd4c
                                last = element                                  // 0x1ce1abe98
                                next = element                                  // 0x1ce1abeb8
                                break
                            }
                        }
                    } else {
                        last = await iterator.next()                            // 0x1ce1ab788, 0x1ce1ac858
                        next = last                                             // 0x1ce1ac874
                    }
                    guard let item = next else { return }                       // 0x1ce1abff4
                    guard let self else { return }                              // 0x1ce1ac070
                    let state = self.observableState                            // 0x1ce1ac088
                    state.isPictureInPictureEngaged = item?.currentViewingExperience == .pip   // 0x1ce1ac0e4, 0x1ce1ab53c, 0x1ce1ac44c
                    state.isExternalPlaybackActive = item?.isExternalPlaybackActive ?? false   // 0x1ce1ac670, 0x1ce1ac714
                }
            }
            _ = subscriptions.insert(AnyCancellable { task.cancel() })         // 0x1ce1a7bec, 0x1cdf5f538, 0x1ce074d08
        }

        // 0x1ce1aacec
        func fn_1ce1aacec() -> MCUI.NowPlayingVideoMediaItem? {
            guard let treatment = viewModel.artwork.displayedTreatment as? NPVM.NowPlayingMPCVideoOutputArtworkTreatment else { return nil }   // 0x1ce1aaec4, 0x1ce1aaf18
            guard case .media(let item) = treatment.videoSource else { return nil }   // 0x1ce1aaf5c, 0x1ce1aaf84
            return item                                                         // 0x1ce1aafc4
        }

        // 0x1ce24bad4
        @Observable final class ObservableState {
            var isPictureInPictureEngaged: Bool = false                         // 0x1ce1ad378
            var isExternalPlaybackActive: Bool = false                          // 0x1ce1ad378
            var externalPlaybackSubscription: AnyCancellable? = nil             // 0x1ce1ad37c
            var isSceneBackgrounded: Bool = false {
                // 0x1ce1a87ac
                didSet {
                    MCUI.nowPlayingLogger.log(level: .default, "Updated isSceneBackgrounded: \(oldValue, privacy: .public) -> \(self.isSceneBackgrounded, privacy: .public). ObservableState instance: \(String(describing: self), privacy: .public)")
                }
            }
            let windowSceneProvider: any MCUI.UIWindowSceneProviding            // 0x1ce1ad3a4
            var subscriptions: Set<AnyCancellable> = []                         // 0x1ce1ad38c

            // 0x1ce1ad2cc
            init<P: MCUI.UIWindowSceneProviding>(windowSceneProvider: P) {
                self.windowSceneProvider = windowSceneProvider
                self.isSceneBackgrounded = windowSceneProvider.fn_1ce1bdb58?.activationState == .background   // 0x1ce1ad3cc
                NotificationCenter.default.publisher(for: UIScene.didEnterBackgroundNotification, object: nil)   // 0x1ce1ad42c
                    .sink { [weak self] notification in                         // 0x1ce1ad4bc
                        // 0x1ce1a8fd4
                        guard let self else { return }
                        if let object = notification.object as? UIWindowScene, let current = self.windowSceneProvider.fn_1ce1bdb58, object === current {
                            self.isSceneBackgrounded = true                     // 0x1ce1a954c
                        } else {
                            MCUI.nowPlayingLogger.log(level: .default, "Ignoring didEnterBackgroundNotification. notification: \(notification.description, privacy: .public). currentWindowScene: \(self.windowSceneProvider.fn_1ce1bdb58, privacy: .public)")   // 0x1ce1a9464
                        }
                    }
                    .store(in: &subscriptions)                                  // 0x1ce1ad59c
                NotificationCenter.default.publisher(for: UIScene.willEnterForegroundNotification, object: nil)   // 0x1ce1ad5fc
                    .sink { [weak self] notification in                         // 0x1ce1ad650
                        // 0x1ce1a963c
                        guard let self else { return }
                        if let object = notification.object as? UIWindowScene, let current = self.windowSceneProvider.fn_1ce1bdb58, object === current {
                            self.isSceneBackgrounded = false                    // 0x1ce1a9bb4
                        } else {
                            MCUI.nowPlayingLogger.log(level: .default, "Ignoring willEnterForegroundNotification. notification: \(notification.description, privacy: .public). currentWindowScene: \(self.windowSceneProvider.fn_1ce1bdb58, privacy: .public)")   // 0x1ce1a9acc
                        }
                    }
                    .store(in: &subscriptions)                                  // 0x1ce1ad6e4
            }

            // 0x1cded0260
            func fn_1cded0260(_ videoOutput: (any MPCVideoOutput)?) {
                externalPlaybackSubscription?.cancel()                          // 0x1cded0540, 0x1cded0554
                externalPlaybackSubscription = nil                              // 0x1cded05b4, 0x1cded0628
                guard let videoOutput else {                                    // 0x1cded05bc
                    isExternalPlaybackActive = false                            // 0x1cded061c, 0x1cded0ad0
                    return
                }
                if let object = videoOutput as? (any NSObject & MPCVideoOutput) {   // 0x1cded0648, 0x1cded0680
                    externalPlaybackSubscription = NSObject.KeyValueObservingPublisher(object: object, keyPath: \.isExternalPlaybackActive, options: [.initial, .new])   // 0x1cded06bc
                        .removeDuplicates()                                     // 0x1cded070c
                        .receive(on: DispatchQueue.main)                        // 0x1cded07ec
                        .sink { [weak self] isExternalPlaybackActive in         // 0x1cded08a4
                            // 0x1ce1a9ca0
                            guard let self else { return }
                            self.isExternalPlaybackActive = isExternalPlaybackActive
                        }                                                       // 0x1ce1a865c
                } else {
                    isExternalPlaybackActive = false                            // 0x1cded0938, 0x1cded0944
                    MCUI.nowPlayingLogger.log(level: .fault, "MPCVideoOutput value does not conform to NSObject. External playback observation will fail. \(String(describing: videoOutput), privacy: .public).")   // 0x1cded0a5c
                }
            }
        }
    }
}

extension MCUI.NowPlayingViewControllerProxy: MCUI.UIWindowSceneProviding {
    // 0x1ce1bdb58
    var fn_1ce1bdb58: UIWindowScene? {
        (viewController?.view.window ?? viewController?.expandedVC?.view.window)?.windowScene
    }
}

// 0x1ce1a3cc0
extension MCUI.VideoEnablementContext: CustomStringConvertible {
    // 0x1ce1a3a94
    var description: String {
        switch self {
        case .explicitlyDisabled(let isVideoVisibilityChangeAnimating):
            "Artwork treatment has video explicitly disabled, \(isVideoVisibilityChangeAnimating ? "but" : "and") isVideoVisibilityChangeAnimating: \(isVideoVisibilityChangeAnimating)"
        case let .visibilityDependent(isPictureInPictureEngaged, isExternalPlaybackActive, isPlayerCollapsed, isSceneBackgrounded):
            "isPictureInPictureEngaged: \(isPictureInPictureEngaged); isExternalPlaybackActive: \(isExternalPlaybackActive); isPlayerCollapsed: \(isPlayerCollapsed); isSceneBackgrounded: \(isSceneBackgrounded)"
        }
    }
}

// 0x1ce1a3cc8
func fn_1ce1a3cc8(_ previous: MCUI.VideoEnablementContext?, _ context: MCUI.VideoEnablementContext) -> MCUI.NowPlayingVideoEnablementChangeReason? {
    guard let previous else {
        switch context {
        case .explicitlyDisabled:
            return .userAction
        case let .visibilityDependent(_, _, isPlayerCollapsed, isSceneBackgrounded):
            if isSceneBackgrounded { return .sceneBackgrounded }
            return isPlayerCollapsed ? .playerCollapsed : .sceneForegrounded
        }
    }
    let wasEnabled: Bool = switch previous {                                    // 0x1ce1a3d00
    case .explicitlyDisabled(let isVideoVisibilityChangeAnimating): isVideoVisibilityChangeAnimating
    case let .visibilityDependent(isPictureInPictureEngaged, isExternalPlaybackActive, isPlayerCollapsed, isSceneBackgrounded):
        isPictureInPictureEngaged || isExternalPlaybackActive || !(isPlayerCollapsed || isSceneBackgrounded)
    }
    let isEnabled: Bool = switch context {                                      // 0x1ce1a3d24
    case .explicitlyDisabled(let isVideoVisibilityChangeAnimating): isVideoVisibilityChangeAnimating
    case let .visibilityDependent(isPictureInPictureEngaged, isExternalPlaybackActive, isPlayerCollapsed, isSceneBackgrounded):
        isPictureInPictureEngaged || isExternalPlaybackActive || !(isPlayerCollapsed || isSceneBackgrounded)
    }
    if wasEnabled == isEnabled { return nil }                                   // 0x1ce1a3d54
    switch (previous, context) {
    case let (.explicitlyDisabled(a), .explicitlyDisabled(b)):
        return a || b ? .userAction : .unknown                                  // 0x1ce1a3d3c
    case (.explicitlyDisabled, .visibilityDependent):
        return isEnabled ? .userAction : .unknown                               // 0x1ce1a3d90
    case (.visibilityDependent, .explicitlyDisabled):
        return wasEnabled ? .userAction : .unknown                              // 0x1ce1a3d60
    case let (.visibilityDependent(_, _, wasCollapsed, wasBackgrounded), .visibilityDependent(_, _, isCollapsed, isBackgrounded)):
        if wasCollapsed && !isCollapsed { return .playerExpanded }              // 0x1ce1a3de0
        if !wasCollapsed && isCollapsed { return .playerCollapsed }             // 0x1ce1a3dcc
        if wasBackgrounded && !isBackgrounded { return .sceneForegrounded }     // 0x1ce1a3df4
        if !wasBackgrounded && isBackgrounded { return .sceneBackgrounded }     // 0x1ce1a3e0c
        return .unknown                                                         // 0x1ce1a3e04
    }
}

extension MCUI.NowPlayingVideoMediaItem {
    // 0x1ce1a44f8
    func fn_1ce1a44f8(_ previous: MCUI.VideoEnablementContext?, _ context: MCUI.VideoEnablementContext, _ reason: MCUI.NowPlayingVideoEnablementChangeReason) {
        guard MCUI.Features(domain: "Podcasts", feature: "HLSRSS").isEnabled else { return }   // 0x1ce1a4690, 0x1cdeea610
        let wasEnabled: Bool? = switch previous {                               // 0x1ce1a46a8
        case nil: nil
        case .explicitlyDisabled(let isVideoVisibilityChangeAnimating)?: isVideoVisibilityChangeAnimating
        case let .visibilityDependent(isPictureInPictureEngaged, isExternalPlaybackActive, isPlayerCollapsed, isSceneBackgrounded)?:
            isPictureInPictureEngaged || isExternalPlaybackActive || !(isPlayerCollapsed || isSceneBackgrounded)
        }
        let isEnabled: Bool = switch context {                                  // 0x1ce1a46b4
        case .explicitlyDisabled(let isVideoVisibilityChangeAnimating): isVideoVisibilityChangeAnimating
        case let .visibilityDependent(isPictureInPictureEngaged, isExternalPlaybackActive, isPlayerCollapsed, isSceneBackgrounded):
            isPictureInPictureEngaged || isExternalPlaybackActive || !(isPlayerCollapsed || isSceneBackgrounded)
        }
        guard wasEnabled != isEnabled else {                                    // 0x1ce1a4714, 0x1ce1a4720
            MCUI.nowPlayingLogger.log(level: .default, "Skipping video enablement call as enablement state didn't change")   // 0x1ce1a47b4
            return
        }
        MCUI.nowPlayingLogger.log(level: .default, "Set NowPlayingVideoMediaItem.videoEnabled = \(isEnabled, privacy: .public). Context: \(context, privacy: .public). Media ID: \(self.mediaID, privacy: .public). Reason: \(String(describing: reason), privacy: .public).")   // 0x1ce1a4a4c, 0x1ce1a48e0
        updateEnabledStateHandler(isEnabled, reason)                            // 0x1ce1a4b14
    }
}

extension MPCVideoOutput {
    // 0x1ce1a3e18
    func fn_1ce1a3e18(_ context: MCUI.VideoEnablementContext, _ reason: MCUI.NowPlayingVideoEnablementChangeReason) {
        guard MCUI.Features(domain: "Podcasts", feature: "HLSRSS").isEnabled else { return }   // 0x1ce1a3f40, 0x1cdeea610
        let description = "Context: " + context.description + ". VideoOutput: " + (self.debugDescription ?? "unknown video output")   // 0x1ce1a3f90, 0x1ce1a3fdc, 0x1ce1a3fe8
        let isEnabled: Bool = switch context {                                  // 0x1ce1a4044, 0x1ce1a405c, 0x1ce1a41f8
        case .explicitlyDisabled(let isVideoVisibilityChangeAnimating): isVideoVisibilityChangeAnimating
        case let .visibilityDependent(isPictureInPictureEngaged, isExternalPlaybackActive, isPlayerCollapsed, isSceneBackgrounded):
            isPictureInPictureEngaged || isExternalPlaybackActive || !(isPlayerCollapsed || isSceneBackgrounded)
        }
        if videoEnabled == isEnabled {                                          // 0x1ce1a404c
            MCUI.nowPlayingLogger.log(level: .default, "MPCVideoOutput.videoEnabled is already \(self.videoEnabled, privacy: .public). \(description, privacy: .public)")   // 0x1ce1a4120, 0x1ce1a4178
            return
        }
        MCUI.nowPlayingLogger.log(level: .default, "Set MPCVideoOutput.videoEnabled = \(isEnabled, privacy: .public). \(description, privacy: .public). Reason: \(String(describing: reason), privacy: .public).")   // 0x1ce1a4338, 0x1ce1a43fc
        let reasonValue: Int = switch reason {                                  // 0x1ce1a4488
        case .unknown: 0
        case .userAction: 1
        case .playerExpanded: 2
        case .playerCollapsed: 3
        case .sceneForegrounded: 4
        case .sceneBackgrounded: 5
        }
        setVideoEnabled(isEnabled, reason: reasonValue)                         // 0x1ce1a4494
    }
}
#endif

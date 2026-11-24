import SwiftUI
import Combine
import Observation
import os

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
    class NowPlayingVideoPlayerDelegate: NSObject {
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
            unread_1ce1a757c()                                                  // 0x1ce1ad8b0
            unread_1ce1a7918()                                                  // 0x1ce1ad8b4
        }

        // 0x1ce1a7258
        func fn_1ce1a7258() {
            let task = Task { @MainActor [weak self] in                         // 0x1ce1a74d8
                // 0x1ce1aa62c
                let observations = Observations { self?.unread_1cded12f8() }    // 0x1ce1aa850, 0x1ce1aac74
                var previous: AnyObject? = nil                                  // 0x1ce1aa878
                for await videoOutput in observations {                         // 0x1ce1aa914, 0x1ce1aac70
                    guard let self else { return }                              // 0x1ce1aaaa8
                    if previous !== ((videoOutput as AnyObject?) ?? NSNull()) {   // 0x1ce1aab68, 0x1ce1aaac0
                        self.observableState.unread_1cded0260(videoOutput)      // 0x1ce1aabc0
                        previous = (videoOutput as AnyObject?) ?? NSNull()      // 0x1ce1aabd0
                    }
                }
            }
            _ = subscriptions.insert(AnyCancellable { task.cancel() })         // 0x1ce1a752c, 0x1cdf5fb44, 0x1ce074d08
        }

        // UNREAD 0x1cded12f8
        func unread_1cded12f8() -> (any MPCVideoOutput)? {
            fatalError("UNREAD 0x1cded12f8")
        }

        // UNREAD 0x1ce1a757c
        func unread_1ce1a757c() {
            fatalError("UNREAD 0x1ce1a757c")
        }

        // UNREAD 0x1ce1a7918
        func unread_1ce1a7918() {
            fatalError("UNREAD 0x1ce1a7918")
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

            // UNREAD 0x1cded0260
            func unread_1cded0260(_ videoOutput: (any MPCVideoOutput)?) {
                fatalError("UNREAD 0x1cded0260")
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
#endif

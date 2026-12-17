#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
import SwiftUI
import Combine
import Observation
import os
import SwiftUIPrivate
import _SwiftMedia_SwiftUI

extension MCUI {
    // 0x1ce24b980, 0x1ce1a4e98, 0x1ce19d718
    @Observable final class AspectRatioObserver {
        var aspectRatio: CGFloat? = nil
    }
}

extension MCUI.NowPlayingView {
    // 0x1ce24bd20
    struct MPCVideoOutputView: View {
        @EnvironmentObject var viewControllerProxy: MCUI.NowPlayingViewControllerProxy<A>   // 0x1cded8670, 0x1d0148f80
        let videoOutput: (any MPCVideoOutput)?
        var _aspectRatioObserver: LazyState<MCUI.AspectRatioObserver> = LazyState(wrappedValue: MCUI.AspectRatioObserver())   // 0x1ce19d490, 0x1ce19d718
        var aspectRatioObserver: MCUI.AspectRatioObserver { get { _aspectRatioObserver.wrappedValue } nonmutating set { _aspectRatioObserver.wrappedValue = newValue } }

        // 0x1ce19d268
        init(videoOutput: any MPCVideoOutput) {
            self.videoOutput = videoOutput
        }

        // 0x1ce19e750, 0x1ce19d770
        var body: some View {
            Color.clear
                .aspectRatio(aspectRatioObserver.aspectRatio, contentMode: .fit)   // 0x1d014be10, 0x1d0143930
                .overlay(alignment: .center) { fn_1ce19dd10() }   // 0x1ce1af348, 0x1d014b9d0
                .onAppear { fn_1ce19e210(aspectRatioObserver.aspectRatio, onAppear: true) }   // 0x1ce1af370, 0x1ce19e118
                .onChange(of: aspectRatioObserver.aspectRatio, initial: false) { _, newValue in   // 0x1d014ba50
                    fn_1ce19e210(newValue, onAppear: false)   // 0x1ce1af55c
                }
        }

        // 0x1ce19dd10
        @ViewBuilder func fn_1ce19dd10() -> some View {
            if let videoOutput {
                VideoOutputViewController(videoOutput: videoOutput, aspectRatioObserver: aspectRatioObserver)   // 0x1ce19df7c
                    .opacity(aspectRatioObserver.aspectRatio == nil ? 0 : 1)   // 0x1d014b9c0
            }
        }

        // 0x1ce19e210
        func fn_1ce19e210(_ aspectRatio: CGFloat?, onAppear: Bool) {
            let event = onAppear ? "onAppear" : "changed"
            let ratio = aspectRatio.map { String(describing: $0) } ?? "nil"
            let output = (videoOutput?.debugDescription).map { String(describing: $0) } ?? "nil"
            MCUI.nowPlayingLogger.log("Video aspectRatio \(event, privacy: .public): \(ratio, privacy: .public). videoOutput: \(output, privacy: .public).")   // 0x1ce278310
        }
    }

    // 0x1ce24bcc4
    struct MediaItemView: View {
        let item: MCUI.NowPlayingVideoMediaItem
        var _viewingExperience: LazyState<ViewingExperience> = LazyState(wrappedValue: .embedded)   // 0x1ce19fa54, 0x1ce19fe30
        var viewingExperience: ViewingExperience { get { _viewingExperience.wrappedValue } nonmutating set { _viewingExperience.wrappedValue = newValue } }
        var _isVideoObscuringContent: LazyState<Bool> = LazyState(wrappedValue: false)   // 0x1ce19ffac, 0x1cdeef2a8
        var isVideoObscuringContent: Bool { get { _isVideoObscuringContent.wrappedValue } nonmutating set { _isVideoObscuringContent.wrappedValue = newValue } }
        @EnvironmentObject var viewControllerProxy: MCUI.NowPlayingViewControllerProxy<A>   // 0x1cded8670, 0x1d0148f80

        // 0x1ce19d30c
        init(item: MCUI.NowPlayingVideoMediaItem) {
            self.item = item   // 0x1ce1adb38
        }

        // 0x1ce1a31f8, 0x1ce1a02b0
        var body: some View {
            let isVideoObscuringContentPublisher: AnyPublisher<Bool, Never>
            if let videoPlayerDelegate = fn_1ce1a0228() {
                isVideoObscuringContentPublisher = videoPlayerDelegate.isVideoObscuringContentSubject.eraseToAnyPublisher()
            } else {
                isVideoObscuringContentPublisher = Just(false).eraseToAnyPublisher()   // 0x1d01619b0
            }
            return MediaView(id: item.mediaID)   // 0x1d01775e0
                .mediaAllowedViewingExperiences(ViewingExperiences([.embedded, .expanded, .pip]))   // 0x1d013e4d0, 0x1d0178040
                .onViewingExperienceTransition { context in   // 0x1ce1aee9c, 0x1d0178030
                    await fn_1ce1a1174(context)
                }
                .modifier(MCUI.EscapeHandlingModifier(isEnabled: isVideoObscuringContent, updateViewingExperienceHandler: item.updateViewingExperienceHandler))   // 0x1d0148010, 0x1d014ba30
                .overlay(alignment: .center) { fn_1ce1a27a8() }   // 0x1ce1aef94
                .onReceive(isVideoObscuringContentPublisher) { isVideoObscuringContent = $0 }   // 0x1ce1af02c, 0x1d014bb60
                .onDisappear { fn_1ce1a2b78() }   // 0x1ce1af0cc, 0x1d014afd0
        }

        // 0x1ce1a0228
        func fn_1ce1a0228() -> MCUI.NowPlayingVideoPlayerDelegate? {
            viewControllerProxy.viewController.map { fn_1cdee4964($0) }   // 0x1ce18d59c, 0x1cded8ae4
        }

        // 0x1ce1a1174, 0x1ce1a14e0
        func fn_1ce1a1174(_ context: ViewingExperienceTransitionContext) async {
            if context.status.result == .completed {
                MCUI.nowPlayingLogger.log("Handling viewing experience transition: \(context.description). \(String(describing: context.fromExperience)) -> \(context.toExperience.description)")
                viewingExperience = context.toExperience   // 0x1ce19fe9c
            }
            if let videoPlayerDelegate = fn_1ce1a0228() {
                videoPlayerDelegate.fn_1ce1a1d4c(context)
            }
        }

        // 0x1ce1a27a8
        func fn_1ce1a27a8() -> some View {
            Color.clear
                .contentShape(Rectangle())
                .allowsHitTesting(viewingExperience == .embedded)   // 0x1d0177610
                .onTapGesture(count: 1) {   // 0x1ce1af31c, 0x1d014b0e0
                    item.updateViewingExperienceHandler(.expanded)   // 0x1ce1a2a6c
                }
        }

        // 0x1ce1a2b78
        func fn_1ce1a2b78() {
            if viewingExperience == .expanded {
                DispatchQueue.main.async {   // 0x1ce1af0f8, 0x1ce1a307c
                    item.updateViewingExperienceHandler(.embedded)
                    fn_1ce1a0228()?.fn_1ce1a7e0c("Starting transition from full screen video", false)
                    fn_1ce1a0228()?.fn_1ce1a7c3c("Completing transition from full screen video", false)
                }
            }
        }
    }

    // 0x1ce24be0c
    struct VideoOutputViewController: UIViewControllerRepresentable {
        let videoOutput: any MPCVideoOutput
        let aspectRatioObserver: MCUI.AspectRatioObserver
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics   // 0x1ce216cc0
        @Environment(MCUI.NPVM.HostedContent.self) var hostedContent   // 0x1cdeb1300, 0x1d0148150
        @Environment(\.displayedHostedContent) var displayedHostedContent   // 0x1ce216d00
        @Environment(MCUI.NPVM.Presentation.self) var presentation   // 0x1cdecf7c8, 0x1d0148150
        @EnvironmentObject var nowPlayingViewModel: MCUI.NPVM.NowPlayingViewModel   // 0x1cdeb13d8, 0x1d0148f80
        @EnvironmentObject var viewControllerProxy: MCUI.NowPlayingViewControllerProxy<A>   // 0x1cded8670, 0x1d0148f80

        // 0x1ce19f8d0, 0x1ce1ade44
        func makeUIViewController(context: Context) -> UIViewController {
            let playerViewController = videoOutput.playerViewController
            if let parent = playerViewController.parent {
                MCUI.nowPlayingLogger.log("Removing MPCVideoOutput.playerViewController from existing hierarchy. playerViewController: \(playerViewController, privacy: .public). existing parent: \(parent, privacy: .public)")
                MCUI.fn_1ce19e754(playerViewController)
            }
            let viewController = UIViewController()
            viewController.view.addSubview(playerViewController.view)
            playerViewController.view.frame = viewController.view.bounds
            playerViewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            viewController.addChild(playerViewController)
            playerViewController.didMove(toParent: viewController)
            MCUI.nowPlayingLogger.log("Returning wrapped MPCVideoOutput.playerViewController. playerViewController: \(playerViewController, privacy: .public). parent: \(viewController, privacy: .public)")
            return viewController
        }

        // 0x1ce19f8d8, 0x1ce1ae3a4
        func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
            context.coordinator.videoOutput = videoOutput   // 0x1ce19e7c0
            context.coordinator.deviceMetrics = deviceMetrics   // 0x1cdec2854
            context.coordinator.playerStyle = presentation.playerStyle   // 0x1cdeb0588
            context.coordinator.hostedContent = displayedHostedContent   // 0x1cdec8c80, 0x1ce1a57e0
            context.coordinator.updateContentSelection = { content, flag in   // 0x1ce1af984
                fn_1ce19f39c(content, flag)
            }
            videoOutput.videoOutputDelegate = viewControllerProxy.viewController.map { fn_1cdee4964($0) }   // 0x1ce18d59c, 0x1cded8ae4
        }

        // 0x1ce19f8e4, 0x1ce19f410
        static func dismantleUIViewController(_ uiViewController: UIViewController, coordinator: MCUI.VideoPlayerCoordinator) {
            coordinator.videoOutput?.exitFullScreen(completion: nil)
            if let playerViewController = uiViewController.children.first {
                MCUI.nowPlayingLogger.log("Dismantling wrapped MPCVideoOutput.playerViewController.\nplayerViewController: \(playerViewController, privacy: .public). parent: \(uiViewController, privacy: .public)")
                MCUI.fn_1ce19e754(playerViewController)
            } else {
                MCUI.nowPlayingLogger.log("Dismantling MPCVideoOutput.playerViewController wrapper: \(uiViewController, privacy: .public). No player view controller found.")
            }
        }

        // 0x1ce19f8f4, 0x1ce19e850
        func makeCoordinator() -> MCUI.VideoPlayerCoordinator {
            MCUI.VideoPlayerCoordinator(videoOutput: videoOutput,
                                        aspectRatioObserver: aspectRatioObserver,
                                        deviceMetrics: deviceMetrics,
                                        playerStyle: presentation.playerStyle,
                                        nowPlayingViewModel: nowPlayingViewModel,
                                        hostedContent: displayedHostedContent,
                                        videoPlayerDelegate: viewControllerProxy.viewController.map { fn_1cdee4964($0) },   // 0x1cded8ae4
                                        updateContentSelection: { content, flag in   // 0x1ce1af9c4
                                            fn_1ce19f39c(content, flag)
                                        })
        }

        // 0x1ce19f39c
        func fn_1ce19f39c(_ content: MCUI.NPVM.NowPlayingHostedContentID?, _ flag: Bool) {
            hostedContent.select(content: content, reason: .explicit, flag: flag)   // 0x1cdfff504, 0x1cdff8f38
        }
    }
}

extension MCUI {
    // 0x1ce24bdb0
    struct EscapeHandlingModifier: ViewModifier {
        let isEnabled: Bool
        let updateViewingExperienceHandler: (ViewingExperience) -> Void
        @FocusState var isFocused: Bool

        init(isEnabled: Bool, updateViewingExperienceHandler: @escaping (ViewingExperience) -> Void) {
            self.isEnabled = isEnabled
            self.updateViewingExperienceHandler = updateViewingExperienceHandler
            self._isFocused = FocusState()   // 0x1d0148010
        }

        // 0x1ce1a3a58, 0x1ce1a31fc
        func body(content: Content) -> some View {
            content
                .focusable(true)   // 0x1d0153f70
                .focused($isFocused)   // 0x1d014b980
                .onChange(of: isEnabled, initial: true) {   // 0x1d014ba60
                    isFocused = isEnabled   // 0x1ce1af79c
                }
                .onKeyPress(.escape) { fn_1ce1a3788() }   // 0x1ce1af83c, 0x1d0178050
        }

        // 0x1ce1a3788
        func fn_1ce1a3788() -> KeyPress.Result {
            MCUI.nowPlayingLogger.log("Handling escape keypress, moving to embedded viewing experience")
            updateViewingExperienceHandler(.embedded)
            return .handled
        }
    }

    // 0x1ce19e754
    static func fn_1ce19e754(_ viewController: UIViewController) {
        viewController.willMove(toParent: nil)
        viewController.removeFromParent()
        viewController.view.removeFromSuperview()
    }

    // 0x1ce24ba30
    final class VideoPlayerCoordinator: NSObject, UIGestureRecognizerDelegate {
        // 0x1ce19e7c0
        weak var videoOutput: (any MPCVideoOutput)? {
            didSet {
                if videoOutput !== oldValue {
                    fn_1ce1a4f54()
                    fn_1ce1a5660()
                }
            }
        }
        var deviceMetrics: NPVM.DeviceMetrics {
            didSet {
                if !NPVM.DeviceMetrics.fn_1cdeb2058(deviceMetrics, oldValue) {   // 0x1cdeb2058
                    fn_1ce1a56fc()
                }
            }
        }
        var playerStyle: NPVM.PlayerStyle {
            didSet {
                if playerStyle != oldValue {
                    fn_1ce1a56fc()
                    videoOutput?.showsPlaybackControls = false
                    fn_1ce1a5660()
                }
            }
        }
        var hostedContent: NPVM.NowPlayingHostedContentID? {
            didSet { fn_1ce1a57e0(oldValue) }
        }
        var updateContentSelection: (NPVM.NowPlayingHostedContentID?, Bool) -> Void
        weak var videoPlayerDelegate: NowPlayingVideoPlayerDelegate?
        var aspectRatioObserver: AspectRatioObserver? = nil
        var previousVideoSize: CGSize? = nil
        var subscriptions: Set<AnyCancellable> = []
        var sizeSubscription: AnyCancellable? = nil
        let nowPlayingViewModel: NPVM.NowPlayingViewModel
        let tapGestureRecognizer = UITapGestureRecognizer()
        let pinchGestureRecognizer = UIPinchGestureRecognizer()
        var onFullscreenStateChanged: ((Bool) -> Void)? = nil

        // 0x1ce19e850, 0x1ce1a7234
        init(videoOutput: any MPCVideoOutput,
             aspectRatioObserver: AspectRatioObserver,
             deviceMetrics: NPVM.DeviceMetrics,
             playerStyle: NPVM.PlayerStyle,
             nowPlayingViewModel: NPVM.NowPlayingViewModel,
             hostedContent: NPVM.NowPlayingHostedContentID?,
             videoPlayerDelegate: NowPlayingVideoPlayerDelegate?,
             updateContentSelection: @escaping (NPVM.NowPlayingHostedContentID?, Bool) -> Void) {
            self.videoOutput = videoOutput
            self.aspectRatioObserver = aspectRatioObserver
            self.deviceMetrics = deviceMetrics
            self.playerStyle = playerStyle
            self.nowPlayingViewModel = nowPlayingViewModel
            self.hostedContent = hostedContent
            self.videoPlayerDelegate = videoPlayerDelegate
            self.updateContentSelection = updateContentSelection
            super.init()
            videoOutput.showsPlaybackControls = false
            tapGestureRecognizer.addTarget(self, action: #selector(didTap))
            pinchGestureRecognizer.addTarget(self, action: #selector(didPinch(_:)))
            pinchGestureRecognizer.delegate = self
            fn_1ce1a4f54()
            if UIDevice.current.userInterfaceIdiom == .phone {
                NotificationCenter.default.publisher(for: UIDevice.orientationDidChangeNotification, object: nil)
                    .receive(on: DispatchQueue.main)
                    .sink { [weak self] _ in   // 0x1ce1af88c
                        self?.fn_1ce1a58a8()
                    }
                    .store(in: &subscriptions)
            }
            nowPlayingViewModel.pendingTransition
                .sink { [weak self] destination in   // 0x1ce1af848
                    self?.fn_1ce1a5c74(destination)
                }
                .store(in: &subscriptions)
            fn_1ce1a5e98()
            if let videoPlayerDelegate {
                Publishers.CombineLatest(videoPlayerDelegate.isVideoFullscreenSubject, videoPlayerDelegate.isVideoObscuringContentSubject)   // 0x1d01778c0
                    .sink { [weak self] _, _ in   // 0x1ce1af858, 0x1ce1af850, 0x1ce1a5f48
                        self?.fn_1ce1a5e98()
                    }
                    .store(in: &subscriptions)
            }
            fn_1ce1a56fc()
            fn_1ce1a5660()
        }

        // 0x1ce1a4f54
        func fn_1ce1a4f54() {
            videoOutput?.playerViewController.view.addGestureRecognizer(tapGestureRecognizer)
            videoOutput?.playerViewController.view.addGestureRecognizer(pinchGestureRecognizer)
            previousVideoSize = nil
            if let videoOutput {
                if let object = videoOutput as? (any NSObject & MPCVideoOutput) {
                    sizeSubscription = NSObject.KeyValueObservingPublisher(object: object, keyPath: \.presentationSize, options: [.initial, .new])   // 0x1ce2170f8, 0x1cdf1effc, 0x1d0142ea0
                        .map { Optional($0) }   // 0x1ce1a6020
                        .eraseToAnyPublisher()
                        .sink { [weak self] size in   // 0x1ce1af8a4
                            self?.fn_1ce1a6030(size)
                        }
                    return
                }
                MCUI.nowPlayingLogger.log(level: .fault, "MPCVideoOutput value does not conform to NSObject. Presentation size observation will fail. \(String(describing: videoOutput), privacy: .public).")
            }
            sizeSubscription = nil
        }

        // 0x1ce1a6030
        func fn_1ce1a6030(_ size: CGSize?) {
            let previousVideoSize = self.previousVideoSize
            if size != previousVideoSize {
                let from = previousVideoSize.map { String(describing: $0) } ?? "nil"
                let to = size.map { String(describing: $0) } ?? "nil"
                let output = videoOutput.map { String(describing: $0) } ?? "nil"
                MCUI.nowPlayingLogger.log("Video output presentationSize changed from \(from, privacy: .public) to \(to, privacy: .public). Video output: \(output, privacy: .public).")
                if let size, size != .zero {
                    DispatchQueue.main.async { [weak self] in   // 0x1ce1af8e4, 0x1ce1a68d4
                        guard let self, let aspectRatioObserver = self.aspectRatioObserver else { return }
                        aspectRatioObserver.aspectRatio = size.width / size.height
                    }
                }
            }
            self.previousVideoSize = size
        }

        // 0x1ce1a5660
        func fn_1ce1a5660() {
            videoOutput?.canStartPictureInPictureAutomaticallyFromInline = playerStyle == .fullScreen && hostedContent == nil
        }

        // 0x1ce1a56fc
        func fn_1ce1a56fc() {
            guard playerStyle != .mini else {
                videoOutput?.allowsVideoFrameAnalysis = false
                return
            }
            if deviceMetrics.layout == .regularExtended {
                videoOutput?.allowsVideoFrameAnalysis = true
            } else {
                videoOutput?.allowsVideoFrameAnalysis = hostedContent == nil
            }
        }

        // 0x1ce1a57e0
        func fn_1ce1a57e0(_ oldValue: NPVM.NowPlayingHostedContentID?) {
            if hostedContent != oldValue {
                fn_1ce1a56fc()
                fn_1ce1a5660()
            }
        }

        // 0x1ce1a58a8
        func fn_1ce1a58a8() {
            if videoOutput?.playerViewController.presentedViewController != nil { return }
            let orientation = UIDevice.current.orientation
            if orientation.isLandscape, playerStyle == .fullScreen, hostedContent == nil {   // 0x1ce1af894
                fn_1ce1a59c0()
            }
        }

        // 0x1ce1a59c0
        func fn_1ce1a59c0() {
            if videoOutput?.playerViewController.presentedViewController != nil {
                MCUI.nowPlayingLogger.log("Suppressing enterFullScreen call since a view controller is already being presented (for example, a popover in the process of being dismissed). See rdar://176905045")
                return
            }
            guard let videoOutput else { return }
            videoPlayerDelegate?.fn_1ce1a6a20(true)
            videoOutput.enterFullScreen(completion: nil)
        }

        // 0x1ce1a5c74
        func fn_1ce1a5c74(_ destination: NPVM.TransitionDestination?) {
            guard case .miniPlayer = destination else { return }
            MCUI.nowPlayingLogger.log("VideoPlayerCoordinator found pending collapse transition, exiting fullscreen if necessary.")
            videoOutput?.exitFullScreen(completion: nil)
        }

        // 0x1ce1a5e98
        func fn_1ce1a5e98() {
            guard let videoPlayerDelegate else { return }
            let hidesBackground = videoPlayerDelegate.isVideoFullscreenSubject.value || videoPlayerDelegate.isVideoObscuringContentSubject.value
            videoOutput?.hidesVideoPlayerBackground = hidesBackground
        }

        // 0x1ce1a6c34, 0x1ce1a6e7c
        @objc func didTap() {
            if deviceMetrics.isFullSizeArtworkAlwaysDisplayed || hostedContent == nil {   // 0x1cdf3ff1c
                fn_1ce1a59c0()
                return
            }
            MCUI.nowPlayingLogger.log("Dismissing selected content because video thumbnail was tapped")
            updateContentSelection(nil, true)
        }

        // 0x1ce1a6ec4, 0x1ce1a6f40
        @objc func didPinch(_ gestureRecognizer: UIPinchGestureRecognizer) {
            guard gestureRecognizer.scale > 1 else { return }
            if deviceMetrics.layout == .regularExtended || hostedContent == nil {
                fn_1ce1a59c0()
            }
        }

        // 0x1ce1a6fa8, 0x1ce1a70b8
        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
            guard gestureRecognizer == pinchGestureRecognizer,
                  let other = otherGestureRecognizer as? UIPinchGestureRecognizer,
                  let videoOutput,
                  let playerView = videoOutput.playerViewController.view,
                  let otherView = other.view else { return false }
            return otherView.isDescendant(of: playerView)
        }
    }
}

extension MCUI.NowPlayingVideoPlayerDelegate: @preconcurrency MPCVideoOutputDelegate {
    // 0x1ce1aa120, 0x1ce1a9f28
    func videoOutput(_ videoOutput: any MPCVideoOutput, willBeginFullScreenPresentationWithAnimationCoordinator coordinator: any UIViewControllerTransitionCoordinator) {
        videoOutput.showsPlaybackControls = true
        fn_1ce1a6a20(true)
        isVideoObscuringContentSubject.value = false
        coordinator.animate(alongsideTransition: { _ in }, completion: { [weak self] context in   // 0x1cdecfed8, 0x1ce1ae970, 0x1ce1aa098
            self?.isVideoObscuringContentSubject.value = !context.isCancelled
        })
    }

    // 0x1ce1aa310, 0x1ce1aa138
    func videoOutput(_ videoOutput: any MPCVideoOutput, willEndFullScreenPresentationWithAnimationCoordinator coordinator: any UIViewControllerTransitionCoordinator) {
        isVideoObscuringContentSubject.value = false
        coordinator.animate(alongsideTransition: { _ in }, completion: { context in   // 0x1cdecfed8, 0x1ce1ae968, 0x1ce1aa29c
            videoOutput.showsPlaybackControls = context.isCancelled
            self.fn_1ce1a6a20(context.isCancelled)
            self.isVideoObscuringContentSubject.value = context.isCancelled
        })
    }

    // 0x1ce1aa3b8, 0x1ce1ae774
    func videoOutputWillStartPictureInPicture(_ videoOutput: any MPCVideoOutput) {
        observableState.isPictureInPictureEngaged = true
    }

    // 0x1ce1aa3e4, 0x1ce1ae774
    func videoOutputDidStartPictureInPicture(_ videoOutput: any MPCVideoOutput) {
        observableState.isPictureInPictureEngaged = true
    }

    // 0x1ce1aa488, 0x1ce1ae774
    func videoOutputWillStopPictureInPicture(_ videoOutput: any MPCVideoOutput) {
        observableState.isPictureInPictureEngaged = true
    }

    // 0x1ce1aa4b4, 0x1ce1ae850
    func videoOutputDidStopPictureInPicture(_ videoOutput: any MPCVideoOutput) {
        observableState.isPictureInPictureEngaged = false
    }

    // 0x1ce1aa4e0, 0x1ce1ae850
    func videoOutput(_ videoOutput: any MPCVideoOutput, failedToStartPictureInPictureWithError error: any Error) {
        observableState.isPictureInPictureEngaged = false
    }

    // 0x1ce1a6a20
    func fn_1ce1a6a20(_ isFullscreen: Bool) {
        MCUI.nowPlayingLogger.log("NowPlayingVideoPlayerDelegate fullscreen video changed to \(isFullscreen, privacy: .public)")
        if !isFullscreen {
            becomeFirstResponder?()
        }
        isVideoFullscreenSubject.value = isFullscreen
    }

    // 0x1ce1a1d4c
    func fn_1ce1a1d4c(_ context: ViewingExperienceTransitionContext) {
        let isFromFullscreen = context.fromExperience?.isFullscreen ?? false
        let isToFullscreen = context.toExperience.isFullscreen
        if isFromFullscreen {
            guard !isToFullscreen else { return }
            if context.status == .preparing {
                fn_1ce1a7e0c("Starting transition from full screen video", false)
            } else if context.status.result == .completed {
                fn_1ce1a7c3c("Completing transition from full screen video", false)
            }
        } else {
            guard isToFullscreen else { return }
            if context.status == .preparing {
                fn_1ce1a7c3c("Starting transition to full screen video", true)
            } else if context.status.result == .completed {
                fn_1ce1a7e0c("Completing transition to full screen video", true)
            }
        }
    }

    // 0x1ce1a7c3c
    func fn_1ce1a7c3c(_ message: StaticString, _ isFullscreen: Bool) {
        os_log(message, log: OSLog(subsystem: "com.apple.amp.MediaCoreUI", category: "NowPlaying"), type: .default)   // 0x1e79267a0, 0x1e790d268
        fn_1ce1a6a20(isFullscreen)
    }

    // 0x1ce1a7e0c
    func fn_1ce1a7e0c(_ message: StaticString, _ isVideoObscuringContent: Bool) {
        os_log(message, log: OSLog(subsystem: "com.apple.amp.MediaCoreUI", category: "NowPlaying"), type: .default)   // 0x1e79267a0, 0x1e790d268
        isVideoObscuringContentSubject.send(isVideoObscuringContent)
    }
}
#endif

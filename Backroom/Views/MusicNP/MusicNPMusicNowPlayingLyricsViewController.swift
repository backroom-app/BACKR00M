import SwiftUI
import UIKit

@MainActor
protocol MusicNPLyricsSource: AnyObject {
    func lyrics(for song: MediaItem) async -> Lyrics?
    func supportsLyrics(for song: MediaItem) -> Bool
    func hasStoreLyrics(for song: MediaItem) -> Bool
    var isNetworkReachable: Bool { get }
    var translationButtonSide: CGFloat { get }
    var vocalSliderTop: CGFloat { get }
    var storeLyricsSpacing: CGFloat { get }
    var controlsBottomSpacing: CGFloat { get }
}

@MainActor
final class MusicNPBackroomLyricsSource: MusicNPLyricsSource {
    var isNetworkReachable = true
    var translationButtonSide: CGFloat = 44
    var vocalSliderTop: CGFloat = 0
    var storeLyricsSpacing: CGFloat = 0
    var controlsBottomSpacing: CGFloat = 0

    func lyrics(for song: MediaItem) async -> Lyrics? {
        let first = await LyricsService.lyrics(for: song)
        return await LyricsService.syncedLyrics(for: song, first: first) ?? first
    }

    func supportsLyrics(for song: MediaItem) -> Bool {
        LyricsService.cachedHasLyrics(for: song) != false || isNetworkReachable
    }

    func hasStoreLyrics(for song: MediaItem) -> Bool {
        LyricsService.cachedHasLyrics(for: song) == true
    }
}

@MainActor
protocol MusicNPMusicNowPlayingLyricsViewControllerDelegate: AnyObject {
    func lyricsViewControllerStateDidChange(payload: UInt8, tag: UInt8)
}

@MainActor
final class MusicNPMusicNowPlayingLyricsViewController: UIViewController, UIViewControllerTransitioningDelegate {

    enum State: Equatable {
        case none
        case loaded(isTimeSynced: Bool)
    }

    let lyricsSource: any MusicNPLyricsSource
    let player: PlaybackCoordinator?

    var nowPlaying: MediaItem? {
        didSet { syncNowPlaying() }
    }
    weak var delegate: (any MusicNPMusicNowPlayingLyricsViewControllerDelegate)?
    var layout = false
    var lyricsCompositingFilter: String?
    var state: State = .none {
        didSet { delegate?.lyricsViewControllerStateDidChange(payload: statePayload, tag: stateTag) }
    }
    var containerSize: CGSize = .zero
    var artworkFrame: CGRect = .zero
    var container: UIView?
    var syncedLyricsViewController: MusicNPSyncedLyricsViewController?
    var gradientMaskLayer: CAGradientLayer?
    var translationButton: UIButton?
    var areControlsHidden = false
    var currentLyricsTask: (task: Task<Void, Never>, song: MediaItem?)?
    var song: MediaItem?
    var modelPlayEvent: String?
    var didAppearOnce = false
    var backgroundObserver: NSObjectProtocol?
    var isBackgrounded = false
    var didActivateObserver: NSObjectProtocol?
    var presentationObserver: NSObjectProtocol?
    var dismissalObserver: NSObjectProtocol?
    var optionsObserver: NSObjectProtocol?
    var lyrics: Lyrics?
    var activityIndicatorStartTask: Task<Void, Never>?
    var sharingTransitionView: UIView?
    var vocalAttenuationToggleSlider: UISlider?
    var vocalCommandsFilter: AnyObject?
    var tapToRadarButton: UIButton?
    var reportingController: AnyObject?
    var visibleDuration: TimeInterval = 0
    var lyricsVisibilityStart: Date?

    var accessibilityVocalAttenuationToggleSlider: UISlider? { vocalAttenuationToggleSlider }

    init(lyricsSource: any MusicNPLyricsSource, player: PlaybackCoordinator?) {
        self.lyricsSource = lyricsSource
        self.player = player
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    isolated deinit {
        currentLyricsTask?.task.cancel()
        activityIndicatorStartTask?.cancel()
        let center = NotificationCenter.default
        for observer in [backgroundObserver, didActivateObserver, presentationObserver, dismissalObserver, optionsObserver] {
            if let observer { center.removeObserver(observer) }
        }
    }

    // 0x100284084
    override func viewDidLoad() {
        super.viewDidLoad()
        view.layer.allowsGroupBlending = false
        view.preservesSuperviewLayoutMargins = true
        viewRespectsSystemMinimumLayoutMargins = false
        view.insetsLayoutMarginsFromSafeArea = false

        let container = UIView(frame: view.bounds)
        container.preservesSuperviewLayoutMargins = true
        container.layer.compositingFilter = lyricsCompositingFilter
        view.addSubview(container)
        self.container = container

        let synced = MusicNPSyncedLyricsViewController()
        synced.view.backgroundColor = .clear
        synced.view.accessibilityIdentifier = "lyricsSyncedView"
        synced.seekHandler = { [weak self] time in self?.player?.seek(to: time) } // guess
        syncedLyricsViewController = synced
        addChild(synced)
        container.addSubview(synced.view)
        synced.didMove(toParent: self)

        let button = UIButton(type: .system)
        button.isHidden = true
        translationButton = button
        view.addSubview(button)

        let mask = CAGradientLayer()
        mask.colors = [UIColor.clear.cgColor, UIColor.white.cgColor, UIColor.white.cgColor, UIColor.clear.cgColor]
        mask.frame = container.bounds
        container.layer.mask = mask
        gradientMaskLayer = mask

        registerForTraitChanges([UITraitVerticalSizeClass.self, UITraitHorizontalSizeClass.self]) { (self: Self, _: UITraitCollection) in
            self.view.setNeedsLayout()
        }
        registerForTraitChanges([UITraitUserInterfaceIdiom.self]) { (self: Self, _: UITraitCollection) in
            self.view.setNeedsLayout()
        }

        let center = NotificationCenter.default
        backgroundObserver = center.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.isBackgrounded = true
            }
        }
        didActivateObserver = center.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.isBackgrounded = false
            }
        }
    }

    // 0x100288520
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        lyricsVisibilityStart = Date()
        didAppearOnce = true
    }

    // 0x100288700
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if let start = lyricsVisibilityStart {
            visibleDuration += Date().timeIntervalSince(start)
            lyricsVisibilityStart = nil
        }
        currentLyricsTask?.task.cancel()
        currentLyricsTask = nil
    }

    // 0x1002892fc
    lazy var staticLyricsTextView: UITextView = {
        // 0x10028935c
        let textView = UITextView()
        textView.preservesSuperviewLayoutMargins = true
        textView.backgroundColor = .clear
        textView.showsHorizontalScrollIndicator = false
        textView.isEditable = false
        textView.isSelectable = false
        textView.textContainer.lineFragmentPadding = 0
        let bodyLeading = MusicNPLyricsSpecs.defaultSpecs().titleFont.lineHeight // guess
        textView.textContainerInset.top = 48.0 - bodyLeading
        return textView
    }()

    // 0x10028a398
    func updateGradientMask() {
        let idiom = traitCollection.userInterfaceIdiom.rawValue
        let unit = containerSize.height / 100.0
        var bottom = (UInt(bitPattern: idiom) < 2 ? 21.0 : 11.5) * unit
        let top: CGFloat
        if case .loaded(let isTimeSynced) = state, isTimeSynced {
            top = unit * 7.5
            if syncedLyricsViewController!.mode == .scroll {
                bottom = containerSize.height / 100.0
            }
        } else {
            top = staticLyricsTextView.textContainerInset.top
        }
        let mask = gradientMaskLayer!
        mask.locations = [NSNumber(value: 0.0), NSNumber(value: top / view.bounds.height), NSNumber(value: 1 - bottom / view.bounds.height), NSNumber(value: 1.0)]
        mask.frame = view.bounds
        staticLyricsTextView.textContainerInset.bottom = bottom
    }

    var lyricsTopInset: CGFloat {
        guard !layout, case .loaded(let isTimeSynced) = state, isTimeSynced else {
            return 0
        }
        return max(artworkFrame.maxY, 0) // guess
    }

    // 0x100289448
    func updateSpecs() {
        guard case .loaded(let isTimeSynced) = state, isTimeSynced, let synced = syncedLyricsViewController else {
            return
        }
        var specs = MusicNPLyricsSpecs.defaultSpecs()
        let layoutType = traitCollection[MusicNPLayoutTypeTrait.self]
        let size = containerSize
        func anchorToArtwork() {
            specs.anchorValue = artworkFrame.origin.x
            specs.metric20 = artworkFrame.origin.y
            specs.metric28 = artworkFrame.size.width
            specs.metric30 = artworkFrame.size.height
            specs.anchorMode = 0x80
        }
        func anchorToPercent() {
            specs.anchorValue = 20.0
            specs.metric20 = 0
            specs.metric28 = 0
            specs.metric30 = 0
            specs.anchorMode = 0x40
        }
        switch layoutType {
        case 0:
            break
        case 1:
            if size.width / size.height >= 2.0 {
                if size.width <= 800, size.height > 600 { anchorToPercent() } else { anchorToArtwork() }
            } else if size.width > 800 {
                anchorToArtwork()
            } else {
                anchorToPercent()
            }
        case 2:
            anchorToPercent()
        default:
            anchorToArtwork()
        }
        let current = synced.specs
        if current.anchorValue == specs.anchorValue, current.anchorMode == specs.anchorMode, current.metric20 == specs.metric20, current.metric28 == specs.metric28, current.metric30 == specs.metric30 {
            return
        }
        synced.specs = specs
    }

    // 0x100288820
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateSpecs()
        updateGradientMask()
        let bounds = view.bounds
        let margins = view.layoutMargins
        container?.frame = bounds
        let inset = lyricsTopInset
        syncedLyricsViewController?.view.frame = CGRect(x: 0, y: inset, width: bounds.width, height: bounds.height - inset)

        guard let slider = vocalAttenuationToggleSlider else { return }
        let sliderSize = slider.intrinsicContentSize
        let side = lyricsSource.translationButtonSide

        if !layout {
            let y = bounds.height - lyricsSource.controlsBottomSpacing - sliderSize.height
            slider.frame = CGRect(x: bounds.width - margins.right - sliderSize.width, y: y, width: sliderSize.width, height: sliderSize.height)
            translationButton?.frame = CGRect(x: margins.left, y: bounds.height - lyricsSource.controlsBottomSpacing - side, width: side, height: side)
            if let radar = tapToRadarButton {
                let size = radar.sizeThatFits(bounds.size)
                radar.frame = CGRect(x: bounds.width - margins.right - size.width, y: margins.top, width: size.width, height: size.height)
            }
            return
        }

        let sliderX = bounds.width - margins.right - sliderSize.width
        slider.frame = CGRect(x: sliderX, y: lyricsSource.vocalSliderTop, width: sliderSize.width, height: 0)

        var buttonY = lyricsSource.vocalSliderTop
        if let song, lyricsSource.hasStoreLyrics(for: song) {
            buttonY = slider.frame.maxY + lyricsSource.storeLyricsSpacing
        }
        translationButton?.frame = CGRect(x: slider.frame.minX, y: buttonY, width: side, height: side)

        if let radar = tapToRadarButton, let button = translationButton {
            let size = radar.sizeThatFits(bounds.size)
            radar.frame = CGRect(x: button.frame.minX, y: button.frame.maxY + lyricsSource.storeLyricsSpacing, width: size.width, height: size.height)
        }
    }

    // 0x100281dd0
    func syncNowPlaying() {
        guard let item = nowPlaying else {
            song = nil
            refreshLyrics(previousSong: nil)
            return
        }
        let previous = song
        song = item
        refreshLyrics(previousSong: previous)
        modelPlayEvent = item.id
        view.setNeedsLayout()
        view.layoutIfNeeded()
    }

    // 0x10028a69c
    func refreshLyrics(previousSong: MediaItem?) {
        guard let song, lyricsSource.supportsLyrics(for: song) else {
            currentLyricsTask?.task.cancel()
            currentLyricsTask = nil
            lyrics = nil
            syncedLyricsViewController?.set(lyrics: nil, forceUpdate: false)
            state = .none
            return
        }
        if let previousSong, previousSong.id == song.id, lyrics != nil { return }
        currentLyricsTask?.task.cancel()
        currentLyricsTask = (startLyricsTask(for: song), song)
    }

    // 0x10029db60
    func environmentMonitorDidChangeNetworkReachability(_ reachable: Bool) {
        guard let song, reachable, lyricsSource.isNetworkReachable else { return }
        guard state == .none, lyrics == nil, currentLyricsTask == nil else { return }
        guard lyricsSource.supportsLyrics(for: song) else { return }
        currentLyricsTask = (startLyricsTask(for: song), song)
    }

    private func startLyricsTask(for song: MediaItem) -> Task<Void, Never> {
        let source = lyricsSource
        return Task { @MainActor [weak self] in
            let found = await source.lyrics(for: song)
            guard !Task.isCancelled, let self, self.song?.id == song.id else { return }
            self.currentLyricsTask = nil
            self.lyrics = found
            if self.syncedLyricsViewController?.timingProvider == nil {
                self.syncedLyricsViewController?.timingProvider = MusicNPBackroomLyricsTiming() // guess
            }
            self.syncedLyricsViewController?.set(lyrics: found.map { MusicNPBackroomSyncedLyrics($0) }, forceUpdate: false)
            self.state = found.map { .loaded(isTimeSynced: $0.isSynced) } ?? .none
            self.view.setNeedsLayout()
        }
    }
}

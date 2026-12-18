import Combine
import os
import UIKit

enum MusicNPEditorialVideoArtworkFlavor: Hashable, CustomStringConvertible {
    case motionDetailSquare
    case motionDetailTall

    var description: String {
        switch self {
        case .motionDetailSquare: return "motionDetailSquare"
        case .motionDetailTall: return "motionDetailTall"
        }
    }
}

@MainActor
final class MusicNPMotionArtworkManager {
    @Published var currentNowPlayingMotionData: MusicNPMotionData?
    @Published var availableNowPlayingMotionData: [MusicNPEditorialVideoArtworkFlavor: MusicNPMotionData]
    var allowNowPlayingTallMotionArtwork: Bool
    @Published var supportedNowPlayingArtworkFlavors: [MusicNPEditorialVideoArtworkFlavor]
    @Published var motionDataClients: Set<ObjectIdentifier>
    @Published var activeNowPlayingInfoCenterFlavors: Set<MusicNPEditorialVideoArtworkFlavor>
    @Published var isInForeground: Bool
    var cachedMotionData: [MusicNPMotionData]
    weak var window: UIWindow? {
        didSet { windowDidChange(from: oldValue) }
    }
    var cancellables: Set<AnyCancellable>
    var didActivateObserver: NSObjectProtocol?
    var didEnterBackgroundObserver: NSObjectProtocol?
    var windowSceneDidUpdateEffectiveGeometryObserver: NSKeyValueObservation?
    var nowPlayingInfoCenterMotionDataObservationTask: Task<Void, Never>?

    private static let motionLogger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "Backroom", category: "NowPlaying.motion")

    // 0x1002cc2a8
    init() {
        currentNowPlayingMotionData = nil
        availableNowPlayingMotionData = [:]
        allowNowPlayingTallMotionArtwork = false
        supportedNowPlayingArtworkFlavors = []
        motionDataClients = []
        activeNowPlayingInfoCenterFlavors = []
        isInForeground = false
        cachedMotionData = []
        cancellables = []
        didActivateObserver = nil
        didEnterBackgroundObserver = nil
        windowSceneDidUpdateEffectiveGeometryObserver = nil
        nowPlayingInfoCenterMotionDataObservationTask = nil
        didActivateObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.isInForeground = true }
        }
        didEnterBackgroundObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.isInForeground = false }
        }
        updateSupportedNowPlayingArtworkFlavors()
        let flavors = activeNowPlayingInfoCenterFlavors.description
        Self.motionLogger.log("Initial activeNowPlayingInfoCenterFlavors: \(flavors, privacy: .public)")
    }

    // 0x1002cb5cc
    func updateSupportedNowPlayingArtworkFlavors() {
        guard allowNowPlayingTallMotionArtwork else {
            supportedNowPlayingArtworkFlavors = [.motionDetailSquare]
            return
        }
        supportedNowPlayingArtworkFlavors = [.motionDetailSquare, .motionDetailTall]
    }

    // 0x10007b65c
    private func windowDidChange(from oldWindow: UIWindow?) {
        if oldWindow === window { return }
        updateSupportedNowPlayingArtworkFlavors()
        windowSceneDidUpdateEffectiveGeometryObserver = nil
        guard let windowScene = window?.windowScene else { return }
        windowSceneDidUpdateEffectiveGeometryObserver = windowScene.observe(\.effectiveGeometry) { [weak self] _, _ in
            MainActor.assumeIsolated { self?.updateSupportedNowPlayingArtworkFlavors() }
        }
    }

    func addMotionDataClient(_ client: AnyObject) {
        motionDataClients.insert(ObjectIdentifier(client))
    }

    func removeMotionDataClient(_ client: AnyObject) {
        motionDataClients.remove(ObjectIdentifier(client))
    }
}

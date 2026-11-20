import SwiftUI

struct LaunchSwitch {
    let environmentKey: String
    let defaultsKey: String

    func read() -> String? {
        if let value = ProcessInfo.processInfo.environment[environmentKey] {
            UserDefaults.standard.set(value, forKey: defaultsKey)
            return value
        }
        return UserDefaults.standard.string(forKey: defaultsKey)
    }
}

enum NowPlayingHost: String {
    case lnPopup, native, mcui

    static let current: NowPlayingHost = {
        let hostSwitch = LaunchSwitch(environmentKey: "AMR_NP_HOST", defaultsKey: "AMRNowPlayingHost")
        if let raw = hostSwitch.read(), let host = NowPlayingHost(rawValue: raw) {
            return host == .mcui ? .lnPopup : host
        }
        let legacy = LaunchSwitch(environmentKey: "AMR_NATIVE_NP", defaultsKey: "AMRNativeNowPlaying")
        return legacy.read() == "1" ? .native : .lnPopup
    }()
}

struct NowPlayingHostMount: ViewModifier {
    let host: NowPlayingHost
    let player: PlaybackCoordinator
    let skipGate: LNPopupSkipGate

    func body(content: Content) -> some View {
        content
    }
}

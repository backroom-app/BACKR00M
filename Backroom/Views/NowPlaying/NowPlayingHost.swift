import SwiftUI

struct LaunchSwitch {
    let environmentKey: String?
    let defaultsKey: String

    func read() -> String? {
        if let key = environmentKey, let value = ProcessInfo.processInfo.environment[key] {
            FileDefaults.shared.set(value, forKey: defaultsKey)
            return value
        }
        return FileDefaults.shared.string(forKey: defaultsKey)
    }
}

enum NowPlayingHost: String {
    case lnPopup, native, mcui
    case musicNP = "musicnp"

    static let settingKey = "AMRNowPlayingHostDefaultMusicNP"

    static let current: NowPlayingHost = {
        #if DEBUG
        let hostEnvKey: String? = "AMR_NP_HOST"
        let legacyEnvKey: String? = "AMR_NATIVE_NP"
        #else
        let hostEnvKey: String? = nil
        let legacyEnvKey: String? = nil
        #endif
        let hostSwitch = LaunchSwitch(environmentKey: hostEnvKey, defaultsKey: settingKey)
        if let raw = hostSwitch.read(), let host = NowPlayingHost(rawValue: raw) {
            #if MCUI_LIVE
            return host
            #else
            return host == .mcui ? .lnPopup : host
            #endif
        }
        let legacy = LaunchSwitch(environmentKey: legacyEnvKey, defaultsKey: "AMRNativeNowPlaying")
        if legacy.read() == "1" { return .native }
        #if DEBUG
        return .musicNP
        #else
        return .lnPopup
        #endif
    }()
}

struct NowPlayingHostMount: ViewModifier {
    let host: NowPlayingHost
    let player: PlaybackCoordinator
    let skipGate: LNPopupSkipGate

    @ViewBuilder func body(content: Content) -> some View {
        if host == .musicNP {
            content.modifier(MusicNPMount(player: player))
        } else {
            mcuiBody(content: content)
        }
    }

    @ViewBuilder private func mcuiBody(content: Content) -> some View {
        #if MCUI_LIVE
        if host == .mcui {
            content.modifier(MCUIMount(player: player))
        } else {
            content
        }
        #else
        content
        #endif
    }
}

#if DEBUG
import SwiftUI

struct NowPlayingHostSections: View {
    @FileStorage(NowPlayingHost.settingKey) private var hostRaw = ""

    var body: some View {
        Section {
            SettingRow {
                Toggle("Music.app Now Playing", isOn: Binding(
                    get: { hostRaw.isEmpty || hostRaw == NowPlayingHost.musicNP.rawValue },
                    set: { hostRaw = $0 ? NowPlayingHost.musicNP.rawValue : NowPlayingHost.lnPopup.rawValue }))
                Text("Uses the port of Apple Music's Now Playing and music bar instead of Backroom's. Takes effect the next time Backroom opens.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } header: {
            Text("Now Playing")
        }
    }
}
#endif

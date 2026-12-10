import SwiftUI

@MainActor
final class SongVideoChoice: ObservableObject {
    static let shared = SongVideoChoice()
    private static let key = "amr.songVideoPicked.v1"
    @Published private(set) var picked: Set<String>

    private init() {
        picked = Set(FileDefaults.shared.stringArray(forKey: Self.key) ?? [])
    }

    func wantsVideo(_ song: Song) -> Bool {
        guard song.videoBackendIndex != nil, let id = song.sourceID else { return false }
        return picked.contains(id)
    }

    func queue(_ items: [MediaItem], tapped: Int? = nil) -> (items: [MediaItem], tapped: Int?) {
        let picked = picked
        let plan = SongVideoPairs.queue(titles: items.map(\.title), isVideo: items.map(\.listsAsMusicVideo),
                                        videoPicked: { picked.contains(items[$0].id) }, tapped: tapped)
        return (plan.kept.map { items[$0] }, plan.tapped)
    }

    func toggle(_ song: Song) {
        guard let id = song.sourceID else { return }
        if picked.contains(id) { picked.remove(id) } else { picked.insert(id) }
        FileDefaults.shared.set(Array(picked).sorted(), forKey: Self.key)
    }
}

struct SongVideoSwitchButton: View {
    let song: Song
    @ObservedObject private var choice = SongVideoChoice.shared

    var body: some View {
        if song.videoBackendIndex != nil, !song.pending {
            let on = choice.wantsVideo(song)
            Toggle("Music video", isOn: Binding(get: { on }, set: { _ in choice.toggle(song) }))
                .toggleStyle(TVCapsuleToggle())
                .frame(width: Design.Album.videoSwitchButtonWidth, height: Design.Control.tap)
                .contentShape(Rectangle())
                .accessibilityLabel(on ? "Playing the music video" : "Playing the song")
                .sensoryFeedback(.selection, trigger: on)
        }
    }
}

private struct TVCapsuleToggle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Image(icon: "tv")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.white)
            .frame(width: Design.Album.tvCapsuleWidth, height: Design.Album.tvCapsuleHeight)
            .background(Capsule().fill(configuration.isOn ? ModSettings.accent : Palette.controlBackground))
            .contentShape(Rectangle())
            .onTapGesture { configuration.isOn.toggle() }
            .accessibilityAddTraits(.isButton)
    }
}

import SwiftUI
import UIKit

// Inline controls for the Now Playing / queue 3-dot menus.
//
// Native `Slider` directly in the `Menu` content (iOS 26 adaptive menu
// controls). No custom slider, no steppers, no popover.

/// Speed (0.50–2.00×) slider, inline in a menu submenu.
///
/// One control on purpose: AVPlayer has no independent pitch-shift unit,
/// only `.varispeed` (pitch rides the speed — tape / slowed / nightcore)
/// vs `.spectral` (pitch locked). A second pitch bar would just drive the
/// same rate in semitones and fight this one, so pitch always rides here.
struct SpeedPitchMenuContent: View {
    @ObservedObject private var player = MusicBackend.shared.player

    var body: some View {
        // Native adaptive Slider: the menu host renders track + thumb and
        // keeps the menu open while scrubbing. Pitch rides the speed
        // (varispeed tape/slowed/nightcore).
        Section("Speed") {
            Slider(
                value: Binding(
                    get: { Double(player.playbackRate) },
                    set: { player.setPlaybackRate(Float($0)) }
                ),
                in: 0.5...2.0,
                step: 0.05
            ) {
                Text("Playback Speed")
            } minimumValueLabel: {
                Text("0.5x")
            } maximumValueLabel: {
                Text("2x")
            }
            Text(String(format: "%.2fx", player.playbackRate))
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)
        }
    }
}

/// Speed + pitch as a real slider in an arrow-anchored popover. The menu
/// host renders a Slider's labels but drops its track/thumb, so the
/// continuous control lives here instead — opened from the 3-dot menus'
/// Speed row. Same bindings as the menu version.
struct SpeedPitchPopoverContent: View {
    @ObservedObject private var player = MusicBackend.shared.player

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Capsule()
                .fill(.white.opacity(0.35))
                .frame(width: 36, height: 5)
                .frame(maxWidth: .infinity)
                .padding(.top, 8)
            HStack {
                Text("Speed")
                    .font(.system(size: 13, weight: .semibold))
                Spacer()
                Text(String(format: "%.2fx", player.playbackRate))
                    .font(.system(size: 13, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            Slider(
                value: Binding(
                    get: { Double(player.playbackRate) },
                    set: { player.setPlaybackRate(Float($0)) }
                ),
                in: 0.5...2.0,
                step: 0.05
            ) {
                Text("Playback Speed")
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .preferredColorScheme(.dark)
    }
}

/// Real draggable sliders inside a context menu via the private
/// `UICustomViewMenuElement` (the class Apple uses in Messages/Mail —
/// SwiftUI can only render −/+ steppers in menus, custom views draw blank).
/// Attach `StarSliderMenuHost` as a `.background` on an ANCESTOR of the
/// star (its HStack): the interaction's gestures then see the long-press.
/// NOTE: private API — fine for a personal build, never ship to the store.
/// The star as a real `UIButton`: tap favorites, long-press shows the slider
/// context menu. (A `UIContextMenuInteraction` parked on a background view
/// never sees touches — the SwiftUI Button eats them — so the button itself
/// must own the menu. `showsMenuAsPrimaryAction = false` keeps tap = toggle.)
/// "Disable colorful context menus" (default ON) also governs these
/// UIKit menus: plain = white tint so rows render monochrome like
/// Apple Music; off = inherit the tab tint (red/blue) again.
func amrPlainMenusOn() -> Bool {
    if UserDefaults.standard.object(forKey: "AMRModPlainContextMenus") == nil { return true }
    return UserDefaults.standard.bool(forKey: "AMRModPlainContextMenus")
}

struct StarMenuButton: UIViewRepresentable {
    var filled: Bool
    var enabled: Bool
    var onToggle: () -> Void

    func makeUIView(context: Context) -> UIButton {
        let button = UIButton(type: .system)
        button.frame = CGRect(x: 0, y: 0, width: 32, height: 32)
        button.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        button.layer.cornerRadius = 16
        button.tintColor = amrPlainMenusOn() ? .white : nil
        button.showsMenuAsPrimaryAction = false
        button.addTarget(context.coordinator, action: #selector(Coordinator.tapped), for: .touchUpInside)
        // Built ONCE. The deferred element re-runs its provider at every
        // presentation, so sliders are always fresh — and, critically,
        // nothing rebuilds the menu mid-drag (replacing .menu on every
        // @Published tick is what made the thumb stutter and freeze).
        button.menu = UIMenu(children: [
            UIDeferredMenuElement.uncached { completion in
                completion(SliderMenuBuilder.children())
            },
        ])
        return button
    }
    func updateUIView(_ button: UIButton, context: Context) {
        context.coordinator.onToggle = onToggle
        let config = UIImage.SymbolConfiguration(pointSize: 17.5, weight: .regular)
        button.setImage(UIImage(systemName: filled ? "star.fill" : "star", withConfiguration: config), for: .normal)
        button.isEnabled = enabled
        button.tintColor = amrPlainMenusOn() ? .white : nil
    }
    func makeCoordinator() -> Coordinator { Coordinator(onToggle: onToggle) }
    final class Coordinator: NSObject {
        var onToggle: () -> Void
        init(onToggle: @escaping () -> Void) { self.onToggle = onToggle }
        @objc func tapped() { onToggle() }
    }
}

/// The full-player 3-dot menu as a real `UIButton` whose `UIMenu` hosts the
/// draggable sliders (first row) plus mirrors of the old SwiftUI rows.
/// The deferred element rebuilds content at every presentation from the
/// coordinator's latest snapshot — the menu itself is set once, so drags
/// never stutter. NOTE: private API (`UICustomViewMenuElement`), personal
/// builds only.
struct DotMenuButton: UIViewRepresentable {
    var favorited: Bool
    var enabled: Bool
    var onToggleFavorite: () -> Void
    var onAddToPlaylist: () -> Void
    var onTrackInfo: () -> Void
    /// Now Playing's bare dots (no circle), sized to Apple's ink. The queue header keeps the circle.
    var plain = false
    /// The track, for the Add / Share strip.
    var track: MediaItem? = nil
    /// Go to Album / Go to Artist rows (Now Playing's own, shared with the artist menu).
    var navRows: (() -> [UIMenuElement])? = nil

    func makeUIView(context: Context) -> UIButton {
        let button = UIButton(type: .system)
        button.frame = CGRect(x: 0, y: 0, width: 32, height: 32)
        if !plain { button.backgroundColor = UIColor.white.withAlphaComponent(0.1) }
        button.layer.cornerRadius = 16
        button.tintColor = amrPlainMenusOn() || plain ? .white : nil
        let config = plain
            ? UIImage.SymbolConfiguration(pointSize: 16, weight: .bold)
            : UIImage.SymbolConfiguration(pointSize: 17.9, weight: .regular)
        button.setImage(UIImage(systemName: "ellipsis", withConfiguration: config), for: .normal)
        // Single tap opens the menu (default UIButton behavior needs a
        // long-press when a menu is set).
        button.showsMenuAsPrimaryAction = true
        // Our rows sit at the top whichever way the menu opens (far from the thumb).
        button.preferredMenuElementOrder = .fixed
        button.menu = UIMenu(children: [
            UIDeferredMenuElement.uncached { completion in
                completion(context.coordinator.children())
            },
        ])
        return button
    }
    func updateUIView(_ button: UIButton, context: Context) {
        let c = context.coordinator
        c.track = track
        c.navRows = navRows
        c.favorited = favorited
        c.onToggleFavorite = onToggleFavorite
        c.onAddToPlaylist = onAddToPlaylist
        c.onTrackInfo = onTrackInfo
        button.isEnabled = enabled
        button.tintColor = amrPlainMenusOn() || plain ? .white : nil
    }
    func makeCoordinator() -> Coordinator {
        Coordinator(
            favorited: favorited,
            onToggleFavorite: onToggleFavorite,
            onAddToPlaylist: onAddToPlaylist,
            onTrackInfo: onTrackInfo
        )
    }
    @MainActor
    final class Coordinator: NSObject {
        var favorited: Bool
        var onToggleFavorite: () -> Void
        var onAddToPlaylist: () -> Void
        var onTrackInfo: () -> Void
        var track: MediaItem?
        var navRows: (() -> [UIMenuElement])?
        init(favorited: Bool, onToggleFavorite: @escaping () -> Void, onAddToPlaylist: @escaping () -> Void, onTrackInfo: @escaping () -> Void) {
            self.favorited = favorited
            self.onToggleFavorite = onToggleFavorite
            self.onAddToPlaylist = onAddToPlaylist
            self.onTrackInfo = onTrackInfo
        }
        func children() -> [UIMenuElement] {
            // Ours first (top): extras, low priority for one-handed use.
            var rows: [UIMenuElement] = SliderMenuBuilder.children()
            let info = UIAction(title: "Track Info", image: UIImage(systemName: "info.circle")) { _ in self.onTrackInfo() }
            // A plain row that flips, like Favorite.
            let animated = ModSettings.shared.animatedCovers
                ? UIAction(title: "Turn Off Animated Cover", image: UIImage(systemName: "livephoto.slash")) { _ in
                    ModSettings.shared.animatedCovers = false }
                : UIAction(title: "Turn On Animated Cover", image: UIImage(systemName: "livephoto")) { _ in
                    ModSettings.shared.animatedCovers = true }
            rows.append(UIMenu(options: .displayInline, children: [info, animated]))

            // Apple's menu (screenshot 1.00.50), minus Create Station; View Credits, Share Lyrics and
            // Suggest Less have nothing behind them here yet.
            var strip: [UIMenuElement] = []
            if let track {
                let inLibrary = track.source.isLocalFile
                strip.append(UIAction(title: "Add", image: UIImage(systemName: "plus.circle.fill"),
                                      attributes: inLibrary ? .disabled : []) { _ in
                    DatabaseStore.addToLibrary([track]) })
            }
            strip.append(self.favorited
                ? UIAction(title: "Unfavorite", image: UIImage(systemName: "star.slash.fill")) { _ in self.onToggleFavorite() }
                : UIAction(title: "Favorite", image: UIImage(systemName: "star.fill")) { _ in self.onToggleFavorite() })
            if let track {
                strip.append(UIAction(title: "Share", image: UIImage(systemName: "square.and.arrow.up.fill")) { _ in
                    ShareKit.present(ShareKit.items(for: track)) })
            }
            let palette = UIMenu(options: .displayInline, children: strip)
            palette.preferredElementSize = .medium
            rows.append(palette)
            rows.append(UIMenu(options: .displayInline, children: [
                UIAction(title: "Add to Playlist", image: UIImage(systemName: "text.badge.plus")) { _ in self.onAddToPlaylist() },
            ]))
            if let nav = navRows?(), !nav.isEmpty {
                rows.append(UIMenu(options: .displayInline, children: nav))
            }
            return rows
        }
    }
}

/// An invisible button that opens a UIKit menu on tap, laid over SwiftUI content (the Now Playing
/// artist line) so the content keeps its own look. Rows are built fresh at each presentation.
struct TapMenuButton: UIViewRepresentable {
    var children: () -> [UIMenuElement]
    /// Text the button draws itself, so the menu has content to lift on open like the 3-dot does
    /// (an empty button gave the system nothing to animate). Additive white, as Now Playing's text.
    var text: String? = nil
    var fontSize: CGFloat = 17
    var whiteAlpha: CGFloat = 1

    func makeUIView(context: Context) -> UIButton {
        let button = UIButton(type: .custom)
        let label = UILabel()
        label.tag = 1
        label.layer.compositingFilter = "plusL"
        button.addSubview(label)
        button.showsMenuAsPrimaryAction = true
        button.tintColor = amrPlainMenusOn() ? .white : nil
        button.menu = UIMenu(children: [
            UIDeferredMenuElement.uncached { completion in completion(context.coordinator.children()) },
        ])
        return button
    }
    func updateUIView(_ button: UIButton, context: Context) {
        context.coordinator.children = children
        guard let label = button.viewWithTag(1) as? UILabel else { return }
        label.text = text
        label.font = .systemFont(ofSize: fontSize, weight: .regular)
        label.textColor = UIColor.white.withAlphaComponent(whiteAlpha)
        label.sizeToFit()
        label.frame.origin = .zero
    }
    func makeCoordinator() -> Coordinator { Coordinator(children: children) }
    final class Coordinator {
        var children: () -> [UIMenuElement]
        init(children: @escaping () -> [UIMenuElement]) { self.children = children }
    }
}

/// One shared 3-dot menu for a track, used by the Now Playing header *and*
/// the queue header. It is a thin wrapper over `DotMenuButton`, so the menu
/// contents are never duplicated: the same UIKit menu (Favorite star, Add to
/// Playlist, Track Info) opens in both places, with Speed and Sleep Timer
/// arriving through `SliderMenuBuilder`/`MenuSlidersView`.
/// Track Info presents the same item-based popover Now Playing uses.
struct PlayerDotMenuButton: View {
    /// Track the menu acts on. Nil disables the button.
    let track: MediaItem?
    /// Whether the track is favorited. Passed in by the host, which already
    /// observes the favorites store — the shared menu keeps no state of its own.
    var favorited: Bool = false
    var onToggleFavorite: (() -> Void)?
    var onAddToPlaylist: ((MediaItem) -> Void)?
    var navRows: (() -> [UIMenuElement])? = nil

    @State private var infoTrackItem: MediaItem?

    var body: some View {
        DotMenuButton(
            favorited: favorited,
            enabled: track != nil,
            onToggleFavorite: { onToggleFavorite?() },
            onAddToPlaylist: {
                if let track { onAddToPlaylist?(track) }
            },
            onTrackInfo: {
                if let track { infoTrackItem = track }
            },
            // The same menu as Now Playing's own ⋯ (owner: it looked wrong with the
            // queue/lyrics open): without the track the Add/Favorite/Share strip
            // shrank to a lone Favorite, and Go to Album/Artist were missing.
            track: track,
            navRows: navRows
        )
        .frame(width: 32, height: 32)
        // Same item-based popover as Now Playing: a genuine SwiftUI popover
        // at the view's ideal size, never openable empty.
        .popover(item: $infoTrackItem) { track in
            TrackInfoPopoverView(track: track)
                .presentationCompactAdaptation(.popover)
        }
    }
}

enum SliderMenuBuilder {
    /// Fresh children for every presentation (called by the deferred
    /// element when the menu opens — never during a drag).
    @MainActor static func children() -> [UIMenuElement] {
        let player = MusicBackend.shared.player
        guard let element = customElement({ MenuSlidersView() }) else {
            return [UIMenu(title: "Sliders unavailable on this iOS", children: [])]
        }
        // No lock/reset rows: the rate stays where the user leaves it.
        // Pitch rides the speed (varispeed — tape/slowed/nightcore).
        let rows: [UIMenuElement] = [
            UIMenu(options: .displayInline, children: [element]),
        ]
        return rows
    }

    /// A menu row drawing `make()`'s view, via the private `UICustomViewMenuElement`. Nil when
    /// this iOS lacks the class.
    @MainActor static func customElement(_ make: @escaping @MainActor () -> UIView) -> UIMenuElement? {
        guard let cls = NSClassFromString("UICustomViewMenuElement") as? NSObject.Type else { return nil }
        let block: @convention(block) (UIMenuElement) -> UIView = { _ in MainActor.assumeIsolated { make() } }
        return cls.perform(NSSelectorFromString("elementWithViewProvider:"), with: block)
            .takeUnretainedValue() as? UIMenuElement
    }
}

/// Two real `UISlider`s — Speed (0.5–2.0x, 0.25 steps; pitch rides it,
/// varispeed tape behaviour) and Sleep (5–240 min, 5 min steps; full-left
/// turns the timer off) — with live value labels. Fixed width: the menu
/// host sizes the row from these constraints.
@MainActor
final class MenuSlidersView: UIView {
    private let player = MusicBackend.shared.player
    private let speedValue = UILabel()

    private let sleepValue = UILabel()
    private let speedSlider = UISlider()

    private let sleepSlider = UISlider()

    override init(frame: CGRect) {
        super.init(frame: frame)
        speedSlider.minimumValue = 0.5
        speedSlider.maximumValue = 2.0
        speedSlider.value = player.playbackRate
        speedSlider.addTarget(self, action: #selector(speedChanged(_:)), for: .valueChanged)
        speedSlider.addTarget(self, action: #selector(speedCommit(_:)), for: [.touchUpInside, .touchUpOutside, .touchCancel])

        sleepSlider.minimumValue = 0
        sleepSlider.maximumValue = 240
        sleepSlider.value = Self.sleepMinutes(player: player)
        sleepSlider.addTarget(self, action: #selector(sleepChanged(_:)), for: .valueChanged)

        for label in [speedValue, sleepValue] {
            label.font = .monospacedDigitSystemFont(ofSize: 13, weight: .semibold)
            label.textColor = .secondaryLabel
        }
        // The sliders' blue track was the visible "red/blue" in this menu:
        // plain (default ON) paints them monochrome white like Apple Music.
        if amrPlainMenusOn() {
            speedSlider.minimumTrackTintColor = .white
            sleepSlider.minimumTrackTintColor = .white
        }
        refreshLabels()

        let stack = UIStackView(arrangedSubviews: [
            Self.row(title: "Speed", value: speedValue, slider: speedSlider),
            Self.row(title: "Sleep", value: sleepValue, slider: sleepSlider),
        ])
        stack.axis = .vertical
        // Gaps below each slider match the menu's 16pt left inset (screenshot 12.07.31: they
        // measured 18.3pt between rows and 26.7pt at the bottom).
        stack.spacing = 7.67
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -1.33),
            widthAnchor.constraint(equalToConstant: 280),
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private static func row(title: String, value: UILabel, slider: UISlider) -> UIView {
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        let header = UIStackView(arrangedSubviews: [titleLabel, UIView(), value])
        let column = UIStackView(arrangedSubviews: [header, slider])
        column.axis = .vertical
        column.spacing = 2
        return column
    }

    private static func sleepMinutes(player: PlaybackCoordinator) -> Float {
        // Off parks the thumb at full-left, so dragging right starts a
        // timer and dragging back to the stop turns it off again.
        guard case .untilDate = player.sleepTimerMode,
              let remaining = player.sleepTimerRemainingSeconds else { return 0 }
        return Float(min(max((remaining / 60.0 / 15).rounded() * 15, 0), 240))
    }

    /// Readouts show live truth at open. While dragging, each slider owns
    /// ONLY its own thumb and label.
    private func refreshLabels() {
        speedValue.text = String(format: "%.2fx", player.playbackRate)
        switch player.sleepTimerMode {
        case .off: sleepValue.text = "off"
        case .endOfCurrentTrack: sleepValue.text = "end of song"
        case .untilDate:
            guard let remaining = player.sleepTimerRemainingSeconds else { sleepValue.text = "on"; return }
            let mins = Int((remaining / 60).rounded())
            sleepValue.text = mins >= 60 ? String(format: "%dh %02dm", mins / 60, mins % 60) : "\(mins)m"
        }
    }

    /// Magnetic detents: the thumb travels freely but falls gently into a
    /// step when close — snap with minimal force instead of rigid notches.
    private static func magnet(_ raw: Float, step: Float, pull: Float) -> Float {
        let detent = (raw / step).rounded() * step
        return abs(raw - detent) < pull ? detent : raw
    }

    @objc private func speedChanged(_ sender: UISlider) {
        // Hard steps, exactly like sleep: the thumb and readout can only
        // ever sit on a 0.25 detent — no in-between values, ever.
        let v = (sender.value / 0.25).rounded() * 0.25
        sender.value = v
        player.setPlaybackRate(v)
        speedValue.text = String(format: "%.2fx", v)
    }

    @objc private func speedCommit(_ sender: UISlider) {
        let snapped = (sender.value / 0.25).rounded() * 0.25
        sender.value = snapped
        player.setPlaybackRate(snapped)
        speedValue.text = String(format: "%.2fx", snapped)
    }

    @objc private func sleepChanged(_ sender: UISlider) {
        let mins = Int((sender.value / 15).rounded() * 15)
        if mins <= 0 {
            sender.value = 0
            player.setSleepTimer(minutes: nil)
        } else {
            sender.value = Float(mins)
            player.setSleepTimer(minutes: mins)
        }
        refreshLabels()
    }
}

/// Sleep timer slider in an arrow-anchored popover (same reason as speed:
/// the menu host drops the slider track). Opened from the 3-dot menus'
/// Sleep Timer row.
struct SleepTimerPopoverContent: View {
    @ObservedObject private var player = MusicBackend.shared.player

    private var sliderMinutes: Double {
        guard case .untilDate = player.sleepTimerMode,
              let remaining = player.sleepTimerRemainingSeconds else {
            return 30
        }
        return min(max(remaining / 60.0, 5), 240)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Capsule()
                .fill(.white.opacity(0.35))
                .frame(width: 36, height: 5)
                .frame(maxWidth: .infinity)
                .padding(.top, 8)
            HStack {
                Text("Sleep in")
                    .font(.system(size: 13, weight: .semibold))
                Spacer()
                Text(sleepLabel)
                    .font(.system(size: 13, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            Slider(
                value: Binding(
                    get: { sliderMinutes },
                    set: { player.setSleepTimer(minutes: Int($0)) }
                ),
                in: 5...240,
                step: 5
            )
            Button("End of Current Song") {
                player.setSleepTimerEndOfTrack()
            }
            .font(.system(size: 14, weight: .medium))
            if player.sleepTimerMode != .off {
                Button("Turn Off Timer", role: .destructive) {
                    player.setSleepTimer(minutes: nil)
                }
                .font(.system(size: 14, weight: .medium))
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .preferredColorScheme(.dark)
    }

    private var sleepLabel: String {
        switch player.sleepTimerMode {
        case .off:
            return "off"
        case .endOfCurrentTrack:
            return "end of song"
        case .untilDate:
            guard let remaining = player.sleepTimerRemainingSeconds else { return "on" }
            let mins = Int((remaining / 60).rounded())
            if mins >= 60 {
                return String(format: "%dh %02dm", mins / 60, mins % 60)
            }
            return "\(mins)m"
        }
    }
}

/// Sleep timer as a slider (5–240 min), mirroring the speed/pitch rows.
/// Still offers End of Current Song + Off — a slider can't say those.
struct SleepTimerMenuContent: View {
    @ObservedObject private var player = MusicBackend.shared.player

    private var sliderMinutes: Double {
        guard case .untilDate = player.sleepTimerMode,
              let remaining = player.sleepTimerRemainingSeconds else {
            return 30
        }
        return min(max(remaining / 60.0, 5), 240)
    }

    var body: some View {
        // Native adaptive Slider + the discrete choices a slider can't say.
        Section("Minutes") {
            Slider(
                value: Binding(
                    get: { sliderMinutes },
                    set: { player.setSleepTimer(minutes: Int($0)) }
                ),
                in: 5...240,
                step: 5
            ) {
                Text("Sleep in")
            } minimumValueLabel: {
                Text("5m")
            } maximumValueLabel: {
                Text("4h")
            }
            Text(sleepLabel)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)
        }
        Button {
            player.setSleepTimerEndOfTrack()
        } label: {
            HStack {
                Text("End of Current Song")
                Spacer()
                if player.sleepTimerMode == .endOfCurrentTrack {
                    Image(systemName: "checkmark")
                }
            }
        }
        if player.sleepTimerMode != .off {
            Button("Turn Off Timer", role: .destructive) {
                player.setSleepTimer(minutes: nil)
            }
        }
    }

    private var sleepLabel: String {
        switch player.sleepTimerMode {
        case .off:
            return "off"
        case .endOfCurrentTrack:
            return "end of song"
        case .untilDate:
            guard let remaining = player.sleepTimerRemainingSeconds else { return "on" }
            let mins = Int((remaining / 60).rounded())
            if mins >= 60 {
                return String(format: "%dh %02dm", mins / 60, mins % 60)
            }
            return "\(mins)m"
        }
    }
}

import SwiftUI
import UIKit

// Inline controls for the Now Playing / queue 3-dot menus.
//
// Native `Slider` directly in the `Menu` content (iOS 26 adaptive menu
// controls). No custom slider, no steppers, no popover.

/// Speed (0.50–2.00×) + pitch controls, inline in a menu submenu.
///
/// Honest mapping onto what AVPlayer can actually do: there is no
/// independent pitch-shift unit, only `.varispeed` (pitch rides the speed —
/// tape / slowed / nightcore) vs `.spectral` (pitch locked). So the Speed
/// slider drives the rate, and the Pitch slider expresses the same rate in
/// semitones (`rate = 2^(st/12)`) while forcing `.varispeed` on — dragging
/// it IS the chipmunk/slowed effect. The toggle locks pitch instead.
struct SpeedPitchMenuContent: View {
    @ObservedObject private var player = MusicBackend.shared.player

    var body: some View {
        // Native adaptive Slider: the menu host renders track + thumb and
        // keeps the menu open while scrubbing. Pitch rides the speed
        // (varispeed tape/slowed/nightcore) unless locked.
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
        Section("Pitch") {
            Button {
                player.setPitchFollowsSpeed(!player.pitchFollowsSpeed)
            } label: {
                HStack {
                    Text("Lock pitch")
                    Spacer()
                    if !player.pitchFollowsSpeed {
                        Image(systemName: "checkmark")
                    }
                }
            }
        }
        if abs(player.playbackRate - 1.0) > 0.01 || !player.pitchFollowsSpeed {
            Button("Reset speed & pitch") {
                player.setPitchFollowsSpeed(true)
                player.setPlaybackRate(1.0)
            }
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
            Button {
                player.setPitchFollowsSpeed(!player.pitchFollowsSpeed)
            } label: {
                HStack {
                    Text("Lock pitch")
                    Spacer()
                    if !player.pitchFollowsSpeed {
                        Image(systemName: "checkmark")
                    }
                }
            }
            .font(.system(size: 14, weight: .medium))
            if abs(player.playbackRate - 1.0) > 0.01 || !player.pitchFollowsSpeed {
                Button("Reset speed & pitch") {
                    player.setPitchFollowsSpeed(true)
                    player.setPlaybackRate(1.0)
                }
                .font(.system(size: 14, weight: .medium))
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
struct StarMenuButton: UIViewRepresentable {
    var filled: Bool
    var enabled: Bool
    var onToggle: () -> Void

    func makeUIView(context: Context) -> UIButton {
        let button = UIButton(type: .system)
        button.frame = CGRect(x: 0, y: 0, width: 32, height: 32)
        button.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        button.layer.cornerRadius = 16
        button.tintColor = .white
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
    var canEditTags: Bool
    var onToggleFavorite: () -> Void
    var onAddToPlaylist: () -> Void
    var onTrackInfo: () -> Void
    var onEditTags: () -> Void

    func makeUIView(context: Context) -> UIButton {
        let button = UIButton(type: .system)
        button.frame = CGRect(x: 0, y: 0, width: 32, height: 32)
        button.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        button.layer.cornerRadius = 16
        button.tintColor = .white
        let config = UIImage.SymbolConfiguration(pointSize: 17.9, weight: .regular)
        button.setImage(UIImage(systemName: "ellipsis", withConfiguration: config), for: .normal)
        // Single tap opens the menu (default UIButton behavior needs a
        // long-press when a menu is set).
        button.showsMenuAsPrimaryAction = true
        button.menu = UIMenu(children: [
            UIDeferredMenuElement.uncached { completion in
                completion(context.coordinator.children())
            },
        ])
        return button
    }
    func updateUIView(_ button: UIButton, context: Context) {
        let c = context.coordinator
        c.favorited = favorited
        c.canEditTags = canEditTags
        c.onToggleFavorite = onToggleFavorite
        c.onAddToPlaylist = onAddToPlaylist
        c.onTrackInfo = onTrackInfo
        c.onEditTags = onEditTags
        button.isEnabled = enabled
    }
    func makeCoordinator() -> Coordinator {
        Coordinator(
            favorited: favorited,
            canEditTags: canEditTags,
            onToggleFavorite: onToggleFavorite,
            onAddToPlaylist: onAddToPlaylist,
            onTrackInfo: onTrackInfo,
            onEditTags: onEditTags
        )
    }
    @MainActor
    final class Coordinator: NSObject {
        var favorited: Bool
        var canEditTags: Bool
        var onToggleFavorite: () -> Void
        var onAddToPlaylist: () -> Void
        var onTrackInfo: () -> Void
        var onEditTags: () -> Void
        init(favorited: Bool, canEditTags: Bool, onToggleFavorite: @escaping () -> Void, onAddToPlaylist: @escaping () -> Void, onTrackInfo: @escaping () -> Void, onEditTags: @escaping () -> Void) {
            self.favorited = favorited
            self.canEditTags = canEditTags
            self.onToggleFavorite = onToggleFavorite
            self.onAddToPlaylist = onAddToPlaylist
            self.onTrackInfo = onTrackInfo
            self.onEditTags = onEditTags
        }
        func children() -> [UIMenuElement] {
            let fav = favorited
                ? UIAction(title: "Unfavorite", image: UIImage(systemName: "star.slash"), attributes: .destructive) { _ in self.onToggleFavorite() }
                : UIAction(title: "Favorite", image: UIImage(systemName: "star")) { _ in self.onToggleFavorite() }
            let add = UIAction(title: "Add to Playlist…", image: UIImage(systemName: "text.badge.plus")) { _ in self.onAddToPlaylist() }
            let info = UIAction(title: "Track Info", image: UIImage(systemName: "info.circle")) { _ in self.onTrackInfo() }
            var rows: [UIMenuElement] = SliderMenuBuilder.children()
            rows.append(UIMenu(options: .displayInline, children: [fav, add, info]))
            if canEditTags {
                let tags = UIAction(title: "Edit Tags…", image: UIImage(systemName: "tag")) { _ in self.onEditTags() }
                rows.append(UIMenu(options: .displayInline, children: [tags]))
            }
            return rows
        }
    }
}

/// One shared 3-dot menu for a track, used by the Now Playing header *and*
/// the queue header. It is a thin wrapper over `DotMenuButton`, so the menu
/// contents are never duplicated: the same UIKit menu (Favorite star, Add to
/// Playlist, Track Info, Edit Tags) opens in both places, with Speed & Pitch
/// and Sleep Timer arriving through `SliderMenuBuilder`/`MenuSlidersView`.
/// Track Info presents the same item-based popover Now Playing uses.
struct PlayerDotMenuButton: View {
    /// Track the menu acts on. Nil disables the button.
    let track: MediaItem?
    /// Whether the track is favorited. Passed in by the host, which already
    /// observes the favorites store — the shared menu keeps no state of its own.
    var favorited: Bool = false
    var onToggleFavorite: (() -> Void)?
    var onAddToPlaylist: ((MediaItem) -> Void)?
    var onEditTags: (() -> Void)?

    @State private var infoTrackItem: MediaItem?

    private var isLocal: Bool {
        track?.source.isLocalFile ?? false
    }

    var body: some View {
        DotMenuButton(
            favorited: favorited,
            enabled: track != nil,
            canEditTags: isLocal,
            onToggleFavorite: { onToggleFavorite?() },
            onAddToPlaylist: {
                if let track { onAddToPlaylist?(track) }
            },
            onTrackInfo: {
                if let track { infoTrackItem = track }
            },
            onEditTags: { onEditTags?() }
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
        guard let cls = NSClassFromString("UICustomViewMenuElement") as? NSObject.Type else {
            return [UIMenu(title: "Sliders unavailable on this iOS", children: [])]
        }
        let block: @convention(block) (UIMenuElement) -> UIView = { _ in MenuSlidersView() }
        let element = cls.perform(NSSelectorFromString("elementWithViewProvider:"), with: block)
            .takeUnretainedValue() as! UIMenuElement
        // No lock/reset rows: speed/pitch persist until the user moves a
        // slider. The pitch slider always implies varispeed (pitch rides
        // the speed — tape/slowed/nightcore).
        let rows: [UIMenuElement] = [
            UIMenu(options: .displayInline, children: [element]),
        ]
        return rows
    }
}

/// Three real `UISlider`s — Speed (0.5–2.0x, 0.25 steps), Pitch (±12
/// semitones, 1 st steps, always varispeed), Sleep (5–240 min, 5 min steps;
/// full-left turns the timer off) — with live value labels. Fixed width:
/// the menu host sizes the row from these constraints.
@MainActor
final class MenuSlidersView: UIView {
    private let player = MusicBackend.shared.player
    private let speedValue = UILabel()
    private let pitchValue = UILabel()
    private let sleepValue = UILabel()
    private let speedSlider = UISlider()
    private let pitchSlider = UISlider()
    private let sleepSlider = UISlider()

    override init(frame: CGRect) {
        super.init(frame: frame)
        speedSlider.minimumValue = 0.5
        speedSlider.maximumValue = 2.0
        speedSlider.value = player.playbackRate
        speedSlider.addTarget(self, action: #selector(speedChanged(_:)), for: .valueChanged)
        speedSlider.addTarget(self, action: #selector(speedCommit(_:)), for: [.touchUpInside, .touchUpOutside, .touchCancel])

        pitchSlider.minimumValue = -6
        pitchSlider.maximumValue = 6
        pitchSlider.value = Self.currentSemitones(player: player)
        pitchSlider.addTarget(self, action: #selector(pitchChanged(_:)), for: .valueChanged)
        pitchSlider.addTarget(self, action: #selector(pitchCommit(_:)), for: [.touchUpInside, .touchUpOutside, .touchCancel])

        sleepSlider.minimumValue = 0
        sleepSlider.maximumValue = 240
        sleepSlider.value = Self.sleepMinutes(player: player)
        sleepSlider.addTarget(self, action: #selector(sleepChanged(_:)), for: .valueChanged)

        for label in [speedValue, pitchValue, sleepValue] {
            label.font = .monospacedDigitSystemFont(ofSize: 13, weight: .semibold)
            label.textColor = .secondaryLabel
        }
        refreshLabels()

        let stack = UIStackView(arrangedSubviews: [
            Self.row(title: "Speed", value: speedValue, slider: speedSlider),
            Self.row(title: "Pitch", value: pitchValue, slider: pitchSlider),
            Self.row(title: "Sleep", value: sleepValue, slider: sleepSlider),
        ])
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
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

    private static func currentSemitones(player: PlaybackCoordinator) -> Float {
        let st = 12 * log2(max(Double(player.playbackRate), 0.01))
        return Float(min(max(st.rounded(), -6), 6))
    }

    private static func sleepMinutes(player: PlaybackCoordinator) -> Float {
        // Off parks the thumb at full-left, so dragging right starts a
        // timer and dragging back to the stop turns it off again.
        guard case .untilDate = player.sleepTimerMode,
              let remaining = player.sleepTimerRemainingSeconds else { return 0 }
        return Float(min(max((remaining / 60.0 / 15).rounded() * 15, 0), 240))
    }

    /// Readouts show live truth at open. While dragging, each slider owns
    /// ONLY its own thumb and label — speed and pitch never move together.
    private func refreshLabels() {
        speedValue.text = String(format: "%.2fx", player.playbackRate)
        let st = Int(Self.currentSemitones(player: player))
        pitchValue.text = Self.semitoneText(st)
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

    private static func semitoneText(_ st: Int) -> String {
        String(format: "%+.0f st", Double(st)).replacingOccurrences(of: "+0", with: "±0")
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

    @objc private func pitchChanged(_ sender: UISlider) {
        let st = Int(sender.value.rounded())
        sender.value = Float(st)
        applyPitchSemitones(Double(st))
        pitchValue.text = Self.semitoneText(st)
    }

    @objc private func pitchCommit(_ sender: UISlider) {
        let st = Int(sender.value.rounded())
        sender.value = Float(st)
        applyPitchSemitones(Double(st))
        pitchValue.text = Self.semitoneText(st)
    }

    private func applyPitchSemitones(_ st: Double) {
        // Pitch riding the speed only exists in varispeed — flip it on so
        // the slider always does what it says. Nothing auto-resets: the
        // rate stays where the user leaves it.
        if !player.pitchFollowsSpeed {
            player.setPitchFollowsSpeed(true)
        }
        player.setPlaybackRate(Float(pow(2.0, st / 12.0)))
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

import SwiftUI

/// First-launch welcome: three swipeable pages on a slow-moving mesh backdrop,
/// with Liquid Glass controls. Shown until `onboarding.completed` is set;
/// `AMR_ONBOARDING=1` (Debug) shows it on every launch.
struct OnboardingView: View {
    static let completedKey = "onboarding.completed"

    static var shouldShow: Bool {
        #if DEBUG
        if ProcessInfo.processInfo.environment["AMR_ONBOARDING"] != nil { return true }
        #endif
        return !UserDefaults.standard.bool(forKey: completedKey)
    }

    var onFinish: () -> Void

    @State private var page = 0
    /// The fly-through plays first with no chrome; a tap skips it.
    @State private var introDone = false
    @State private var introStart = Date()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let lastPage = 2

    var body: some View {
        ZStack {
            OnboardingBackdrop(animated: !reduceMotion)
                .ignoresSafeArea()

            // Page one opens on the 3D room; the other pages keep the mesh.
            BackroomRoom(animated: !reduceMotion && page == 0, start: introStart)
                .overlay {
                    LinearGradient(colors: [.clear, .black.opacity(0.85)],
                                   startPoint: .center, endPoint: .bottom)
                }
                .ignoresSafeArea()
                .opacity(page == 0 ? 1 : 0)

            TabView(selection: $page) {
                HeroPage(visible: page == 0 && introDone).tag(0)
                ListeningPage(visible: page == 1).tag(1)
                CreatePage(visible: page == 2).tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            if !introDone {
                // Takes the touches during the fly-through: no swiping ahead, a tap skips.
                Color.clear
                    .contentShape(Rectangle())
                    .ignoresSafeArea()
                    .onTapGesture { endIntro(skipped: true) }
                    .accessibilityElement()
                    .accessibilityLabel("Skip intro")
                    .accessibilityAddTraits(.isButton)
            }

            VStack {
                HStack {
                    Spacer()
                    if page < lastPage {
                        Button("Skip", action: finish)
                            .buttonStyle(.glass)
                            .transition(.opacity)
                    }
                }
                .padding(.horizontal, 20)
                Spacer()
                controls
            }
            .padding(.bottom, 8)
            .opacity(introDone ? 1 : 0)
            .allowsHitTesting(introDone)
        }
        .preferredColorScheme(.dark)
        .animation(.smooth, value: page)
        .animation(.easeInOut(duration: 0.8), value: introDone)
        .task {
            if reduceMotion { introDone = true; return }
            try? await Task.sleep(for: .seconds(BackroomRoom.introDuration))
            endIntro(skipped: false)
        }
    }

    private func endIntro(skipped: Bool) {
        guard !introDone else { return }
        if skipped { introStart = Date().addingTimeInterval(-BackroomRoom.introDuration) }
        introDone = true
    }

    private var controls: some View {
        VStack(spacing: 22) {
            HStack(spacing: 8) {
                ForEach(0...lastPage, id: \.self) { index in
                    Capsule()
                        .fill(.white.opacity(index == page ? 0.95 : 0.3))
                        .frame(width: index == page ? 22 : 8, height: 8)
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Page \(page + 1) of \(lastPage + 1)")

            Button {
                if page < lastPage { page += 1 } else { finish() }
            } label: {
                Text(page < lastPage ? "Continue" : "Start Listening")
                    .font(.headline)
                    .contentTransition(.interpolate)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.glassProminent)
            .tint(OnboardingPalette.amber)
            .padding(.horizontal, 32)
        }
    }

    private func finish() {
        UserDefaults.standard.set(true, forKey: Self.completedKey)
        onFinish()
    }
}

// MARK: - Palette and backdrop

private enum OnboardingPalette {
    static let ink = Color(red: 0.03, green: 0.02, blue: 0.04)
    static let oxblood = Color(red: 0.36, green: 0.04, blue: 0.08)
    static let amber = Color(red: 0.96, green: 0.52, blue: 0.16)
    static let violet = Color(red: 0.16, green: 0.06, blue: 0.32)
    static let ember = Color(red: 0.62, green: 0.16, blue: 0.10)
}

/// A dim, warm room: a 3x3 mesh whose inner points drift slowly.
private struct OnboardingBackdrop: View {
    var animated: Bool

    var body: some View {
        TimelineView(.animation(paused: !animated)) { context in
            let t = animated ? context.date.timeIntervalSinceReferenceDate : 0
            MeshGradient(
                width: 3, height: 3,
                points: [
                    [0, 0], [0.5, 0], [1, 0],
                    [0, 0.5],
                    [Float(0.5 + 0.18 * sin(t * 0.21)), Float(0.45 + 0.14 * cos(t * 0.17))],
                    [1, Float(0.5 + 0.1 * sin(t * 0.13))],
                    [0, 1], [Float(0.5 + 0.2 * cos(t * 0.11)), 1], [1, 1],
                ],
                colors: [
                    OnboardingPalette.ink, OnboardingPalette.violet, OnboardingPalette.ink,
                    OnboardingPalette.oxblood, OnboardingPalette.ember, OnboardingPalette.violet,
                    OnboardingPalette.ink, OnboardingPalette.oxblood, OnboardingPalette.ink,
                ]
            )
        }
        .overlay(Color.black.opacity(0.25))
    }
}

// MARK: - Pages

private struct HeroPage: View {
    var visible: Bool
    @State private var shown = false

    var body: some View {
        VStack(spacing: 10) {
            Spacer()
            Text("Backroom")
                .font(.system(size: 52, weight: .bold))
                .tracking(-1)
            Text("Your music, every version.")
                .font(.title3)
                .foregroundStyle(.secondary)
            Spacer().frame(height: 170)
        }
        .multilineTextAlignment(.center)
        .offset(y: shown ? 0 : 14)
        .opacity(shown ? 1 : 0)
        .padding(.horizontal, 32)
        .onAppear { if visible { reveal() } }
        .onChange(of: visible) { _, now in if now { reveal() } }
    }

    private func reveal() {
        withAnimation(.spring(duration: 1.0, bounce: 0.2)) { shown = true }
    }
}

private struct ListeningPage: View {
    var visible: Bool

    private let rows: [(String, String, String)] = [
        ("waveform", "Hear exactly what you have",
         "Lossless and Hi-Res Lossless labels come from the file itself, never a guess."),
        ("quote.bubble", "Lyrics that keep time",
         "Synced lyrics in Now Playing, and right on the Lock Screen."),
        ("folder", "Your library, your files",
         "Bring your own music from Files. It stays on your iPhone."),
        ("puzzlepiece.extension", "Make it yours with repos",
         "Add the sources and features you choose. Nothing you didn't ask for."),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 30) {
            Spacer()
            Text("Made for\nlistening.")
                .font(.system(size: 40, weight: .bold))
                .tracking(-0.6)
            GlassEffectContainer(spacing: 18) {
                VStack(alignment: .leading, spacing: 24) {
                    ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                        FeatureRow(symbol: row.0, title: row.1, detail: row.2,
                                   visible: visible, delay: Double(index) * 0.08)
                    }
                }
            }
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 32)
    }
}

private struct FeatureRow: View {
    var symbol: String
    var title: String
    var detail: String
    var visible: Bool
    var delay: Double
    @State private var shown = false

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(OnboardingPalette.amber)
                .frame(width: 48, height: 48)
                .glassEffect(.regular, in: .circle)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.headline)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
        .opacity(shown ? 1 : 0)
        .offset(y: shown ? 0 : 18)
        .onAppear { if visible { reveal() } }
        .onChange(of: visible) { _, now in if now { reveal() } }
    }

    private func reveal() {
        withAnimation(.spring(duration: 0.7, bounce: 0.2).delay(delay)) { shown = true }
    }
}

private struct CreatePage: View {
    var visible: Bool
    @State private var shown = false

    var body: some View {
        VStack(alignment: .leading, spacing: 30) {
            Spacer()
            DropCard()
                .rotation3DEffect(.degrees(shown ? 0 : 14), axis: (x: 1, y: 0, z: 0))
                .scaleEffect(shown ? 1 : 0.92)
                .opacity(shown ? 1 : 0)
            VStack(alignment: .leading, spacing: 12) {
                Text("Share it on\nyour terms.")
                    .font(.system(size: 40, weight: .bold))
                    .tracking(-0.6)
                Text("Upload your own tracks to Create, keep every version, and send a private link to just the people you choose.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .opacity(shown ? 1 : 0)
            .offset(y: shown ? 0 : 14)
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 32)
        .onAppear { if visible { reveal() } }
        .onChange(of: visible) { _, now in if now { reveal() } }
    }

    private func reveal() {
        withAnimation(.spring(duration: 0.9, bounce: 0.22)) { shown = true }
    }
}

/// A mock Create drop: title, version chips, a waveform and a share pill.
private struct DropCard: View {
    // Fixed heights so the waveform looks the same every time.
    private let bars: [CGFloat] = [0.35, 0.6, 0.45, 0.8, 0.55, 0.95, 0.7, 0.4, 0.65, 0.85,
                                   0.5, 0.3, 0.6, 0.9, 0.75, 0.45, 0.55, 0.35, 0.7, 0.5,
                                   0.85, 0.6, 0.4, 0.3, 0.5, 0.65, 0.45, 0.35]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Late Night").font(.title3.weight(.semibold))
                    Label("Private", systemImage: "lock.fill")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                GlassEffectContainer(spacing: 6) {
                    HStack(spacing: 6) {
                        ForEach(["v1", "v2", "v3"], id: \.self) { version in
                            Text(version)
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .glassEffect(version == "v3"
                                             ? .regular.tint(OnboardingPalette.amber.opacity(0.6))
                                             : .regular,
                                             in: .capsule)
                        }
                    }
                }
            }
            HStack(alignment: .center, spacing: 3) {
                ForEach(Array(bars.enumerated()), id: \.offset) { index, height in
                    Capsule()
                        .fill(index < 11 ? OnboardingPalette.amber : .white.opacity(0.35))
                        .frame(height: 44 * height)
                }
            }
            .frame(height: 44)
            HStack {
                Label("Share Link", systemImage: "link")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .glassEffect(.regular.interactive(), in: .capsule)
                Spacer()
                Text("1:12 / 3:04")
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(22)
        .glassEffect(.regular, in: .rect(cornerRadius: 30, style: .continuous))
        .accessibilityHidden(true)
    }
}

#Preview {
    OnboardingView {}
}

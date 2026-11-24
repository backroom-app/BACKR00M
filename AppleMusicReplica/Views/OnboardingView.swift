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
        return !FileDefaults.shared.bool(forKey: completedKey)
    }

    var onFinish: () -> Void

    @State private var page = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let lastPage = 2

    var body: some View {
        ZStack {
            OnboardingBackdrop(animated: !reduceMotion)
                .ignoresSafeArea()

            TabView(selection: $page) {
                HeroPage(visible: page == 0, animated: !reduceMotion).tag(0)
                ListeningPage(visible: page == 1).tag(1)
                CreatePage(visible: page == 2).tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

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
        }
        .preferredColorScheme(.dark)
        .animation(.smooth, value: page)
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
        FileDefaults.shared.set(true, forKey: Self.completedKey)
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
    var animated: Bool
    @State private var shown = false

    var body: some View {
        VStack(spacing: 36) {
            Spacer()
            GlassRecord(spinning: animated)
                .frame(width: 250, height: 250)
                .scaleEffect(shown ? 1 : 0.86)
                .opacity(shown ? 1 : 0)
            VStack(spacing: 10) {
                Text("Backroom")
                    .font(.system(size: 52, weight: .bold, design: .default))
                    .tracking(-1)
                Text("Your music, every version.")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.center)
            .offset(y: shown ? 0 : 14)
            .opacity(shown ? 1 : 0)
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 32)
        .onAppear { reveal() }
        .onChange(of: visible) { _, now in if now { reveal() } }
    }

    private func reveal() {
        withAnimation(.spring(duration: 0.9, bounce: 0.25)) { shown = true }
    }
}

/// A slowly turning record made of glass: grooves, a warm label, a waveform.
private struct GlassRecord: View {
    var spinning: Bool

    var body: some View {
        TimelineView(.animation(paused: !spinning)) { context in
            let angle = spinning ? context.date.timeIntervalSinceReferenceDate * 9 : 0
            ZStack {
                Color.clear
                    .glassEffect(.regular.tint(OnboardingPalette.oxblood.opacity(0.25)), in: .circle)
                ForEach(0..<7) { ring in
                    Circle()
                        .strokeBorder(.white.opacity(0.06 + Double(ring % 2) * 0.04), lineWidth: 1)
                        .padding(CGFloat(18 + ring * 11))
                }
                // A highlight that sweeps as the record turns.
                Circle()
                    .trim(from: 0.0, to: 0.18)
                    .stroke(
                        LinearGradient(colors: [.white.opacity(0), .white.opacity(0.35)],
                                       startPoint: .leading, endPoint: .trailing),
                        style: StrokeStyle(lineWidth: 46, lineCap: .round)
                    )
                    .padding(48)
                    .blur(radius: 6)
                    .rotationEffect(.degrees(angle))
                Circle()
                    .fill(
                        RadialGradient(colors: [OnboardingPalette.amber, OnboardingPalette.ember],
                                       center: .center, startRadius: 4, endRadius: 52)
                    )
                    .frame(width: 92, height: 92)
                    .overlay {
                        Image(systemName: "waveform")
                            .font(.system(size: 34, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.92))
                    }
                    .shadow(color: OnboardingPalette.amber.opacity(0.55), radius: 24)
            }
        }
        .accessibilityHidden(true)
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
        .glassCard()
        .accessibilityHidden(true)
    }
}

enum TermsAcceptance {
    static let key = "terms.acceptedVersion"
    static let currentVersion = 1

    static func needsAcceptance(acceptedVersion: Int) -> Bool {
        acceptedVersion < currentVersion
    }
}

struct FirstLaunchView: View {
    static var shouldShow: Bool {
        TermsAcceptance.needsAcceptance(acceptedVersion: UserDefaults.standard.integer(forKey: TermsAcceptance.key)) || OnboardingView.shouldShow
    }

    var onFinish: () -> Void

    @AppStorage(TermsAcceptance.key) private var acceptedVersion = 0

    var body: some View {
        if TermsAcceptance.needsAcceptance(acceptedVersion: acceptedVersion) {
            TermsGate {
                acceptedVersion = TermsAcceptance.currentVersion
                if !OnboardingView.shouldShow { onFinish() }
            }
        } else {
            OnboardingView(onFinish: onFinish)
        }
    }
}

private struct TermsGate: View {
    var onAgree: () -> Void

    var body: some View {
        ZStack {
            OnboardingBackdrop(animated: false)
                .ignoresSafeArea()
            VStack(spacing: 22) {
                Spacer()
                LegalAgreementText()
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .tint(OnboardingPalette.amber)
                    .padding(.horizontal, 32)
                Spacer()
                Button("Agree", action: onAgree)
                    .buttonStyle(.universal)
                    .padding(.horizontal, 32)
            }
            .padding(.bottom, 8)
        }
        .preferredColorScheme(.dark)
    }
}

struct LegalAgreementText: View {
    @State private var legalDoc: LegalDoc?

    var body: some View {
        Text("By continuing you agree to the [Terms of Use](backroom-legal://TERMS) and [Privacy Policy](backroom-legal://PRIVACY).")
            .multilineTextAlignment(.center)
            .environment(\.openURL, OpenURLAction { url in
                legalDoc = LegalDoc(link: url)
                return legalDoc == nil ? .systemAction : .handled
            })
            .sheet(item: $legalDoc) { doc in
                NavigationStack { LegalDocView(doc: doc) }
                .tint(.white)
            }
    }
}

#Preview {
    OnboardingView {}
}

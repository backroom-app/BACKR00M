import SwiftUI
import UniformTypeIdentifiers

/// The Create tab: a private locker for your own audio. Sign in with an
/// email code, make drops (folders), upload files into them, play them
/// through the normal player. Share links, Report and Block come with the
/// listener side; nothing here shows anyone else's uploads yet.
struct CreateView: View {
    @ObservedObject private var service = CreateService.shared

    var body: some View {
        NavigationStack {
            if service.isSignedIn { CreateDropsView() } else { CreateSignInView() }
        }
    }
}

private struct CreateSignInView: View {
    @ObservedObject private var service = CreateService.shared
    @State private var signingIn = false
    @State private var typingEmail = false
    @State private var email = CreateService.shared.savedEmail.isEmpty ? Self.pseudoEmail : CreateService.shared.savedEmail
    @State private var showCode = false
    @State private var sheetSide: CGFloat = 260 // replaced by the measured content height
    @State private var busy = false
    @State private var error: String?
    @FocusState private var emailFocused: Bool

    // shortcut: Debug sign-in is pseudo — no email is sent, any 6 digits pass,
    // and the pre-filled test account is signed into (created on first use).
    // Release runs the real email-code flow (needs custom SMTP for the code).
    #if DEBUG
    static let pseudo = true
    static let pseudoEmail = "tester@sideshow.test"
    static let pseudoPassword = "sideshow-debug-1"
    #else
    static let pseudo = false
    static let pseudoEmail = ""
    static let pseudoPassword = ""
    #endif

    var body: some View {
        ZStack {
            ArtMarquee().ignoresSafeArea()
            ScreenVignette()
            // 7 between the two pills; 14 (twice that) above them.
            VStack(spacing: 7) {
                Text("Create").font(.largeTitle.bold())
                Text("Upload your own tracks and play them anywhere.")
                    .font(.body)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 7)
                // Apple's own button (HIG). Sign-in itself waits for the paid
                // developer account, so the result is ignored for now.
                Button {} label: {
                    HStack { IconBox(systemName: "apple.logo"); Text(signingIn ? "Sign in with Apple" : "Sign up with Apple") }
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(SolidGlassButtonStyle(fill: .white, text: .black, shape: Capsule()))
                emailButton
                if let message = error ?? service.callbackError {
                    Text(message).font(.footnote).foregroundStyle(.red).multilineTextAlignment(.center)
                }
                Button { signingIn.toggle() } label: {
                    (Text(signingIn ? "Don't have an account? " : "Already have an account? ")
                        .foregroundStyle(.white)
                     + Text(signingIn ? "Sign Up" : "Sign In").bold()
                        .foregroundStyle(ModSettings.storedAccent()))
                        .font(.footnote)
                }
                .buttonStyle(.plain)
                .padding(.top, 6)
            }
            // 21pt = the music bar's side margin (measured on device), used
            // outside the card and between the card and its content.
            .padding(21)
            .glassEffect(.regular, in: .rect(cornerRadius: 32, style: .continuous))
            .padding(.horizontal, 21)
        }
        .sheet(isPresented: $showCode) {
            CodeSheet(email: email, busy: busy, error: error,
                      onCode: verify,
                      onChangeEmail: {
                          showCode = false
                          typingEmail = true
                          emailFocused = true
                      })
                .fixedSize(horizontal: false, vertical: true)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { sheetSide = $0 }
                .presentationDetents([.height(sheetSide)])
        }
    }

    /// The gray email pill turns into the email field in place.
    @ViewBuilder private var emailButton: some View {
        if typingEmail {
            HStack {
                TextField("Email", text: $email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.continue)
                    .focused($emailFocused)
                    .onSubmit(send)
                Button(action: send) {
                    Image(systemName: "arrow.right").fontWeight(.bold).frame(width: 16, height: 16) // + 10 padding = 36pt circle
                }
                .buttonStyle(SolidGlassButtonStyle(fill: ModSettings.storedAccent(), text: .white, shape: Circle(), useFullWidth: false, padding: 10))
                .disabled(busy || !email.contains("@"))
                .accessibilityLabel("Continue")
            }
            .padding(.leading, 20)
            .padding(.trailing, 7)
            .frame(height: 50)
            .background(Color(.systemGray4))
            .clipShape(.capsule)
            .glassEffect(.regular, in: .capsule)
        } else {
            Button {
                typingEmail = true
                emailFocused = true
            } label: {
                HStack { IconBox(systemName: "envelope.fill"); Text(signingIn ? "Sign in with Email" : "Sign up with Email") }
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(SolidGlassButtonStyle(fill: Color(.systemGray4), text: .white, shape: Capsule()))
        }
    }

    private var address: String { email.trimmingCharacters(in: .whitespaces) }

    private func send() {
        guard address.contains("@") else { return }
        emailFocused = false
        if Self.pseudo { showCode = true; return }
        run {
            try await service.sendCode(to: address, create: !signingIn)
            showCode = true
        }
    }

    private func verify(_ code: String) {
        run {
            if Self.pseudo {
                do { try await service.signIn(email: address, password: Self.pseudoPassword) }
                catch { try await service.signUp(email: address, password: Self.pseudoPassword) }
            } else {
                try await service.verify(email: address, code: code)
            }
            showCode = false
        }
    }

    private func run(_ action: @escaping () async throws -> Void) {
        busy = true; error = nil
        Task {
            defer { busy = false }
            do { try await action() } catch {
                self.error = error.localizedDescription.contains("(429)")
                    ? "Too many emails right now. Try again in a few minutes."
                    : error.localizedDescription
            }
        }
    }
}

/// The 6-digit code: boxes over the system number pad (one-time-code
/// content type, so iOS offers the code from Mail/Messages above the keys).
private struct CodeSheet: View {
    let email: String
    let busy: Bool
    let error: String?
    let onCode: (String) -> Void
    let onChangeEmail: () -> Void
    @State private var code = ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 16) {
            Text("Enter Code").font(.largeTitle.bold())
            Text("Sent to \(email)").font(.subheadline).foregroundStyle(.secondary)
            ZStack {
                TextField("", text: $code)
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .focused($focused)
                    .opacity(0.02)
                    .onChange(of: code) { _, new in
                        let digits = String(new.filter(\.isNumber).prefix(6))
                        if digits != new { code = digits }
                        if digits.count == 6 { onCode(digits); code = "" }
                    }
                HStack(spacing: 8) {
                    ForEach(0..<6, id: \.self) { i in
                        let chars = Array(code)
                        Text(i < chars.count ? String(chars[i]) : "")
                            .font(.title2.monospacedDigit().weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 52)
                            .glassEffect(.regular, in: .rect(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12)
                                .stroke(i == chars.count && focused ? ModSettings.storedAccent() : .clear, lineWidth: 2))
                    }
                }
                .allowsHitTesting(false)
            }
            .contentShape(Rectangle())
            .onTapGesture { focused = true }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Code, \(code.count) of 6 digits entered")
            if let error {
                Text(error).font(.footnote).foregroundStyle(.red).multilineTextAlignment(.center)
            }
            Button(action: onChangeEmail) {
                Text("Use a Different Email").frame(maxWidth: .infinity)
            }
            .buttonStyle(SolidGlassButtonStyle(fill: .white, text: .black, shape: Capsule()))
            .disabled(busy)
        }
        .padding(24)
        .onAppear { focused = true }
    }
}

/// Solid glass button: an opaque `fill` clipped to the shape with
/// interactive glass on top. From PartyUI's GlassyPlatter (old branch of
/// jailbreakdotparty/PartyUI, MIT, by lunginspector); a PrimitiveButtonStyle
/// so the system press-dim never runs.
private struct SolidGlassButtonStyle<S: Shape>: PrimitiveButtonStyle {
    var fill: Color
    var text: Color
    var shape: S
    var useFullWidth = true
    var padding: CGFloat = 14 // 22pt body line + 28 = the 50pt pill
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .foregroundStyle(text)
            .frame(maxWidth: useFullWidth ? .infinity : nil)
            .padding(padding)
            .background(isEnabled ? fill : Color(.systemGray3))
            .clipShape(shape)
            .glassEffect(isEnabled ? .regular.interactive() : .regular, in: shape)
            .contentShape(shape)
            .onTapGesture(perform: configuration.trigger)
    }
}

/// Edges fade into the background along the display's own rounded corners
/// (private `_displayCornerRadius`, so it matches every iPhone's screen).
private struct ScreenVignette: View {
    private let radius = (UIScreen.main.value(forKey: "_displayCornerRadius") as? CGFloat) ?? 47
    // Inset == blur: ~100% black exactly at the edge, clear ~24pt in, no solid band.
    private let inset: CGFloat = 12
    private let blur: CGFloat = 12

    var body: some View {
        Color.black
            .mask {
                ZStack {
                    Rectangle()
                    RoundedRectangle(cornerRadius: max(radius - inset, 0), style: .continuous)
                        .padding(inset)
                        .blur(radius: blur)
                        .blendMode(.destinationOut)
                }
                .compositingGroup()
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Rows of placeholder album squares drifting left and right (sign-in backdrop).
private struct ArtMarquee: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let size: CGFloat = 96
    private let gap: CGFloat = 10

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            GeometryReader { geo in
                let step = size + gap
                let count = Int(geo.size.width * 1.4 / step) + 3
                VStack(spacing: gap) {
                    ForEach(0..<Int(geo.size.height / step) + 2, id: \.self) { row in
                        let dir: Double = row.isMultiple(of: 2) ? 1 : -1
                        let travelled = t * (12 + Double(row % 3) * 5)
                        let whole = Int(travelled / step)
                        let shift = CGFloat(travelled.truncatingRemainder(dividingBy: step)) * dir
                        HStack(spacing: gap) {
                            ForEach(0..<count, id: \.self) { i in
                                PlaceholderArt(seed: row * 41 + i - whole * Int(dir))
                                    .frame(width: size, height: size)
                            }
                        }
                        .offset(x: shift - step * 1.5)
                    }
                }
            }
        }
        .rotationEffect(.degrees(-10))
        .scaleEffect(1.25)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

private struct PlaceholderArt: View {
    let seed: Int
    // The Search tab's genre tile colors (SearchView.genreColors), minus its
    // black tile, which would vanish against the black backdrop.
    private static let palette: [Color] = [
        Color(hex: 0xECB200), Color(hex: 0xFF4C8A), Color(hex: 0x558DF6),
        Color(hex: 0xEB7F00), Color(hex: 0x00C170), Color(hex: 0xFF4F2B),
        Color(hex: 0xFF1384), Color(hex: 0x9972E6), Color(hex: 0xFF8702),
        Color(hex: 0x584256), Color(hex: 0xFF0036),
    ]

    var body: some View {
        let n = Self.palette.count
        RoundedRectangle(cornerRadius: 12)
            .fill(Self.palette[((seed * 7) % n + n) % n])
            .overlay(Image(systemName: "music.note").font(.title).foregroundStyle(.white.opacity(0.55)))
    }
}

private struct CreateDropsView: View {
    @ObservedObject private var service = CreateService.shared
    @State private var drops: [CreateService.Drop] = []
    @State private var error: String?
    @State private var naming = false
    @State private var newTitle = ""
    @State private var confirmDelete = false

    var body: some View {
        List {
            if let error { Text(error).foregroundStyle(.red) }
            ForEach(drops) { drop in
                NavigationLink(drop.title, value: drop)
            }
        }
        .overlay {
            if drops.isEmpty, error == nil {
                ContentUnavailableView("No Drops", systemImage: "square.and.arrow.up",
                                       description: Text("Make a drop, then upload tracks into it."))
            }
        }
        .navigationTitle("Create")
        .navigationDestination(for: CreateService.Drop.self) { CreateDropView(drop: $0) }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("New Drop", systemImage: "plus") { newTitle = ""; naming = true }
            }
            ToolbarItem(placement: .topBarLeading) {
                Menu("Account", systemImage: "person.crop.circle") {
                    if let email = service.session?.email { Text(email) }
                    Button("Sign Out") { service.signOut() }
                    Button("Delete Account…", role: .destructive) { confirmDelete = true }
                }
            }
        }
        .alert("New Drop", isPresented: $naming) {
            TextField("Title", text: $newTitle)
            Button("Cancel", role: .cancel) {}
            Button("Create") { Task { await create() } }
        }
        .confirmationDialog("Delete your account?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete Account and Uploads", role: .destructive) { Task { await deleteAccount() } }
        } message: {
            Text("Every track you uploaded is deleted, and this can't be undone.")
        }
        .task { await load() }
        .refreshable { await load() }
    }

    private func load() async {
        do { drops = try await service.drops(); error = nil } catch { self.error = error.localizedDescription }
    }

    private func create() async {
        let title = newTitle.trimmingCharacters(in: .whitespaces)
        guard !title.isEmpty else { return }
        do { drops.insert(try await service.createDrop(title: title), at: 0) }
        catch { self.error = error.localizedDescription }
    }

    private func deleteAccount() async {
        do { try await service.deleteAccount() } catch { self.error = error.localizedDescription }
    }
}

private struct CreateDropView: View {
    let drop: CreateService.Drop
    @State private var tracks: [CreateService.Track] = []
    @State private var error: String?
    @State private var importing = false
    @State private var uploading = 0

    var body: some View {
        List {
            if let error { Text(error).foregroundStyle(.red) }
            if uploading > 0 {
                HStack { ProgressView(); Text("Uploading \(uploading)…").foregroundStyle(.secondary) }
            }
            ForEach(Array(tracks.enumerated()), id: \.element.id) { index, track in
                Button { play(index) } label: {
                    VStack(alignment: .leading) {
                        Text(track.title).foregroundStyle(.primary)
                        if let artist = track.artist_text { Text(artist).font(.subheadline).foregroundStyle(.secondary) }
                    }
                }
            }
        }
        .overlay {
            if tracks.isEmpty, uploading == 0, error == nil {
                ContentUnavailableView("No Tracks", systemImage: "music.note",
                                       description: Text("Upload MP3, M4A, WAV or FLAC files."))
            }
        }
        .navigationTitle(drop.title)
        .toolbar {
            Button("Upload", systemImage: "square.and.arrow.up") { importing = true }
        }
        .fileImporter(isPresented: $importing,
                      allowedContentTypes: [.mp3, .mpeg4Audio, .wav, UTType("org.xiph.flac") ?? .audio],
                      allowsMultipleSelection: true) { result in
            if case .success(let urls) = result { Task { await upload(urls) } }
        }
        .task { await load() }
        .refreshable { await load() }
    }

    private func load() async {
        do { tracks = try await CreateService.shared.tracks(in: drop.id); error = nil }
        catch { self.error = error.localizedDescription }
    }

    private func upload(_ urls: [URL]) async {
        uploading = urls.count
        for url in urls {
            defer { uploading -= 1 }
            // Picked files are security-scoped: copy out while access is open,
            // then upload from the copy (streamed from disk, never in memory).
            let copy = FileManager.default.temporaryDirectory.appendingPathComponent(url.lastPathComponent)
            let ok = url.startAccessingSecurityScopedResource()
            let copied = Result {
                try? FileManager.default.removeItem(at: copy)
                try FileManager.default.copyItem(at: url, to: copy)
            }
            if ok { url.stopAccessingSecurityScopedResource() }
            do {
                defer { try? FileManager.default.removeItem(at: copy) }
                try copied.get()
                try await CreateService.shared.upload(fileAt: copy, to: drop.id)
            } catch {
                self.error = "\(url.lastPathComponent): \(error.localizedDescription)"
            }
        }
        await load()
    }

    private func play(_ index: Int) {
        let items = tracks.map { CreateService.shared.mediaItem($0, dropTitle: drop.title) }
        Task { try? await MusicBackend.shared.player.play(items[index], queue: items) }
    }
}

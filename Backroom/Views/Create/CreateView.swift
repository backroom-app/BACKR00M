import PhotosUI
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
        .tint(nil)
    }
}

enum AppleSignInFlag {
    static let enabled = false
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
    @State private var notice: String?
    @State private var usePassword = false
    @State private var password = CreateService.shared.savedPassword.isEmpty ? Self.pseudoPassword : CreateService.shared.savedPassword
    @FocusState private var emailFocused: Bool
    @FocusState private var passwordFocused: Bool

    // shortcut: Debug sign-in is pseudo — no email is sent, any 6 digits pass,
    // and the pre-filled test account is signed into (created on first use).
    // Release runs the real email-code flow (needs custom SMTP for the code).
    #if DEBUG
    static let pseudo = true
    static let pseudoEmail = "tester@backroom.test"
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
            VStack(spacing: Design.Create.signInGap) {
                Text("Create").font(.largeTitle.bold())
                Text("Upload your own tracks and play them anywhere.")
                    .font(.body)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, Design.Create.signInTextBottom)
                // The system's own SIWA button (HIG). Sign-in itself waits for the paid
                // developer account, so the result is ignored for now.
                if AppleSignInFlag.enabled {
                    Button {} label: {
                        HStack { IconBox(systemName: "apple.logo"); Text(signingIn ? "Sign in with Apple" : "Sign up with Apple") }
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.appleSignIn)
                }
                emailButton
                if let message = error ?? service.callbackError {
                    Text(message).font(.footnote).foregroundStyle(.red).multilineTextAlignment(.center)
                }
                if let notice {
                    Text(notice).font(.footnote).foregroundStyle(.white).multilineTextAlignment(.center)
                }
                // Terms acceptance (guideline 1.2): continuing with either button accepts them.
                LegalAgreementText()
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
                    .tint(ModSettings.accent)
                Button { signingIn.toggle() } label: {
                    (Text(signingIn ? "Don't have an account? " : "Already have an account? ")
                        .foregroundStyle(.white)
                     + Text(signingIn ? "Sign Up" : "Sign In").bold()
                        .foregroundStyle(ModSettings.accent))
                        .font(.footnote)
                }
                .buttonStyle(.plain)
                .padding(.top, Design.Space.s)
            }
            // 21pt = the music bar's side margin (measured on device), used
            // outside the card and between the card and its content.
            .padding(Design.Create.cardPadding)
            .glassCard()
            .padding(.horizontal, Design.Create.cardPadding)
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
                .sheetHeights([.height(sheetSide)])
        }
    }

    /// The gray email pill turns into the email field in place.
    @ViewBuilder private var emailButton: some View {
        if typingEmail {
            VStack(spacing: Design.Space.ml) {
                pill {
                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(usePassword ? .next : .continue)
                        .focused($emailFocused)
                        .onSubmit(emailSubmit)
                    if !usePassword {
                        Button(action: send) {
                            Image(icon: "arrow.right").fontWeight(.bold).frame(width: Design.Create.sendArrowSize, height: Design.Create.sendArrowSize) // + 10 padding = 36pt circle
                        }
                        .buttonStyle(SolidGlassButtonStyle(fill: ModSettings.accent, text: .white, shape: Circle(), useFullWidth: false, padding: 10))
                        .disabled(busy || !email.contains("@"))
                        .accessibilityLabel("Continue")
                    }
                }
                if usePassword {
                    pill {
                        SecureField("Password", text: $password)
                            .textContentType(signingIn ? .password : .newPassword)
                            .submitLabel(.go)
                            .focused($passwordFocused)
                            .onSubmit(submitPassword)
                        Button(action: submitPassword) {
                            Image(icon: "arrow.right").fontWeight(.bold).frame(width: Design.Create.sendArrowSize, height: Design.Create.sendArrowSize)
                        }
                        .buttonStyle(SolidGlassButtonStyle(fill: ModSettings.accent, text: .white, shape: Circle(), useFullWidth: false, padding: 10))
                        .disabled(busy || password.isEmpty || !email.contains("@"))
                        .accessibilityLabel(signingIn ? "Sign In" : "Sign Up")
                    }
                }
                if usePassword && signingIn {
                    Button(action: forgotPassword) {
                        Text("Forgot password?")
                            .font(.footnote)
                            .foregroundStyle(ModSettings.accent)
                    }
                    .buttonStyle(.plain)
                    .disabled(busy || !email.contains("@"))
                }
                Button { usePassword.toggle() } label: {
                    Text(usePassword ? "Use Email Code Instead" : "Use Password Instead")
                        .font(.footnote)
                        .foregroundStyle(ModSettings.accent)
                }
                .buttonStyle(.plain)
            }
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

    private func pill<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        HStack { content() }
            .padding(.leading, Design.Create.pillLeading)
            .padding(.trailing, Design.Create.pillTrailing)
            .frame(height: Design.Create.pillHeight)
            .background(Color(.systemGray4))
            .clipShape(.capsule)
            .glassEffect(.regular, in: .capsule)
    }

    private func forgotPassword() {
        guard address.contains("@") else { return }
        run(.reset) {
            try await service.sendPasswordReset(to: address)
            notice = "Check your email."
        }
    }

    private func emailSubmit() {
        if usePassword { passwordFocused = true } else { send() }
    }

    private func submitPassword() {
        guard address.contains("@"), !password.isEmpty else { return }
        passwordFocused = false
        run(authAction) {
            if signingIn { try await service.signIn(email: address, password: password) }
            else { try await service.signUp(email: address, password: password) }
        }
    }

    private func send() {
        guard address.contains("@") else { return }
        emailFocused = false
        if Self.pseudo { showCode = true; return }
        run(authAction) {
            try await service.sendCode(to: address, create: !signingIn)
            showCode = true
        }
    }

    private func verify(_ code: String) {
        run(authAction) {
            if Self.pseudo {
                do { try await service.signIn(email: address, password: Self.pseudoPassword) }
                catch { try await service.signUp(email: address, password: Self.pseudoPassword) }
            } else {
                try await service.verify(email: address, code: code)
            }
            showCode = false
        }
    }

    private var authAction: CreateService.AuthAction { signingIn ? .signIn : .signUp }

    private func run(_ failure: CreateService.AuthAction, _ action: @escaping () async throws -> Void) {
        busy = true; error = nil; notice = nil
        Task {
            defer { busy = false }
            do { try await action() } catch {
                self.error = CreateService.friendlyMessage(for: error, action: failure)
            }
        }
    }
}

/// The email code (6 to 10 digits): boxes over the system number pad (one-time-code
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
        let shown = EmailCode.digits(in: code)
        VStack(spacing: Design.Space.xl) {
            Text("Enter Code").font(.largeTitle.bold())
            Text("Sent to \(email)").font(.subheadline).foregroundStyle(.secondary)
            ZStack {
                TextField("", text: $code)
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .focused($focused)
                    .opacity(0.02)
                    .onChange(of: code) { old, new in
                        let digits = EmailCode.digits(in: new)
                        if digits != new { code = digits }
                        if EmailCode.submits(from: old, to: new) { send(digits) }
                    }
                HStack(spacing: Design.Space.m) {
                    ForEach(0..<EmailCode.boxes(for: shown), id: \.self) { i in
                        let chars = Array(shown)
                        Text(i < chars.count ? String(chars[i]) : "")
                            .font(.title2.monospacedDigit().weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: Design.Create.codeBoxHeight)
                            .glassEffect(.regular, in: .rect(cornerRadius: Design.Corner.card))
                            .overlay(RoundedRectangle(cornerRadius: Design.Corner.card)
                                .stroke(i == chars.count && focused ? ModSettings.accent : .clear, lineWidth: 2))
                    }
                }
                .allowsHitTesting(false)
            }
            .contentShape(Rectangle())
            .onTapGesture { focused = true }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Code, \(shown.count) digits entered")
            if let error {
                Text(error).font(.footnote).foregroundStyle(.red).multilineTextAlignment(.center)
            }
            Button { send(shown) } label: {
                Text("Verify").frame(maxWidth: .infinity)
            }
            .buttonStyle(.glassPill)
            .disabled(busy || !EmailCode.canSubmit(shown))
            Button(action: onChangeEmail) {
                Text("Use a Different Email").frame(maxWidth: .infinity)
            }
            .buttonStyle(.glassPill)
            .disabled(busy)
        }
        .padding(Design.Space.xxxl)
        .onAppear { focused = true }
    }

    private func send(_ digits: String) {
        onCode(digits)
        code = ""
    }
}

private struct ScreenVignette: View {
    private let radius = (UIScreen.main.value(forKey: "_displayCornerRadius") as? CGFloat) ?? 47
    // Inset == blur: ~100% black exactly at the edge, clear ~24pt in, no solid band.
    private let inset: CGFloat = Design.Create.vignetteInset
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
    private let size: CGFloat = Design.Create.artMarqueeSide
    private let gap: CGFloat = Design.Space.ml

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
        RoundedRectangle(cornerRadius: Design.Corner.card)
            .fill(Self.palette[((seed * 7) % n + n) % n])
            .overlay(Image(icon: "music.note").font(.title).foregroundStyle(.white.opacity(0.55)))
    }
}

/// Signed in: your drops as Library → Playlists' tile grid (same columns,
/// margins and type), "New Drop" first. Account actions sit top-left.
private struct CreateDropsView: View {
    @ObservedObject private var service = CreateService.shared
    @State private var drops: [CreateService.Drop] = []
    @State private var error: String?
    @State private var naming = false
    @State private var newTitle = ""
    @State private var confirmDelete = false
    @ObservedObject private var avatar = OwnAvatar.shared
    @State private var pickingPhoto = false
    @State private var pickedPhoto: PhotosPickerItem?

    private let columns: [GridItem] = [
        GridItem(.fixed(169), spacing: Design.Space.l, alignment: .leading),
        GridItem(.fixed(169), spacing: Design.Space.l, alignment: .leading),
    ]

    var body: some View {
        ScrollView {
            if let error {
                Text(error).font(.footnote).foregroundStyle(.red).padding(.horizontal, Design.Create.dropsSide)
            }
            LazyVGrid(columns: columns, spacing: 0) {
                newDropTile
                ForEach(drops) { drop in
                    NavigationLink(value: drop) { dropCell(drop) }
                        .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Design.Create.dropsSide)
            .padding(.top, Design.Create.dropsTop)
        }
        .background(Color.black)
        .navigationTitle("Create")
        .navigationBarTitleDisplayMode(.large)
        .hidesToolbarBackground()
        .navigationDestination(for: CreateService.Drop.self) { drop in
            CreateDropView(drop: drop) { renamed in
                if let i = drops.firstIndex(where: { $0.id == drop.id }) { drops[i].title = renamed }
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                TopBarMenu(systemName: "person.crop.circle", label: "Account") {
                    if let email = service.session?.email { Text(email) }
                    if service.avatarsAvailable {
                        Button("Choose Photo", menuIcon: "photo") { pickingPhoto = true }
                        if avatar.path != nil {
                            Button("Remove Photo", menuIcon: "person.crop.circle.badge.minus") { removePhoto() }
                        }
                    }
                    Button("Sign Out", menuIcon: "rectangle.portrait.and.arrow.right") { service.signOut() }
                    Button("Delete Account…", menuIcon: "trash", role: .destructive) { confirmDelete = true }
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
        .photosPicker(isPresented: $pickingPhoto, selection: $pickedPhoto, matching: .images)
        .onChange(of: pickedPhoto) { _, item in
            guard let item else { return }
            pickedPhoto = nil
            Task {
                await avatar.choose(try? await item.loadTransferable(type: Data.self))
                if avatar.failed { error = "Couldn't update your photo." }
            }
        }
        .task {
            await avatar.refresh()
            await load()
        }
        .refreshable { await load() }
    }

    private func removePhoto() {
        Task {
            await avatar.remove()
            if avatar.failed { error = "Couldn't remove your photo." }
        }
    }

    private var newDropTile: some View {
        Button { newTitle = ""; naming = true } label: {
            VStack(spacing: 0) {
                RoundedRectangle(cornerRadius: Design.Corner.card)
                    .fill(Palette.controlBackground)
                    .frame(width: Design.Create.dropTileSize, height: Design.Create.dropTileSize)
                    .overlay(Image(icon: "plus")
                        .font(.system(size: Design.Create.newDropIconSize, weight: .semibold))
                        .foregroundStyle(Palette.pillIcon))
                Text("New Drop")
                    .font(.system(size: Design.TextSize.footnote, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .padding(.top, Design.Space.m)
                Text(" ").font(.system(size: Design.TextSize.footnote)).padding(.top, Design.Space.xxs)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, Design.Create.dropTileBottom)
        }
        .buttonStyle(.plain)
    }

    private func dropCell(_ drop: CreateService.Drop) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ArtworkView(url: nil, size: 169)
            Text(drop.title)
                .font(.system(size: Design.TextSize.footnote, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .padding(.top, Design.Space.m)
            Text(drop.trackCount == 0 ? "No songs" : "\(drop.trackCount) \(drop.trackCount == 1 ? "song" : "songs")")
                .font(.system(size: Design.TextSize.footnote))
                .foregroundStyle(Palette.gridSubtitle)
                .lineLimit(1)
                .padding(.top, Design.Space.xxs)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, Design.Create.dropTileBottom)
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

/// A drop is shown the way a playlist is: the album screen fed through
/// AlbumPresentation, with Upload and Rename in its … menu.
private struct CreateDropView: View {
    let drop: CreateService.Drop
    let onRename: (String) -> Void
    @ObservedObject private var player = MusicBackend.shared.player
    @State private var title: String
    @State private var tracks: [CreateService.Track] = []
    @State private var error: String?
    @State private var importing = false
    @State private var uploading = 0
    @State private var renaming = false
    @State private var draftTitle = ""
    @State private var reporting: CreateService.Track?

    init(drop: CreateService.Drop, onRename: @escaping (String) -> Void) {
        self.drop = drop
        self.onRename = onRename
        _title = State(initialValue: drop.title)
    }

    private var items: [MediaItem] { tracks.map { CreateService.shared.mediaItem($0, dropTitle: title) } }

    var body: some View {
        let items = items
        AlbumDetailView(
            album: AlbumPresentation.makePlaylistAlbum(name: title, artworkURL: nil, tracks: items),
            onPlay: { start(items, shuffled: false) },
            onShuffle: { start(items, shuffled: true) },
            onSelectSong: { index in
                guard items.indices.contains(index) else { return }
                Task { try? await player.play(items[index], queue: items) }
            },
            menuActions: [
                AlbumMenuAction(title: "Upload Tracks", systemImage: "square.and.arrow.up") { importing = true },
                AlbumMenuAction(title: "Rename", systemImage: "pencil") { draftTitle = title; renaming = true },
            ],
            onReportSong: { song in
                // sourceID is "create.<track id>" (see mediaItem)
                reporting = tracks.first { "create.\($0.id)" == song.sourceID }
            },
            activeSourceID: player.currentTrack?.id,
            activeIsPlaying: player.isPlaying
        )
        .safeAreaInset(edge: .top) {
            if uploading > 0 || error != nil {
                HStack(spacing: Design.Space.m) {
                    if uploading > 0 { ProgressView(); Text("Uploading \(uploading)…") }
                    if let error { Text(error).foregroundStyle(.red) }
                }
                .font(.footnote)
                .padding(.vertical, Design.Space.s)
                .frame(maxWidth: .infinity)
                .background(.bar)
            }
        }
        .fileImporter(isPresented: $importing,
                      allowedContentTypes: [.mp3, .mpeg4Audio, .wav, .aiff, UTType("public.aac-audio") ?? .audio, UTType("org.xiph.flac") ?? .audio],
                      allowsMultipleSelection: true) { result in
            if case .success(let urls) = result { Task { await upload(urls) } }
        }
        .alert("Rename Drop", isPresented: $renaming) {
            TextField("Title", text: $draftTitle)
            Button("Cancel", role: .cancel) {}
            Button("Rename") { Task { await rename() } }
        }
        .sheet(item: $reporting) { ReportSheet(track: $0) }
        .task { await load() }
    }

    private func start(_ items: [MediaItem], shuffled: Bool) {
        StartPlayback.album(items, shuffled: shuffled)
    }

    private func load() async {
        do { tracks = try await CreateService.shared.tracks(in: drop.id); error = nil }
        catch { self.error = error.localizedDescription }
    }

    private func rename() async {
        let new = draftTitle.trimmingCharacters(in: .whitespaces)
        guard !new.isEmpty, new != title else { return }
        do {
            try await CreateService.shared.renameDrop(drop.id, to: new)
            title = new
            onRename(new)
        } catch { self.error = error.localizedDescription }
    }

    private func upload(_ urls: [URL]) async {
        uploading += urls.count
        error = nil
        var failure: String?
        for url in urls {
            defer { uploading -= 1 }
            let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
            let copy = folder.appendingPathComponent(url.lastPathComponent)
            do {
                defer { try? FileManager.default.removeItem(at: folder) }
                try await Work.background {
                    let ok = url.startAccessingSecurityScopedResource()
                    defer { if ok { url.stopAccessingSecurityScopedResource() } }
                    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
                    try FileManager.default.copyItem(at: url, to: copy)
                }
                try await CreateService.shared.upload(fileAt: copy, to: drop.id)
            } catch {
                failure = "\(url.lastPathComponent): \(error.localizedDescription)"
            }
        }
        await load()
        if let failure { error = failure }
    }
}

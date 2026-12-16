import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

/// The Create tab: a private locker for your own audio. Sign in with an
/// email code, make drops (folders), upload files into them, play them
/// through the normal player. Share links, Report and Block come with the
/// listener side; nothing here shows anyone else's uploads yet.
struct CreateView: View {
    var inSheet = false
    @ObservedObject private var service = CreateService.shared

    var body: some View {
        NavigationStack {
            if service.isSignedIn { CreateDropsView(inSheet: inSheet) } else { CreateSignInView() }
        }
        .tint(.white)
        .sheet(isPresented: $service.needsNewPassword) {
            NewPasswordSheet()
                .fixedSize(horizontal: false, vertical: true)
                .fittedSheetHeights()
        }
    }
}

enum CreateAction: CaseIterable, Identifiable {
    case newDrop

    var id: Self { self }

    var title: String {
        switch self {
        case .newDrop: "New Drop"
        }
    }
}

enum AppleSignInFlag {
    static let enabled = false
}

private enum CodePurpose: String, Identifiable {
    case signIn, confirm, reset

    var id: String { rawValue }

    var title: String {
        switch self {
        case .signIn: "Enter Code"
        case .confirm: "Confirm Your Email"
        case .reset: "Reset Password"
        }
    }
}

private struct CreateSignInView: View {
    @ObservedObject private var service = CreateService.shared
    @State private var signingIn = false
    @State private var typingEmail = false
    @State private var email = CreateService.shared.savedEmail.isEmpty ? Self.pseudoEmail : CreateService.shared.savedEmail
    @State private var code: CodePurpose?
    @State private var busy = false
    @State private var usePassword = true
    @State private var showPassword = false
    @State private var password = CreateService.shared.savedPassword.isEmpty ? Self.pseudoPassword : CreateService.shared.savedPassword
    @FocusState private var focus: AccountField?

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
            // 7 between the two pills; 14 (twice that) above them.
            VStack(spacing: Design.Create.signInGap) {
                Text(signingIn ? "Sign In" : "Create").font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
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
                // Terms acceptance (guideline 1.2): continuing with either button accepts them.
                LegalAgreementText()
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
                    .linkStyle()
                Button { switchMode() } label: {
                    (Text(signingIn ? "Don't have an account? " : "Already have an account? ")
                        .foregroundStyle(.white)
                     + Text(signingIn ? "Sign Up" : "Sign In").bold())
                        .font(.footnote)
                        .linkStyle()
                }
                .buttonStyle(.plain)
                .disabled(busy)
                .padding(.top, Design.Space.s)
            }
            // 21pt = the music bar's side margin (measured on device), used
            // outside the card and between the card and its content.
            .padding(Design.Create.cardPadding)
            .glassCard()
            .padding(.horizontal, Design.Create.cardPadding)
        }
        .toast($service.callbackError)
        .sheet(item: $code) { purpose in
            CodeSheet(title: purpose.title, email: address, busy: busy,
                      onCode: { verify($0, for: purpose) },
                      onChangeEmail: {
                          code = nil
                          typingEmail = true
                          focus = .email
                      })
                .fixedSize(horizontal: false, vertical: true)
                .fittedSheetHeights()
        }
    }

    private var mode: AccountMode { signingIn ? .signIn : .signUp }

    private var canSubmit: Bool {
        !busy && AccountFlow.canSubmit(email: email, password: password, usePassword: usePassword, mode: mode)
    }

    /// The gray email pill turns into the email field in place.
    @ViewBuilder private var emailButton: some View {
        if typingEmail {
            VStack(spacing: Design.Space.ml) {
                pill {
                    TextField("Email", text: $email)
                        .textContentType(usePassword ? .username : .emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(usePassword ? .next : .continue)
                        .focused($focus, equals: .email)
                        .onSubmit { returnPressed(on: .email) }
                        .accessibilityLabel("Email")
                    if !usePassword {
                        Button(action: send) {
                            Image(icon: busy ? "ellipsis" : "arrow.right").fontWeight(.bold).frame(width: Design.Create.sendArrowSize, height: Design.Create.sendArrowSize) // + 10 padding = 36pt circle
                        }
                        .buttonStyle(SolidGlassButtonStyle(fill: ModSettings.accent, text: .white, shape: Circle(), useFullWidth: false, padding: 10))
                        .disabled(!canSubmit)
                        .accessibilityLabel(busy ? "Sending Code" : "Send Code")
                    }
                }
                if usePassword {
                    pill {
                        passwordField
                        Button {
                            showPassword.toggle()
                            focus = .password
                        } label: {
                            Image(icon: showPassword ? "eye.slash" : "eye")
                                .foregroundStyle(.secondary)
                                .frame(width: Design.Create.pillHeight - Design.Space.xl, height: Design.Create.pillHeight - Design.Space.xl)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(showPassword ? "Hide Password" : "Show Password")
                    }
                    passwordFootnote
                    Button(action: submitPassword) {
                        Text(busy ? (signingIn ? "Signing In…" : "Creating Account…") : (signingIn ? "Sign In" : "Create Account"))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.universal)
                    .disabled(!canSubmit)
                    .accessibilityValue(busy ? "In progress" : "")
                }
                Button {
                    usePassword.toggle()
                    focus = usePassword ? .password : .email
                } label: {
                    Text(usePassword ? "Use Email Code Instead" : "Use Password Instead")
                        .font(.footnote)
                        .linkStyle()
                }
                .buttonStyle(.plain)
                .disabled(busy)
            }
        } else {
            Button {
                typingEmail = true
                focus = .email
            } label: {
                HStack { IconBox(systemName: "envelope.fill"); Text(signingIn ? "Sign in with Email" : "Sign up with Email") }
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(SolidGlassButtonStyle(fill: Color(.systemGray4), text: .white, shape: Capsule()))
        }
    }

    @ViewBuilder private var passwordField: some View {
        Group {
            if showPassword {
                TextField("Password", text: $password)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            } else {
                SecureField("Password", text: $password)
            }
        }
        .textContentType(signingIn ? .password : .newPassword)
        .submitLabel(signingIn ? .go : .join)
        .focused($focus, equals: .password)
        .onSubmit { returnPressed(on: .password) }
        .accessibilityLabel("Password")
    }

    /// One line under the password, the same height in both modes so nothing jumps:
    /// the live length rule while signing up, Forgot Password while signing in.
    @ViewBuilder private var passwordFootnote: some View {
        if signingIn {
            Button(action: forgotPassword) {
                Text("Forgot password?")
                    .font(.footnote)
                    .linkStyle()
            }
            .buttonStyle(.plain)
            .disabled(busy || !AccountEmail.looksValid(email))
        } else {
            let rule = PasswordRule.state(password)
            HStack(spacing: Design.Space.xs) {
                Image(icon: rule.met ? "checkmark.circle.fill" : "circle")
                Text(rule.hint)
            }
            .font(.footnote)
            .foregroundStyle(rule.met ? .primary : .secondary)
            .animation(.snappy, value: rule.met)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Password needs at least \(PasswordRule.shortest) characters")
            .accessibilityValue(rule.met ? "Done" : rule.hint)
        }
    }

    private var address: String { AccountEmail.plain(email) }

    private func pill<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        HStack { content() }
            .padding(.leading, Design.Create.pillLeading)
            .padding(.trailing, Design.Create.pillTrailing)
            .frame(height: Design.Create.pillHeight)
            .background(Color(.systemGray4))
            .clipShape(.capsule)
            .glassEffect(.regular, in: .capsule)
    }

    private func switchMode() {
        signingIn.toggle()
        showPassword = false
    }

    private func returnPressed(on field: AccountField) {
        if let next = AccountFlow.next(after: field, usePassword: usePassword) {
            focus = next
        } else if usePassword {
            submitPassword()
        } else {
            send()
        }
    }

    private func forgotPassword() {
        guard AccountEmail.looksValid(email) else { focus = .email; return }
        focus = nil
        run(.reset) {
            try await service.sendPasswordReset(to: address)
            code = .reset
        }
    }

    private func submitPassword() {
        guard canSubmit else {
            focus = AccountEmail.looksValid(email) ? .password : .email
            return
        }
        focus = nil
        let signIn = signingIn
        run(mode) {
            if signIn {
                try await service.signIn(email: address, password: password)
                Toast.show("Signed in as \(name: address)", icon: "checkmark.circle.fill")
            } else {
                switch try await service.signUp(email: address, password: password) {
                case .signedIn: Toast.show("Account created. Signed in as \(name: address)", icon: "checkmark.circle.fill")
                case .confirmEmail: code = .confirm
                }
            }
        }
    }

    private func send() {
        guard canSubmit else { focus = .email; return }
        focus = nil
        if Self.pseudo { code = .signIn; return }
        run(mode) {
            try await service.sendCode(to: address, create: !signingIn)
            code = .signIn
        }
    }

    private func verify(_ digits: String, for purpose: CodePurpose) {
        run(purpose == .reset ? .reset : mode) {
            switch purpose {
            case .reset:
                try await service.verifyReset(email: address, code: digits)
            case .signIn where Self.pseudo:
                do { try await service.signIn(email: address, password: Self.pseudoPassword) }
                catch { try await service.signUp(email: address, password: Self.pseudoPassword) }
            case .signIn, .confirm:
                try await service.verify(email: address, code: digits)
            }
            code = nil
            if purpose != .reset { Toast.show("Signed in as \(name: address)", icon: "checkmark.circle.fill") }
        }
    }

    private func run(_ failure: AccountMode, _ action: @escaping () async throws -> Void) {
        busy = true
        Task {
            defer { busy = false }
            do { try await action() } catch {
                guard let problem = CreateService.problem(for: error, mode: failure) else { return }
                show(problem)
            }
        }
    }

    private func show(_ problem: AuthProblem) {
        switch problem {
        case .accountExists:
            Toast.show(problem.message, action: Toast.Action(title: "Sign In") {
                signingIn = true
                focus = .password
            })
        case .wrongPassword:
            Toast.show(problem.message, action: Toast.Action(title: "Reset", run: forgotPassword))
            focus = .password
        case .invalidEmail:
            Toast.show(problem.message)
            focus = .email
        case .passwordTooShort, .passwordKnown, .passwordNeedsMix:
            Toast.show(problem.message)
            focus = .password
        default:
            Toast.show(problem.message)
        }
    }
}

/// After a reset code or link signs the user in, the new password is set here.
struct NewPasswordSheet: View {
    @ObservedObject private var service = CreateService.shared
    @State private var password = ""
    @State private var showPassword = false
    @State private var busy = false
    @FocusState private var focused: Bool

    var body: some View {
        let rule = PasswordRule.state(password)
        VStack(spacing: Design.Space.xl) {
            Text("New Password").font(.largeTitle.bold())
                .accessibilityAddTraits(.isHeader)
            HStack {
                Group {
                    if showPassword {
                        TextField("New Password", text: $password)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    } else {
                        SecureField("New Password", text: $password)
                    }
                }
                .textContentType(.newPassword)
                .submitLabel(.done)
                .focused($focused)
                .onSubmit(save)
                .accessibilityLabel("New Password")
                Button {
                    showPassword.toggle()
                    focused = true
                } label: {
                    Image(icon: showPassword ? "eye.slash" : "eye")
                        .foregroundStyle(.secondary)
                        .frame(width: Design.Create.pillHeight - Design.Space.xl, height: Design.Create.pillHeight - Design.Space.xl)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(showPassword ? "Hide Password" : "Show Password")
            }
            .padding(.leading, Design.Create.pillLeading)
            .padding(.trailing, Design.Create.pillTrailing)
            .frame(height: Design.Create.pillHeight)
            .glassEffect(.regular, in: .capsule)
            HStack(spacing: Design.Space.xs) {
                Image(icon: rule.met ? "checkmark.circle.fill" : "circle")
                Text(rule.hint)
            }
            .font(.footnote)
            .foregroundStyle(rule.met ? .primary : .secondary)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Password needs at least \(PasswordRule.shortest) characters")
            .accessibilityValue(rule.met ? "Done" : rule.hint)
            Button(action: save) {
                Text(busy ? "Saving…" : "Save Password").frame(maxWidth: .infinity)
            }
            .buttonStyle(.glassPill)
            .disabled(busy || !rule.met)
        }
        .padding(Design.Space.xxxl)
        .onAppear { focused = true }
    }

    private func save() {
        guard !busy, PasswordRule.state(password).met else { return }
        busy = true
        Task {
            defer { busy = false }
            do {
                try await service.setPassword(password)
                Toast.show("Password changed.", icon: "checkmark.circle.fill")
            } catch {
                if let problem = CreateService.problem(for: error, mode: .newPassword) { Toast.show(problem.message) }
            }
        }
    }
}

/// The email code (6 to 10 digits): boxes over the system number pad (one-time-code
/// content type, so iOS offers the code from Mail/Messages above the keys).
private struct CodeSheet: View {
    let title: String
    let email: String
    let busy: Bool
    let onCode: (String) -> Void
    let onChangeEmail: () -> Void
    @State private var code = ""
    @FocusState private var focused: Bool

    var body: some View {
        let shown = EmailCode.digits(in: code)
        VStack(spacing: Design.Space.xl) {
            Text(title).font(.largeTitle.bold())
                .accessibilityAddTraits(.isHeader)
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
                            .glassEffect(.regular, in: .rect(cornerRadius: Design.Corner.card, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: Design.Corner.card, style: .continuous)
                                .stroke(i == chars.count && focused ? ModSettings.accent : .clear, lineWidth: 2))
                    }
                }
                .allowsHitTesting(false)
            }
            .contentShape(Rectangle())
            .onTapGesture { focused = true }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Code, \(shown.count) digits entered")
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

/// Rows of placeholder album squares drifting left and right (sign-in backdrop).
private struct ArtMarquee: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var onScreen = false
    @State private var clock = PausingClock()
    private let size: CGFloat = Design.Create.artMarqueeSide
    private let gap: CGFloat = Design.Space.ml

    private var moving: Bool { onScreen && scenePhase == .active && !reduceMotion }

    var body: some View {
        TimelineView(.animation(paused: !moving)) { timeline in
            let t = clock.time(at: timeline.date.timeIntervalSinceReferenceDate)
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
        .onAppear { onScreen = true }
        .onDisappear { onScreen = false }
        .onChange(of: moving, initial: true) { _, on in
            clock.run(on, at: Date.now.timeIntervalSinceReferenceDate)
        }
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
        RoundedRectangle(cornerRadius: Design.Corner.card, style: .continuous)
            .fill(Self.palette[((seed * 7) % n + n) % n])
            .overlay(Image(icon: "music.note").font(.title).foregroundStyle(.white.opacity(0.55)))
    }
}

/// Signed in: your drops as Library → Playlists' tile grid (same columns,
/// margins and type); New Drop floats above the music bar. Account actions sit top-left.
private struct CreateDropsView: View {
    var inSheet = false
    @ObservedObject private var service = CreateService.shared
    @State private var drops: [CreateService.Drop] = []
    @State private var error: Notice?
    @State private var naming = false
    @State private var newTitle = ""
    @State private var confirmDelete = false
    @ObservedObject private var avatar = OwnAvatar.shared
    @State private var pickingPhoto = false
    @State private var pickedPhoto: PhotosPickerItem?
    @State private var zoomGrid = AlbumZoomGrid()
    @State private var pushed: CreateService.Drop?

    private let columns: [GridItem] = [
        GridItem(.fixed(169), spacing: Design.Space.l, alignment: .leading),
        GridItem(.fixed(169), spacing: Design.Space.l, alignment: .leading),
    ]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: Design.Create.dropTileBottom) {
                ForEach(drops) { drop in
                    dropCell(drop)
                        .contentShape(Rectangle())
                        .onTapGesture { open(drop) }
                        .accessibilityAddTraits(.isButton)
                }
            }
            .padding(.horizontal, Design.Create.dropsSide)
            .padding(.top, Design.Create.dropsTop)
        }
        .modifier(CreateBottomButtons(inSheet: inSheet, run: run))
        .toast($error)
        .fadingTitleBar("Create") { _ in accountMenu }
        .hidesToolbarBackground()
        .navigationDestination(item: $pushed) { drop in
            dropPage(drop)
        }
        .albumZoomProbe(zoomGrid)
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

    private var accountMenu: some View {
        TopBarMenu(systemName: "person.fill", label: "Account") {
            if let email = service.session?.email { Label(email, menuIcon: "envelope.fill") }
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

    private func run(_ action: CreateAction) {
        switch action {
        case .newDrop:
            newTitle = ""
            naming = true
        }
    }

    private func removePhoto() {
        Task {
            await avatar.remove()
            if avatar.failed { error = "Couldn't remove your photo." }
        }
    }

    private func dropPage(_ drop: CreateService.Drop) -> CreateDropView {
        CreateDropView(drop: drop) { renamed in
            if let i = drops.firstIndex(where: { $0.id == drop.id }) { drops[i].title = renamed }
        }
    }

    private func open(_ drop: CreateService.Drop) {
        guard zoomGrid.canCover else { pushed = drop; return }
        zoomGrid.open(id: "create-drop-" + drop.id, title: drop.title, page: dropPage(drop))
    }

    private func dropCell(_ drop: CreateService.Drop) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ArtworkView(url: nil, size: Design.Create.dropTileSize)
                .albumZoomAnchor(id: "create-drop-" + drop.id, in: zoomGrid, side: Design.Create.dropTileSize)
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
    }

    private func load() async {
        do { drops = try await service.drops(); error = nil } catch { self.error = Notice.error(error) }
    }

    private func create() async {
        let title = newTitle.trimmingCharacters(in: .whitespaces)
        guard !title.isEmpty else { return }
        do { drops.insert(try await service.createDrop(title: title), at: 0) }
        catch { self.error = Notice.error(error) }
    }

    private func deleteAccount() async {
        do { try await service.deleteAccount() } catch { self.error = Notice.error(error) }
    }
}

extension DropUpload {
    static let types: [UTType] = [.mp3, .mpeg4Audio, .wav, .aiff, UTType("public.aac-audio") ?? .audio, UTType("org.xiph.flac") ?? .audio]
}

/// A drop is shown the way a playlist is: the album screen fed through
/// AlbumPresentation, with Upload and Rename in its … menu.
private struct CreateDropView: View {
    let drop: CreateService.Drop
    let onRename: (String) -> Void
    @ObservedObject private var player = MusicBackend.shared.player
    @State private var title: String
    @State private var tracks: [CreateService.Track] = []
    @State private var error: Notice?
    @State private var uploading = 0
    @State private var editing = false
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
                StartPlayback.song(items[index], in: items)
            },
            menuActions: [
                AlbumMenuAction(title: "Upload Tracks", icon: "plus", action: pickFiles),
                AlbumMenuAction(title: "Edit", icon: "pencil") { editing = true },
            ],
            onReportSong: { song in
                // sourceID is "create.<track id>" (see mediaItem)
                reporting = tracks.first { "create.\($0.id)" == song.sourceID }
            },
            activeSourceID: player.currentTrack?.id,
            activeIsPlaying: player.isPlaying,
            onShareAlbum: share,
            editCart: AlbumEditCart(onEdit: { editing = true }, onArtwork: {}, onUpload: pickFiles)
        )
        .safeAreaInset(edge: .top) {
            if uploading > 0 {
                HStack(spacing: Design.Space.m) {
                    ProgressView()
                    Text("Uploading \(uploading)…")
                }
                .font(.footnote)
                .padding(.vertical, Design.Space.s)
                .frame(maxWidth: .infinity)
                .background(.bar)
            }
        }
        .toast($error)
        .sheet(isPresented: $editing) {
            EditDropSheet(title: title, songCount: tracks.count, onUpload: pickFiles) { new in
                Task { await rename(to: new) }
            }
            .fittedSheetHeights()
        }
        .sheet(item: $reporting) { ReportSheet(track: $0) }
        .task { await load() }
    }

    private func start(_ items: [MediaItem], shuffled: Bool) {
        StartPlayback.album(items, shuffled: shuffled)
    }

    private func load() async {
        do { tracks = try await CreateService.shared.tracks(in: drop.id); error = nil }
        catch { self.error = Notice.error(error) }
    }

    private func share() {
        let artist = tracks.compactMap(\.artist_text).first ?? "Me"
        ShareKit.present([ShareText.album(title, artist, trackTitles: tracks.map(\.title))])
    }

    private func rename(to draft: String) async {
        let new = draft.trimmingCharacters(in: .whitespaces)
        guard !new.isEmpty, new != title else { return }
        do {
            try await CreateService.shared.renameDrop(drop.id, to: new)
            title = new
            onRename(new)
        } catch { self.error = Notice.error(error) }
    }

    private func pickFiles() {
        FilePicker.present(types: DropUpload.types, multiple: true) { urls in
            Task { await upload(urls) }
        }
    }

    private func upload(_ urls: [URL]) async {
        uploading += urls.count
        error = nil
        let failure = await DropUpload.send(urls) { url in
            defer { uploading -= 1 }
            try await CreateService.shared.upload(fileAt: url, to: drop.id)
        }
        await load()
        if let failure { error = failure }
    }
}

private struct EditDropSheet: View {
    @State var title: String
    let songCount: Int
    let onUpload: () -> Void
    let onSave: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        SheetBottomStack {
            List {
                Section {
                    TextField("Title", text: $title)
                } header: {
                    Text("Title")
                } footer: {
                    Text(songCount == 0 ? "No songs yet" : "\(songCount) \(songCount == 1 ? "song" : "songs")")
                }
            }
            .listBoxGap()
            .scrollDisabled(true)
        } footer: {
            HStack(spacing: Design.Space.m) {
                Button("Upload Tracks") {
                    dismiss()
                    onUpload()
                }
                .buttonStyle(.glassPill)
                Button("Save") {
                    onSave(title)
                    dismiss()
                }
                .buttonStyle(.glassPill)
                .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
    }
}

private struct CreateBottomButtons: ViewModifier {
    let inSheet: Bool
    let run: (CreateAction) -> Void

    func body(content: Content) -> some View {
        if inSheet {
            SheetBottomStack {
                content
            } footer: {
                HStack(spacing: Design.Space.m) {
                    ForEach(CreateAction.allCases) { action in
                        Button(action.title) { run(action) }
                            .buttonStyle(.glassPill)
                    }
                }
            }
        } else {
            content.floatingHalfUniversalButton(CreateAction.newDrop.title) { run(.newDrop) }
        }
    }
}

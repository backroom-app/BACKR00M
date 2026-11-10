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
    @State private var showEmail = false
    @State private var sheetSide: CGFloat = 370

    var body: some View {
        ZStack {
            ArtMarquee().ignoresSafeArea()
            ScreenVignette()
            VStack(spacing: 14) {
                Text("Create").font(.largeTitle.bold())
                Text("Upload your own tracks and play them anywhere.")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 10)
                // Apple sign-in waits for the paid developer account.
                Button {} label: {
                    Label(signingIn ? "Sign in with Apple" : "Sign up with Apple", systemImage: "apple.logo")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.glassProminent)
                .tint(.white)
                .foregroundStyle(.black)
                Button { showEmail = true } label: {
                    Label(signingIn ? "Sign in with Email" : "Sign up with Email", systemImage: "envelope.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.glass)
                if let error = service.callbackError {
                    Text(error).font(.footnote).foregroundStyle(.red).multilineTextAlignment(.center)
                }
                Button { signingIn.toggle() } label: {
                    (Text(signingIn ? "Don't have an account? " : "Already have an account? ")
                        .foregroundStyle(.secondary)
                     + Text(signingIn ? "Sign Up" : "Sign In").bold()
                        .foregroundStyle(ModSettings.storedAccent()))
                        .font(.footnote)
                }
                .buttonStyle(.plain)
                .padding(.top, 6)
            }
            .controlSize(.large)
            .buttonBorderShape(.capsule)
            .frame(maxWidth: 360)
            .padding(.horizontal, 24)
        }
        .sheet(isPresented: $showEmail) {
            EmailCodeSheet(signingIn: signingIn)
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { sheetSide = $0 }
                .presentationDetents([.height(sheetSide)])
                .presentationBackground { Rectangle().fill(.clear).glassEffect(.regular, in: .rect) }
        }
    }
}

/// Email, then the 6-digit code — for sign-up and sign-in alike.
private struct EmailCodeSheet: View {
    let signingIn: Bool
    @ObservedObject private var service = CreateService.shared
    @Environment(\.dismiss) private var dismiss
    @State private var email = CreateService.shared.savedEmail.isEmpty ? Self.pseudoEmail : CreateService.shared.savedEmail
    @State private var codeStep = false
    @State private var busy = false
    @State private var error: String?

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
        VStack(spacing: 12) {
            if codeStep {
                Text("We sent a code to \(email)").font(.subheadline).foregroundStyle(.secondary)
                CodePad { verify($0) }
                    .disabled(busy)
                Button("Use a different email") { codeStep = false; error = nil }
                    .font(.footnote.weight(.semibold))
                    .buttonStyle(.glassProminent)
                    .buttonBorderShape(.capsule)
                    .tint(.white)
                    .foregroundStyle(.black)
            } else {
                Text(signingIn ? "Sign in with Email" : "Sign up with Email").font(.title3.bold())
                TextField("Email", text: $email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textFieldStyle(.roundedBorder)
                Button { send() } label: {
                    Text("Continue").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .controlSize(.large)
                .disabled(busy || !email.contains("@"))
            }
            if let error {
                Text(error).font(.footnote).foregroundStyle(.red).multilineTextAlignment(.center)
            }
        }
        .padding(16)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    private var address: String { email.trimmingCharacters(in: .whitespaces) }

    private func send() {
        if Self.pseudo { codeStep = true; return }
        run {
            try await service.sendCode(to: address, create: !signingIn)
            codeStep = true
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
            dismiss()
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

/// Edges fade into the background along the display's own rounded corners
/// (private `_displayCornerRadius`, so it matches every iPhone's screen).
private struct ScreenVignette: View {
    private let radius = (UIScreen.main.value(forKey: "_displayCornerRadius") as? CGFloat) ?? 47

    var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .strokeBorder(Color(.systemBackground), lineWidth: 70)
            .blur(radius: 40)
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
    var body: some View {
        let h = Double(((seed * 37) % 100 + 100) % 100) / 100
        RoundedRectangle(cornerRadius: 12)
            .fill(LinearGradient(colors: [Color(hue: h, saturation: 0.55, brightness: 0.85),
                                          Color(hue: (h + 0.12).truncatingRemainder(dividingBy: 1),
                                                saturation: 0.7, brightness: 0.55)],
                                 startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay(Image(systemName: "music.note").font(.title).foregroundStyle(.white.opacity(0.55)))
    }
}

/// Six digit boxes over a glass phone keypad. Calls `onComplete` as soon as
/// the sixth digit lands, then clears so a wrong code can be retyped.
private struct CodePad: View {
    let onComplete: (String) -> Void
    @State private var digits = ""

    private let keys = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", "⌫"]

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                ForEach(0..<6, id: \.self) { i in
                    let ch = i < digits.count ? String(digits[digits.index(digits.startIndex, offsetBy: i)]) : ""
                    Text(ch)
                        .font(.title2.monospacedDigit().weight(.semibold))
                        .frame(width: 36, height: 42)
                        .glassEffect(.regular.tint(i == digits.count ? .accentColor.opacity(0.35) : .clear),
                                     in: .rect(cornerRadius: 10))
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Code, \(digits.count) of 6 digits entered")
            Grid(horizontalSpacing: 20, verticalSpacing: 6) {
                ForEach(0..<4, id: \.self) { row in
                    GridRow {
                        ForEach(0..<3, id: \.self) { col in key(keys[row * 3 + col]) }
                    }
                }
            }
        }
        .frame(width: 290)
    }

    @ViewBuilder private func key(_ label: String) -> some View {
        if label.isEmpty {
            Color.clear.frame(width: 46, height: 46)
        } else {
            Button {
                if label == "⌫" { if !digits.isEmpty { digits.removeLast() } ; return }
                guard digits.count < 6 else { return }
                digits.append(label)
                if digits.count == 6 { let code = digits; digits = ""; onComplete(code) }
            } label: {
                Group {
                    if label == "⌫" { Image(systemName: "delete.left") } else { Text(label) }
                }
                .font(.title2.weight(.medium))
                .frame(width: 46, height: 46)
                .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .circle)
            .accessibilityLabel(label == "⌫" ? "Delete" : label)
        }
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

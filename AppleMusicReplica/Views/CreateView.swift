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
    @State private var email = ""
    @State private var password = ""
    @State private var code = ""
    @State private var linkSent = false
    @State private var busy = false
    @State private var error: String?

    var body: some View {
        Form {
            Section {
                TextField("Email", text: $email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                SecureField("Password", text: $password)
                    .textContentType(.password)
            } footer: {
                Text("Upload your own tracks and play them anywhere.")
            }
            Section {
                Button("Sign In") { run { try await service.signIn(email: $0, password: password) } }
                    .disabled(busy || email.isEmpty || password.isEmpty)
                Button("Create Account") { run { try await service.signUp(email: $0, password: password) } }
                    .disabled(busy || email.isEmpty || password.count < 6)
            }
            Section {
                Button("Email Me a Sign-In Link") {
                    run { try await service.sendCode(to: $0); linkSent = true }
                }
                .disabled(busy || email.isEmpty)
                if linkSent {
                    TextField("Or paste the email's link", text: $code)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Button("Sign In with Link") { run { try await service.verify(email: $0, code: code) } }
                        .disabled(busy || code.isEmpty)
                }
            } footer: {
                if linkSent { Text("Tap the link in the email on this phone. It opens the app signed in.") }
            }
            if let error = error ?? service.callbackError {
                Section { Text(error).foregroundStyle(.red) }
            }
        }
        .navigationTitle("Create")
    }

    private func run(_ action: @escaping (String) async throws -> Void) {
        busy = true; error = nil
        let address = email.trimmingCharacters(in: .whitespaces)
        Task {
            defer { busy = false }
            do { try await action(address) } catch {
                // Built-in mailer allows ~2 emails/hour: an earlier email's
                // link still works, so offer the paste box anyway.
                if error.localizedDescription.contains("(429)") {
                    linkSent = true
                    self.error = "Too many emails right now. Use a password, or paste the link from the last email."
                } else {
                    self.error = error.localizedDescription
                }
            }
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

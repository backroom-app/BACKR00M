import SwiftUI

// Placeholder-but-functional views over the backend. Ugly on purpose — these
// prove the backend (local library, catalog, playback, Last.fm) end to end and
// get replaced by the real design later.

// MARK: - Album detail (works for local albums AND catalog lookups)

struct AlbumSongsView: View {
    let title: String
    let artistName: String
    let artworkURL: URL?
    let tracks: [MediaItem]

    @ObservedObject private var player = MusicBackend.shared.player
    @State private var playbackError: String?

    var body: some View {
        List {
            Section {
                VStack(spacing: 8) {
                    ArtworkView(url: artworkURL, size: 220)
                    Text(title).font(.title3.bold()).foregroundStyle(.white)
                    Text(artistName).foregroundStyle(.secondary)
                    Button {
                        guard let first = tracks.first else { return }
                        play(first)
                    } label: {
                        Label("Play Album", systemImage: "play.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Palette.pillIcon)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            }
            .listRowBackground(Color.clear)

            Section("Tracks") {
                ForEach(Array(tracks.enumerated()), id: \.element.id) { index, track in
                    Button {
                        play(track)
                    } label: {
                        HStack(spacing: 12) {
                            Text("\(track.trackNumber ?? index + 1)")
                                .font(.callout)
                                .foregroundStyle(.secondary)
                                .frame(width: 28, alignment: .leading)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(track.title).foregroundStyle(.white)
                                if !track.artistName.isEmpty {
                                    Text(track.artistName).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Text(track.duration.map(Self.clock) ?? "")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                            Image(systemName: player.currentTrack?.id == track.id
                                  ? (player.isPlaying ? "speaker.wave.2.fill" : "speaker.fill")
                                  : "play")
                                .foregroundStyle(player.currentTrack?.id == track.id
                                                 ? Palette.pillIcon : .secondary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .navigationBarTitleDisplayMode(.inline)
        .alert("Playback failed", isPresented: Binding(
            get: { playbackError != nil },
            set: { if !$0 { playbackError = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(playbackError ?? "")
        }
    }

    private func play(_ track: MediaItem) {
        Task {
            do {
                try await player.play(track, queue: tracks)
            } catch {
                playbackError = (error as? PlaybackCoordinator.PlaybackError)?.reason
                    ?? error.localizedDescription
            }
        }
    }

    static func clock(_ seconds: TimeInterval) -> String {
        let total = Int(seconds.rounded())
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

struct LocalAlbumView: View {
    let album: LocalAlbum

    var body: some View {
        AlbumSongsView(title: album.title,
                       artistName: album.artistName,
                       artworkURL: album.artworkURL,
                       tracks: album.tracks)
    }
}

// MARK: - Square artwork with a dark placeholder

struct ArtworkView: View {
    let url: URL?
    let size: CGFloat

    var body: some View {
        Group {
            if let url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().aspectRatio(contentMode: .fill)
                    case .failure:
                        placeholder
                    default:
                        ZStack { placeholder; ProgressView() }
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.04))
    }

    private var placeholder: some View {
        RoundedRectangle(cornerRadius: size * 0.04)
            .fill(Palette.controlBackground)
            .overlay(Image(systemName: "music.note")
                .font(.system(size: size * 0.3))
                .foregroundStyle(.white.opacity(0.4)))
    }
}

// MARK: - Last.fm settings (credentials set by the user, persisted)

struct BackendSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var settings = LastFMSettings.shared
    @ObservedObject private var scrobbles = MusicBackend.shared.scrobbleService

    @State private var username = ""
    @State private var password = ""
    @State private var message: String?
    @State private var busy = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("API key", text: $settings.apiKey)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("Shared secret", text: $settings.apiSecret)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } header: {
                    Text("Last.fm API credentials")
                } footer: {
                    Text("Saved automatically and kept across launches. Get them at last.fm/api/account.")
                }

                Section("Account") {
                    if let username = scrobbles.username {
                        LabeledContent("Connected as", value: username)
                        Button("Sign out", role: .destructive) {
                            Task {
                                await LastFMClient().signOut()
                                message = "Signed out."
                            }
                        }
                    } else {
                        TextField("Last.fm username", text: $username)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        SecureField("Last.fm password", text: $password)
                        Button(busy ? "Connecting…" : "Connect") {
                            connect()
                        }
                        .disabled(!settings.isConfigured || busy)
                        if !settings.isConfigured {
                            Text("Fill in the API credentials above first.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section("Scrobbling") {
                    LabeledContent("Scrobbles waiting to send", value: "\(scrobbles.pendingCount)")
                    Button("Send pending scrobbles now") {
                        Task { await scrobbles.flushCache() }
                    }
                    .disabled(!scrobbles.isAuthenticated || scrobbles.pendingCount == 0)
                    if let lastError = scrobbles.lastError {
                        Text(lastError).font(.footnote).foregroundStyle(.orange)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .alert("Last.fm", isPresented: Binding(
                get: { message != nil },
                set: { if !$0 { message = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(message ?? "")
            }
        }
        .preferredColorScheme(.dark)
    }

    private func connect() {
        guard !username.isEmpty, !password.isEmpty else { return }
        busy = true
        message = nil
        Task {
            defer { busy = false }
            do {
                let session = try await LastFMClient().authenticate(username: username, password: password)
                message = "Connected as \(session.username)."
                password = ""
            } catch {
                message = error.localizedDescription
            }
        }
    }
}

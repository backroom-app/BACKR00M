import SwiftUI
import UniformTypeIdentifiers

/// Sheet allowing the user to attach lyrics to `track` via:
/// 1. Importing a `.lrc`, `.ttml`, or `.txt` file from Files
/// 2. Pasting LRC / TTML / Plain lyrics text
/// 3. Manually searching LRCLIB + QQ Music with custom Title / Artist fields
struct AttachLyricsSheet: View {
    let track: MediaItem
    let onAttached: (Lyrics) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var pastedText = ""
    @State private var searchTitle: String
    @State private var searchArtist: String
    @State private var searchResults: [Lyrics] = []
    @State private var isSearching = false
    @State private var showFileImporter = false
    @State private var errorMessage: String?

    init(track: MediaItem, onAttached: @escaping (Lyrics) -> Void) {
        self.track = track
        self.onAttached = onAttached
        _searchTitle = State(initialValue: track.title)
        _searchArtist = State(initialValue: track.artistName)
    }

    var body: some View {
        NavigationStack {
            Form {
                ListActionSection(header: "From File",
                                  footer: "Imports and pins the lyrics to “\(track.title)”, and saves an offline sidecar copy.") {
                    Button {
                        showFileImporter = true
                    } label: {
                        Label("Import .lrc / .ttml / .txt File…", icon: "doc.badge.plus")
                    }
                    .buttonStyle(.glassPill)
                }

                Section {
                    TextField("Song Title", text: $searchTitle)
                    TextField("Artist", text: $searchArtist)
                } header: {
                    Text("Manual Online Search")
                }

                ListActionSection(footer: "Useful when an unreleased or renamed track needs lyrics from a different title/artist spelling.") {
                    Button {
                        runManualSearch()
                    } label: {
                        HStack {
                            Text(isSearching ? "Searching…" : "Search Lyrics")
                            if isSearching {
                                Spacer()
                            }
                        }
                    }
                    .buttonStyle(.glassPill)
                    .disabled(isSearching || searchTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                }

                if !searchResults.isEmpty {
                    Section {
                        ForEach(Array(searchResults.enumerated()), id: \.offset) { _, candidate in
                            Button {
                                attach(candidate)
                            } label: {
                                VStack(alignment: .leading, spacing: Design.Space.xs) {
                                    HStack {
                                        Text(candidate.source.isEmpty ? "Match" : candidate.source)
                                            .font(.footnote.weight(.semibold))
                                            .foregroundStyle(.white)
                                        Text(candidate.isWordSynced ? "• Word-Synced" : (candidate.isSynced ? "• Time-Synced" : "• Plain"))
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                        Spacer()
                                        Text("\(candidate.lines.count) lines")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    // Three preview lines, all visible: the first
                                    // is usually a credits line, so clamping to
                                    // fewer hides the actual lyrics behind it.
                                    Text(candidate.lines.prefix(3).map(\.text).joined(separator: " / "))
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.8))
                                        .lineLimit(3)
                                }
                            }
                        }
                    }
                }

                Section {
                    TextEditor(text: $pastedText)
                        .frame(minHeight: Design.Lyrics.attachLyricsEditorMinHeight)
                        .font(.system(size: Design.TextSize.footnote, design: .monospaced))
                } header: {
                    Text("Paste LRC / TTML / Plain Text")
                }

                ListActionSection {
                    HStack(spacing: Design.Space.m) {
                        Button("Paste from Clipboard") {
                            if let clip = UIPasteboard.general.string {
                                pastedText = clip
                            }
                        }
                        .buttonStyle(.glassPill)
                        Button("Save Pasted Lyrics") {
                            if let parsed = LyricsService.parseUserAttachedText(pastedText, sourceLabel: "Attached") {
                                attach(parsed)
                            } else {
                                errorMessage = "Couldn't parse any lyric lines from the text."
                            }
                        }
                        .buttonStyle(.glassPill)
                        .disabled(pastedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.orange)
                    }
                }
            }
            .listBoxGap()
            .scrollContentBackground(.hidden)   // let the sheet's glass show through
            .navigationTitle("Attach Lyrics")
            .navigationBarTitleDisplayMode(.inline)
            .hidesToolbarBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .fileImporter(
                isPresented: $showFileImporter,
                allowedContentTypes: [
                    .plainText,
                    .xml,
                    UTType(filenameExtension: "lrc") ?? .plainText,
                    UTType(filenameExtension: "ttml") ?? .xml,
                ],
                allowsMultipleSelection: false
            ) { result in
                handleFileImport(result)
            }
        }
        .tint(.white)
        .preferredColorScheme(.dark)
        // Half the screen by default (drag up for full), Liquid Glass behind it.
        .sheetHeights([.medium, .large])
        .glassPresentationBackground()
    }

    private func runManualSearch() {
        isSearching = true
        errorMessage = nil
        Task {
            do {
                let hits = try await LyricsService.manualSearch(
                    title: searchTitle.trimmingCharacters(in: .whitespaces),
                    artist: searchArtist.trimmingCharacters(in: .whitespaces),
                    duration: track.duration
                )
                searchResults = hits
                if hits.isEmpty {
                    errorMessage = "No lyrics found for “\(searchTitle)”."
                }
            } catch {
                searchResults = []
                errorMessage = "Couldn't load lyrics."
            }
            isSearching = false
        }
    }

    private func handleFileImport(_ result: Result<[URL], any Error>) {
        guard case .success(let urls) = result, let url = urls.first else { return }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let text = try? String(contentsOf: url, encoding: .utf8),
              let parsed = LyricsService.parseUserAttachedText(text, sourceLabel: "File") else {
            errorMessage = "Could not read or parse the selected lyrics file."
            return
        }
        attach(parsed)
    }

    private func attach(_ sheet: Lyrics) {
        LyricsService.setLyricOverride(sheet, for: track)
        onAttached(sheet)
        dismiss()
    }
}

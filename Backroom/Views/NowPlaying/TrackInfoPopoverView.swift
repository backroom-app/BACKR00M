import SwiftUI

// MARK: - D5: Track Technical Info & Audio Specs Popover

struct TrackInfoPopoverView: View {
    @State private var tracks: [MediaItem]

    init(track: MediaItem, in list: [MediaItem] = []) {
        let tracks = list.contains(track) ? list : [track]
        _tracks = State(initialValue: tracks)
        _page = State(initialValue: tracks.firstIndex(of: track) ?? 0)
    }

    @State private var page: Int
    @State private var specsArrived = 0
    @State private var isEditing = false
    @State private var editTitle = ""
    @State private var editArtist = ""
    @State private var editAlbum = ""
    @State private var editGenre = ""
    @State private var editYear = ""

    var body: some View {
        NavigationStack {
            SwipePager(count: tracks.count, page: $page, enabled: !isEditing) { index in
                let track = tracks[index]
                TrackInfoBody(
                    track: track,
                    specs: specs(for: track, after: specsArrived),
                    isEditing: .constant(isEditing && index == page),
                    editTitle: $editTitle,
                    editArtist: $editArtist,
                    editAlbum: $editAlbum,
                    editGenre: $editGenre,
                    editYear: $editYear,
                    onSaveEdits: saveEdits
                )
                .task(id: AudioSpecs.key(for: track)) {
                    guard AudioSpecs.cached(for: track) == nil else { return }
                    await AudioSpecs.load(for: track)
                    specsArrived += 1
                }
            }
            .navigationTitle(tracks[page].title)
            .navigationBarTitleDisplayMode(.inline)
            .hidesToolbarBackground()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    if isEditing {
                        Button("Save") {
                            saveEdits()
                            isEditing = false
                        }
                        .foregroundStyle(.white)
                    } else {
                        Button("Edit") { beginEditing() }
                            .foregroundStyle(.white)
                    }
                }
            }
        }
        .tint(nil)
        .frame(idealWidth: Design.NowPlaying.audioSpecsWidth, idealHeight: Design.NowPlaying.audioSpecsHeight)
        .preferredColorScheme(.dark)
    }

    private func beginEditing() {
        let track = tracks[page]
        editTitle = track.title
        editArtist = track.artistName
        editAlbum = track.albumTitle ?? ""
        editGenre = track.genre ?? ""
        editYear = track.year.map(String.init) ?? ""
        isEditing = true
    }

    private func saveEdits() {
        let track = tracks[page]
        var ov = LibraryState.shared.override(for: track) ?? DatabaseStore.TagOverride()
        ov.title = editTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        ov.artistName = editArtist.trimmingCharacters(in: .whitespacesAndNewlines)
        ov.albumTitle = editAlbum.trimmingCharacters(in: .whitespacesAndNewlines)
        ov.genre = editGenre.trimmingCharacters(in: .whitespacesAndNewlines)
        ov.year = Int(editYear.trimmingCharacters(in: .whitespacesAndNewlines))
        LibraryState.shared.apply(.tags([track.id: ov]))
        tracks[page] = LibraryState.shared.song(track.id) ?? track
    }

    private func specs(for track: MediaItem, after arrivals: Int) -> AudioSpecs {
        AudioSpecs.cached(for: track) ?? AudioSpecs()
    }
}

private struct TrackInfoBody: View {
    typealias Specs = AudioSpecs
    let track: MediaItem
    let specs: Specs
    @Binding var isEditing: Bool
    @Binding var editTitle: String
    @Binding var editArtist: String
    @Binding var editAlbum: String
    @Binding var editGenre: String
    @Binding var editYear: String
    let onSaveEdits: () -> Void

    var body: some View {
        List {
            Section("Track") {
                if isEditing {
                    LabeledContent("Title") {
                        TextField("Title", text: $editTitle)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Artist") {
                        TextField("Artist", text: $editArtist)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Album") {
                        TextField("Album", text: $editAlbum)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Genre") {
                        TextField("Genre", text: $editGenre)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Year") {
                        TextField("Year", text: $editYear)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                } else {
                    LabeledContent("Title", value: track.title)
                    LabeledContent("Artist", value: track.displayArtist)
                    if let album = track.albumTitle {
                        LabeledContent("Album", value: album)
                    }
                    if let genre = track.genre {
                        LabeledContent("Genre", value: genre)
                    }
                    if let year = track.year {
                        LabeledContent("Year", value: String(year))
                    }
                    LabeledContent("Source", value: specs.source ?? track.sourceLabel)
                }
            }

            Section("Audio Signal & Format") {
                LabeledContent("Codec / Container", value: specs.formatName)
                if let sr = specs.sampleRateHz, sr > 0 {
                    LabeledContent("Sample Rate", value: String(format: "%.1f kHz", sr / 1000.0))
                }
                if let depth = specs.bitDepth, depth > 0 {
                    LabeledContent("Bit Depth", value: "\(depth)-bit")
                }
                if let ch = specs.channels, ch > 0 {
                    LabeledContent("Channels", value: ch == 1 ? "Mono (1)" : (ch == 2 ? "Stereo (2)" : "\(ch) ch"))
                }
                if let kbps = specs.estimatedBitrateKbps, kbps > 0 {
                    LabeledContent("Bitrate", value: "\(kbps) kbps")
                }
                if let size = specs.fileSizeBytes, size > 0 {
                    LabeledContent("File Size", value: ByteCountFormatter.string(fromByteCount: size, countStyle: .file))
                }
            }

            if specs.rmsDB != nil || specs.peakDB != nil {
                Section("Loudness & Dynamics") {
                    if let peak = specs.peakDB {
                        LabeledContent("True Peak", value: String(format: "%+.1f dBFS", peak))
                    }
                    if let rms = specs.rmsDB {
                        LabeledContent("Average RMS", value: String(format: "%+.1f dBFS", rms))
                    }
                }
            }

            if let path = specs.filePath {
                Section("File Location") {
                    Text(path)
                        .font(.system(size: Design.TextSize.caption2, design: .monospaced))
                        .foregroundStyle(.secondary)
                        .textSelection(.enabled)
                }
            }
        }
        .listBoxGap()
    }
}

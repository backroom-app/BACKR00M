import AVFoundation
import CoreMedia
import SwiftUI

// MARK: - D5: Track Technical Info & Audio Specs Popover

struct TrackInfoPopoverView: View {
    @State private var tracks: [MediaItem]

    init(track: MediaItem, in list: [MediaItem] = []) {
        let tracks = list.contains(track) ? list : [track]
        _tracks = State(initialValue: tracks)
        _page = State(initialValue: tracks.firstIndex(of: track) ?? 0)
    }

    struct AudioSpecs: Sendable {
        var formatName: String = "—"
        var sampleRateHz: Double?
        var bitDepth: Int?
        var channels: Int?
        var fileSizeBytes: Int64?
        var estimatedBitrateKbps: Int?
        var peakDB: Float?
        var rmsDB: Float?
        var filePath: String?
    }

    @State private var page: Int
    @State private var specsByID: [MediaItem.ID: AudioSpecs] = [:]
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
                    specs: specsByID[track.id] ?? AudioSpecs(),
                    isEditing: .constant(isEditing && index == page),
                    editTitle: $editTitle,
                    editArtist: $editArtist,
                    editAlbum: $editAlbum,
                    editGenre: $editGenre,
                    editYear: $editYear,
                    onSaveEdits: saveEdits
                )
                .task(id: track.id) {
                    guard specsByID[track.id] == nil else { return }
                    specsByID[track.id] = await Self.inspect(track)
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
                        .fontWeight(.semibold)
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

    /// Metadata edits write a `TagOverride` (non-destructive, keyed by file
    /// path or item id) and refresh the library, so local rows regroup
    /// immediately and streamed rows keep their corrections too.
    private func saveEdits() {
        // Capture the field values now — the write + regroup run off-main
        // so Save lands instantly instead of hitching on them.
        let title = editTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let artist = editArtist.trimmingCharacters(in: .whitespacesAndNewlines)
        let album = editAlbum.trimmingCharacters(in: .whitespacesAndNewlines)
        let genre = editGenre.trimmingCharacters(in: .whitespacesAndNewlines)
        let year = Int(editYear.trimmingCharacters(in: .whitespacesAndNewlines))
        let track = tracks[page]
        tracks[page] = DatabaseStore.applyingFields(DatabaseStore.TagOverride(title: title, artistName: artist, albumTitle: album, genre: genre, year: year), to: track)
        Work.later(.userInitiated) {
            var ov = DatabaseStore.tagOverride(for: track) ?? DatabaseStore.TagOverride()
            ov.title = title
            ov.artistName = artist
            ov.albumTitle = album
            ov.genre = genre
            ov.year = year
            let edited = ov
            await MainActor.run { LibraryState.shared.apply(.tags([track.id: edited])) }
            await LibraryWriter.settled()
            await MediaLibrary.shared.refreshAfterTagEdit()
        }
    }

    static func inspect(_ track: MediaItem) async -> AudioSpecs {
        var out = AudioSpecs()
        switch track.source {
        case .localFile(let url):
            out.filePath = url.path
            out.formatName = url.pathExtension.uppercased()
            let vals = try? url.resourceValues(forKeys: [.fileSizeKey])
            if let fsize = vals?.fileSize {
                out.fileSizeBytes = Int64(fsize)
            }
            let asset = AVURLAsset(url: url)
            let dur = (try? await asset.load(.duration).seconds) ?? track.duration ?? 0
            if let fsize = out.fileSizeBytes, dur > 0.5 {
                out.estimatedBitrateKbps = Int((Double(fsize) * 8.0 / dur / 1000.0).rounded())
            }
            if let audioTrack = (try? await asset.loadTracks(withMediaType: .audio))?.first,
               let descs = try? await audioTrack.load(.formatDescriptions),
               let firstDesc = descs.first,
               let asbd = CMAudioFormatDescriptionGetStreamBasicDescription(firstDesc)?.pointee {
                out.sampleRateHz = asbd.mSampleRate
                out.channels = Int(asbd.mChannelsPerFrame)
                if asbd.mBitsPerChannel > 0 {
                    out.bitDepth = Int(asbd.mBitsPerChannel)
                }
            }
            if let env = await AudioEnvelope.load(url: url) {
                if env.rawPeak > 0 {
                    out.peakDB = 20.0 * log10(env.rawPeak)
                }
                if env.rawRMS > 0 {
                    out.rmsDB = 20.0 * log10(env.rawRMS)
                }
            }
        case .catalogTrack(let provider, _, let streamURL):
            out.formatName = "\(provider.uppercased()) Stream (\(streamURL.pathExtension.uppercased()))"
            out.filePath = streamURL.absoluteString
        case .moduleTrack(let moduleID, let trackID):
            out.formatName = "Module (\(moduleID))"
            out.filePath = trackID
        case .createTrack(let trackID):
            out.formatName = "Create upload"
            out.filePath = trackID
        }
        return out
    }
}

private struct TrackInfoBody: View {
    typealias Specs = TrackInfoPopoverView.AudioSpecs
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
                    LabeledContent("Source", value: track.sourceLabel)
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

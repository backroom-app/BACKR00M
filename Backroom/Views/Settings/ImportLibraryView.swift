import SwiftUI
import UniformTypeIdentifiers

struct ImportLibrarySheet: View {
    var body: some View {
        NavigationStack {
            ImportLibraryView()
        }
        .tint(nil)
        .fittedSheetHeights()
        .preferredColorScheme(.dark)
    }
}

struct ImportLibraryView: View {
    var body: some View {
        Form {
            ImportStatusSections()
            Section {
                ForEach(ImportService.allCases) { service in
                    PageLink { ImportServiceView(service: service) } label: {
                        Label {
                            Text(service.rawValue)
                        } icon: {
                            ImportServiceIcon(service: service)
                        }
                        .foregroundStyle(.white)
                    }
                }
            } footer: {
                Text("Your playlists and saved songs come over as Backroom playlists. Each song is matched through your streaming modules, top one first (Settings › Modules); songs already on your phone use your copy.")
            }
        }
        .listBoxGap()
        .contentMargins(.top, GlassField.inset - GlassField.listFirstBoxTop, for: .scrollContent)
        .contentMargins(.bottom, 0, for: .scrollContent)
        .navigationTitle("Import Library")
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
    }
}

private struct ImportServiceIcon: View {
    let service: ImportService
    @ObservedObject private var icons = ImportAppIcons.shared

    var body: some View {
        Group {
            if let url = icons.icons[service] {
                ArtworkView(url: url, size: Design.Settings.settingsIconTile, fit: .person)
            } else {
                Image(icon: "music.note.list")
            }
        }
        .task { await icons.load() }
    }
}

private struct ImportServiceView: View {
    let service: ImportService
    @ObservedObject private var importer = LibraryImporter.shared
    @State private var reading = false
    @State private var showWebSite = false
    @State private var showFallback = false

    private static let largestFile = 20_000_000

    var body: some View {
        Form {
            ImportStatusSections()
            Section("How") {
                ForEach(Array(service.steps.enumerated()), id: \.offset) { index, step in
                    Text("\(index + 1). \(step)")
                        .font(.subheadline)
                        .foregroundStyle(.white)
                }
            }
            ListActionSection {
                VStack(spacing: Design.Space.m) {
                    if service.readsPhone {
                        Button("Import from Music App") { importPhone() }
                            .buttonStyle(.universal)
                    }
                    if service.webSite != nil {
                        Button("Import from \(service.rawValue)") { showWebSite = true }
                            .buttonStyle(.universal)
                    }
                    if service.fallbackSite != nil {
                        Button("Use Exportify") { showFallback = true }
                            .buttonStyle(.universal)
                    }
                    if service.readsDeezerProfile {
                        Button("Paste Profile Link") { importDeezer() }
                            .buttonStyle(.universal)
                    }
                    if service.readsLink {
                        Button("Paste Playlist Link") { importLink() }
                            .buttonStyle(.universal)
                    }
                    if service.readsExportFile {
                        Button("Choose Export File") { chooseFiles() }
                            .buttonStyle(.universal)
                    }
                }
                .disabled(reading || importer.isWorking)
            }
        }
        .listBoxGap()
        .navigationTitle(service.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .sheet(isPresented: $showWebSite) {
            if let site = service.webSite { ExportifyImportSheet(site: site) { importer.start($0) } }
        }
        .sheet(isPresented: $showFallback) {
            if let site = service.fallbackSite { ExportifyImportSheet(site: site) { importer.start($0) } }
        }
    }

    private func importPhone() {
        reading = true
        Task {
            let lists = await importer.phoneLists()
            reading = false
            guard let lists else {
                Toast.show("Allow Backroom to see your Music library in iOS Settings › Apps › Backroom.")
                return
            }
            importer.start(lists)
        }
    }

    private func importDeezer() {
        guard let id = UIPasteboard.general.string.flatMap(DeezerProfile.userID) else {
            Toast.show("Copy your Deezer profile link first (Profile › Share › Copy Link).")
            return
        }
        reading = true
        Task {
            let lists = await DeezerClient.profile(id)
            reading = false
            guard let lists else {
                Toast.show("Couldn't read that profile. Only public playlists can be read.")
                return
            }
            importer.start(lists)
        }
    }

    private func importLink() {
        guard SpotifySettings.shared.basicAuthorization() != nil else {
            Toast.show(SpotifyImportProblem.noAppKey.notice)
            return
        }
        let pasted = UIPasteboard.general.string
        guard let id = pasted.flatMap(LibraryImportFile.spotifyPlaylistID) else {
            Toast.show(LibraryImportFile.spotifyLinkProblem(pasted))
            return
        }
        reading = true
        Task {
            let list = await SpotifyClient.shared.playlist(id)
            reading = false
            guard let list else {
                Toast.show(SpotifyClient.shared.lastError ?? "Couldn't read that playlist. Only public playlists can be read.")
                return
            }
            importer.start([list])
        }
    }

    private func chooseFiles() {
        FilePicker.present(types: [.commaSeparatedText, .tabSeparatedText, .json, .plainText], multiple: true) { urls in
            guard !urls.isEmpty else { return }
            reading = true
            Task {
                let limit = Self.largestFile
                let files = await Work.background(.userInitiated) {
                    urls.compactMap { url -> (name: String, data: Data)? in
                        let size = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
                        guard url.isFileURL, size <= limit, let data = try? Data(contentsOf: url) else { return nil }
                        return (url.lastPathComponent, data)
                    }
                }
                var lists: [ImportedList] = []
                for file in files {
                    if let text = LibraryImportFile.text(file.data), let read = await ImportModuleRead.readFile(name: file.name, text: text) {
                        lists += LibraryImportFile.clean(read)
                    } else {
                        lists += LibraryImportFile.lists(file.data, fileName: file.name)
                    }
                }
                reading = false
                importer.start(lists)
            }
        }
    }
}

private struct ImportStatusSections: View {
    @ObservedObject private var importer = LibraryImporter.shared

    private static let shownMisses = 100

    var body: some View {
        switch importer.phase {
        case .idle:
            EmptyView()
        case .working(let done, let total, let name, let until):
            Section {
                TimelineView(.periodic(from: .now, by: 1)) { moment in
                    Text(ImportPace.line(done: done, total: total, waitingFor: name, until: until, now: moment.date))
                        .foregroundStyle(.white)
                }
            } footer: {
                Text(until == nil
                     ? "You can leave this page; the import keeps going while Backroom is open."
                     : "The module asked Backroom to slow down. The import goes on by itself when the wait ends.")
            }
            ListActionSection {
                Button("Cancel Import") { importer.cancel() }
                    .buttonStyle(.universal)
            }
        case .stopped(let left, let reason):
            Section {
                Text(reason)
                    .foregroundStyle(.white)
            }
            if left > 0 {
                ListActionSection {
                    Button("Continue (\(left) left)") { importer.resume() }
                        .buttonStyle(.universal)
                }
            }
        case .finished(let summary):
            Section {
                Text("\(summary.lists == 1 ? "1 playlist" : "\(summary.lists) playlists") made · \(summary.found) of \(summary.total) songs found")
                    .foregroundStyle(.white)
            } footer: {
                if !summary.missed.isEmpty { Text("Not found by your modules:") }
            }
            if !summary.missed.isEmpty {
                Section {
                    ForEach(Array(summary.missed.prefix(Self.shownMisses).enumerated()), id: \.offset) { _, song in
                        VStack(alignment: .leading, spacing: Design.Space.xxs) {
                            Text(song.title).foregroundStyle(.white)
                            Text(song.artist).font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
    }
}

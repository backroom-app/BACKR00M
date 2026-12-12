import Foundation

var failures = 0
func expect(_ ok: Bool, _ what: String) {
    print(ok ? "ok: \(what)" : "FAIL: \(what)")
    if !ok { failures += 1 }
}

@MainActor func settle() async {
    for _ in 0..<2000 { await Task.yield() }
}

@MainActor func finished(_ library: DuplicateLibrary) async {
    let deadline = Date().addingTimeInterval(30)
    while library.looking {
        guard Date() < deadline else {
            expect(false, "the duplicate check finishes within 30 seconds")
            return
        }
        await Task.yield()
    }
    await settle()
}

@MainActor func run() async {
    let folder = URL(fileURLWithPath: CommandLine.arguments[1])
    DatabaseStore.folder = folder
    let items = ["flac", "mp3"].map { ext -> MediaItem in
        let url = folder.appendingPathComponent("song.\(ext)")
        try! Data(repeating: 0, count: 1000).write(to: url)
        return MediaItem(id: ext, title: "Song", artistName: "Artist", albumTitle: ext, albumArtistName: nil,
                         duration: 1, artworkURL: nil, source: .localFile(fileURL: url))
    }
    let media = MediaLibrary.shared
    media.albums = [LocalAlbum(tracks: items)]
    let duplicates = DuplicateLibrary.shared

    duplicates.refresh()
    await finished(duplicates)
    expect(duplicates.groups.count == 1, "a check started at launch finds duplicates once the library has loaded")

    media.holdsScan = true
    duplicates.refresh()
    await settle()
    duplicates.refresh()
    await settle()
    if !media.held.isEmpty { media.held.removeFirst().resume() }
    await settle()
    expect(duplicates.looking, "an older check finishing keeps the page looking while the newer one runs")
    media.holdsScan = false
    media.held.forEach { $0.resume() }
    media.held = []
    await settle()
    expect(!duplicates.looking, "the page stops looking when the newest check finishes")

    let flag = folder.appendingPathComponent("sample-duplicates-flag.txt")
    try! Data("1".utf8).write(to: flag)
    duplicates.offerShown = false
    duplicates.refresh()
    await finished(duplicates)
    expect(duplicates.groups.count == 3, "the sample switch shows sample songs")
    expect(!duplicates.offerShown, "opening the Duplicates page does not pop the launch sheet over it")
    duplicates.offerShown = true
    duplicates.archive([duplicates.groups[0].archive[0]])
    expect(duplicates.offerShown, "archiving one copy in Review keeps the launch sheet open")
    duplicates.keepBest()
    expect(!duplicates.offerShown, "Keep Best closes the launch sheet")
    duplicates.refresh(offering: true)
    await finished(duplicates)
    expect(duplicates.offerShown, "the launch check pops the sheet")
    let kept = duplicates.groups[1].archive[0]
    duplicates.keep(kept)
    duplicates.refresh()
    await finished(duplicates)
    duplicates.keepBest()
    expect(duplicates.groups.contains { $0.ids.contains(kept) }, "Keep Best leaves a copy swiped to keep, also after the page checks again")
    try! FileManager.default.removeItem(at: flag)
    duplicates.refresh()
    await finished(duplicates)
    duplicates.keepBest()
    expect(LibraryScanner.archivedIDs == ["mp3"], "after the sample switch is off, Keep Best archives real copies")

    func installed(_ install: String) -> [MediaItem] {
        ["flac", "mp3"].map { ext -> MediaItem in
            let documents = folder.appendingPathComponent("Containers/Data/Application/\(install)/Documents")
            try! FileManager.default.createDirectory(at: documents, withIntermediateDirectories: true)
            let url = documents.appendingPathComponent("kept.\(ext)")
            try! Data(repeating: 0, count: 1000).write(to: url)
            return MediaItem(id: "\(install).\(ext)", title: "Kept", artistName: "Artist", albumTitle: ext, albumArtistName: nil,
                             duration: 1, artworkURL: nil, source: .localFile(fileURL: url))
        }
    }
    media.albums = [LocalAlbum(tracks: installed("first"))]
    duplicates.refresh()
    await finished(duplicates)
    expect(duplicates.found.count == 1, "the extra copy is listed before it is swiped to keep")
    duplicates.keep("first.mp3")
    expect(duplicates.found.isEmpty, "a song with every extra copy kept is no longer listed")
    media.albums = [LocalAlbum(tracks: installed("second"))]
    let reopened = DuplicateLibrary()
    LibraryScanner.archivedIDs = []
    reopened.refresh(offering: true)
    await finished(reopened)
    expect(reopened.found.isEmpty, "a song swiped to keep stays kept after the app is installed and opened again")
    expect(!reopened.offerShown, "the launch sheet stays away when every extra copy was kept")
    reopened.keepBest()
    expect(LibraryScanner.archivedIDs.isEmpty, "Keep Best never removes a kept song after reopening")

    let twins = ["a", "b"].map { name -> MediaItem in
        let url = folder.appendingPathComponent("twin.\(name).mp3")
        try! Data(repeating: 0, count: 1000).write(to: url)
        return MediaItem(id: "twin.\(name)", title: "Twin", artistName: "Artist", albumTitle: name, albumArtistName: nil,
                         duration: 1, artworkURL: nil, source: .localFile(fileURL: url))
    }
    media.albums = [LocalAlbum(tracks: twins)]
    LibraryScanner.archivedIDs = []
    let fresh = DuplicateLibrary()
    fresh.refresh(offering: true)
    await finished(fresh)
    expect(LibraryScanner.archivedIDs.count == 1, "a copy identical in format and quality is archived without asking")
    expect(fresh.found.isEmpty && !fresh.offerShown, "no question is asked about an identical copy")
    exit(failures == 0 ? 0 : 1)
}

Task { @MainActor in await run() }
dispatchMain()

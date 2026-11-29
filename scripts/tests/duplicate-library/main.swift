import Foundation

var failures = 0
func expect(_ ok: Bool, _ what: String) {
    print(ok ? "ok: \(what)" : "FAIL: \(what)")
    if !ok { failures += 1 }
}

@MainActor func settle() async {
    for _ in 0..<2000 { await Task.yield() }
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
    await settle()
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
    await settle()
    expect(duplicates.groups.count == 3, "the sample switch shows sample songs")
    expect(!duplicates.offerShown, "opening the Duplicates page does not pop the launch sheet over it")
    duplicates.offerShown = true
    duplicates.archive([duplicates.groups[0].archive[0]])
    expect(duplicates.offerShown, "archiving one copy in Review keeps the launch sheet open")
    duplicates.keepBest()
    expect(!duplicates.offerShown, "Keep Best closes the launch sheet")
    duplicates.refresh(offering: true)
    await settle()
    expect(duplicates.offerShown, "the launch check pops the sheet")
    let kept = duplicates.groups[1].archive[0]
    duplicates.keep(kept)
    duplicates.refresh()
    await settle()
    duplicates.keepBest()
    expect(duplicates.groups.contains { $0.ids.contains(kept) }, "Keep Best leaves a copy swiped to keep, also after the page checks again")
    try! FileManager.default.removeItem(at: flag)
    duplicates.refresh()
    await settle()
    duplicates.keepBest()
    expect(LibraryScanner.archivedIDs == ["mp3"], "after the sample switch is off, Keep Best archives real copies")

    exit(failures == 0 ? 0 : 1)
}

Task { @MainActor in await run() }
dispatchMain()

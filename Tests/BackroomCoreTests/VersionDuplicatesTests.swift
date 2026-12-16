import Testing
@testable import BackroomCore

struct VersionDuplicatesTests {
    private let entries = [
        VersionDuplicates.Entry(albumID: "bully", albumTitle: "BULLY", trackID: "a1", key: "father|kanye"),
        VersionDuplicates.Entry(albumID: "bully-deluxe", albumTitle: "BULLY (Deluxe)", trackID: "b1", key: "father|kanye"),
        VersionDuplicates.Entry(albumID: "other", albumTitle: "Other Album", trackID: "c1", key: "father|kanye"),
        VersionDuplicates.Entry(albumID: "bully", albumTitle: "BULLY", trackID: "a2", key: "beauty|kanye"),
        VersionDuplicates.Entry(albumID: "bully-deluxe", albumTitle: "BULLY (Deluxe)", trackID: "b2", key: "beauty|kanye"),
        VersionDuplicates.Entry(albumID: "mix", albumTitle: "Mix", trackID: "m1", key: "loop|kanye"),
        VersionDuplicates.Entry(albumID: "mix", albumTitle: "Mix", trackID: "m2", key: "loop|kanye"),
    ]
    private let release = ["bully": 0, "bully-deluxe": 0, "other": 1]
    private let heard: Set<String> = ["a1|c1", "c1|a1"]

    @Test func copiesWhenEverythingSoundsTheSame() {
        let copies = VersionDuplicates.sameRecordings(entries, release: release, titleBefore: { $0 < $1 }, same: { _, _ in true }).copies
        #expect(copies["a2"]?.isEmpty ?? true, "a song only on the regular and deluxe of one album gets no warning")
        #expect(copies["b2"]?.isEmpty ?? true, "same song on the deluxe gets no warning")
        #expect(copies["a1"] == [.init(sourceID: "c1", albumTitle: "Other Album")], "a copy on a different album warns, naming only that album")
        #expect(copies["c1"]?.count == 2, "the other album lists both Bully copies")
        #expect(copies["m1"] == [], "a song twice in one album is marked")
    }

    @Test func copiesFollowTheSoundCheck() {
        let bySound = VersionDuplicates.sameRecordings(entries, release: release, titleBefore: { $0 < $1 },
                                                      same: { heard.contains("\($0)|\($1)") }).copies
        #expect(bySound["a1"] == [.init(sourceID: "c1", albumTitle: "Other Album")], "a copy the sound check confirms warns")
        #expect(bySound["c1"] == [.init(sourceID: "a1", albumTitle: "BULLY")], "only the copy that sounds the same is listed")
        #expect(bySound["m1"] == nil, "same name twice in one album but different sound gets no warning")
        #expect(VersionDuplicates.sameRecordings(entries, release: release, titleBefore: { $0 < $1 }, same: { _, _ in false }).copies.isEmpty,
                "names and tags alone never make a duplicate")
    }

    @Test func recordings() {
        let all = VersionDuplicates.recordings(entries, release: release, same: { _, _ in true }).map(Set.init)
        #expect(all.contains(["a1", "b1", "c1"]), "copies on other albums join one recording, carrying the deluxe copy along")
        #expect(all.contains(["m1", "m2"]), "a song twice in one album is one recording")
        #expect(!all.contains { $0.contains("a2") }, "a song only on the regular and deluxe is no duplicate")
        let confirmed = VersionDuplicates.recordings(entries, release: release, same: { heard.contains("\($0)|\($1)") }).map(Set.init)
        #expect(confirmed == [["a1", "c1"]], "only copies the sound check confirms form a recording")
    }

    @Test func albumsWithNoReleaseGroupAreDifferentReleases() {
        let loose = [
            VersionDuplicates.Entry(albumID: "x", albumTitle: "X", trackID: "x1", key: "song|artist"),
            VersionDuplicates.Entry(albumID: "y", albumTitle: "Y", trackID: "y1", key: "song|artist"),
        ]
        let copies = VersionDuplicates.sameRecordings(loose, release: [:], titleBefore: { $0 < $1 }, same: { _, _ in true }).copies
        #expect(copies["x1"] == [.init(sourceID: "y1", albumTitle: "Y")], "two albums with no release group are not one release")
        #expect(VersionDuplicates.recordings(loose, release: [:], same: { _, _ in true }).map(Set.init) == [["x1", "y1"]])
    }

    @Test func recordingsLinkedThroughAThirdAreOneAnswer() {
        let linked = [
            VersionDuplicates.Entry(albumID: "one", albumTitle: "One", trackID: "A", key: "song|artist"),
            VersionDuplicates.Entry(albumID: "two", albumTitle: "Two", trackID: "B", key: "song|artist"),
            VersionDuplicates.Entry(albumID: "three", albumTitle: "Three", trackID: "C", key: "song|artist"),
        ]
        let heard: Set<String> = ["A|C", "C|A", "B|C", "C|B"]
        let found = VersionDuplicates.sameRecordings(linked, release: [:], titleBefore: { $0 < $1 },
                                                     same: { heard.contains("\($0)|\($1)") })
        #expect(found.groups.map(Set.init) == [["A", "B", "C"]], "A and B both match C, so the three are one recording")
        for id in ["A", "B", "C"] {
            let listed = Set((found.copies[id] ?? []).map(\.sourceID)).union([id])
            #expect(listed == ["A", "B", "C"], "\(id) lists every other copy in its recording, the same answer the group gives")
        }
        #expect(found.copies["A"] == [.init(sourceID: "C", albumTitle: "Three"), .init(sourceID: "B", albumTitle: "Two")],
                "A lists B through C, sorted by album title")
    }
}

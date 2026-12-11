import Foundation
import Testing
@testable import BackroomCore

struct ArtistReleaseListTests {
    private typealias Entry = ArtistReleaseList.Entry<String>

    @Test func mergedList() {
        let apple: [Entry] = [
            Entry(title: "UTOPIA", year: 2023, item: "apple UTOPIA"),
            Entry(title: "ASTROWORLD", year: 2018, item: "apple ASTROWORLD"),
            Entry(title: "Rodeo (Expanded Edition)", year: 2015, item: "apple Rodeo (Expanded Edition)"),
            Entry(title: "Rodeo", year: 2015, item: "apple Rodeo"),
        ]
        let library: [Entry] = [
            Entry(title: "rodeo", year: 2015, item: "library Rodeo"),
            Entry(title: "Days Before Rodeo", year: 2014, item: "library Days Before Rodeo"),
            Entry(title: "Untagged Tape", year: nil, item: "library Untagged Tape"),
        ]

        #expect(ArtistReleaseList.merged(library: library, apple: apple) ==
               ["apple UTOPIA", "apple ASTROWORLD", "apple Rodeo (Expanded Edition)", "library Rodeo",
                "library Days Before Rodeo", "library Untagged Tape"],
               "See All shows Apple's albums and the library's, in the artist's order, the deluxe as its own entry, owned ones from the library")
        #expect(ArtistReleaseList.merged(library: library, apple: []) ==
               ["library Rodeo", "library Days Before Rodeo", "library Untagged Tape"],
               "with no Apple list the library albums show newest first")
        #expect(ArtistReleaseList.merged(library: [], apple: apple + [Entry(title: "UTOPIA", year: 2023, item: "apple UTOPIA again")]) ==
               ["apple UTOPIA", "apple ASTROWORLD", "apple Rodeo (Expanded Edition)", "apple Rodeo"],
               "an album Apple lists twice shows once")
    }
}

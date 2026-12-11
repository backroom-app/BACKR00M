import Foundation
import Testing
@testable import BackroomCore

@Suite(.timeLimit(.minutes(1)))
struct ArtistCreditsTests {
    private func timed(_ what: String, _ body: () -> Void) {
        let started = Date()
        body()
        let took = Date().timeIntervalSince(started)
        if took > 3 { Issue.record("\(what) took \(String(format: "%.2f", took)) s") }
    }

    private let known: Set<String> = ["playboi carti", "lil uzi vert", "kanye west"]

    @Test func primaryArtist() {
        #expect(ArtistCredits.primary("Playboi Carti, Lil Uzi Vert", known: known) == "Playboi Carti", "a feature collapses to the known lead artist")
        #expect(ArtistCredits.primary("Playboi Carti, Kanye West, Ty Dolla Sign", known: known) == "Playboi Carti", "several features collapse to the lead")
        #expect(ArtistCredits.primary("Lil Uzi Vert", known: known) == "Lil Uzi Vert", "a single name stays")
        #expect(ArtistCredits.primary("  Lil Uzi Vert ", known: known) == "Lil Uzi Vert", "spaces around a name are trimmed")
        #expect(ArtistCredits.primary("Tyler, The Creator", known: known) == "Tyler, The Creator", "a name with a comma stays whole")
        #expect(ArtistCredits.primary("Earth, Wind & Fire", known: known) == "Earth, Wind & Fire", "a band with commas stays whole")
        #expect(ArtistCredits.primary("Artist feat. Other", known: known) == "Artist feat. Other", "a feat. credit is not a comma credit")
        #expect(ArtistCredits.primary("Tyler, The Creator, Kanye West", known: ["tyler, the creator"]) == "Tyler, The Creator",
                "a known name with a comma is found as the lead")
    }

    @Test func nameLists() {
        #expect(ArtistCredits.names("Playboi Carti, Lil Uzi Vert", known: known) == ["Playboi Carti", "Lil Uzi Vert"], "a collab lists every artist")
        #expect(ArtistCredits.names("Playboi Carti, Kanye West, Lil Uzi Vert", known: known)
                == ["Playboi Carti", "Kanye West", "Lil Uzi Vert"], "three known artists split")
        #expect(ArtistCredits.names("Lil Uzi Vert", known: known) == ["Lil Uzi Vert"], "one artist is one name")
        #expect(ArtistCredits.names("Tyler, The Creator", known: known) == ["Tyler, The Creator"], "a comma name is one name")
        #expect(ArtistCredits.names("", known: known) == [], "no credit, no names")

        let band = (1...64).map { "Artist \($0)" }
        let bandKnown = Set(band.map { $0.lowercased() })
        #expect(ArtistCredits.names(band.joined(separator: ", "), known: bandKnown) == band, "a credit of 64 known artists splits into every name")
    }

    @Test func hugeCredits() {
        let crowd = Array(repeating: "q", count: 20_000).joined(separator: ", ")
        timed("the lead of a 20,000-part credit with no known names") {
            #expect(ArtistCredits.primary(crowd, known: known) == crowd, "an unknown 20,000-part credit stays whole")
        }
        timed("the names of a 20,000-part credit with no known names") {
            #expect(ArtistCredits.names(crowd, known: known) == [crowd], "an unknown 20,000-part credit is one name")
        }
        timed("the lead of a 20,000-part credit whose names are known") {
            #expect(ArtistCredits.primary(crowd, known: ["q"]) == "q", "a known lead is still found in a huge credit")
        }
        timed("the names of a 20,000-part credit whose names are known") {
            let names = ArtistCredits.names(crowd, known: ["q"])
            #expect(names.first == "q", "a huge credit still starts with its known lead")
            #expect(names.joined(separator: ", ") == crowd, "a huge credit's names still add up to the credit")
        }
    }
}

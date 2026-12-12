import Foundation
import Testing
@testable import BackroomCore

struct ArtistCreditTests {
    @Test func creditsSplitIntoArtists() {
        let cases: [(String, [String])] = [
            ("Drake", ["Drake"]),
            ("Future & Drake", ["Future", "Drake"]),
            ("Drake feat. Rihanna", ["Drake", "Rihanna"]),
            ("Drake ft Rihanna", ["Drake", "Rihanna"]),
            ("Drake FEAT. Rihanna", ["Drake", "Rihanna"]),
            ("Drake featuring Rihanna", ["Drake", "Rihanna"]),
            ("Drake with Rihanna", ["Drake", "Rihanna"]),
            ("Drake X Rihanna", ["Drake", "Rihanna"]),
            ("Drake, Rihanna", ["Drake", "Rihanna"]),
            ("Calvin Harris,Rihanna", ["Calvin Harris", "Rihanna"]),
            ("Earth, Wind & Fire", ["Earth, Wind & Fire"]),
            ("Tyler, The Creator feat. Frank Ocean", ["Tyler, The Creator", "Frank Ocean"]),
            ("Chloe x Halle", ["Chloe x Halle"]),
            ("Florence + the Machine", ["Florence + the Machine"]),
            ("Marina and the Diamonds", ["Marina and the Diamonds"]),
            ("Big Brother & The Holding Company with Janis Joplin", ["Big Brother & The Holding Company", "Janis Joplin"]),
            ("Lil Nas X & Jack Harlow", ["Lil Nas X", "Jack Harlow"]),
            ("Lil Nas X feat. Billy Ray Cyrus", ["Lil Nas X", "Billy Ray Cyrus"]),
            ("Malcolm X & Friends", ["Malcolm X", "Friends"]),
            ("Charli xcx & Troye Sivan", ["Charli xcx", "Troye Sivan"]),
            ("With Confidence", ["With Confidence"]),
            ("Sixpence None the Richer", ["Sixpence None the Richer"]),
            ("Defeater", ["Defeater"]),
            ("Peter, Paul and Mary", ["Peter, Paul and Mary"]),
            ("Of Monsters and Men", ["Of Monsters and Men"]),
            ("Mumford & Sons", ["Mumford & Sons"]),
            ("Panic! at the Disco", ["Panic! at the Disco"]),
            ("Kanye West x Lil Pump feat. Adele Givens", ["Kanye West", "Lil Pump", "Adele Givens"]),
            ("DJ Khaled feat. Justin Bieber, Quavo, Chance the Rapper & Lil Wayne", ["DJ Khaled", "Justin Bieber", "Quavo", "Chance the Rapper", "Lil Wayne"]),
            ("Armin van Buuren vs. Vini Vici", ["Armin van Buuren", "Vini Vici"]),
            ("a ft b feat c", ["a", "b", "c"]),
            ("BTS (방탄소년단)", ["BTS"]),
            ("Adele (Tribute)", ["Adele (Tribute)"]),
            (" Drake ", ["Drake"]),
            ("Drake & ", ["Drake"]),
            ("& Drake", ["Drake"]),
            ("", []),
            (" ", []),
            ("&", []),
        ]
        for (credit, names) in cases {
            #expect(ArtistCredit(credit).names == names, "\(credit) splits into the wrong artists")
        }
    }

    @Test func theLeadIsTheFirstArtistNeverACutName() {
        #expect(CatalogMerge.leadingArtist("Lil Nas X & Jack Harlow") == "Lil Nas X", "Lil Nas X is cut at its X")
        #expect(CatalogMerge.leadingArtist("Earth, Wind & Fire") == "Earth, Wind & Fire", "a band with a comma is cut to its first word")
        #expect(CatalogMerge.leadingArtist("Tyler, The Creator feat. Frank Ocean") == "Tyler, The Creator", "Tyler, The Creator is cut at its comma")
        #expect(CatalogMerge.leadingArtist("JAY-Z and Kanye West") == "JAY-Z", "a credit joined by and keeps both artists as its lead")
        #expect(CatalogMerge.leadingArtist("&") == "&", "a credit with no artist loses its text")
    }

    @Test func spellingsOfOneNameAreOneKey() {
        #expect(ArtistCredit.key("P!nk") == ArtistCredit.key("Pink"), "P!nk and Pink are two artists")
        #expect(ArtistCredit.key("Ke$ha") == ArtistCredit.key("Kesha"), "Ke$ha and Kesha are two artists")
        #expect(ArtistCredit.key("MØ") == ArtistCredit.key("MO"), "MØ and MO are two artists")
        #expect(ArtistCredit.key("The Weeknd") == ArtistCredit.key("Weeknd"), "a leading The makes another artist")
        #expect(ArtistCredit.key("The") == "the", "an artist called The has no name")
        #expect(ArtistCredit.key("Simon + Garfunkel") == ArtistCredit.key("Simon and Garfunkel"), "+ and and spell two artists")
        #expect(ArtistCredit("Drake & The Weeknd").matches(ArtistCredit("The Weeknd")), "a band-shaped credit of two artists hides its second artist")
    }
}

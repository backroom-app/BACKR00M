import Foundation
import Testing
@testable import BackroomCore

struct DownloadNamesTests {
    private let appFolders = ["Archive", "Favorites", "Artwork", "Lyrics", "History"]

    @Test func titlesLoseVersionMarksAndEmoji() {
        #expect(DownloadNames.sanitizedDownloadTitle("Bloom [v2]") == "Bloom", "a bracketed version mark is dropped")
        #expect(DownloadNames.sanitizedDownloadTitle("Bloom (V 3)") == "Bloom", "a spaced, upper-case version mark is dropped")
        #expect(DownloadNames.sanitizedDownloadTitle("Bloom v4 final") == "Bloom final", "a bare version word is dropped")
        #expect(DownloadNames.sanitizedDownloadTitle("Bloom \u{2B50}\u{FE0F}") == "Bloom", "emoji and their variation tails are dropped")
        #expect(DownloadNames.sanitizedDownloadTitle("  - Bloom  Again | ") == "Bloom Again", "space runs fold and dashes and bars trim off the ends")
        #expect(DownloadNames.sanitizedDownloadTitle("22 #1 *") == "22 #1 *", "digits, # and * are never taken for emoji")
        #expect(DownloadNames.sanitizedDownloadTitle(" \u{1F525} ") == "\u{1F525}", "a title that is only emoji keeps its trimmed original")
    }

    @Test func namesStartingWithADotStayVisible() {
        #expect(!DownloadNames.sanitizePathComponent("...And Justice for All").hasPrefix("."))
        #expect(DownloadNames.sanitizePathComponent("...And Justice for All") == "___And Justice for All")
        #expect(!DownloadNames.sanitizePathComponent(".hidden").hasPrefix("."))
        #expect(DownloadNames.sanitizePathComponent("..") == "Untitled")
        #expect(DownloadNames.sanitizePathComponent("  ") == "Untitled")
        #expect(DownloadNames.sanitizePathComponent("Alien") == "Alien")
        #expect(DownloadNames.sanitizePathComponent("AC/DC: Live?") == "AC_DC_ Live_", "characters a file name cannot hold become _")
    }

    @Test func artistFoldersNeverTakeTheAppsOwnFolders() {
        for name in ["Archive", "Favorites", "Artwork", "Lyrics", "archive"] {
            #expect(DownloadNames.artistFolderName(name, appFolders: appFolders).lowercased() != name.lowercased(), "\(name) is the app's folder")
        }
        #expect(DownloadNames.artistFolderName("Archive", appFolders: appFolders) == "Archive_")
        #expect(DownloadNames.artistFolderName("Arca", appFolders: appFolders) == "Arca")
    }

    @Test func longNamesFitTheFileNameLimit() {
        let long = String(repeating: "あ", count: 90)
        #expect(DownloadNames.sanitizePathComponent(long).utf8.count <= 200)
        #expect(long.hasPrefix(DownloadNames.sanitizePathComponent(long)))
        #expect(DownloadNames.sanitizePathComponent(String(repeating: "a", count: 90)).count == 90)
        #expect(DownloadNames.sanitizePathComponent(String(repeating: "a", count: 120)).count == 90, "names stop at 90 characters")
    }
}

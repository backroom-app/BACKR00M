import Foundation
import Testing
@testable import BackroomCore

struct ArtistLogoFileTests {
    @Test func addresses() {
        #expect(AddressCheck.isAppleArtwork(URL(string: "https://is1-ssl.mzstatic.com/image/thumb/a/1200x314bb.png")), "Apple's artwork host is refused")
        #expect(AddressCheck.isAppleArtwork(URL(string: "https://mzstatic.com/a.png")), "the bare artwork domain is refused")
        #expect(AddressCheck.isAppleArtwork(URL(string: "HTTPS://IS1-SSL.MZSTATIC.COM/a.png")), "an upper-case artwork address is refused")
        #expect(!AddressCheck.isAppleArtwork(URL(string: "https://logo.examplemzstatic.com/a.png")), "a host that only ends in the letters mzstatic.com is allowed")
        #expect(!AddressCheck.isAppleArtwork(URL(string: "https://evilmzstatic.com/a.png")), "evilmzstatic.com is allowed")
        #expect(!AddressCheck.isAppleArtwork(URL(string: "https://is1-ssl.mzstatic.com.evil.example/a.png")), "a look-alike host is allowed")
        #expect(!AddressCheck.isAppleArtwork(URL(string: "https://is1-ssl.mzstatic.com@evil.example/a.png")), "a host hidden behind a user name is allowed")
        #expect(!AddressCheck.isAppleArtwork(URL(string: "http://is1-ssl.mzstatic.com/a.png")), "plain http artwork is allowed")
        #expect(!AddressCheck.isAppleArtwork(URL(string: "file:///var/mobile/a.png")), "a file address is allowed")
        #expect(!AddressCheck.isAppleArtwork(nil), "no address is allowed")

        #expect(AddressCheck.isStoreID("1440833098"), "a numeric store id is refused")
        #expect(AddressCheck.isStoreID("pl.u-8aAVZAMhqLR2zE"), "a library playlist id is refused")
        #expect(AddressCheck.isStoreID("pl.f4d106fed2bd41149aaacabb233eb5eb"), "an editorial playlist id is refused")
        #expect(!AddressCheck.isStoreID("../../../Documents/planted"), "a path-shaped store id is kept")
        #expect(!AddressCheck.isStoreID("a/b"), "a store id with a slash is kept")
        #expect(!AddressCheck.isStoreID(".."), "a dot-dot store id is kept")
        #expect(!AddressCheck.isStoreID(".hidden"), "a store id starting with a dot is kept")
        #expect(!AddressCheck.isStoreID(""), "an empty store id is kept")
        #expect(!AddressCheck.isStoreID("Any Artist"), "a title is kept as a store id")
        #expect(!AddressCheck.isStoreID("\u{0661}\u{0662}"), "non-ASCII digits are kept as a store id")
        #expect(!AddressCheck.isStoreID(String(repeating: "1", count: 200)), "a very long store id is kept")
        #expect(AddressCheck.isStoreID("a" + String(repeating: "1", count: 63)), "a store id of exactly 64 characters is refused")
        #expect(!AddressCheck.isStoreID("a" + String(repeating: "1", count: 64)), "a store id of 65 characters is kept")
    }
}

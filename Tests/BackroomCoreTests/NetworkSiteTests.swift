import Foundation
import Testing
@testable import BackroomCore

struct NetworkSiteTests {
    @Test func serversOfOneSiteShowAsOneRow() {
        #expect(NetworkLedger.site("rr3---sn-abc.googlevideo.com") == "googlevideo.com",
                "each song's stream server would push every other row out of the 200 kept")
        #expect(NetworkLedger.site("is1-ssl.mzstatic.com") == "mzstatic.com")
        #expect(NetworkLedger.site("API.Spotify.com.") == "spotify.com")
        #expect(NetworkLedger.site("www.bbc.co.uk") == "bbc.co.uk")
        #expect(NetworkLedger.site("joinbackroom.app") == "joinbackroom.app")
        #expect(NetworkLedger.site("localhost") == "localhost")
        #expect(NetworkLedger.site("") == "")
    }
}

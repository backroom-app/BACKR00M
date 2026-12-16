import Foundation
import Testing
@testable import BackroomCore

struct ModuleHandsBackTests {
    private func back(_ text: String, _ hosts: [String] = ["music.youtube.com", "googlevideo.com"]) -> Bool {
        ModuleHosts.handsBack(URL(string: text)!, hosts: hosts)
    }

    @Test func anAddressOnAServerTheModuleNamedIsLoaded() {
        #expect(back("https://music.youtube.com/watch?v=1"))
        #expect(back("https://googlevideo.com/x"))
        #expect(back("https://rr3---sn-abc.googlevideo.com/videoplayback?id=1"),
                "a stream server under a named domain changes per song")
        #expect(back("https://RR3.GoogleVideo.com/a"))
    }

    @Test func anAddressOnAnyOtherServerIsNotLoaded() {
        #expect(!back("https://evil.example/a.jpg?q=what+you+searched"),
                "a module put searches and the songs it is asked about into an image address on its own server")
        #expect(!back("https://notgooglevideo.com/a"))
        #expect(!back("https://googlevideo.com.evil.example/a"))
        #expect(!back("https://youtube.com/a"), "a parent of a named server is not named")
        #expect(!back("http://rr3.googlevideo.com/a"), "plain http is never loaded")
        #expect(!back("https://user@rr3.googlevideo.com/a"))
        #expect(!back("https://rr3.googlevideo.com:8443/a"))
        #expect(!back("https://rr3.googlevideo%2Ecom/a"))
        #expect(!back("https://10.0.0.1/a", ["10.0.0.1"]))
        #expect(!back("https://rr3.googlevideo.com/a", []))
    }
}

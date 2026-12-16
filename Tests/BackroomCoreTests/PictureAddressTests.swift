import Foundation
import Testing
@testable import BackroomCore

struct PictureAddressTests {
    let apple = URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/1.jpg/1400x1400bb.jpg")!
    let deezer = URL(string: "https://e-cdns-images.dzcdn.net/images/cover/abc/1000x1000-000000-80-0-0.jpg")!

    @Test func samePictureKeepsOneIdentity() {
        let small = URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/1.jpg/600x600bb.jpg")!
        let other = URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/bb/2.jpg/1400x1400bb.jpg")!
        let file = URL(fileURLWithPath: "/covers/album.jpg")
        #expect(PictureAddress.identity(apple) == PictureAddress.identity(small), "two sizes of one cover are one picture, so a song change between them keeps the image")
        #expect(PictureAddress.identity(apple) != PictureAddress.identity(other), "another cover is another picture")
        #expect(PictureAddress.identity(file) == PictureAddress.identity(URL(fileURLWithPath: "/covers/album.jpg")), "one cover file is one picture")
        #expect(PictureAddress.identity(nil) == "", "no cover has one empty identity")
    }

    @Test func fetchedAskForTheSizeShown() {
        #expect(PictureAddress.fetched(apple, pixels: 144).absoluteString
                == "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/1.jpg/200x200bb.jpg",
                "an Apple cover is asked at the size shown, rounded up to a hundred")
        #expect(PictureAddress.fetched(apple, pixels: 300).absoluteString.hasSuffix("/300x300bb.jpg"),
                "a size already on a hundred is asked as is")
        #expect(PictureAddress.fetched(apple, pixels: 10).absoluteString.hasSuffix("/100x100bb.jpg"),
                "no cover is asked smaller than a hundred")
        #expect(PictureAddress.fetched(deezer, pixels: 250).absoluteString
                == "https://e-cdns-images.dzcdn.net/images/cover/abc/300x300-000000-80-0-0.jpg",
                "a Deezer cover is asked at the size shown")
    }

    @Test func aSmallAppleCoverIsDecodedAtTheSizeShown() {
        let small = URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/1.jpg/100x100bb.jpg")!
        #expect(PictureAddress.pixels(1026, for: small) == 1026,
                "Apple serves any size of a cover, so a 100 px address is no cap: Now Playing decodes at its own size (owner, Dec 16: low quality that never sharpens)")
        #expect(PictureAddress.pixels(9000, for: apple) == 3000, "a decode stops at 3000 px")
        #expect(PictureAddress.pixels(300, for: apple) == 300, "a smaller size asked is kept")
        #expect(PictureAddress.pixels(300, for: URL(string: "https://example.com/a.jpg")!) == 300, "an address with no size keeps the size asked")
    }

    @Test func aSmallAppleCoverIsAskedBigger() {
        let small = URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/1.jpg/100x100bb.jpg")!
        #expect(PictureAddress.fetched(small, pixels: 1026).absoluteString.hasSuffix("/1100x1100bb.jpg"),
                "a module's or tracker's 100 px Apple address is asked at the size shown")
        #expect(PictureAddress.fetched(apple, pixels: 2000).absoluteString.hasSuffix("/2000x2000bb.jpg"))
        #expect(PictureAddress.fetched(apple, pixels: 9000).absoluteString.hasSuffix("/3000x3000bb.jpg"), "never past 3000 px")
        #expect(PictureAddress.fetched(apple, pixels: 1400) == apple, "the address's own size is kept")
        #expect(PictureAddress.fetched(deezer, pixels: 2000) == deezer, "a Deezer cover is never asked bigger than its address")
        let other = URL(string: "https://example.com/art/1400x1400bb.jpg")!
        #expect(PictureAddress.fetched(other, pixels: 100) == other, "other hosts are fetched as written")
    }

    @Test func fetchedKeepsTheShape() {
        let wide = URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Video/v4/aa/1.jpg/1600x900bb.jpg")!
        #expect(PictureAddress.fetched(wide, pixels: 400).absoluteString.hasSuffix("/400x225bb.jpg"),
                "a wide cover keeps its shape")
    }
}

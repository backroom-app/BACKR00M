import Foundation
import Testing
@testable import BackroomCore

struct PictureAddressTests {
    @Test func same() {
        let row = URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/aa/bb/cc/abc/196871.jpg/100x100bb.jpg")!
        let page = URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/aa/bb/cc/abc/196871.jpg/632x632bf.webp")!
        let header = URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/aa/bb/cc/abc/196871.jpg/1400x1400bb.jpg")!
        let other = URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/dd/ee/ff/xyz/2.jpg/1400x1400bb.jpg")!
        let elsewhere = URL(string: "https://cdn.example.com/covers/600x600bb.jpg")!

        #expect(PictureAddress.same(row) == PictureAddress.same(header), "the small cover from a list row and the album page's big cover are one picture")
        #expect(PictureAddress.same(page) == PictureAddress.same(header), "a cover asked for in another size or format is the same picture")
        #expect(PictureAddress.same(other) != PictureAddress.same(header), "another album's cover is another picture")
        #expect(PictureAddress.same(elsewhere) == elsewhere, "addresses that are not Apple's keep their own identity")
        #expect(PictureAddress.side(row) == 100, "the small row address holds a 100 pixel cover")
        #expect(PictureAddress.side(header) == 1400, "the header address holds a 1400 pixel cover")
        #expect(PictureAddress.side(elsewhere) == nil, "an address without Apple's size says nothing about its size")
        #expect(PictureAddress.pixels(1400, for: row) == 100, "a cover is never filed as bigger than its address can give")
        #expect(PictureAddress.pixels(300, for: header) == 300, "a big address asked for small stays small")
        #expect(PictureAddress.pixels(500, for: elsewhere) == 500, "other addresses are filed at the size asked")
    }
}

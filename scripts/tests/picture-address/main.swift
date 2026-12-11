import Foundation

var failed = 0
func check(_ ok: Bool, _ what: String) {
    if !ok { failed += 1; print("FAIL: \(what)") }
}

let row = URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/aa/bb/cc/abc/196871.jpg/100x100bb.jpg")!
let page = URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/aa/bb/cc/abc/196871.jpg/632x632bf.webp")!
let header = URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/aa/bb/cc/abc/196871.jpg/1400x1400bb.jpg")!
let other = URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/dd/ee/ff/xyz/2.jpg/1400x1400bb.jpg")!
let elsewhere = URL(string: "https://cdn.example.com/covers/600x600bb.jpg")!

check(PictureAddress.same(row) == PictureAddress.same(header), "the small cover from a list row and the album page's big cover are one picture")
check(PictureAddress.same(page) == PictureAddress.same(header), "a cover asked for in another size or format is the same picture")
check(PictureAddress.same(other) != PictureAddress.same(header), "another album's cover is another picture")
check(PictureAddress.same(elsewhere) == elsewhere, "addresses that are not Apple's keep their own identity")
check(PictureAddress.side(row) == 100, "the small row address holds a 100 pixel cover")
check(PictureAddress.side(header) == 1400, "the header address holds a 1400 pixel cover")
check(PictureAddress.side(elsewhere) == nil, "an address without Apple's size says nothing about its size")
check(PictureAddress.pixels(1400, for: row) == 100, "a cover is never filed as bigger than its address can give")
check(PictureAddress.pixels(300, for: header) == 300, "a big address asked for small stays small")
check(PictureAddress.pixels(500, for: elsewhere) == 500, "other addresses are filed at the size asked")

if failed > 0 { print("\(failed) failed"); exit(1) }
print("picture-address: all passed")

import Foundation

var failed = 0
func check(_ ok: Bool, _ what: String) {
    if !ok { failed += 1; print("FAIL: \(what)") }
}
func near(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 0.02 }

let libraryTile: CGFloat = 169
check(near(Picture.corner(libraryTile), libraryTile * 0.04 + 1), "a Library tile keeps the corner the owner already has (169 pt: 7.76)")

let sides: [CGFloat] = [16, 32, 44, 48, 56, 99, 112.67, 155, 169, 254, 320]
let shares = sides.map { Picture.corner($0) / $0 }
check(shares.allSatisfy { abs($0 - shares[0]) < 0.0001 }, "the corner is the same share of the picture at every size")
check(sides.allSatisfy { Picture.corner($0) < $0 / 2 }, "no picture is round: the corner is always less than half the side")

let boxed = Picture.corner(48, .inBox(inset: 8))
check(near(boxed, 48 * 0.2237), "art in a list box never gets rounder than 22.37% of its side (the owner's C), even when the box corner minus the inset is bigger (owner: it shouldn't be able to become so round)")
check(near(Picture.corner(120, .inBox(inset: 8)), 26 - 8), "bigger art in a list box follows the box corner minus the inset")
for fit in [PictureFit.alone, .inBox(inset: 0), .inBox(inset: 8), .inCard(corner: 40, inset: 4)] {
    check(sides.allSatisfy { Picture.corner($0, fit) <= $0 * 0.2237 + 0.001 }, "no picture's corner is more than 22.37% of its side (\(fit))")
}
check(near(Picture.corner(200, .inBox(inset: 20)), Picture.corner(200)), "big art in a box keeps its own share when that is rounder")
check(Picture.corner(20, .inBox(inset: 0)) < 20 / 2 + 0.001, "boxed art never turns into a circle")
check(near(Picture.corner(80, .inCard(corner: 20, inset: 8)), 12), "art in a card follows the card corner minus the inset")
check(near(Picture.ring(around: 60, padding: 4), Picture.corner(60) + 4), "a ring around a picture keeps its corner the padding wider")
check(Picture.corner(80, .cell) == 0, "a quarter of a mosaic has no corner of its own")

for side in [20, 26, 32, 56, 58, 60, 84, 120] as [CGFloat] {
    check(near(Picture.corner(side, .person), side * 0.2237), "a profile, initial or artist picture rounds at 22.37% of its side, the owner's pick C (\(side) pt)")
}
check(Picture.corner(100, .person) == Picture.corner(100, .inBox(inset: 0)), "profile pictures and the roundest boxed art share one corner, 22.37% (owner: make anything that's 20% 22%)")
check(sides.allSatisfy { Picture.corner($0, .person) < $0 / 2 }, "a profile or artist picture is never a circle")
check(near(Picture.ring(around: 60, padding: 4, .person), Picture.corner(60, .person) + 4), "a ring around a profile picture follows the profile corner")

if failed > 0 { print("\(failed) failed"); exit(1) }
print("picture-shape: all passed")

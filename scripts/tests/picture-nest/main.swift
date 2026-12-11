import Foundation

var failures = 0
func near(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 0.01 }
func check(_ name: String, _ nest: PictureNest, picture: CGFloat, container: CGFloat) {
    if !near(nest.picture, picture) || !near(nest.container, container) {
        print("\(name): picture \(nest.picture) container \(nest.container), wanted \(picture) / \(container)")
        failures += 1
    }
}

check("replied card", Picture.nest(40, .alone, padding: 8, container: 19), picture: 8.95, container: 16.95)
check("sent song card", Picture.nest(44, .alone, padding: 8, container: 19), picture: 9.84, container: 17.84)
check("recap card", Picture.nest(64, .alone, padding: 14, container: 24), picture: 10, container: 24)
check("duplicate card", Picture.nest(297, .alone, padding: 16, container: 28), picture: 12, container: 28)
check("note ring", Picture.nest(32, .person, padding: 2, container: 0), picture: 7.16, container: 9.16)
check("podium ring", Picture.nest(136, .person, padding: 4, container: 0), picture: 30.42, container: 34.42)
check("faces cut-out", Picture.nest(26, .person, padding: 1.5, container: 0), picture: 5.82, container: 7.32)
check("top-bar glass", Picture.nest(44, .person, padding: 0, container: 0), picture: 9.84, container: 9.84)
check("song chips", Picture.nest(22, .alone, padding: 4, container: 15), picture: 4.92, container: 8.92)
check("stats hold card", Picture.nest(22, .alone, padding: 8, container: 12), picture: 4, container: 12)
check("settings song row", Picture.nest(44, .alone, padding: 20, container: 26), picture: 6, container: 26)

if !near(Picture.boxPadding(44, .inBox(inset: 8)), 16.16) { print("history row padding \(Picture.boxPadding(44, .inBox(inset: 8)))"); failures += 1 }
if !near(Picture.boxPadding(60, .person), 12.58) { print("account card padding \(Picture.boxPadding(60, .person))"); failures += 1 }
if !near(Picture.corner(297, .nested(corner: 12)), 12) { print("nested corner"); failures += 1 }
if !near(Picture.corner(22, .nested(corner: 11)), 4.92) { print("nested corner stays under the cap"); failures += 1 }

if failures > 0 { exit(1) }
print("picture nest ok")

import Foundation

var failures = 0
func near(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 0.01 }
if !near(Picture.columnPadding(329), 20.47) { print("column card padding \(Picture.columnPadding(329))"); failures += 1 }
if !near(Picture.corner(22, .person), 4.92) { print("card picture corner"); failures += 1 }

func card(_ name: String, _ side: CGFloat, padding: CGFloat, picture: CGFloat, container: CGFloat) {
    let nest = Picture.card(side)
    if !near(nest.padding, padding) || !near(nest.picture, picture) || !near(nest.container, container) {
        print("\(name) card: padding \(nest.padding) picture \(nest.picture) container \(nest.container), wanted \(padding) / \(picture) / \(container)")
        failures += 1
    }
    if !near(Picture.card(side * 4).padding, nest.padding * 2) { print("\(name) padding does not grow at half speed"); failures += 1 }
}
card("chips and stats hold", 22, padding: 5.66, picture: 4.92, container: 10.58)
card("replied", 40, padding: 7.63, picture: 8.95, container: 16.58)
card("history, sent, settings rows", 44, padding: 8.00, picture: 9.84, container: 17.84)
card("account", 60, padding: 9.34, picture: 13.42, container: 22.76)
card("recap", 64, padding: 9.65, picture: 14.32, container: 23.97)
card("duplicate", 297, padding: 20.78, picture: 66.44, container: 87.22)

if failures > 0 { exit(1) }
print("picture nest ok")

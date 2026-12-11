import Foundation

var failures = 0
func near(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 0.01 }
if !near(Picture.columnPadding(329), 43.54) { print("column card padding \(Picture.columnPadding(329))"); failures += 1 }
if !near(Picture.corner(22, .person), 4.92) { print("card picture corner"); failures += 1 }

func card(_ name: String, _ side: CGFloat, padding: CGFloat, picture: CGFloat, container: CGFloat) {
    let nest = Picture.card(side)
    if !near(nest.padding, padding) || !near(nest.picture, picture) || !near(nest.container, container) {
        print("\(name) card: padding \(nest.padding) picture \(nest.picture) container \(nest.container), wanted \(padding) / \(picture) / \(container)")
        failures += 1
    }
    if !near(nest.container / side, 0.4037) { print("\(name) card is not the same shape scaled"); failures += 1 }
}
card("chips and stats hold", 22, padding: 3.96, picture: 4.92, container: 8.88)
card("replied", 40, padding: 7.2, picture: 8.95, container: 16.15)
card("history, sent, settings rows", 44, padding: 7.92, picture: 9.84, container: 17.76)
card("account", 60, padding: 10.8, picture: 13.42, container: 24.22)
card("recap", 64, padding: 11.52, picture: 14.32, container: 25.84)
card("duplicate", 297, padding: 53.46, picture: 66.44, container: 119.9)

if failures > 0 { exit(1) }
print("picture nest ok")

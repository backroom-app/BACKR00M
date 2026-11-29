import Foundation
var failures = 0
func expect(_ actual: String?, _ expected: String?, _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual ?? "nil"), expected \(expected ?? "nil")"); failures += 1 }
}
expect(Credits.leadCredit(["Kanye West", "Kanye West & Travis Scott"]), "Kanye West", "a guest joined with & keeps the album credit to the lead artist once")
expect(Credits.leadCredit(["Kanye West", "Kanye West, Ty Dolla $ign"]), "Kanye West", "a guest joined with a comma keeps the lead")
expect(Credits.leadCredit(["Simon & Garfunkel"]), "Simon & Garfunkel", "a duo name stays whole")
expect(Credits.leadCredit(["Drake", "Kanye West"]), nil, "different artists have no lead")
if failures > 0 { exit(1) }
print("ok: lead credit")

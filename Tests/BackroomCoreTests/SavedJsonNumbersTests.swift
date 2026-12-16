import Foundation
import Testing
@testable import BackroomCore

struct SavedJsonNumbersTests {
    private struct Row: Codable, Equatable {
        var title: String
        var duration: Double?
        var plays: [Double]
    }

    @Test func numbersThatAreNotReal() throws {
        let odd = Row(title: "A", duration: .infinity, plays: [.nan, -.infinity, 1.5])
        let data = try? StableJSON.encoder().encode(odd)
        #expect(data != nil, "a saved row with a length that is not a real number still encodes")
        if let data {
            let back = try? StableJSON.decoder().decode(Row.self, from: data)
            #expect(back?.duration == .infinity, "infinity reads back as infinity")
            #expect(back?.plays.first?.isNaN == true, "NaN reads back as NaN")
            #expect(back?.plays.dropFirst().first == -.infinity, "minus infinity reads back")
            #expect(back?.plays.last == 1.5, "a normal number reads back unchanged")
        }

        let plain = Row(title: "B", duration: 205, plays: [1, 2.5])
        let ours = try StableJSON.encoder().encode(plain)
        let stock: JSONEncoder = { let e = JSONEncoder(); e.outputFormatting = [.sortedKeys]; return e }()
        let stockBytes = try stock.encode(plain)
        #expect(ours == stockBytes, "normal values are written exactly as before")
        #expect((try? StableJSON.decoder().decode(Row.self, from: ours)) == plain, "normal values read back")
    }

    @Test func keysComeOutSorted() throws {
        let names = ["zebra", "apple", "mango", "kiwi", "banana", "cherry", "date", "fig", "grape", "lemon"]
        var forward: [String: Int] = [:]
        for (index, name) in names.enumerated() { forward[name] = index }
        var backward: [String: Int] = [:]
        for (index, name) in names.enumerated().reversed() { backward[name] = index }
        let first = try StableJSON.encoder().encode(forward)
        let second = try StableJSON.encoder().encode(backward)
        #expect(first == second, "the same saved values written twice give the same bytes, whatever order they were added in")
        let text = String(decoding: first, as: UTF8.self)
        let expected = "{" + names.sorted().map { "\"\($0)\":\(names.firstIndex(of: $0) ?? -1)" }.joined(separator: ",") + "}"
        #expect(text == expected, "a saved file lists its keys in alphabetical order: \(text)")
    }
}

import Foundation

func probeSave(_ m: [String: String]) throws {
    let url = DatabaseStore.folder.appendingPathComponent("Probe.json")
    try StableJSON.encoder().encode(m).write(to: url)
}

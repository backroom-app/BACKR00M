import Foundation
func persist(_ list: [Int]) {
    if let data = try? JSONEncoder().encode(list) { try? data.write(to: DatabaseStore.folder.appendingPathComponent("New.json")) }
}

import Foundation
func write(_ data: [Int], to url: URL) throws { try JSONEncoder().encode(data).write(to: DatabaseStore.folder.appendingPathComponent("x.json")) }

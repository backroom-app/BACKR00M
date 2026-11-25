import Foundation
func persist(_ list: [Int], url: URL) {
    if let data = try? JSONEncoder().encode(list) { try? AppDataRegistry.write(data, to: url) }
}

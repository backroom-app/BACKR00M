import Foundation
func save(_ value: [Int]) {
    let url = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent("x.json")
    guard let data = try? JSONEncoder().encode(value) else { return }
    try? data.write(to: url)
}

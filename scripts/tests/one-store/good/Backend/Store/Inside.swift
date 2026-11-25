import Foundation
let dir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
var memory = LRUCache<String, Int>(limit: 4)
let data = try? JSONEncoder().encode([1])

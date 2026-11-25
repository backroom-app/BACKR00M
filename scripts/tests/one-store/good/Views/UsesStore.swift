import Foundation
let pages = Store<String, Int>(StorePolicy(name: "Pages", version: 1, memoryLimit: 4, isFresh: { _, _ in true }))
let settings = try? JSONEncoder().encode(["a": 1])

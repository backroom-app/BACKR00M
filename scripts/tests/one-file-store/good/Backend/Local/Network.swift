import Foundation
func body(_ list: [Int]) -> Data? { try? JSONEncoder().encode(list) }

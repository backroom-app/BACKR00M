import Foundation

func mustNotCompileCache() { let cache = NSCache<NSString, NSString>(); cache.setObject("v", forKey: "k") }

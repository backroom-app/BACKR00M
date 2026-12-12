import Foundation

func mustNotCompileRecursiveLock() { let lock = NSRecursiveLock(); lock.lock() }

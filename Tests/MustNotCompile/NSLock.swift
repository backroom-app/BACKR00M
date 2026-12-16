import Foundation

func mustNotCompileLock() { let lock = NSLock(); lock.lock() }

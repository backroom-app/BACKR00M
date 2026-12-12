import Foundation

func mustNotCompileConditionLock() { let lock = NSConditionLock(condition: 0); lock.lock() }

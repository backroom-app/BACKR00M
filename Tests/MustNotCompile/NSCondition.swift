import Foundation

func mustNotCompileCondition() { let condition = NSCondition(); condition.lock() }

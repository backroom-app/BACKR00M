import Foundation

func mustNotCompileSemaphore() { let done = DispatchSemaphore(value: 0); done.signal() }

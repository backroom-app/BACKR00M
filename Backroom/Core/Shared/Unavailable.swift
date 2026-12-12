import Foundation

@available(*, unavailable, message: "NSLog writes public text to the phone's log in Release builds: use debugLog (Debug builds only) or Logger with privacy: .private")
func NSLog(_ format: String, _ args: CVarArg...) {}

@available(*, unavailable, message: "NSLogv writes public text to the phone's log in Release builds: use debugLog (Debug builds only) or Logger with privacy: .private")
func NSLogv(_ format: String, _ args: CVaListPointer) {}

@available(*, unavailable, message: "caches go through the shared Store (Backend/Store/, docs/STORE.md)")
typealias NSCache<KeyType: AnyObject, ObjectType: AnyObject> = Foundation.NSCache<KeyType, ObjectType>

@available(*, unavailable, message: "locks live in Backend/Store/: use Locked")
typealias NSLock = Foundation.NSLock

@available(*, unavailable, message: "locks live in Backend/Store/: use Locked")
typealias NSRecursiveLock = Foundation.NSRecursiveLock

@available(*, unavailable, message: "locks live in Backend/Store/: use Locked")
typealias NSCondition = Foundation.NSCondition

@available(*, unavailable, message: "background work goes through Work.background / Work.later (Backend/Support/Work.swift)")
typealias OperationQueue = Foundation.OperationQueue

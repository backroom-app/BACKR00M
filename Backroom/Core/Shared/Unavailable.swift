import Foundation

@available(*, unavailable, message: "NSLog writes public text to the phone's log in Release builds: use debugLog (Debug builds only) or Logger with privacy: .private")
func NSLog(_ format: String, _ args: CVarArg...) {}

@available(*, unavailable, message: "NSLogv writes public text to the phone's log in Release builds: use debugLog (Debug builds only) or Logger with privacy: .private")
func NSLogv(_ format: String, _ args: CVaListPointer) {}

@available(*, unavailable, message: "caches go through the shared Store (Backend/Store/, docs/STORE.md)")
typealias NSCache<KeyType: AnyObject, ObjectType: AnyObject> = Foundation.NSCache<KeyType, ObjectType>

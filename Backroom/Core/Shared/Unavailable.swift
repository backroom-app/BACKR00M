import Dispatch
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

@available(*, unavailable, message: "locks live in Backend/Store/: use Locked")
typealias NSConditionLock = Foundation.NSConditionLock

@available(*, unavailable, message: "background work goes through Work.background / Work.later (Backend/Support/Work.swift)")
typealias OperationQueue = Foundation.OperationQueue

@available(*, unavailable, message: "waiting goes through Work: Work.value(of:within:) for a task, Work.Latch for a signal (Backend/Support/Work.swift)")
typealias DispatchSemaphore = Dispatch.DispatchSemaphore

#if canImport(Security)
import Security

@available(*, unavailable, message: "Keychain items are read and written only by KeychainStore (Backend/Support/KeychainStore.swift)")
func SecItemAdd(_ attributes: CFDictionary, _ result: UnsafeMutablePointer<CFTypeRef?>?) -> OSStatus { errSecUnimplemented }

@available(*, unavailable, message: "Keychain items are read and written only by KeychainStore (Backend/Support/KeychainStore.swift)")
func SecItemUpdate(_ query: CFDictionary, _ attributesToUpdate: CFDictionary) -> OSStatus { errSecUnimplemented }

@available(*, unavailable, message: "Keychain items are read and written only by KeychainStore (Backend/Support/KeychainStore.swift)")
func SecItemCopyMatching(_ query: CFDictionary, _ result: UnsafeMutablePointer<CFTypeRef?>?) -> OSStatus { errSecUnimplemented }

@available(*, unavailable, message: "Keychain items are read and written only by KeychainStore (Backend/Support/KeychainStore.swift)")
func SecItemDelete(_ query: CFDictionary) -> OSStatus { errSecUnimplemented }

@available(*, unavailable, message: "Keychain items are read and written only by KeychainStore (Backend/Support/KeychainStore.swift)")
var kSecClass: CFString { Security.kSecClass }
#endif

#if canImport(CryptoKit)
import CryptoKit

@available(*, unavailable, message: "sealing happens only in KeychainStore and CredentialsFile; hashing goes through Hashing")
typealias SymmetricKey = CryptoKit.SymmetricKey

@available(*, unavailable, message: "sealing happens only in KeychainStore and CredentialsFile; hashing goes through Hashing")
typealias AES = CryptoKit.AES

@available(*, unavailable, message: "sealing happens only in KeychainStore and CredentialsFile; hashing goes through Hashing")
typealias ChaChaPoly = CryptoKit.ChaChaPoly

@available(*, unavailable, message: "sealing happens only in KeychainStore and CredentialsFile; hashing goes through Hashing")
typealias HMAC<H: HashFunction> = CryptoKit.HMAC<H>
#endif

import Foundation
import Security
func mustNotCompileKeychainAdd(_ query: CFDictionary) -> OSStatus { SecItemAdd(query, nil) }

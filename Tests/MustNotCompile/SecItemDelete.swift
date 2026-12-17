import Foundation
import Security
func mustNotCompileKeychain(_ query: CFDictionary) -> OSStatus { SecItemDelete(query) }

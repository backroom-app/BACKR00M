import Foundation
import Security

func mustNotCompileKeychainUpdate(_ query: CFDictionary, _ item: CFDictionary) -> OSStatus { SecItemUpdate(query, item) }

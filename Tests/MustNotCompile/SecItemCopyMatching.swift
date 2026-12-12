import Foundation
import Security

func mustNotCompileKeychainRead(_ query: CFDictionary) -> OSStatus { var result: CFTypeRef?; return SecItemCopyMatching(query, &result) }

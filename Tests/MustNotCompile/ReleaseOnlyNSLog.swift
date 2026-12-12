import Foundation

#if !DEBUG
func mustNotCompileReleaseLog(_ title: String) { NSLog("playing %@", title) }
#endif

import Foundation

enum ElseBranch {
    static func report(_ title: String) {
        #if DEBUG
        print(title)
        #else
        NSLog("playing %@", title)
        #endif
    }
}

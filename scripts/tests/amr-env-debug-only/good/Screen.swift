import Foundation

enum Hooks {
    static var screen: NamedScreen? {
        #if DEBUG
        return NamedScreen.requested(in: ProcessInfo.processInfo.arguments, flag: "-AMR-screen")
        #else
        return nil
        #endif
    }
}

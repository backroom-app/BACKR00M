import Foundation

enum Hooks {
    static var screen: NamedScreen? {
        NamedScreen.requested(in: ProcessInfo.processInfo.arguments, flag: "-AMR-screen")
    }
}

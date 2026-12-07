import Foundation

enum DebugOnly {
    static func report(_ title: String, art: URL?) {
        #if DEBUG
        if let art {
            #if os(iOS)
            NSLog("[AMR] bar art missing for %@", art.lastPathComponent)
            #endif
        }
        NSLog("[AMR] playing %@", title)
        #endif
        #if !DEBUG
        print(title)
        #else
        NSLog("[AMR] debug only %@", title)
        #endif
    }

    static func amrNSLogCount() -> Int { 0 }
}

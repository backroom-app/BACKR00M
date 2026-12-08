import SwiftUI

extension MCUI {
    struct NowPlayingMiniPlayerAccessoryID: Hashable { // 0x1ce24cbd4
        let value: Value // 0x1ce24cbd4

        enum Value: Hashable { // 0x1ce24cc98
            case standard(String) // 0x1ce24cc98
            case lookup(NowPlayingLookupID, sizingBehavior: SizingBehavior.Value) // 0x1ce24cc98
        }

        struct SizingBehavior: Hashable { // 0x1ce24cbf0
            let value: Value // 0x1ce24cbf0

            enum Value: Hashable { // 0x1ce24cc7c
                case square // 0x1ce24cc7c
                case idealWidth // 0x1ce24cc7c
            }
        }
    }

    // 0x1cdee8944
}

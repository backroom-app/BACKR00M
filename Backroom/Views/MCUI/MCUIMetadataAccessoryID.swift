import SwiftUI

extension MCUI {
#if MCUI_NEEDS_MCUI
    struct NowPlayingMetadataAccessoryID { // 0x1ce23cb44
        let lookupID: NowPlayingLookupID // 0x1ce23cb44
        let sizingBehavior: SizingBehavior // 0x1ce23cb44

        struct SizingBehavior { // 0x1ce23cb60
            let value: Value // 0x1ce23cb60

            enum Value: Hashable { // 0x1ce23cb98
                case square // 0x1ce23cb98
                case idealWidth // 0x1ce23cb98
            }
        }
    }
#endif
}

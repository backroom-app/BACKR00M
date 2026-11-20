import SwiftUI

extension MCUI {
#if MCUI_NEEDS_MCUI
    // 0x1ce244660
    struct NowPlayingButtonID: Hashable {
        var value: Value                                                    // UNREAD 0x1ce244660

        // 0x1ce2446c0
        enum Value: Hashable {
            case fixed(String)                                              // 0x1ce2446c0
            case lookup(NowPlayingLookupID)                                 // 0x1ce2446c0
            case showing(NowPlayingLookupID, title: String)                 // 0x1ce2446c0

            // 0x1ce0bbd58
            var fn_1ce0bbd58: String {
                switch self {
                case .fixed(let text):
                    return text                                             // 0x1ce0bbe14
                case .lookup(let id):
                    var result = "lookup:"                                  // 0x1ce0bbdb0
                    print(id, terminator: "", to: &result)                  // 0x1ce0bbdf4
                    return result
                case .showing(let id, _):
                    var result = "showing:"                                 // 0x1ce0bbe50
                    print(id, terminator: "", to: &result)                  // 0x1ce0bbe94
                    return result
                }
            }
        }

        // 0x1cdeeffa8
        static var queue: NowPlayingButtonID { NowPlayingButtonID(value: .fixed("queue")) }

        // 0x1ce1b0234
        static var route: NowPlayingButtonID { NowPlayingButtonID(value: .fixed("route")) }

        // 0x1ce0bbf10
        static var spacer: NowPlayingButtonID { NowPlayingButtonID(value: .fixed("spacer")) }

        // 0x1ce0bbecc
        static func lookup(_ id: NowPlayingLookupID) -> NowPlayingButtonID {
            NowPlayingButtonID(value: .lookup(id))
        }

        // 0x1ce0bbf28
        static func showing(_ id: NowPlayingLookupID, title: String) -> NowPlayingButtonID {
            NowPlayingButtonID(value: .showing(id, title: title))
        }

        // 0x1ce0bbbf8
        var geometryID: String {
            "nowPlayingButton." + value.fn_1ce0bbd58
        }
    }
#endif
}

#if MCUI_NEEDS_MCUI
extension MCUI.NowPlayingButtonID {
    // 0x1cdeeeac4
    init(_ text: String) {
        self.init(value: .fixed(text))
    }
}
#endif

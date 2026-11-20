import SwiftUI

#if MCUI_NEEDS_MCUI
extension MCUI {
    // 0x1ce13d210
    // 0x1ce13b0d4
    struct MiniPlayerAccessoryItem: View {
        let unread_element: UnsafeRawPointer
        let unread_x2: UInt
        let unread_x3: UInt
        let unread_x4: UInt
        let unread_x5: UInt

        init(unread_element: UnsafeRawPointer, unread_x2: UInt, unread_x3: UInt, unread_x4: UInt, unread_x5: UInt) {
            self.unread_element = unread_element
            self.unread_x2 = unread_x2
            self.unread_x3 = unread_x3
            self.unread_x4 = unread_x4
            self.unread_x5 = unread_x5
        }

        // UNREAD 0x1ce13b0d4
        var body: some View {
            fatalError("UNREAD 0x1ce13b0d4")
        }
    }
}
#endif

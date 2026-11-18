import SwiftUI

extension MCUI {
    struct NowPlayingLayoutBuilder { // 0x1ce23b5d4

        struct Component<A> { // 0x1ce23b604
            var values: [Value]

            enum Value { // 0x1ce23b694
                case single(A)
                case group([A])
            }
        }

        struct Group<A> { // 0x1ce23b634
            var component: Component<A>
        }
    }
}

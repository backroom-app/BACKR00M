import Foundation

enum SwipeMeasure: Equatable {
    case start, finish, none

    static func step(was: Int?, now: Int?) -> SwipeMeasure {
        switch (was, now) {
        case (nil, .some): .start
        case (.some, nil): .finish
        default: .none
        }
    }
}

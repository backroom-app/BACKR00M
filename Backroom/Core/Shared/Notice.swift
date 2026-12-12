import Foundation

struct Notice: Equatable, Sendable, ExpressibleByStringInterpolation, CustomStringConvertible {
    let text: String

    init(stringLiteral text: StaticString) {
        self.text = text.description
    }

    init(stringInterpolation: StringInterpolation) {
        text = stringInterpolation.text
    }

    private init(said text: String) {
        self.text = text
    }

    var description: String { text }

    static func error(_ error: any Error) -> Notice? {
        ErrorNotice.text(error).map(Notice.init(said:))
    }

    struct StringInterpolation: StringInterpolationProtocol {
        fileprivate var text = ""

        init(literalCapacity: Int, interpolationCount: Int) {
            text.reserveCapacity(literalCapacity)
        }

        mutating func appendLiteral(_ literal: StaticString) {
            text += literal.description
        }

        mutating func appendInterpolation(_ number: Int) {
            text += String(number)
        }

        mutating func appendInterpolation(name: String) {
            text += name
        }

        mutating func appendInterpolation(_ notice: Notice) {
            text += notice.text
        }
    }
}

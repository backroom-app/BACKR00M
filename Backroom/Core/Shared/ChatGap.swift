import Foundation

enum ChatGap {
    static func above(fromMe: Bool, after previous: Bool?, gap: CGFloat) -> CGFloat {
        guard let previous else { return 0 }
        return previous == fromMe ? gap : gap * 2
    }
}

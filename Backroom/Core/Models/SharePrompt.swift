import Foundation

enum SharePrompt {
    static let askOnSocialOpen = 2

    static func asks(socialOpens: Int, sharing: Bool, asked: Bool, turnedOff: Bool) -> Bool {
        !sharing && !asked && !turnedOff && socialOpens == askOnSocialOpen
    }

    static func turnedOff(was: Bool, now: Bool) -> Bool {
        was && !now
    }
}

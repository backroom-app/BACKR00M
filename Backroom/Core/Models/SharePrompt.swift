import Foundation

enum SharePrompt {
    static let askOnSocialOpen = 2

    static func asks(socialOpens: Int, sharing: Bool, asked: Bool, turnedOff: Bool) -> Bool {
        !sharing && !asked && !turnedOff && socialOpens == askOnSocialOpen
    }

    static func opensSocial(was: HomePage?, now: HomePage) -> Bool {
        now == .social && was != .social
    }

    static func turnedOff(was: Bool, now: Bool) -> Bool {
        was && !now
    }
}

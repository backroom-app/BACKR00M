#if DEBUG
import SwiftUI

struct FriendActivity: Identifiable {
    let person: SocialPerson
    let action: String
    let detail: String
    let covers: [[Color]]
    var id: String { person.id + action }
}

extension SocialSample {
    static let activity: [(day: String, items: [FriendActivity])] = [
        ("Today", [
            FriendActivity(person: jordan, action: "added 6 songs from", detail: "Florida Static (Deluxe)",
                         covers: [floridaStatic.colors, neonExit.colors, ladder.colors]),
            FriendActivity(person: rico, action: "made a playlist", detail: "Night Shift · 18 songs", covers: [ladder.colors]),
            FriendActivity(person: maya, action: "is on repeat", detail: "Neon Exit · played 14 times this week", covers: [neonExit.colors]),
        ]),
        ("Yesterday", [
            FriendActivity(person: sam, action: "favorited 3 songs by", detail: "Sunday Static",
                         covers: [goldenHour.colors, floridaStatic.colors, neonExit.colors]),
        ]),
    ]
}

struct SocialActivity: View {
    var body: some View {
        LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(SocialSample.activity, id: \.day) { day in
                SocialDayHeader(title: day.day)
                ForEach(day.items) { item in
                    SocialPersonRow(person: item.person, headline: "\(item.person.name) \(item.action)", detail: item.detail) {
                        SocialCoverStack(covers: item.covers)
                    }
                }
            }
        }
    }
}

struct SocialCoverStack: View {
    let covers: [[Color]]

    var body: some View {
        if covers.count == 1, let only = covers.first {
            SocialCover(colors: only, size: 44)
        } else {
            HStack(spacing: -14) {
                ForEach(Array(covers.enumerated()), id: \.offset) { _, colors in
                    SocialCover(colors: colors, size: 34)
                        .overlay(RoundedRectangle(cornerRadius: 7).stroke(.black, lineWidth: 2))
                }
            }
        }
    }
}
#endif

import Foundation
import Testing
@testable import BackroomCore

struct ProfileMenuTests {
    @Test func reportIsLastUnderItsOwnDivider() {
        for share in [true, false] {
            for friends in [true, false] {
                let sections = ProfileMenu.sections(canShare: share, friends: friends)
                #expect(sections.last == [.report], "Report stays last, alone in its section under a divider (owner, Dec 16)")
                #expect(sections.allSatisfy { !$0.isEmpty }, "no empty section, so no doubled divider")
                #expect(sections.flatMap { $0 }.filter { $0 == .report }.count == 1)
            }
        }
    }

    @Test func removeFriendOnlyForFriends() {
        #expect(ProfileMenu.sections(canShare: true, friends: true) == [[.share], [.removeFriend, .block], [.report]])
        #expect(ProfileMenu.sections(canShare: true, friends: false) == [[.share], [.block], [.report]],
                "Remove Friend shows only when you're friends")
        #expect(ProfileMenu.sections(canShare: false, friends: false) == [[.block], [.report]],
                "Share Profile needs an account link")
    }

    @Test func blockListReadsTheServerRow() throws {
        let json = #"[{"id":"0B9C2A6E-5D3F-4A1B-8C7D-1E2F3A4B5C6D","handle":"bea","display_name":"Bea","avatar_path":null,"blocked_at":"2026-12-16T10:00:00Z"}]"#
        let rows = try JSONDecoder().decode([BlockedPerson].self, from: Data(json.utf8))
        #expect(rows.first?.name == "Bea")
        #expect(BlockedPerson(id: "x", handle: "bea").name == "@bea", "no display name shows the handle")
        #expect(BlockedPerson(id: "x").name == "Someone", "a deleted profile still has a row to unblock")
    }

    @Test func blockedPeopleAreHiddenUntilUnblocked() {
        let id = "0B9C2A6E-5D3F-4A1B-8C7D-1E2F3A4B5C6D"
        let list = SocialBlocks.adding(BlockedPerson(id: id), to: [])
        #expect(SocialBlocks.hides(person: id.lowercased(), in: list), "the server's lowercase id matches")
        #expect(SocialBlocks.adding(BlockedPerson(id: id.lowercased()), to: list).count == 1, "blocking twice is one row")
        #expect(!SocialBlocks.hides(person: "sam", in: list))
        #expect(SocialBlocks.removing(id.lowercased(), from: list).isEmpty, "Unblock brings them back")
    }
}

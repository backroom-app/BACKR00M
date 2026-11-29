import SwiftUI

#if DEBUG
enum SocialSection: String, CaseIterable, Identifiable {
    case listening = "Now"
    case activity = "Activity"
    case inbox = "Inbox"
    case communities = "Communities"

    var id: String { rawValue }
}

struct SocialView: View {
    @State private var section = SocialSection.listening

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Picker("Section", selection: $section) {
                    ForEach(SocialSection.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                switch section {
                case .listening: SocialListeningNow()
                case .activity: SocialActivity()
                case .inbox: SocialInbox()
                case .communities: SocialCommunities()
                }
            }
        }
        .background(Color.black)
    }
}
#endif

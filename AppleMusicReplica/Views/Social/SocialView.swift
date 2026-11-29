import SwiftUI

#if DEBUG
enum SocialSection: String, CaseIterable, Identifiable {
    case listening = "Listening Now"
    case inbox = "Inbox"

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
                case .inbox: SocialInbox()
                }
            }
        }
        .background(Color.black)
    }
}
#endif

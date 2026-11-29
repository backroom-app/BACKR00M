import SwiftUI

enum HomePage {
    case library, social, settings

    #if DEBUG
    static let shown: [HomePage] = [.library, .social, .settings]
    #else
    static let shown: [HomePage] = [.library, .settings]
    #endif

    var title: String {
        switch self {
        case .library: "Library"
        case .social: "Social"
        case .settings: "Settings"
        }
    }
}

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
                ContentUnavailableView(section.rawValue, systemImage: "person.2",
                                       description: Text("Nothing here yet."))
            }
        }
        .background(Color.black)
    }
}
#endif

import LNPopupController
import SwiftUI
import TipKit

extension SearchView {
    private var recentSearchesRaw: String {
        get {
            switch scope {
            case .library: recentLibraryRaw
            case .lyrics: recentLyricsRaw
            case .appleMusic: recentOnlineRaw
            }
        }
        nonmutating set {
            switch scope {
            case .library: recentLibraryRaw = newValue
            case .lyrics: recentLyricsRaw = newValue
            case .appleMusic: recentOnlineRaw = newValue
            }
        }
    }
    var recentSearches: [String] {
        RecentSearches.list(from: recentSearchesRaw)
    }
    func rememberSearch(_ text: String) {
        if let updated = RecentSearches.remembering(text, in: recentSearchesRaw) {
            recentSearchesRaw = updated
        }
    }

    @ViewBuilder
    var recentSection: some View {
        Section {
            ForEach(recentSearches, id: \.self) { term in
                Button {
                    TouchLog.log("search history tap \(term) moved \(Int(tapGuardBox.guard.moved(of: LastTouch.global)))")
                    press {
                        query = term
                        catalog.search(term)
                        rememberSearch(term)
                    }
                } label: {
                    HStack(spacing: Design.Search.rowIconGap) {
                        Image(icon: "clock.arrow.circlepath")
                            .font(.body)
                            .foregroundStyle(.secondary)
                        Text(term).font(.body).lineLimit(1)
                        Spacer(minLength: 0)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(editingRecents)
                .overlay(alignment: .trailing) {
                    if editingRecents {
                        TopBarButton(systemName: "xmark", label: "Remove", look: .clearGlass) {
                            recentSearchesRaw = RecentSearches.removing(term, from: recentSearchesRaw)
                            if recentSearches.isEmpty { editingRecents = false }
                        }
                    }
                }
            }
        } header: {
            HStack {
                Text("Recent Searches")
                Spacer()
                TopBarButton(systemName: editingRecents ? "checkmark" : "pencil", label: editingRecents ? "Finish Editing" : "Edit", look: .blueGlass) {
                    editingRecents.toggle()
                    TouchLog.log("search recents edit \(editingRecents ? "began" : "ended")")
                }
            }
            .frame(minHeight: TopBarSize.glass)
            .padding(.vertical, Design.Space.xs)
            .listRowInsets(Self.rowInsets)
        }
    }
}

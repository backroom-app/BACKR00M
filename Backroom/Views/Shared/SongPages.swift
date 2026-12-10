import SwiftUI

struct SongPages<Item: Identifiable, Row: View>: View {
    let items: [Item]
    var perPage = 4
    @ViewBuilder let row: (Item) -> Row

    static func pages(_ items: [Item], perPage: Int) -> [[Item]] {
        stride(from: 0, to: items.count, by: perPage).map { Array(items[$0..<min($0 + perPage, items.count)]) }
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(Array(Self.pages(items, perPage: perPage).enumerated()), id: \.offset) { _, page in
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(page) { row($0) }
                    }
                    .frame(width: UIScreen.main.bounds.width - 40)
                    .padding(.trailing, Design.Page.side)
                }
            }
            .padding(.horizontal, Design.Page.side)
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.paging)
    }
}

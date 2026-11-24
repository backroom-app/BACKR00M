import SwiftUI

enum SearchMetrics {
    static let screenInset: CGFloat = 12
    static let cardRadius: CGFloat = 34
    static let cardPadding: CGFloat = 20
    static let art: CGFloat = 52
    static let artRadius: CGFloat = 8
    static let artGap: CGFloat = 14
    static let rowHeight: CGFloat = 76
    static let title: Font = .title3.weight(.semibold)
    static let subtitle: Font = .subheadline
    static let header: Font = .subheadline.weight(.semibold)
}

struct SearchQueryCard: View {
    @Binding var text: String
    var focus: FocusState<Bool>.Binding
    let onSubmit: () -> Void
    let onClose: () -> Void

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            TextField("Search", text: $text, axis: .vertical)
                .font(.title2.weight(.medium))
                .foregroundStyle(.white)
                .lineLimit(1...4)
                .focused(focus)
                .submitLabel(.search)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .onChange(of: text) { _, new in
                    guard new.contains("\n") else { return }
                    text = new.replacingOccurrences(of: "\n", with: "")
                    onSubmit()
                }
            Button {
                if text.isEmpty { onClose() } else { text = "" }
            } label: {
                IconBox(systemName: "xmark", size: 22, font: .subheadline.weight(.semibold), touchTarget: 44)
                    .foregroundStyle(Palette.secondaryText)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCardSurface(cornerRadius: SearchMetrics.cardRadius)
    }
}

struct SearchGlassCard<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            content()
        }
        .padding(.horizontal, SearchMetrics.cardPadding)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCardSurface(cornerRadius: SearchMetrics.cardRadius)
    }
}

struct SearchCardSection<Trailing: View, Content: View>: View {
    let title: String
    @ViewBuilder var trailing: () -> Trailing
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(title)
                    .font(SearchMetrics.header)
                    .foregroundStyle(Palette.secondaryText)
                Spacer()
                trailing()
            }
            .padding(.top, 18)
            .padding(.bottom, 10)
            Rectangle().fill(Palette.separator).frame(height: 1.0 / 3.0)
            content()
        }
    }
}

extension SearchCardSection where Trailing == EmptyView {
    init(title: String, @ViewBuilder content: @escaping () -> Content) {
        self.init(title: title, trailing: { EmptyView() }, content: content)
    }
}

struct SearchCardRows<Item: Identifiable, Row: View>: View {
    let items: [Item]
    @ViewBuilder let row: (Item) -> Row

    var body: some View {
        ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
            row(item)
            if index < items.count - 1 {
                Rectangle()
                    .fill(Palette.separator)
                    .frame(height: 1.0 / 3.0)
                    .padding(.leading, SearchMetrics.art + SearchMetrics.artGap)
            }
        }
    }
}

struct SearchResultTexts: View {
    let title: Text
    let subtitle: String
    var badge: AnyView? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 7) {
                title
                    .font(SearchMetrics.title)
                    .lineLimit(1)
                if let badge { badge }
            }
            Text(subtitle)
                .font(SearchMetrics.subtitle)
                .foregroundStyle(Palette.secondaryText)
                .lineLimit(2)
        }
    }
}

struct SearchResultRow<Trailing: View>: View {
    let artworkURL: URL?
    let title: Text
    let subtitle: String
    var circular = false
    var badge: AnyView? = nil
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(spacing: SearchMetrics.artGap) {
            ArtworkView(url: artworkURL, size: SearchMetrics.art,
                        cornerRadius: circular ? nil : SearchMetrics.artRadius, circular: circular)
            SearchResultTexts(title: title, subtitle: subtitle, badge: badge)
            Spacer(minLength: 8)
            trailing()
        }
        .frame(minHeight: SearchMetrics.rowHeight)
        .contentShape(Rectangle())
    }
}

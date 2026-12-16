import SwiftUI

/// The legal documents, shipped from docs/legal (project.yml copies them into the bundle).
enum LegalDoc: String, CaseIterable, Identifiable {
    case terms = "TERMS", privacy = "PRIVACY", copyright = "COPYRIGHT", guidelines = "COMMUNITY-GUIDELINES"
    var id: String { rawValue }

    var title: String {
        switch self {
        case .terms: "Terms"
        case .privacy: "Privacy"
        case .copyright: "Copyright / Takedown"
        case .guidelines: "Community Guidelines"
        }
    }

    /// `backroom-legal://TERMS` style links let any Text open a document in-app.
    var link: URL { URL(string: "backroom-legal://\(rawValue)")! }
    init?(link: URL) {
        guard link.scheme == "backroom-legal", let doc = LegalDoc(rawValue: link.host() ?? "") else { return nil }
        self = doc
    }
}

enum LegalLine: Equatable {
    case title, heading, dated, body

    init(_ block: String) {
        if block.hasPrefix("# ") {
            self = .title
        } else if block.hasPrefix("#") {
            self = .heading
        } else if block.hasPrefix("Effective ") {
            self = .dated
        } else {
            self = .body
        }
    }

    var secondary: Bool { self == .dated }
}

struct LegalListView: View {
    var body: some View {
        List(LegalDoc.allCases) { doc in
            PageLink(doc.title) { LegalDocView(doc: doc) }
        }
        .listBoxGap()
        .navigationTitle("Legal")
    }
}

struct LegalDocView: View {
    let doc: LegalDoc
    @State private var linked: LegalDoc?

    private var lines: [String] {
        guard let url = Bundle.main.url(forResource: doc.rawValue, withExtension: "md"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return ["Couldn't load this document."] }
        return text.components(separatedBy: "\n\n").map(Self.unwrap)
    }

    /// The files are hard-wrapped at ~100 columns: rejoin each paragraph / list item into one line,
    /// and point `FOO.md` links at the in-app reader.
    static func unwrap(_ block: String) -> String {
        var items: [String] = []
        for line in block.split(separator: "\n").map(String.init) {
            if line.hasPrefix("- ") || items.isEmpty { items.append(line.hasPrefix("- ") ? "• " + line.dropFirst(2) : line) }
            else { items[items.count - 1] += " " + line.trimmingCharacters(in: .whitespaces) }
        }
        var out = items.joined(separator: "\n")
        for doc in LegalDoc.allCases { out = out.replacingOccurrences(of: "(\(doc.rawValue).md)", with: "(\(doc.link.absoluteString))") }
        return out
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Design.Space.l) {
                ForEach(Array(lines.enumerated()), id: \.offset) { _, block in
                    // Headings bold; everything else as inline markdown (bold, links, lists stay readable).
                    switch LegalLine(block) {
                    case .title, .heading:
                        Text(block.drop { $0 == "#" }.trimmingCharacters(in: .whitespaces))
                            .font(block.hasPrefix("# ") ? .title2.bold() : .headline)
                            .padding(.top, Design.Space.s)
                    case .dated:
                        Text(LocalizedStringKey(block))
                            .foregroundStyle(.secondary)
                    case .body:
                        Text(LocalizedStringKey(block))
                    }
                }
            }
            .font(.body)
            .foregroundStyle(.primary)
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle(doc.title)
        .navigationBarTitleDisplayMode(.inline)
        .pageDestination(item: $linked) { LegalDocView(doc: $0) }
        .environment(\.openURL, OpenURLAction { url in
            guard let doc = LegalDoc(link: url) else { return .systemAction }
            linked = doc
            return .handled
        })
    }
}

struct TakedownRequestView: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        LegalDocView(doc: .copyright)
            .floatingUniversalButton("Email a Takedown Notice") {
                if let url = TakedownMail.url { openURL(url) }
            }
    }
}

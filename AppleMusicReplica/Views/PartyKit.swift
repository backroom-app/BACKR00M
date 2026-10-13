import SwiftUI

// PartyKit — a direct, dependency-free reimplementation of the PartyUI
// components (github.com/jailbreakdotparty/PartyUI, MIT). This target is
// iOS 26+, so the Liquid Glass paths are taken unconditionally, and the
// pre-glass (material) fallbacks are dropped.
//
// API names, property names, defaults and visual constants all follow
// their source, so the component docs apply verbatim.

// MARK: - Design style

enum cornerRad {
    /// Medium-sized components (their iOS 19+ value).
    static var component: CGFloat { 18 }
    /// Large platters (their iOS 19+ value).
    static var platter: CGFloat { 26 }
}

extension EdgeInsets {
    /// For `List` views using the `.plain` style.
    static let sectionInsets = EdgeInsets(top: 6, leading: 15, bottom: 6, trailing: 15)
}

extension Animation {
    /// For an icon that swaps from one to another (e.g. a checkbox).
    static let iconUpdate = Animation.spring(response: 0.3, dampingFraction: 1.5)
}

enum AppInfo {
    static var appName: String {
        Bundle.main.infoDictionary?["CFBundleDisplayName"] as? String
            ?? Bundle.main.infoDictionary?["CFBundleName"] as? String
            ?? "App"
    }
    static var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.0"
    }
    static var appBuild: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "Unknown"
    }
    static var isDebug: Bool {
        #if DEBUG
        true
        #else
        false
        #endif
    }
    static var appIcon: UIImage? {
        guard let icons = Bundle.main.infoDictionary?["CFBundleIcons"] as? [String: Any],
              let primaryIcon = icons["CFBundlePrimaryIcon"] as? [String: Any],
              let iconFiles = primaryIcon["CFBundleIconFiles"] as? [String],
              let lastIcon = iconFiles.last else { return nil }
        return UIImage(named: lastIcon)
    }
}

/// "26.2" as a Double, for the `min/maxSupportedVersion` gates.
@MainActor
func doubleSystemVersion() -> Double {
    let raw = UIDevice.current.systemVersion
    let parsed = raw.split(separator: ".").prefix(2).joined(separator: ".")
    return Double(parsed) ?? 0.0
}

// MARK: - Buttons

/// A large button with an opaque background.
struct PrimaryButtonStyle<S: Shape>: ButtonStyle {
    var color: Color
    var shape: S
    var useFullWidth: Bool
    @Environment(\.isEnabled) private var isEnabled

    init(color: Color = .accentColor,
         shape: S = RoundedRectangle(cornerRadius: cornerRad.component),
         useFullWidth: Bool = true) {
        self.color = color
        self.shape = shape
        self.useFullWidth = useFullWidth
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .foregroundStyle(.white)
            .frame(maxWidth: useFullWidth ? .infinity : nil)
            .padding()
            .contentShape(shape)
            .background(isEnabled ? color : Color(.systemGray), in: shape)
            .opacity(configuration.isPressed ? 0.75 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// A large button with a transparent background — for a detail, not a
/// primary action.
struct TranslucentButtonStyle<S: Shape>: ButtonStyle {
    var color: Color
    var shape: S
    var useFullWidth: Bool
    @Environment(\.isEnabled) private var isEnabled

    init(color: Color = .accentColor,
         shape: S = RoundedRectangle(cornerRadius: cornerRad.component),
         useFullWidth: Bool = true) {
        self.color = color
        self.shape = shape
        self.useFullWidth = useFullWidth
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .buttonStyle(.plain)
            .foregroundStyle(isEnabled ? color : .gray)
            .frame(maxWidth: useFullWidth ? .infinity : nil)
            .padding()
            .contentShape(shape)
            .background(isEnabled ? color.opacity(0.2) : Color(.systemGray).opacity(0.2), in: shape)
    }
}

/// A small pill button — for a cell that has a button next to a label.
struct GetButtonStyle: ButtonStyle {
    var color: Color
    @Environment(\.isEnabled) private var isEnabled

    init(color: Color = .accentColor) {
        self.color = color
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .padding(8)
            .foregroundStyle(color)
            .background(isEnabled ? color.opacity(0.2) : Color(.systemGray).opacity(0.2), in: .capsule)
    }
}

/// A large glass button — for overlays, or for navigation.
///
/// Like their version, this is a `PrimitiveButtonStyle`: it drives the action
/// itself with `onTapGesture`, which is what lets the glass take the tap
/// instead of the button's own hit testing.
struct FancyButtonStyle<S: Shape>: PrimitiveButtonStyle {
    var color: Color
    var shape: S
    var useFullWidth: Bool
    @Environment(\.isEnabled) private var isEnabled

    init(color: Color = .accentColor,
         shape: S = RoundedRectangle(cornerRadius: cornerRad.component),
         useFullWidth: Bool = true) {
        self.color = color
        self.shape = shape
        self.useFullWidth = useFullWidth
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .buttonStyle(.plain)
            .foregroundStyle(isEnabled ? color : .gray)
            .frame(maxWidth: useFullWidth ? .infinity : nil)
            .padding()
            .contentShape(shape)
            .glassEffect(.regular.interactive().tint(isEnabled ? color.opacity(0.2)
                                                             : Color(.systemGray).opacity(0.2)),
                         in: AnyShape(shape))
            .modifier(FadeAnimation())
            .onTapGesture(perform: configuration.trigger)
    }
}

/// Dim on press, for styles that can't use `configuration.isPressed`
/// (primitive styles don't get it).
struct FadeAnimation: ViewModifier {
    @State private var shouldAnimate = false

    func body(content: Content) -> some View {
        content
            .opacity(shouldAnimate ? 0.8 : 1.0)
            .animation(.spring(response: 0.4, dampingFraction: 0.6), value: shouldAnimate)
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in shouldAnimate = true }
                    .onEnded { _ in withAnimation { shouldAnimate = false } }
            )
    }
}

// MARK: - Labels

/// The label used inside `PrimaryButtonStyle`, `TranslucentButtonStyle` and
/// `FancyButtonStyle`. Pass `icon: "showMeProgressPlease"` to get a spinner.
struct ButtonLabel: View {
    var text: String
    var icon: String
    var useImage: Bool

    init(text: String, icon: String, useImage: Bool = false) {
        self.text = text
        self.icon = icon
        self.useImage = useImage
    }

    var body: some View {
        HStack {
            if icon == "showMeProgressPlease" {
                ProgressView()
                    .frame(width: 20, height: 20, alignment: .center)
                    .offset(y: 0.5)
            } else if useImage {
                Image(icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 22, height: 22)
            } else {
                Image(systemName: icon)
                    .frame(width: 22, height: 22, alignment: .center)
            }
            Text(text)
        }
        .font(.body.weight(.medium))
    }
}

/// A `List` section header with an icon.
struct HeaderLabel: View {
    var text: String
    var icon: String

    init(text: String, icon: String) {
        self.text = text
        self.icon = icon
    }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .frame(width: 22, alignment: .center)
            Text(text)
        }
    }
}

/// A collapsible `List` section header that remembers its state in AppStorage.
struct HeaderDropdown: View {
    var text: String
    var icon: String
    @Binding var isExpanded: Bool
    var useItemCount: Bool
    var itemCount: Int
    @AppStorage var isExpandedStorage: Bool

    @State private var previousItemCount: Int

    init(text: String,
         icon: String,
         isExpanded: Binding<Bool>,
         useItemCount: Bool = false,
         itemCount: Int = 1,
         previousItemCount: Int = 0) {
        self.text = text
        self.icon = icon
        self._isExpanded = isExpanded
        self.useItemCount = useItemCount
        self.itemCount = itemCount
        // Keyed off the label text, exactly like theirs.
        self._isExpandedStorage = AppStorage(wrappedValue: true, "isExpanded_\(text)")
        self.previousItemCount = previousItemCount
    }

    var body: some View {
        Button { withAnimation { isExpanded.toggle() } } label: {
            HStack {
                HeaderLabel(text: text, icon: icon)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if useItemCount {
                    Text(String(itemCount))
                        .frame(minWidth: 14)
                        .frame(height: 14)
                        .padding(6)
                        .background(Color(.secondarySystemBackground), in: .capsule)
                }
                Image(systemName: "chevron.down")
                    .frame(width: 24, height: 24, alignment: .center)
                    .rotationEffect(.degrees(isExpanded ? 0 : -90))
                    .animation(.easeInOut(duration: 0.2), value: isExpanded)
            }
            .onAppear {
                isExpanded = isExpandedStorage
                previousItemCount = itemCount
            }
            .onChange(of: itemCount) { _, newValue in
                if newValue == 0 {
                    isExpanded = false
                } else if previousItemCount == 0 && newValue == 1 {
                    isExpanded = true
                }
                previousItemCount = newValue
            }
            .onChange(of: isExpanded) { _, newValue in
                isExpandedStorage = newValue
            }
        }
        .buttonStyle(.plain)
    }
}

/// A cell that navigates somewhere: icon, title, optional footer, chevron.
struct NavigationLabel: View {
    var text: String
    var icon: String
    var footer: String
    var showChevron: Bool

    init(text: String, icon: String = "", footer: String = "", showChevron: Bool = true) {
        self.text = text
        self.icon = icon
        self.footer = footer
        self.showChevron = showChevron
    }

    var body: some View {
        HStack(spacing: 10) {
            if !icon.isEmpty {
                Image(systemName: icon)
                    .frame(width: 22, height: 22, alignment: .center)
            }
            if footer.isEmpty {
                Text(text)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                VStack(alignment: .leading) {
                    Text(text)
                    Text(footer)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            if showChevron { Chevron() }
        }
        .foregroundStyle(Color(.label))
    }
}

struct Chevron: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.body.weight(.semibold))
            .foregroundStyle(Color(uiColor: .tertiaryLabel))
            .imageScale(.small)
    }
}

/// A toolbar item: icon only on iOS 19+, text before that.
struct ToolbarLabel: View {
    var label: String
    var icon: String

    init(_ label: String, icon: String) {
        self.label = label
        self.icon = icon
    }

    var body: some View {
        Label(label, systemImage: icon)
            .labelStyle(.iconOnly)
    }
}

/// A header for a terminal section. `icon: "showMeProgressPlease"` swaps in a
/// spinner, like `ButtonLabel`.
struct TerminalHeader: View {
    var text: String
    var icon: String
    var color: Color

    init(text: String, icon: String, color: Color = Color(.label)) {
        self.text = text
        self.icon = icon
        self.color = color
    }

    var body: some View {
        HStack {
            if icon == "showMeProgressPlease" {
                ProgressView()
                    .frame(width: 22, height: 22, alignment: .center)
                    .offset(y: 0.5)
            } else {
                Image(systemName: icon)
                    .foregroundStyle(color)
                    .frame(width: 22, height: 22, alignment: .center)
            }
            Text(text)
                .fontWeight(.medium)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Containers / platters

/// A platter for a view that doesn't have one, holding several elements.
struct SectionPlatter: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color(.secondarySystemBackground), in: .rect(cornerRadius: cornerRad.platter))
    }
}

private var terminalRad: CGFloat { 22 }

/// The background for a terminal (a log view).
struct TerminalPlatter: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(height: 250)
            .padding(.horizontal)
            .background(Color(.quaternarySystemFill), in: .rect(cornerRadius: terminalRad))
    }
}

/// The background for a small piece of info under the terminal platter.
struct TinyInfoPlatter: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(10)
            .background(Color(.quaternarySystemFill), in: .rect(cornerRadius: cornerRad.component))
    }
}

/// A background for a text field that isn't inside a platter.
struct TextFieldBackground<S: Shape>: ViewModifier {
    var shape: S
    var useFullWidth: Bool
    @Environment(\.isEnabled) private var isEnabled

    init(shape: S = RoundedRectangle(cornerRadius: cornerRad.component), useFullWidth: Bool = true) {
        self.shape = shape
        self.useFullWidth = useFullWidth
    }

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: useFullWidth ? .infinity : nil)
            .padding()
            .background(isEnabled ? Color(.quaternarySystemFill) : Color(.systemGray).opacity(0.2), in: shape)
    }
}

/// A backgrounded text field with a button inside it.
struct TextFieldButton<TextField: View, ButtonView: View>: View {
    var textField: TextField
    var button: ButtonView

    init(textField: TextField, button: ButtonView) {
        self.textField = textField
        self.button = button
    }

    var body: some View {
        HStack {
            textField
            button
        }
        .modifier(TextFieldBackground())
    }
}

/// Progressive-blur background for anything that sits over scrolling content
/// (used with `safeAreaInset(edge: .bottom)`).
struct OverlayBackground: ViewModifier {
    var stickBottomPadding: Bool
    @State private var keyboardShown = false

    init(stickBottomPadding: Bool = false) {
        self.stickBottomPadding = stickBottomPadding
    }

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 20)
            .padding(.top, 25)
            .padding(.bottom, keyboardShown || stickBottomPadding ? 20 : 0)
            .background(VariableBlurView(maxBlurRadius: 5, direction: .blurredBottomClearTop).ignoresSafeArea())
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
                keyboardShown = true
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                keyboardShown = false
            }
    }
}

// MARK: - Toggles

enum ToggleInfoType: Codable {
    case none, info, warning
}

private let ptSpacing: CGFloat = 14

/// A plain toggle for `List` views, with an optional ⓘ / ⚠️ button and a
/// system-version gate.
struct PlainToggle: View {
    var text: String
    var icon: String
    var infoType: ToggleInfoType
    var infoTitle: String
    var infoMessage: String
    var minSupportedVersion: Double
    var maxSupportedVersion: Double
    @Binding var isOn: Bool

    init(text: String,
         icon: String = "",
         infoType: ToggleInfoType = .none,
         infoTitle: String = "Information",
         infoMessage: String = "",
         minSupportedVersion: Double = 0.0,
         maxSupportedVersion: Double = 100.0,
         isOn: Binding<Bool>) {
        self.text = text
        self.icon = icon
        self.infoType = infoType
        self.infoTitle = infoTitle
        self.infoMessage = infoMessage
        self.minSupportedVersion = minSupportedVersion
        self.maxSupportedVersion = maxSupportedVersion
        self._isOn = isOn
    }

    var body: some View {
        if doubleSystemVersion() >= minSupportedVersion && doubleSystemVersion() <= maxSupportedVersion {
            Toggle(isOn: $isOn) {
                HStack(spacing: 10) {
                    if !icon.isEmpty {
                        Image(systemName: icon)
                            .frame(width: 22, height: 22, alignment: .center)
                    }
                    Text(text)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if infoType == .info || infoType == .warning {
                        Button {
                            Alertinator.shared.alert(title: infoTitle, body: infoMessage)
                        } label: {
                            Image(systemName: infoType == .info ? "info.circle" : "exclamationmark.triangle")
                        }
                        .buttonStyle(.plain)
                        .padding(.trailing, 6)
                    }
                }
            }
        }
    }
}

/// A toggle with its own background — a tappable row with a checkmark.
struct PlatterToggle: View {
    var text: String
    var icon: String
    var color: Color
    var infoType: ToggleInfoType
    var infoTitle: String
    var infoMessage: String
    var ignoreVrs: Bool
    var minSupportedVersion: Double
    var maxSupportedVersion: Double
    @Binding var isOn: Bool

    init(text: String,
         icon: String = "",
         color: Color = .accentColor,
         infoType: ToggleInfoType = .none,
         infoTitle: String = "Information",
         infoMessage: String = "",
         ignoreVrs: Bool = false,
         minSupportedVersion: Double = 0.0,
         maxSupportedVersion: Double = 100.0,
         isOn: Binding<Bool>) {
        self.text = text
        self.icon = icon
        self.color = color
        self.infoType = infoType
        self.infoTitle = infoTitle
        self.infoMessage = infoMessage
        self.ignoreVrs = ignoreVrs
        self.minSupportedVersion = minSupportedVersion
        self.maxSupportedVersion = maxSupportedVersion
        self._isOn = isOn
    }

    var body: some View {
        if ignoreVrs || (doubleSystemVersion() >= minSupportedVersion
                         && doubleSystemVersion() <= maxSupportedVersion) {
            Button { isOn.toggle() } label: {
                HStack(spacing: ptSpacing) {
                    if !icon.isEmpty {
                        Image(systemName: icon)
                            .frame(width: 20, alignment: .center)
                    }
                    Text(text)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    HStack(spacing: 12) {
                        if infoType == .info || infoType == .warning {
                            Button {
                                Alertinator.shared.alert(title: infoTitle, body: infoMessage)
                            } label: {
                                Image(systemName: infoType == .info ? "info.circle" : "exclamationmark.triangle")
                            }
                        }
                        Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                            .animation(.iconUpdate, value: isOn)
                    }
                }
            }
            .buttonStyle(TranslucentButtonStyle(color: color))
        }
    }
}

// MARK: - Information

/// An alert with its own background.
struct CompactAlert: View {
    var title: String
    var icon: String
    var text: String
    var color: Color

    init(title: String = "", icon: String = "", text: String, color: Color = .accentColor) {
        self.title = title
        self.icon = icon
        self.text = text
        self.color = color
    }

    var body: some View {
        HStack(spacing: 10) {
            if !icon.isEmpty {
                Image(systemName: icon)
                    .imageScale(.large)
            }
            VStack(alignment: .leading) {
                if !title.isEmpty {
                    Text(title).fontWeight(.medium)
                }
                Text(text).font(!title.isEmpty ? .subheadline : .body)
            }
        }
        .foregroundStyle(color)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(color.opacity(0.2), in: .rect(cornerRadius: cornerRad.platter))
    }
}

/// A plain alert, for plain `List` views.
struct PlainAlert: View {
    var title: String
    var icon: String
    var text: String
    var color: Color

    init(title: String = "", icon: String = "", text: String, color: Color = Color(.label)) {
        self.title = title
        self.icon = icon
        self.text = text
        self.color = color
    }

    var body: some View {
        HStack(spacing: 10) {
            if !icon.isEmpty {
                Image(systemName: icon)
                    .foregroundStyle(color)
                    .imageScale(.large)
            }
            VStack(alignment: .leading) {
                if !title.isEmpty {
                    Text(title).fontWeight(.medium)
                }
                Text(text).font(!title.isEmpty ? .subheadline : .body)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A small capsule badge. Passing a `color` tints the text and the pill.
struct InfoBadge: View {
    private var text: String
    private var icon: String
    private var textColor: Color
    private var color: Color

    init(text: String,
         icon: String,
         textColor: Color = .secondary,
         color: Color = Color(.quaternarySystemFill)) {
        self.text = text
        self.icon = icon
        let isDefault = color == Color(.quaternarySystemFill)
        self.textColor = isDefault ? textColor : color
        self.color = isDefault ? color : color.opacity(0.2)
    }

    var body: some View {
        HStack {
            Image(systemName: icon)
            Text(text)
        }
        .font(.callout)
        .foregroundStyle(textColor)
        .padding(8)
        .background(color, in: .capsule)
    }
}

/// A decently-sized app icon.
struct AppIcon: View {
    var image: Image

    init(image: Image) {
        self.image = image
    }

    var body: some View {
        image
            .resizable()
            .frame(width: 55, height: 55)
            .background(PlaceholderAppIcon())
            .glassEffect(.regular, in: .rect(cornerRadius: 14))
            .clipShape(.rect(cornerRadius: 14))
    }
}

private struct PlaceholderAppIcon: View {
    var body: some View {
        Image(systemName: "questionmark.square")
            .foregroundStyle(.secondary)
            .frame(width: 55, height: 55)
            .background(Color(.systemGray5))
    }
}

// MARK: - Settings cells

/// App icon, name, version and build.
struct AppInfoCell: View {
    let build: String

    init(build: String = "") {
        self.build = build
    }

    var body: some View {
        HStack(spacing: 14) {
            AppIconCell()
            VStack(alignment: .leading) {
                Text(AppInfo.appName)
                    .font(.title3.weight(.semibold))
                Text("Version \(AppInfo.appVersion) (\(build))")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct AppIconCell: View {
    var image: Image

    init(image: Image? = nil) {
        self.image = image ?? Image(uiImage: AppInfo.appIcon ?? UIImage())
    }

    var body: some View {
        image
            .resizable()
            .scaledToFit()
            .frame(width: 64, height: 64)
            .background(PlaceholderAppIconCell())
            .clipShape(.rect(cornerRadius: 18))
            .glassEffect(.regular, in: .rect(cornerRadius: 18))
    }
}

private struct PlaceholderAppIconCell: View {
    var body: some View {
        Image(systemName: "questionmark.square")
            .foregroundStyle(.secondary)
            .frame(width: 64, height: 64)
            .background(Color(.systemGray5))
    }
}

/// A cell that credits a developer and opens their URL.
struct LinkCreditCell: View {
    var image: Image?
    var name: String
    var description: String
    var url: String
    @Environment(\.openURL) private var openURL

    init(image: Image? = nil, name: String, description: String, url: String = "") {
        self.image = image
        self.name = name
        self.description = description
        self.url = url
    }

    var body: some View {
        Button {
            if !url.isEmpty, let link = URL(string: url) { openURL(link) }
        } label: {
            HStack(spacing: 16) {
                if let image {
                    LinkCreditIcon(image: image)
                }
                VStack(alignment: .leading) {
                    Text(name).fontWeight(.semibold)
                    Text(description)
                        .multilineTextAlignment(.leading)
                        .font(.subheadline)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if !url.isEmpty {
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.tertiary)
                        .imageScale(.small)
                }
            }
        }
        .foregroundStyle(Color(.label))
    }
}

struct LinkCreditIcon: View {
    var image: Image

    init(image: Image) {
        self.image = image
    }

    var body: some View {
        image
            .resizable()
            .scaledToFit()
            .frame(width: 40, height: 40)
            .background(Color(.systemGray6))
            .clipShape(.capsule)
            .glassEffect(.regular, in: .capsule)
    }
}

// MARK: - LicenseView

/// Licenses bundled with the app, named `[Name]_[License Type]`.
struct LicenseView: View {
    private struct License: Identifiable {
        let id: String
        let name: String
        let type: String
        let body: String
    }

    private var licenses: [License] {
        let urls = Bundle.main.urls(forResourcesWithExtension: nil, subdirectory: nil) ?? []
        return urls.compactMap { url in
            let stem = url.deletingPathExtension().lastPathComponent
            guard let split = stem.firstIndex(of: "_"),
                  let text = try? String(contentsOf: url, encoding: .utf8) else { return nil }
            return License(id: stem,
                           name: String(stem[stem.startIndex..<split]),
                           type: String(stem[stem.index(after: split)...]),
                           body: text)
        }
        .sorted { $0.name < $1.name }
    }

    var body: some View {
        List {
            if licenses.isEmpty {
                PlainAlert(title: "No licenses bundled",
                           icon: "doc.text",
                           text: "Drop files named [Name]_[License Type] into the app bundle and they appear here.")
            } else {
                ForEach(licenses) { license in
                    DisclosureGroup {
                        Text(license.body)
                            .font(.footnote.monospaced())
                            .textSelection(.enabled)
                    } label: {
                        NavigationLabel(text: license.name, icon: "doc.text", footer: license.type, showChevron: false)
                    }
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle("Licenses")
        .navigationBarTitleDisplayMode(.inline)
    }
}

import SwiftUI

// A live gallery of every PartyKit component, laid out the way PartyUI's own
// apps do it: a plain List, HeaderDropdown section headers, platters and
// capsule badges. Wired up from Settings ("Party components").
//
// Nothing here is a mock-up — every row is the real component with its real
// defaults, so this doubles as the place to eyeball a change.

struct PartyComponentsView: View {
    /// Collapsed state per section. Keyed by the section title, which is also
    /// what HeaderDropdown persists in AppStorage.
    @State private var expanded: [String: Bool] = [:]

    @State private var plainToggleOn = true
    @State private var inlineDropdownExpanded = true
    @State private var plainToggleInfoOn = false
    @State private var platterToggleOn = true
    @State private var fieldPlain = ""
    @State private var fieldButton = ""
    @State private var iconUpdateOn = false
    @State private var promptResult: String?
    @State private var confirmExit = false

    var body: some View {
        List {
            partySection("Buttons", "Buttons", icon: "hand.tap", itemCount: 8) {
                Button { haptic(.soft) } label: {
                    ButtonLabel(text: "Primary", icon: "star.fill")
                }
                .buttonStyle(PrimaryButtonStyle())

                Button { haptic(.soft) } label: {
                    ButtonLabel(text: "Translucent", icon: "link")
                }
                .buttonStyle(TranslucentButtonStyle())

                Button { haptic(.soft) } label: {
                    ButtonLabel(text: "Fancy", icon: "sparkles")
                }
                .buttonStyle(FancyButtonStyle())

                Button { haptic(.soft) } label: {
                    ButtonLabel(text: "Loading", icon: "showMeProgressPlease")
                }
                .buttonStyle(PrimaryButtonStyle())

                // GetButtonStyle is the "in a cell, next to a label" size.
                NavigationLabel(text: "GetButtonStyle", icon: "arrow.down.circle")
                    .overlay(alignment: .trailing) {
                        Button("GET") { haptic(.light) }
                            .buttonStyle(GetButtonStyle())
                    }

                Button("Disabled primary") {}
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(true)

                Button("Disabled translucent") {}
                    .buttonStyle(TranslucentButtonStyle())
                    .disabled(true)

                Button("Disabled GET") {}
                    .buttonStyle(GetButtonStyle())
                    .disabled(true)
            }

            partySection("Text fields", "Text fields", icon: "character.cursor.ibeam", itemCount: 2) {
                TextField("TextFieldBackground", text: $fieldPlain)
                    .modifier(TextFieldBackground())

                TextFieldButton(
                    textField: TextField("TextFieldButton", text: $fieldButton),
                    button: Button {
                        fieldButton = ""
                        haptic(.medium)
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                )

                TextField("Disabled", text: .constant(""))
                    .modifier(TextFieldBackground())
                    .disabled(true)
            }

            partySection("Labels", "Labels", icon: "tag", itemCount: 4) {
                HeaderLabel(text: "HeaderLabel", icon: "textformat")
                    .frame(maxWidth: .infinity, alignment: .leading)

                NavigationLabel(text: "NavigationLabel",
                                icon: "chevron.forward.square",
                                footer: "With a footer and a chevron")

                NavigationLabel(text: "NavigationLabel", icon: "chevron.forward.square", showChevron: false)

                // HeaderDropdown is what every section header above is: a
                // collapsible label that remembers its state in AppStorage.
                HeaderDropdown(text: "HeaderDropdown (inline)",
                               icon: "chevron.down.circle",
                               isExpanded: $inlineDropdownExpanded,
                               useItemCount: true,
                               itemCount: 3)
                    .frame(maxWidth: .infinity, alignment: .leading)

                ButtonLabel(text: "ButtonLabel", icon: "hand.point.up.left")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            partySection("Platters and toggles", "Platters and toggles", icon: "switch.2", itemCount: 3) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("SectionPlatter")
                        .font(.headline)
                    Text("Groups several elements into one section without a List row.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 8) {
                        InfoBadge(text: "Badge", icon: "circle.fill")
                        InfoBadge(text: "New", icon: "sparkle", color: .green)
                    }
                }
                .modifier(SectionPlatter())
                .listRowInsets(EdgeInsets.sectionInsets)

                PlainToggle(text: "PlainToggle",
                            icon: "rectangle.on.rectangle",
                            isOn: $plainToggleOn)

                PlainToggle(text: "PlainToggle with info",
                            icon: "info.circle",
                            infoType: .info,
                            infoTitle: "PlainToggle",
                            infoMessage: "The ⓘ button opens Alertinator. Same for .warning.",
                            isOn: $plainToggleInfoOn)

                PlatterToggle(text: "PlatterToggle",
                              icon: "checkmark.seal",
                              color: .blue,
                              infoType: .info,
                              infoTitle: "PlatterToggle",
                              infoMessage: "A tappable row with a checkmark instead of a switch.",
                              isOn: $platterToggleOn)

                PlatterToggle(text: "PlatterToggle (warning)",
                              icon: "exclamationmark.triangle",
                              color: .orange,
                              infoType: .warning,
                              infoTitle: "Careful",
                              infoMessage: "infoType: .warning swaps the ⓘ for a ⚠️.",
                              isOn: .constant(false))
            }

            partySection("Terminal", "Terminal", icon: "terminal", itemCount: 2) {
                VStack(alignment: .leading, spacing: 8) {
                    TerminalHeader(text: "TerminalHeader", icon: "terminal", color: .green)
                    ScrollView {
                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(Array(terminalLines.enumerated()), id: \.offset) { _, line in
                                Text(line)
                                    .font(.caption.monospaced())
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .modifier(TerminalPlatter())

                PlainAlert(title: "TinyInfoPlatter",
                           icon: "info.circle",
                           text: "A small piece of info directly under the terminal platter.")

                Text("Scan finished — 1,204 files, 41 albums, 3 missing.")
                    .font(.footnote)
                    .modifier(TinyInfoPlatter())
            }

            partySection("Information", "Information", icon: "info.square", itemCount: 4) {
                CompactAlert(title: "CompactAlert",
                             icon: "checkmark.circle.fill",
                             text: "An alert with its own background.")

                CompactAlert(title: "CompactAlert",
                             icon: "exclamationmark.triangle.fill",
                             text: "Tinted per use.",
                             color: .orange)

                PlainAlert(title: "PlainAlert",
                           icon: "questionmark.circle",
                           text: "No background — for plain List views.")

                HStack(spacing: 8) {
                    InfoBadge(text: "InfoBadge", icon: "sparkles")
                    InfoBadge(text: "Tinted", icon: "paintpalette.fill", color: .purple)
                    InfoBadge(text: "Count 12", icon: "number")
                }

                HStack(spacing: 14) {
                    AppIcon(image: Image(uiImage: AppInfo.appIcon ?? UIImage()))
                    Text("AppIcon")
                    Spacer()
                }
            }

            partySection("Extras", "Extras", icon: "shippingbox", itemCount: 4) {
                HStack(spacing: 14) {
                    VStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: cornerRad.component)
                            .fill(Color(.secondarySystemBackground))
                            .frame(width: 64, height: 64)
                        Text("cornerRad.component\n\(Int(cornerRad.component))")
                            .font(.caption2)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.secondary)
                    }
                    VStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: cornerRad.platter)
                            .fill(Color(.secondarySystemBackground))
                            .frame(width: 64, height: 64)
                        Text("cornerRad.platter\n\(Int(cornerRad.platter))")
                            .font(.caption2)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.secondary)
                    }
                    VStack(spacing: 6) {
                        Image(systemName: iconUpdateOn ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 40))
                            .animation(.iconUpdate, value: iconUpdateOn)
                        Text("Animation.iconUpdate")
                            .font(.caption2)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.secondary)
                    }
                    .onTapGesture { iconUpdateOn.toggle() }
                }

                Text("EdgeInsets.sectionInsets = \(Int(EdgeInsets.sectionInsets.top)) / \(Int(EdgeInsets.sectionInsets.leading)) / \(Int(EdgeInsets.sectionInsets.bottom)) / \(Int(EdgeInsets.sectionInsets.trailing))")
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)

                ZStack(alignment: .bottom) {
                    VStack(spacing: 8) {
                        ForEach(0..<6, id: \.self) { i in
                            Text("Scrolling content \(i + 1)")
                                .font(.footnote)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    Text("OverlayBackground")
                        .font(.body.weight(.medium))
                        .modifier(OverlayBackground(stickBottomPadding: true))
                }
                .frame(height: 170)
                .clipped()
            }

            partySection("Settings cells", "Settings cells", icon: "gearshape.2", itemCount: 3) {
                AppInfoCell(build: AppInfo.appBuild)

                LinkCreditCell(name: "PartyUI",
                               description: "The component set this screen reimplements.",
                               url: "https://github.com/jailbreakdotparty/PartyUI")

                LinkCreditCell(name: "No URL",
                               description: "A credit cell with nothing to open.")

                NavigationLink {
                    LicenseView()
                } label: {
                    NavigationLabel(text: "LicenseView",
                                    icon: "doc.text",
                                    footer: "Reads [Name]_[Type] files from the bundle",
                                    showChevron: false)
                }
            }

            partySection("Functions", "Functions", icon: "function", itemCount: 6) {
                Description("Alertinator — UIKit alerts, so they present over any sheet.")

                Button("alert(title:body:)") {
                    Alertinator.shared.alert(title: "Alertinator",
                                             body: "Alertinator.shared.alert(title:body:)")
                }
                .buttonStyle(TranslucentButtonStyle())

                Button("alert(… action:)") {
                    Alertinator.shared.alert(title: "Delete?",
                                             body: "This one gets an OK action and a Cancel.",
                                             actionLabel: "Delete") {
                        Haptic.shared.notify(.success)
                    }
                }
                .buttonStyle(TranslucentButtonStyle())

                Button("prompt(…)") {
                    Alertinator.shared.prompt(title: "What should it be called?",
                                              placeholder: "Name") { result in
                        promptResult = result
                    }
                }
                .buttonStyle(TranslucentButtonStyle())

                if let promptResult {
                    InfoBadge(text: "prompt returned: \(promptResult)", icon: "text.cursor", color: .green)
                }

                Description("Hapticinator — .soft / .medium / .heavy, and .notify(.success/.warning/.error).")
                HStack(spacing: 8) {
                    Button("soft") { haptic(.soft) }.buttonStyle(GetButtonStyle())
                    Button("medium") { haptic(.medium) }.buttonStyle(GetButtonStyle())
                    Button("heavy") { haptic(.heavy) }.buttonStyle(GetButtonStyle())
                }

                Description("Shareinator — the share sheet for a file URL.")
                Button("presentShareSheet(with:)") { shareSomething() }
                    .buttonStyle(TranslucentButtonStyle())

                Description("Exitinator — suspends the app like a real close, then exits. No crash report, no “reopen” dialog, because nothing crashed.")
                Button("exitinator()") { confirmExit = true }
                    .buttonStyle(PrimaryButtonStyle(color: .red))
            }
        }
        .listStyle(.plain)
        .navigationTitle("Components")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("Exit the app?", isPresented: $confirmExit, titleVisibility: .visible) {
            Button("Exit now", role: .destructive) { exitinator() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("exitinator() tears the app down the way PartyUI does.")
        }
    }

    // MARK: - Pieces

    private var terminalLines: [String] {
        [
            "[09:41:02] PartyKit: components view appeared",
            "[09:41:02] Loading 34 components",
            "[09:41:02]   buttons ............. 4 styles",
            "[09:41:02]   labels .............. 5",
            "[09:41:02]   toggles ............. 2",
            "[09:41:02]   platters ............ 4",
            "[09:41:02]   cells ............... 4",
            "[09:41:03] TerminalPlatter: height 250, radius 22",
            "[09:41:03] TinyInfoPlatter: attached",
            "[09:41:03] Ready."
        ]
    }

    /// A section whose header is a HeaderDropdown, like PartyUI's own screens.
    @ViewBuilder
    private func partySection<Content: View>(_ key: String,
                                             _ title: String,
                                             icon: String,
                                             itemCount: Int? = nil,
                                             @ViewBuilder content: () -> Content) -> some View {
        Section {
            if expanded[key] ?? true {
                content()
            }
        } header: {
            HeaderDropdown(text: title,
                           icon: icon,
                           isExpanded: Binding(get: { expanded[key] ?? true },
                                               set: { expanded[key] = $0 }),
                           useItemCount: itemCount != nil,
                           itemCount: itemCount ?? 1)
        }
    }

    private func Description(_ text: String) -> some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func haptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        Haptic.shared.play(style)
    }

    private func shareSomething() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("partykit-share.txt")
        try? "Shared from the PartyKit components view.".write(to: url, atomically: true, encoding: .utf8)
        presentShareSheet(with: url)
    }
}

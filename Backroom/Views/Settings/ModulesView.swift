import SwiftUI

struct ModulesView: View {
    var body: some View {
        NavigationStack {
            ModulesScreen()
        }
        .tint(nil)
        .preferredColorScheme(.dark)
    }
}

struct ModulesScreen: View {
    @ObservedObject private var registry = ModuleRegistry.shared
    @ObservedObject private var community = CommunityModuleSearch.shared
    @State private var customURL = ""
    @State private var installingURL: URL?
    @State private var message: String?
    @State private var detail: ModuleInfo?
    @State private var pending: ModuleRegistry.PendingModule?
    @State private var reviewed: ModuleRegistry.PendingModule?
    @State private var installedReview: UUID?
    @State private var showIcons = false
    @Environment(\.editMode) private var editMode
    private let onContentHeight: ((Double) -> Void)?
    private let focusRequest: Int
    @FocusState private var urlFocused: Bool

    init(onContentHeight: ((Double) -> Void)? = nil, focusRequest: Int = 0) {
        self.onContentHeight = onContentHeight
        self.focusRequest = focusRequest
    }

    private var installedInOrder: [ModuleInfo] {
        ModuleRoles.listed(in: registry.installed)
    }

    private var libraryEntries: [ModuleRegistry.CatalogEntry] {
        ModuleRegistry.catalog.filter { entry in !registry.installed.contains { $0.sourceURL == entry.url } }
    }

    private var communityEntries: [CommunityModules.Entry] {
        CommunityModules.notInstalled(community.entries, installed: registry.installed.map(\.sourceURL)
            + ModuleRegistry.catalog.map(\.url))
    }

    var body: some View {
        List {
            Section {
                GlassFieldBox {
                    TextField("https://…/module.js", text: $customURL)
                        .focused($urlFocused)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.go)
                        .onSubmit { addCustom() }
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }
            ListActionSection(footer: message) {
                Button("Add Module") { addCustom() }
                    .buttonStyle(.universal)
                    .disabled(customURL.trimmingCharacters(in: .whitespaces).isEmpty || registry.isBusy)
            }

            Section {
                ForEach(Array(installedInOrder.enumerated()), id: \.element.moduleID) { index, module in
                    moduleRow(module, rank: index + 1)
                }
                .onMove { from, to in moveModules(from: from, to: to) }
                ForEach(registry.failedToLoad) { failed in
                    VStack(alignment: .leading, spacing: Design.Space.xxs) {
                        Text(failed.moduleID)
                        descriptionText(failed.reason)
                    }
                    .deleteSwipeAction { registry.uninstall(moduleID: failed.moduleID) }
                }
                ForEach(libraryEntries) { entry in
                    libraryRow(entry)
                }
            }

            Section {
                ForEach(communityEntries) { entry in
                    communityRow(entry)
                }
                if communityEntries.isEmpty, let note = community.note {
                    descriptionText(note)
                }
            } header: {
                Text(CommunityModules.title)
            } footer: {
                Text(CommunityModules.unverified)
            }

            ConnectAgentSection()
        }
        .listBoxGap()
        .contentMargins(.top, onContentHeight == nil ? nil : GlassField.inset - GlassField.listFirstBoxTop, for: .scrollContent)
        .onChange(of: focusRequest) { _, _ in urlFocused = true }
        .scrollBounceBehavior(.basedOnSize)
        .onScrollGeometryChange(for: Double.self) { $0.contentSize.height + GlassField.inset - GlassField.listFirstBoxTop + GlassField.inset } action: { _, height in
            onContentHeight?(height)
        }
        .navigationTitle("Modules")
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .pageDestination(item: $detail) { ModuleSettingsView(module: $0) }
        .sheet(isPresented: $showIcons) { ModuleKindsSheet() }
        .sheet(item: $pending, onDismiss: dropPending) { module in
            ModuleReviewSheet(module: module) { confirm(module) }
        }
        .onAppear { registry.warmUp() }
        .task { await community.load() }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                EditButton()
            }
            ToolbarItem(placement: .topBarTrailing) {
                TopBarButton(systemName: "list.bullet.rectangle", label: "What the icons mean") { showIcons = true }
            }
        }
    }

    private func moduleRow(_ module: ModuleInfo, rank: Int) -> some View {
        let art = module.hasCapability("animatedArtwork")
        return HStack(spacing: Design.Space.ml) {
            Button { detail = module } label: {
                HStack(spacing: Design.Space.ml) {
                    Text("\(rank)")
                        .font(.footnote.weight(.semibold).monospacedDigit())
                        .foregroundStyle(.white)
                        .frame(width: Design.Settings.moduleRankWidth)
                    VStack(alignment: .leading, spacing: Design.Space.xxs) {
                        Text(module.name)
                        descriptionText(summary(module.description, roles: module.roles, art: art))
                        jobIcons(ModuleKind.kinds(capabilities: module.capabilities))
                    }
                    Spacer(minLength: 8)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if editMode?.wrappedValue.isEditing != true {
                Toggle("", isOn: Binding(
                    get: { module.roles.contains { ModuleRoles.isOn(module.moduleID, $0) } },
                    set: { on in
                        for role in module.roles {
                            ModuleRoles.setOn(on, moduleID: module.moduleID, role: role)
                        }
                        registry.rolesChanged()
                    }))
                    .labelsHidden()
                    .tint(ModSettings.accent)
            }
        }
    }

    private func libraryRow(_ entry: ModuleRegistry.CatalogEntry) -> some View {
        HStack(spacing: Design.Space.l) {
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                Text(entry.name)
                descriptionText(entry.description)
                jobIcons(entry.roles.map(\.kind) + (entry.kind == "Artwork" ? [.animatedArtwork] : []))
            }
            Spacer(minLength: 8)
            if installingURL == entry.url {
                ProgressView()
            } else {
                Button("Get") { install(entry.url) }
                    .font(.subheadline.weight(.semibold))
                    .buttonStyle(.universalCompact)
                    .disabled(installingURL != nil || registry.isBusy)
            }
        }
    }

    private func communityRow(_ entry: CommunityModules.Entry) -> some View {
        HStack(spacing: Design.Space.l) {
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                Text(entry.name)
                descriptionText(entry.description.isEmpty ? entry.owner : "\(entry.owner) · \(entry.description)")
            }
            Spacer(minLength: Design.Space.m)
            if installingURL == entry.moduleURL {
                ProgressView()
            } else {
                Button("Get") { install(entry.moduleURL) }
                    .font(.subheadline.weight(.semibold))
                    .buttonStyle(.universalCompact)
                    .disabled(installingURL != nil || registry.isBusy)
            }
        }
    }

    private func moveModules(from: IndexSet, to: Int) {
        ModuleRoles.move(from: Array(from), to: to, in: registry.installed)
        registry.rolesChanged()
    }

    private func summary(_ description: String?, roles: [ModuleRole], art: Bool) -> String {
        if let description, !description.isEmpty { return description }
        return (roles.map(\.shortName) + (art ? ["Album art"] : [])).joined(separator: ", ")
    }

    private func descriptionText(_ text: String) -> some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .lineLimit(2)
    }

    private func jobIcons(_ kinds: [ModuleKind]) -> some View {
        HStack(spacing: Design.Space.s) {
            ForEach(kinds, id: \.self) { Image(icon: $0.help.icon) }
        }
        .font(.caption)
        .foregroundStyle(.secondary)
    }

    private func install(_ url: URL) {
        message = nil
        installingURL = url
        Task {
            do {
                show(try await registry.review(from: url))
                installingURL = nil
            } catch {
                installingURL = nil
                message = ErrorNotice.text(error)
            }
        }
    }

    private func show(_ module: ModuleRegistry.PendingModule) {
        reviewed = module
        pending = module
    }

    private func confirm(_ module: ModuleRegistry.PendingModule) {
        do {
            let info = try registry.install(module)
            if customURL.trimmingCharacters(in: .whitespacesAndNewlines) == module.url.absoluteString { customURL = "" }
            message = "Installed \(info.name)."
        } catch {
            message = ErrorNotice.text(error)
        }
        installedReview = module.id
        pending = nil
    }

    private func dropPending() {
        if let module = reviewed, module.id != installedReview { registry.cancel(module) }
        reviewed = nil
    }

    private func addCustom() {
        let text = customURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        message = nil
        Task {
            do {
                show(try await registry.reviewModule(urlString: text))
            } catch {
                message = ErrorNotice.text(error)
            }
        }
    }
}

private extension ModuleRole {
    var kind: ModuleKind {
        switch self {
        case .catalog: .catalog
        case .streaming: .streaming
        case .lyrics: .lyrics
        case .trackers: .trackers
        case .scrobble: .scrobble
        case .imports: .importLists
        }
    }

    var shortName: String {
        switch self {
        case .catalog: "Search"
        case .streaming: "Streaming"
        case .lyrics: "Lyrics"
        case .trackers: "Trackers"
        case .scrobble: "Scrobbling"
        case .imports: "Import"
        }
    }
}

extension ModuleInfo {
    /// Every job this module can do.
    var roles: [ModuleRole] {
        ModuleRole.allCases.filter { !$0.capabilities.isDisjoint(with: Set(capabilities)) }
    }
}


/// A module's declared settings, rendered by type and handed back to the
/// module on every call as `context.settings.<key>.value`.
private struct ModuleSettingsView: View {
    let module: ModuleInfo
    @State private var values: [String: String] = [:]

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            Section {
                LabeledContent("Version", value: module.version)
                if let author = module.author, !author.isEmpty {
                    LabeledContent("Author", value: author)
                }
                LabeledContent("Talks To", value: ModuleHosts.talksTo(module.hosts))
                if webPage(for: module.sourceURL) == nil {
                    LabeledContent("Source", value: "Built in")
                }
            } header: {
                Text("About")
            } footer: {
                VStack(alignment: .leading, spacing: Design.Space.s) {
                    if let description = module.description, !description.isEmpty { Text(description) }
                    if let web = webPage(for: module.sourceURL) {
                        Text(.init("[View source on \(web.host ?? "the web")](\(web.absoluteString))"))
                            .tint(ModSettings.accent)
                    }
                }
            }

            ForEach(module.settings, id: \.key) { setting in
                Section {
                    control(for: setting)
                } footer: {
                    if let description = setting.description {
                        Text(description)
                    }
                }
            }

            ListActionSection {
                DestructiveButton("Remove Module") {
                    ModuleRegistry.shared.uninstall(moduleID: module.moduleID)
                    dismiss()
                }
            }
        }
        .listBoxGap()
        .navigationTitle(module.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            for setting in module.settings {
                values[setting.key] = ModuleEngine.settingValue(module, key: setting.key)
                    ?? setting.defaultValue ?? ""
            }
        }
    }

    /// Where the module came from, as a page worth opening: GitHub raw files
    /// map to their normal file page; other http(s) URLs open as-is; bundled
    /// modules (bundled://) have none.
    private func webPage(for url: URL) -> URL? {
        guard let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https" else { return nil }
        if url.host == "raw.githubusercontent.com" {
            let parts = url.path.split(separator: "/").map(String.init) // user, repo, branch, path…
            if parts.count >= 4 {
                return URL(string: "https://github.com/\(parts[0])/\(parts[1])/blob/" + parts[2...].joined(separator: "/"))
            }
        }
        return url
    }

    private func binding(_ key: String) -> Binding<String> {
        return Binding(get: { values[key] ?? "" }, set: { new in
            values[key] = new
            ModuleEngine.setSettingValue(new, module: module, key: key)
            ModuleRegistry.shared.clearStreamCache() // e.g. a new quality must re-resolve
        })
    }

    @ViewBuilder
    private func control(for setting: ModuleSetting) -> some View {
        switch setting.type {
        case "toggle":
            Toggle(setting.label, isOn: Binding(
                get: { values[setting.key] == "true" },
                set: { binding(setting.key).wrappedValue = $0 ? "true" : "false" }))
        case "secret", "password":
            SecureField(setting.label, text: binding(setting.key))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        case "text":
            TextField(setting.label, text: binding(setting.key))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        default: // "selector" and anything unknown that ships options
            if setting.options.isEmpty {
                TextField(setting.label, text: binding(setting.key))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            } else {
                Picker(setting.label, selection: binding(setting.key)) {
                    ForEach(setting.options, id: \.value) { Text($0.label).tag($0.value) }
                }
                .tint(.white)
            }
        }
    }
}

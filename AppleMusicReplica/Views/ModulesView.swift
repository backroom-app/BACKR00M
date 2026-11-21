import SwiftUI

/// The Modules screen as a sheet (from Search). Same screen as Settings > Modules.
struct ModulesView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ModulesScreen()
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }
                    }
                }
        }
        .preferredColorScheme(.dark)
    }
}

struct ModulesScreen: View {
    @ObservedObject private var registry = ModuleRegistry.shared
    @State private var customURL = ""
    @State private var installingURL: URL?
    @State private var message: String?
    @State private var detail: ModuleInfo?
    @State private var showIcons = false
    @Environment(\.editMode) private var editMode

    private var installedInOrder: [ModuleInfo] {
        var seen = Set<String>()
        var list: [ModuleInfo] = []
        for role in ModuleRole.allCases {
            for module in ModuleRoles.eligible(role, in: registry.installed) where seen.insert(module.moduleID).inserted {
                list.append(module)
            }
        }
        return list + registry.installed.filter { !seen.contains($0.moduleID) }
    }

    private var libraryEntries: [ModuleRegistry.CatalogEntry] {
        ModuleRegistry.catalog.filter { entry in !registry.installed.contains { $0.sourceURL == entry.url } }
    }

    var body: some View {
        List {
            Section {
                TextField("https://…/module.js", text: $customURL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.go)
                    .onSubmit { addCustom() }
                Button("Add Module") { addCustom() }
                    .buttonStyle(.universal)
                    .disabled(customURL.trimmingCharacters(in: .whitespaces).isEmpty || registry.isBusy)
                    .universalButtonRow()
            } header: {
                Text("Add by URL")
            } footer: {
                if let message { Text(message) }
            }

            Section {
                ForEach(Array(installedInOrder.enumerated()), id: \.element.moduleID) { index, module in
                    moduleRow(module, rank: index + 1)
                }
                .onMove { from, to in moveModules(from: from, to: to) }
                ForEach(libraryEntries) { entry in
                    libraryRow(entry)
                }
            }
        }
        .navigationTitle("Modules")
        .navigationBarTitleDisplayMode(.inline)
        .usesToolbarBackgroundSetting()
        .navigationDestination(item: $detail) { ModuleSettingsView(module: $0) }
        .onAppear { registry.warmUp() }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                EditButton()
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button { showIcons = true } label: {
                    Image(systemName: "questionmark.circle")
                }
                .accessibilityLabel("What the icons mean")
                .popover(isPresented: $showIcons) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("What the icons mean")
                            .font(.headline)
                        Text("Doc: plays songs. List: finds songs on trackers. Order matters: modules higher up are asked first.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .arrowPopoverStyle(width: 300)
                }
            }
        }
    }

    private func moduleRow(_ module: ModuleInfo, rank: Int) -> some View {
        let art = module.hasCapability("animatedArtwork")
        return HStack(spacing: 10) {
            Button { detail = module } label: {
                HStack(spacing: 10) {
                    Text("\(rank)")
                        .font(.footnote.weight(.semibold).monospacedDigit())
                        .foregroundStyle(.white)
                        .frame(width: 18)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(module.name)
                        descriptionText(summary(module.description, roles: module.roles, art: art))
                        jobIcons(module.roles, art: art)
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
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.name)
                descriptionText(entry.description)
                jobIcons(entry.roles, art: entry.kind == "Artwork")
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

    private func moveModules(from: IndexSet, to: Int) {
        var ids = installedInOrder.map(\.moduleID)
        ids.move(fromOffsets: from, toOffset: to)
        for role in ModuleRole.allCases {
            let roleIDs = Set(ModuleRoles.eligible(role, in: registry.installed).map(\.moduleID))
            ModuleRoles.setOrder(ids.filter { roleIDs.contains($0) }, role: role)
        }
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

    private func jobIcons(_ roles: [ModuleRole], art: Bool) -> some View {
        HStack(spacing: 6) {
            ForEach(roles) { Image(systemName: $0.icon) }
            if art { Image(systemName: "photo") }
        }
        .font(.caption)
        .foregroundStyle(.secondary)
    }

    private func install(_ url: URL) {
        message = nil
        installingURL = url
        Task {
            do {
                let info = try await registry.installModule(from: url)
                installingURL = nil
                message = "Installed \(info.name)."
            } catch {
                installingURL = nil
                message = error.localizedDescription
            }
        }
    }

    private func addCustom() {
        let text = customURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        message = nil
        Task {
            do {
                let info = try await registry.addModule(urlString: text)
                customURL = ""
                message = "Installed \(info.name)."
            } catch {
                message = error.localizedDescription
            }
        }
    }
}

private extension ModuleRole {
    var shortName: String {
        switch self {
        case .catalog: "Search"
        case .streaming: "Streaming"
        case .lyrics: "Lyrics"
        case .trackers: "Trackers"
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
    @State private var verifyResult: [String: String] = [:]

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            Section {
                LabeledContent("Version", value: module.version)
                if let author = module.author, !author.isEmpty {
                    LabeledContent("Author", value: author)
                }
                if webPage(for: module.sourceURL) == nil {
                    LabeledContent("Source", value: "Built in")
                }
            } header: {
                Text("About")
            } footer: {
                VStack(alignment: .leading, spacing: 6) {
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
                    if setting.description != nil || verifyResult[setting.key] != nil {
                        Text([setting.description, verifyResult[setting.key]]
                            .compactMap { $0 }.joined(separator: "\n"))
                    }
                }
            }

            Section {
                Button("Remove Module", role: .destructive) {
                    ModuleRegistry.shared.uninstall(moduleID: module.moduleID)
                    dismiss()
                }
            }
        }
        .navigationTitle(module.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            for setting in module.settings {
                values[setting.key] = ModuleEngine.settingValue(moduleID: module.moduleID, key: setting.key,
                                                                secret: setting.type == "debrid")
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
        let secret = module.settings.first { $0.key == key }?.type == "debrid"
        return Binding(get: { values[key] ?? "" }, set: { new in
            values[key] = new
            ModuleEngine.setSettingValue(new, moduleID: module.moduleID, key: key, secret: secret)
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
        case "text":
            TextField(setting.label, text: binding(setting.key))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        case "debrid":
            SecureField(setting.label, text: binding(setting.key))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            if let action = setting.verifyAction {
                Button("Verify") { verify(setting, action: action) }
                    .disabled((values[setting.key] ?? "").isEmpty)
            }
        default: // "selector" and anything unknown that ships options
            if setting.options.isEmpty {
                TextField(setting.label, text: binding(setting.key))
            } else {
                Picker(setting.label, selection: binding(setting.key)) {
                    ForEach(setting.options, id: \.value) { Text($0.label).tag($0.value) }
                }
            }
        }
    }

    private func verify(_ setting: ModuleSetting, action: String) {
        let key = values[setting.key] ?? ""
        verifyResult[setting.key] = "Checking…"
        Task { @MainActor in
            do {
                let result = try await ModuleEngine.shared.callAny(
                    moduleID: module.moduleID, method: action, args: [key])
                let ok = (result as? Bool) ?? ((result as? [String: Any])?["valid"] as? Bool) ?? (result != nil)
                verifyResult[setting.key] = ok ? "Key verified." : "The module rejected this key."
            } catch {
                verifyResult[setting.key] = error.localizedDescription
            }
        }
    }
}

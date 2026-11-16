import SwiftUI
import TipKit

/// Module manager sheet (opened from the Search toolbar): installed modules,
/// the built-in open-source catalog, and paste-a-URL installs.
struct ModulesView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var registry = ModuleRegistry.shared
    @State private var customURL = ""
    @State private var installingURL: URL?
    @State private var message: String?

    var body: some View {
        NavigationStack {
            List {
                Section("Installed") {
                    if registry.installed.isEmpty {
                        Text("No modules installed. Pick one from the library below or add a module URL.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(registry.installed) { module in
                            NavigationLink { ModuleSettingsView(module: module) } label: { moduleRow(module) }
                                .popoverTip(module.id == registry.installed.first?.id ? ModuleSwipeTip() : nil, arrowEdge: .top)
                                .swipeActions {
                                    Button(role: .destructive) {
                                        ModuleSwipeTip().invalidate(reason: .actionPerformed)
                                        registry.uninstall(moduleID: module.moduleID)
                                    } label: {
                                        Label("Remove", systemImage: "trash")
                                    }
                                }
                        }
                    }
                }

                // The library, by job. A module that does several jobs is listed under each.
                ForEach(ModuleRole.allCases) { role in
                    let entries = ModuleRegistry.catalog.filter { $0.roles.contains(role) }
                    if !entries.isEmpty {
                        Section {
                            ForEach(entries) { entry in catalogRow(entry, in: role) }
                        } header: {
                            Label(role.title, systemImage: role.icon)
                        } footer: {
                            Text(role.blurb)
                        }
                    }
                }
                if ModuleRegistry.catalog.isEmpty {
                    Section("Module Library") {
                        Text("No modules are listed. Add one by URL below.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                Section {
                    TextField("https://…/module.js", text: $customURL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.go)
                        .onSubmit { addCustom() }
                    Button("Add Module") { addCustom() }
                    .disabled(customURL.trimmingCharacters(in: .whitespaces).isEmpty
                        || registry.isBusy)
                } header: {
                    Text("Add by URL")
                } footer: {
                    if let message { Text(message) }
                }
            }
            .navigationTitle("Modules")
            .navigationBarTitleDisplayMode(.inline)
            .usesToolbarBackgroundSetting()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .onAppear { registry.warmUp() }
        }
        .preferredColorScheme(.dark)
    }

    private func moduleRow(_ module: ModuleInfo) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(module.name)
            Text(moduleSummary(module))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }

    /// The jobs this module does, as one plain secondary line.
    private func moduleSummary(_ module: ModuleInfo) -> String {
        let jobs = module.roles.map(\.title)
        return jobs.isEmpty ? "No jobs found" : jobs.joined(separator: ", ")
    }

    private func catalogRow(_ entry: ModuleRegistry.CatalogEntry, in role: ModuleRole) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.name)
                let others = entry.roles.filter { $0 != role }
                if !others.isEmpty {
                    Text("Also: " + others.map(\.title).joined(separator: ", "))
                        .font(.caption)
                        .foregroundStyle(ModSettings.storedAccent())
                }
                Text(entry.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            Spacer(minLength: 8)
            if registry.installed.contains(where: { $0.sourceURL == entry.url }) {
                Text("Installed")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else if installingURL == entry.url {
                ProgressView()
            } else {
                Button("Get") { install(entry.url) }
                    .font(.subheadline.weight(.semibold))
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.capsule)
                    .tint(.white)
                    .disabled(installingURL != nil || registry.isBusy)
            }
        }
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
                    // The source as a plain footer link in the app accent.
                    if let web = webPage(for: module.sourceURL) {
                        Link("View source on \(web.host ?? "the web")", destination: web)
                            .tint(ModSettings.themeRed)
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

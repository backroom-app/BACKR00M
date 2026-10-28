import SwiftUI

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
                            moduleRow(module)
                                .swipeActions {
                                    Button(role: .destructive) {
                                        registry.uninstall(moduleID: module.moduleID)
                                    } label: {
                                        Label("Remove", systemImage: "trash")
                                    }
                                }
                        }
                    }
                }

                Section("Module Library") {
                    Text("Plaintext 8SPINE modules — sources add search + streaming to the Search tab; artwork modules feed animated lock-screen covers.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    ForEach(ModuleRegistry.catalog) { entry in
                        catalogRow(entry)
                    }
                }

                Section("Add by URL") {
                    TextField("https://…/module.8spine", text: $customURL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.go)
                        .onSubmit { addCustom() }
                    Button {
                        addCustom()
                    } label: {
                        Label("Add Module", systemImage: "plus.circle")
                    }
                    .disabled(customURL.trimmingCharacters(in: .whitespaces).isEmpty
                        || registry.isBusy)
                }

                if let message {
                    Section {
                        Text(message)
                            .font(.footnote)
                            .foregroundStyle(message.hasPrefix("Installed")
                                ? .green : .orange)
                    }
                }
            }
            .scrollContentBackground(.hidden)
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
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 6) {
                Text(module.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text("v\(module.version)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: 6) {
                badge(module.type == "ARTWORK" ? "Artwork" : "Source")
                ForEach(capabilityLabels(module.capabilities), id: \.self) { label in
                    badge(label)
                }
                ForEach(module.labels.prefix(2), id: \.self) { label in
                    badge(label)
                }
                Text((module.sourceURL.host ?? "") + module.sourceURL.path)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 2)
    }

    private func catalogRow(_ entry: ModuleRegistry.CatalogEntry) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(entry.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    badge(entry.kind)
                    if entry.verified {
                        Image(systemName: "checkmark.shield.fill")
                            .font(.system(size: 11))
                            .foregroundStyle(.green)
                            .accessibilityLabel("Verified open-source module")
                    }
                }
                Text(entry.description)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                Text(entry.source)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            Spacer(minLength: 8)
            if registry.installed.contains(where: { $0.sourceURL == entry.url }) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else {
                Button {
                    install(entry.url)
                } label: {
                    Text(installingURL == entry.url ? "Installing…" : "Install")
                        .font(.system(size: 13, weight: .semibold))
                }
                .disabled(installingURL != nil || registry.isBusy)
                .buttonStyle(.bordered)
                .tint(ModSettings.themeRed)
            }
        }
        .padding(.vertical, 2)
    }

    /// Human labels for a module's derived capabilities.
    private func capabilityLabels(_ capabilities: [String]) -> [String] {
        capabilities.compactMap { cap in
            switch cap {
            case "search": return "Search"
            case "album": return "Albums"
            case "artist": return "Artists"
            case "playlist": return "Playlists"
            case "animatedArtwork": return "Animated"
            default: return nil
            }
        }
    }

    private func badge(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.system(size: 9, weight: .bold))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Capsule().fill(.white.opacity(0.1)))
            .foregroundStyle(.secondary)
    }

    private func install(_ url: URL) {
        message = nil
        installingURL = url
        Task {
            do {
                let info = try await registry.installModule(from: url)
                installingURL = nil
                message = "Installed \(info.name). Find it in Search → source chips."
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
                message = "Installed \(info.name). Find it in Search → source chips."
            } catch {
                message = error.localizedDescription
            }
        }
    }
}

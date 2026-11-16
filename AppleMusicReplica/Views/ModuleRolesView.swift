import SwiftUI

/// Settings > Modules: one screen, one section per job. A module that does
/// several jobs shows up in each, with its own switch per job.
struct ModuleRolesView: View {
    @ObservedObject private var registry = ModuleRegistry.shared
    @State private var showManager = false

    var body: some View {
        List {
            ForEach(ModuleRole.allCases) { role in
                Section {
                    let modules = ModuleRoles.eligible(role, in: registry.installed)
                    if modules.isEmpty {
                        Text("No module provides this.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    ForEach(modules) { module in
                        Toggle(isOn: Binding(
                            get: { ModuleRoles.isOn(module.moduleID, role) },
                            set: { on in
                                ModuleRoles.setOn(on, moduleID: module.moduleID, role: role)
                                changed()
                            })) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(module.name)
                                let others = module.roles.filter { $0 != role }
                                if !others.isEmpty {
                                    Text("Also: " + others.map(\.title).joined(separator: ", "))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .tint(.green)
                    }
                    .onMove { from, to in
                        var ids = modules.map(\.moduleID)
                        ids.move(fromOffsets: from, toOffset: to)
                        ModuleRoles.setOrder(ids, role: role)
                        changed()
                    }
                } header: {
                    Label(role.title, systemImage: role.icon)
                } footer: {
                    Text(role.blurb)
                }
            }
            Section {
                Button("Add or remove modules") { showManager = true }
            }
        }
        .navigationTitle("Modules")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { EditButton() }
        .usesToolbarBackgroundSetting()
        .sheet(isPresented: $showManager) { ModulesView() }
    }

    private func changed() {
        registry.rolesChanged()   // objectWillChange redraws this screen
    }
}

extension ModuleInfo {
    /// Every job this module can do.
    var roles: [ModuleRole] {
        ModuleRole.allCases.filter { !$0.capabilities.isDisjoint(with: Set(capabilities)) }
    }
}

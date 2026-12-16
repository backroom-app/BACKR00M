import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct EqualizerPresetsScreen: View {
    @ObservedObject private var eq = Equalizer.shared
    @State private var renaming: EQPreset?
    @State private var name = ""

    var body: some View {
        Form {
            Section("Built In") {
                ForEach(EQPresets.builtIn) { preset in row(preset) }
            }
            if !eq.state.userPresets.isEmpty {
                Section("Yours") {
                    ForEach(eq.state.userPresets) { preset in
                        row(preset)
                            .contextMenu {
                                Button("Rename", icon: "pencil") {
                                    name = preset.name
                                    renaming = preset
                                }
                                Button("Delete", icon: "trash", role: .destructive) {
                                    eq.edit { $0.delete(preset.id) }
                                }
                            }
                            .deleteSwipeAction { eq.edit { $0.delete(preset.id) } }
                    }
                }
            }
            ListActionSection(footer: "Reads AutoEQ and Equalizer APO profiles (ParametricEQ.txt or GraphicEQ.txt), so headphone corrections work as they are.") {
                VStack(spacing: Design.Space.m) {
                    Button("Paste Profile", icon: "doc.on.clipboard") { importText(UIPasteboard.general.string) }
                        .buttonStyle(.universal)
                    Button("Import Profile File", icon: "doc") { importFile() }
                        .buttonStyle(.universal)
                    Button("Copy as Text", icon: "doc.on.doc") {
                        UIPasteboard.general.string = eq.exportText
                        Toast.show("Copied as ParametricEQ.txt.")
                    }
                    .buttonStyle(.universal)
                }
            }
        }
        .listBoxGap()
        .navigationTitle("Presets")
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .alert("Rename Preset", isPresented: Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })) {
            TextField("Name", text: $name)
            Button("Cancel", role: .cancel) { renaming = nil }
            Button("Save") {
                if let renaming { eq.edit { $0.rename(renaming.id, to: name) } }
                renaming = nil
            }
        }
    }

    private func row(_ preset: EQPreset) -> some View {
        Button {
            eq.edit { $0.choose(preset.id) }
        } label: {
            HStack {
                Text(preset.name).foregroundStyle(.white)
                Spacer()
                if eq.state.presetID == preset.id {
                    Image(icon: "checkmark").foregroundStyle(.white)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(eq.state.presetID == preset.id ? .isSelected : [])
    }

    private func importFile() {
        guard eq.unlocked else {
            UnlockSheet.show(.feature)
            return
        }
        FilePicker.present(types: [.plainText, .text], multiple: false) { urls in
            guard let url = urls.first else { return }
            importText(try? String(contentsOf: url, encoding: .utf8))
        }
    }

    private func importText(_ text: String?) {
        guard eq.unlocked else {
            UnlockSheet.show(.feature)
            return
        }
        guard let text, let read = eq.importText(text) else {
            Toast.show("That isn't an equalizer profile.")
            return
        }
        let bands = read.settings.mode == .graphic ? EQGraphic.centers.count : read.settings.bands.count
        if read.cut > 0 {
            Toast.show("Imported \(bands) filters. \(read.cut) more didn't fit.")
        } else if read.skipped > 0 {
            Toast.show("Imported \(bands) filters. \(read.skipped) couldn't be read.")
        } else {
            Toast.show("Imported \(bands) filters. Save as Preset to keep them.")
        }
    }
}

struct EqualizerOutputsScreen: View {
    @ObservedObject private var eq = Equalizer.shared

    var body: some View {
        Form {
            Section {
                SettingRow {
                    Toggle("Switch by Output", isOn: Binding(get: { eq.state.followsOutput }, set: { on in eq.edit { $0.followsOutput = on } }))
                    Text("Plugging in headphones or connecting AirPods or a car picks the preset saved for them, and leaving them goes back to the one you picked.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if let output = eq.output {
                Section("Playing To") {
                    Picker(output.name, selection: Binding(get: { eq.state.rule(for: output) ?? "" }, set: { id in
                        eq.edit {
                            $0.assign(output, to: id.isEmpty ? nil : id)
                            $0.moved(to: output)
                        }
                    })) {
                        Text("None").tag("")
                        ForEach(eq.state.presets) { preset in
                            Text(preset.name).tag(preset.id)
                        }
                    }
                    .tint(.white)
                }
            }
            if !eq.state.outputRules.isEmpty {
                Section("Saved") {
                    ForEach(eq.state.outputRules, id: \.self) { rule in
                        LabeledContent(rule.output.name, value: eq.state.preset(rule.presetID)?.name ?? "")
                            .deleteSwipeAction { eq.edit { $0.assign(rule.output, to: nil) } }
                    }
                }
            }
        }
        .listBoxGap()
        .navigationTitle("Outputs")
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
    }
}

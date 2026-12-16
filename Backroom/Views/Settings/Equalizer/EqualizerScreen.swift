import SwiftUI
import UniformTypeIdentifiers

struct EqualizerScreen: View {
    @ObservedObject private var eq = Equalizer.shared
    @ObservedObject private var plan = Lantern.Plan.shared
    @State private var selected: Int?
    @State private var naming = false
    @State private var name = ""

    private var settings: EQSettings { eq.state.settings }

    var body: some View {
        Form {
            Section {
                SettingRow {
                    Toggle("Equalizer", isOn: Binding(get: { eq.state.on }, set: { on in eq.change { $0.on = on } }))
                        .unlockToEdit()
                    note("Shapes every song as it plays: downloads, files on your iPhone and streams. Music videos play as they are.")
                }
            }
            Section {
                EqualizerCurve(settings: settings, selected: $selected) { edit($0) }
                    .unlockToEdit()
                    .listRowInsets(EdgeInsets())
                LabeledContent(eq.state.presetName, value: EQText.headroom(EQHeadroom(settings)))
                    .foregroundStyle(.secondary)
            } footer: {
                Text(settings.mode == .parametric ? "Drag a dot to move its band. Pinch to make the picked band wider or narrower." : "Drag a dot up or down.")
            }
            ListActionSection {
                Button(eq.comparing ? "Equalizer Off While Comparing" : "Compare Without Equalizer") {
                    eq.compare(!eq.comparing)
                }
                .buttonStyle(.universal)
                .disabled(!eq.state.on && eq.unlocked)
                .unlockToEdit()
            }
            Section {
                Picker("Mode", selection: setting(\.mode)) {
                    Text("Parametric").tag(EQMode.parametric)
                    Text("Graphic").tag(EQMode.graphic)
                }
                .pickerStyle(.segmented)
                .unlockToEdit()
            }
            if settings.mode == .graphic {
                EqualizerGraphicBands(settings: settings) { edit($0) }
                    .unlockToEdit()
            } else {
                EqualizerBands(settings: settings, selected: $selected) { edit($0) }
                    .unlockToEdit()
                if settings.bands.count < EQLimits.mostBands {
                    ListActionSection {
                        Button("Add Band", icon: "plus") { addBand() }
                            .buttonStyle(.universal)
                            .unlockToEdit()
                    }
                }
            }
            levelSection
                .unlockToEdit()
            Section("Presets") {
                PageLink { EqualizerPresetsScreen() } label: {
                    LabeledContent("Presets", value: eq.state.presetName)
                }
                PageLink { EqualizerOutputsScreen() } label: {
                    LabeledContent("Outputs", value: eq.output?.name ?? "")
                }
            }
            ListActionSection {
                Button("Save as Preset", icon: "square.and.arrow.down") {
                    name = ""
                    naming = true
                }
                .buttonStyle(.universal)
                .unlockToEdit()
            }
        }
        .listBoxGap()
        .navigationTitle("Equalizer")
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .onDisappear { eq.compare(false) }
        .alert("Save Preset", isPresented: $naming) {
            TextField("Name", text: $name)
            Button("Cancel", role: .cancel) {}
            Button("Save") { eq.change { $0.saveAs(name, id: "user.\(UUID().uuidString)") } }
        }
    }

    private var levelSection: some View {
        Section("Level") {
            SettingRow {
                LabeledContent("Preamp", value: EQText.gain(settings.preamp))
                Slider(value: setting(\.preamp), in: -EQLimits.mostPreamp...EQLimits.mostPreamp, step: 0.5)
            }
            SettingRow {
                Toggle("Auto Headroom", isOn: setting(\.autoHeadroom))
                note("Lowers the level by the curve's biggest boost, so boosting never clips.")
            }
            SettingRow {
                Toggle("Soft Limiter", isOn: setting(\.limiter))
                note("Rounds off peaks just under full level instead of clipping them.")
            }
            SettingRow {
                LabeledContent("Balance", value: balanceText)
                Slider(value: setting(\.balance), in: -1...1, step: 0.05)
            }
        }
    }

    private var balanceText: String {
        let percent = Int((abs(settings.balance) * 100).rounded())
        guard percent > 0 else { return "Center" }
        return settings.balance < 0 ? "Left \(percent)%" : "Right \(percent)%"
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func setting<Value>(_ path: WritableKeyPath<EQSettings, Value>) -> Binding<Value> {
        Binding(get: { eq.state.settings[keyPath: path] }, set: { value in
            var next = eq.state.settings
            next[keyPath: path] = value
            edit(next)
        })
    }

    private func edit(_ next: EQSettings) {
        eq.change { $0.edit(next) }
    }

    private func addBand() {
        var next = settings
        next.bands.append(EQBand(kind: .peak, frequency: EQCurveScale.newBandFrequency(among: next.bands)))
        edit(next)
        selected = next.bands.count - 1
    }
}

struct EqualizerGraphicBands: View {
    let settings: EQSettings
    let change: (EQSettings) -> Void

    var body: some View {
        Section("Bands") {
            ForEach(Array(EQGraphic.centers.enumerated()), id: \.offset) { index, center in
                HStack(spacing: Design.Space.l) {
                    Text(EQText.shortFrequency(center))
                        .font(.footnote.monospacedDigit())
                        .frame(width: Design.Equalizer.bandLabelWidth, alignment: .leading)
                    Slider(value: Binding(get: { settings.graphicGains[index] }, set: { gain in
                        var next = settings
                        next.graphicGains[index] = gain
                        change(next)
                    }), in: -EQCurveScale.shownGain...EQCurveScale.shownGain, step: 0.5)
                    Text(EQText.gain(settings.graphicGains[index]))
                        .font(.footnote.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .frame(width: Design.Equalizer.gainLabelWidth, alignment: .trailing)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}

struct EqualizerBands: View {
    let settings: EQSettings
    @Binding var selected: Int?
    let change: (EQSettings) -> Void

    var body: some View {
        ForEach(Array(settings.bands.enumerated()), id: \.offset) { index, band in
            Section {
                EqualizerBandRows(band: band) { next in
                    var all = settings
                    guard all.bands.indices.contains(index) else { return }
                    all.bands[index] = next
                    selected = index
                    change(all)
                }
                .deleteSwipeAction {
                    var all = settings
                    guard all.bands.indices.contains(index) else { return }
                    all.bands.remove(at: index)
                    selected = nil
                    change(all)
                }
            } header: {
                Text("Band \(index + 1) · \(EQText.kind(band.kind)) · \(EQText.frequency(band.frequency))")
                    .foregroundStyle(selected == index ? Color.white : Palette.secondaryText)
            }
        }
    }
}

struct EqualizerBandRows: View {
    let band: EQBand
    let change: (EQBand) -> Void
    @State private var typing: EQKnob?
    @State private var typed = ""

    var body: some View {
        Group {
            Toggle("On", isOn: Binding(get: { band.on }, set: { on in var next = band; next.on = on; change(next) }))
            Picker("Type", selection: Binding(get: { band.kind }, set: { kind in var next = band; next.kind = kind; change(next) })) {
                ForEach(EQFilterKind.allCases, id: \.self) { kind in
                    Text(EQText.kind(kind)).tag(kind)
                }
            }
            .tint(.white)
            slider("Frequency", .frequency, value: EQText.frequency(band.frequency))
            if band.kind.hasGain {
                slider("Gain", .gain, value: EQText.gain(band.gain))
            }
            slider("Q", .q, value: String(format: "%.2f", band.q))
        }
        .alert(typing.map(title) ?? "", isPresented: Binding(get: { typing != nil }, set: { if !$0 { typing = nil } })) {
            TextField(typing.map(title) ?? "", text: $typed)
                .keyboardType(.numbersAndPunctuation)
            Button("Cancel", role: .cancel) { typing = nil }
            Button("Set") {
                if let typing, let next = EQSlider.typed(band, typing, typed) { change(next) }
                typing = nil
            }
        }
    }

    private func slider(_ name: String, _ knob: EQKnob, value: String) -> some View {
        SettingRow {
            LabeledContent(name) {
                Button(value) {
                    typed = ""
                    typing = knob
                }
                .buttonStyle(.plain)
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .accessibilityHint("Type a value")
            }
            Slider(value: Binding(get: { EQSlider.position(band, knob) }, set: { position in
                change(EQSlider.moved(band, knob, to: position))
            }), in: 0...1)
            .accessibilityValue(value)
        }
    }

    private func title(_ knob: EQKnob) -> String {
        switch knob {
        case .frequency: "Frequency (Hz)"
        case .gain: "Gain (dB)"
        case .q: "Q"
        }
    }
}

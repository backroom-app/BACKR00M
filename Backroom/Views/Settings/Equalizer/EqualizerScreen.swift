import SwiftUI
import UniformTypeIdentifiers

struct EqualizerScreen: View {
    @ObservedObject private var eq = Equalizer.shared
    @State private var selected: Int?
    @State private var naming = false
    @State private var name = ""

    private var settings: EQSettings { eq.state.settings }

    var body: some View {
        Form {
            Section {
                SettingRow {
                    Toggle("Equalizer", isOn: Binding(get: { eq.state.on }, set: { on in eq.edit { $0.on = on } }))
                    note("Shapes every song as it plays: downloads, files on your iPhone and streams. Music videos play as they are.")
                }
            }
            Section {
                EqualizerCurve(settings: settings, selected: $selected) { edit($0) }
                    .lockedTap(!eq.unlocked)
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
                .disabled(!eq.state.on)
            }
            Section {
                Picker("Mode", selection: setting(\.mode)) {
                    Text("Parametric").tag(EQMode.parametric)
                    Text("Graphic").tag(EQMode.graphic)
                }
                .pickerStyle(.segmented)
                .lockedTap(!eq.unlocked)
            }
            if settings.mode == .graphic {
                EqualizerGraphicBands(settings: settings) { edit($0) }
            } else {
                EqualizerBands(settings: settings, selected: $selected) { edit($0) }
                if settings.bands.count < EQLimits.mostBands {
                    ListActionSection {
                        Button("Add Band", icon: "plus") { addBand() }
                            .buttonStyle(.universal)
                    }
                }
            }
            levelSection
            Section("Presets") {
                NavigationLink { EqualizerPresetsScreen() } label: {
                    LabeledContent("Presets", value: eq.state.presetName)
                }
                NavigationLink { EqualizerOutputsScreen() } label: {
                    LabeledContent("Outputs", value: eq.output?.name ?? "")
                }
            }
            ListActionSection {
                Button("Save as Preset", icon: "square.and.arrow.down") {
                    guard eq.unlocked else {
                        UnlockSheet.show(.feature)
                        return
                    }
                    name = ""
                    naming = true
                }
                .buttonStyle(.universal)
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
            Button("Save") { eq.edit { $0.saveAs(name, id: "user.\(UUID().uuidString)") } }
        }
    }

    private var levelSection: some View {
        Section("Level") {
            Group {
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
            .lockedTap(!eq.unlocked)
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
        eq.edit { $0.edit(next) }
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
                .lockedTap(!Equalizer.shared.unlocked)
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
                EqualizerBandRows(band: band, locked: !Equalizer.shared.unlocked) { next in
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
    let locked: Bool
    let change: (EQBand) -> Void

    var body: some View {
        rows.lockedTap(locked)
    }

    private var rows: some View {
        Group {
            Toggle("On", isOn: Binding(get: { band.on }, set: { on in var next = band; next.on = on; change(next) }))
            Picker("Type", selection: Binding(get: { band.kind }, set: { kind in var next = band; next.kind = kind; change(next) })) {
                ForEach(EQFilterKind.allCases, id: \.self) { kind in
                    Text(EQText.kind(kind)).tag(kind)
                }
            }
            .tint(.white)
            SettingRow {
                LabeledContent("Frequency", value: EQText.frequency(band.frequency))
                Slider(value: Binding(get: { EQCurveScale.x(band.frequency) }, set: { x in
                    var next = band
                    next.frequency = (EQCurveScale.frequency(x: x)).rounded()
                    change(next.clamped)
                }), in: 0...1)
            }
            if band.kind.hasGain {
                SettingRow {
                    LabeledContent("Gain", value: EQText.gain(band.gain))
                    Slider(value: Binding(get: { band.gain }, set: { gain in var next = band; next.gain = gain; change(next) }),
                           in: -EQLimits.mostGain...EQLimits.mostGain, step: 0.1)
                }
            }
            SettingRow {
                LabeledContent("Width", value: EQText.q(band.q))
                Slider(value: Binding(get: { log(band.q) }, set: { value in
                    var next = band
                    next.q = (exp(value) * 100).rounded() / 100
                    change(next.clamped)
                }), in: log(EQLimits.lowestQ)...log(EQLimits.highestQ))
            }
        }
    }
}

extension View {
    func lockedTap(_ locked: Bool) -> some View {
        modifier(EqualizerLock(locked: locked))
    }
}

private struct EqualizerLock: ViewModifier {
    let locked: Bool

    func body(content: Content) -> some View {
        content
            .allowsHitTesting(!locked)
            .overlay {
                if locked {
                    Rectangle()
                        .fill(.clear)
                        .contentShape(Rectangle())
                        .onTapGesture { UnlockSheet.show(.feature) }
                        .accessibilityAddTraits(.isButton)
                        .accessibilityLabel("Unlock Equalizer")
                }
            }
    }
}

import AVFoundation
import Combine
import Foundation

enum EqualizerAccess {
    @MainActor
    static var allowed: Bool {
        #if DEBUG
        LanternAsk.allows(debug: true) { Lantern.allows(.extras) }
        #else
        LanternAsk.allows(debug: false) { Lantern.allows(.extras) }
        #endif
    }
}

@MainActor
final class Equalizer: ObservableObject {
    static let shared = Equalizer()

    @Published private(set) var state: EQState
    @Published private(set) var output: EQOutput?
    @Published private(set) var comparing = false

    private struct Held {
        weak var item: AVPlayerItem?
        var tapped: Bool
    }

    private let file = SavedFile<EQState>("Equalizer.json", format: .json)
    private var held: [Held] = []
    private var routeWatch: AnyCancellable?

    private init() {
        state = file.value ?? EQState()
        output = Self.currentOutput()
        routeWatch = NotificationCenter.default.publisher(for: AVAudioSession.routeChangeNotification)
            .receive(on: Work.main)
            .sink { [weak self] _ in self?.routeChanged() }
        state.moved(to: output)
        send()
    }

    var unlocked: Bool { EqualizerAccess.allowed }
    var playing: Bool { state.on && unlocked }

    func attach(_ item: AVPlayerItem) -> AVPlayerItem {
        held.removeAll { $0.item == nil }
        held.append(Held(item: item, tapped: false))
        send()
        if playing { tapHeld() }
        return item
    }

    func edit(_ change: (inout EQState) -> Void) {
        guard EQAccess.edits(unlocked: unlocked) else {
            UnlockSheet.show(.feature)
            return
        }
        update(change)
    }

    private func update(_ change: (inout EQState) -> Void) {
        var next = state
        change(&next)
        guard next != state else { return }
        state = next
        file.save(next)
        if playing { tapHeld() }
        send()
    }

    func compare(_ on: Bool) {
        guard comparing != on else { return }
        guard !on || EQAccess.edits(unlocked: unlocked) else {
            UnlockSheet.show(.feature)
            return
        }
        comparing = on
        send()
    }

    func importText(_ text: String) -> EQPresetText.Read? {
        guard EQAccess.edits(unlocked: unlocked) else {
            UnlockSheet.show(.feature)
            return nil
        }
        guard let read = EQPresetText.read(text) else { return nil }
        update { $0.edit(read.settings) }
        return read
    }

    var exportText: String { EQPresetText.written(state.settings) }

    private func send() {
        EqualizerTap.source.set(EQAccess.plays(state, unlocked: unlocked, comparing: comparing))
    }

    private func tapHeld() {
        for index in held.indices where !held[index].tapped {
            guard let item = held[index].item else { continue }
            held[index].tapped = true
            Task { [weak item] in
                guard let asset = item?.asset,
                      let track = try? await asset.loadTracks(withMediaType: .audio).first,
                      let item, item.audioMix == nil,
                      let mix = EqualizerTap.mix(for: track) else { return }
                item.audioMix = mix
            }
        }
    }

    private func routeChanged() {
        let now = Self.currentOutput()
        guard now != output else { return }
        output = now
        update { $0.moved(to: now) }
    }

    private static func currentOutput() -> EQOutput? {
        guard let port = AVAudioSession.sharedInstance().currentRoute.outputs.first else { return nil }
        return EQOutput(uid: port.uid, name: port.portName)
    }
}

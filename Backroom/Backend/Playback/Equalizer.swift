import AVFoundation
import Combine
import Foundation
import UIKit

enum EqualizerAccess {
    @MainActor
    static var allowed: Bool {
        #if DEBUG
        EQGate.unlocked(debug: true) { Lantern.allows(.extras) }
        #else
        EQGate.unlocked(debug: false) { Lantern.allows(.extras) }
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
    private var accessWatch: AnyCancellable?

    private init() {
        state = file.value ?? EQState()
        output = Self.currentOutput()
        routeWatch = NotificationCenter.default.publisher(for: AVAudioSession.routeChangeNotification)
            .receive(on: Work.main)
            .sink { [weak self] _ in self?.routeChanged() }
        accessWatch = Lantern.Plan.shared.objectWillChange.map { _ in () }
            .merge(with: NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification).map { _ in () })
            .receive(on: Work.main)
            .sink { [weak self] _ in self?.accessChanged() }
        state.moved(to: output)
        send()
    }

    var playing: Bool { EQGate.plays(state, unlocked: EqualizerAccess.allowed) }

    var unlocked: Bool { EqualizerAccess.allowed }

    func attach(_ item: AVPlayerItem) -> AVPlayerItem {
        held.removeAll { $0.item == nil }
        held.append(Held(item: item, tapped: false))
        accessChanged()
        return item
    }

    @discardableResult
    func update(_ change: (inout EQState) -> Void) -> Bool {
        guard let next = EQGate.changed(state, unlocked: EqualizerAccess.allowed, change) else { return false }
        apply(next)
        return true
    }

    private func apply(_ next: EQState) {
        guard next != state else { return }
        state = next
        file.save(next)
        accessChanged()
    }

    private func accessChanged() {
        if playing { tapHeld() }
        send()
    }

    func compare(_ on: Bool) {
        guard comparing != on else { return }
        comparing = on
        send()
    }

    func importText(_ text: String) -> EQPresetText.Read? {
        guard let read = EQPresetText.read(text), update({ $0.edit(read.settings) }) else { return nil }
        return read
    }

    var exportText: String { EQPresetText.written(state.settings) }

    private func send() {
        EqualizerTap.source.set(EQPlan(state.settings, on: playing && !comparing))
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
        var next = state
        next.moved(to: now)
        apply(next)
    }

    private static func currentOutput() -> EQOutput? {
        guard let port = AVAudioSession.sharedInstance().currentRoute.outputs.first else { return nil }
        return EQOutput(uid: port.uid, name: port.portName)
    }
}

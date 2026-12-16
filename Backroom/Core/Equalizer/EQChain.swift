import Foundation

struct EQPlan: Equatable, Sendable {
    var bands: [EQBand]
    var gain: Double
    var balance: Double
    var limiter: Bool

    static let bypass = EQPlan(bands: [], gain: 1, balance: 0, limiter: false)

    init(bands: [EQBand], gain: Double, balance: Double, limiter: Bool) {
        self.bands = bands
        self.gain = gain
        self.balance = balance
        self.limiter = limiter
    }

    init(_ settings: EQSettings, on: Bool) {
        guard on else { self = .bypass; return }
        let headroom = EQHeadroom(settings)
        self.init(bands: settings.activeBands, gain: pow(10, headroom.preamp / 20),
                  balance: settings.balance, limiter: settings.limiter)
    }

    var isBypass: Bool {
        bands.isEmpty && abs(gain - 1) < 1e-9 && balance == 0 && !limiter
    }

    func channelGain(_ channel: Int, of channels: Int) -> Double {
        guard channels == 2 else { return gain }
        let side = channel == 0 ? -balance : balance
        return gain * min(1, 1 + side)
    }
}

enum EQLimiter {
    static let knee: Float = 0.891

    static func shaped(_ x: Float) -> Float {
        let size = abs(x)
        guard size > knee else { return x }
        let room = 1 - knee
        let over = (size - knee) / room
        let soft = knee + room * Float(tanh(Double(over)))
        return x < 0 ? -soft : soft
    }
}

struct EQChain: Sendable {
    static let fadeFrames = 1024

    private struct Stage: Sendable {
        var filter: Biquad
        var z1 = 0.0
        var z2 = 0.0

        mutating func run(_ x: Double) -> Double {
            let y = filter.b0 * x + z1
            z1 = filter.b1 * x - filter.a1 * y + z2
            z2 = filter.b2 * x - filter.a2 * y
            return y
        }
    }

    private struct Lane: Sendable {
        var stages: [[Stage]]
        var plan: EQPlan

        init(plan: EQPlan, channels: Int, sampleRate: Double) {
            self.plan = plan
            let filters = plan.bands.map { Biquad.make($0, sampleRate: sampleRate) }
            stages = Array(repeating: filters.map { Stage(filter: $0) }, count: channels)
        }

        mutating func take(stateFrom other: Lane) {
            for channel in stages.indices where channel < other.stages.count {
                for index in stages[channel].indices where index < other.stages[channel].count {
                    stages[channel][index].z1 = other.stages[channel][index].z1
                    stages[channel][index].z2 = other.stages[channel][index].z2
                }
            }
        }

        mutating func run(_ x: Float, channel: Int, gain: Double) -> Float {
            var y = Double(x)
            for index in stages[channel].indices {
                y = stages[channel][index].run(y)
            }
            if !y.isFinite {
                for index in stages[channel].indices {
                    stages[channel][index].z1 = 0
                    stages[channel][index].z2 = 0
                }
                return 0
            }
            let out = Float(y * gain)
            return plan.limiter ? EQLimiter.shaped(out) : out
        }
    }

    let channels: Int
    let sampleRate: Double
    private var lane: Lane
    private var leaving: Lane?
    private var fadeLeft = 0

    init(channels: Int, sampleRate: Double, plan: EQPlan = .bypass) {
        self.channels = max(channels, 1)
        self.sampleRate = sampleRate
        lane = Lane(plan: plan, channels: max(channels, 1), sampleRate: sampleRate)
    }

    var plan: EQPlan { lane.plan }
    var fading: Bool { fadeLeft > 0 }

    mutating func set(_ plan: EQPlan) {
        guard plan != lane.plan else { return }
        var next = Lane(plan: plan, channels: channels, sampleRate: sampleRate)
        if lane.plan.bands.map(\.kind) == plan.bands.map(\.kind) {
            next.take(stateFrom: lane)
        }
        leaving = lane
        lane = next
        fadeLeft = Self.fadeFrames
    }

    mutating func process(channel: Int, _ buffer: UnsafeMutableBufferPointer<Float>, frames: Int) {
        guard channel >= 0, channel < channels else { return }
        let gain = lane.plan.channelGain(channel, of: channels)
        let oldGain = leaving?.plan.channelGain(channel, of: channels) ?? 1
        for frame in 0..<min(frames, buffer.count) {
            let x = buffer[frame]
            var y = lane.run(x, channel: channel, gain: gain)
            let left = fadeLeft - frame
            if left > 0, let z = leaving?.run(x, channel: channel, gain: oldGain) {
                let share = Float(left) / Float(Self.fadeFrames)
                y = y * (1 - share) + z * share
            }
            buffer[frame] = y.isFinite ? y : 0
        }
    }

    mutating func advance(frames: Int) {
        fadeLeft = max(0, fadeLeft - max(frames, 0))
        if fadeLeft == 0 { leaving = nil }
    }
}

import Foundation
import Testing
@testable import BackroomCore

struct EqualizerMathTests {
    private func near(_ a: Double, _ b: Double, _ slack: Double = 1e-9) -> Bool { abs(a - b) <= slack }

    private func same(_ f: Biquad, _ want: [Double]) -> Bool {
        zip([f.b0, f.b1, f.b2, f.a1, f.a2], want).allSatisfy { near($0, $1, 1e-9) }
    }

    @Test func peakCoefficientsMatchTheCookbook() {
        let f = Biquad.make(EQBand(kind: .peak, frequency: 1000, gain: 6, q: 1), sampleRate: 48000)
        #expect(same(f, [1.043953086990, -1.895320723937, 0.867722284760, -1.895320723937, 0.911675371750]), "peak 1 kHz +6 dB Q 1 at 48 kHz is not the RBJ cookbook filter: \(f)")
    }

    @Test func lowShelfCoefficientsMatchTheCookbook() {
        let f = Biquad.make(EQBand(kind: .lowShelf, frequency: 100, gain: 4, q: 0.7071), sampleRate: 44100)
        #expect(same(f, [1.002327529037, -1.981995579217, 0.979921328306, -1.982042314433, 0.982202122127]), "low shelf is not the RBJ cookbook filter: \(f)")
    }

    @Test func highShelfCoefficientsMatchTheCookbook() {
        let f = Biquad.make(EQBand(kind: .highShelf, frequency: 8000, gain: -3, q: 0.7071), sampleRate: 48000)
        #expect(same(f, [0.797556989072, -0.421282638512, 0.176522745673, -0.709102322173, 0.261899418406]), "high shelf is not the RBJ cookbook filter: \(f)")
    }

    @Test func passAndNotchCoefficientsMatchTheCookbook() {
        let low = Biquad.make(EQBand(kind: .lowPass, frequency: 1000, q: 0.7071), sampleRate: 48000)
        let high = Biquad.make(EQBand(kind: .highPass, frequency: 80, q: 0.7071), sampleRate: 48000)
        let notch = Biquad.make(EQBand(kind: .notch, frequency: 60, q: 10), sampleRate: 48000)
        #expect(same(low, [0.003916123487, 0.007832246974, 0.003916123487, -1.815339611663, 0.831004105611]), "low pass: \(low)")
        #expect(same(high, [0.992622472786, -1.985244945573, 0.992622472786, -1.985190517960, 0.985299373185]), "high pass: \(high)")
        #expect(same(notch, [0.999607459104, -1.999153257712, 0.999607459104, -1.999153257712, 0.999214918209]), "notch: \(notch)")
    }

    @Test func aPeakGivesItsGainAtItsFrequency() {
        for gain in [-12.0, -3, 3, 9] {
            let f = Biquad.make(EQBand(kind: .peak, frequency: 2500, gain: gain, q: 2), sampleRate: 48000)
            #expect(near(f.decibels(at: 2500, sampleRate: 48000), gain, 1e-6), "a \(gain) dB peak measures \(f.decibels(at: 2500, sampleRate: 48000)) dB at its own frequency")
            #expect(abs(f.decibels(at: 20, sampleRate: 48000)) < 0.05, "a peak at 2.5 kHz moves 20 Hz")
        }
    }

    @Test func shelvesReachTheirGainAtTheirFarEnd() {
        let low = Biquad.make(EQBand(kind: .lowShelf, frequency: 200, gain: 6), sampleRate: 48000)
        let high = Biquad.make(EQBand(kind: .highShelf, frequency: 2000, gain: -6), sampleRate: 48000)
        #expect(near(low.decibels(at: 5, sampleRate: 48000), 6, 0.01), "low shelf at DC: \(low.decibels(at: 5, sampleRate: 48000))")
        #expect(abs(low.decibels(at: 20000, sampleRate: 48000)) < 0.01, "low shelf moves the top")
        #expect(near(high.decibels(at: 23000, sampleRate: 48000), -6, 0.05), "high shelf at the top: \(high.decibels(at: 23000, sampleRate: 48000))")
        #expect(near(low.decibels(at: 200, sampleRate: 48000), 3, 0.01), "a shelf is half its gain at its corner")
    }

    @Test func aButterworthPassIsThreeDecibelsDownAtItsCorner() {
        let low = Biquad.make(EQBand(kind: .lowPass, frequency: 1000, q: 0.5.squareRoot()), sampleRate: 48000)
        #expect(near(low.decibels(at: 1000, sampleRate: 48000), -3.0103, 0.001), "Butterworth low pass at fc: \(low.decibels(at: 1000, sampleRate: 48000))")
    }

    @Test func aFlatOrSwitchedOffBandDoesNothing() {
        #expect(Biquad.make(EQBand(kind: .peak, frequency: 1000, gain: 0), sampleRate: 48000) == .identity)
        #expect(Biquad.make(EQBand(kind: .lowPass, frequency: 1000, on: false), sampleRate: 48000) == .identity)
    }

    @Test func aBandAboveTheNyquistStaysStable() {
        let f = Biquad.make(EQBand(kind: .peak, frequency: 22000, gain: 6, q: 1), sampleRate: 44100)
        #expect(abs(f.a2) < 1 && abs(f.a1) < 1 + f.a2, "a 22 kHz band at 44.1 kHz makes an unstable filter: \(f)")
        let folded = Biquad.make(EQBand(kind: .peak, frequency: 22000, gain: 6, q: 4), sampleRate: 32000)
        #expect(folded.decibels(at: 10000, sampleRate: 32000) < 1, "a band past the Nyquist folds back onto 10 kHz: \(folded.decibels(at: 10000, sampleRate: 32000)) dB")
    }

    @Test func theCurveAddsItsBands() {
        let bands = [EQBand(kind: .peak, frequency: 100, gain: 4, q: 1), EQBand(kind: .peak, frequency: 100, gain: 2, q: 1)]
        #expect(near(EQResponse.decibels(bands, at: 100), 6, 1e-6), "two peaks at one frequency do not add up")
        let curve = EQResponse.curve(bands, count: 64)
        #expect(curve.count == 64)
        #expect(near(EQResponse.frequencies(count: 64).first ?? 0, 20) && near(EQResponse.frequencies(count: 64).last ?? 0, 20000, 1e-6))
    }

    @Test func autoHeadroomTakesBackTheBiggestBoost() {
        let settings = EQSettings(bands: [EQBand(kind: .peak, frequency: 1000, gain: 6, q: 1)], preamp: 0, autoHeadroom: true)
        let headroom = EQHeadroom(settings)
        #expect(near(headroom.mostBoost, 6, 0.01), "most boost \(headroom.mostBoost)")
        #expect(near(headroom.preamp, -headroom.mostBoost), "auto headroom preamp \(headroom.preamp)")
        #expect(!headroom.mayClip)
        let manual = EQHeadroom(EQSettings(bands: settings.bands, preamp: -2, autoHeadroom: false))
        #expect(near(manual.preamp, -2) && manual.mayClip, "a +6 dB boost with -2 dB preamp must say it may clip")
        let cut = EQHeadroom(EQSettings(bands: [EQBand(kind: .peak, frequency: 1000, gain: -6, q: 1)], preamp: 0, autoHeadroom: true))
        #expect(near(cut.preamp, 0, 1e-6), "a cut alone must not lower the preamp: \(cut.preamp)")
    }

    @Test func graphicModeIsTenOctavePeaks() {
        let settings = EQSettings(mode: .graphic, graphicGains: [3, 0, 0, 0, 0, -4, 0, 0, 0, 0, 7])
        #expect(settings.graphicGains.count == 10)
        #expect(settings.activeBands.map(\.frequency) == [31, 1000])
        #expect(near(EQResponse.decibels(settings.activeBands, at: 1000), -4, 0.3))
    }

    @Test func balanceTurnsDownOnlyTheOtherSide() {
        let plan = EQPlan(bands: [], gain: 1, balance: 0.5, limiter: false)
        #expect(near(plan.channelGain(0, of: 2), 0.5) && near(plan.channelGain(1, of: 2), 1), "balance right: left \(plan.channelGain(0, of: 2)) right \(plan.channelGain(1, of: 2))")
        #expect(near(plan.channelGain(0, of: 1), 1), "balance must not change mono")
    }

    @Test func theLimiterNeverPassesFullScale() {
        for x: Float in [0.5, 0.9, 1, 2, 10, -3] {
            let y = EQLimiter.shaped(x)
            #expect(abs(y) <= 1 && (abs(x) <= EQLimiter.knee ? y == x : abs(y) < abs(x)), "limiter \(x) -> \(y)")
        }
    }

    @Test func theChainMatchesItsFilterOnAnImpulse() {
        let band = EQBand(kind: .peak, frequency: 1000, gain: 6, q: 1)
        let f = Biquad.make(band, sampleRate: 48000)
        var chain = EQChain(channels: 1, sampleRate: 48000, plan: EQPlan(bands: [band], gain: 1, balance: 0, limiter: false))
        var samples: [Float] = [1, 0, 0, 0]
        samples.withUnsafeMutableBufferPointer { chain.process(channel: 0, $0, frames: 4) }
        let h1 = f.b1 - f.a1 * f.b0
        #expect(near(Double(samples[0]), f.b0, 1e-6) && near(Double(samples[1]), h1, 1e-6), "impulse response \(samples)")
    }

    @Test func bypassLeavesTheSoundAlone() {
        var chain = EQChain(channels: 2, sampleRate: 44100)
        var samples: [Float] = [0.25, -0.5, 0.75]
        samples.withUnsafeMutableBufferPointer { chain.process(channel: 1, $0, frames: 3) }
        #expect(samples == [0.25, -0.5, 0.75])
        #expect(EQPlan(EQSettings(bands: [EQBand(frequency: 100, gain: 5)]), on: false).isBypass)
    }

    @Test func aChangeFadesInsteadOfJumping() {
        var chain = EQChain(channels: 1, sampleRate: 48000)
        chain.set(EQPlan(bands: [], gain: 0, balance: 0, limiter: false))
        #expect(chain.fading)
        var samples = [Float](repeating: 1, count: EQChain.fadeFrames)
        samples.withUnsafeMutableBufferPointer { chain.process(channel: 0, $0, frames: EQChain.fadeFrames) }
        chain.advance(frames: EQChain.fadeFrames)
        #expect(samples[0] > 0.99, "a change jumped at once: first sample \(samples[0])")
        #expect(samples[EQChain.fadeFrames / 2] > 0.4 && samples[EQChain.fadeFrames / 2] < 0.6, "the fade is not even: middle \(samples[EQChain.fadeFrames / 2])")
        #expect(!chain.fading)
        var after: [Float] = [1]
        after.withUnsafeMutableBufferPointer { chain.process(channel: 0, $0, frames: 1) }
        #expect(after == [0])
    }
}

import AVFoundation
import MediaToolbox

final class EqualizerTapState {
    var chain: EQChain
    var seen: UInt64 = 0

    init(chain: EQChain) {
        self.chain = chain
    }
}

enum EqualizerTap {
    static let source = RealtimeValue<EQPlan>(.bypass)
    static let slots = RealtimeSlots<EqualizerTapState>(count: 32)

    static func mix(for track: AVAssetTrack) -> AVAudioMix? {
        guard let slot = slots.take() else { return nil }
        var callbacks = MTAudioProcessingTapCallbacks(
            version: kMTAudioProcessingTapCallbacksVersion_0,
            clientInfo: UnsafeMutableRawPointer(bitPattern: slot.number),
            init: { _, clientInfo, storage in storage.pointee = clientInfo },
            finalize: { tap in EqualizerTap.finish(tap) },
            prepare: { tap, _, format in EqualizerTap.prepare(tap, format.pointee) },
            unprepare: { tap in EqualizerTap.unprepare(tap) },
            process: { tap, frames, _, buffers, framesOut, flagsOut in
                EqualizerTap.process(tap, frames, buffers, framesOut, flagsOut)
            })
        var tap: MTAudioProcessingTap?
        let status = MTAudioProcessingTapCreate(kCFAllocatorDefault, &callbacks,
                                                kMTAudioProcessingTapCreationFlag_PostEffects, &tap)
        guard status == noErr, let tap else {
            slots.giveBack(slot.number)
            return nil
        }
        let input = AVMutableAudioMixInputParameters(track: track)
        input.audioTapProcessor = tap
        let mix = AVMutableAudioMix()
        mix.inputParameters = [input]
        return mix
    }

    private static func number(_ tap: MTAudioProcessingTap) -> Int {
        Int(bitPattern: MTAudioProcessingTapGetStorage(tap))
    }

    private static func prepare(_ tap: MTAudioProcessingTap, _ format: AudioStreamBasicDescription) {
        guard let slot = slots.slot(number(tap)) else { return }
        let floats = format.mFormatID == kAudioFormatLinearPCM
            && format.mFormatFlags & kAudioFormatFlagIsFloat != 0
            && format.mFormatFlags & kAudioFormatFlagIsNonInterleaved != 0
            && format.mBitsPerChannel == 32
        guard floats, format.mSampleRate > 0, format.mChannelsPerFrame > 0 else {
            slot.state = nil
            return
        }
        slot.state = EqualizerTapState(chain: EQChain(channels: Int(format.mChannelsPerFrame),
                                                      sampleRate: format.mSampleRate))
    }

    private static func unprepare(_ tap: MTAudioProcessingTap) {
        slots.slot(number(tap))?.state = nil
    }

    private static func finish(_ tap: MTAudioProcessingTap) {
        slots.giveBack(number(tap))
    }

    private static func process(_ tap: MTAudioProcessingTap, _ frames: CMItemCount,
                                _ buffers: UnsafeMutablePointer<AudioBufferList>,
                                _ framesOut: UnsafeMutablePointer<CMItemCount>,
                                _ flagsOut: UnsafeMutablePointer<MTAudioProcessingTapFlags>) {
        let status = MTAudioProcessingTapGetSourceAudio(tap, frames, buffers, flagsOut, nil, framesOut)
        guard status == noErr, let state = slots.slot(number(tap))?.state else { return }
        if let next = source.newer(than: state.seen) {
            state.seen = next.stamp
            state.chain.set(next.value)
        }
        guard !state.chain.plan.isBypass || state.chain.fading else { return }
        let count = Int(framesOut.pointee)
        for (channel, buffer) in UnsafeMutableAudioBufferListPointer(buffers).enumerated() {
            guard let data = buffer.mData else { continue }
            let samples = min(count, Int(buffer.mDataByteSize) / MemoryLayout<Float>.size)
            let floats = UnsafeMutableBufferPointer(start: data.assumingMemoryBound(to: Float.self), count: samples)
            state.chain.process(channel: channel, floats, frames: samples)
        }
        state.chain.advance(frames: count)
    }
}

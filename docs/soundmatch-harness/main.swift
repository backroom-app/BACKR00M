import Foundation
let r = SoundMatch.sampleRate
func song(_ secs: Double, seed: UInt64, extra: (Int, Double) -> (Float, Float) = { _,_ in (0,0) }) -> SoundMatch.Audio {
    var g = seed
    func rnd() -> Float { g = g &* 6364136223846793005 &+ 1442695040888963407; return Float(Int64(bitPattern: g >> 11) % 1000) / 1000 }
    let n = Int(secs * r); var l = [Float](repeating: 0, count: n), rr = l
    let notes: [Double] = (0..<64).map { _ in 110 * pow(2, Double(Int(abs(rnd())*24))/12) }
    for i in 0..<n {
        let t = Double(i)/r; let beat = Int(t*2)
        let f = notes[beat % 64]; let env = Float(exp(-(t*2 - Double(beat))*3))
        let tone = Float(sin(2 * .pi * f * t)) * 0.3 * env + Float(sin(2 * .pi * f*1.5 * t)) * 0.1
        let kick: Float = (beat % 2 == 0) ? Float(sin(2 * .pi * 55 * t)) * env * 0.4 : 0
        let (el, er) = extra(i, t)
        l[i] = tone + kick + el; rr[i] = tone*0.8 + kick + er
    }
    return SoundMatch.Audio(left: l, right: rr)
}
func noise(_ i: Int) -> Float { var x = UInt64(i) &* 2862933555777941757 &+ 3037000493; x ^= x >> 29; return Float(Int64(bitPattern: x) % 10000) / 10000 }
let base = song(180, seed: 1)
func show(_ name: String, _ b: SoundMatch.Audio) { let t = Date(); let v = SoundMatch.compare(base, b); print(name, v.isSame ? "SAME" : "DIFF", String(format: "%.4f", v.differentShare), String(format:"%.2fs", Date().timeIntervalSince(t))) }
show("identical", base)
let pad = 3333
show("shifted+quieter", SoundMatch.Audio(left: [Float](repeating: 0, count: pad) + base.mid.indices.map { (base.mid[$0]+base.side[$0]) * 0.7 }, right: [Float](repeating: 0, count: pad) + base.mid.indices.map { (base.mid[$0]-base.side[$0]) * 0.7 }))
show("faint hiss -60dB", song(180, seed: 1) { i,_ in (noise(i)*0.0005, noise(i+7)*0.0005) })
show("hihat added", song(180, seed: 1) { i,t in let p = t*4 - floor(t*4); let e = Float(exp(-p*40)); return (noise(i)*0.05*e, noise(i)*0.05*e) })
show("synth pad added", song(180, seed: 1) { _,t in let s = Float(sin(2 * .pi * 880 * t))*0.05; return (s, s) })
show("verse changed 10%", song(180, seed: 1) { _,t in t > 60 && t < 78 ? (Float(sin(2 * .pi * 300 * t))*0.2, Float(sin(2 * .pi * 300 * t))*0.2) : (0,0) })
show("panning changed", SoundMatch.Audio(left: base.mid.indices.map { base.mid[$0]+base.side[$0]*0.3 }, right: base.mid.indices.map { base.mid[$0]-base.side[$0]*0.3 }))
show("other song", song(180, seed: 9))
show("longer outro", song(200, seed: 1))

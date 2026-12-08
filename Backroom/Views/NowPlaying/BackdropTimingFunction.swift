import QuartzCore

/// A Core Animation timing function evaluated in Swift, for the backdrop's
/// crossfade. The control points are read from `CAMediaTimingFunction` itself
/// rather than hardcoded, so they are the system's values, not invented ones.
enum BackdropTimingFunction {
    case linear, easeIn, easeOut, easeInEaseOut
    /// The Music binary's goal-lerp curve, read off the integrator's instructions (0x8c7408).
    case smoothstep
    /// The Music binary's crossfade curve, read off the constructor call (0x8bbac8): (0, 0, 0.3, 1).
    case custom

    private var caName: CAMediaTimingFunctionName {
        switch self {
        case .linear:        return .linear
        case .easeIn:        return .easeIn
        case .easeOut:       return .easeOut
        case .easeInEaseOut: return .easeInEaseOut
        case .smoothstep:    return .linear   // never reached; handled before the bezier solve
        case .custom:        return .linear   // ditto; `.custom` supplies its own points
        }
    }

    /// (x1, y1, x2, y2) control points of the corresponding unit cubic bezier.
    private var points: (Float, Float, Float, Float) {
        let f = CAMediaTimingFunction(name: caName)
        func point(_ index: Int) -> (Float, Float) {
            var v = [Float](repeating: 0, count: 2)
            v.withUnsafeMutableBufferPointer { buf in
                if let base = buf.baseAddress { f.getControlPoint(at: index, values: base) }
            }
            return (v[0], v[1])
        }
        let p1 = point(1), p2 = point(2)
        return (p1.0, p1.1, p2.0, p2.1)
    }

    /// Progress `x` (0..1) -> eased progress `y` (0..1).
    func eased(_ x: Float) -> Float {
        if x <= 0 { return 0 }
        if x >= 1 { return 1 }
        if self == .smoothstep {
            // Verbatim from MusicApplication 0x8c7408-0x8c7418: t*t*(3 - 2t),
            // with t already clamped to [0,1] by the caller's fcmp/fcsel pair.
            return x * x * (3 - 2 * x)
        }
        let (x1, y1, x2, y2) = (self == .custom)
            ? (0 as Float, 0 as Float, 0.3 as Float, 1 as Float)   // decoded control points
            : points
        func bez(_ t: Float, _ a: Float, _ b: Float) -> Float {
            let u = 1 - t
            return 3 * u * u * t * a + 3 * u * t * t * b + t * t * t
        }
        func dbez(_ t: Float, _ a: Float, _ b: Float) -> Float {
            let u = 1 - t
            return 3 * u * u * a + 6 * u * t * (b - a) + 3 * t * t * (1 - b)
        }
        // Solve x(t) = x by Newton, then evaluate y(t).
        var t = x
        for _ in 0..<8 {
            let err = bez(t, x1, x2) - x
            if abs(err) < 1e-5 { break }
            let d = dbez(t, x1, x2)
            if abs(d) < 1e-6 { break }
            t = max(0, min(1, t - err / d))
        }
        return bez(t, y1, y2)
    }
}

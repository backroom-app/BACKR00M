import Foundation

struct CleanPrint: Codable, Equatable, Sendable {
    static let envelopeSeconds = 0.01
    static let bandSeconds = 0.1
    static let bandCount = 16
    static let floorDB: Double = -80

    var length: Double
    var envelope: [UInt8]
    var bands: [UInt8]

    static func level(_ db: Double) -> UInt8 {
        UInt8(max(0, min(255, ((db - floorDB) / -floorDB * 255).rounded())))
    }

    static func decibels(_ level: UInt8) -> Double {
        Double(level) / 255 * -floorDB + floorDB
    }

    var bandFrames: Int { bands.count / Self.bandCount }

    var encoded: String {
        var data = Data()
        var seconds = (length * 1000).rounded()
        withUnsafeBytes(of: &seconds) { data.append(contentsOf: $0) }
        var envelopeCount = UInt32(envelope.count)
        withUnsafeBytes(of: &envelopeCount) { data.append(contentsOf: $0) }
        data.append(contentsOf: envelope)
        data.append(contentsOf: bands)
        return data.base64EncodedString()
    }

    init(length: Double, envelope: [UInt8], bands: [UInt8]) {
        self.length = length
        self.envelope = envelope
        self.bands = bands
    }

    init?(encoded: String) {
        guard let data = Data(base64Encoded: encoded), data.count >= 12 else { return nil }
        let bytes = [UInt8](data)
        let millis = bytes[0..<8].withUnsafeBytes { $0.loadUnaligned(as: Double.self) }
        let count = Int(bytes[8..<12].withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) })
        guard bytes.count >= 12 + count, (bytes.count - 12 - count) % Self.bandCount == 0 else { return nil }
        length = millis / 1000
        envelope = Array(bytes[12..<(12 + count)])
        bands = Array(bytes[(12 + count)...])
    }
}

struct CleanPrintMatch: Equatable, Sendable {
    let offset: Double
    let envelopeGap: Double
    let bandGap: Double
    let isSame: Bool
}

enum CleanPrintCompare {
    static let longestShift = 5.0
    static let lengthSlack = 0.1
    static let offsetSlack = 0.01
    static let envelopeLimit = 1.5
    static let bandLimit = 2.5
    static let loudFloorDB: Double = -50

    static func offset(of mine: CleanPrint, from theirs: CleanPrint) -> Double {
        let a = mine.envelope.map { Double($0) }
        let b = theirs.envelope.map { Double($0) }
        let maxLag = Int(longestShift / CleanPrint.envelopeSeconds)
        var best = 0
        var bestScore = -Double.infinity
        for lag in -maxLag...maxLag {
            let startA = max(lag, 0), startB = max(-lag, 0)
            let n = min(a.count - startA, b.count - startB)
            guard n > 200 else { continue }
            var sumA = 0.0, sumB = 0.0, sumAB = 0.0, sumAA = 0.0, sumBB = 0.0
            for i in 0..<n {
                let x = a[startA + i], y = b[startB + i]
                sumA += x; sumB += y; sumAB += x * y; sumAA += x * x; sumBB += y * y
            }
            let count = Double(n)
            let cov = sumAB / count - (sumA / count) * (sumB / count)
            let varA = sumAA / count - (sumA / count) * (sumA / count)
            let varB = sumBB / count - (sumB / count) * (sumB / count)
            guard varA > 0, varB > 0 else { continue }
            let score = cov / (varA * varB).squareRoot()
            if score > bestScore + 1e-9 || (abs(score - bestScore) <= 1e-9 && abs(lag) < abs(best)) {
                bestScore = score
                best = lag
            }
        }
        return Double(best) * CleanPrint.envelopeSeconds
    }

    static func compare(_ mine: CleanPrint, _ theirs: CleanPrint) -> CleanPrintMatch {
        let offset = offset(of: mine, from: theirs)
        let lengthMatches = abs((mine.length - theirs.length) - offset) <= lengthSlack + offsetSlack
        let lag = Int((offset / CleanPrint.envelopeSeconds).rounded())
        let envelopeGap = gap(mine.envelope, theirs.envelope, lag: lag)
        let bandLag = Int((offset / CleanPrint.bandSeconds).rounded())
        let bandGap = bandGap(mine, theirs, lag: bandLag)
        let same = lengthMatches && envelopeGap <= envelopeLimit && bandGap <= bandLimit
        return CleanPrintMatch(offset: offset, envelopeGap: envelopeGap, bandGap: bandGap, isSame: same)
    }

    private static func levelShift(_ pairs: [(Double, Double)]) -> Double {
        let diffs = pairs.map { $0.0 - $0.1 }.sorted()
        return diffs.isEmpty ? 0 : diffs[diffs.count / 2]
    }

    private static func gap(_ a: [UInt8], _ b: [UInt8], lag: Int) -> Double {
        let startA = max(lag, 0), startB = max(-lag, 0)
        let n = min(a.count - startA, b.count - startB)
        guard n > 0 else { return .infinity }
        let floor = CleanPrint.level(loudFloorDB)
        var pairs: [(Double, Double)] = []
        for i in 0..<n where a[startA + i] > floor || b[startB + i] > floor {
            pairs.append((CleanPrint.decibels(a[startA + i]), CleanPrint.decibels(b[startB + i])))
        }
        guard !pairs.isEmpty else { return .infinity }
        let shift = levelShift(pairs)
        let total = pairs.reduce(0.0) { $0 + abs($1.0 - $1.1 - shift) }
        return total / Double(pairs.count)
    }

    private static func bandGap(_ a: CleanPrint, _ b: CleanPrint, lag: Int) -> Double {
        let count = CleanPrint.bandCount
        let startA = max(lag, 0), startB = max(-lag, 0)
        let n = min(a.bandFrames - startA, b.bandFrames - startB)
        guard n > 0 else { return .infinity }
        let floor = CleanPrint.level(loudFloorDB)
        var pairs: [(Double, Double)] = []
        for frame in 0..<n {
            for band in 0..<count {
                let x = a.bands[(startA + frame) * count + band], y = b.bands[(startB + frame) * count + band]
                guard x > floor || y > floor else { continue }
                pairs.append((CleanPrint.decibels(x), CleanPrint.decibels(y)))
            }
        }
        guard !pairs.isEmpty else { return .infinity }
        let shift = levelShift(pairs)
        let total = pairs.reduce(0.0) { $0 + abs($1.0 - $1.1 - shift) }
        return total / Double(pairs.count)
    }
}

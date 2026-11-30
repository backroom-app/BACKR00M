import CoreGraphics
import Foundation

// Swift port of the palette extraction used by applemusic-like-lyrics
// (amll-dev/applemusic-like-lyrics, packages/core/src/bg-render/palette),
// which is itself a line-by-line port of Storyteller-Studios/Impressionist
// (MIT). Faithful to the original so the output matches AMLL's renderer
// input: histogram -> theme color -> lightness-filtered k-means + octree,
// auto-selected by diversity.
//
// Colors are [Double] triples like the originals: RGB space is [0, 255],
// LAB space is raw L/a/b.

struct ImpressionistColorCount: Equatable {
    var color: [Double]
    var count: Int
}

struct ImpressionistPaletteResult {
    var palette: [[Double]]      // RGB [0, 255], length == requested cluster count
    var paletteIsDark: Bool
    var themeColor: [Double]     // RGB [0, 255]
    var themeColorIsDark: Bool
}

enum ImpressionistPalette {

    // MARK: - Entry point

    /// Extract `clusterCount` colors from a CGImage. Mirrors AMLL's
    /// `createPaletteFromImage` with algorithm "auto".
    ///
    /// - Parameters:
    ///   - intent: `.accent` keeps only candidates matching the theme color's
    ///     brightness (hue-diverse, brightness-locked accents — the Apple
    ///   Music look). `.dominant` skips the filter for a full-screen backdrop.
    ///   - sampleSize: image is scaled so its longest edge is this many px
    ///     before histogramming (AMLL default: 64).
    static func palette(
        from image: CGImage,
        clusterCount: Int,
        intent: PaletteIntent = .accent,
        ignoreWhite: Bool = false,
        toLab: Bool = false,
        sampleSize: Int = 64
    ) -> ImpressionistPaletteResult {
        let entries = buildColorHistogram(image, sampleSize: sampleSize)
        if entries.isEmpty {
            return ImpressionistPaletteResult(
                palette: Array(repeating: [0, 0, 0], count: max(0, clusterCount)),
                paletteIsDark: true,
                themeColor: [0, 0, 0],
                themeColorIsDark: true
            )
        }
        return autoPalette(
            entries,
            clusterCount: clusterCount,
            ignoreWhite: ignoreWhite,
            toLab: toLab,
            intent: intent
        )
    }

    enum PaletteIntent {
        case accent
        case dominant
    }

    // MARK: - Histogram

    private static func buildColorHistogram(_ image: CGImage, sampleSize: Int) -> [ImpressionistColorCount] {
        let w = image.width, h = image.height
        guard w > 0, h > 0 else { return [] }

        let scale = min(1.0, CGFloat(max(1, sampleSize)) / CGFloat(max(w, h)))
        let width = max(1, Int((CGFloat(w) * scale).rounded()))
        let height = max(1, Int((CGFloat(h) * scale).rounded()))

        guard let ctx = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return [] }
        ctx.interpolationQuality = .medium
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))

        guard let data = ctx.data else { return [] }
        let px = data.bindMemory(to: UInt8.self, capacity: width * height * 4)

        var counts: [UInt32: Int] = [:]
        for i in stride(from: 0, to: width * height * 4, by: 4) {
            if px[i + 3] == 0 { continue }
            let key = (UInt32(px[i]) << 16) | (UInt32(px[i + 1]) << 8) | UInt32(px[i + 2])
            counts[key, default: 0] += 1
        }
        return counts.map { key, count in
            ImpressionistColorCount(
                color: [Double((key >> 16) & 0xff), Double((key >> 8) & 0xff), Double(key & 0xff)],
                count: count
            )
        }
    }

    // MARK: - Color utilities

    private static func channelToLinear(_ v: Double) -> Double {
        v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
    }

    private static func lStar(_ rgb: [Double]) -> Double {
        let y = 0.2126 * channelToLinear(rgb[0] / 255)
            + 0.7152 * channelToLinear(rgb[1] / 255)
            + 0.0722 * channelToLinear(rgb[2] / 255)
        return y <= 216.0 / 24389.0 ? y * (24389.0 / 27.0) : pow(y, 1.0 / 3.0) * 116 - 16
    }

    private static func paletteLStarIsDark(_ rgb: [Double]) -> Bool { lStar(rgb) <= 40 }
    private static func paletteLStarIsLight(_ rgb: [Double]) -> Bool { lStar(rgb) >= 60 }
    private static func rgbLStarIsDark(_ rgb: [Double]) -> Bool { lStar(rgb) <= 50 }

    private static func rgbToXyz(_ rgb: [Double]) -> [Double] {
        let r = rgb[0] / 255, g = rgb[1] / 255, b = rgb[2] / 255
        return [
            r * 0.4124 + g * 0.3576 + b * 0.1805,
            r * 0.2126 + g * 0.7152 + b * 0.0722,
            r * 0.0193 + g * 0.1192 + b * 0.9505,
        ]
    }

    private static func xyzToLab(_ xyz: [Double]) -> [Double] {
        let d65x = 0.95047, d65y = 1.0, d65z = 1.0883
        func f(_ t: Double) -> Double { t > 0.008856 ? cbrt(t) : 7.787 * t + 16.0 / 116.0 }
        let fx = f(xyz[0] / d65x), fy = f(xyz[1] / d65y), fz = f(xyz[2] / d65z)
        return [116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)]
    }

    private static func rgbToLab(_ rgb: [Double]) -> [Double] { xyzToLab(rgbToXyz(rgb)) }

    private static func labToXyz(_ lab: [Double]) -> [Double] {
        let delta = 6.0 / 29.0
        let d65x = 0.95047, d65y = 1.0, d65z = 1.0883
        let fy = (lab[0] + 16) / 116
        let fx = fy + lab[1] / 500
        let fz = fy - lab[2] / 200
        func inv(_ f: Double, _ white: Double) -> Double {
            f > delta
                ? white * f * f * f
                : (f - 16.0 / 116.0) * 3 * delta * delta * white
        }
        return [inv(fx, d65x), inv(fy, d65y), inv(fz, d65z)]
    }

    private static func xyzToRgb(_ xyz: [Double]) -> [Double] {
        let x = xyz[0], y = xyz[1], z = xyz[2]
        return [
            (x * 3.2406 - y * 1.5372 - z * 0.4986) * 255,
            (-x * 0.9689 + y * 1.8758 + z * 0.0415) * 255,
            (x * 0.0557 - y * 0.204 + z * 1.057) * 255,
        ]
    }

    private static func labToRgb(_ lab: [Double]) -> [Double] { xyzToRgb(labToXyz(lab)) }

    private static func distanceSquared(_ a: [Double], _ b: [Double]) -> Double {
        let dx = a[0] - b[0], dy = a[1] - b[1], dz = a[2] - b[2]
        return dx * dx + dy * dy + dz * dz
    }

    private static func isNotNearWhite(_ color: [Double]) -> Bool {
        color.allSatisfy { $0 <= 250 }
    }

    private static func clampRgb(_ color: [Double]) -> [Double] {
        color.map { min(255, max(0, $0)) }
    }

    // MARK: - Deterministic RNG (mulberry32, seeded from histogram content)

    private static func createRandom(seed: UInt32) -> () -> Double {
        var state = seed
        return {
            state = state &+ 0x6d2b79f5
            var t = state
            t = (t ^ (t >> 15)) &* (t | 1)
            t ^= t &+ (t ^ (t >> 7)) &* (t | 61)
            return Double((t ^ (t >> 14)) & 0xffffffff) / 4294967296.0
        }
    }

    private static func seedFromHistogram(_ entries: [ImpressionistColorCount]) -> UInt32 {
        var hash: UInt32 = 0x811c9dc5
        for entry in entries {
            for value in entry.color + [Double(entry.count)] {
                hash ^= UInt32(truncatingIfNeeded: Int64(round(value))) & 0xffff
                hash = (hash &* 0x01000193) & 0xffffffff
            }
        }
        return hash
    }

    // MARK: - K-Means

    private static func groupColors(_ entries: [ImpressionistColorCount]) -> [ImpressionistColorCount] {
        var grouped: [String: ImpressionistColorCount] = [:]
        var order: [String] = []
        for entry in entries {
            let key = "\(entry.color[0]),\(entry.color[1]),\(entry.color[2])"
            if grouped[key] != nil {
                grouped[key]!.count += entry.count
            } else {
                grouped[key] = entry
                order.append(key)
            }
        }
        return order.map { grouped[$0]! }
    }

    private static func filterOrFallback(
        _ entries: [ImpressionistColorCount],
        _ predicate: (ImpressionistColorCount) -> Bool
    ) -> [ImpressionistColorCount] {
        let filtered = entries.filter(predicate)
        return filtered.isEmpty ? entries : filtered
    }

    private static func findNearestCenterIndex(_ color: [Double], _ centers: [[Double]]) -> Int {
        var nearest = 0
        var minDist = Double.infinity
        for (i, center) in centers.enumerated() {
            let d = distanceSquared(color, center)
            if d < minDist { nearest = i; minDist = d }
        }
        return nearest
    }

    private static func findFarthestColor(_ entries: [ImpressionistColorCount], _ centers: [[Double]]) -> [Double] {
        var farthest: [Double] = [0, 0, 0]
        var maxDistance = -Double.infinity
        for entry in entries {
            var nearestDistance = Double.infinity
            for center in centers {
                let d = distanceSquared(entry.color, center)
                if d < nearestDistance { nearestDistance = d }
            }
            if nearestDistance > maxDistance {
                maxDistance = nearestDistance
                farthest = entry.color
            }
        }
        return farthest
    }

    private static func kMeansCluster(
        _ entries: [ImpressionistColorCount],
        _ numClusters: Int,
        _ random: () -> Double
    ) -> [[Double]] {
        let clusterCount = min(numClusters, entries.count)
        guard clusterCount > 0 else { return [] }

        // Fisher-Yates with the deterministic RNG, take clusterCount (matches
        // the original's OrderByDescending(_ => random.Next()).Take(n))
        var shuffled = entries.map { $0.color }
        for i in stride(from: shuffled.count - 1, through: 1, by: -1) {
            let j = Int(random() * Double(i + 1))
            shuffled.swapAt(i, j)
        }
        var centers = Array(shuffled.prefix(clusterCount))

        var assignments = [Int](repeating: 0, count: entries.count)
        var changed = true
        var iterations = 0
        while changed && iterations < 250 {
            changed = false
            iterations += 1

            for i in entries.indices {
                assignments[i] = findNearestCenterIndex(entries[i].color, centers)
            }

            for i in 0..<clusterCount {
                var sumX = 0.0, sumY = 0.0, sumZ = 0.0
                var weight = 0
                for e in entries.indices where assignments[e] == i {
                    let c = entries[e].color
                    sumX += c[0] * Double(entries[e].count)
                    sumY += c[1] * Double(entries[e].count)
                    sumZ += c[2] * Double(entries[e].count)
                    weight += entries[e].count
                }
                if weight == 0 {
                    centers[i] = findFarthestColor(entries, centers)
                    changed = true
                    continue
                }
                let newCenter = [
                    sumX / Double(weight),
                    sumY / Double(weight),
                    sumZ / Double(weight),
                ]
                if newCenter != centers[i] {
                    centers[i] = newCenter
                    changed = true
                }
            }
        }
        return centers
    }

    private static func createThemeColor(
        _ sourceColors: [ImpressionistColorCount],
        ignoreWhite: Bool,
        toLab: Bool,
        _ random: () -> Double
    ) -> (color: [Double], colorIsDark: Bool) {
        var entries = sourceColors
        if ignoreWhite && entries.count > 1 {
            entries = filterOrFallback(entries) { isNotNearWhite($0.color) }
        }
        if toLab {
            entries = entries.map { ImpressionistColorCount(color: rgbToLab($0.color), count: $0.count) }
        }
        entries = groupColors(entries)

        let centers = kMeansCluster(entries, 1, random)
        let first = centers.first ?? [0, 0, 0]
        let color = clampRgb(toLab ? labToRgb(first) : first)
        return (color, rgbLStarIsDark(color))
    }

    private static func kMeansPalette(
        _ sourceColors: [ImpressionistColorCount],
        clusterCount: Int,
        themeColor: (color: [Double], colorIsDark: Bool),
        ignoreWhite: Bool,
        toLab: Bool,
        intent: PaletteIntent,
        _ random: () -> Double
    ) -> (palette: [[Double]], paletteIsDark: Bool) {
        var entries = filterOrFallback(sourceColors) { entry in
            if intent == .dominant {
                return !ignoreWhite || isNotNearWhite(entry.color)
            }
            if themeColor.colorIsDark { return paletteLStarIsDark(entry.color) }
            if !ignoreWhite { return paletteLStarIsLight(entry.color) }
            return paletteLStarIsLight(entry.color) && isNotNearWhite(entry.color)
        }
        if toLab {
            entries = entries.map { ImpressionistColorCount(color: rgbToLab($0.color), count: $0.count) }
        }
        entries = groupColors(entries)

        let centers = kMeansCluster(entries, clusterCount, random)
        let dominantColors = centers.map { clampRgb(toLab ? labToRgb($0) : $0) }

        var palette: [[Double]] = []
        for i in 0..<max(0, clusterCount) {
            palette.append(dominantColors.isEmpty ? [0, 0, 0] : dominantColors[i % dominantColors.count])
        }
        return (palette, themeColor.colorIsDark)
    }

    // MARK: - Octree

    private final class OctreeNode {
        var children: [OctreeNode?] = Array(repeating: nil, count: 8)
        var childCount = 0
        var leafNodeCount = 0
        var sampleCount = 0
        var redSum = 0.0, greenSum = 0.0, blueSum = 0.0
        weak var parentNode: OctreeNode?
        let indexInParent: Int

        init(parent: OctreeNode?, indexInParent: Int) {
            self.parentNode = parent
            self.indexInParent = indexInParent
        }

        var averageColor: [Double] {
            sampleCount == 0
                ? [0, 0, 0]
                : [redSum / Double(sampleCount), greenSum / Double(sampleCount), blueSum / Double(sampleCount)]
        }

        func addColor(_ red: Double, _ green: Double, _ blue: Double, _ depth: Int, _ count: Int, _ owner: OctreeQuantizer) {
            sampleCount += count
            redSum += red * Double(count)
            greenSum += green * Double(count)
            blueSum += blue * Double(count)

            if depth == 8 {
                if leafNodeCount == 0 { leafNodeCount = 1 }
                return
            }

            let bitShift = 7 - depth
            let childIndex = ((Int(red) >> bitShift & 1) << 2)
                | ((Int(green) >> bitShift & 1) << 1)
                | (Int(blue) >> bitShift & 1)
            var childNode = children[childIndex]
            if childNode == nil {
                childNode = OctreeNode(parent: self, indexInParent: childIndex)
                children[childIndex] = childNode
                childCount += 1
                owner.registerNodeAtDepth(childNode!, depth: depth)
            }

            let previousLeafNodeCount = childNode!.leafNodeCount
            childNode!.addColor(red, green, blue, depth + 1, count, owner)
            leafNodeCount += childNode!.leafNodeCount - previousLeafNodeCount
        }

        func collectPaletteColors(_ result: inout [(color: [Double], sampleCount: Int)]) {
            if leafNodeCount == 0 { return }
            if childCount == 0 {
                result.append((averageColor, sampleCount))
                return
            }
            for child in children where child != nil {
                child!.collectPaletteColors(&result)
            }
        }

        func mergeChildrenIntoThisNode() {
            if childCount == 0 || leafNodeCount <= 1 { return }
            let previousLeafNodeCount = leafNodeCount
            children = Array(repeating: nil, count: 8)
            childCount = 0
            leafNodeCount = sampleCount > 0 ? 1 : 0
            let leafReduction = previousLeafNodeCount - leafNodeCount
            var node = parentNode
            while let parent = node {
                parent.leafNodeCount -= leafReduction
                node = parent.parentNode
            }
        }

        func isAttachedToRoot() -> Bool {
            var node = self
            while let parent = node.parentNode {
                if parent.children[node.indexInParent] !== node { return false }
                node = parent
            }
            return true
        }
    }

    private final class OctreeQuantizer {
        let rootNode = OctreeNode(parent: nil, indexInParent: -1)
        var nodesByDepth: [[OctreeNode]] = Array(repeating: [], count: 8)

        func registerNodeAtDepth(_ node: OctreeNode, depth: Int) {
            nodesByDepth[depth].append(node)
        }

        func addColor(_ color: [Double], _ sampleCount: Int) {
            guard sampleCount > 0 else { return }
            rootNode.addColor(
                color[0], color[1], color[2], 0, sampleCount, self
            )
        }

        func getPalette(_ maxColorCount: Int) -> [[Double]] {
            if maxColorCount <= 0 || rootNode.leafNodeCount == 0 { return [] }

            var paletteColors: [(color: [Double], sampleCount: Int)] = []
            rootNode.collectPaletteColors(&paletteColors)

            if paletteColors.count <= maxColorCount {
                return paletteColors.map { $0.color }
            }

            paletteColors.sort { left, right in
                if left.sampleCount != right.sampleCount { return left.sampleCount > right.sampleCount }
                for i in 0..<3 where left.color[i] != right.color[i] {
                    return left.color[i] < right.color[i]
                }
                return false
            }
            return paletteColors.prefix(maxColorCount).map { $0.color }
        }

        func reduceToColorCount(_ targetColorCount: Int) {
            guard targetColorCount > 0 else { return }
            var remainingLeafReduction = rootNode.leafNodeCount - targetColorCount
            guard remainingLeafReduction > 0 else { return }

            var depth = 6
            while depth >= 0 && remainingLeafReduction > 0 {
                let nodes = nodesByDepth[depth]
                let sorted = nodes.sorted { left, right in
                    if left.leafNodeCount != right.leafNodeCount { return left.leafNodeCount < right.leafNodeCount }
                    return left.sampleCount < right.sampleCount
                }
                for candidate in sorted where remainingLeafReduction > 0 {
                    if candidate.childCount == 0 { continue }
                    let leafReduction = candidate.leafNodeCount - 1
                    if leafReduction <= 0 { continue }
                    if leafReduction > remainingLeafReduction { continue }
                    remainingLeafReduction -= leafReduction
                    candidate.mergeChildrenIntoThisNode()
                }
                depth -= 1
            }

            while rootNode.leafNodeCount > targetColorCount {
                guard let candidate = findBestMergeCandidate() else { break }
                candidate.mergeChildrenIntoThisNode()
            }
        }

        private func findBestMergeCandidate() -> OctreeNode? {
            var best: OctreeNode?
            var bestLeafReduction = Int.max
            var bestSampleCount = Int.max

            for depth in stride(from: 6, through: 0, by: -1) {
                for candidate in nodesByDepth[depth] {
                    if !candidate.isAttachedToRoot() { continue }
                    if candidate.childCount == 0 { continue }
                    let leafReduction = candidate.leafNodeCount - 1
                    if leafReduction <= 0 { continue }
                    if leafReduction < bestLeafReduction
                        || (leafReduction == bestLeafReduction && candidate.sampleCount < bestSampleCount) {
                        best = candidate
                        bestLeafReduction = leafReduction
                        bestSampleCount = candidate.sampleCount
                    }
                }
            }
            return best
        }
    }

    private static func octTreePalette(
        _ sourceColors: [ImpressionistColorCount],
        clusterCount: Int,
        themeColor: (color: [Double], colorIsDark: Bool),
        ignoreWhite: Bool,
        intent: PaletteIntent
    ) -> (palette: [[Double]], paletteIsDark: Bool) {
        let quantizer = OctreeQuantizer()

        let filtered = sourceColors.filter { entry in
            if ignoreWhite && entry.color.allSatisfy({ $0 > 250 }) { return false }
            if intent == .dominant { return true }
            return themeColor.colorIsDark
                ? paletteLStarIsDark(entry.color)
                : paletteLStarIsLight(entry.color)
        }
        let entries = filtered.isEmpty ? sourceColors : filtered

        for entry in entries { quantizer.addColor(entry.color, entry.count) }
        quantizer.reduceToColorCount(clusterCount)
        let quantized = quantizer.getPalette(clusterCount)

        var palette: [[Double]] = []
        if quantized.count < clusterCount {
            for i in 0..<max(0, clusterCount) {
                palette.append(quantized.isEmpty ? [0, 0, 0] : quantized[i % quantized.count])
            }
        } else {
            palette = quantized
        }
        return (palette, themeColor.colorIsDark)
    }

    // MARK: - Auto selection

    private static func calculateSpatialDiversity(_ palette: [[Double]]) -> Double {
        if palette.isEmpty { return 0 }
        let labVectors = palette.map { rgbToLab($0) }
        var centroid = [0.0, 0.0, 0.0]
        for v in labVectors {
            centroid[0] += v[0]; centroid[1] += v[1]; centroid[2] += v[2]
        }
        let n = Double(labVectors.count)
        centroid = [centroid[0] / n, centroid[1] / n, centroid[2] / n]

        var sumSquared = 0.0
        for v in labVectors {
            let d0 = v[0] - centroid[0], d1 = v[1] - centroid[1], d2 = v[2] - centroid[2]
            sumSquared += d0 * d0 + d1 * d1 + d2 * d2
        }
        return sumSquared / n
    }

    private static func countDistinctColors(_ palette: [[Double]]) -> Int {
        Set(palette.map { "\($0[0]),\($0[1]),\($0[2])" }).count
    }

    private static func autoPalette(
        _ sourceColors: [ImpressionistColorCount],
        clusterCount: Int,
        ignoreWhite: Bool,
        toLab: Bool,
        intent: PaletteIntent
    ) -> ImpressionistPaletteResult {
        let random = createRandom(seed: seedFromHistogram(sourceColors))
        let theme = createThemeColor(sourceColors, ignoreWhite: ignoreWhite, toLab: toLab, random)
        let kmeans = kMeansPalette(
            sourceColors,
            clusterCount: clusterCount,
            themeColor: theme,
            ignoreWhite: ignoreWhite,
            toLab: toLab,
            intent: intent,
            random
        )
        let octtree = octTreePalette(
            sourceColors,
            clusterCount: clusterCount,
            themeColor: theme,
            ignoreWhite: ignoreWhite,
            intent: intent
        )

        let kMeansDistinct = countDistinctColors(kmeans.palette)
        let octTreeDistinct = countDistinctColors(octtree.palette)
        if kMeansDistinct != octTreeDistinct {
            return makeResult(
                kMeansDistinct > octTreeDistinct ? kmeans : octtree, theme: theme
            )
        }

        let kMeansDiversity = calculateSpatialDiversity(kmeans.palette)
        let octTreeDiversity = calculateSpatialDiversity(octtree.palette)

        if intent == .dominant || kmeans.paletteIsDark {
            return makeResult(
                kMeansDiversity >= octTreeDiversity ? kmeans : octtree, theme: theme
            )
        }
        return makeResult(
            kMeansDiversity <= octTreeDiversity || octTreeDiversity == 0 ? kmeans : octtree,
            theme: theme
        )
    }

    private static func makeResult(
        _ result: (palette: [[Double]], paletteIsDark: Bool),
        theme: (color: [Double], colorIsDark: Bool)
    ) -> ImpressionistPaletteResult {
        ImpressionistPaletteResult(
            palette: result.palette,
            paletteIsDark: result.paletteIsDark,
            themeColor: theme.color,
            themeColorIsDark: theme.colorIsDark
        )
    }

    // MARK: - Distinct chromatic accents (backdrop)

    /// Coarse hue bucket (0 red, 1 orange/yellow, 2 green, 3 cyan/teal,
    /// 4 blue, 5 purple/magenta) for a color, or nil when it's gray,
    /// near-black/white, or too weak-chroma to qualify as an accent.
    ///
    /// Deliberately permissive on chroma (ratio >= 0.25): artwork accents
    /// like 16*29 disc 1's rust red (#875647, ratio 0.47) and dark green
    /// (#2E4A34, ratio 0.30) read clearly as their hue once the mesh's
    /// vivid() boost pushes them to full saturation — rejecting them here is
    /// why those covers rendered as flat brown. The d >= 18 absolute floor
    /// keeps genuinely colorless near-blacks out.
    private static func hueBucket(_ color: [Double]) -> Int? {
        let r = color[0], g = color[1], b = color[2]
        let mx = max(r, max(g, b)), mn = min(r, min(g, b))
        let d = mx - mn
        guard d >= 18 else { return nil } // colorless / near-gray
        let v = mx / 255
        guard v > 0.22, v < 0.97 else { return nil } // near-black / near-white
        guard d / mx >= 0.25 else { return nil } // too weak-chroma to hold a hue
        let hue: Double
        if mx == r { hue = 60 * ((g - b) / d) }
        else if mx == g { hue = 60 * (2 + (b - r) / d) }
        else { hue = 60 * (4 + (r - g) / d) }
        let normalized = (hue < 0 ? hue + 360 : hue).truncatingRemainder(dividingBy: 360)
        return Int(((normalized + 30).truncatingRemainder(dividingBy: 360)) / 60)
    }

    /// Hunt the image's most populous hue-region per band. Small but hued
    /// details (16*29 disc 1's rust/green) are too few pixels to survive
    /// area-weighted clustering at 64px, so they never make the base accent
    /// palette — this finds them at full enough resolution and keeps one
    /// representative per band. The caller drops bands the base palette
    /// already covers, so only genuinely missing hues are injected.
    private static func chromaticBandAccents(
        _ entries: [ImpressionistColorCount],
        maxCount: Int
    ) -> [[Double]] {
        guard maxCount > 0 else { return [] }
        // Chromatic population: pixels that even qualify as hued. Accent
        // regions are measured against this, not the whole image.
        let chromaticTotal = entries.reduce(0) { acc, e in
            hueBucket(e.color) == nil ? acc : acc + e.count
        }
        guard chromaticTotal > 0 else { return [] }
        // A region must hold ~0.05% of the chromatic pixels to count as a
        // real design element (not JPEG noise); its best single shade needs
        // only a trace to represent it.
        let regionFloor = max(2, Int(Double(chromaticTotal) * 0.0005))
        var totalByBucket: [Int: Int] = [:]
        var bestByBucket: [Int: ImpressionistColorCount] = [:]
        for entry in entries {
            guard let bucket = hueBucket(entry.color) else { continue }
            totalByBucket[bucket, default: 0] += entry.count
            if let current = bestByBucket[bucket] {
                if entry.count > current.count { bestByBucket[bucket] = entry }
            } else {
                bestByBucket[bucket] = entry
            }
        }
        return bestByBucket
            .filter { totalByBucket[$0.key, default: 0] >= regionFloor }
            .sorted { $0.value.count > $1.value.count }
            .prefix(maxCount)
            .map { $0.value.color }
    }

    private static func colorfulness(_ color: [Double]) -> Double {
        let mx = color.max() ?? 0, mn = color.min() ?? 0
        return mx > 0 ? (mx - mn) / mx : 0
    }

    /// Backdrop palette: the standard area-weighted accent palette (theme +
    /// brightness-locked accents), but when that palette is HUE-POOR — a dark
    /// cover whose area clusters are all one brown family, which no blend math
    /// can make colorful — the LEAST-colorful accents are replaced by the
    /// artwork's own hue regions (up to `distinctAccentCount`) that the base
    /// palette is missing. The injected accents stay low-visibility once the
    /// wash/dim renders them, but their hues stay distinct — a dark brown
    /// cover still breathes its rust and green instead of reading as flat
    /// brown. Covers whose base palette already spans multiple hues are
    /// returned untouched (the hunt only rescues the muddy ones).
    static func paletteWithDistinctAccents(
        from image: CGImage,
        clusterCount: Int = 5,
        distinctAccentCount: Int = 3,
        sampleSize: Int = 64
    ) -> ImpressionistPaletteResult {
        let entries = buildColorHistogram(image, sampleSize: sampleSize)
        if entries.isEmpty {
            return ImpressionistPaletteResult(
                palette: Array(repeating: [0, 0, 0], count: max(0, clusterCount)),
                paletteIsDark: true,
                themeColor: [0, 0, 0],
                themeColorIsDark: true
            )
        }
        let base = autoPalette(
            entries,
            clusterCount: clusterCount,
            ignoreWhite: false,
            toLab: false,
            intent: .accent
        )
        // Which hue families does the base palette already span? Small
        // accents vanish when the image is sampled down to 64px, so the hunt
        // re-histograms at 512 where those regions still hold pixels.
        let baseBuckets = Set(base.palette.compactMap { hueBucket($0) })
        guard baseBuckets.count < 2 else { return base } // already colorful

        let huntEntries = buildColorHistogram(image, sampleSize: 512)
        let candidates = chromaticBandAccents(huntEntries, maxCount: distinctAccentCount)
            .filter { color in
                guard let bucket = hueBucket(color) else { return false }
                return !baseBuckets.contains(bucket) // only hues we're missing
            }
        guard !candidates.isEmpty else { return base }

        var accents = base.palette
        // Replace from the least colorful accent up, so the field keeps its
        // area-true colors and only swaps in the injected vivid hues.
        let leastColorful = accents.indices.sorted { colorfulness(accents[$0]) < colorfulness(accents[$1]) }
        for (i, accent) in candidates.enumerated() where i < leastColorful.count {
            accents[leastColorful[i]] = accent
        }
        return ImpressionistPaletteResult(
            palette: accents,
            paletteIsDark: base.paletteIsDark,
            themeColor: base.themeColor,
            themeColorIsDark: base.themeColorIsDark
        )
    }

}

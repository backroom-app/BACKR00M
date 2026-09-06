// metrics_mac.swift — glyph & text metrics solver for the Apple Music replica.
//
// Measures the REAL rendered tight bounding box of SF Symbols and text strings
// (alpha-scan, same methodology as the SVG traces: box reaches the outermost
// non-transparent pixel; descenders excluded for text by measuring cap-height
// strings only — trace boxes end at baseline-ish 's' height, not 'y' tails).
//
// Usage:
//   swift metrics_mac.swift                       -> solved sizes for the project traces
//   swift metrics_mac.swift <symbol> <pt> [wt]    -> tight bbox of one symbol
//   swift metrics_mac.swift --text <str> <pt> [wt]-> tight bbox of one string
//   swift metrics_mac.swift --fit <symbol> <boxW> <boxH> [wt] -> solve pt size

import AppKit

let weightMap: [String: NSFont.Weight] = [
    "ultralight": .ultraLight, "thin": .thin, "light": .light,
    "regular": .regular, "medium": .medium, "semibold": .semibold,
    "bold": .bold, "heavy": .heavy, "black": .black,
]

// Render at an oversampled scale for precise alpha scanning.
let oversample: CGFloat = 4

/// Tight bounding box (in points, relative to draw origin) of a symbol at `pt`.
func symbolBBox(_ name: String, pt: CGFloat, weight: NSFont.Weight) -> (rect: NSRect, canvas: NSSize)? {
    guard let base = NSImage(systemSymbolName: name, accessibilityDescription: nil) else { return nil }
    let cfg = NSImage.SymbolConfiguration(pointSize: pt * oversample, weight: weight)
    guard let img = base.withSymbolConfiguration(cfg) else { return nil }
    let w = img.size.width, h = img.size.height
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: Int(ceil(w)), pixelsHigh: Int(ceil(h)),
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = img.size
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    // Template rendering: alpha = glyph coverage.
    img.draw(in: NSRect(origin: .zero, size: img.size))
    NSGraphicsContext.restoreGraphicsState()
    var minX = Int.max, minY = Int.max, maxX = -1, maxY = -1
    for y in 0..<Int(ceil(h)) {
        for x in 0..<Int(ceil(w)) {
            if let c = rep.colorAt(x: x, y: y), c.alphaComponent > 0.02 {
                minX = min(minX, x); maxX = max(maxX, x)
                minY = min(minY, y); maxY = max(maxY, y)
            }
        }
    }
    guard maxX >= 0 else { return nil }
    // Flip y (bitmap row 0 = top)
    let rect = NSRect(
        x: CGFloat(minX) / oversample,
        y: (CGFloat(h) - CGFloat(maxY) - 1) / oversample,
        width: CGFloat(maxX - minX + 1) / oversample,
        height: CGFloat(maxY - minY + 1) / oversample)
    return (rect, img.size)
}

/// Tight bounding box (points) of a single-line string at `pt`, weight `weight`.
/// Measures the alpha of the rasterized string. NOTE: the box includes descenders
/// if the string has them — callers comparing to trace boxes should use strings
/// without descenders, or account for it (trace boxes end at non-descender bottom).
func textBBox(_ string: String, pt: CGFloat, weight: NSFont.Weight) -> (rect: NSRect, ascent: CGFloat, descent: CGFloat)? {
    let font = NSFont.systemFont(ofSize: pt * oversample, weight: weight)
    let attrs: [NSAttributedString.Key: Any] = [.font: font]
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: string, attributes: attrs))
    var ascentOut: CGFloat = 0, descentOut: CGFloat = 0, leadingOut: CGFloat = 0
    let w = CGFloat(CTLineGetTypographicBounds(line, &ascentOut, &descentOut, &leadingOut))
    guard w > 0 else { return nil }
    let ascent = CTFontGetAscent(font), descent = CTFontGetDescent(font)
    let cw = CGFloat(ceil(w)), ch = ceil(ascent + descent)
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: Int(cw), pixelsHigh: Int(ch),
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    // 1:1 points-to-pixels; the font is already oversampled, so the final
    // bbox is divided by `oversample` below to get true points.
    rep.size = NSSize(width: cw, height: ch)
    NSGraphicsContext.saveGraphicsState()
    let ctx = NSGraphicsContext(cgContext: NSGraphicsContext(bitmapImageRep: rep)!.cgContext, flipped: true)
    NSGraphicsContext.current = ctx
    // Flipped context: draw(at: .zero) puts the string's TOP at y=0.
    NSAttributedString(string: string, attributes: attrs).draw(at: .zero)
    NSGraphicsContext.restoreGraphicsState()
    var minX = Int.max, minY = Int.max, maxX = -1, maxY = -1
    for y in 0..<Int(ch) {
        for x in 0..<Int(cw) {
            if let c = rep.colorAt(x: x, y: y), c.alphaComponent > 0.02 {
                minX = min(minX, x); maxX = max(maxX, x)
                minY = min(minY, y); maxY = max(maxY, y)
            }
        }
    }
    guard maxX >= 0 else { return nil }
    let rect = NSRect(
        x: CGFloat(minX) / oversample,
        y: (CGFloat(ch) - CGFloat(maxY) - 1) / oversample,
        width: CGFloat(maxX - minX + 1) / oversample,
        height: CGFloat(maxY - minY + 1) / oversample)
    return (rect, ascent / oversample, descent / oversample)
}

// MARK: - CLI

let args = Array(CommandLine.arguments.dropFirst())

if args.isEmpty {
    print("""
    SF Symbol / text metrics solver
    ==============================
    swift metrics_mac.swift                            this help
    swift metrics_mac.swift <symbol> <pt> [weight]     tight bbox of a symbol
    swift metrics_mac.swift --text <str> <pt> [weight] tight bbox of a string
    swift metrics_mac.swift --fit <symbol> <boxW> <boxH> [weight]
                                                       solve pt size to fit box
    """)
    exit(0)
}

func weight(_ i: Int) -> NSFont.Weight {
    weightMap[(i < args.count ? args[i] : "regular").lowercased()] ?? .regular
}

switch args[0] {
case "--text":
    guard args.count >= 3, let pt = Double(args[2]) else { print("usage: --text <str> <pt> [weight]"); exit(1) }
    guard let r = textBBox(args[1], pt: CGFloat(pt), weight: weight(3)) else { print("no glyphs"); exit(1) }
    print("text '\(args[1])' @\(pt) \(args.count > 3 ? args[3] : "regular"): tight \(r.rect.width.formatted()) x \(r.rect.height.formatted()) pt (origin y=\(r.rect.origin.y.formatted()), ascent=\(r.ascent.formatted()), descent=\(r.descent.formatted()))")
case "--fit":
    guard args.count >= 4, let bw = Double(args[2]), let bh = Double(args[3]) else { print("usage: --fit <symbol> <boxW> <boxH> [weight]"); exit(1) }
    guard let m = symbolBBox(args[1], pt: 100, weight: weight(4)) else { print("symbol not found: \(args[1])"); exit(1) }
    let ps = 100 * min(bw / m.rect.width, bh / m.rect.height)
    if let f = symbolBBox(args[1], pt: ps, weight: weight(4)) {
        print("\(args[1]) fit into \(bw)x\(bh): pt=\(ps.formatted()) glyph=\(f.rect.width.formatted())x\(f.rect.height.formatted()) slackW=\((bw - f.rect.width).formatted()) slackH=\((bh - f.rect.height).formatted())")
    }
default:
    guard let pt = Double(args[1]) else { print("usage: <symbol> <pt> [weight]"); exit(1) }
    guard let r = symbolBBox(args[0], pt: CGFloat(pt), weight: weight(2)) else { print("symbol not found: \(args[0])"); exit(1) }
    print("\(args[0]) @\(pt) \(args.count > 2 ? args[2] : "regular"): tight \(r.rect.width.formatted()) x \(r.rect.height.formatted()) pt (bbox in canvas: x=\(r.rect.origin.x.formatted()) y=\(r.rect.origin.y.formatted()), canvas \(r.canvas.width.formatted())x\(r.canvas.height.formatted()))")
}

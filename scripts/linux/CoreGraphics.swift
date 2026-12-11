@_exported import Foundation

public struct CGAffineTransform {
    public var a: CGFloat, b: CGFloat, c: CGFloat, d: CGFloat, tx: CGFloat, ty: CGFloat
    public init(a: CGFloat, b: CGFloat, c: CGFloat, d: CGFloat, tx: CGFloat, ty: CGFloat) {
        self.a = a; self.b = b; self.c = c; self.d = d; self.tx = tx; self.ty = ty
    }
    public static let identity = CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: 0, ty: 0)
    public init(translationX x: CGFloat, y: CGFloat) { self.init(a: 1, b: 0, c: 0, d: 1, tx: x, ty: y) }
    public func concatenating(_ t: CGAffineTransform) -> CGAffineTransform {
        CGAffineTransform(a: a * t.a + b * t.c, b: a * t.b + b * t.d,
                          c: c * t.a + d * t.c, d: c * t.b + d * t.d,
                          tx: tx * t.a + ty * t.c + t.tx, ty: tx * t.b + ty * t.d + t.ty)
    }
    public func rotated(by angle: CGFloat) -> CGAffineTransform {
        let r = CGAffineTransform(a: cos(angle), b: sin(angle), c: -sin(angle), d: cos(angle), tx: 0, ty: 0)
        return r.concatenating(self)
    }
    public func apply(_ p: CGPoint) -> CGPoint {
        CGPoint(x: a * p.x + c * p.y + tx, y: b * p.x + d * p.y + ty)
    }
    public var inverted: CGAffineTransform {
        let det = a * d - b * c
        let ia = d / det, ib = -b / det, ic = -c / det, id = a / det
        return CGAffineTransform(a: ia, b: ib, c: ic, d: id, tx: -(tx * ia + ty * ic), ty: -(tx * ib + ty * id))
    }
}

public final class CGPath {
    let rect: CGRect
    let corner: CGFloat
    let transform: CGAffineTransform
    public init(roundedRect rect: CGRect, cornerWidth: CGFloat, cornerHeight: CGFloat, transform: UnsafePointer<CGAffineTransform>?) {
        self.rect = rect
        self.corner = min(cornerWidth, rect.width / 2, rect.height / 2)
        self.transform = transform?.pointee ?? .identity
    }
    private func outline() -> [CGPoint] {
        var pts: [CGPoint] = []
        let r = corner
        let centers = [CGPoint(x: rect.maxX - r, y: rect.maxY - r), CGPoint(x: rect.minX + r, y: rect.maxY - r),
                       CGPoint(x: rect.minX + r, y: rect.minY + r), CGPoint(x: rect.maxX - r, y: rect.minY + r)]
        for (i, c) in centers.enumerated() {
            for s in 0...200 {
                let t = (CGFloat(i) + CGFloat(s) / 200) * .pi / 2
                pts.append(transform.apply(CGPoint(x: c.x + r * cos(t), y: c.y + r * sin(t))))
            }
        }
        return pts
    }
    public var boundingBoxOfPath: CGRect {
        let pts = outline()
        let xs = pts.map(\.x), ys = pts.map(\.y)
        return CGRect(x: xs.min()!, y: ys.min()!, width: xs.max()! - xs.min()!, height: ys.max()! - ys.min()!)
    }
    public func contains(_ point: CGPoint) -> Bool {
        let p = transform.inverted.apply(point)
        guard rect.contains(p) else { return false }
        let r = corner
        let cx = min(max(p.x, rect.minX + r), rect.maxX - r)
        let cy = min(max(p.y, rect.minY + r), rect.maxY - r)
        return (p.x - cx) * (p.x - cx) + (p.y - cy) * (p.y - cy) <= r * r
    }
}

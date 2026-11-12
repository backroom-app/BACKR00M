import RealityKit
import SwiftUI
import UIKit

/// The onboarding's opening shot: a red count room from Carti's WLR-era leak
/// "Backroom". A black lacquer table under one hard red lamp, banded cash on
/// it, and the listener's own album covers standing around its edge. The camera
/// drifts in a slow, low arc; a film-grain layer sits on top.
struct BackroomRoom: View {
    var animated: Bool
    /// When the fly-through began; moving it back by `introDuration` skips to the end.
    var start: Date

    var body: some View {
        TimelineView(.animation(paused: !animated)) { context in
            let t = animated ? context.date.timeIntervalSince(start) : Self.introDuration
            RealityView { content in
                content.camera = .virtual
                content.add(await BackroomScene.make())
            } update: { content in
                guard let root = content.entities.first else { return }
                let (eye, target) = Self.camera(at: t)
                // The view's camera sits at the origin looking down -Z, so the room
                // is moved by the inverse of where the camera should be.
                root.transform = Transform(matrix: Self.lookAt(eye: eye, target: target).inverse)
            }
        }
        .background(Color(red: 0.03, green: 0.01, blue: 0.015))
        .overlay { FilmGrain(animated: animated).allowsHitTesting(false) }
        .accessibilityHidden(true)
    }

    // MARK: Fly-through

    private struct Shot { var eye: SIMD3<Float>; var target: SIMD3<Float> }

    /// Establishing wide, then the sign, the vinyl wall, the cash, the covers,
    /// the turntable and the shelf, ending back on the wide shot.
    private static let shots: [Shot] = [
        Shot(eye: [0, 1.7, 3.6], target: [0, 1.1, -1.0]),
        Shot(eye: [0.25, 2.15, -0.7], target: [0, 2.3, -2.36]),
        Shot(eye: [-0.8, 1.8, -1.1], target: [-1.4, 1.75, -2.37]),
        Shot(eye: [0.55, 1.05, 0.75], target: [0.05, 0.8, 0]),
        Shot(eye: [-0.15, 0.97, 1.35], target: [-0.2, 0.9, 0.41]),
        Shot(eye: [1.45, 1.15, 0.45], target: [2.1, 0.68, -0.3]),
        Shot(eye: [-1.35, 1.05, 0.5], target: [-2.3, 0.62, -0.5]),
        Shot(eye: [0, 1.4, 3.1], target: [0, 0.95, -0.5]),
    ]
    /// Each shot holds, then the camera travels to the next one.
    private static let hold = 0.9, travel = 1.9
    static var introDuration: Double { (hold + travel) * Double(shots.count - 1) }

    private static func camera(at t: Double) -> (SIMD3<Float>, SIMD3<Float>) {
        let drift = SIMD3<Float>(Float(sin(t * 0.7)) * 0.025, Float(cos(t * 0.5)) * 0.018, 0)
        guard t < introDuration else {
            // After the tour: a slow orbit around the table from the wide shot.
            let last = shots[shots.count - 1]
            let angle = Float(sin((t - introDuration) * 0.14)) * 0.33
            let offset = last.eye - last.target
            let turned = SIMD3<Float>(offset.x * cos(angle) + offset.z * sin(angle), offset.y,
                                      -offset.x * sin(angle) + offset.z * cos(angle))
            return (last.target + turned, last.target)
        }
        let segment = hold + travel
        let index = min(Int(t / segment), shots.count - 2)
        let local = t - Double(index) * segment
        let progress = Float(max(0, min((local - hold) / travel, 1)))
        let eased = progress * progress * (3 - 2 * progress)
        let a = shots[index], b = shots[index + 1]
        return (simd_mix(a.eye, b.eye, SIMD3(repeating: eased)) + drift,
                simd_mix(a.target, b.target, SIMD3(repeating: eased)))
    }

    /// Camera-to-world matrix for a camera at `eye` looking at `target` (-Z forward, +Y up).
    private static func lookAt(eye: SIMD3<Float>, target: SIMD3<Float>) -> simd_float4x4 {
        let z = simd_normalize(eye - target)
        let x = simd_normalize(simd_cross([0, 1, 0], z))
        let y = simd_cross(z, x)
        return simd_float4x4(columns: (SIMD4(x, 0), SIMD4(y, 0), SIMD4(z, 0), SIMD4(eye, 1)))
    }
}

// MARK: - Scene

@MainActor
private enum BackroomScene {
    // Red velvet count room palette.
    static let floor = UIColor(red: 0.07, green: 0.03, blue: 0.03, alpha: 1)       // #120708
    static let wall = UIColor(red: 0.23, green: 0.05, blue: 0.07, alpha: 1)        // #3A0D12
    static let lamp = UIColor(red: 0.70, green: 0.07, blue: 0.11, alpha: 1)        // #B3121C
    static let paper = UIColor(red: 0.85, green: 0.78, blue: 0.64, alpha: 1)       // #D8C7A3
    static let lacquer = UIColor(white: 0.02, alpha: 1)

    static func make() async -> Entity {
        let root = Entity()

        // Room: floor and three walls close around the table.
        root.addChild(plane(width: 7, depth: 7, color: floor, roughness: 0.95))
        for (position, yaw) in [(SIMD3<Float>(0, 1.6, -2.4), Float(0)),
                                (SIMD3<Float>(-2.6, 1.6, 0), .pi / 2),
                                (SIMD3<Float>(2.6, 1.6, 0), -.pi / 2)] {
            let w = wallPlane(width: 7, height: 3.2, color: wall)
            w.position = position
            w.orientation = simd_quatf(angle: yaw, axis: [0, 1, 0])
            root.addChild(w)
        }

        // Table: black lacquer top on four legs, top surface at y = 0.775.
        var top = PhysicallyBasedMaterial()
        top.baseColor = .init(tint: lacquer)
        top.roughness = 0.08
        top.clearcoat = .init(floatLiteral: 1)
        top.clearcoatRoughness = 0.05
        let table = ModelEntity(mesh: .generateBox(width: 1.6, height: 0.05, depth: 0.9, cornerRadius: 0.01),
                                materials: [top])
        table.position = [0, 0.75, 0]
        root.addChild(table)
        for x in [-0.74, 0.74] as [Float] {
            for z in [-0.39, 0.39] as [Float] {
                let leg = ModelEntity(mesh: .generateBox(width: 0.05, height: 0.73, depth: 0.05),
                                      materials: [top])
                leg.position = [x, 0.365, z]
                root.addChild(leg)
            }
        }

        // Banded cash, stacked unevenly.
        for (x, z, count, yaw) in [(-0.30, 0.05, 4, 0.10), (-0.05, -0.12, 3, -0.25), (0.22, 0.08, 5, 0.32),
                                   (0.45, -0.18, 2, -0.08), (-0.52, -0.20, 3, 0.4)] as [(Float, Float, Int, Float)] {
            root.addChild(cashStack(count: count, at: [x, 0.775, z], yaw: yaw))
        }

        // The lamp: a disc above the table, its cord, a hard red spot and a dim fill.
        let shade = ModelEntity(mesh: .generateCylinder(height: 0.03, radius: 0.2),
                                materials: [UnlitMaterial(color: UIColor(red: 1, green: 0.55, blue: 0.5, alpha: 1))])
        shade.position = [0, 1.95, 0]
        root.addChild(shade)
        let cord = ModelEntity(mesh: .generateBox(width: 0.008, height: 1.3, depth: 0.008),
                               materials: [UnlitMaterial(color: .black)])
        cord.position = [0, 2.6, 0]
        root.addChild(cord)

        let spot = SpotLight()
        spot.light = SpotLightComponent(color: lamp, intensity: 9000,
                                        innerAngleInDegrees: 38, outerAngleInDegrees: 70,
                                        attenuationRadius: 6)
        spot.look(at: [0, 0.7, 0], from: [0, 1.93, 0.01], relativeTo: nil)
        root.addChild(spot)
        let fill = PointLight()
        fill.light = PointLightComponent(color: UIColor(red: 0.6, green: 0.12, blue: 0.14, alpha: 1),
                                         intensity: 900, attenuationRadius: 5)
        fill.position = [0, 1.2, 2.2]
        root.addChild(fill)

        // The listener's albums, standing on the table edge facing out.
        let covers = await coverMaterials(count: 11)
        var slots: [(SIMD3<Float>, Float)] = []
        for i in 0..<5 { slots.append((SIMD3<Float>(-0.6 + Float(i) * 0.3, 0, 0.41), 0)) }
        for i in 0..<3 {
            let z = -0.26 + Float(i) * 0.26
            slots.append((SIMD3<Float>(-0.76, 0, z), -Float.pi / 2))
            slots.append((SIMD3<Float>(0.76, 0, z), Float.pi / 2))
        }
        for (index, slot) in slots.enumerated() {
            let sleeve = sleeve(material: covers[index % covers.count])
            sleeve.position = slot.0 + [0, 0.775, 0]
            sleeve.orientation = simd_quatf(angle: slot.1, axis: [0, 1, 0])
            root.addChild(sleeve)
        }
        addDecor(to: root, covers: covers)
        return root
    }

    // MARK: Decor

    static let leather = UIColor(red: 0.10, green: 0.04, blue: 0.045, alpha: 1)
    static let amber = UIColor(red: 0.96, green: 0.52, blue: 0.16, alpha: 1)
    static let neon = UIColor(red: 1.0, green: 0.16, blue: 0.24, alpha: 1)

    private static func pbr(_ color: UIColor, roughness: Float = 0.6) -> PhysicallyBasedMaterial {
        var m = PhysicallyBasedMaterial()
        m.baseColor = .init(tint: color)
        m.roughness = .init(floatLiteral: roughness)
        return m
    }

    private static func box(_ w: Float, _ h: Float, _ d: Float, at p: SIMD3<Float>,
                            _ material: RealityKit.Material, radius: Float = 0) -> ModelEntity {
        let e = ModelEntity(mesh: .generateBox(width: w, height: h, depth: d, cornerRadius: radius),
                            materials: [material])
        e.position = p
        return e
    }

    private static func addDecor(to root: Entity, covers: [RealityKit.Material]) {
        // Rug under the table.
        let rug = ModelEntity(mesh: .generatePlane(width: 3.0, depth: 2.0),
                              materials: [pbr(UIColor(red: 0.29, green: 0.04, blue: 0.06, alpha: 1), roughness: 1)])
        rug.position = [0, 0.003, 0]
        root.addChild(rug)

        // Couch against the back wall.
        let hide = pbr(leather, roughness: 0.35)
        root.addChild(box(2.0, 0.4, 0.8, at: [0, 0.2, -1.95], hide, radius: 0.05))
        root.addChild(box(2.0, 0.55, 0.2, at: [0, 0.62, -2.28], hide, radius: 0.05))
        for x in [-1.0, 1.0] as [Float] { root.addChild(box(0.2, 0.55, 0.8, at: [x, 0.45, -1.95], hide, radius: 0.05)) }

        // Neon sign above the couch.
        if let sign = neonSign("BACKROOM") {
            sign.position = [0, 2.3, -2.36]
            root.addChild(sign)
        }
        let glow = PointLight()
        glow.light = PointLightComponent(color: neon, intensity: 2200, attenuationRadius: 3)
        glow.position = [0, 2.2, -1.9]
        root.addChild(glow)
        let wash = PointLight()
        wash.light = PointLightComponent(color: lamp, intensity: 1400, attenuationRadius: 4)
        wash.position = [0, 1.4, -1.2]
        root.addChild(wash)

        // Vinyl wall: two 3x2 blocks either side of the sign, sleeves and bare records alternating.
        var slot = 0
        for side in [-1, 1] as [Float] {
            for row in 0..<2 {
                for column in 0..<3 {
                    let x = side * (0.95 + Float(column) * 0.42)
                    let y = 1.55 + Float(row) * 0.45
                    let piece = slot.isMultiple(of: 2)
                        ? wallSleeve(material: covers[(slot / 2) % covers.count])
                        : record(label: slot % 4 == 1 ? lamp : amber)
                    piece.position = [x, y, -2.37]
                    root.addChild(piece)
                    slot += 1
                }
            }
        }

        // Tall speakers either side of the table.
        let cabinet = pbr(UIColor(white: 0.04, alpha: 1), roughness: 0.5)
        let cone = pbr(UIColor(white: 0.13, alpha: 1), roughness: 0.7)
        for x in [-1.55, 1.55] as [Float] {
            let speaker = box(0.36, 1.05, 0.36, at: [x, 0.525, -1.2], cabinet, radius: 0.01)
            for (y, r) in [(0.28, 0.12), (-0.05, 0.12), (-0.33, 0.06)] as [(Float, Float)] {
                let driver = ModelEntity(mesh: .generateCylinder(height: 0.02, radius: r), materials: [cone])
                driver.orientation = simd_quatf(angle: .pi / 2, axis: [1, 0, 0])
                driver.position = [0, y, 0.18]
                speaker.addChild(driver)
            }
            root.addChild(speaker)
        }

        // Record shelf on the left wall, packed with spines.
        let wood = pbr(UIColor(red: 0.12, green: 0.06, blue: 0.05, alpha: 1), roughness: 0.7)
        let shelf = box(0.36, 1.0, 1.3, at: [-2.4, 0.5, -0.5], wood)
        root.addChild(shelf)
        let spineColors: [UIColor] = [lamp, paper, wall, amber, UIColor(white: 0.08, alpha: 1), leather]
        var rng = SeededGenerator(seed: 7)
        for level in 0..<2 {
            for i in 0..<34 {
                let color = spineColors[Int(rng.next() % UInt64(spineColors.count))]
                let spine = box(0.3, 0.31, 0.012, at: [0.02, -0.25 + Float(level) * 0.45, -0.6 + Float(i) * 0.036],
                                pbr(color, roughness: 0.8))
                shelf.addChild(spine)
            }
        }

        // Turntable on a low cabinet to the right.
        let console = box(0.7, 0.62, 0.5, at: [2.1, 0.31, -0.3], wood, radius: 0.01)
        let deck = box(0.46, 0.06, 0.36, at: [0, 0.34, 0], cabinet, radius: 0.01)
        console.addChild(deck)
        let platter = ModelEntity(mesh: .generateCylinder(height: 0.01, radius: 0.15),
                                  materials: [pbr(UIColor(white: 0.03, alpha: 1), roughness: 0.25)])
        platter.position = [-0.05, 0.04, 0]
        deck.addChild(platter)
        let label = ModelEntity(mesh: .generateCylinder(height: 0.012, radius: 0.05), materials: [UnlitMaterial(color: lamp)])
        platter.addChild(label)
        let arm = box(0.012, 0.012, 0.22, at: [0.17, 0.05, 0.02], pbr(UIColor(white: 0.7, alpha: 1), roughness: 0.2))
        arm.orientation = simd_quatf(angle: 0.35, axis: [0, 1, 0])
        deck.addChild(arm)
        root.addChild(console)
    }

    /// A glossy black record facing the room, with a coloured label.
    private static func record(label color: UIColor) -> Entity {
        let disc = ModelEntity(mesh: .generateCylinder(height: 0.006, radius: 0.17),
                               materials: [pbr(UIColor(white: 0.02, alpha: 1), roughness: 0.22)])
        disc.orientation = simd_quatf(angle: .pi / 2, axis: [1, 0, 0])
        let center = ModelEntity(mesh: .generateCylinder(height: 0.008, radius: 0.055),
                                 materials: [UnlitMaterial(color: color)])
        disc.addChild(center)
        return disc
    }

    /// A sleeve hung on the wall with its record sliding out of the right side.
    private static func wallSleeve(material: RealityKit.Material) -> Entity {
        let holder = Entity()
        let disc = record(label: lamp)
        disc.position = [0.1, 0, -0.006]
        holder.addChild(disc)
        let back = ModelEntity(mesh: .generateBox(width: 0.34, height: 0.34, depth: 0.006),
                               materials: [UnlitMaterial(color: .black)])
        holder.addChild(back)
        let art = ModelEntity(mesh: .generatePlane(width: 0.34, height: 0.34), materials: [material])
        art.position = [0, 0, 0.0035]
        holder.addChild(art)
        return holder
    }

    /// Glowing extruded text, centred on its origin.
    private static func neonSign(_ text: String) -> Entity? {
        let mesh = MeshResource.generateText(text, extrusionDepth: 0.02,
                                             font: .systemFont(ofSize: 0.2, weight: .heavy),
                                             containerFrame: .zero, alignment: .center, lineBreakMode: .byClipping)
        let sign = ModelEntity(mesh: mesh, materials: [UnlitMaterial(color: neon)])
        let bounds = sign.visualBounds(relativeTo: nil)
        sign.position = -bounds.center
        let holder = Entity()
        holder.addChild(sign)
        return holder
    }

    private static func plane(width: Float, depth: Float, color: UIColor, roughness: Float) -> ModelEntity {
        var m = PhysicallyBasedMaterial()
        m.baseColor = .init(tint: color)
        m.roughness = .init(floatLiteral: roughness)
        return ModelEntity(mesh: .generatePlane(width: width, depth: depth), materials: [m])
    }

    private static func wallPlane(width: Float, height: Float, color: UIColor) -> ModelEntity {
        var m = PhysicallyBasedMaterial()
        m.baseColor = .init(tint: color)
        m.roughness = .init(floatLiteral: 1)
        return ModelEntity(mesh: .generatePlane(width: width, height: height), materials: [m])
    }

    private static func cashStack(count: Int, at position: SIMD3<Float>, yaw: Float) -> Entity {
        var bills = PhysicallyBasedMaterial()
        bills.baseColor = .init(tint: paper)
        bills.roughness = 0.85
        var band = PhysicallyBasedMaterial()
        band.baseColor = .init(tint: lamp)
        band.roughness = 0.5
        let stack = Entity()
        for i in 0..<count {
            let brick = ModelEntity(mesh: .generateBox(width: 0.16, height: 0.022, depth: 0.07, cornerRadius: 0.002),
                                    materials: [bills])
            brick.position = [Float(i % 2) * 0.006, 0.011 + Float(i) * 0.023, 0]
            let strap = ModelEntity(mesh: .generateBox(width: 0.03, height: 0.0235, depth: 0.0715),
                                    materials: [band])
            brick.addChild(strap)
            stack.addChild(brick)
        }
        stack.position = position
        stack.orientation = simd_quatf(angle: yaw, axis: [0, 1, 0])
        return stack
    }

    /// A record sleeve standing up, leaning back slightly: art on the front, black behind.
    private static func sleeve(material: RealityKit.Material) -> Entity {
        let size: Float = 0.26
        let holder = Entity()
        let lean = Entity()
        lean.orientation = simd_quatf(angle: -0.2, axis: [1, 0, 0])
        let art = ModelEntity(mesh: .generatePlane(width: size, height: size), materials: [material])
        art.position = [0, size / 2, 0.0035]
        let back = ModelEntity(mesh: .generateBox(width: size, height: size, depth: 0.006),
                               materials: [UnlitMaterial(color: .black)])
        back.position = [0, size / 2, 0]
        lean.addChild(back)
        lean.addChild(art)
        holder.addChild(lean)
        return holder
    }

    /// Covers from the library (local artwork files), padded with plain sleeves
    /// in the room's colours when there aren't enough.
    private static func coverMaterials(count: Int) async -> [RealityKit.Material] {
        var materials: [RealityKit.Material] = []
        let urls = MediaLibrary.shared.albums.compactMap(\.artworkURL).filter(\.isFileURL).shuffled()
        for url in urls.prefix(count) {
            guard let image = UIImage(contentsOfFile: url.path)?
                    .preparingThumbnail(of: CGSize(width: 384, height: 384)),
                  let cg = image.cgImage,
                  let texture = try? await TextureResource(image: cg, options: .init(semantic: .color))
            else { continue }
            var m = UnlitMaterial()
            // A touch under white: the covers read as lit by the lamp, not as screens.
            m.color = .init(tint: UIColor(white: 0.82, alpha: 1), texture: .init(texture))
            materials.append(m)
        }
        let plain: [UIColor] = [lamp, paper, wall, UIColor(white: 0.12, alpha: 1)]
        var i = 0
        while materials.count < min(count, 4) || materials.isEmpty {
            materials.append(UnlitMaterial(color: plain[i % plain.count]))
            i += 1
        }
        return materials
    }
}

// MARK: - Grain

/// Fine animated noise at low opacity, redrawn 12 times a second.
private struct FilmGrain: View {
    var animated: Bool

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1.0 / 12)) { context in
            Canvas { gc, size in
                var rng = SeededGenerator(seed: animated
                                          ? UInt64(context.date.timeIntervalSinceReferenceDate * 12) : 1)
                for _ in 0..<1400 {
                    let x = Double.random(in: 0..<size.width, using: &rng)
                    let y = Double.random(in: 0..<size.height, using: &rng)
                    let white = Double.random(in: 0...1, using: &rng) > 0.5
                    gc.fill(Path(CGRect(x: x, y: y, width: 1.5, height: 1.5)),
                            with: .color(white ? .white.opacity(0.09) : .black.opacity(0.18)))
                }
            }
        }
        .blendMode(.overlay)
    }
}

private struct SeededGenerator: RandomNumberGenerator {
    var state: UInt64
    init(seed: UInt64) { state = seed &* 0x9E37_79B9_7F4A_7C15 | 1 }
    mutating func next() -> UInt64 {
        state ^= state << 13; state ^= state >> 7; state ^= state << 17
        return state
    }
}

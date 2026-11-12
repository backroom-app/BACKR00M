import RealityKit
import SwiftUI
import UIKit

/// The onboarding's opening shot: a red count room from Carti's WLR-era leak
/// "Backroom". A black lacquer table under one hard red lamp, banded cash on
/// it, and the listener's own album covers standing around its edge. The camera
/// drifts in a slow, low arc; a film-grain layer sits on top.
struct BackroomRoom: View {
    var animated: Bool

    var body: some View {
        TimelineView(.animation(paused: !animated)) { context in
            let t = animated ? context.date.timeIntervalSince(BackroomRoom.start) : 4
            RealityView { content in
                content.camera = .virtual
                content.add(await BackroomScene.make())
            } update: { content in
                guard let root = content.entities.first else { return }
                // Push in over the first 7 s, then hold; sway ±24° around the table.
                let push = Float(min(t / 7, 1))
                let eased = 1 - (1 - push) * (1 - push)
                let sway = Float(sin(t * 0.14)) * 0.42
                root.position = [0, -0.95, -3.5 + 0.85 * eased]
                root.orientation = simd_quatf(angle: sway, axis: [0, 1, 0])
                    * simd_quatf(angle: 0.16, axis: [1, 0, 0])
            }
        }
        .background(Color(red: 0.03, green: 0.01, blue: 0.015))
        .overlay { FilmGrain(animated: animated).allowsHitTesting(false) }
        .accessibilityHidden(true)
    }

    private static let start = Date()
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
        return root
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

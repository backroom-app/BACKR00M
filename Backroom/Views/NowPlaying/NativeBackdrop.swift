import SwiftUI
import Darwin
import MetalKit
import ObjectiveC
import MachO

/// The system's own Now Playing backdrop (private MediaCoreUI.BackdropView, a SwiftUI struct holding only its image),
/// hosted as-is. iOS 27 exports none of its symbols, so the type and its intensity key come from MediaCoreUI's
/// Swift type list (PrivateType). Used when the running OS has it in that shape; otherwise
/// `AnimatedArtworkBackground` keeps the Metal replica.
enum NativeBackdrop {
    private static var backdropType: (any View.Type)? {
        PrivateType.backdropView.resolved({ metadata($0) as? any View.Type }, absent: nil)
    }
    private static var intensityKey: (any EnvironmentKey.Type)? {
        PrivateType.backdropIntensityKey.resolved({ metadata($0) as? any EnvironmentKey.Type }, absent: nil)
    }

    static let available: Bool = {
        let ok = backdropType.flatMap { built($0, nil) } != nil
        print("[BD] backdrop path: \(ok ? "APPLE MediaCoreUI" : "fallback (MediaCoreUI.BackdropView missing or changed)")")
        return ok
    }()

    /// Checked apart from `available`: a missing key should lose only the intensity, not the whole backdrop.
    static let hasIntensity: Bool = {
        let ok = intensityKey.map { takesFloat($0) } ?? false
        print("[BD] intensity key: \(ok ? "available" : "MISSING, running at the wrapper's default")")
        return ok
    }()

    /// The reference Now Playing runs the renderer at intensity 0.2: only exactly 1.0 (the key's default)
    /// ramps pinchMix up and turns on the warped mesh. `-AMR-bdnointensity YES` to A/B.
    private static let intensity: Float = 0.2

    @MainActor static func make(_ image: UIImage?) -> AnyView {
        guard let view = backdropType.flatMap({ built($0, image) }) else { return AnyView(Color.black) }
        guard hasIntensity, let key = intensityKey, !LaunchHooks.flag("AMR-bdnointensity") else { return view }
        return setting(key, to: intensity, on: view)
    }

    private static func metadata(_ accessFunction: UnsafeRawPointer) -> Any.Type {
        let access = unsafeBitCast(accessFunction, to: (@convention(c) (Int) -> UnsafeRawPointer).self)
        return unsafeBitCast(access(0), to: Any.Type.self)
    }

    /// BackdropView is `struct { let image: UIImage? }` on iOS 27.0.1; any other shape is refused.
    private static func built<V: View>(_: V.Type, _ image: UIImage?) -> AnyView? {
        guard MemoryLayout<V>.size == MemoryLayout<UIImage?>.size else { return nil }
        let view = unsafeBitCast(image, to: V.self)
        let fields = Mirror(reflecting: view).children.map { "\($0.label ?? ""): \(type(of: $0.value))" }
        return fields == ["image: \(UIImage?.self)"] ? AnyView(view) : nil
    }

    private static func takesFloat<K: EnvironmentKey>(_: K.Type) -> Bool { K.Value.self == Float.self }

    private static func setting<K: EnvironmentKey>(_: K.Type, to value: Float, on view: AnyView) -> AnyView {
        guard let value = value as? K.Value else { return view }
        return AnyView(view.transformEnvironment(\.self) { $0[K.self] = value })
    }

    @MainActor fileprivate static var screenSize: CGSize? {
        (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.screen.bounds.size
    }
}

/// The reference Now Playing gradient, from iOS 27.0.1 MediaCoreUI (UIKit `BackdropView.gradientView`): black, stops
/// 0.5 -> 1.0, alpha 0 -> 0.4, or 0.1 -> 0.5 while its legibility overlay is on (`-AMR-bdlegib YES` to compare).
private struct NowPlayingGradient: TouchlessRepresentable {
    final class V: TouchlessView { override class var layerClass: AnyClass { CAGradientLayer.self } }
    func makeUIView(context: Context) -> V {
        let v = V()
        let alphas: [CGFloat] = LaunchHooks.flag("AMR-bdlegib") ? [0.1, 0.5] : [0, 0.4]
        let g = v.layer as! CAGradientLayer
        g.locations = [0.5, 1]
        g.colors = alphas.map { UIColor.black.withAlphaComponent($0).cgColor }
        return v
    }
    func updateUIView(_ v: V, context: Context) {}
}

struct NativeBackdropView: View {
    let artworkURL: URL?
    let fallbackName: String
    @State private var image: UIImage?

    var body: some View {
        GeometryReader { g in
            // The reference app sizes the renderer and gradient to the screen. Our slot starts 40pt above and beside it
            // (ChoreographedBackdrop's overscan, kept for the replica) and runs past the bottom, so place them
            // back on the screen. The slot's black still covers anything a transition reveals.
            // `-AMR-bdoverscan YES` restores the old slot-sized host to A/B.
            let overscan = LaunchHooks.flag("AMR-bdoverscan")
            let size = overscan ? g.size : NativeBackdrop.screenSize ?? g.size
            ZStack {
                NativeBackdrop.make(image)
                if !LaunchHooks.flag("AMR-bdnogradient") { NowPlayingGradient() }
            }
            .frame(width: size.width, height: size.height)
            .position(x: g.size.width / 2, y: overscan ? g.size.height / 2 : 40 + size.height / 2)
        }
        .clipped()
            .background(Color.black) // nothing (GlassPane, popup fill) may show through the view
            .overlay {
                // EXPERIMENT `-AMR-bdfx YES`: the system's own NowPlayingArtworkBackgroundEffect.EffectLayer
                // (variable blur + gradient colour adjustments) over the field. padding cancels the +80pt host frame.
                if LaunchHooks.flag("AMR-bdfx") { AppleEffectOverlay().padding(Design.NowPlaying.backdropEffectInset).allowsHitTesting(false) }
            }
            .task(id: artworkURL?.absoluteString ?? fallbackName) {
                let full = await AppleBackdropView.Coordinator.loadImage(
                    url: artworkURL, fallback: fallbackName,
                    key: artworkURL?.absoluteString ?? fallbackName)
                guard !Task.isCancelled else { return }
                // EXPERIMENT: `-AMR-bdsize N` feeds an N-pt-wide copy (what size does Music hand it?).
                let n = CGFloat(LaunchHooks.int("AMR-bdsize"))
                if let full, n > 0 {
                    let sz = CGSize(width: n, height: n * full.size.height / full.size.width)
                    let fmt = UIGraphicsImageRendererFormat(); fmt.scale = 1
                    image = UIGraphicsImageRenderer(size: sz, format: fmt).image { _ in full.draw(in: CGRect(origin: .zero, size: sz)) }
                } else { image = full }
                #if DEBUG
                if LaunchHooks.object("AMR-bdpinch") != nil || LaunchHooks.object("AMR-bdwarp") != nil {
                    try? await Task.sleep(nanoseconds: 5_000_000_000)
                    BackdropDump.poke()   // EXPERIMENT: write the renderer's own pinchMix / warpMix ivars
                }
                if LaunchHooks.flag("AMR-bdspec") {
                    try? await Task.sleep(nanoseconds: 3_000_000_000)
                    await BackdropDump.logSpectrum()
                }
                if LaunchHooks.flag("AMR-bddump") {
                    try? await Task.sleep(nanoseconds: 6_000_000_000)
                    BackdropDump.run()
                }
                #endif
            }
    }
}

#if DEBUG
// Diagnostic only (`-AMR-bddump YES`): what the phone's OWN MediaCoreUI builds for the hosted view.
@MainActor enum BackdropDump {
    static func run() {
        // Copy the phone's OWN MediaCoreUI resources (iOS 27.0.1 shader + assets) into Documents so
        // they can be pulled with `devicectl device copy from`. Copy-only: never overwrites.
        let src = "/System/Library/PrivateFrameworks/MediaCoreUI.framework/"
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        for n in ["default.metallib", "Assets.car"] {
            let dst = docs.appendingPathComponent("mcui27_" + n)
            if FileManager.default.fileExists(atPath: dst.path) { print("[BDDUMP] pull \(n): already at \(dst.path)"); continue }
            do { try FileManager.default.copyItem(atPath: src + n, toPath: dst.path); print("[BDDUMP] pull \(n): OK -> \(dst.path)") }
            catch { print("[BDDUMP] pull \(n): FAILED \(error)") }
        }
        dumpImageSegments()
        dumpClasses()
        if LaunchHooks.flag("AMR-bdlayer") { probeEffectLayer() }
        if LaunchHooks.flag("AMR-bdmem") { readMemoryList() }
        if LaunchHooks.flag("AMR-bdsyms") {
            // Real iOS 27.0.1 addresses of SwiftUI's gradient APIs, so BL targets in the code dump can be matched to them.
            for symbol in [PrivateSymbol.linearGradientInit, .gradientStopInit, .gradientStopsInit, .gradientColorsInit] {
                let a: UInt? = symbol.resolved({ UInt(bitPattern: $0) & 0x7FFFFFFFFF }, absent: nil)
                print("[BDSYM] \(a.map { "0x" + String($0, radix: 16) } ?? "nil") \(symbol.rawValue)")
            }
        }
        if LaunchHooks.enabled, let a = UserDefaults.standard.string(forKey: "AMR-bdaddrs") {   // e.g. "1d72441f0,1d7247550"
            for h in a.split(separator: ",") {
                guard let v = UInt(h, radix: 16), let p = UnsafeRawPointer(bitPattern: v) else { continue }
                var i = Dl_info()
                if dladdr(p, &i) != 0 { print("[BDADDR] 0x\(h) -> \(i.dli_sname.map { String(cString: $0) } ?? "?") + \(v - UInt(bitPattern: i.dli_saddr)) in \(i.dli_fname.map { String(cString: $0) } ?? "?")") }
                else { print("[BDADDR] 0x\(h) -> no symbol") }
            }
        }
        var info = Dl_info()
        if PrivateType.backdropView.resolved({ dladdr($0, &info) != 0 }, absent: false), let img = info.dli_fname {
            print("[BDDUMP] image \(String(cString: img))")
            var n: UInt32 = 0
            if let names = objc_copyClassNamesForImage(img, &n) {
                for i in 0..<Int(n) { print("[BDDUMP] class \(String(cString: names[i]))") }
                free(names)
            }
        }
        for scene in UIApplication.shared.connectedScenes {
            for w in (scene as? UIWindowScene)?.windows ?? [] { find(w) }
        }
    }
    /// Copies this process's mapped MediaCoreUI segments (the iOS 27.0.1 code, which lives in the dyld
    /// cache and exists nowhere on disk) to Documents. Copy-only, never overwrites; unreadable pages are skipped.
    private static func dumpImageSegments() {
        var info = Dl_info()
        guard PrivateType.backdropView.resolved({ dladdr($0, &info) != 0 }, absent: false), let base = info.dli_fbase else { return }
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let hdr = base.assumingMemoryBound(to: mach_header_64.self)
        var segs: [(String, UInt64, UInt64)] = []
        var lc = UnsafeRawPointer(hdr + 1)
        for _ in 0..<hdr.pointee.ncmds {
            let c = lc.assumingMemoryBound(to: load_command.self).pointee
            if c.cmd == UInt32(LC_SEGMENT_64) {
                var sc = lc.assumingMemoryBound(to: segment_command_64.self).pointee
                let name = withUnsafeBytes(of: &sc.segname) { String(cString: $0.bindMemory(to: CChar.self).baseAddress!) }
                segs.append((name, sc.vmaddr, sc.vmsize))
            }
            lc += Int(c.cmdsize)
        }
        guard let text = segs.first(where: { $0.0 == "__TEXT" }) else { return }
        var meta = "fbase=0x\(String(UInt(bitPattern: base), radix: 16))\n"
        for (name, vmaddr, vmsize) in segs where vmsize > 0 && name != "__LINKEDIT" { // __LINKEDIT is the whole cache (~650MB)
            let dst = docs.appendingPathComponent("mcui27_seg\(name).bin")
            meta += "\(name) vmaddr=0x\(String(vmaddr, radix: 16)) size=0x\(String(vmsize, radix: 16)) runtime=0x\(String(UInt(bitPattern: base) + UInt(vmaddr - text.1), radix: 16))\n"
            if FileManager.default.fileExists(atPath: dst.path) { continue }
            var out = Data(count: Int(vmsize))
            let addr = UInt(bitPattern: base) + UInt(vmaddr - text.1)
            var got = 0
            out.withUnsafeMutableBytes { buf in
                var off = 0
                while off < Int(vmsize) {
                    let n = min(1 << 16, Int(vmsize) - off); var r: vm_size_t = 0
                    if vm_read_overwrite(mach_task_self_, vm_address_t(addr + UInt(off)), vm_size_t(n),
                                         vm_address_t(bitPattern: buf.baseAddress! + off), &r) == KERN_SUCCESS { got += Int(r) }
                    off += n
                }
            }
            try? out.write(to: dst)
            print("[BDDUMP] seg \(name) size=\(vmsize) read=\(got)")
        }
        try? meta.write(to: docs.appendingPathComponent("mcui27_segments.txt"), atomically: true, encoding: .utf8)
        print("[BDDUMP] segments written")
    }

    /// Methods (with live code addresses), ivars and superclass of the scrim/blur/effect classes.
    private static func dumpClasses() {
        var info = Dl_info()
        guard PrivateType.backdropView.resolved({ dladdr($0, &info) != 0 }, absent: false), let img = info.dli_fname else { return }
        var n: UInt32 = 0
        guard let names = objc_copyClassNamesForImage(img, &n) else { return }
        let want = ["Scrim", "EdgeRamp", "BlurLayer", "ColorAdjustments", "EffectLayer", "ReplicatorLayer", "CustomArtworkBackground", "GradientView"]
        for i in 0..<Int(n) {
            let cn = String(cString: names[i])
            guard want.contains(where: { cn.contains($0) }), let cls = NSClassFromString(cn) ?? objc_getClass(cn) as? AnyClass else { continue }
            print("[BDCLS] class \(cn) super=\(class_getSuperclass(cls).map { NSStringFromClass($0) } ?? "nil") instSize=\(class_getInstanceSize(cls))")
            var mc: UInt32 = 0
            if let ms = class_copyMethodList(cls, &mc) {
                for j in 0..<Int(mc) {
                    let m = ms[j]; let imp = unsafeBitCast(method_getImplementation(m), to: UInt.self) & 0x7FFFFFFFFF
                    print("[BDCLS]   -\(NSStringFromSelector(method_getName(m))) imp=0x\(String(imp, radix: 16)) enc=\(String(cString: method_getTypeEncoding(m)!))")
                }
                free(ms)
            }
            var ic: UInt32 = 0
            if let iv = class_copyIvarList(cls, &ic) {
                for j in 0..<Int(ic) { print("[BDCLS]   ivar \(String(cString: ivar_getName(iv[j])!)) off=\(ivar_getOffset(iv[j])) enc=\(ivar_getTypeEncoding(iv[j]).map { String(cString: $0) } ?? "?")") }
                free(iv)
            }
        }
        free(names)
    }

    /// Builds the system's own NowPlayingArtworkBackgroundEffect.EffectLayer and prints its real layer tree.
    private static func probeEffectLayer() {
        let names = ["_TtCV11MediaCoreUI33NowPlayingArtworkBackgroundEffect11EffectLayer",
                     "_TtCV11MediaCoreUI33NowPlayingArtworkBackgroundEffectP33_0BADDE1E8FA0478530CC88B691A6D29121ColorAdjustmentsLayer"]
        for n in names {
            guard let cls = NSClassFromString(n) as? CALayer.Type else { print("[BDLAY] no class \(n)"); continue }
            // For the EffectLayer: try every value of its byte at offset 50 (artworkAspectRatio); the
            // ColorAdjustmentsLayer alone is probed once.
            for aspect in Array(0...3) {
                let l = cls.init()
                let raw = Unmanaged.passUnretained(l).toOpaque()
                if n.hasSuffix("11EffectLayer") {
                    raw.storeBytes(of: 1, toByteOffset: 48, as: UInt8.self); raw.storeBytes(of: 1, toByteOffset: 49, as: UInt8.self)
                    raw.storeBytes(of: UInt8(aspect), toByteOffset: 50, as: UInt8.self)
                    print("[BDLAY] ===== EffectLayer artworkAspectRatio byte = \(aspect)")
                } else {
                    raw.storeBytes(of: UInt8(aspect), toByteOffset: 48, as: UInt8.self)   // ColorAdjustmentsLayer.artworkAspectRatio
                    print("[BDLAY] ===== ColorAdjustmentsLayer own byte@48 = \(aspect)")
                }
                l.frame = CGRect(x: 0, y: 0, width: 390, height: 844)
                l.setNeedsLayout(); l.layoutIfNeeded()
                describe(l, 0)
            }
        }
    }
    private static func describe(_ l: CALayer, _ d: Int) {
        let pad = String(repeating: "  ", count: d)
        func c(_ x: Any) -> String { let cg = x as! CGColor; return "(" + (cg.components ?? []).map { String(format: "%.4f", Double($0)) }.joined(separator: ",") + ")" }
        var t = "[BDLAY] \(pad)\(type(of: l)) frame=\(l.frame) opacity=\(l.opacity) hidden=\(l.isHidden) comp=\(String(describing: l.compositingFilter)) filters=\(String(describing: l.filters)) bgFilters=\(String(describing: l.backgroundFilters)) mask=\(l.mask != nil)"
        if let g = l as? CAGradientLayer {
            t += " GRADIENT colors=\((g.colors ?? []).map { c($0) }) locations=\(String(describing: g.locations)) start=\(g.startPoint) end=\(g.endPoint) type=\(g.type.rawValue)"
        }
        print(t)
        for k in (l.filters ?? []) { if let f = k as? NSObject { print("[BDLAY] \(pad)  filter \(f) name=\(String(describing: f.value(forKey: "name"))) inputKeys=\(String(describing: f.value(forKey: "inputKeys")))") } }
        for k in (l.backgroundFilters ?? []) { if let f = k as? NSObject { print("[BDLAY] \(pad)  bgfilter \(f) name=\(String(describing: f.value(forKey: "name")))") } }
        for s in l.sublayers ?? [] { describe(s, d + 1) }
    }

    /// `-AMR-bdspec YES`: prints the renderer's on-screen frame, aspect and live uniforms (time, warp, pinch, scrims, spectrum) once a second.
    static func logSpectrum() async {
        let secs = max(25, LaunchHooks.int("AMR-bdspec"))   // `-AMR-bdspec 90` logs 90 s
        for _ in 0..<secs {
            func walk(_ v: UIView) {
                if let m = v as? MTKView, let d = m.delegate {
                    var line = "[BDSPEC] frame=\(m.convert(m.bounds, to: nil))"
                    for c in Mirror(reflecting: d).children {
                        if c.label == "aspectRatio" { line += " aspect=\(c.value)" }
                        if c.label == "uniforms" {
                            let t = String(describing: c.value)
                            line += " \(t.prefix(22))"
                            if let r = t.range(of: "textureTransitionMix:") { line += " \(t[r.lowerBound...].prefix(240))" }
                        }
                    }
                    print(line)
                }
                v.subviews.forEach(walk)
            }
            for scene in UIApplication.shared.connectedScenes { for w in (scene as? UIWindowScene)?.windows ?? [] { walk(w) } }
            try? await Task.sleep(nanoseconds: 1_000_000_000)
        }
    }

    /// Writes Float ivars on MediaCoreUI's CompositeRenderer (found via the hosted MTKView's delegate). Experiment only.
    static func poke() {
        func walk(_ v: UIView) {
            if let m = v as? MTKView, let d = m.delegate as? NSObject {
                let cls: AnyClass = object_getClass(d)!
                let raw = Unmanaged.passUnretained(d).toOpaque()
                for (key, name) in [("AMR-bdpinch", "pinchMix"), ("AMR-bdwarp", "warpMix")] {
                    guard UserDefaults.standard.object(forKey: key) != nil else { continue }
                    let val = Float(UserDefaults.standard.double(forKey: key))
                    if let iv = class_getInstanceVariable(cls, name) {
                        let off = ivar_getOffset(iv); raw.storeBytes(of: val, toByteOffset: off, as: Float.self)
                        print("[BDPOKE] \(name) offset=\(off) <- \(val)")
                    } else { print("[BDPOKE] ivar \(name) not found on \(cls)") }
                }
            }
            v.subviews.forEach(walk)
        }
        for scene in UIApplication.shared.connectedScenes { for w in (scene as? UIWindowScene)?.windows ?? [] { walk(w) } }
    }

    /// Reads 32 bytes at each hex address listed in Documents/ext_targets.txt -> Documents/ext_mem.txt (never overwrites).
    private static func readMemoryList() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let out = docs.appendingPathComponent("ext_mem.txt")
        guard let list = try? String(contentsOf: docs.appendingPathComponent("ext_targets.txt"), encoding: .utf8),
              !FileManager.default.fileExists(atPath: out.path) else { print("[BDMEM] no list or output exists"); return }
        var text = ""
        for line in list.split(separator: "\n") {
            guard let a = UInt(line.trimmingCharacters(in: .whitespaces), radix: 16) else { continue }
            var buf = [UInt8](repeating: 0, count: 32); var got: vm_size_t = 0
            let kr = buf.withUnsafeMutableBytes { vm_read_overwrite(mach_task_self_, vm_address_t(a), 32, vm_address_t(bitPattern: $0.baseAddress!), &got) }
            text += String(a, radix: 16) + " " + (kr == KERN_SUCCESS ? buf.map { String(format: "%02x", $0) }.joined() : "ERR") + "\n"
        }
        try? text.write(to: out, atomically: true, encoding: .utf8)
        print("[BDMEM] wrote \(text.split(separator: "\n").count) lines")
    }

    private static func find(_ v: UIView) {
        if String(describing: type(of: v)).contains("Backdrop") { walk(v, 0); return }
        v.subviews.forEach(find)
    }
    private static func walk(_ v: UIView, _ d: Int) {
        let pad = String(repeating: "  ", count: d)
        let l = v.layer
        print("[BDDUMP] \(pad)view \(type(of: v)) layer=\(type(of: l)) frame=\(v.frame) alpha=\(v.alpha) opaque=\(v.isOpaque) bg=\(String(describing: v.backgroundColor)) filters=\(String(describing: l.filters)) comp=\(String(describing: l.compositingFilter)) mask=\(l.mask != nil) cornerR=\(l.cornerRadius)")
        for s in l.sublayers ?? [] where !(s.delegate is UIView) { print("[BDDUMP] \(pad)  sublayer \(type(of: s)) frame=\(s.frame) opacity=\(s.opacity) filters=\(String(describing: s.filters))") }
        if let m = v as? MTKView {
            print("[BDDUMP] \(pad)  MTKView fmt=\(m.colorPixelFormat.rawValue) fps=\(m.preferredFramesPerSecond) paused=\(m.isPaused) clear=\(m.clearColor) colorspace=\(String(describing: (m.layer as? CAMetalLayer)?.colorspace)) edr=\((m.layer as? CAMetalLayer)?.wantsExtendedDynamicRangeContent ?? false)")
            if let d = m.delegate { dumpFields(d, "delegate", pad + "  ", 3) }
        }
        dumpFields(v, "host", pad + "  ", 2)
        v.subviews.forEach { walk($0, d + 1) }
    }
    private static func dumpFields(_ x: Any, _ name: String, _ pad: String, _ depth: Int) {
        var m: Mirror? = Mirror(reflecting: x)
        print("[BDDUMP] \(pad)\(name): \(type(of: x))")
        while let mm = m {
            for c in mm.children {
                let s = String(describing: c.value)
                print("[BDDUMP] \(pad)  \(c.label ?? "_") = \(s.prefix(200))")
            }
            m = depth > 0 ? mm.superclassMirror : nil
        }
    }
}
#endif


/// Hosts the system's own EffectLayer (private class instantiated by name; its ivars 48/49 are isBlurEnabled / isColorAdjustmentEnabled).
struct AppleEffectOverlay: TouchlessRepresentable {
    final class V: TouchlessView {
        var fx: CALayer?
        override init(frame: CGRect) {
            super.init(frame: frame)
            backgroundColor = .clear
            if let cls = NSClassFromString("_TtCV11MediaCoreUI33NowPlayingArtworkBackgroundEffect11EffectLayer") as? CALayer.Type {
                let l = cls.init()
                let raw = Unmanaged.passUnretained(l).toOpaque()
                raw.storeBytes(of: 1, toByteOffset: 48, as: UInt8.self); raw.storeBytes(of: 1, toByteOffset: 49, as: UInt8.self)
                layer.addSublayer(l); fx = l
            }
        }
        required init?(coder: NSCoder) { fatalError() }
        override func layoutSubviews() { super.layoutSubviews(); fx?.frame = bounds; fx?.setNeedsLayout() }
    }
    func makeUIView(context: Context) -> V { V() }
    func updateUIView(_ v: V, context: Context) {}
}

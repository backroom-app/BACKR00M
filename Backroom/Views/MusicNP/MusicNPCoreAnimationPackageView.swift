import UIKit
import os

enum MusicNPMusicCoreUIBundle {
    final class BundleFinder {}

    // 0x1000418b8
    static let module: Bundle = {
        let bundleName = "MusicFoundation_MusicCoreUI"
        let overrides: [URL] = []
        let candidates = overrides + [
            Bundle.main.resourceURL,
            Bundle(for: BundleFinder.self).resourceURL,
            Bundle.main.bundleURL,
        ]
        for candidate in candidates {
            if let url = candidate?.appendingPathComponent(bundleName + ".bundle"), let bundle = Bundle(url: url) {
                return bundle
            }
        }
        fatalError("unable to find bundle named \(bundleName)")
    }()
}

struct MusicNPCAPackageDefinition: Equatable {
    var name: String
    var bundle: Bundle
    var transform: CGAffineTransform
    var states: [String]
    var size: CGSize?

    init(name: String, bundle: Bundle, transform: CGAffineTransform, states: [String]) {
        self.name = name
        self.bundle = bundle
        self.transform = transform
        self.states = states
        self.size = nil
    }

    // 0x100cf079c
    func scaled(byX x: CGFloat, y: CGFloat) -> MusicNPCAPackageDefinition {
        var definition = self
        definition.transform = transform.concatenating(CGAffineTransform(scaleX: x, y: y))
        return definition
    }

    // 0x100cf08c4
    func with(size: CGSize?) -> MusicNPCAPackageDefinition {
        var definition = self
        definition.size = size
        return definition
    }

    // 0x100041378
    static var play: MusicNPCAPackageDefinition {
        MusicNPCAPackageDefinition(name: "PlayPauseStop", bundle: MusicNPMusicCoreUIBundle.module, transform: .identity, states: ["play"])
    }

    // 0x100cf0a00
    static var pause: MusicNPCAPackageDefinition {
        MusicNPCAPackageDefinition(name: "PlayPauseStop", bundle: MusicNPMusicCoreUIBundle.module, transform: .identity, states: ["pause"])
    }

    // 0x100cf0a2c
    static var stop: MusicNPCAPackageDefinition {
        MusicNPCAPackageDefinition(name: "PlayPauseStop", bundle: MusicNPMusicCoreUIBundle.module, transform: .identity, states: ["stop"])
    }

    // 0x100059140
    static var skipForward: MusicNPCAPackageDefinition {
        MusicNPCAPackageDefinition(name: "ForwardBackward", bundle: MusicNPMusicCoreUIBundle.module, transform: .identity, states: ["State 1", "State 2", "State 3", "State 4"])
    }

    // 0x100cf0a58
    static var skipBackward: MusicNPCAPackageDefinition {
        MusicNPCAPackageDefinition(name: "ForwardBackward", bundle: MusicNPMusicCoreUIBundle.module, transform: CGAffineTransform(scaleX: -1, y: 1), states: ["State 1", "State 2", "State 3", "State 4"])
    }
}

final class MusicNPPackageDataCache: Sendable {
    // 0x10004c468
    static let shared = MusicNPPackageDataCache()

    private let storage = Locked<[String: Data]>([:]) // guess

    // 0x10004ce2c
    func data(for name: String) -> Data? {
        storage.withLock { $0[name] }
    }

    // 0x100054e98
    func set(_ data: Data, for name: String) {
        storage.withLock { $0[name] = data }
    }
}

enum MusicNPCAPackageArchive {
    typealias PackageWithData = @convention(c) (AnyObject, Selector, NSData, NSString, NSDictionary?, UnsafeMutablePointer<NSError?>?) -> CAPackage?

    static let type: String = {
        guard let symbol = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "kCAPackageTypeArchive") else { return "com.apple.coreanimation-archive" }
        return symbol.assumingMemoryBound(to: NSString.self).pointee as String
    }()

    static func package(data: Data) throws -> CAPackage {
        let selector = NSSelectorFromString("packageWithData:type:options:error:")
        let implementation = (CAPackage.self as AnyObject).method(for: selector)
        let function = unsafeBitCast(implementation, to: PackageWithData.self)
        var error: NSError?
        guard let package = function(CAPackage.self, selector, data as NSData, type as NSString, nil, &error) else {
            throw error ?? NSError(domain: NSCocoaErrorDomain, code: NSFileReadCorruptFileError)
        }
        return package
    }
}

extension CAPackage {
    // 0x100036eb4
    static func make(definition: MusicNPCAPackageDefinition) throws -> CAPackage {
        if let data = MusicNPPackageDataCache.shared.data(for: definition.name) {
            return try MusicNPCAPackageArchive.package(data: data)
        }
        guard let url = definition.bundle.url(forResource: definition.name, withExtension: "caar") else {
            throw NSError(domain: NSURLErrorDomain, code: NSURLErrorUnsupportedURL)
        }
        let data = try Data(contentsOf: url)
        MusicNPPackageDataCache.shared.set(data, for: definition.name)
        return try MusicNPCAPackageArchive.package(data: data)
    }

    var musicNPGeometryFlipped: Bool {
        (value(forKey: "geometryFlipped") as? Bool) ?? false
    }

    var musicNPPublishedObjectNames: [Any] {
        (value(forKey: "publishedObjectNames") as? [Any]) ?? []
    }

    func musicNPPublishedObject(withName name: String) -> Any? {
        perform(NSSelectorFromString("publishedObjectWithName:"), with: name)?.takeUnretainedValue()
    }
}

@MainActor
final class MusicNPCoreAnimationPackageView: UIView {
    enum Error: Swift.Error {
        case missingRootLayer
    }

    // 0x100cf3a30
    private static let logger = Logger(OSLog(subsystem: "com.apple.amp.Music", category: "MusicCoreUI"))

    var definition: MusicNPCAPackageDefinition {
        // 0x100cf0d80
        didSet {
            guard definition != oldValue else { return }
            if definition.name != oldValue.name {
                loadPackage()
            }
            if definition.transform != oldValue.transform {
                setNeedsLayout()
            }
            reset()
        }
    }

    var stateName: String? {
        // 0x100cf1978
        didSet {
            guard stateName != oldValue, let packageLayer else { return }
            let state = packageLayer.perform(#selector(CALayer.state(withName:)), with: stateName)?.takeUnretainedValue() as? CAState
            if let state, let stateController {
                stateController.setState(state, of: packageLayer, transitionSpeed: UIView.areAnimationsEnabled ? 1 : 0)
            }
        }
    }

    var foregroundColor: UIColor? {
        // 0x100cf1d40
        didSet {
            guard foregroundColor != oldValue else { return }
            applyForegroundColor()
        }
    }

    var stateAnimationTimer: Timer?
    var currentStates: [String] = []
    var package: CAPackage?
    var packageLayer: CALayer?
    var stateController: CAStateController?

    // 0x100cf2edc
    init(definition: MusicNPCAPackageDefinition) {
        self.definition = definition
        super.init(frame: .zero)
        loadPackage()
        reset()
        registerForTraitChanges(UITraitCollection.systemTraitsAffectingColorAppearance) { (self: MusicNPCoreAnimationPackageView, _: UITraitCollection) in
            self.applyForegroundColor()
        }
    }

    override init(frame: CGRect) {
        fatalError("init(frame:) has not been implemented")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x100cf1460
    func loadPackage() {
        do {
            let package = try CAPackage.make(definition: definition)
            self.package = package
            guard let rootLayer = package.rootLayer else {
                throw Error.missingRootLayer
            }
            let previous = packageLayer
            packageLayer = rootLayer
            previous?.removeFromSuperlayer()
            stateController = CAStateController(layer: rootLayer)
            rootLayer.removeFromSuperlayer()
            rootLayer.isGeometryFlipped = package.musicNPGeometryFlipped
            layer.addSublayer(rootLayer)
            rootLayer.position = CGPoint(x: layer.bounds.midX, y: layer.bounds.midY)
            applyForegroundColor()
        } catch {
            Self.logger.fault("Failed to load CAPackage with definition=\(String(describing: self.definition), privacy: .public). Error=\(String(describing: error), privacy: .public)")
        }
    }

    // 0x100cf1f68
    func reset() {
        stateName = definition.states.first
        currentStates = Array(definition.states.dropFirst())
    }

    // 0x100cf208c
    func set(stateName: String, forSublayer sublayerName: String) {
        guard let sublayer = packageLayer?.sublayers?.first(where: { $0.name == sublayerName }) else { return }
        let state = sublayer.state(withName: stateName)
        if let state, let stateController {
            stateController.setState(state, of: sublayer, transitionSpeed: UIView.areAnimationsEnabled ? 1 : 0)
        }
    }

    // 0x100cf2344
    func advanceState() {
        if currentStates.isEmpty {
            currentStates = definition.states
        }
        stateName = currentStates.removeFirst()
    }

    // 0x100cf245c
    func startCyclingThroughStates(with interval: TimeInterval) {
        if let stateAnimationTimer, stateAnimationTimer.timeInterval == interval { return }
        let timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.advanceState() }
        }
        let previous = stateAnimationTimer
        stateAnimationTimer = timer
        previous?.invalidate()
    }

    // 0x100cf25ec
    func stopCyclingThroughStates() {
        guard let stateAnimationTimer else { return }
        reset()
        self.stateAnimationTimer = nil
        stateAnimationTimer.invalidate()
    }

    // 0x100cf2658
    override func layoutSubviews() {
        super.layoutSubviews()
        guard let packageLayer else { return }
        let size = definition.size ?? layer.bounds.size
        let packageBounds = packageLayer.bounds
        let scale: CGFloat
        if size.width / size.height <= packageBounds.width / packageBounds.height {
            scale = size.height / packageBounds.height
        } else {
            scale = size.width / packageBounds.width
        }
        packageLayer.transform = CATransform3DMakeAffineTransform(CGAffineTransform(scaleX: scale, y: scale).concatenating(definition.transform))
        packageLayer.position = CGPoint(x: layer.bounds.midX, y: layer.bounds.midY)
    }

    // 0x100cf28a8
    func applyForegroundColor() {
        guard let package, let foregroundColor else { return }
        for case let name as String in package.musicNPPublishedObjectNames {
            guard let layer = package.musicNPPublishedObject(withName: name) as? CALayer else { continue }
            let color = foregroundColor.resolvedColor(with: traitCollection).cgColor
            if let shapeLayer = layer as? CAShapeLayer {
                shapeLayer.fillColor = color
            } else {
                layer.backgroundColor = color
            }
        }
    }
}

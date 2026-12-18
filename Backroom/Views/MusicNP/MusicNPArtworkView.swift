import os
import UIKit

enum MusicNPDisplayUnit<Value: Equatable>: Equatable {
    case pixel(Value)
    case point(Value)
}

struct MusicNPBorder: Equatable {
    var thickness: MusicNPDisplayUnit<CGFloat>
    var color: UIColor
}

extension UIView {
    // 0x100044388
    func musicNP_setBorder(_ border: MusicNPBorder?) {
        if let border {
            let width: CGFloat
            switch border.thickness {
            case .point(let points):
                width = points
            case .pixel(let pixels):
                width = pixels / max(traitCollection.displayScale, 1.0)
            }
            layer.borderWidth = width
            layer.borderColor = border.color.cgColor
        } else {
            layer.borderWidth = 0
            layer.borderColor = nil
        }
    }
}

extension UICornerConfiguration {
    // 0x1000667e8
    static var musicNP_none: UICornerConfiguration { .corners(radius: .fixed(0)) }
}

@MainActor
protocol MusicNPArtworkPlaceholderProvider: AnyObject {
    func placeholderView(reusing view: UIView?) -> UIView
}

struct MusicNPArtwork: Equatable {
    struct Content: Equatable {
        var catalog: NSObject
        var background: UIColor?
    }

    struct Caching: Equatable {
        final class Reference {}

        var identifier: String
        weak var reference: Reference?

        // 0x100ceab98
        static func == (lhs: Caching, rhs: Caching) -> Bool {
            lhs.identifier == rhs.identifier && lhs.reference === rhs.reference
        }
    }

    struct Size: Equatable {
        enum Dimension: Equatable {
            case fractionalWidth(CGFloat)
            case fractionalHeight(CGFloat)
            case absolute(CGFloat)

            // 0x100046790
            func value(in size: CGSize) -> CGFloat {
                switch self {
                case .fractionalWidth(let fraction):
                    if size.width == .greatestFiniteMagnitude {
                        fatalError("\(Self.self): Could not compute artwork size the given size=\(size): Invalid width")
                    }
                    return size.width * fraction
                case .fractionalHeight(let fraction):
                    if size.height == .greatestFiniteMagnitude {
                        fatalError("\(Self.self): Could not compute artwork size the given size=\(size): Invalid height")
                    }
                    return size.height * fraction
                case .absolute(let value):
                    return value
                }
            }
        }

        var width: Dimension
        var height: Dimension
    }

    struct Decoration: Equatable {
        var border: MusicNPBorder?
        var cornerConfiguration: UICornerConfiguration?
        var fillColor: UIColor = .black
        var fillAxes: UIAxis = .horizontal
    }

    struct Placeholder: Equatable {
        var background: UIColor?
        var tint: UIColor?
        var image: UIImage?
        var symbolConfiguration: UIImage.SymbolConfiguration?
        var imageScaleFactor: CGFloat
        var imageAlpha: CGFloat
    }

    var content: Content?
    var caching: Caching?
    var size: Size?
    var decoration = Decoration()
    var placeholder: Placeholder?
    var placeholderViewProvider: (any MusicNPArtworkPlaceholderProvider)?
    var automaticallyClearsArtwork = true

    // 0x100061eb4
    init() {}

    // 0x1000487f4
    static func == (lhs: MusicNPArtwork, rhs: MusicNPArtwork) -> Bool {
        lhs.content == rhs.content
            && lhs.caching == rhs.caching
            && lhs.size == rhs.size
            && lhs.decoration == rhs.decoration
            && lhs.placeholder == rhs.placeholder
            && lhs.placeholderViewProvider === rhs.placeholderViewProvider
    }
}

final class MusicNPArtworkPlaceholderView: UIView {
    let contentView: UIImageView
    var typedConfiguration: MusicNPArtwork.Placeholder

    // 0x10006bd68
    init(configuration: MusicNPArtwork.Placeholder) {
        contentView = UIImageView()
        typedConfiguration = configuration
        super.init(frame: .zero)
        contentView.contentMode = .scaleToFill
        addSubview(contentView)
        apply(previous: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    // 0x10006c124
    func apply(previous: MusicNPArtwork.Placeholder?) {
        let configuration = typedConfiguration
        backgroundColor = configuration.background ?? .clear
        contentView.isHidden = configuration.image == nil
        contentView.image = configuration.image
        contentView.tintColor = configuration.tint
        contentView.alpha = configuration.imageAlpha
        guard superview != nil else { return }
        if let previous,
           previous.image == configuration.image,
           previous.imageScaleFactor == configuration.imageScaleFactor,
           previous.symbolConfiguration == configuration.symbolConfiguration {
            return
        }
        setNeedsLayout()
    }

    // 0x1000450f4
    override func layoutSubviews() {
        super.layoutSubviews()
        let size = bounds.size
        let shorter = min(size.width, size.height)
        let longer = max(size.width, size.height)
        let pointSize = min(shorter, typedConfiguration.imageScaleFactor * longer)
        let sizing = UIImage.SymbolConfiguration(pointSize: pointSize)
        contentView.preferredSymbolConfiguration = typedConfiguration.symbolConfiguration?.applying(sizing) ?? sizing
        let fit = contentView.sizeThatFits(bounds.size)
        contentView.frame = CGRect(
            x: bounds.minX + (bounds.width - fit.width) / 2,
            y: bounds.minY + (bounds.height - fit.height) / 2,
            width: fit.width,
            height: fit.height
        )
    }
}

final class MusicNPArtworkView: UIView {
    enum PlaceholderKind {
        case standard(MusicNPArtworkPlaceholderView)
        case custom(UIView)

        var view: UIView {
            switch self {
            case .standard(let view): return view
            case .custom(let view): return view
            }
        }
    }

    var typedConfiguration: MusicNPArtwork {
        didSet { configurationDidChange(oldValue) }
    }
    var imageDidChangeHandler: (() -> Void)?
    var _laidBounds: CGRect = .zero
    let imageView: UIImageView
    var placeholderKind: PlaceholderKind? {
        didSet { placeholderKindDidChange(oldValue) }
    }

    // 0x100062358
    init(configuration: MusicNPArtwork) {
        typedConfiguration = configuration
        imageView = UIImageView()
        super.init(frame: .zero)
        contentMode = .center
        imageView.layer.minificationFilter = .trilinear
        imageView.layer.magnificationFilter = .trilinear
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.accessibilityIgnoresInvertColors = true
        addSubview(imageView)
        updatePlaceholderView()
        updateDecoration()
        updateArtworkCatalog()
    }

    required init?(coder: NSCoder) { fatalError() }

    // 0x10004851c
    func configurationDidChange(_ old: MusicNPArtwork) {
        guard typedConfiguration != old else { return }
        updatePlaceholderView()
        updateDecoration()
        updateArtworkCatalog()
        if old.placeholderViewProvider !== typedConfiguration.placeholderViewProvider, shouldDisplayPlaceholder {
            updatePlaceholderView()
        }
    }

    // 0x100064508
    func placeholderKindDidChange(_ old: PlaceholderKind?) {
        guard old?.view != placeholderKind?.view else { return }
        old?.view.removeFromSuperview()
        guard let kind = placeholderKind else { return }
        if case .standard(let view) = kind {
            view.clipsToBounds = true
        }
        addSubview(kind.view)
        setNeedsLayout()
    }

    // 0x100ce8e04
    var currentImage: UIImage? {
        imageView.image
    }

    // 0x100049ea0
    var shouldDisplayPlaceholder: Bool {
        if imageView.image == nil && artworkCatalog != nil {
            return true
        }
        return typedConfiguration.content == nil
    }

    // 0x100ce91c8
    func setImage(_ image: UIImage?) {
        imageView.image = image
        imageView.backgroundColor = typedConfiguration.content?.background ?? .clear
        if shouldDisplayPlaceholder {
            updatePlaceholderView()
        }
        updatePlaceholderVisibility()
        updateDecoration()
        imageDidChangeHandler?()
    }

    // 0x100ce8b2c
    func invalidatePlaceholderView() {
        guard shouldDisplayPlaceholder else { return }
        updatePlaceholderView()
    }

    // 0x100048cac
    func updatePlaceholderView() {
        if let provider = typedConfiguration.placeholderViewProvider {
            if case .custom(let existing) = placeholderKind {
                placeholderKind = .custom(provider.placeholderView(reusing: existing))
            } else if shouldDisplayPlaceholder {
                placeholderKind = .custom(provider.placeholderView(reusing: nil))
            }
        } else if let placeholder = typedConfiguration.placeholder {
            switch placeholderKind {
            case .standard(let view):
                let previous = view.typedConfiguration
                view.typedConfiguration = placeholder
                if previous != placeholder {
                    view.apply(previous: previous)
                }
            case .custom, .none:
                if shouldDisplayPlaceholder {
                    placeholderKind = .standard(MusicNPArtworkPlaceholderView(configuration: placeholder))
                }
            }
        } else {
            placeholderKind = nil
        }
        updatePlaceholderVisibility()
    }

    // 0x100049488
    func updatePlaceholderVisibility() {
        guard let view = placeholderKind?.view else { return }
        if shouldDisplayPlaceholder {
            view.isHidden = typedConfiguration.placeholder == nil && typedConfiguration.placeholderViewProvider == nil
        } else {
            view.isHidden = true
        }
    }

    // 0x100042ad8
    func updateDecoration() {
        let decoration = typedConfiguration.decoration
        let imageSize = imageView.frame.size
        let boundsSize = bounds.size
        let fills = (decoration.fillAxes.contains(.horizontal) && imageSize.width < boundsSize.width)
            || (decoration.fillAxes.contains(.vertical) && imageSize.height < boundsSize.height)
        if fills {
            clipsToBounds = decoration.cornerConfiguration != nil
            backgroundColor = decoration.fillColor
            musicNP_setBorder(decoration.border)
            cornerConfiguration = decoration.cornerConfiguration ?? .musicNP_none
            imageView.musicNP_setBorder(nil)
            imageView.cornerConfiguration = .musicNP_none
        } else {
            clipsToBounds = false
            backgroundColor = .clear
            musicNP_setBorder(nil)
            cornerConfiguration = .musicNP_none
            imageView.musicNP_setBorder(decoration.border)
            imageView.cornerConfiguration = decoration.cornerConfiguration ?? .musicNP_none
        }
        if case .standard(let view) = placeholderKind {
            view.musicNP_setBorder(decoration.border)
            view.cornerConfiguration = decoration.cornerConfiguration ?? .musicNP_none
        }
    }

    var artworkCatalog: NSObject? {
        perform(NSSelectorFromString("artworkCatalog"))?.takeUnretainedValue() as? NSObject
    }

    func clearArtworkCatalogs() {
        _ = perform(NSSelectorFromString("clearArtworkCatalogs"))
    }

    // 0x100b590fc
    func originalSize(of catalog: NSObject) -> CGSize? {
        guard let tokenClass = NSClassFromString("MPStoreArtworkRequestToken"),
              let token = MusicNPArtworkCatalogs.messaging(catalog).token as? NSObject,
              token.isKind(of: tokenClass),
              let info = token.value(forKey: "imageArtworkInfo") as? NSObject,
              let size = info.value(forKey: "originalSize") as? NSValue else { return nil }
        return size.cgSizeValue
    }

    // 0x100b591d8
    func originalAspectRatio(of catalog: NSObject) -> CGFloat? {
        guard let size = originalSize(of: catalog), size.height > 0 else { return nil }
        return size.width / size.height
    }

    // 0x100049a90
    static func catalog(_ catalog: NSObject?, matches current: NSObject?) -> Bool {
        guard let current else { return catalog == nil }
        guard let catalog else { return false }
        return MusicNPArtworkCatalogs.messaging(current).isArtworkVisuallyIdentical(to: catalog)
    }

    // 0x100049620
    func updateArtworkCatalog() {
        let catalog = typedConfiguration.content?.catalog
        if !Self.catalog(catalog, matches: artworkCatalog) {
            clearArtworkCatalogs()
            if typedConfiguration.automaticallyClearsArtwork {
                setImage(nil)
            }
        }
        guard bounds.size != .zero, let catalog else {
            if imageView.image != nil {
                setImage(nil)
                setNeedsLayout()
            }
            return
        }
        let messaging = MusicNPArtworkCatalogs.messaging(catalog)
        messaging.setCacheIdentifier(typedConfiguration.caching?.identifier, forCacheReference: typedConfiguration.caching?.reference)
        messaging.destinationScale = traitCollection.displayScale
        if let size = typedConfiguration.size {
            messaging.fittingSize = CGSize(width: size.width.value(in: bounds.size), height: size.height.value(in: bounds.size))
        } else {
            messaging.fittingSize = bounds.size
        }
        messaging.renderHint |= 1
        if let current = artworkCatalog,
           MusicNPArtworkCatalogs.messaging(current).scaledFittingSize == messaging.scaledFittingSize,
           artworkCatalog != nil {
            return
        }
        if originalAspectRatio(of: catalog) != nil {
            setNeedsLayout()
        }
        messaging.setDestination(self, forRepresentationKinds: 1) { [weak catalog] destination, collection in // 0x100ce9304
            guard let view = destination as? MusicNPArtworkView else { return }
            guard let representation = (collection as? NSObject)?.value(forKey: "imageRepresentation") as? NSObject,
                  let image = representation.value(forKey: "image") as? UIImage else {
                view.setImage(nil)
                view.setNeedsLayout()
                return
            }
            if (representation.value(forKey: "imagePrepared") as? Bool) == true {
                view.setImage(image)
                view.setNeedsLayout()
                return
            }
            image.prepareForDisplay { [weak catalog] prepared in // 0x100ce94d8
                nonisolated(unsafe) weak var catalog = catalog
                nonisolated(unsafe) let view = view, image = image, prepared = prepared
                DispatchQueue.main.async { // 0x100ce97b8
                    guard catalog == view.artworkCatalog else { return }
                    if prepared == nil {
                        Self.artworkLogger.error("Failed to prepare image: \(image)")
                    }
                    view.setImage(prepared)
                    view.setNeedsLayout()
                }
            }
        }
    }

    // 0x100d43694
    static let artworkLogger = Logger(subsystem: "com.apple.amp.Music", category: "Artwork")

    // 0x100041ac4
    override func layoutSubviews() {
        super.layoutSubviews()
        let bounds = self.bounds
        var frame = CGRect(origin: bounds.origin, size: fittingImageSize(bounds.size))
        let axes: UIAxis
        switch contentMode {
        case .right:
            frame.origin.x = bounds.maxX - frame.width
            axes = .vertical
        case .bottom:
            frame.origin.y = bounds.maxY - frame.height
            axes = .horizontal
        case .top:
            axes = .horizontal
        case .left:
            axes = .vertical
        case .center:
            axes = [.horizontal, .vertical]
        default:
            axes = []
        }
        imageView.frame = frame.musicNPArtwork_centering(along: axes, in: self)
        placeholderKind?.view.frame = frame
        if bounds != _laidBounds {
            _laidBounds = self.bounds
            updateArtworkCatalog()
        }
        updateDecoration()
    }

    // 0x100041cb4
    func fittingImageSize(_ size: CGSize) -> CGSize {
        if size == .zero {
            guard let catalog = artworkCatalog else { return .zero }
            return originalSize(of: catalog) ?? .zero
        }
        let proposedRatio = size.width / size.height
        let imageSize: CGSize
        if let image = imageView.image, image.size.width > 0, image.size.height > 0 { // guess
            imageSize = image.size
        } else if let catalog = artworkCatalog, let original = originalSize(of: catalog) {
            imageSize = original
        } else {
            return size
        }
        if imageSize.width <= 0 || imageSize.height <= 0 || size.height <= 0 { return size } // guess
        let imageRatio = imageSize.width / imageSize.height
        if abs(proposedRatio - imageRatio) <= 0.1 {
            return size
        }
        if imageRatio > 1.0 {
            let height = size.width / imageRatio
            if size.height >= height {
                return CGSize(width: size.width, height: height)
            }
            return CGSize(width: size.height * imageRatio, height: size.height)
        }
        let width = size.height * imageRatio
        if size.width >= width {
            return CGSize(width: width, height: size.height)
        }
        return CGSize(width: size.width, height: size.width * imageRatio)
    }

    // 0x1000466e0
    override func sizeThatFits(_ size: CGSize) -> CGSize {
        if let fixed = typedConfiguration.size {
            return CGSize(width: fixed.width.value(in: size), height: fixed.height.value(in: size))
        }
        return fittingImageSize(size)
    }

    // 0x100ce9004
    override var intrinsicContentSize: CGSize {
        fittingImageSize(.zero)
    }
}

extension CGRect {
    @MainActor fileprivate func musicNPArtwork_centering(along axes: UIAxis, in view: UIView) -> CGRect {
        let bounds = view.bounds
        let scale = view.traitCollection.displayScale
        func rounded(_ value: CGFloat) -> CGFloat {
            scale > 0.0 ? (value * scale).rounded() / scale : value.rounded()
        }
        var origin = self.origin
        if axes.contains(.horizontal) { origin.x = rounded(bounds.midX - width * 0.5) }
        if axes.contains(.vertical) { origin.y = rounded(bounds.midY - height * 0.5) }
        return CGRect(origin: origin, size: size)
    }
}

@objc protocol MusicNPArtworkCatalogMessaging {
    var destinationScale: CGFloat { get set }
    var fittingSize: CGSize { get set }
    var renderHint: UInt { get set }
    var scaledFittingSize: CGSize { get }
    var token: AnyObject? { get }
    @objc(isArtworkVisuallyIdenticalToCatalog:) func isArtworkVisuallyIdentical(to catalog: NSObject) -> Bool
    @objc(setCacheIdentifier:forCacheReference:) func setCacheIdentifier(_ identifier: String?, forCacheReference reference: AnyObject?)
    @objc(setDestination:forRepresentationKinds:configurationBlock:) func setDestination(_ destination: AnyObject, forRepresentationKinds kinds: UInt, configurationBlock: @escaping @convention(block) (AnyObject?, AnyObject?) -> Void)
}

@MainActor
enum MusicNPArtworkCatalogs {
    typealias InitObject = @convention(c) (UnsafeMutableRawPointer, Selector, AnyObject) -> UnsafeMutableRawPointer?
    typealias InitObjectObject = @convention(c) (UnsafeMutableRawPointer, Selector, AnyObject, AnyObject) -> UnsafeMutableRawPointer?

    static func messaging(_ catalog: NSObject) -> any MusicNPArtworkCatalogMessaging {
        unsafeBitCast(catalog, to: (any MusicNPArtworkCatalogMessaging).self)
    }

    static func catalog(for url: URL) -> NSObject {
        let info = MusicNPPrivateListSection.allocInit("ICStoreArtworkInfo", "initWithArtworkURL:") { unsafeBitCast($0, to: InitObject.self)($2, $1, url as NSURL) } // guess
        let token = (NSClassFromString("MPStoreArtworkRequestToken")! as AnyObject).perform(NSSelectorFromString("tokenWithImageArtworkInfo:"), with: info)!.takeUnretainedValue()
        let dataSource = (NSClassFromString("MPStoreArtworkDataSource")! as AnyObject).perform(NSSelectorFromString("sharedStoreArtworkDataSource"))!.takeUnretainedValue()
        return MusicNPPrivateListSection.allocInit("MPArtworkCatalog", "initWithToken:dataSource:") { unsafeBitCast($0, to: InitObjectObject.self)($2, $1, token, dataSource) }!
    }
}

extension MusicNPArtwork.Content {
    @MainActor init(catalog url: URL, background: UIColor?) {
        self.init(catalog: MusicNPArtworkCatalogs.catalog(for: url), background: background) // guess
    }
}

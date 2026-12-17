import UIKit

struct MusicNPBorder: Equatable {
    var width: CGFloat
    var color: UIColor
}

extension UIView {
    // 0x100044c90
    var musicNP_border: MusicNPBorder? {
        get {
            guard layer.borderWidth > 0, let color = layer.borderColor else { return nil } // guess
            return MusicNPBorder(width: layer.borderWidth, color: UIColor(cgColor: color)) // guess
        }
        set {
            layer.borderWidth = newValue?.width ?? 0 // guess
            layer.borderColor = newValue?.color.cgColor // guess
        }
    }
}

extension UICornerConfiguration {
    // 0x1000667e8
    static var musicNP_none: UICornerConfiguration { .corners(radius: .fixed(0)) }
}

struct MusicNPArtwork {
    struct Content {
        var catalog: URL?
        var background: UIColor?
    }

    struct Decoration {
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
    var caching: AnyObject?
    var size: CGSize?
    var decoration = Decoration()
    var placeholder: Placeholder?
    var placeholderViewProvider: ((UIView?) -> UIView)?
    var automaticallyClearsArtwork = true

    // 0x100061eb4
    init() {}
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
    var placeholderKind: PlaceholderKind?
    var loadedCatalog: URL? // guess
    var loadTask: Task<Void, Never>? // guess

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

    // 0x100048064
    func configurationDidChange(_ old: MusicNPArtwork) {
        updatePlaceholderView() // guess
        updateArtworkCatalog() // guess
        updateDecoration() // guess
        setNeedsLayout() // guess
    }

    var artworkCatalog: URL? {
        typedConfiguration.content?.catalog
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
            if case .custom = placeholderKind {
            } else if shouldDisplayPlaceholder {
                setPlaceholderKind(.custom(provider(nil)))
            }
            let existing = placeholderKind?.view
            setPlaceholderKind(.custom(provider(existing)))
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
                    setPlaceholderKind(.standard(MusicNPArtworkPlaceholderView(configuration: placeholder)))
                }
            }
        } else {
            setPlaceholderKind(nil)
        }
        updatePlaceholderVisibility()
    }

    func setPlaceholderKind(_ kind: PlaceholderKind?) {
        let old = placeholderKind?.view
        placeholderKind = kind
        guard old !== kind?.view else { return }
        old?.removeFromSuperview() // guess
        if let view = kind?.view {
            insertSubview(view, aboveSubview: imageView) // guess
            view.frame = bounds // guess
        }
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
            musicNP_border = decoration.border
            cornerConfiguration = decoration.cornerConfiguration ?? .musicNP_none
            imageView.musicNP_border = nil
            imageView.cornerConfiguration = .musicNP_none
        } else {
            clipsToBounds = false
            backgroundColor = .clear
            musicNP_border = nil
            cornerConfiguration = .musicNP_none
            imageView.musicNP_border = decoration.border
            imageView.cornerConfiguration = decoration.cornerConfiguration ?? .musicNP_none
        }
        if case .standard(let view) = placeholderKind {
            view.musicNP_border = decoration.border
            view.cornerConfiguration = decoration.cornerConfiguration ?? .musicNP_none
        }
    }

    // 0x100049620
    func updateArtworkCatalog() {
        let catalog = artworkCatalog
        guard catalog != loadedCatalog || (catalog != nil && imageView.image == nil && loadTask == nil) else { return } // guess
        loadedCatalog = catalog // guess
        loadTask?.cancel() // guess
        loadTask = nil // guess
        if typedConfiguration.automaticallyClearsArtwork {
            setImage(nil)
        }
        guard let catalog else { return }
        loadTask = Task { @MainActor [weak self] in // guess
            let image = await ArtworkLoader.uiImage(from: catalog) // guess
            guard let self, !Task.isCancelled, self.loadedCatalog == catalog else { return } // guess
            self.loadTask = nil // guess
            self.setImage(image) // guess
        }
    }

    // 0x100041ac4
    override func layoutSubviews() {
        super.layoutSubviews()
        let bounds = self.bounds
        let size = fittingImageSize(bounds.size)
        var frame = CGRect(origin: bounds.origin, size: size)
        switch contentMode {
        case .center:
            frame.origin.x = bounds.minX + (bounds.width - size.width) / 2
            frame.origin.y = bounds.minY + (bounds.height - size.height) / 2
        case .top, .bottom:
            frame.origin.x = bounds.minX + (bounds.width - size.width) / 2
            if contentMode == .bottom { frame.origin.y = bounds.maxY - size.height }
        case .left, .right:
            frame.origin.y = bounds.minY + (bounds.height - size.height) / 2
            if contentMode == .right { frame.origin.x = bounds.maxX - size.width }
        default:
            frame.origin.x = bounds.minX + (bounds.width - size.width) / 2 // guess
            frame.origin.y = bounds.minY + (bounds.height - size.height) / 2 // guess
        }
        imageView.frame = frame
        placeholderKind?.view.frame = bounds
        if bounds != _laidBounds {
            _laidBounds = bounds
            updateArtworkCatalog()
        }
        updateDecoration()
    }

    // 0x100041cb4
    func fittingImageSize(_ size: CGSize) -> CGSize {
        let imageSize: CGSize
        if let image = imageView.image {
            imageSize = image.size
        } else {
            return size == .zero ? .zero : size // guess
        }
        if size == .zero {
            return imageSize
        }
        guard imageSize.width > 0, imageSize.height > 0, size.height > 0 else { return size }
        let proposedRatio = size.width / size.height
        let imageRatio = imageSize.width / imageSize.height
        if abs(proposedRatio - imageRatio) <= 0.1 { // guess
            return size
        }
        if imageRatio > proposedRatio {
            return CGSize(width: size.width, height: size.width / imageRatio)
        }
        return CGSize(width: size.height * imageRatio, height: size.height)
    }

    // 0x1000466e0
    override func sizeThatFits(_ size: CGSize) -> CGSize {
        if let fixed = typedConfiguration.size {
            return fixed // guess
        }
        return fittingImageSize(size)
    }

    // 0x100ce9004
    override var intrinsicContentSize: CGSize {
        fittingImageSize(.zero)
    }
}

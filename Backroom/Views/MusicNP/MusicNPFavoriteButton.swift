import UIKit
import os

final class MusicNPFavoritingUpdate {
    let id: UUID
    let isFavorited: Bool

    init(id: UUID, isFavorited: Bool) {
        self.id = id
        self.isFavorited = isFavorited
    }
}

extension MusicNPMusicNowPlayingControlsViewController {
    // 0x100739d0c
    static let favoriteLogger = Logger(subsystem: "com.apple.amp.Music", category: "Favoriting")

    var isPlayingItemFavorited: Bool? {
        guard let track = nowPlaying?.currentTrack else { return nil }
        return LibraryState.shared.isFavorite(track.id)
    }

    // 0x1001af884
    func makeFavoriteButton() -> UIButton {
        let action = UIAction(title: "") { [weak self] _ in
            Task { @MainActor in
                self?.toggleFavorite()
            }
        }
        let button = MusicNPHitMyRectButton(configuration: .plain(), primaryAction: action)
        button.configurationUpdateHandler = { [weak self] button in
            self?.updateFavoriteButtonConfiguration(button)
        }
        button.hitRectAdjustment = .minimumSize(CGSize(width: specs[20], height: 68))
        button.isExclusiveTouch = true
        button.setContentCompressionResistancePriority(UILayoutPriority(1000), for: .horizontal)
        musicNPSetLayoutDebuggingIdentifier(button, "favoriteButton")
        button.minimumContentSizeCategory = .large
        button.maximumContentSizeCategory = .extraLarge
        button.accessibilityIdentifier = "Music.NowPlaying.FavoriteButton"
        return button
    }

    // 0x1001b0020
    func updateFavoriteButtonConfiguration(_ button: UIButton) {
        var configuration = button.configuration ?? .plain()
        let favorited = (favoritingUpdate as? MusicNPFavoritingUpdate)?.isFavorited ?? isPlayingItemFavorited ?? false
        let glow = MusicNPNowPlayingShuffleButton.source?.isGlowTraitOn(button.traitCollection) ?? false
        button.tintColor = glow ? .white : nil
        if !UIAccessibility.buttonShapesEnabled {
            configuration.cornerStyle = .fixed
            configuration.background.cornerRadius = 0
        } else {
            configuration.cornerStyle = .capsule
        }
        if let imageView = button.imageView {
            let shadowColor: UIColor
            if !glow, let tint = button.tintColor {
                shadowColor = tint.resolvedColor(with: button.traitCollection)
            } else {
                shadowColor = .white
            }
            imageView.layer.shadowColor = shadowColor.cgColor
            imageView.layer.shadowOpacity = favorited ? 0.2 : 0
            imageView.layer.shadowRadius = 5
            imageView.layer.shadowOffset = .zero
        }
        configuration.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(
            font: UIFont.preferredFont(forTextStyle: .title3, weight: .semibold),
            scale: .medium
        )
        configuration.image = UIImage(systemName: favorited ? "star.fill" : "star")
        button.configuration = configuration
        if favorited {
            button.accessibilityTraits.insert(.selected)
        } else {
            button.accessibilityTraits.remove(.selected)
        }
    }

    // 0x1001b0a4c
    func toggleFavorite() {
        guard let track = nowPlaying?.currentTrack else {
            Self.favoriteLogger.error("Failed to toggleFavorite: no nowPlaying response")
            return
        }
        if let update = favoritingUpdate as? MusicNPFavoritingUpdate {
            Self.favoriteLogger.error("Failed to toggleFavorite: Ongoing update in progress: \(update.id.uuidString, privacy: .public)")
            return
        }
        let wasFavorited = isPlayingItemFavorited ?? false
        favoritingUpdate = MusicNPFavoritingUpdate(id: UUID(), isFavorited: !wasFavorited)
        (favoriteSystemButton as? UIButton)?.setNeedsUpdateConfiguration()
        if !wasFavorited {
            (favoriteSystemButton as? UIButton)?.imageView?.addSymbolEffect(.bounce.up, options: .default)
        }
        LibraryState.shared.apply(.favorite(track, !wasFavorited)) // guess
        if !wasFavorited {
            Haptics.success()
        }
        favoritingUpdate = nil
        (favoriteSystemButton as? UIButton)?.setNeedsUpdateConfiguration()
    }
}

import Combine
import Foundation
import MusicKit

/// Single source of truth for "can this app touch Apple Music yet?".
/// Requires the MusicKit capability enabled for the bundle id in the Apple
/// Developer portal (see REQUIREMENTS.md §1.1); until then every catalog call
/// fails gracefully and the app keeps working for local files + Last.fm.
@MainActor
final class MusicSession: ObservableObject {
    enum AuthorizationState: Equatable {
        case notDetermined
        case denied
        case restricted
        case authorized
    }

    @Published private(set) var state: AuthorizationState = .notDetermined
    /// True when the user has an active Apple Music subscription that allows
    /// catalog playback (`MusicSubscription.canPlayCatalogContent`).
    @Published private(set) var canPlayCatalogContent = false

    private var hasRefreshedOnce = false

    func requestAccessIfNeeded() async {
        guard !hasRefreshedOnce else { return }
        await refresh()
        hasRefreshedOnce = true
    }

    func refresh() async {
        switch await MusicAuthorization.request() {
        case .authorized:
            state = .authorized
            await refreshSubscription()
        case .denied:
            state = .denied
        case .restricted:
            state = .restricted
        default:
            state = .notDetermined
        }
    }

    private func refreshSubscription() async {
        do {
            let subscription = try await MusicSubscription.current
            canPlayCatalogContent = subscription.canPlayCatalogContent
        } catch {
            canPlayCatalogContent = false
        }
    }
}

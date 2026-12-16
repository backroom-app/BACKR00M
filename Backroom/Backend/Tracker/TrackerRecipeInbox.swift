import Combine
import Foundation

@MainActor
final class TrackerRecipeInbox: ObservableObject {
    static let shared = TrackerRecipeInbox()

    struct Arrived: Identifiable {
        let id = UUID()
        let json: String
    }

    @Published var arrived: Arrived?

    func open(_ url: URL) -> Bool {
        guard let json = TrackerRecipe.handedOff(url) else { return false }
        AppRouter.shared.isPopupOpen = false
        arrived = Arrived(json: json)
        return true
    }
}

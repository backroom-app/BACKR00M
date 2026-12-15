import CoreLocation
import Foundation

@MainActor
final class PlaceLookupStore {
    static let shared = PlaceLookupStore()
    private let saved = SavedFile<[String: String]>("Place Names.json", format: .json)
    private lazy var names: [String: String] = saved.value ?? [:]

    func name(latitude: Double, longitude: Double) async -> String? {
        guard ModSettings.shared.placeLookup else { return nil }
        let key = PlaceLookup.key(latitude: latitude, longitude: longitude)
        if let kept = names[key] { return kept }
        let geocoded = await Self.geocode(latitude, longitude)
        NetworkActivity.shared.record(host: "Apple", purpose: "Place names for your sessions")
        guard let found = geocoded, ModSettings.shared.placeLookup else { return nil }
        names[key] = found
        saved.save(names)
        return found
    }

    private nonisolated static func geocode(_ latitude: Double, _ longitude: Double) async -> String? {
        let placemarks = try? await CLGeocoder().reverseGeocodeLocation(CLLocation(latitude: latitude, longitude: longitude))
        guard let town = placemarks?.first?.locality, !town.isEmpty else { return nil }
        return town
    }
}

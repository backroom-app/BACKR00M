import CoreLocation
import UIKit

@MainActor
final class SessionPlaceFinder: NSObject, CLLocationManagerDelegate {
    static let shared = SessionPlaceFinder()
    private let manager = CLLocationManager()
    private var steps = SessionPlaceSteps()

    override private init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    private static func access(_ status: CLAuthorizationStatus) -> SessionPlaceSteps.Access {
        switch status {
        case .authorizedWhenInUse, .authorizedAlways: .allowed
        case .denied, .restricted: .refused
        default: .unknown
        }
    }

    func switched(_ on: Bool) {
        perform(steps.switched(on: on, access: Self.access(manager.authorizationStatus)))
    }

    func find(end: Bool, for id: UUID) {
        perform(steps.find(end: end, for: id, at: Date(), access: Self.access(manager.authorizationStatus),
                           on: ModSettings.shared.sessionPlaces, open: UIApplication.shared.applicationState == .active))
    }

    private func perform(_ wanted: [SessionPlaceSteps.Step]) {
        for step in wanted {
            switch step {
            case .ask:
                manager.requestWhenInUseAuthorization()
            case .locate:
                manager.requestLocation()
            case .stop:
                manager.stopUpdatingLocation()
            case .refuseLoudly:
                guard ModSettings.shared.sessionPlaces else { continue }
                ModSettings.shared.sessionPlaces = false
                Toast.show("Allow Location for Backroom in the Settings app to name sessions by place.")
            case .turnOffQuietly:
                ModSettings.shared.sessionPlaces = false
            }
        }
    }

    private func located(latitude: Double, longitude: Double, at date: Date) {
        let asked = steps.located(at: date, on: ModSettings.shared.sessionPlaces)
        guard !asked.isEmpty else { return }
        Task {
            let bundled = await Work.background(.utility) { PlaceNames.nearest(latitude: latitude, longitude: longitude) }
            let geocoded = await PlaceLookupStore.shared.name(latitude: latitude, longitude: longitude)
            let name = PlaceLookup.name(geocoded: geocoded, bundled: bundled, allowed: ModSettings.shared.placeLookup)
            guard let name, ModSettings.shared.sessionPlaces else { return }
            for each in asked {
                SessionRecorder.shared.place(SessionPlace(name: name, at: date), end: each.end, for: each.id)
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let fix = locations.last else { return }
        let latitude = fix.coordinate.latitude
        let longitude = fix.coordinate.longitude
        let date = fix.timestamp
        Work.onMain { self.located(latitude: latitude, longitude: longitude, at: date) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        let raw = error as NSError
        let domain = raw.domain
        let code = raw.code
        Work.onMain {
            self.perform(self.steps.failed(domain: domain, code: code, on: ModSettings.shared.sessionPlaces, open: UIApplication.shared.applicationState == .active))
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Work.onMain {
            self.perform(self.steps.answered(Self.access(status), on: ModSettings.shared.sessionPlaces,
                                             open: UIApplication.shared.applicationState == .active))
        }
    }
}

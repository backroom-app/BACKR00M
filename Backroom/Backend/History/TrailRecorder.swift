import CoreLocation
import UIKit

@MainActor
final class TrailRecorder: NSObject, CLLocationManagerDelegate {
    static let shared = TrailRecorder(store: .shared)

    private let store: TrailStore
    private let manager = CLLocationManager()
    private var filter: TrailFilter?
    private var running = false
    private var playing = false
    private var activity: CLBackgroundActivitySession?

    nonisolated static let speedSlack = 5.0

    private static let keepsRunningLocked = (Bundle.main.object(forInfoDictionaryKey: "UIBackgroundModes") as? [String])?
        .contains("location") ?? false

    init(store: TrailStore) {
        self.store = store
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        manager.distanceFilter = TrailFilter.spacing
        manager.pausesLocationUpdatesAutomatically = true
        Task { [weak self] in
            let newest = await store.newest()
            guard let self, filter == nil else { return }
            filter = TrailFilter(last: newest)
        }
    }

    private var allowed: Bool {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways: true
        default: false
        }
    }

    func heard(playing: Bool) {
        self.playing = playing
        update()
        guard running, var filter, let still = filter.stay(at: Date()) else { return }
        self.filter = filter
        store.add([still])
    }

    func askIfNeeded() {
        guard ModSettings.shared.mapTrail, manager.authorizationStatus == .notDetermined else { return }
        manager.requestWhenInUseAuthorization()
    }

    func settingChanged() {
        update()
    }

    private func update() {
        let wanted = playing && ModSettings.shared.mapTrail && allowed
        guard wanted != running else { return }
        running = wanted
        if wanted {
            if Self.keepsRunningLocked {
                manager.allowsBackgroundLocationUpdates = true
                manager.showsBackgroundLocationIndicator = true
            }
            if activity == nil, UIApplication.shared.applicationState == .active {
                activity = CLBackgroundActivitySession()
            }
            manager.startUpdatingLocation()
        } else {
            manager.stopUpdatingLocation()
            if !ModSettings.shared.mapTrail || !allowed {
                activity?.invalidate()
                activity = nil
            }
        }
    }

    private func located(_ fixes: [TrailFix]) {
        guard running else { return }
        var filter = filter ?? TrailFilter()
        let kept = fixes.flatMap { filter.take($0) }
        self.filter = filter
        store.add(kept)
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let fixes = locations.map { location in
            TrailFix(latitude: location.coordinate.latitude, longitude: location.coordinate.longitude,
                     accuracy: location.horizontalAccuracy,
                     simulated: location.sourceInformation?.isSimulatedBySoftware ?? false,
                     at: location.timestamp,
                     speed: location.speedAccuracy >= 0 && location.speedAccuracy < TrailRecorder.speedSlack ? location.speed : -1)
        }
        Work.onMain { self.located(fixes) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {}

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Work.onMain { self.update() }
    }
}

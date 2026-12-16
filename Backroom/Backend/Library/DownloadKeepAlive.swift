import BackgroundTasks
import Foundation
import UIKit

@MainActor
final class DownloadKeepAlive {
    private let title: String
    private let total: Int
    private var done = 0
    private var finished = false
    private var task: BGContinuedProcessingTask?
    private var time = UIBackgroundTaskIdentifier.invalid

    init(label: String, total: Int, userStarted: Bool) {
        self.title = DownloadHandoff.title(label: label)
        self.total = total
        time = UIApplication.shared.beginBackgroundTask(withName: title) { [weak self] in
            MainActor.assumeIsolated { self?.endTime() }
        }
        if DownloadHandoff.keep(songs: total, userStarted: userStarted) == .continuedTask {
            askToContinue()
        }
    }

    func songFinished() {
        done += 1
        task?.progress.completedUnitCount = Int64(done)
        task?.updateTitle(title, subtitle: DownloadHandoff.subtitle(done: done, of: total))
    }

    func end(success: Bool) {
        finished = true
        task?.setTaskCompleted(success: success)
        task = nil
        endTime()
    }

    private func askToContinue() {
        let id = DownloadHandoff.identifier(bundle: Bundle.main.bundleIdentifier ?? "backroom", run: UUID())
        let registered = BGTaskScheduler.shared.register(forTaskWithIdentifier: id, using: .main) { [weak self] given in
            MainActor.assumeIsolated {
                guard let given = given as? BGContinuedProcessingTask else {
                    given.setTaskCompleted(success: false)
                    return
                }
                guard let self, !self.finished else {
                    given.setTaskCompleted(success: true)
                    return
                }
                self.attach(given)
            }
        }
        guard registered else { return }
        let request = BGContinuedProcessingTaskRequest(identifier: id, title: title,
                                                       subtitle: DownloadHandoff.subtitle(done: done, of: total))
        request.strategy = .fail
        try? BGTaskScheduler.shared.submit(request)
    }

    private func attach(_ given: BGContinuedProcessingTask) {
        task = given
        given.progress.totalUnitCount = Int64(total)
        given.progress.completedUnitCount = Int64(done)
        given.expirationHandler = { [weak self] in
            Task { @MainActor in self?.expired() }
        }
    }

    private func expired() {
        task?.setTaskCompleted(success: false)
        task = nil
    }

    private func endTime() {
        guard time != .invalid else { return }
        UIApplication.shared.endBackgroundTask(time)
        time = .invalid
    }
}

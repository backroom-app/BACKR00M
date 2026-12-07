import Foundation

enum ArtworkDownload {
    static func data(for request: URLRequest, limit: Int) async -> Data? {
        await outcome(for: request, limit: limit).data
    }

    static func outcome(for request: URLRequest, limit: Int) async -> ArtworkLimits.Outcome {
        guard ArtworkLimits.isWebAddress(request.url), !Task.isCancelled else { return .refused }
        let reader = Reader(limit: limit)
        let task = URLSession.shared.dataTask(with: request)
        task.delegate = reader
        return await withTaskCancellationHandler {
            await withCheckedContinuation { continuation in
                reader.wait(continuation)
                task.resume()
            }
        } onCancel: {
            task.cancel()
        }
    }

    private final class Reader: NSObject, URLSessionDataDelegate, Sendable {
        private struct State {
            var intake: ArtworkLimits.Intake
            var waiting: CheckedContinuation<ArtworkLimits.Outcome, Never>?
            var outcome: ArtworkLimits.Outcome?
        }

        private let state: Locked<State>

        init(limit: Int) {
            state = Locked(State(intake: ArtworkLimits.Intake(limit: limit)))
        }

        func wait(_ continuation: CheckedContinuation<ArtworkLimits.Outcome, Never>) {
            let ready = state.withLock { state -> ArtworkLimits.Outcome? in
                if state.outcome == nil { state.waiting = continuation }
                return state.outcome
            }
            if let ready { continuation.resume(returning: ready) }
        }

        func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse,
                        completionHandler: @escaping @Sendable (URLSession.ResponseDisposition) -> Void) {
            let accepted = state.withLock { state in
                state.intake.start(status: (response as? HTTPURLResponse)?.statusCode, expected: response.expectedContentLength)
            }
            completionHandler(accepted ? .allow : .cancel)
        }

        func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
            let kept = state.withLock { state in state.intake.add(data) }
            if !kept { dataTask.cancel() }
        }

        func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
            let (waiting, outcome) = state.withLock { state -> (CheckedContinuation<ArtworkLimits.Outcome, Never>?, ArtworkLimits.Outcome?) in
                guard state.outcome == nil else { return (nil, nil) }
                let outcome = state.intake.finish(failed: error != nil, cancelled: error?.isCancellation == true, timedOut: (error as? URLError)?.code == .timedOut)
                state.outcome = outcome
                defer { state.waiting = nil }
                return (state.waiting, outcome)
            }
            if let waiting, let outcome { waiting.resume(returning: outcome) }
        }
    }
}

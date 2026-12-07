import Foundation

enum ArtworkDownload {
    static func data(for request: URLRequest, limit: Int) async -> Data? {
        guard ArtworkLimits.isWebAddress(request.url), !Task.isCancelled else { return nil }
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
            var waiting: CheckedContinuation<Data?, Never>?
            var finished = false
            var result: Data?
        }

        private let state: Locked<State>

        init(limit: Int) {
            state = Locked(State(intake: ArtworkLimits.Intake(limit: limit)))
        }

        func wait(_ continuation: CheckedContinuation<Data?, Never>) {
            let ready: Data?? = state.withLock { state in
                guard state.finished else {
                    state.waiting = continuation
                    return nil
                }
                defer { state.result = nil }
                return .some(state.result)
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
            let (waiting, result) = state.withLock { state -> (CheckedContinuation<Data?, Never>?, Data?) in
                guard !state.finished else { return (nil, nil) }
                state.finished = true
                let result = state.intake.finish(failed: error != nil)
                guard let waiting = state.waiting else {
                    state.result = result
                    return (nil, nil)
                }
                state.waiting = nil
                return (waiting, result)
            }
            waiting?.resume(returning: result)
        }
    }
}

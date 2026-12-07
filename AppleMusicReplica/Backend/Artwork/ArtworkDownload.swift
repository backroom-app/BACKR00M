import Foundation

enum ArtworkDownload {
    struct Answer: Sendable {
        let outcome: ArtworkLimits.Outcome
        let status: Int?
        let contentRange: String?
    }

    static func data(for request: URLRequest, limit: Int) async -> Data? {
        await outcome(for: request, limit: limit).data
    }

    static func outcome(for request: URLRequest, limit: Int) async -> ArtworkLimits.Outcome {
        await answer(for: request, limit: limit).outcome
    }

    static func answer(for request: URLRequest, limit: Int) async -> Answer {
        guard ArtworkLimits.isWebAddress(request.url), !Task.isCancelled else {
            return Answer(outcome: .refused, status: nil, contentRange: nil)
        }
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
            var status: Int?
            var contentRange: String?
            var waiting: CheckedContinuation<Answer, Never>?
            var answer: Answer?
        }

        private let state: Locked<State>

        init(limit: Int) {
            state = Locked(State(intake: ArtworkLimits.Intake(limit: limit)))
        }

        func wait(_ continuation: CheckedContinuation<Answer, Never>) {
            let ready = state.withLock { state -> Answer? in
                if state.answer == nil { state.waiting = continuation }
                return state.answer
            }
            if let ready { continuation.resume(returning: ready) }
        }

        func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse,
                        completionHandler: @escaping @Sendable (URLSession.ResponseDisposition) -> Void) {
            let accepted = state.withLock { state in
                state.status = (response as? HTTPURLResponse)?.statusCode
                state.contentRange = (response as? HTTPURLResponse)?.value(forHTTPHeaderField: "Content-Range")
                return state.intake.start(status: (response as? HTTPURLResponse)?.statusCode, expected: response.expectedContentLength)
            }
            completionHandler(accepted ? .allow : .cancel)
        }

        func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
            let kept = state.withLock { state in state.intake.add(data) }
            if !kept { dataTask.cancel() }
        }

        func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
            let (waiting, answer) = state.withLock { state -> (CheckedContinuation<Answer, Never>?, Answer?) in
                guard state.answer == nil else { return (nil, nil) }
                let outcome = state.intake.finish(failed: error != nil, cancelled: error?.isCancellation == true, timedOut: (error as? URLError)?.code == .timedOut)
                let answer = Answer(outcome: outcome, status: state.status, contentRange: state.contentRange)
                state.answer = answer
                defer { state.waiting = nil }
                return (state.waiting, answer)
            }
            if let waiting, let answer { waiting.resume(returning: answer) }
        }
    }
}

import Foundation

enum BoundedFetch {
    struct Answer: Sendable {
        let outcome: BoundedIntake.Outcome
        let status: Int?
        let contentRange: String?
    }

    static func data(for request: URLRequest, limit: Int) async -> Data? {
        await answer(for: request, limit: limit, onlyTooBigRefused: false).outcome.data
    }

    static func answer(for request: URLRequest, limit: Int, onlyTooBigRefused: Bool, within: TimeInterval? = nil) async -> Answer {
        var intake = BoundedIntake(limit: limit, onlyTooBigRefused: onlyTooBigRefused, within: within, from: Reader.now)
        guard BoundedIntake.isWebAddress(request.url) else {
            return Answer(outcome: .refused, status: nil, contentRange: nil)
        }
        guard !Task.isCancelled else {
            return Answer(outcome: intake.finish(failed: true, cancelled: true), status: nil, contentRange: nil)
        }
        let reader = Reader(intake)
        NetworkActivity.note(request.url, "Covers, pictures and song pieces")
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
        static var now: TimeInterval { ProcessInfo.processInfo.systemUptime }

        private struct State {
            var intake: BoundedIntake
            var status: Int?
            var contentRange: String?
            var waiting: CheckedContinuation<Answer, Never>?
            var answer: Answer?
        }

        private let state: Locked<State>

        init(_ intake: BoundedIntake) {
            state = Locked(State(intake: intake))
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
                return state.intake.start(status: (response as? HTTPURLResponse)?.statusCode, expected: response.expectedContentLength, at: Self.now)
            }
            completionHandler(accepted ? .allow : .cancel)
        }

        func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
            let kept = state.withLock { state in state.intake.add(data, at: Self.now) }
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

import SwiftUI
import WebKit

struct ExportifyImportSheet: View {
    let site: WebImportSite
    let onLists: ([ImportedList]) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var batches: [[ImportedList]] = []
    @State private var handle = WebViewHandle()
    @State private var reading: String?
    @State private var lastToken: String?
    @State private var checkingToken = false
    @State private var nextToken: String?
    @State private var opened = false
    @State private var problem: Notice?
    @State private var found: [ImportedList]?
    @State private var attempt = SpotifySignIn.attempt()
    @State private var signedIn = false

    private func finish(_ lists: [ImportedList]?, why: Notice? = nil) {
        checkingToken = false
        guard let lists else {
            reading = nil
            let notice = why ?? site.readFailed
            problem = notice
            Toast.show(notice)
            return
        }
        showFound(lists)
    }

    private func showFound(_ lists: [ImportedList]) {
        reading = nil
        problem = nil
        found = lists.filter { !$0.songs.isEmpty }
    }

    private func report(_ stop: WebSignIn.Stop) {
        guard found == nil, !signedIn else { return }
        let notice = WebSignIn.notice(stop, site: site)
        problem = notice
        Toast.show(notice)
    }

    private func answered(_ url: URL?) -> Bool {
        guard site == .spotify, let answer = SpotifySignIn.callback(url, attempt: attempt) else { return false }
        guard !signedIn else { return true }
        signedIn = true
        guard case .code(let code) = answer else {
            finish(nil, why: SpotifySignIn.notice(answer))
            return true
        }
        reading = "Signed in. Reading your library…"
        let attempt = attempt
        Task {
            guard let token = await SpotifySession.token(code: code, attempt: attempt) else {
                finish(nil, why: SpotifySignIn.notice(.failed))
                return
            }
            switch await SpotifySession.read(token: token, progress: { reading = $0 }) {
            case .anonymous: finish(nil, why: SpotifySignIn.notice(.failed))
            case .failed(let why): finish(nil, why: why)
            case .lists(let lists): finish(lists)
            }
        }
        return true
    }

    private func signInAgain() {
        attempt = SpotifySignIn.attempt()
        problem = nil
        reading = nil
        signedIn = false
    }

    private func readTidal(_ token: String) {
        guard site == .tidal, reading == nil, token != lastToken else { return }
        guard !checkingToken else {
            nextToken = token
            return
        }
        lastToken = token
        checkingToken = true
        Task {
            switch await TidalSession.read(token: token, progress: { reading = $0 }) {
            case .anonymous: checkNext()
            case .failed: finish(nil)
            case .lists(let lists): finish(lists)
            }
        }
    }

    private func checkNext() {
        reading = nil
        checkingToken = false
        guard let token = nextToken else { return }
        nextToken = nil
        readTidal(token)
    }

    private func readSoundCloud(_ auth: String, _ client: String) {
        guard site == .soundcloud, reading == nil else { return }
        Task {
            let outcome = await SoundCloudSession.read(authorization: auth, clientID: client) { reading = $0 }
            switch outcome {
            case .anonymous: reading = nil
            case .failed: finish(nil)
            case .lists(let lists): finish(lists)
            }
        }
    }

    private func readSession(_ view: WKWebView) {
        guard site == .youtubeMusic || site == .deezer, reading == nil else { return }
        Task {
            guard await WebSessionImport.loggedIn(site: site, in: view) else { return }
            reading = "Signed in. Reading your library…"
            let lists = await WebSessionImport.read(site: site, in: view) { reading = $0 }
            finish(lists)
        }
    }

    private var merged: [ImportedList] { ImportBatch.merge(batches) }

    private var ready: [ImportedList] { found ?? merged }

    var body: some View {
        NavigationStack {
            SheetBottomStack {
                if site.readsSession && !opened {
                    Text(site.before)
                        .font(.body)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Design.Space.l)
                        .padding(.vertical, Design.Space.m)
                } else if let found {
                    List {
                        Section {
                            ForEach(Array(found.enumerated()), id: \.offset) { _, list in
                                HStack {
                                    Text(list.name).foregroundStyle(.white)
                                    Spacer()
                                    Text(list.songs.count == 1 ? "1 song" : "\(list.songs.count) songs").foregroundStyle(.secondary)
                                }
                            }
                        } header: {
                            Text(found.count == 1 ? "1 playlist found" : "\(found.count) playlists found")
                        }
                    }
                    .listBoxGap()
                } else if site == .spotify && signedIn {
                    Text(problem?.text ?? reading ?? "Signed in.")
                        .font(.body)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Design.Space.l)
                        .padding(.vertical, Design.Space.m)
                } else {
                VStack(spacing: 0) {
                    if let problem {
                        Text(problem.text).font(.footnote).foregroundStyle(.white).multilineTextAlignment(.center)
                            .padding(.horizontal, Design.Space.l).padding(.bottom, Design.Space.s)
                    } else if let reading {
                        Text(reading).font(.footnote).foregroundStyle(.white).padding(.bottom, Design.Space.s)
                    }
                    Text([site.note, site.tip].compactMap { $0 }.joined(separator: " "))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Design.Space.l)
                        .padding(.bottom, Design.Space.s)
                    ExportifyWebView(address: site == .spotify ? attempt.address : site.address, site: site, handle: handle,
                                     onLoaded: { view in readSession(view) }, onAnswer: { answered($0) },
                                     onStop: { report($0) }) { data, name in
                        Task {
                            let lists = await Work.background(.userInitiated) { ImportCapture.lists(data, fileName: name) }
                            guard !lists.isEmpty else {
                                Toast.show("Couldn't find any songs in that file.")
                                return
                            }
                            if site == .exportify {
                                dismiss()
                                onLists(lists)
                            } else {
                                batches.append(lists)
                            }
                        }
                    }
                }
                }
            } footer: {
                if site.readsSession && !opened {
                    Button("Continue to \(site.title)") { opened = true }
                        .buttonStyle(.glassPill)
                } else if found != nil || !batches.isEmpty {
                    let count = ImportBatch.songCount(ready)
                    Button(count == 1 ? "Import 1 song" : "Import \(count) songs") {
                        let lists = ready
                        dismiss()
                        onLists(lists)
                    }
                    .buttonStyle(.glassPill)
                    .disabled(count == 0)
                } else if site == .spotify && signedIn && problem != nil {
                    Button("Sign In Again") { signInAgain() }
                        .buttonStyle(.glassPill)
                }
            }
            .navigationTitle(site.title)
            .navigationBarTitleDisplayMode(.inline)
            .hidesToolbarBackground()
        }
        .tint(nil)
        .onAppear {
            handle.onToken = { readTidal($0) }
            handle.onSoundCloud = { readSoundCloud($0, $1) }
        }
        .fittedSheetHeights(content: .greatestFiniteMagnitude)
        .preferredColorScheme(.dark)
    }
}

struct ExportifyWebView: UIViewRepresentable {
    let address: URL
    let site: WebImportSite
    let handle: WebViewHandle
    let onLoaded: (WKWebView) -> Void
    let onAnswer: (URL?) -> Bool
    let onStop: (WebSignIn.Stop) -> Void
    let onFile: (Data, String) -> Void

    func makeCoordinator() -> Catcher { Catcher(onFile: onFile, onLoaded: onLoaded, onAnswer: onAnswer, onStop: onStop) }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        WebSessionImport.configure(configuration, site: site, handle: handle)
        let view = WKWebView(frame: .zero, configuration: configuration)
        view.navigationDelegate = context.coordinator
        view.uiDelegate = context.coordinator
        handle.view = view
        view.isOpaque = false
        view.load(URLRequest(url: address))
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {}

    final class Catcher: NSObject, WKNavigationDelegate, WKUIDelegate, WKDownloadDelegate {
        let onFile: (Data, String) -> Void
        let onLoaded: (WKWebView) -> Void
        let onAnswer: (URL?) -> Bool
        let onStop: (WebSignIn.Stop) -> Void
        private var folders: [ObjectIdentifier: URL] = [:]
        private var names: [ObjectIdentifier: String] = [:]

        init(onFile: @escaping (Data, String) -> Void, onLoaded: @escaping (WKWebView) -> Void,
             onAnswer: @escaping (URL?) -> Bool, onStop: @escaping (WebSignIn.Stop) -> Void) {
            self.onFile = onFile
            self.onLoaded = onLoaded
            self.onAnswer = onAnswer
            self.onStop = onStop
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { onLoaded(webView) }

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction) async -> WKNavigationActionPolicy {
            if onAnswer(navigationAction.request.url) { return .cancel }
            if let stop = WebSignIn.stop(at: navigationAction.request.url) {
                onStop(stop)
                return .cancel
            }
            return navigationAction.shouldPerformDownload ? .download : .allow
        }

        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                     for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if onAnswer(navigationAction.request.url) { return nil }
            if let stop = WebSignIn.stop(at: navigationAction.request.url) {
                onStop(stop)
            } else {
                webView.load(navigationAction.request)
            }
            return nil
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            failed(error)
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            failed(error)
        }

        private func failed(_ error: Error) {
            let failure = error as NSError
            guard !error.isCancellation, WebSignIn.failedToLoad(domain: failure.domain, code: failure.code) else { return }
            onStop(.didNotLoad)
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationResponse: WKNavigationResponse) async -> WKNavigationResponsePolicy {
            let response = navigationResponse.response
            if onAnswer(response.url) { return .cancel }
            let carried = ["blob", "data"].contains(response.url?.scheme ?? "")
            let wanted = ImportCapture.accepts(mimeType: response.mimeType, fileName: response.suggestedFilename)
            return wanted && (carried || !navigationResponse.canShowMIMEType) ? .download : .allow
        }

        func webView(_ webView: WKWebView, navigationAction: WKNavigationAction, didBecome download: WKDownload) { download.delegate = self }
        func webView(_ webView: WKWebView, navigationResponse: WKNavigationResponse, didBecome download: WKDownload) { download.delegate = self }

        func download(_ download: WKDownload, decideDestinationUsing response: URLResponse, suggestedFilename: String) async -> URL? {
            guard ImportCapture.accepts(mimeType: response.mimeType, fileName: suggestedFilename) else { return nil }
            let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
            guard (try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)) != nil else { return nil }
            let name = (suggestedFilename as NSString).lastPathComponent
            folders[ObjectIdentifier(download)] = folder
            names[ObjectIdentifier(download)] = name
            return folder.appendingPathComponent(name)
        }

        func downloadDidFinish(_ download: WKDownload) {
            let key = ObjectIdentifier(download)
            guard let folder = folders.removeValue(forKey: key), let name = names.removeValue(forKey: key) else { return }
            let file = folder.appendingPathComponent(name)
            let size = (try? file.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
            if size <= ImportCapture.largestFile, let data = try? Data(contentsOf: file) { onFile(data, name) }
            try? FileManager.default.removeItem(at: folder)
        }

        func download(_ download: WKDownload, didFailWithError error: Error, resumeData: Data?) {
            let key = ObjectIdentifier(download)
            names.removeValue(forKey: key)
            if let folder = folders.removeValue(forKey: key) { try? FileManager.default.removeItem(at: folder) }
            if let notice = Notice.error(error) { Toast.show(notice) }
        }
    }
}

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

    private func finish(_ lists: [ImportedList]?, why: Notice? = nil) {
        checkingToken = false
        guard let lists else {
            reading = nil
            Toast.show(why ?? site.readFailed)
            return
        }
        dismiss()
        onLists(lists)
    }

    private func readSpotify(_ token: String) {
        guard site == .spotify || site == .tidal, reading == nil, token != lastToken else { return }
        guard !checkingToken else {
            nextToken = token
            return
        }
        lastToken = token
        checkingToken = true
        Task {
            if site == .tidal {
                switch await TidalSession.read(token: token, progress: { reading = $0 }) {
                case .anonymous: checkNext()
                case .failed: finish(nil)
                case .lists(let lists): finish(lists)
                }
                return
            }
            switch await SpotifySession.read(token: token, progress: { reading = $0 }) {
            case .anonymous: checkNext()
            case .failed(let why): finish(nil, why: why)
            case .lists(let lists): finish(lists)
            }
        }
    }

    private func checkNext() {
        reading = nil
        checkingToken = false
        guard let token = nextToken else { return }
        nextToken = nil
        readSpotify(token)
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

    var body: some View {
        NavigationStack {
            SheetBottomStack {
                VStack(spacing: 0) {
                    if let reading {
                        Text(reading).font(.footnote).foregroundStyle(.white).padding(.bottom, Design.Space.s)
                    }
                    Text([site.note, site.tip].compactMap { $0 }.joined(separator: " "))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Design.Space.l)
                        .padding(.bottom, Design.Space.s)
                    ExportifyWebView(address: site.address, site: site, handle: handle, onLoaded: { view in readSession(view) }) { data, name in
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
            } footer: {
                if !batches.isEmpty {
                    let count = ImportBatch.songCount(merged)
                    Button(count == 1 ? "Import 1 song" : "Import \(count) songs") {
                        dismiss()
                        onLists(merged)
                    }
                    .buttonStyle(.glassPill)
                }
            }
            .navigationTitle(site.title)
            .navigationBarTitleDisplayMode(.inline)
            .hidesToolbarBackground()
        }
        .tint(nil)
        .onAppear {
            handle.onToken = { readSpotify($0) }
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
    let onFile: (Data, String) -> Void

    func makeCoordinator() -> Catcher { Catcher(onFile: onFile, onLoaded: onLoaded) }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        WebSessionImport.configure(configuration, site: site, handle: handle)
        let view = WKWebView(frame: .zero, configuration: configuration)
        view.navigationDelegate = context.coordinator
        handle.view = view
        view.isOpaque = false
        view.load(URLRequest(url: address))
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {}

    final class Catcher: NSObject, WKNavigationDelegate, WKDownloadDelegate {
        let onFile: (Data, String) -> Void
        let onLoaded: (WKWebView) -> Void
        private var folders: [ObjectIdentifier: URL] = [:]
        private var names: [ObjectIdentifier: String] = [:]

        init(onFile: @escaping (Data, String) -> Void, onLoaded: @escaping (WKWebView) -> Void) {
            self.onFile = onFile
            self.onLoaded = onLoaded
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { onLoaded(webView) }

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction) async -> WKNavigationActionPolicy {
            navigationAction.shouldPerformDownload ? .download : .allow
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationResponse: WKNavigationResponse) async -> WKNavigationResponsePolicy {
            let response = navigationResponse.response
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

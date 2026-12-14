import SwiftUI
import WebKit

struct ExportifyImportSheet: View {
    let site: WebImportSite
    let onLists: ([ImportedList]) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var batches: [[ImportedList]] = []

    private var merged: [ImportedList] { ImportBatch.merge(batches) }

    var body: some View {
        NavigationStack {
            SheetBottomStack {
                VStack(spacing: 0) {
                    Text([site.note, site.tip].compactMap { $0 }.joined(separator: " "))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Design.Space.l)
                        .padding(.bottom, Design.Space.s)
                    ExportifyWebView(address: site.address) { data, name in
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
        .fittedSheetHeights(content: .greatestFiniteMagnitude)
        .preferredColorScheme(.dark)
    }
}

struct ExportifyWebView: UIViewRepresentable {
    let address: URL
    let onFile: (Data, String) -> Void

    func makeCoordinator() -> Catcher { Catcher(onFile: onFile) }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        let view = WKWebView(frame: .zero, configuration: configuration)
        view.navigationDelegate = context.coordinator
        view.isOpaque = false
        view.load(URLRequest(url: address))
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {}

    final class Catcher: NSObject, WKNavigationDelegate, WKDownloadDelegate {
        let onFile: (Data, String) -> Void
        private var folders: [ObjectIdentifier: URL] = [:]
        private var names: [ObjectIdentifier: String] = [:]

        init(onFile: @escaping (Data, String) -> Void) { self.onFile = onFile }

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

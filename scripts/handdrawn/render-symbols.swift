import AppKit
import SwiftUI

let args = CommandLine.arguments
let names = try String(contentsOfFile: args[1], encoding: .utf8).split(separator: "\n").map(String.init)
let out = URL(fileURLWithPath: args[2])
try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
var skipped: [String] = []
MainActor.assumeIsolated {
    for name in names where !name.isEmpty {
        guard NSImage(systemSymbolName: name, accessibilityDescription: nil) != nil else { skipped.append(name); continue }
        let view = HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text("H")
            Image(systemName: name)
                .padding(.leading, 60)
        }
        .padding(.trailing, 60)
        .font(.system(size: 100, weight: .regular))
        .foregroundStyle(.black)
        let renderer = ImageRenderer(content: view)
        renderer.render { size, draw in
            var box = CGRect(origin: .zero, size: size)
            guard let pdf = CGContext(out.appendingPathComponent(name + ".pdf") as CFURL, mediaBox: &box, nil) else { return }
            pdf.beginPDFPage(nil)
            draw(pdf)
            pdf.endPDFPage()
            pdf.closePDF()
        }
    }
}
print("rendered", names.count - skipped.count, "skipped", skipped)

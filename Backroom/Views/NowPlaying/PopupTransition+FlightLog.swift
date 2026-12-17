import UIKit
import SwiftUI
import Combine
import Foundation
import QuartzCore

extension PopupTransitionProgress {
    static func flog(_ line: String) {
        // Call sites are already gated on debugLogging; this is the sink.
        print(line)
        let text = line + "\n"
        guard let data = text.data(using: .utf8) else { return }
        let fm = FileManager.default
        if let attrs = try? fm.attributesOfItem(atPath: logFileURL.path),
           (attrs[.size] as? Int) ?? 0 > 512_000 {
            try? fm.removeItem(at: logFileURL)
        }
        if let handle = try? FileHandle(forWritingTo: logFileURL) {
            defer { try? handle.close() }
            try? handle.seekToEnd()
            try? handle.write(contentsOf: data)
        } else {
            try? text.write(to: logFileURL, atomically: true, encoding: .utf8)
        }
    }

    /// Never gated on a launch flag: the duplicate music bar has to be named by
    /// the device, not guessed from the framework source.
    nonisolated static func flogFurniture(_ text: String) {
        print(text)
        print("---")
        guard let data = (text + "\n---\n").data(using: .utf8) else { return }
        if let handle = try? FileHandle(forWritingTo: furnitureFileURL) {
            defer { try? handle.close() }
            try? handle.seekToEnd()
            try? handle.write(contentsOf: data)
        } else {
            try? (text + "\n---\n").write(to: furnitureFileURL, atomically: true, encoding: .utf8)
        }
    }

    /// DEBUG-HARNESS (round 28, temporary): inventory the views around the popup
    /// bar, by class name, real window frame, alpha and hidden state.
    ///
    /// The owner's report cannot be settled from the framework source: during an
    /// open there are two music bars, one static and one carrying the bar's UI
    /// contents. Whatever paints the second one, the app's `bar.alpha`
    /// choreography cannot switch it off, and the reason is structural — alpha
    /// inherits down a view's OWN subtree, never sideways, so the culprit is a
    /// SIBLING of the bar, not a child of it. This dumps the bar, its host's
    /// children and the window's children (the three places a sibling can live)
    /// so the device names it. Pull `tmp/amr-furniture.log` afterwards.
    func dumpFlightFurniture(_ tag: String) {
        var out = ["FURN \(tag) p=\(String(format: "%.2f", currentP()))"]

        func describe(_ label: String, _ v: UIView) {
            let f = v.convert(v.bounds, to: nil)
            out.append(String(format: "  %@ %@ winFrame=(%.0f,%.0f,%.0f,%.0f) alpha=%.2f isHidden=%@ layerHidden=%@ onWindow=%@",
                              label, String(describing: type(of: v)),
                              f.minX, f.minY, f.width, f.height,
                              v.alpha, v.isHidden ? "Y" : "N", v.layer.isHidden ? "Y" : "N",
                              v.window == nil ? "N" : "Y"))
        }

        guard let bar = barViewProvider?() else {
            out.append("  bar=nil (no provider)")
            PopupTransitionProgress.flogFurniture(out.joined(separator: "\n"))
            return
        }

        describe("bar", bar)
        if let host = bar.superview {
            out.append("  host=\(type(of: host)) children=\(host.subviews.count) (bar is child \(host.subviews.firstIndex(of: bar).map(String.init) ?? "?"))")
            for (i, s) in host.subviews.enumerated().prefix(30) {
                describe("host[\(i)]\(s === bar ? " <==BAR" : "") \(s === SharedGlassController.shared.glassContainerView ? " <==GLASS" : "") ", s)
            }
        } else {
            out.append("  host=nil")
        }
        if let win = bar.window {
            out.append("  window=\(type(of: win)) children=\(win.subviews.count)")
            for (i, s) in win.subviews.enumerated().prefix(30) {
                describe("win[\(i)]\(s === bar ? " <==BAR" : "") ", s)
            }
        } else {
            out.append("  window=nil")
        }
        out.append("  barChildren=\(bar.subviews.count)")
        for (i, s) in bar.subviews.enumerated().prefix(16) {
            describe("bar[\(i)] ", s)
            // One level deeper: the bar's actual artwork/labels/buttons live
            // under the touch passthrough view, so their alpha is the only way
            // to tell a bar that is hidden from a bar that is merely
            // background-less (its glass is stripped, but the CONTENT stays).
            for (j, t) in s.subviews.enumerated().prefix(12) {
                describe("bar[\(i)][\(j)] ", t)
            }
        }
        // ROUND 44: strip children (glass-container placement proof) + depth 3
        // (bar labels live under the content view — text-missing diagnosis).
        if let strip = liveContentView {
            out.append("  strip=\(type(of: strip)) children=\(strip.subviews.count)")
            for (i, s) in strip.subviews.enumerated().prefix(30) {
                describe("strip[\(i)]\(s === SharedGlassController.shared.glassContainerView ? " <==GLASS" : "") ", s)
            }
        } else {
            out.append("  strip=nil")
        }
        if let passthrough = bar.subviews.first {
            for (j, t) in passthrough.subviews.enumerated().prefix(12) {
                for (k, u) in t.subviews.enumerated().prefix(12) {
                    describe("barC[\(j)][\(k)] ", u)
                }
            }
        }
        PopupTransitionProgress.flogFurniture(out.joined(separator: "\n"))
    }
}

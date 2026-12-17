import SwiftUI
import UIKit

@MainActor
enum MusicNPNowPlayingArtworkBackground {
    enum AspectRatio {
        case square
        case tall3x4
    }

    private static var content: UnsafeRawPointer? {
        UnsafeRawPointer(bitPattern: Int(bitPattern: ObjectIdentifier(Image.self)))
    }

    static func view(videoURL: URL?, showsPlainMotion: Bool, maximumMotionSize: CGSize?, artworkAspectRatio: AspectRatio, staticArt: Image) -> AnyView? {
        guard let content,
              let contentView = PrivateSymbol.imageViewWitnessTable.resolved({ UnsafeRawPointer($0) }, absent: nil),
              let type = PrivateSymbol.artworkBackgroundMetadata.resolved({ MusicNPGenericTypeMetadata($0, content, contentView) }, absent: nil),
              let ratioType = PrivateSymbol.artworkBackgroundAspectRatioMetadata.resolved({ MusicNPGenericTypeMetadata($0, content, contentView) }, absent: nil),
              let ratioGetter = (artworkAspectRatio == .square ? PrivateSymbol.artworkBackgroundSquare : .artworkBackgroundTall3x4).resolved({ UnsafeRawPointer($0) }, absent: nil),
              let initializer = PrivateSymbol.artworkBackgroundInit.resolved({ UnsafeRawPointer($0) }, absent: nil),
              let conformance = PrivateSymbol.artworkBackgroundViewConformance.resolved({ UnsafeRawPointer($0) }, absent: nil),
              let anyViewInit = PrivateSymbol.anyViewInit.resolved({ UnsafeRawPointer($0) }, absent: nil),
              MemoryLayout<AnyView>.size == MemoryLayout<UnsafeRawPointer>.size,
              let witnessTable = MusicNPWitnessTable(conformance, type) else { return nil }
        let ratio = UnsafeMutableRawPointer.allocate(byteCount: max(MusicNPValueSize(ratioType), 1), alignment: 16)
        defer { ratio.deallocate() }
        MusicNPCallGenericStaticIndirect(ratioGetter, ratio, content, contentView)
        let url = UnsafeMutablePointer<URL?>.allocate(capacity: 1)
        defer { url.deallocate() }
        url.initialize(to: videoURL)
        let art = UnsafeMutablePointer<Image>.allocate(capacity: 1)
        defer { art.deinitialize(count: 1); art.deallocate() }
        art.initialize(to: staticArt)
        var thunk = MusicNPStaticArt(make: { out, info in
            guard let out, let info else { return }
            out.assumingMemoryBound(to: Image.self).initialize(to: info.assumingMemoryBound(to: Image.self).pointee)
        }, info: UnsafeMutableRawPointer(art))
        let value = UnsafeMutableRawPointer.allocate(byteCount: max(MusicNPValueSize(type), 1), alignment: 16)
        defer { value.deallocate() }
        MusicNPCallArtworkBackgroundInit(initializer, value, url, showsPlainMotion, Double(maximumMotionSize?.width ?? 0),
                                         Double(maximumMotionSize?.height ?? 0), maximumMotionSize == nil, ratio, &thunk, content, contentView)
        let erased = UnsafeMutablePointer<AnyView>.allocate(capacity: 1)
        defer { erased.deallocate() }
        erased.withMemoryRebound(to: UnsafeMutableRawPointer?.self, capacity: 1) {
            MusicNPCallAnyViewInit(anyViewInit, $0, value, type, witnessTable)
        }
        return erased.move()
    }

    static func description(of size: CGSize) -> String {
        PrivateSymbol.sizeDescription.resolved({
            unsafeBitCast(MusicNPCallSizeDescription($0, size.width, size.height), to: String.self)
        }, absent: "\(size)")
    }
}

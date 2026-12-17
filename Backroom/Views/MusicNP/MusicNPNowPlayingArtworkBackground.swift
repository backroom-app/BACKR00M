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

    private struct Built {
        let value: UnsafeMutableRawPointer
        let type: UnsafeRawPointer
        let witnessTable: UnsafeRawPointer
    }

    private static func build(videoURL: URL?, showsPlainMotion: Bool, maximumMotionSize: CGSize?, artworkAspectRatio: AspectRatio, staticArt: Image) -> Built? {
        guard let content,
              let contentView = PrivateSymbol.imageViewWitnessTable.resolved({ UnsafeRawPointer($0) }, absent: nil),
              let type = PrivateSymbol.artworkBackgroundMetadata.resolved({ MusicNPGenericTypeMetadata($0, content, contentView) }, absent: nil),
              let ratioType = PrivateSymbol.artworkBackgroundAspectRatioMetadata.resolved({ MusicNPGenericTypeMetadata($0, content, contentView) }, absent: nil),
              let ratioGetter = (artworkAspectRatio == .square ? PrivateSymbol.artworkBackgroundSquare : .artworkBackgroundTall3x4).resolved({ UnsafeRawPointer($0) }, absent: nil),
              let initializer = PrivateSymbol.artworkBackgroundInit.resolved({ UnsafeRawPointer($0) }, absent: nil),
              let conformance = PrivateSymbol.artworkBackgroundViewConformance.resolved({ UnsafeRawPointer($0) }, absent: nil),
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
        MusicNPCallArtworkBackgroundInit(initializer, value, url, showsPlainMotion, Double(maximumMotionSize?.width ?? 0),
                                         Double(maximumMotionSize?.height ?? 0), maximumMotionSize == nil, ratio, &thunk, content, contentView)
        return Built(value: value, type: type, witnessTable: witnessTable)
    }

    static func view(videoURL: URL?, showsPlainMotion: Bool, maximumMotionSize: CGSize?, artworkAspectRatio: AspectRatio, staticArt: Image) -> AnyView? {
        guard MemoryLayout<AnyView>.size == MemoryLayout<UnsafeRawPointer>.size,
              let anyViewInit = PrivateSymbol.anyViewInit.resolved({ UnsafeRawPointer($0) }, absent: nil),
              let built = build(videoURL: videoURL, showsPlainMotion: showsPlainMotion, maximumMotionSize: maximumMotionSize,
                                artworkAspectRatio: artworkAspectRatio, staticArt: staticArt) else { return nil }
        defer { built.value.deallocate() }
        let erased = UnsafeMutablePointer<AnyView>.allocate(capacity: 1)
        defer { erased.deallocate() }
        erased.withMemoryRebound(to: UnsafeMutableRawPointer?.self, capacity: 1) {
            MusicNPCallAnyViewInit(anyViewInit, $0, built.value, built.type, built.witnessTable)
        }
        return erased.move()
    }

    // 0x1006c1458
    static func motionCollection(videoURL: URL?, showsPlainMotion: Bool, maximumMotionSize: CGSize?, artworkAspectRatio: AspectRatio, staticArt: Image, isMotionPlaying: Bool) -> AnyView? {
        guard MemoryLayout<AnyView>.size == MemoryLayout<UnsafeRawPointer>.size,
              let policyType = PrivateSymbol.motionPlaybackPolicyMetadata.resolved({ MusicNPTypeMetadata($0) }, absent: nil),
              let policyCase = PrivateSymbol.motionPlaybackPolicyCustomCase.resolved({ UnsafeRawPointer($0) }, absent: nil),
              let mcui = PrivateSymbol.viewMCUI.resolved({ UnsafeRawPointer($0) }, absent: nil),
              let motionCollection = PrivateSymbol.mcuiMotionCollection.resolved({ UnsafeRawPointer($0) }, absent: nil),
              let descriptor = PrivateSymbol.mcuiMotionCollectionDescriptor.resolved({ UnsafeRawPointer($0) }, absent: nil),
              let anyViewInit = PrivateSymbol.anyViewInit.resolved({ UnsafeRawPointer($0) }, absent: nil),
              let built = build(videoURL: videoURL, showsPlainMotion: showsPlainMotion, maximumMotionSize: maximumMotionSize,
                                artworkAspectRatio: artworkAspectRatio, staticArt: staticArt) else { return nil }
        let base = built.type
        let baseWitness = built.witnessTable
        guard let namespaceType = PrivateSymbol.mcuiNamespaceMetadata.resolved({ MusicNPGenericTypeMetadata($0, base, baseWitness) }, absent: nil) else {
            MusicNPValueDestroy(built.value, base)
            built.value.deallocate()
            return nil
        }
        let arguments: [UnsafeRawPointer?] = [base, baseWitness]
        return arguments.withUnsafeBufferPointer { arguments -> AnyView? in
            guard let argumentBase = arguments.baseAddress,
                  let resultType = swift_getOpaqueTypeMetadata(0, argumentBase, descriptor, 0).metadata,
                  let resultWitness = swift_getOpaqueTypeConformance2(argumentBase, descriptor, 1) else {
                MusicNPValueDestroy(built.value, base)
                built.value.deallocate()
                return nil
            }
            let namespaceValue = UnsafeMutableRawPointer.allocate(byteCount: max(MusicNPValueSize(namespaceType), 1), alignment: 16)
            MusicNPCallViewMCUI(mcui, namespaceValue, base, baseWitness, built.value)
            MusicNPValueDestroy(built.value, base)
            built.value.deallocate()
            let policy = UnsafeMutableRawPointer.allocate(byteCount: max(MusicNPValueSize(policyType), 1), alignment: 16)
            MusicNPStoreCustomMotionPolicy(policy, isMotionPlaying, policyCase, policyType)
            let result = UnsafeMutableRawPointer.allocate(byteCount: max(MusicNPValueSize(resultType), 1), alignment: 16)
            MusicNPCallMotionCollection(motionCollection, result, policy, base, baseWitness, namespaceValue)
            MusicNPValueDestroy(policy, policyType)
            MusicNPValueDestroy(namespaceValue, namespaceType)
            let erased = UnsafeMutablePointer<AnyView>.allocate(capacity: 1)
            erased.withMemoryRebound(to: UnsafeMutableRawPointer?.self, capacity: 1) {
                MusicNPCallAnyViewInit(anyViewInit, $0, result, resultType, resultWitness)
            }
            policy.deallocate()
            namespaceValue.deallocate()
            result.deallocate()
            defer { erased.deallocate() }
            return erased.move()
        }
    }

    static func description(of size: CGSize) -> String {
        PrivateSymbol.sizeDescription.resolved({
            unsafeBitCast(MusicNPCallSizeDescription($0, size.width, size.height), to: String.self)
        }, absent: "\(size)")
    }
}

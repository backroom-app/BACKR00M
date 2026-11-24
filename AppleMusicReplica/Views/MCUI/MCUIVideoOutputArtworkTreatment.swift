#if MCUI_NEEDS_NPVM
extension MCUI.NPVM {
    // 0x1ce23ced8
    struct NowPlayingMPCVideoOutputArtworkTreatment: NowPlayingArtworkTreatment, NowPlayingLookupArtworkTreatment, Equatable {
        var videoSource: NowPlayingMPCVideoOutputArtworkTreatment.VideoSource
        var _primaryArtwork: MCUI.NowPlayingLookupID?
        var _miniPlayerArtwork: MCUI.NowPlayingLookupID?
        var _metadataArtwork: MCUI.NowPlayingLookupID?
        var videoOffTreatment: NowPlayingMPCVideoOutputArtworkTreatment.VideoOffArtworkTreatment?
        var placements: Set<MCUI.ArtworkPlacement>

        // 0x1cdfcc9bc
        func placements(for deviceMetrics: DeviceMetrics) -> Set<MCUI.ArtworkPlacement> {
            placements
        }

        // 0x1cdfcc9cc
        var primaryArtwork: MCUI.NowPlayingLookupID? {
            _primaryArtwork
        }

        // 0x1cdfcc9e8
        var miniPlayerArtwork: MCUI.NowPlayingLookupID? {
            _miniPlayerArtwork
        }

        // 0x1cdfcca04
        var metadataArtwork: MCUI.NowPlayingLookupID? {
            _metadataArtwork
        }

        // 0x1ce23cfb4
        enum VideoSource: Equatable {
            case videoOutput(any MPCVideoOutput)
            case media(MCUI.NowPlayingVideoMediaItem)

            // 0x1cdfcd768
            static func == (lhs: VideoSource, rhs: VideoSource) -> Bool {
                switch (lhs, rhs) {
                case let (.media(a), .media(b)):
                    return a.mediaID == b.mediaID && a.isExternalPlaybackActive == b.isExternalPlaybackActive
                case let (.videoOutput(a), .videoOutput(b)):
                    return a === b // 0x1cdfcd978
                default:
                    return false // 0x1cdfcd960
                }
            }
        }

        // 0x1ce23cf98
        struct VideoOffArtworkTreatment: Equatable {
            var value: any NowPlayingArtworkTreatment

            static func == (lhs: VideoOffArtworkTreatment, rhs: VideoOffArtworkTreatment) -> Bool {
                fn_1cded7514(lhs.value, rhs.value)
            }
        }
    }

    // 0x1cded7514
    static func fn_1cded7514(_ lhs: any NowPlayingArtworkTreatment, _ rhs: any NowPlayingArtworkTreatment) -> Bool {
        func open<T: NowPlayingArtworkTreatment>(_ a: T) -> Bool {
            guard let b = rhs as? T else { return false }
            return a == b
        }
        return open(lhs)
    }
}

extension MCUI.NPVM.NowPlayingMPCVideoOutputArtworkTreatment {
    // 0x1cdfcc72c
    func fn_1cdfcc72c() -> Bool {
        // 0x1cdfceeac, 0x1cdfcfb14, 0x1cdfcfb7c, 0x1cdfcfbb4, 0x1cded7ea4, 0x1cdebd834, 0x1cded7514
        videoOffTreatment == nil
    }
}
#endif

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
    }
}
#endif

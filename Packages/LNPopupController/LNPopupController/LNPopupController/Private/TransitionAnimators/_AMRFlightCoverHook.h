//
//  _AMRFlightCoverHook.h
//  AMR: lets the app put its animated album cover on the flying art and size the
//  flight for the playing (zoomed) art, without the package linking app symbols.
//
#import <UIKit/UIKit.h>

@protocol AMRFlightCoverHook <NSObject>
// Start decoding the current track's animated cover (in sync with the live one) into `layer.contents`
// each frame; returns a token to pass to stopFramePump:, or nil if there is no saved cover.
+ (id _Nullable)startFramePumpOnLayer:(CALayer *)layer;
+ (void)stopFramePump:(id _Nullable)pump;
// A frame of the current track's animated cover (the one on screen in Now Playing), or nil.
+ (UIImage * _Nullable)coverFrameImage;
// Whether the player is playing right now (the art's shadow differs playing / paused).
+ (BOOL)isPlayingNow;
// Now Playing shows a full-screen tall cover: no square art to fly, it rides the content box.
+ (BOOL)isFullBleedNow;
// Fill for the flying box beside a tall cover (Apple shows its tinted blur there, not black), or nil.
+ (UIColor * _Nullable)flightBoxColor;
// Visual scale of the Now Playing art vs its layout frame (342/249.33 while playing in portrait).
+ (CGFloat)playZoom;
@end

static inline id<AMRFlightCoverHook> _Nullable _AMRFlightCover(void) {
	return (id<AMRFlightCoverHook>)NSClassFromString(@"AMRFlightCover");
}

// The art slot's frame as it will be on screen: the layout frame scaled about its centre.
static inline CGRect AMRZoomedArtFrame(CGRect f) {
	id<AMRFlightCoverHook> h = _AMRFlightCover();
	if(h == nil || f.size.width > 300) { return f; }   // already the zoomed box
	CGFloat z = [h playZoom];
	if(z <= 1.0) { return f; }
	CGFloat w = f.size.width * z, ht = f.size.height * z;
	return CGRectMake(CGRectGetMidX(f) - w / 2, CGRectGetMidY(f) - ht / 2, w, ht);
}

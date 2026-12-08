// Vitrine port of Shared/AnimatedArtwork/SGMotionClip.h (My-Name-Is-Jeff/vitrine, GPL-3.0).
// Cut/shape decls verbatim. Omitted: SGMotionCanvasAsk/InReply/Outranks (Spotify's
// Canvas-service protobuf — Spotify-only, no host for it in this app).
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

// The largest size of `ratio` (width over height) inside `shown`, about its middle, in even pixels.
CGSize SGMotionClipCut(CGSize shown, CGFloat ratio);
// Writes `file` cut about its middle to `ratio` to `out` (H.264, the clip's own frame times), replacing it,
// and returns once it is written; NO if it was not. Blocks, so never on the main queue.
BOOL SGMotionClipShape(NSURL *file, CGFloat ratio, NSURL *out);

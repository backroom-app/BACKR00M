// Vitrine port of Shared/AnimatedArtwork/AnimatedArtwork.h (catalog half)
// (My-Name-Is-Jeff/vitrine, GPL-3.0). Declarations verbatim; Spotify-only
// Canvas-follower decls omitted (no Spotify host here — see VitrineMotionClip.h).
#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger, SGMotionShape) {
    SGMotionSquare,   // 1:1
    SGMotionTall,     // 3:4
};

// The catalog's animated cover for an album, as a local file, or nil. `done` runs on the main queue.
// `pixels` is the width it is shown at; the closest stream at or above it is downloaded.
void SGMotionAlbumCover(NSString *artist, NSString *album, SGMotionShape shape, CGFloat pixels,
                        void (^done)(NSURL *file));

// The width a full-screen clip is downloaded at: three quarters of the screen's pixels.
CGFloat SGMotionPixels(void);

// Any remote video as a local file, or nil. Main queue.
void SGMotionFile(NSURL *remote, void (^done)(NSURL *file));
// Where a video the mod makes itself is kept under `key`. Any thread.
NSURL *SGMotionMadeFile(NSString *key);
// The first frame of a local video. Main queue.
void SGMotionPoster(NSURL *file, void (^done)(UIImage *poster));

// Pure steps, for tests.
NSString *SGMotionNameKey(NSString *name);
NSString *SGMotionSearchName(NSString *name);
NSString *SGMotionStreamIn(NSString *master, CGFloat pixels);
NSString *SGMotionWholeFileIn(NSString *media);

/// Catalog requests: path-and-query under the catalog API (e.g. "us/search?term=…") -> JSON, or nil.
/// Set by the app from an added web module; nil means the catalog is never asked.
typedef void (^SGCatalogFetcher)(NSString *_Nonnull pathAndQuery, void (^_Nonnull done)(NSData *_Nullable json));
FOUNDATION_EXPORT void SGSetCatalogFetch(SGCatalogFetcher _Nullable fetcher);


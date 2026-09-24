#import <Foundation/Foundation.h>

#if __has_attribute(swift_private)
#define AC_SWIFT_PRIVATE __attribute__((swift_private))
#else
#define AC_SWIFT_PRIVATE
#endif

/// The resource bundle ID.
static NSString * const ACBundleID AC_SWIFT_PRIVATE = @"app.snow3181.lion5881";

/// The "AccentColor" asset catalog color resource.
static NSString * const ACColorNameAccentColor AC_SWIFT_PRIVATE = @"AccentColor";

/// The "CoverArt" asset catalog image resource.
static NSString * const ACImageNameCoverArt AC_SWIFT_PRIVATE = @"CoverArt";

/// The "CoverArt2020" asset catalog image resource.
static NSString * const ACImageNameCoverArt2020 AC_SWIFT_PRIVATE = @"CoverArt2020";

#undef AC_SWIFT_PRIVATE

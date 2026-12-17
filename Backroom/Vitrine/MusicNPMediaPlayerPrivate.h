#import <UIKit/UIKit.h>
#import "AMRPrivateUIKit.h"

NS_ASSUME_NONNULL_BEGIN

extern bool _os_feature_enabled_impl(const char *domain, const char *feature);
UIKIT_EXTERN NSString *const _UICollectionViewListLayoutElementKindSectionHeader;
UIKIT_EXTERN NSString *const _UICollectionViewListLayoutElementKindSectionFooter;

@interface MPButton : UIButton
+ (UIEdgeInsets)easyTouchDefaultHitRectInsets;
@end

@interface MPMediaControlsConfiguration : NSObject
@property (nonatomic) CGRect sourceRect;
@end

@interface MPMediaControls (MusicNPMediaPlayerPrivate)
@property (readonly, nonatomic) MPMediaControlsConfiguration *configuration;
@property (copy, nonatomic, nullable) void (^dismissHandler)(void);
@property (nonatomic) double preferredWidth;
@end

@interface MPRouteButton (MusicNPMediaPlayerPrivate)
@property (retain, nonatomic) UIImageView *accessoryImageView;
@end

@interface MPRouteLabel : UIView
@property (retain, nonatomic, nullable) UIFont *font;
@property (retain, nonatomic, nullable) UIColor *textColor;
@property (nonatomic) NSTextAlignment textAlignment;
@end

NS_ASSUME_NONNULL_END

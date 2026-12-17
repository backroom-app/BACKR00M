// Private UIKit used by the native Now Playing presentation, declared so Swift sees it as
// typed API. Every name here was read from the iOS 27.0.1 system code (MediaCoreUI presents
// Now Playing this way; see docs/NOW-PLAYING-FLIGHT-SPEC.md). UIKit exports these symbols
// (checked against the SDK stub and the 24A446 shared cache). If an iOS update renames one,
// this is the only file to fix.
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

extern float UIAnimationDragCoefficient(void);

/// UIKit's sheet transition animator. Animates the presented view's frame from `sourceFrame`
/// to its full frame on the sheet spring; MediaCoreUI subclasses it for Now Playing.
@interface _UISheetAnimationController : NSObject <UIViewControllerAnimatedTransitioning>
@property (nonatomic) CGRect sourceFrame;          // window space; CGRectNull = default slide
@property (nonatomic) BOOL isReversed;             // YES for the dismissal
- (id<UIViewImplicitlyAnimating>)interruptibleAnimatorForTransition:(id<UIViewControllerContextTransitioning>)transitionContext;
- (void)addNoninteractiveAnimations:(void (^)(void))animations;
- (void)addNoninteractiveCompletion:(void (^)(BOOL finished))completion;
@end

/// Spring parameters object returned by the sheet metrics (`_response`, `_dampingRatio`).
@interface NSObject (AMRSheetSpring)
@property (nonatomic, readonly) double _response;
@property (nonatomic, readonly) double _dampingRatio;
@end

@interface _UIPresentationControllerDefaultVisualStyleProvider : NSObject
+ (instancetype)sharedInstance;
/// The sheet metrics object (class not exported; typed as NSObject).
- (NSObject *)defaultSheetMetrics;
@end

@interface NSObject (AMRSheetMetrics)
/// NO -> dampingRatio 1.0, response 0.3441442326 on iOS 27.0.1.
- (NSObject *)transitionSpringParametersHighSpeed:(BOOL)highSpeed;
@end

@interface UISheetPresentationController (AMRPrivate)
- (void)_setWantsFullScreen:(BOOL)wantsFullScreen;
- (void)_setAllowsInteractiveDismissWhenFullScreen:(BOOL)allows;
- (void)_setShouldDismissWhenTappedOutside:(BOOL)dismiss;
- (void)_setCornerRadiusForPresentationAndDismissal:(CGFloat)radius;
- (void)_setLargeBackground:(nullable id)background;
- (void)_setNonLargeBackground:(nullable id)background;
@property (nonatomic, readonly) CGFloat _grabberTopSpacing;
@end

/// UIKit's glass material object (Swift SPI `_Glass`). MediaCoreUI builds the Now Playing
/// sheet surface as variant 0, smoothness 6, flexible, adaptive to the interface style.
@interface _UIViewGlass : NSObject
- (instancetype)initWithVariant:(NSInteger)variant smoothness:(CGFloat)smoothness;
- (void)setFlexible:(BOOL)flexible;
- (void)setAdaptiveStyle:(UIUserInterfaceStyle)style;
@end

@interface UIView (AMRPrivateBackground)
/// Swift SPI `UIView._background`: draws a material (e.g. `_UIViewGlass`) as the view's background.
- (void)_setBackground:(nullable id)background;
- (nullable id)_background;
/// Called by MediaCoreUI ContentViewController.contentView didSet (0x1ce1bde30).
- (void)_clearSafeAreaInsets;
- (void)_setViewDelegateContentOverlayInsetsAreClean:(BOOL)clean;
@property (nonatomic, readonly) BOOL _safeAreaInsetsFrozen;
- (void)_setSafeAreaInsetsFrozen:(BOOL)frozen;
@end

@interface CALayer (AMRPrivateMetal)
/// CAMetalLayer SPI; MediaCoreUI BackdropHostView sends it to MTKView.layer (0x1ce122420).
- (void)setAllowsDisplayCompositing:(BOOL)allows;
@end

/// AVFCore private class (exported by /System/Library/PrivateFrameworks/AVFCore.framework, stub tbd in Stubs/).
/// MediaCoreUI NowPlayingViewModel.TimeControl.Strings: init, setStyle: 1 (elapsed) / 2 (remaining), stringFromSeconds:.
@interface AVTimeFormatter : NSObject
- (void)setStyle:(NSInteger)style;
- (NSString *)stringFromSeconds:(double)seconds;
@end

@interface MPAVRoute : NSObject
@property (nonatomic, readonly) BOOL isDeviceRoute;
@property (nonatomic, readonly) NSString *routeName;
@end

@interface MPAVEndpointRoute : MPAVRoute
@property (nonatomic, readonly, nullable) NSObject *endpointObject;
@end

@protocol MPVolumeControllerDataSource <NSObject>
@property (nonatomic, readonly) NSString *volumeAudioCategory;
@end

@class MPVolumeController;

NS_SWIFT_UI_ACTOR
@protocol MPVolumeControllerDelegate <NSObject>
@optional
- (void)volumeController:(MPVolumeController *)volumeController volumeControlAvailableDidChange:(BOOL)available;
- (void)volumeController:(MPVolumeController *)volumeController volumeValueDidChange:(float)volume;
@end

@interface MPVolumeController : NSObject
- (instancetype)initWithDataSource:(id<MPVolumeControllerDataSource>)dataSource;
- (BOOL)isVolumeControlAvailable;
@property (nonatomic, strong) id<MPVolumeControllerDataSource> dataSource;
@property (nonatomic, weak, nullable) id<MPVolumeControllerDelegate> delegate;
@property (nonatomic, readonly) float volumeValue;
- (void)setVolume:(float)volume withNotificationDelay:(float)delay;
- (void)setVolumeValue:(float)volumeValue;
- (void)updateVolumeValue;
@end

@interface MPVolumeControllerSystemDataSource : NSObject <MPVolumeControllerDataSource>
@end

@interface MPVolumeSlider : UISlider
- (instancetype)initWithFrame:(CGRect)frame style:(NSInteger)style;
@property (nonatomic, strong, nullable) MPVolumeController *volumeController;
- (void)updateVolume;
@property (nonatomic) CGFloat expansionFactor;
@property (nonatomic) UIEdgeInsets hitRectInsets;
@property (nonatomic, strong, nullable) MPAVRoute *groupRoute;
- (void)_setIsOffScreen:(BOOL)offScreen;
@end

@interface NSObject (AMRPrivateMCUIEndpointObject)
@property (nonatomic, readonly) NSInteger connectionType;
@property (nonatomic, readonly, nullable) NSArray<NSObject *> *outputDevices;
@end

@interface NSObject (AMRPrivateMCUIOutputDevice)
@property (nonatomic, readonly) uint32_t deviceType;
@property (nonatomic, readonly) BOOL isLocalDevice;
@property (nonatomic, readonly) uint32_t deviceSubtype;
@end

@class AVAudioFormat;
@interface ATAudioTapDescription : NSObject
- (instancetype)initProcessTapWithFormat:(AVAudioFormat *)format PID:(pid_t)pid;
@end

@interface ATAudioTap : NSObject
- (instancetype)initWithTapDescription:(ATAudioTapDescription *)tapDescription;
@end

@interface MPAVRoutingController : NSObject
+ (nullable MPAVRoute *)systemRoute;
+ (void)getActiveRouteWithCompletion:(void (^)(MPAVRoute * _Nullable route))completion;
@end

@protocol MPCVideoOutput;

@protocol MPCVideoOutputDelegate <NSObject>
@optional
- (void)videoOutput:(id<MPCVideoOutput>)videoOutput willBeginFullScreenPresentationWithAnimationCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator;
- (void)videoOutput:(id<MPCVideoOutput>)videoOutput willEndFullScreenPresentationWithAnimationCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator;
- (void)videoOutputWillStartPictureInPicture:(id<MPCVideoOutput>)videoOutput NS_SWIFT_NAME(videoOutputWillStartPictureInPicture(_:));
- (void)videoOutputDidStartPictureInPicture:(id<MPCVideoOutput>)videoOutput NS_SWIFT_NAME(videoOutputDidStartPictureInPicture(_:));
- (void)videoOutputWillStopPictureInPicture:(id<MPCVideoOutput>)videoOutput NS_SWIFT_NAME(videoOutputWillStopPictureInPicture(_:));
- (void)videoOutputDidStopPictureInPicture:(id<MPCVideoOutput>)videoOutput NS_SWIFT_NAME(videoOutputDidStopPictureInPicture(_:));
- (void)videoOutput:(id<MPCVideoOutput>)videoOutput failedToStartPictureInPictureWithError:(NSError *)error NS_SWIFT_NAME(videoOutput(_:failedToStartPictureInPictureWithError:));
@end

NS_SWIFT_SENDABLE
@protocol MPCVideoOutput <NSObject>
@property (nonatomic, readonly, getter=isExternalPlaybackActive) BOOL externalPlaybackActive;
@property (nonatomic, readonly) BOOL videoEnabled;
- (void)setVideoEnabled:(BOOL)videoEnabled reason:(NSInteger)reason;
@property (nonatomic, readonly) UIViewController *playerViewController;
@property (nonatomic, weak, nullable) id<MPCVideoOutputDelegate> videoOutputDelegate;
@property (nonatomic) BOOL hidesVideoPlayerBackground;
@property (nonatomic) BOOL showsPlaybackControls;
@property (nonatomic) BOOL canStartPictureInPictureAutomaticallyFromInline;
@property (nonatomic) BOOL allowsVideoFrameAnalysis;
@property (nonatomic, readonly) CGSize presentationSize;
- (void)enterFullScreenWithCompletion:(nullable void (^)(void))completion;
- (void)exitFullScreenWithCompletion:(nullable void (^)(void))completion;
@end

@interface MPVolumeHardwareButtonController : NSObject
+ (instancetype)sharedController;
- (void)setActiveDataSource:(id)dataSource;
@end

@interface MPVolumeControllerRouteDataSource : NSObject <MPVolumeControllerDataSource>
- (instancetype)initWithGroupRoute:(nullable MPAVRoute *)groupRoute outputDeviceRoute:(nullable MPAVRoute *)outputDeviceRoute;
@end

@interface MPAVRoute (AMRPrivateMCUIRouteButton)
- (BOOL)isRoutingToWirelessDevice;
@end

@interface MPRouteButton : UIControl
@property (nonatomic, strong, nullable) UIFont *font;
@property (nonatomic) UIEdgeInsets hitRectInsets;
@property (nonatomic, strong, nullable) UIImage *accessoryImage;
@property (nonatomic, strong, nullable) UIImageSymbolConfiguration *preferredSymbolConfiguration;
@property (nonatomic, strong, nullable) MPAVRoute *route;
@property (nonatomic, getter=isRouteLabelHidden) BOOL routeLabelHidden;
@property (nonatomic) NSInteger routeLabelAxis;
@end

@interface MPMediaControls : NSObject
@property (nonatomic, strong, nullable) UIView *sourceView;
- (void)startPrewarming;
- (void)stopPrewarming;
- (void)present;
@end

/// AccessibilityUtilities private C function (stub tbd in Stubs/). MediaCoreUI uses it for time accessibility labels.
FOUNDATION_EXTERN NSString * _Nullable AXDurationStringForDuration(double duration);
FOUNDATION_EXTERN NSString * _Nullable AXDurationStringForDurationWithSeconds(double, BOOL);

NS_ASSUME_NONNULL_END

NS_ASSUME_NONNULL_BEGIN
FOUNDATION_EXTERN NSNotificationName const _UIWindowSceneDidBeginLiveResizeNotification;
FOUNDATION_EXTERN NSNotificationName const _UIWindowSceneDidEndLiveResizeNotification;
FOUNDATION_EXTERN BOOL UIViewIgnoresTouchEvents(UIView *view);
NS_ASSUME_NONNULL_END

NS_ASSUME_NONNULL_BEGIN
@interface UITabBar (AMRPrivateMCUI)
- (void)_setBackgroundView:(UIView *)view;
@end
@interface UIView (AMRPrivateMCUIAccessibility)
- (void)_accessibilitySetSortPriority:(NSInteger)priority;
@end
@interface UIWindow (AMRPrivateMCUIInvertColors)
- (void)_accessibilitySetInvertColorsSupportsDarkWindowInvert:(BOOL)supports;
@end
@interface UITraitCollection (AMRPrivateMCUI)
@property (nonatomic, readonly) CGFloat displayCornerRadius;
@end
@interface UIView (AMRPrivateMCUISpringAnimation)
+ (void)_animateUsingSpringWithDuration:(NSTimeInterval)duration delay:(NSTimeInterval)delay options:(UIViewAnimationOptions)options mass:(CGFloat)mass stiffness:(CGFloat)stiffness damping:(CGFloat)damping initialVelocity:(CGFloat)velocity animations:(void (^)(void))animations completion:(void (^ _Nullable)(BOOL finished))completion;
@end
@interface UIView (AMRPrivateMCUIBarLayoutRegion)
- (BOOL)_shouldReverseLayoutDirection;
- (UIEdgeInsets)_edgeInsetsForBarLayoutRegionOnEdge:(UIRectEdge)edge withExtent:(CGFloat)extent;
@end
@interface UIVisualEffect (AMRPrivateMCUITimeline)
+ (nullable UIVisualEffect *)effectCompositingColor:(UIColor *)color;
+ (nullable UIVisualEffect *)effectCompositingColor:(UIColor *)color withMode:(NSInteger)mode alpha:(CGFloat)alpha;
@end
@class AVTimeRangeMark;
@class AVTimeRangeMarkUIProxy;
@class AVMediaTimelineControl;
@protocol AVTimeRangeMarkUIProvider <NSObject>
- (CGSize)timeRangeMark:(AVTimeRangeMark *)mark sizeInFrame:(CGRect)frame;
- (AVTimeRangeMarkUIProxy *)uiProxyForTimeRangeMark:(AVTimeRangeMark *)mark withSource:(id)source;
@end
@protocol AVMediaTimelineControlSource <NSObject>
@property (nonatomic, readonly) float minValue;
@property (nonatomic, readonly) float maxValue;
@property (nonatomic, readonly) float currentValue;
@property (nonatomic, readonly, getter=isLoading) BOOL loading;
@property (nonatomic, readonly, getter=isPlaying) BOOL playing;
@property (nonatomic, readonly, copy) NSArray<AVTimeRangeMark *> *timeRangeMarks;
@property (nonatomic, readonly, copy, nullable) NSString *currentValueText;
@property (nonatomic, readonly, copy, nullable) NSString *maxValueText;
@end
@protocol AVMediaTimelineControlDelegate <NSObject>
- (void)mediaTimelineControl:(AVMediaTimelineControl *)control didChangeValue:(float)value;
- (void)mediaTimelineControlWillBeginChanging:(AVMediaTimelineControl *)control;
- (void)mediaTimelineControlDidEndChanging:(AVMediaTimelineControl *)control;
- (void)mediaTimelineControl:(AVMediaTimelineControl *)control didChangeScrubbingRate:(NSUInteger)rate;
- (void)mediaTimelineControl:(AVMediaTimelineControl *)control didExtendWithInsets:(UIEdgeInsets)insets;
- (void)mediaTimelineControlDidEndDecelerating:(AVMediaTimelineControl *)control;
@end
@interface AVTimeRangeMark : NSObject
- (instancetype)initWithStartValue:(float)startValue endValue:(float)endValue identifier:(NSString *)identifier markUIProvider:(id<AVTimeRangeMarkUIProvider>)markUIProvider;
@end
@interface AVTimeRangeMarkUIProxy : NSObject
+ (instancetype)timeRangeMarkUIProxyWithBackgroundColor:(UIColor *)backgroundColor cornerRadius:(CGFloat)cornerRadius;
@end
@interface AVMediaTimelineControlLabelsConfiguration : NSObject
+ (instancetype)hiddenConfiguration;
@end
@interface AVMediaTimelineControlConfiguration : NSObject
+ (instancetype)defaultConfiguration;
@property (nonatomic, strong) AVMediaTimelineControlLabelsConfiguration *labelsConfiguration;
@property (nonatomic, strong) UIVisualEffect *currentValueVisualEffect;
@property (nonatomic, strong) UIVisualEffect *maxValueVisualEffect;
@end
@interface AVMediaTimelineControl : UIView
- (instancetype)initWithSource:(id<AVMediaTimelineControlSource>)source;
@property (nonatomic, strong) AVMediaTimelineControlConfiguration *configuration;
@property (nonatomic, weak, nullable) id<AVMediaTimelineControlDelegate> delegate;
@property (nonatomic) NSUInteger fineScrubbingStyle;
@end
NS_ASSUME_NONNULL_END

typedef enum {
	kOSThermalPressureLevelNominal = 0,
	kOSThermalPressureLevelLight = 10,
	kOSThermalPressureLevelModerate = 20,
	kOSThermalPressureLevelHeavy = 30,
	kOSThermalPressureLevelTrapping = 40,
	kOSThermalPressureLevelSleeping = 50
} OSThermalPressureLevel;

NS_ASSUME_NONNULL_BEGIN
@interface ICEnvironmentMonitor : NSObject
+ (instancetype)sharedMonitor;
@property (nonatomic, readonly) BOOL isNetworkConstrained;
@property (nonatomic, readonly) long long currentThermalLevel;
- (void)registerObserver:(id)observer;
- (void)unregisterObserver:(id)observer;
@end
NS_ASSUME_NONNULL_END

#import <IOSurface/IOSurfaceRef.h>
#import <IOSurface/IOSurfaceObjC.h>
NS_ASSUME_NONNULL_BEGIN
extern NSString * const kUIRenderingDestinationGamut;
extern NSString * const kUIRenderingDestinationBufferFormat;
extern IOSurfaceRef _Nullable _UIRenderingBufferCreate(NSDictionary *options, CGFloat width, CGFloat height) CF_RETURNS_RETAINED;
extern CGImageRef _Nullable _UIRenderingBufferCreateCGImage(IOSurfaceRef buffer, NSDictionary * _Nullable options) CF_RETURNS_RETAINED;
extern CGFloat _UIRenderingBufferGetHeadroom(IOSurfaceRef buffer);
@interface FBSDisplayConfiguration : NSObject
@property (nonatomic, readonly, copy) NSString *name;
@end
@interface UIScreen (AMRPrivateSnapshot)
@property (nonatomic, readonly) NSInteger gamut;
@property (nullable, nonatomic, readonly) FBSDisplayConfiguration *displayConfiguration;
@end
@interface NSObject (AMRCGImageBuilder)
- (nullable CGImageRef)buildCGImage CF_RETURNS_RETAINED;
@end
@interface IOSurface (AMRPrivateSnapshot)
- (nullable NSObject *)CGImageBuilder;
@end
NS_ASSUME_NONNULL_END

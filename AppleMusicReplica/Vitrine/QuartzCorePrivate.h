#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>

NS_ASSUME_NONNULL_BEGIN

extern NSString * const kCAPackageTypeCAMLBundle;

extern NSString * const kCAFilterColorMonochrome;
extern NSString * const kCAFilterInputBias;
extern NSString * const kCAFilterInputAmount;
extern NSString * const kCAFilterInputColor;

@interface CAState : NSObject
@property (nullable, copy) NSString *name;
@end

@interface CALayer (AMRQuartzCorePrivate)
@property (nullable, copy) NSArray *states;
@end

@interface CAPackage : NSObject
@property (nullable, readonly) CALayer *rootLayer;
+ (nullable instancetype)packageWithContentsOfURL:(NSURL *)url
                                             type:(NSString *)type
                                          options:(nullable NSDictionary<NSString *, id> *)options
                                            error:(NSError * _Nullable * _Nullable)error;
@end

@interface CAStateController : NSObject
- (instancetype)initWithLayer:(CALayer *)layer;
- (nullable CAState *)stateOfLayer:(nullable CALayer *)layer;
- (void)setState:(nullable CAState *)state ofLayer:(nullable CALayer *)layer transitionSpeed:(float)transitionSpeed;
@end

@interface CAFilter : NSObject
- (instancetype)initWithType:(NSString *)type;
@end

@interface CABackdropLayer : CALayer
@property (copy) NSString *groupName;
@property BOOL captureOnly;
@end

extern NSString * const kCASnapshotContextId;
extern NSString * const kCASnapshotDestination;
extern NSString * const kCASnapshotDisplayName;
extern NSString * const kCASnapshotEnforceSecureMode;
extern NSString * const kCASnapshotLayerId;
extern NSString * const kCASnapshotMode;
extern NSString * const kCASnapshotModeLayer;
extern NSString * const kCASnapshotTransform;
extern NSString * const kCASnapshotWantsHDR;
extern BOOL CARenderServerSnapshot(mach_port_t port, NSDictionary *options);

@interface CAContext : NSObject
@property (readonly) uint32_t contextId;
@end

@interface CALayer (AMRQuartzCorePrivateContext)
@property (nullable, readonly) CAContext *context;
@end

NS_ASSUME_NONNULL_END

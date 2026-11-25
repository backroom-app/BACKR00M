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
- (nullable CAState *)stateWithName:(NSString *)name;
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
@property (copy) NSString *name;
@end

@interface CABackdropLayer : CALayer
@property (copy) NSString *groupName;
@property BOOL captureOnly;
@property CGFloat scale;
@property BOOL allowsInPlaceFiltering;
@end

extern NSString * const kCAFilterVariableBlur;
extern NSString * const kCAFilterVibrantColorMatrix;

typedef struct CAColorMatrix {
    float m11, m12, m13, m14, m15;
    float m21, m22, m23, m24, m25;
    float m31, m32, m33, m34, m35;
    float m41, m42, m43, m44, m45;
} CAColorMatrix;

extern CAColorMatrix CAColorMatrixMakeSaturation(float saturation);
extern CAColorMatrix CAColorMatrixConcat(CAColorMatrix a, CAColorMatrix b);

@interface NSValue (AMRCAColorMatrix)
+ (NSValue *)valueWithCAColorMatrix:(CAColorMatrix)matrix;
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

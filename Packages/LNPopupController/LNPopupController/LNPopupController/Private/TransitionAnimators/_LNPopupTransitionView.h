//
//  _LNPopupTransitionView.h
//  LNPopupController
//
//  Created by Léo Natan on 2025-03-23.
//  Copyright © 2015-2025 Léo Natan. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <LNPopupController/UIViewController+LNPopupSupport.h>

NS_ASSUME_NONNULL_BEGIN

@interface _LNPopupTransitionView : UIView <LNPopupTransitionView>

+ (instancetype)transitionViewWithSourceView:(UIView*)sourceView;
+ (instancetype)transitionViewWithSourceLayer:(CALayer*)sourceLayer;

- (instancetype)initWithSourceView:(UIView*)sourceView;
- (instancetype)initWithSourceLayer:(CALayer*)sourceLayer;

- (void)setTargetFrameUpdatingTransform:(CGRect)targetFrame;

/// AMR debug: portal/container geometry as the screen shows it this frame.
- (NSString*)amrPortalInfo;

/// AMR: opaque backing so the art's shadow stays full strength. Art flight only: on the bar and
/// Now Playing portals it draws a black slab (the black music bar on close).
- (void)amrSetOpaqueBacking;

/// AMR: the animated cover on the flying art, under the thumbnail (set by the animator).
@property (nonatomic, strong, nullable) UIView* amrOverlayView;
- (void)amrSetPortalHidden:(BOOL)hidden;
/// AMR: the source is drawn ONLY by this portal (other portals, e.g. Now Playing's UI copy, skip it).
- (void)amrSetHidesSourceInOtherPortals:(BOOL)hides;
/// AMR: whether the source view stops drawing in place while this portal exists.
- (void)amrSetHidesSource:(BOOL)hides;

/// AMR (round 27): takes this transition view out of the picture as a MIRROR.
///
/// The wrapper is a live `_UIPortalView` of `sourceView` with `hidesSourceView`
/// ON, so suppressing it is a two-step operation and the order matters: the
/// source has to be given back its own drawing first, otherwise hiding the
/// mirror would leave the real view rendering nothing at all.
- (void)ln_amrBypassMirror;

@property (nonatomic, strong) CALayer* sourceLayer;
@property (nonatomic, strong, readonly) UIView* sourceView;

@property (nonatomic, copy) NSShadow* shadow;
@property (nonatomic, assign) CGFloat cornerRadius;
@property (nonatomic, assign) BOOL layerAlwaysMasksToBounds;

@property (nonatomic, assign) BOOL matchesAlpha;
@property (nonatomic, assign) BOOL matchesTransform;
@property (nonatomic, assign) BOOL matchesPosition;
@property (nonatomic, assign) BOOL allowsEffects;

@property (nonatomic, assign) CGAffineTransform sourceViewTransform;

@end

NS_ASSUME_NONNULL_END

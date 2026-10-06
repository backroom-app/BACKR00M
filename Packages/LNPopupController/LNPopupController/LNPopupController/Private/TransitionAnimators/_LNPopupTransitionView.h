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

//
//  LNPopupContentView+Private.h
//  LNPopupController
//
//  Created by Léo Natan on 2020-08-04.
//  Copyright © 2015-2025 Léo Natan. All rights reserved.
//

#import <LNPopupController/LNPopupContentView.h>
#import <LNPopupController/LNPopupBarAppearance.h>
#import "UIView+LNPopupSupportPrivate.h"

#if !TARGET_OS_MACCATALYST
@interface _LNPopupContentViewLayoutController : UINavigationController @end
#endif

@interface LNPopupContentView ()

+ (LNPopupViewCorners)cornersForContentView:(LNPopupContentView*)contentView;

- (instancetype)initWithFrame:(CGRect)frame;

@property (nonatomic, strong, readwrite) LNPopupInteractionPanGestureRecognizer* popupInteractionGestureRecognizer;
@property (nonatomic, strong, readwrite) LNPopupCloseButton* popupCloseButton;
@property (nonatomic, strong) UIVisualEffectView* effectView;
@property (nonatomic, strong, readonly) UIView* contentView;
#if !TARGET_OS_MACCATALYST
@property (nonatomic, strong, readonly, getter=_layoutController) UINavigationController* layoutController;
#endif

- (UIVisualEffect*)_currentEffect;

@property (nonatomic, weak) UIViewController* currentPopupContentViewController;

@property (nonatomic, strong) UIView* transitionView;
/// AMR: a full-bleed flight carries the flying background inside this view, from the bar's
/// thumbnail out; it must not be cut to the sheet's (initially 0-tall) frame meanwhile.
@property (nonatomic) BOOL amrUnclipped;

- (void)_applyBackgroundEffectWithContentViewController:(UIViewController*)vc popupBar:(LNPopupBar*)popupBar;

- (void)_repositionPopupCloseButton;
- (void)_repositionPopupCloseButtonAnimated:(BOOL)animated;

@property (nonatomic, getter=_applyScreenCorners, setter=_setApplyScreenCorners:) BOOL applyScreenCorners;

/// AMR (round 13): app-driven uniform morph radius for the strip's glass
/// mask — the single radius shared by pane, blur, and mask.
/// AMR (round 26): pass -1 to disable the strip's own rounding ENTIRELY (morph
/// radius and screen corners alike) — the app's shared glass pane then owns the
/// only silhouette, so the strip cannot crop the pane with a second radius.
- (void)ln_amrSetGlassCornerRadius:(CGFloat)radius;

@end

@interface _LNPopupTransitionCoordinator : NSObject <UIViewControllerTransitionCoordinator> @end

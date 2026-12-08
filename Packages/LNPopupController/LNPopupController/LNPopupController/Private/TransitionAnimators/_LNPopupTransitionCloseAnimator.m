//
//  _LNPopupTransitionCloseAnimator.m
//  LNPopupController
//
//  Created by Léo Natan on 2025-03-24.
//  Copyright © 2015-2025 Léo Natan. All rights reserved.
//

#import "_LNPopupTransitionCloseAnimator.h"
#import "_AMRFlightCoverHook.h"
#import "UIViewController+LNPopupSupportPrivate.h"

@implementation _LNPopupTransitionCloseAnimator
{
	BOOL _wasGlass;
}

- (instancetype)initWithTransitionView:(_LNPopupTransitionView *)transitionView userView:(UIView *)view popupBar:(LNPopupBar *)popupBar popupContentView:(LNPopupContentView *)popupContentView currentContentController:(UIViewController *)currentContentController containerController:(UIViewController *)containerController
{
	BOOL isAutomatic = NO;
	LNPopupInteractionStyle resolvedStyle = _LNPopupResolveInteractionStyleFromInteractionStyle(containerController.popupInteractionStyle, containerController.popupPresentationState, &isAutomatic);
	self = [super initWithTransitionView:transitionView userView:view popupBar:popupBar popupContentView:popupContentView effectiveInteractionStyle:isAutomatic ? LNPopupInteractionStyleAutomatic : resolvedStyle allowContentTransition:YES];
	
	if(self)
	{
		self.currentContentController = currentContentController;
		self.containerController = containerController;
	}
	
	return self;
}

- (CGRect)sourceFrame
{
	return AMRZoomedArtFrame([self.popupContentView.window.layer convertRect:self.transitionView.sourceLayer.bounds fromLayer:self.transitionView.sourceLayer]);
}

- (CGRect)targetFrame
{
	return [self.popupBar.imageView.window convertRect:self.popupBar.imageView.bounds fromView:self.popupBar.imageView];
}

- (CGFloat)sourceImageAlpha
{
	return 1.0;
}

- (CGFloat)targetImageAlpha
{
	return self.popupBarImageAlphaBeforeAnimation;
}

- (CGFloat)scaledBarImageViewCornerRadius
{
	if(self.amrFullBleed)
	{
		// Matches the uniform width-based scale of the full-bleed piece.
		return self.popupBar.imageView.cornerRadius * self.sourceFrame.size.width / self.popupBar.imageView.bounds.size.width;
	}
	return MAX(self.popupBar.imageView.cornerRadius * self.sourceFrame.size.width / self.popupBar.imageView.bounds.size.width, self.popupBar.imageView.cornerRadius * self.sourceFrame.size.height / self.popupBar.imageView.bounds.size.height);
}

- (NSShadow *)scaledBarImageViewShadow
{
	NSShadow* scaled = self.popupBar.imageView.shadow.copy;
	scaled.shadowBlurRadius = scaled.shadowBlurRadius * self.sourceFrame.size.width / self.popupBar.imageView.bounds.size.width;
	return scaled;
}

- (LNPopupPresentationState)targetState
{
	return LNPopupPresentationStateBarPresented;
}

- (UIVisualEffect *)sourceContentTransitionEffect
{
	return self.popupContentView._currentEffect;
}

- (UIVisualEffect *)targetContentTransitionEffect
{
	return self.popupBarEffect;
}

- (CGRect)sourceContentFrame
{
	return [self.popupContentView.superview convertRect:self.popupContentView.bounds fromView:self.popupContentView];
}

- (CGRect)targetContentFrame
{
	return [self.popupContentView.superview convertRect:self.popupBar.contentView.bounds fromView:self.popupBar.contentView];
}

- (LNPopupViewCorners)sourceContentCornerRadius
{
	return [LNPopupContentView cornersForContentView:self.popupContentView];
}

- (LNPopupViewCorners)targetContentCornerRadius
{
	return self.popupBar.contentView.effectView.corners;
}

- (CGFloat)sourceContentAlpha
{
	return 1.0;
}

- (CGFloat)targetContentAlpha
{
	return 0.0;
}

- (void)beforeAnyAnimation
{
	[super beforeAnyAnimation];
	
	self.crossfadeView.alpha = 0.0;
	self.crossfadeView.cornerRadius = self.transitionView.cornerRadius;
	
	self.popupBarTransitionView.alpha = 0.0;
}

- (void)performAdditionalAnimations
{
	[super performAdditionalAnimations];
	
	// With the content transition, the base animator moves the art on the glass's springs.
	if(self.wantsContentTransition == NO)
	{
		[self.transitionView setTargetFrameUpdatingTransform:self.targetFrame];
	}
	self.crossfadeView.cornerRadius = self.popupBar.imageView.cornerRadius;
	// AMR: the thumbnail <-> art crossfade runs the WHOLE flight (it used to finish in the first
	// 10-15%). Linear keyframe on the animator's own clock; relative times are in u.
	if(self.amrFullBleed)
	{
		// Full-bleed, on the same spring as everything else: the static square appears (no fade)
		// as the piece reaches the bar, and the UI fades out as it settles onto the bar.
		UIView* xf = self.crossfadeView;
		// The WHOLE sheet, not just its UI: the sheet sits on top of the box in full-bleed, and with
		// only the UI faded its opaque backing stayed over the landing box: the owner's "black at the
		// end" (log Nov 10 2026: cv op 0.94->0 while pcv a=1.00 at the bar's y).
		UIView* ui = self.popupContentView;
		[UIView animateKeyframesWithDuration:0.0 delay:0.0 options:0 animations:^{
			[UIView addKeyframeWithRelativeStartTime:0.90 relativeDuration:0.005 animations:^{ xf.alpha = 1.0; }];
			// 0-30%, not 70-95%: log Nov 10 2026, the sheet was still 75%->27% visible while the box sat
			// near the bar (0.31-0.46s); Apple's UI is gone ~4 frames after release (owner's recording).
			[UIView addKeyframeWithRelativeStartTime:0.0 relativeDuration:0.30 animations:^{ ui.alpha = 0.0; }];
		} completion:nil];
	}
	else
	{
		[UIView animateKeyframesWithDuration:0.0 delay:0.0 options:UIViewKeyframeAnimationOptionCalculationModeLinear animations:^{
			[UIView addKeyframeWithRelativeStartTime:0.0 relativeDuration:1.0 animations:^{ self.crossfadeView.alpha = 1.0; }];
		} completion:nil];
	}
	
	if(self.popupContentView._currentEffect.ln_isGlass)
	{
		_wasGlass = YES;
	}
}

- (void)performAdditionalDelayed015Animations
{
	[super performAdditionalDelayed015Animations];
	
	self.popupBarTransitionView.alpha = 1.0;
	// Full-bleed: the UI stays on top of the flying background longer (faded in the second half).
	if(self.amrFullBleed == NO) { self.contentViewTransitionView.alpha = 0.0; }
}

- (void)performAdditional04Delayed015Animations
{
	[super performAdditional04Delayed015Animations];
	
	// AMR (owner spec Q13/Q14, invariant 5): the NP UI and the background
	// blur are ONE connected layer that SLIDES down — they must never fade.
	// The framework's mid-dismissal content fade (whole content view to 0
	// at 15–55%) is removed; the blur's own opacity curve (Q36) and the
	// glass's discrete switch are the only opacity changes.
}

- (void)performAdditionalCompletion
{
	[super performAdditionalCompletion];
	
	if(self.wantsContentTransition == NO)
	{
		self.popupContentView.alpha = 1.0;
		self.currentContentController.view.alpha = 1.0;
		if(_wasGlass)
		{
			self.popupContentView.effectView.layer.superlayer.opacity = 1.0;
		}
	}
}

@end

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
		// Full-bleed: the thumbnail comes in only as the piece lands in the bar (wall clock).
		// No fade (owner): it simply appears where the fade used to start.
		UIView* xf = self.crossfadeView;
		dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.26 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
			[UIView performWithoutAnimation:^{ xf.alpha = 1.0; }];
		});
	}
	else
	{
		[UIView animateKeyframesWithDuration:0.0 delay:0.0 options:UIViewKeyframeAnimationOptionCalculationModeLinear animations:^{
			[UIView addKeyframeWithRelativeStartTime:0.0 relativeDuration:1.0 animations:^{ self.crossfadeView.alpha = 1.0; }];
		} completion:nil];
	}
	
	if(self.amrFullBleed) { [self performAdditionalAnimations_amrFullBleedUIFade]; }
	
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

- (void)performAdditionalAnimations_amrFullBleedUIFade
{
	// Full-bleed: the UI stays on top of the flying background until the box is nearly in the
	// bar (springs settle ~0.40s), then fades. Wall clock: the main spring's progress is
	// front-loaded, so a delayFactor fade ran far too early.
	UIView* npc = self.popupContentView.contentView;   // the real UI (the copy is hidden)
	dispatch_async(dispatch_get_main_queue(), ^{
		[UIView animateWithDuration:0.12 delay:0.26 options:UIViewAnimationOptionCurveEaseIn animations:^{ npc.alpha = 0.0; } completion:nil];
	});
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

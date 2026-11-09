//
//  _LNPopupTransitionOpenAnimator.m
//  LNPopupController
//
//  Created by Léo Natan on 2025-03-24.
//  Copyright © 2015-2025 Léo Natan. All rights reserved.
//

#import "_LNPopupTransitionOpenAnimator.h"
#import "_AMRFlightCoverHook.h"
#import <objc/runtime.h>

@implementation _LNPopupTransitionOpenAnimator

- (CGRect)sourceFrame
{
	return [self.popupBar.imageView.window convertRect:self.popupBar.imageView.bounds fromView:self.popupBar.imageView];
}

- (CGRect)targetFrame
{
	return AMRZoomedArtFrame([self.popupContentView.window.layer convertRect:self.transitionView.sourceLayer.bounds fromLayer:self.transitionView.sourceLayer]);
}

- (CGFloat)sourceImageAlpha
{
	return self.popupBarImageAlphaBeforeAnimation;
}

- (CGFloat)targetImageAlpha
{
	return 1.0;
}

- (UIVisualEffect *)sourceContentTransitionEffect
{
	return self.popupBarEffect;
}

- (UIVisualEffect *)targetContentTransitionEffect
{
	return self.popupContentView._currentEffect;
}

- (CGRect)sourceContentFrame
{
	return [self.popupContentView.superview convertRect:self.popupBar.contentView.bounds fromView:self.popupBar.contentView];
}

- (CGRect)targetContentFrame
{
	return [self.popupContentView.superview convertRect:self.popupContentView.bounds fromView:self.popupContentView];
}

- (LNPopupViewCorners)sourceContentCornerRadius
{
	return self.popupBar.contentView.effectView.corners;
}

- (LNPopupViewCorners)targetContentCornerRadius
{
	return [LNPopupContentView cornersForContentView:self.popupContentView];
}

- (CGFloat)sourceContentAlpha
{
	return 0.0;
}

- (CGFloat)targetContentAlpha
{
	return 1.0;
}

- (CGAffineTransform)transform
{
	CGFloat ratioX = self.sourceFrame.size.width / self.targetFrame.size.width;
	CGFloat ratioY = self.sourceFrame.size.height / self.targetFrame.size.height;
	if(self.amrFullBleed)
	{
		// Aspect-fill into the square thumb, cropping only the bottom (never the video's top).
		return AMRTopFill(self.targetFrame.size, self.sourceFrame.size);
	}
	return CGAffineTransformMakeScale(ratioX, ratioY);
}

- (CGFloat)scaledBarImageViewCornerRadius
{
	return self.popupBar.imageView.cornerRadius * self.targetFrame.size.width / self.popupBar.imageView.bounds.size.width;
}

- (NSShadow *)scaledBarImageViewShadow
{
	NSShadow* scaled = self.popupBar.imageView.shadow.copy;
	scaled.shadowBlurRadius = scaled.shadowBlurRadius * self.targetFrame.size.width / self.popupBar.imageView.bounds.size.width;
	return scaled;
}

- (LNPopupPresentationState)targetState
{
	return LNPopupPresentationStateOpen;
}

- (void)beforeAnyAnimation
{
	[super beforeAnyAnimation];
	
	self.crossfadeView.alpha = 1.0;
	self.crossfadeView.cornerRadius = self.popupBar.imageView.cornerRadius;
}

- (void)performBeforeAdditionalAnimations
{
	[super performBeforeAdditionalAnimations];
	
	self.transitionView.sourceViewTransform = self.transform;
}

- (void)performAdditionalAnimations
{
	[super performAdditionalAnimations];
	
	if(self.amrFullBleed)
	{
		// Owner's trace of Apple's tall-art open (np-trace-hd (4).json f44-50): the art sits inside the
		// glass with an inset that closes to 0 at full screen (~9pt * (1 - box/screen)); it turns from
		// the square thumb into a tall piece by the time the box is ~100pt tall (f46: 54x84), then grows
		// with the box (f47 153x309, f50 270x574). Box height is linear in the spring's progress u.
		_LNPopupTransitionView* tv = self.transitionView;
		CGRect target = self.amrArtTarget;
		CGFloat H = self.targetContentFrame.size.height, barH = self.sourceContentFrame.size.height;
		CGFloat u1 = MAX(0.01, MIN(0.3, (100.0 - barH) / (H - barH)));
		CGFloat i1 = 9.0 * (1.0 - 100.0 / H);
		CGFloat h1 = 100.0 - 2 * i1;
		CGRect k1 = CGRectMake(i1, i1, h1 * 0.64, h1);
		CGSize content = target.size;
		[UIView animateKeyframesWithDuration:0.0 delay:0.0 options:UIViewKeyframeAnimationOptionCalculationModeLinear animations:^{
			[UIView addKeyframeWithRelativeStartTime:0.0 relativeDuration:u1 animations:^{
				tv.frame = k1;
				tv.sourceViewTransform = AMRTopFill(content, k1.size);
			}];
			[UIView addKeyframeWithRelativeStartTime:u1 relativeDuration:1.0 - u1 animations:^{
				tv.frame = target;
				tv.sourceViewTransform = CGAffineTransformIdentity;
			}];
		} completion:nil];
	}
	else
	{
		self.transitionView.frame = self.targetFrame;
		self.transitionView.sourceViewTransform = CGAffineTransformIdentity;
	}
	self.crossfadeView.cornerRadius = self.transitionView.cornerRadius;
	// AMR: the thumbnail <-> art crossfade runs the WHOLE flight (it used to finish in the first
	// 10-15%). Linear keyframe on the animator's own clock; relative times are in u.
	if(self.amrFullBleed)
	{
		// Full-bleed: the thumbnail is a centred square over the background and leaves early
		// (wall clock: the spring's progress is front-loaded), so it never reads as over the UI.
		self.crossfadeView.frame = AMRTopSquare(self.amrArtTarget.size);
		// No fade (owner): it simply goes when the flight starts.
		[UIView performWithoutAnimation:^{ self.crossfadeView.alpha = 0.0; }];
	}
	else
	{
		[UIView animateKeyframesWithDuration:0.0 delay:0.0 options:UIViewKeyframeAnimationOptionCalculationModeLinear animations:^{
			[UIView addKeyframeWithRelativeStartTime:0.0 relativeDuration:1.0 animations:^{ self.crossfadeView.alpha = 0.0; }];
		} completion:nil];
	}
	
	// AMR TEST 1j: Apple's box fill follows ~u^2 (fitted to the owner's recording). Keyframes inside
	// the animator run on its own curve, so relative times here are in u. Same clock as the box.
	UIView* npc = self.contentViewTransitionView;
	CGFloat target = self.targetContentAlpha;
	if(self.amrFullBleed)
	{
		// Full-bleed: the real UI is shown (the copy is hidden), at full opacity: any group
		// opacity would flatten its additive controls to plain. The rising sheet reveals it.
		return;
	}
	[UIView animateKeyframesWithDuration:0.0 delay:0.0 options:0 animations:^{
		[UIView addKeyframeWithRelativeStartTime:0.0 relativeDuration:0.25 animations:^{ npc.alpha = target * 0.0625; }];
		[UIView addKeyframeWithRelativeStartTime:0.25 relativeDuration:0.25 animations:^{ npc.alpha = target * 0.25; }];
		[UIView addKeyframeWithRelativeStartTime:0.5 relativeDuration:0.25 animations:^{ npc.alpha = target * 0.5625; }];
		[UIView addKeyframeWithRelativeStartTime:0.75 relativeDuration:0.25 animations:^{ npc.alpha = target; }];
	} completion:nil];
}

- (void)performAdditional01Animations
{
	[super performAdditional01Animations];
	
	self.popupBarTransitionView.alpha = 0.0;
}

@end

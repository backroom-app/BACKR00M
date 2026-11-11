//
//  _LNPopupTransitionAnimatorOpen.mm
//  LNPopupController
//
//  Created by Léo Natan on 2025-03-24.
//  Copyright © 2015-2025 Léo Natan. All rights reserved.
//

#import "_LNPopupTransitionAnimator.h"
#import "LNPopupBar+Private.h"
#import <LNPopupController/UIViewController+LNPopupSupport.h>
#import <objc/runtime.h>
#import "LNPopupContentView+Private.h"
#import "LNPopupControllerImpl.h"
#import "_AMRFlightCoverHook.h"

static const void* _LNPopupOpenCloseTransitionViewKey = &_LNPopupOpenCloseTransitionViewKey;

// AMR TEST 1 (2026-11-02): per-frame geometry log of the framework content
// transition, so it can be compared with the owner's trace of Apple's. Window
// points, presentation layers, one line per display frame, appended to
// Documents/amr-tx.log (pull with devicectl). Debug instrumentation only.
static void AMRTxWrite(NSString* line)
{
#if DEBUG
	NSString* dir = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
	NSString* path = [dir stringByAppendingPathComponent:@"amr-tx.log"];
	NSData* data = [[line stringByAppendingString:@"\n"] dataUsingEncoding:NSUTF8StringEncoding];
	NSFileHandle* h = [NSFileHandle fileHandleForWritingAtPath:path];
	if(h == nil) { [data writeToFile:path atomically:YES]; return; }
	[h seekToEndOfFile];
	[h writeData:data];
	[h closeFile];
#endif
}

static NSString* AMRTxRect(CGRect r)
{
	if(CGRectIsNull(r)) { return @"-"; }
	return [NSString stringWithFormat:@"%.2f,%.2f,%.2f,%.2f", r.origin.x, r.origin.y, r.size.width, r.size.height];
}

static CGRect AMRTxFrame(UIView* v)
{
	if(v == nil || v.window == nil) { return CGRectNull; }
	CALayer* l = v.layer.presentationLayer ?: v.layer;
	return [l convertRect:l.bounds toLayer:v.window.layer];
}

static CGFloat AMRTxAlpha(UIView* v)
{
	if(v == nil) { return -1; }
	CALayer* l = v.layer.presentationLayer ?: v.layer;
	return l.opacity;
}

// Corner radius as animated: LNPopup drives the layer's private per-corner
// "cornerRadii" (4 x CGSize); fall back to cornerRadius. Debug only.
static CGFloat AMRTxRadius(CALayer* l)
{
	if(l == nil) { return -1; }
	id v = nil;
	@try { v = [l valueForKey:@"cornerRadii"]; } @catch(NSException* e) { v = nil; }
	if([v isKindOfClass:NSValue.class])
	{
		CGSize a[4] = {};
		[(NSValue*)v getValue:a size:sizeof(a)];
		return MIN(MIN(a[0].width, a[1].width), MIN(a[2].width, a[3].width));
	}
	return l.cornerRadius;
}

@interface _AMRTxLog : NSObject
@property (nonatomic, weak) _LNPopupTransitionAnimator* owner;
@property (nonatomic, strong) CADisplayLink* link;
@property (nonatomic) CFTimeInterval t0;
@end

@implementation _AMRTxLog
- (void)tick:(CADisplayLink*)link
{
	_LNPopupTransitionAnimator* o = self.owner;
	if(o == nil) { [link invalidate]; return; }
	UIView* fx = o.contentTransitionEffectView;
	CALayer* fxl = fx.layer.presentationLayer ?: fx.layer;
	if(o.amrFullBleed)
	{
		// Real-UI visibility during a full-bleed flight (why doesn't it show?).
		LNPopupContentView* pcv = o.popupContentView;
		UIView* cv = pcv.contentView;
		UIView* host = pcv.currentPopupContentViewController.view;
		CALayer* hp = host.layer.presentationLayer ?: host.layer;
		NSArray* subs = pcv.superview.subviews;
		AMRTxWrite([NSString stringWithFormat:@"TXUI t=%.4f pcv hid=%d a=%.2f op=%.2f mask=%d clip=%d | cv hid=%d lhid=%d a=%.2f op=%.2f mask=%d | host hid=%d a=%.2f op=%.2f mask=%d frame=%@ win=%@ | z pcv=%lu wrap=%lu of %lu | copy hid=%d",
			CACurrentMediaTime() - self.t0,
			pcv.hidden, pcv.alpha, (pcv.layer.presentationLayer ?: pcv.layer).opacity, pcv.layer.mask != nil, pcv.layer.masksToBounds,
			cv.hidden, cv.layer.hidden, cv.alpha, (cv.layer.presentationLayer ?: cv.layer).opacity, cv.layer.mask != nil,
			host.hidden, host.alpha, hp.opacity, host.layer.mask != nil, AMRTxRect(hp.frame), AMRTxRect(AMRTxFrame(host)),
			(unsigned long)[subs indexOfObject:pcv], (unsigned long)[subs indexOfObject:o.contentTransitionWrapperView], (unsigned long)subs.count,
			o.contentViewTransitionView.hidden]);
	}
	AMRTxWrite([NSString stringWithFormat:@"TX t=%.4f box=%@ r=%.2f art=%@ a=%.2f xfade=%.2f barc=%@ a=%.2f npc=%.2f sheet=%@ bar=%@ a=%.2f portal=%@",
				CACurrentMediaTime() - self.t0,
				AMRTxRect(AMRTxFrame(o.contentTransitionWrapperView)), fx ? AMRTxRadius(fxl) : -1,
				AMRTxRect(AMRTxFrame(o.transitionView)), AMRTxAlpha(o.transitionView), AMRTxAlpha(o.crossfadeView),
				AMRTxRect(AMRTxFrame(o.popupBarTransitionView)), AMRTxAlpha(o.popupBarTransitionView),
				AMRTxAlpha(o.contentViewTransitionView),
				AMRTxRect(AMRTxFrame(o.popupContentView)),
				AMRTxRect(AMRTxFrame(o.popupBar)), AMRTxAlpha(o.popupBar),
				[o.transitionView respondsToSelector:@selector(amrPortalInfo)] ? [(id)o.transitionView amrPortalInfo] : @"-"]);
}
@end

// AMR: Apple's Now Playing turns allowsDisplayCompositing OFF on the backdrop renderer's Metal layer
// (MediaCoreUI 0x2e0d68); the SwiftUI wrapper we host turns it ON. On, the layer can go straight to the
// display and is drawn darker than its own mirror: measured, the blur was ~10 levels brighter in flight
// than at rest, so every see-through control over it "changed transparency" on landing.
// AMR (Nov 10 2026): the per-flight walk below can't reach a backdrop that doesn't exist yet. On the
// first open after launch it is built DURING the flight (log: metal=0 on that open), with compositing
// on, so the see-through time labels blinked at landing. Every CAMetalLayer now starts with it off
// and can't be turned back on; off only means normal compositing for the app's other Metal views.
static void (*AMROrigSetADC)(id, SEL, BOOL);
static id (*AMROrigMetalInit)(id, SEL);
static void AMRSetADC(id self, SEL _cmd, BOOL on) { AMROrigSetADC(self, _cmd, NO); }
static id AMRMetalInit(id self, SEL _cmd)
{
	id layer = AMROrigMetalInit(self, _cmd);
	if(layer && AMROrigSetADC) { AMROrigSetADC(layer, @selector(setAllowsDisplayCompositing:), NO); }
	return layer;
}
__attribute__((constructor)) static void AMRInstallMetalCompositingOff(void)
{
	Class cls = NSClassFromString(@"CAMetalLayer");
	SEL setSel = @selector(setAllowsDisplayCompositing:);
	Method set = cls ? class_getInstanceMethod(cls, setSel) : NULL;
	Method init = cls ? class_getInstanceMethod(cls, @selector(init)) : NULL;
	if(set == NULL || init == NULL) { return; }   // property gone on this OS: the flight walk still runs
	AMROrigSetADC = (void (*)(id, SEL, BOOL))method_getImplementation(set);
	AMROrigMetalInit = (id (*)(id, SEL))method_getImplementation(init);
	// replace, not exchange: CAMetalLayer may inherit -init from CALayer, which must stay untouched.
	class_replaceMethod(cls, setSel, (IMP)AMRSetADC, method_getTypeEncoding(set));
	class_replaceMethod(cls, @selector(init), (IMP)AMRMetalInit, method_getTypeEncoding(init));
}

/// Returns how many Metal layers it found; `*switched` counts the ones that were still ON.
static NSUInteger AMRDisableDisplayCompositing(CALayer* layer, NSUInteger* switched)
{
	NSUInteger found = 0;
	if([layer isKindOfClass:NSClassFromString(@"CAMetalLayer")])
	{
		found = 1;
		@try {
			if([[layer valueForKey:@"allowsDisplayCompositing"] boolValue]) { (*switched)++; }
			[layer setValue:@NO forKey:@"allowsDisplayCompositing"];
		} @catch(NSException* e) {}
	}
	for(CALayer* sub in layer.sublayers) { found += AMRDisableDisplayCompositing(sub, switched); }
	return found;
}

@implementation _LNPopupTransitionAnimator
{
	CGFloat _alphaBefore;
	_AMRTxLog* _amrTxLog;
	NSTimeInterval _amrFlightDuration;
	id _amrPump;
	BOOL _amrFullBleed;
	CGRect _amrArtTarget;
	BOOL _amrEndedOpen;
}

- (BOOL)amrFullBleed { return _amrFullBleed; }
- (CGRect)amrArtTarget { return _amrArtTarget; }

- (NSTimeInterval)amrFlightDuration
{
	return _amrFlightDuration;
}

// AMR TEST 1k (owner): the art shadow moves WITH the art for the whole flight instead of
// popping in when the open lands. Same values as the in-view SwiftUI shadow (black, radius 30,
// y 10; 0.4 playing / 0.2 paused — told apart by the art slot size, 342 vs 249pt). Quick fade
// in over the first 15% of an open and out over the last 15% of a close, so it never sits on
// the music bar.
- (void)amrRunArtShadowOpening:(BOOL)opening
{
	_LNPopupTransitionView* tv = self.transitionView;
	if(tv == nil || _amrFullBleed) { return; }   // the full-screen background casts no art shadow
	CGRect art = opening ? self.targetFrame : self.sourceFrame;
	// Same rule as the in-view shadow (isPlaying ? 0.4 : 0.2), read from the player itself.
	id<AMRFlightCoverHook> amrState = _AMRFlightCover();
	BOOL playing = [amrState respondsToSelector:@selector(isPlayingNow)] ? [amrState isPlayingNow] : art.size.width > 300;
	float s = playing ? 0.4f : 0.1f;
	NSShadow* sh = [NSShadow new];
	// The view re-derives shadowOpacity from the colour alpha on every trait change (e.g. when
	// it joins the window), so the alpha must BE the strength — alpha 1 flashed 100% at the end.
	sh.shadowColor = [UIColor colorWithWhite:0 alpha:s];
	// The in-view shadow sits UNDER the art's play-zoom, so while playing its radius and offset
	// are scaled by the zoom too (30 -> 41, 10 -> 13.7), not just the box.
	CGFloat z = art.size.width > 300 ? 342.0 / 249.33 : 1.0;
	// Paused is Apple's tight shadow, not a weaker copy of the playing one (see NowPlayingView).
	sh.shadowBlurRadius = playing ? 30 * z : 6;
	sh.shadowOffset = CGSizeMake(0, playing ? 10 * z : 5);
	tv.shadow = sh;
	NSTimeInterval d = _amrFlightDuration > 0 && isfinite(_amrFlightDuration) ? _amrFlightDuration : 0.5;
	CAKeyframeAnimation* a = [CAKeyframeAnimation animationWithKeyPath:@"shadowOpacity"];
	a.values = opening ? @[@0, @(s), @(s)] : @[@(s), @(s), @0];
	a.keyTimes = opening ? @[@0, @0.15, @1] : @[@0, @0.85, @1];
	a.duration = d;
	a.fillMode = kCAFillModeForwards;
	a.removedOnCompletion = NO;   // hold the end value until the view is removed
	tv.layer.shadowOpacity = opening ? s : 0;
	[tv.layer addAnimation:a forKey:@"amr.artShadow"];
}

- (instancetype)initWithTransitionView:(_LNPopupTransitionView *)transitionView userView:(UIView *)view popupBar:(LNPopupBar *)popupBar popupContentView:(LNPopupContentView *)popupContentView effectiveInteractionStyle:(LNPopupInteractionStyle)interactionStyle allowContentTransition:(BOOL)allowContentTransition
{
	self = [super init];
	
	if(self)
	{
		AMRTxWrite([NSString stringWithFormat:@"TX init userView=%@ transitionView=%@ customBar=%d imageHidden=%d contentTransition=%d", view == nil ? @"nil" : NSStringFromClass(view.class), transitionView == nil ? @"nil" : @"yes", popupBar.customBarViewController != nil, popupBar.imageView.isHidden, allowContentTransition]);
		id<AMRFlightCoverHook> amrHook = _AMRFlightCover();
		// AMR: full-bleed (tall cover) flies too now — the tall view is the
		// transition target then, so it morphs to the bar like the square art.
		(void)amrHook;
		if(popupBar.customBarViewController != nil || popupBar.imageView.isHidden)
		{
			transitionView = nil;
			view = nil;
		}
		
		_transitionView = transitionView;
		_view = view;
		_popupBar = popupBar;
		_popupContentView = popupContentView;
		
		if(@available(iOS 26.0, *))
		{
			_wantsContentTransition = allowContentTransition && LNPopupEnvironmentHasGlass() && popupContentView.allowsContentTransition;
			
			if(_wantsContentTransition)
			{
				_contentViewTransitionView = [_LNPopupTransitionView transitionViewWithSourceView:popupContentView.contentView];
				_contentViewTransitionView.matchesAlpha = NO;
				// AMR TEST 1c: Apple's Now Playing UI is UNSCALED and rides the box's top-left
				// corner (left and up). Vanilla stretched it with the box width (straight up).
				_contentViewTransitionView.autoresizingMask = UIViewAutoresizingFlexibleRightMargin | UIViewAutoresizingFlexibleBottomMargin;
				
				_contentTransitionEffectView = [UIVisualEffectView new];
				_contentTransitionEffectView.frame = popupContentView.frame;
				[_contentTransitionEffectView.contentView addSubview:_contentViewTransitionView];
				_contentViewTransitionView.frame = self.popupContentView.currentPopupContentViewController.view.bounds;
				_contentTransitionEffectView.clipsToBounds = YES;
				_contentTransitionEffectView.layer.cornerCurve = kCACornerCurveCircular;
				// AMR TEST 1c/1d: on OPEN Apple's box is BLACK and the Now Playing content (blur
				// included) fades in over it. On CLOSE keep vanilla: the box must land INTO the
				// bar's glass (owner: with black, the glass only appeared after it ended).
				if(self.targetState == LNPopupPresentationStateOpen)
				{
					_contentTransitionEffectView.backgroundColor = UIColor.blackColor;
				}
				
				_popupBarTransitionView = [_LNPopupTransitionView transitionViewWithSourceView:popupBar.contentView];
				_popupBarTransitionView.matchesAlpha = NO;
				_popupBarTransitionView.allowsEffects = YES;
				_popupBarTransitionView.matchesPosition = NO;
				_popupBarTransitionView.frame = popupBar.contentView.frame;
				_popupBarTransitionView.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin | UIViewAutoresizingFlexibleBottomMargin;
				
				_contentTransitionWrapperView = [[UIView alloc] initWithFrame:popupContentView.frame];
				_contentTransitionEffectView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
				[_contentTransitionWrapperView addSubview:_contentTransitionEffectView];
				_contentTransitionEffectView.frame = _contentTransitionWrapperView.bounds;
				[_contentTransitionWrapperView addSubview:_popupBarTransitionView];
				
				self.popupContentView.transitionView = _contentTransitionWrapperView;
			}
		}
	}
	
	return self;
}

- (void)animateWithAnimator:(UIViewPropertyAnimator *)animator otherAnimations:(void (^)(void))otherAnimations
{
	_amrFlightDuration = animator.duration;
	BOOL amrCloseSprings = _wantsContentTransition && self.targetState == LNPopupPresentationStateBarPresented;
	//LNPopupUI support
	static SEL transitionWillBegin = NSSelectorFromString(@"_transitionWillBeginToState:");
	static SEL transitionDidEnd = NSSelectorFromString(@"_transitionDidEnd");
	
	[UIView performWithoutAnimation:^{
		[self.popupContentView layoutIfNeeded];
		if(self.transitionView == nil && self.view != nil)
		{
			_transitionView = [[_LNPopupTransitionView alloc] initWithSourceView:self.view];
		}
		id<AMRFlightCoverHook> amrFB = _AMRFlightCover();
		_amrFullBleed = _wantsContentTransition && _transitionView != nil && [amrFB respondsToSelector:@selector(isFullBleedNow)] && [amrFB isFullBleedNow];
		// Every flight, not only full-bleed: the square-cover open flies the same blur under the
		// same see-through controls, so it showed the same change at landing. The whole content tree
		// holds the backdrop in both layouts; the property sticks, so later walks are no-ops.
		// Tall-cover open: the box shows beside the narrow art for the first frames; Apple's shows
		// the cover's tinted blur there, ours showed black (owner: "a bunch of black on the right").
		if(_amrFullBleed && self.targetState == LNPopupPresentationStateOpen && [amrFB respondsToSelector:@selector(flightBoxColor)])
		{
			UIColor* boxColor = [amrFB flightBoxColor];
			if(boxColor != nil) { _contentTransitionEffectView.backgroundColor = boxColor; }
		}
		if(_wantsContentTransition)
		{
			NSUInteger switched = 0;
			NSUInteger found = AMRDisableDisplayCompositing(self.popupContentView.layer, &switched);
			AMRTxWrite([NSString stringWithFormat:@"TX compositing metal=%lu switchedOff=%lu open=%d", (unsigned long)found, (unsigned long)switched, self.targetState == LNPopupPresentationStateOpen]);
		}
		
		if(_wantsContentTransition)
		{
			_transitionView.matchesAlpha = NO;
			_transitionView.alpha = self.view.alpha;
			_alphaBefore = self.view.alpha;
			self.view.alpha = 0.0;
			
			_popupBarEffect = self.popupBar.contentView.effect;
			if(@available(iOS 26.0, *))
			{
				//We don't really want another glass here, but to have vibrancy in the labels and buttons, we need a visual effect view with a "clear" effect that still provides a vibrancy environment. So we strip a glass effect from all of its elements.
				self.popupBar.contentView.effectOverride = _LNPopupGlassWrapperEffect.vibrancyOnlyEffect;
			} else {
				abort();
			}
		}
		
		_popupBarImageAlphaBeforeAnimation = self.popupBar.imageView.alpha;
		
		if(_transitionView != nil)
		{
			self.popupBar.imageView.alpha = 0.0;
			
			UIImage* image;
			if(self.popupBar.swiftuiImageController != nil)
			{
				id contents = self.popupBar.swiftuiImageController.view.subviews.firstObject.layer.contents;
				if(contents != nil && CFGetTypeID((__bridge CFTypeRef)contents) == CGImageGetTypeID())
				{
					image = [[UIImage alloc] initWithCGImage:(__bridge CGImageRef)contents];
				}
				else
				{
					image = [[[UIGraphicsImageRenderer alloc] initWithSize:self.popupBar.imageView.bounds.size] imageWithActions:^(UIGraphicsImageRendererContext * _Nonnull rendererContext) {
						[self.popupBar.imageView drawViewHierarchyInRect:self.popupBar.imageView.bounds afterScreenUpdates:NO];
					}];
				}
			}
			else
			{
				image = self.popupBar.imageView.image;
			}
			
			_crossfadeView = [[LNPopupImageView alloc] initWithImage:image];
			_crossfadeView.contentMode = self.popupBar.imageView.contentMode;
			_crossfadeView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
			_crossfadeView.frame = _transitionView.bounds;
			[_transitionView addSubview:_crossfadeView];
			// Square art only. On a tall close the picture and its frame travel slightly different
			// paths, and this black backing showed beside and below it near the end (owner's
			// recording 22:19, frames 128-137: a hard-edged black slab right of the art).
			if(!_amrFullBleed) { [_transitionView amrSetOpaqueBacking]; }

			// AMR: the animated cover, as a plain layer whose contents are swapped every frame (a frozen
			// frame first), sized by the same autoresizing as the static art above. Its contents are
			// scaled by the render server against the animated bounds, so it grows with the box and
			// never jumps. (A player layer, or a transform on it, both snapped at the end.)
			// It stays opaque UNDER the thumbnail, and only the thumbnail fades: fading both showed the
			// black backing (log: on close the cover hit 0 with the thumbnail at 0.45, so 55% black).
			id<AMRFlightCoverHook> amrCover = _AMRFlightCover();
			UIImage* amrFrame = [amrCover respondsToSelector:@selector(coverFrameImage)] ? [amrCover coverFrameImage] : nil;
			if(!_amrFullBleed && amrFrame != nil && [_transitionView respondsToSelector:@selector(setAmrOverlayView:)])
			{
				UIView* frameView = [[UIView alloc] initWithFrame:_transitionView.bounds];
				frameView.layer.contents = (__bridge id)amrFrame.CGImage;
				frameView.layer.contentsGravity = kCAGravityResizeAspectFill;
				frameView.layer.cornerCurve = kCACornerCurveContinuous;
				frameView.layer.masksToBounds = YES;
				frameView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
				[_transitionView insertSubview:frameView belowSubview:_crossfadeView];
				((_LNPopupTransitionView*)_transitionView).amrOverlayView = frameView;
				[(_LNPopupTransitionView*)_transitionView amrSetPortalHidden:YES];
				if([amrCover respondsToSelector:@selector(startFramePumpOnLayer:)])
				{
					_amrPump = [amrCover startFramePumpOnLayer:frameView.layer];
				}
				AMRTxWrite([NSString stringWithFormat:@"TX pump=%d", _amrPump != nil]);
			}
			
			// Corners, declaratively: start at the bar thumb's real radius (open) or the art's 4% (close)
			// here, and animate to the other end in the animator block below.
			CGFloat amrOpenR = self.popupBar.imageView.cornerRadius;
			BOOL amrIsOpen = self.targetState == LNPopupPresentationStateOpen;
			// Full-bleed: the box rounds the full-screen end, the piece itself is square-cornered there.
			// Full-bleed close starts at the screen's corner radius (trace: 44 -> 13 as it shrinks).
			CGFloat amrStartR = amrIsOpen ? amrOpenR : (_amrFullBleed ? self.sourceContentCornerRadius.leftTop.width : 0.04 * self.sourceFrame.size.width);
			_transitionView.cornerRadius = amrStartR;
			_crossfadeView.cornerRadius = amrStartR;
			((_LNPopupTransitionView*)_transitionView).amrOverlayView.layer.cornerRadius = amrStartR;
			
			_transitionView.frame = self.sourceFrame;
			_transitionView.alpha = self.sourceImageAlpha;
		}
		
		if(_wantsContentTransition)
		{
			self.popupContentView.effectView.alpha = 0.0;
			_contentTransitionEffectView.effect = self.sourceContentTransitionEffect;
			// Close: anchor at the top edge, so center is the top and height grows down from it.
			if(amrCloseSprings) { _contentTransitionWrapperView.layer.anchorPoint = CGPointMake(0.5, 0.0); }
			_contentTransitionWrapperView.frame = self.sourceContentFrame;
			_contentTransitionEffectView.corners = self.sourceContentCornerRadius;
			_contentViewTransitionView.alpha = self.sourceContentAlpha;
			// AMR TEST 1e: opening box is pure black (owner: it read gray), no material.
			_contentTransitionEffectView.effect = self.targetState == LNPopupPresentationStateOpen ? nil : self.targetContentTransitionEffect;
		}
		
		[self beforeAnyAnimation];
		
		if(_transitionView != nil)
		{
			objc_setAssociatedObject(self.transitionView.sourceLayer, _LNPopupOpenCloseTransitionViewKey, _transitionView, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
		}
		
		if(_wantsContentTransition)
		{
			if(_amrFullBleed)
			{
				// Full-bleed: the REAL Now Playing UI draws on top of the box for the whole flight
				// (its sheet rides the box and clips to it). Real views draw plus-lighter natively,
				// so the additive controls look the same in flight as after landing: no swap.
				_contentTransitionWrapperView.tag = 0x414D52;   // keep-below marker for LNPopup's re-stacking
				// LNPopup re-stacks these subviews during the flight (log: the box went back on top on
				// frame 2), so pin the order where it can't be undone: the sheet's layer sorts above.
				self.popupContentView.layer.zPosition = 1;
				[self.popupContentView.superview insertSubview:_contentTransitionWrapperView belowSubview:self.popupContentView];
				[_contentViewTransitionView amrSetHidesSource:NO];
				_contentViewTransitionView.hidden = YES;
			}
			else
			{
				[self.popupContentView.superview addSubview:_contentTransitionWrapperView];
			}
		}
		if(_transitionView != nil)
		{
			if(_amrFullBleed)
			{
				// Full-bleed: the background flies INSIDE the box, under the UI copy, so the
				// title and controls are always on top. Frames are in the box's coordinates.
				// It flies in the box, UNDER the real Now Playing sheet (a mirror inside the sheet,
				// of the sheet's own content, drew nothing).
				UIWindow* window = self.popupContentView.window;
				CGRect artInWrapper = [_contentTransitionWrapperView convertRect:self.sourceFrame fromView:window];
				CGRect targetInWindow = [_contentTransitionWrapperView.superview convertRect:self.targetContentFrame toView:window];
				_amrArtTarget = CGRectOffset(self.targetFrame, -targetInWindow.origin.x, -targetInWindow.origin.y);
				_transitionView.autoresizingMask = UIViewAutoresizingNone;
				[_contentTransitionEffectView.contentView addSubview:_transitionView];
				// The UI copy must never draw the background over the flying one.
				[_transitionView amrSetHidesSourceInOtherPortals:YES];
				_crossfadeView.autoresizingMask = UIViewAutoresizingNone;
				_crossfadeView.frame = AMRTopSquare(artInWrapper.size);
				_transitionView.frame = artInWrapper;
				// Close: beside the box under the sheet, in its superview's coordinates, flying Apple's
				// traced shape on the same animator as the box (see the close block).
				if(amrCloseSprings)
				{
					UIView* sup = self.popupContentView.superview;
					[sup insertSubview:_transitionView aboveSubview:_contentTransitionWrapperView];
					_transitionView.frame = [sup convertRect:self.sourceFrame fromView:window];
					_crossfadeView.frame = AMRTopSquare(_transitionView.frame.size);
				}
			}
			else if(amrCloseSprings)
			{
				// Close: the art rides the glass (its top spring) and adds its own move on the size spring.
				CGRect artInWrapper = [_contentTransitionWrapperView convertRect:self.sourceFrame fromView:self.popupContentView.window];
				_transitionView.autoresizingMask = UIViewAutoresizingNone;
				[_contentTransitionWrapperView addSubview:_transitionView];
				_transitionView.frame = artInWrapper;
			}
			else
			{
				[self.popupContentView.window addSubview:_transitionView];
			}
		}
		[self performBeforeAdditionalAnimations];
	}];
	
	[animator addAnimations:otherAnimations];
	
	[animator addAnimations:^{
		if(_wantsContentTransition)
		{
			if(amrCloseSprings)
			{
				// Apple's close (traces of both recordings): the top dips ~10pt past the bar on a bouncy
				// spring. Everything else is one near-critical size spring: glass x/w and art x/w match
				// the same progress within 0.01 on all 5 traced frames, and art y - glass top is a straight
				// line in it. The bottom runs offscreen and returns because the height lags the top.
				// Both settle within 0.2pt by the main animator's 0.5s, when the wrapper is removed.
				// Started directly (Override options keep LNPopup's timing off them), not dispatch_async'd:
				// async queued them behind the main thread's flight-start work, and the owner's recordings
				// showed the box frozen ~6 frames after release while Apple's moves at once. They must start
				// in THIS block: before it, targetContentFrame is the bar still riding the dragged sheet.
				CGRect target = self.targetContentFrame;
				UIView* wrapper = _contentTransitionWrapperView;
				_LNPopupTransitionView* art = _transitionView;
				CGRect targetInWindow = [wrapper.superview convertRect:target toView:self.popupContentView.window];
				CGRect artTarget = CGRectOffset(self.targetFrame, -targetInWindow.origin.x, -targetInWindow.origin.y);
				CGFloat v = animator.timingParameters.springTimingParameters.initialVelocity.dy;
				BOOL fullBleed = _amrFullBleed;
				UIView* xf = _crossfadeView;
				UIViewAnimationOptions amrOwnTiming = UIViewAnimationOptionOverrideInheritedDuration | UIViewAnimationOptionOverrideInheritedCurve | UIViewAnimationOptionOverrideInheritedOptions;
				if(fullBleed)
				{
					// Tall close, Apple's way (Nov 10 2026, owner: "we are implementing this like Apple"):
					// box and art share ONE animator with Apple's measured close timing (0.178s cubic
					// (0.42,0.39,0.52,0.80), fitted to the box top per frame in the owner's Apple recording
					// 22-05-47, rmse 0.006: nearly linear, easing only at the end), and the art flies the traced
					// shape from np-trace-hd (4).json f97-121: bottom on the screen's bottom edge while it
					// shrinks, w/h widening toward the thumb, centre drifting to it.
					UIView* sup = self.popupContentView.superview;
					UIWindow* window = self.popupContentView.window;
					CGRect S = art.frame;
					CGRect T = [sup convertRect:self.targetFrame fromView:window];
					CGFloat H = CGRectGetMaxY([sup convertRect:window.bounds fromView:window]);
					CGFloat W = S.size.width, screenR = self.sourceContentCornerRadius.leftTop.width, thumbR = self.popupBar.imageView.cornerRadius;
					CGSize content = S.size;
					CGRect (^rectAt)(CGFloat, CGFloat, CGFloat) = ^CGRect(CGFloat p, CGFloat ratio, CGFloat cfrac) {
						CGFloat h = H - p * (H - T.size.height);
						CGFloat w = h * ratio;
						CGFloat cx = W / 2 + (CGRectGetMidX(T) - W / 2) * cfrac;
						CGFloat bottom = p <= 0.8 ? H : H + (CGRectGetMaxY(T) - H) * (p - 0.8) / 0.2;
						return CGRectMake(cx - w / 2, bottom - h, w, h);
					};
					CGFloat (^radiusFor)(CGFloat) = ^CGFloat(CGFloat w) { return MIN(screenR, thumbR + 0.2 * (w - T.size.width)); };
					// (p, w/h, centre fraction) read off the trace: f108, f112, f116.
					NSArray<NSArray<NSNumber*>*>* pts = @[@[@0.41, @0.595, @0.24], @[@0.76, @0.716, @0.65], @[@0.94, @0.90, @0.88]];
					UICubicTimingParameters* curve = [[UICubicTimingParameters alloc] initWithControlPoint1:CGPointMake(0.42, 0.39) controlPoint2:CGPointMake(0.52, 0.80)];
					UIViewPropertyAnimator* tallClose = [[UIViewPropertyAnimator alloc] initWithDuration:0.178 timingParameters:curve];
					[tallClose addAnimations:^{
						wrapper.center = CGPointMake(CGRectGetMidX(target), CGRectGetMinY(target));
						wrapper.bounds = (CGRect){CGPointZero, target.size};
						[wrapper layoutIfNeeded];
						[UIView animateKeyframesWithDuration:0.0 delay:0.0 options:UIViewKeyframeAnimationOptionCalculationModeLinear animations:^{
							CGFloat prev = 0;
							for(int k = 0; k < 4; k++)
							{
								CGFloat p = k < 3 ? pts[k][0].doubleValue : 1.0;
								CGRect r = k < 3 ? rectAt(p, pts[k][1].doubleValue, pts[k][2].doubleValue) : T;
								CGFloat rad = k < 3 ? radiusFor(r.size.width) : thumbR;
								[UIView addKeyframeWithRelativeStartTime:prev relativeDuration:p - prev animations:^{
									art.frame = r;
									art.sourceViewTransform = AMRTopFill(content, r.size);
									art.cornerRadius = rad;
									xf.frame = AMRTopSquare(r.size);
								}];
								prev = p;
							}
						} completion:nil];
					}];
					[tallClose startAnimation];
				}
				else
				{
					// Two springs on center: UIKit runs them additively, one per axis.
					[UIView animateWithSpringDuration:0.34 bounce:0.2 initialSpringVelocity:v delay:0 options:amrOwnTiming animations:^{
						wrapper.center = CGPointMake(wrapper.center.x, CGRectGetMinY(target));
					} completion:nil];
					[UIView animateWithSpringDuration:0.40 bounce:0.06 initialSpringVelocity:v delay:0 options:amrOwnTiming animations:^{
						wrapper.center = CGPointMake(CGRectGetMidX(target), CGRectGetMinY(target));
						wrapper.bounds = (CGRect){CGPointZero, target.size};
						[wrapper layoutIfNeeded];
						if(!fullBleed)
						{
							[art setTargetFrameUpdatingTransform:artTarget];
							art.cornerRadius = self.popupBar.imageView.cornerRadius;
						}
					} completion:nil];
				}
			}
			else
			{
				_contentTransitionWrapperView.frame = self.targetContentFrame;
			}
			_contentTransitionEffectView.corners = self.targetContentCornerRadius;
		}
		
		_transitionView.alpha = self.targetImageAlpha;
		if(_amrFullBleed && amrCloseSprings)
		{
			// Nov 10 2026 (owner: "close speed in static is perfect, just match it"): the tall art no
			// longer follows the traced keyframes (np-trace-hd (4).json f97-121) on the main animator's
			// slower 0.5s clock, where it hung near the top. It moves inside the box with the square
			// art's springs; see the close block above.
		}
		else
		{
			// End corners on the animator's own clock (4% of the box the art lands at, or the bar thumb's).
			BOOL amrOpen = self.targetState == LNPopupPresentationStateOpen;
			CGFloat amrEndR = amrOpen ? (_amrFullBleed ? self.targetContentCornerRadius.leftTop.width : 0.04 * self.targetFrame.size.width) : self.popupBar.imageView.cornerRadius;
			_transitionView.cornerRadius = amrEndR;
			_crossfadeView.cornerRadius = amrEndR;
			((_LNPopupTransitionView*)_transitionView).amrOverlayView.layer.cornerRadius = amrEndR;
		}
		
		[self performAdditionalAnimations];
		
		if([self.view respondsToSelector:transitionWillBegin])
		{
			//LNPopupUI support
			NSInvocation* invocation = [NSInvocation invocationWithMethodSignature:[self.view methodSignatureForSelector:transitionWillBegin]];
			invocation.target = self.view;
			LNPopupPresentationState targetState = self.targetState;
			invocation.selector = transitionWillBegin;
			[invocation setArgument:&targetState atIndex:2];
			[invocation invoke];
		}
	}];
	
	[animator addAnimations:^{
		[self performAdditionalDelayed015Animations];
	} delayFactor:0.15];
	
	[animator addAnimations:^{
		[UIView animateKeyframesWithDuration:0.0 delay:0.0 options:0 animations:^{
			[UIView addKeyframeWithRelativeStartTime:0.15 relativeDuration:0.4 animations:^{
				[self performAdditional04Delayed015Animations];
			}];
		} completion:nil];
	}];
	
	[animator addAnimations:^{
		[self performAdditionalDelayed05Animations];
	} delayFactor:0.5];
	
	[animator addAnimations:^{
		[UIView animateKeyframesWithDuration:0.0 delay:0.0 options:0 animations:^{
			[UIView addKeyframeWithRelativeStartTime:0.0 relativeDuration:0.75 animations:^{
				[self performAdditional075Animations];
			}];
		} completion:nil];
	} delayFactor:0.0];
	
	[animator addAnimations:^{
		[UIView animateKeyframesWithDuration:0.0 delay:0.0 options:0 animations:^{
			[UIView addKeyframeWithRelativeStartTime:0.0 relativeDuration:0.1 animations:^{
				[self performAdditional01Animations];
			}];
		} completion:nil];
	} delayFactor:0.0];
	
	[animator addAnimations:^{
		[UIView animateKeyframesWithDuration:0.0 delay:0.0 options:0 animations:^{
			[UIView addKeyframeWithRelativeStartTime:0.15 relativeDuration:0.75 animations:^{
				[self performAdditional075Delayed015Animations];
			}];
		} completion:nil];
	} delayFactor:0.0];
	
	[animator addAnimations:^{
		[UIView animateKeyframesWithDuration:0.0 delay:0.0 options:0 animations:^{
			[UIView addKeyframeWithRelativeStartTime:0.55 relativeDuration:0.35 animations:^{
				[self performAdditional025Delayed060Animations];
			}];
		} completion:nil];
	} delayFactor:0.0];
	
	[animator addCompletion:^(UIViewAnimatingPosition finalPosition) {
		// Where the sheet actually ended up (a drag-down that springs back ends OPEN).
		_amrEndedOpen = (self.targetState == LNPopupPresentationStateOpen) == (finalPosition == UIViewAnimatingPositionEnd);
		if([self.view respondsToSelector:transitionDidEnd])
		{
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-performSelector-leaks"
			[self.view performSelector:transitionDidEnd];
#pragma clang diagnostic pop
		}
		
		[self completeTransition];
	}];
	
	// DEBUG freeze test (AMR_FREEZEOPEN): hold a full-bleed open at 97% for 6s, then land.
	if(_amrFullBleed && self.targetState == LNPopupPresentationStateOpen && NSProcessInfo.processInfo.environment[@"AMR_FREEZEOPEN"] != nil)
	{
		dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.05 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
			[animator pauseAnimation];
			animator.fractionComplete = 0.97;
			AMRTxWrite(@"TX FREEZE at 0.97");
			dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(6.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
				AMRTxWrite(@"TX UNFREEZE");
				[animator startAnimation];
			});
		});
	}
	// Per-frame flight log: Debug only (review PR #8: it did synchronous file I/O on
	// the main thread every frame of every flight in Release, and never truncated).
#if DEBUG
	_amrTxLog = [_AMRTxLog new];
	_amrTxLog.owner = self;
	_amrTxLog.t0 = CACurrentMediaTime();
	AMRTxWrite([NSString stringWithFormat:@"TX begin %@ content=%d duration=%.3f wall=%.4f srcBox=%@ dstBox=%@ srcArt=%@ dstArt=%@ srcR=%.2f",
				self.targetState == LNPopupPresentationStateOpen ? @"OPEN" : @"CLOSE", (int)_wantsContentTransition, animator.duration, _amrTxLog.t0,
				AMRTxRect(self.sourceContentFrame), AMRTxRect(self.targetContentFrame), AMRTxRect(self.sourceFrame), AMRTxRect(self.targetFrame),
				self.sourceContentCornerRadius.leftTop.width]);
	_amrTxLog.link = [CADisplayLink displayLinkWithTarget:_amrTxLog selector:@selector(tick:)];
	if(@available(iOS 15.0, *)) { _amrTxLog.link.preferredFrameRateRange = CAFrameRateRangeMake(60, 120, 120); }
	[_amrTxLog.link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
	[_amrTxLog tick:_amrTxLog.link];
#endif
}

- (CGRect)sourceFrame
{
	return CGRectZero;
}

- (CGRect)targetFrame
{
	return CGRectZero;
}

- (CGAffineTransform)transform
{
	return CGAffineTransformIdentity;
}

- (CGFloat)scaledBarImageViewCornerRadius
{
	return 0.0;
}

- (NSShadow *)scaledBarImageViewShadow
{
	return nil;
}

- (LNPopupPresentationState)targetState
{
	return (LNPopupPresentationState)-1;
}

- (UIVisualEffect *)sourceContentTransitionEffect
{
	return nil;
}

- (UIVisualEffect *)targetContentTransitionEffect
{
	return nil;
}

- (CGRect)sourceContentFrame
{
	return CGRectZero;
}

- (CGRect)targetContentFrame
{
	return CGRectZero;
}

- (LNPopupViewCorners)sourceContentCornerRadius
{
	return {0};
}

- (LNPopupViewCorners)targetContentCornerRadius
{
	return {0};
}

- (CGFloat)sourceContentAlpha
{
	return 1.0;
}

- (CGFloat)targetContentAlpha
{
	return 1.0;
}

- (void)beforeAnyAnimation {}
- (void)performBeforeAdditionalAnimations {}
- (void)performAdditionalAnimations {}
- (void)performAdditionalDelayed015Animations {}
- (void)performAdditionalDelayed05Animations {}
- (void)performAdditional01Animations {}
- (void)performAdditional075Animations {}
- (void)performAdditional04Delayed015Animations {}
- (void)performAdditional075Delayed015Animations {}
- (void)performAdditional025Delayed060Animations {}
- (void)performAdditionalCompletion {}

- (void)completeTransition
{

	if(_amrPump != nil)
	{
		id<AMRFlightCoverHook> amrCover = _AMRFlightCover();
		if([amrCover respondsToSelector:@selector(stopFramePump:)]) { [amrCover stopFramePump:_amrPump]; }
		_amrPump = nil;
	}
	if(_amrTxLog != nil)
	{
		[_amrTxLog tick:_amrTxLog.link];
		[_amrTxLog.link invalidate];
		AMRTxWrite([NSString stringWithFormat:@"TX end t=%.4f", CACurrentMediaTime() - _amrTxLog.t0]);
		_amrTxLog = nil;
	}
	[UIView performWithoutAnimation:^{
		if(_amrFullBleed)
		{
			self.popupContentView.contentView.alpha = 1.0;
			self.popupContentView.alpha = 1.0;   // the close fades the whole sheet
			self.popupContentView.layer.zPosition = 0;
		}
		if(_wantsContentTransition)
		{
			self.view.alpha = _alphaBefore;
			// Full-bleed, ending open: leave Now Playing's glass off. It's fully covered by the
			// opaque background, and switching it on darkened every additive control (queue
			// buttons, playback bars, artist and time text) in the frame the flight ended.
			BOOL amrKeepGlassOff = _amrFullBleed && _amrEndedOpen;
			self.popupContentView.effectView.alpha = amrKeepGlassOff ? 0.0 : 1.0;
			self.popupBar.contentView.effectOverride = nil;
			[_contentTransitionWrapperView removeFromSuperview];
			self.popupContentView.transitionView = nil;
		}
		UIView* transitionView = objc_getAssociatedObject(self.transitionView.sourceLayer, _LNPopupOpenCloseTransitionViewKey);
		[transitionView removeFromSuperview];
		objc_setAssociatedObject(self.transitionView.sourceLayer, _LNPopupOpenCloseTransitionViewKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
		self.popupBar.imageView.alpha = _popupBarImageAlphaBeforeAnimation;
		[self performAdditionalCompletion];
	}];
}

@end

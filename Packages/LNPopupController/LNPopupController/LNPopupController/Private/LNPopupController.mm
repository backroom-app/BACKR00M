//
//  LNPopupController.m
//  LNPopupController
//
//  Created by Léo Natan on 2015-08-23.
//  Copyright © 2015-2025 Léo Natan. All rights reserved.
//

#import "LNPopupControllerImpl.h"
#import "LNPopupCloseButton+Private.h"
#import "LNPopupItem+Private.h"
#import "LNPopupOpenTapGestureRecognizer.h"
#import "LNPopupLongPressGestureRecognizer.h"
#import "LNPopupInteractionPanGestureRecognizer.h"
#import "_LNPopupSwizzlingUtils.h"
#import "_LNPopupBase64Utils.hh"
#import "UIView+LNPopupSupportPrivate.h"
#import "LNPopupCustomBarViewController+Private.h"
#import "_LNPopupTransitionView.h"
#import "_LNPopupTransitionPreferredOpenAnimator.h"
#import "_LNPopupTransitionGenericOpenAnimator.h"
#import "_LNPopupTransitionGenericCloseAnimator.h"
#import "_LNPopupTransitionPreferredCloseAnimator.h"
#import "LNPopupPresentationContainerSupport.h"
#import "UITabBar+LNPopupInheritedBarMetricsSupport.h"
#import "LNMath.h"

#import <objc/runtime.h>
#import <os/log.h>

#if TARGET_OS_MACCATALYST
#import "_LNPopupCatalystHelper.h"
#endif

#ifdef DEBUG
#import "LNPopupDebug.h"

BOOL __LNEnableSlowTransitionsDebug(void)
{
	return [__LNDebugUserDefaults() boolForKey:@"__LNPopupEnableSlowTransitionsDebug"];
}
#endif

static NSString* hostedElementKey = LNPopupHiddenString("visualProvider.hostedElements");

CF_EXTERN_C_BEGIN

static const NSTimeInterval LNPopupBarTransitionDuration = 0.5;

static const CGFloat LNPopupBarGestureHeightPercentThreshold = 0.2;

LNPopupInteractionStyle _LNPopupResolveInteractionStyleFromInteractionStyle(LNPopupInteractionStyle style, LNPopupPresentationState publicState, BOOL* isAutomatic)
{
	LNPopupInteractionStyle rv = style;
	
	if(isAutomatic)
	{
		*isAutomatic = NO;
	}
	
	if(rv == LNPopupInteractionStyleDefault)
	{
		rv = LNPopupInteractionStyleAutomatic;
	}
	
	if(rv == LNPopupInteractionStyleAutomatic)
	{
		if(publicState == LNPopupPresentationStateBarPresented)
		{
//			NSLog(@"SNAP");
			rv = LNPopupInteractionStyleSnap;
		}
		else
		{
//			NSLog(@"DRAG");
			rv = LNPopupInteractionStyleDrag;
		}
		if(isAutomatic)
		{
			*isAutomatic = YES;
		}
	}
	
	return rv;
}

LNAlwaysInline
BOOL _LNCallDelegateObjectObjectBool(UIViewController* controller, UIViewController* content, SEL selector, BOOL animated)
{
	if([controller.popupPresentationDelegate respondsToSelector:selector])
	{
		void (*msgSendObjectObjectBool)(id, SEL, id, id, BOOL) = reinterpret_cast<decltype(msgSendObjectObjectBool)>(objc_msgSend);
		msgSendObjectObjectBool(controller.popupPresentationDelegate, selector, controller, content, animated);
		return YES;
	}
	return NO;
}

LNAlwaysInline
BOOL _LNCallDelegateObjectBool(UIViewController* controller, SEL selector, BOOL animated)
{
	if([controller.popupPresentationDelegate respondsToSelector:selector])
	{
		void (*msgSendObjectBool)(id, SEL, id, BOOL) = reinterpret_cast<decltype(msgSendObjectBool)>(objc_msgSend);
		msgSendObjectBool(controller.popupPresentationDelegate, selector, controller, animated);
		return YES;
	}
	return NO;
}

#pragma mark Popup Controller

@interface LNPopupController () <_LNPopupItemDelegate, _LNPopupTabBarMinimizationDelegate>

- (void)_applicationDidEnterBackground;
- (void)_applicationWillEnterForeground;
- (void)_popupBarTapGestureRecognized:(UITapGestureRecognizer*)tgr;
- (void)_popupBarLongPressGestureRecognized:(UILongPressGestureRecognizer*)lpgr;
- (void)_closePopupContent;
- (void)_popupBarPresentationByUserPanGestureHandler:(UIPanGestureRecognizer*)pgr;
- (void)_120HzTick;

@end

@interface _LNPopupControllerEvent: NSObject

@property (nonatomic) BOOL isRunning;
@property (nonatomic, strong, readonly) NSString* name;
@property (nonatomic, strong, readonly) NSSet<NSString*>* coalescedOperations;
@property (nonatomic, strong, readonly) dispatch_block_t operation;

@end

@implementation _LNPopupControllerEvent

+ (instancetype)_eventWithName:(NSString*)name coalescedOperations:(NSArray<NSString*>*)coalescedOperations operation:(dispatch_block_t)operation
{
	_LNPopupControllerEvent* rv = [_LNPopupControllerEvent new];
	rv->_name = name;
	rv->_operation = operation;
	rv->_coalescedOperations = [NSSet setWithArray:coalescedOperations];
	return rv;
}

+ (instancetype)presentEventWithOperation:(dispatch_block_t)operation
{
	return [self _eventWithName:@"present" coalescedOperations:@[@"present", @"dismiss"] operation:operation];
}

+ (instancetype)dismissEventWithOperation:(dispatch_block_t)operation
{
	return [self _eventWithName:@"dismiss" coalescedOperations:@[@"present", @"open", @"close", @"dismiss"] operation:operation];
}

+ (instancetype)openEventWithOperation:(dispatch_block_t)operation
{
	return [self _eventWithName:@"open" coalescedOperations:@[@"open", @"close"] operation:operation];
}

+ (instancetype)closeEventWithOperation:(dispatch_block_t)operation
{
	return [self _eventWithName:@"close" coalescedOperations:@[@"close", @"open"] operation:operation];
}

@end

// AMR native morph (spike, flag-gated): the app's art overlay joins the
// framework's own animator — same clock as the sheet, no tick sampling.
// Decoupled via NSClassFromString so the package never links app symbols;
// with the flag off this is one class lookup per transition, zero behavior.
@protocol AMRNativeMorphHook <NSObject>
+ (BOOL)isEnabled;
+ (void)setFlightDuration:(NSTimeInterval)duration;
+ (void)setFlightVelocity:(CGFloat)velocity;
+ (void)prepareCancelOpen;
+ (void)beginWithOpening:(BOOL)opening interactive:(BOOL)interactive;
+ (void)animate;
+ (void)finishWithCompleted:(BOOL)completed;
@end
static inline id<AMRNativeMorphHook> _AMRNativeMorphHook(void) {
	id<AMRNativeMorphHook> hook = (id<AMRNativeMorphHook>)NSClassFromString(@"NativeMorphDriver");
	if(hook == nil || ![hook isEnabled]) {
		return nil;
	}
	return hook;
}
// `interactive` tells the driver which owner this flight belongs to: a flight
// released from a finger drag keeps the tick glass (finger-exact shaping the
// animator cannot express) while the art still rides the animator; taps let the
// driver own art AND glass. Per-flight, never per-flag.
static inline void _AMRNativeMorphJoin(BOOL opening, BOOL interactive, UIViewPropertyAnimator* animator) {
	id<AMRNativeMorphHook> hook = _AMRNativeMorphHook();
	if(hook == nil) {
		return;
	}
	[hook setFlightDuration:animator.duration];
	// The release velocity (normalized, 0 for taps) so the glass springs ride the same throw.
	[hook setFlightVelocity:animator.timingParameters.springTimingParameters.initialVelocity.dy];
	[hook beginWithOpening:opening interactive:interactive];
	[animator addAnimations:^{
		[hook animate];
	}];
}
// `completed` distinguishes a flight that reached its end state from one that
// was interrupted: the driver holds the end pixels for a beat on completion
// (no gap with the in-view art beneath) and clears immediately otherwise.
static inline void _AMRNativeMorphFinish(BOOL completed) {
	id<AMRNativeMorphHook> hook = _AMRNativeMorphHook();
	if(hook == nil) {
		return;
	}
	[hook finishWithCompleted:completed];
}

__attribute__((objc_direct_members))
@implementation LNPopupController
{
	LNPopupBar* _popupBar;
	LNPopupItem* _currentPopupItem;
	
	BOOL _dismissGestureStarted;
	CGFloat _dismissStartingOffset;
	CGFloat _dismissScrollViewStartingContentOffset;
	LNPopupPresentationState _stateBeforeDismissStarted;
	
	BOOL _dismissalOverride;
	
	//Cached for performance during panning the popup content
	CGRect _cachedDefaultFrame;
	UIEdgeInsets _cachedInsets;
	CGRect _cachedOpenPopupFrame;
	
	CGFloat _statusBarThresholdDir;
	
	CGFloat _bottomBarOffset;
	
	CADisplayLink* _displayLinkFor120Hz;
	
	UIImpactFeedbackGenerator* _softFeedbackGenerator;
	UIImpactFeedbackGenerator* _rigidFeedbackGenerator;
	
	NSArray<_LNPopupControllerEvent*>* _eventQueue;
	
	UIViewPropertyAnimator* _runningBarAnimation;
	UIViewPropertyAnimator* _runningBarSidecarAnimation;
	
	UIViewPropertyAnimator* _runningPopupAnimation;
	
	UIWindow* _lockedRotationWindow;
	
	__weak UIView* _tabBarContainer;
	CALayer* _observedTabBarContainerLayer;
	
	BOOL _gesturesIgnored;
#if TARGET_OS_MACCATALYST
	_LNPopupCatalystHelper* _catalystHelper;
#endif
}

@synthesize popupContentView=_popupContentView;

- (instancetype)initWithContainerViewController:(__kindof UIViewController*)containerController
{
	self = [super init];
	
	if(self)
	{
		_containerController = containerController;
		
		LNDynamicSubclass(_containerController, LNPopupPresentationContainerSupport.class);
		
		_popupControllerInternalState = LNPopupPresentationStateBarHidden;
		_popupControllerTargetState = LNPopupPresentationStateBarHidden;
		
		[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(_applicationDidEnterBackground) name:UIApplicationDidEnterBackgroundNotification object:nil];
		[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(_applicationWillEnterForeground) name:UIApplicationWillEnterForegroundNotification object:nil];
		
		_wantsFeedbackGeneration = NO;
		_softFeedbackGenerator = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleSoft];
		_rigidFeedbackGenerator = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleRigid];
		
#if TARGET_OS_MACCATALYST
		_catalystHelper = [_LNPopupCatalystHelper new];
#endif
		
		if(@available(iOS 26.0, *))
		{
			if([_containerController isKindOfClass:UITabBarController.class] && _containerController.bottomDockingViewForPopupBar == nil)
			{
				UITabBar* bar = [_containerController tabBar];
				bar.minimizationDelegate = self;
			}
		}
	}
	
	return self;
}

- (void)setContainerController:(__kindof UIViewController *)containerController
{
	_containerController = containerController;
}

- (void)setBottomBar:(UIView *)bottomBar
{
	if(@available(iOS 17.0, *))
	{
		[_bottomBar.traitOverrides setObject:nil forTrait:_LNPopupBarBackgroundGroupNameOverride.class];
	}
	
	_bottomBar = bottomBar;
	
	if(LNPopupBar.isCatalystApp == YES)
	{
		return;
	}
	
	if(@available(iOS 17.0, *))
	{
		[_bottomBar.traitOverrides setObject:self.popupBar.effectGroupingIdentifier forTrait:_LNPopupBarBackgroundGroupNameOverride.class];
	}
}

- (CGRect)_frameForOpenPopupBar
{
	// AMR (owner spec): the bar's OPEN RESTING PLACE is the TOP OF THE VIEW,
	// not offscreen — it rests there at 0 opacity (chrome driver hides it)
	// and serves as the destination for opening / start point for dismissal.
	// The content strip couples to the bar's TOP edge (see
	// _repositionPopupContentMovingBottomBar), so a bar parked at y=0 still
	// yields a fullscreen strip at open.
	return CGRectMake(0, 0, _containerController.view.bounds.size.width, self.popupBar.frame.size.height);
}

- (CGRect)_frameForClosedPopupBar
{
	return [self _frameForClosedPopupBarForBarHeight:_popupBar.frame.size.height];
}

- (CGRect)_frameForClosedPopupBarForBarHeight:(CGFloat)barHeight
{
	CGRect defaultFrame = [_containerController _defaultFrameForBottomDockingViewForPopupBar:_popupBar];
	UIEdgeInsets insets = UIEdgeInsetsZero;
	if(!LNPopupEnvironmentHasGlass())
	{
		insets = [_containerController insetsForBottomDockingView];
	}
	CGFloat offset = [_containerController _ln_popupOffsetForPopupBar:_popupBar];
	return CGRectMake(0, defaultFrame.origin.y - barHeight - insets.bottom + offset, _containerController.view.bounds.size.width, barHeight);
}

static inline CGFloat LNPopupAMRShapedPercent(CGFloat percent, BOOL dismissing)
{
	// AMR: golden-ratio shaping — MUST mirror GlassMorph.shaped in
	// PopupTransition.swift (same p, same formula, same radius).
	CGFloat p = MIN(MAX(percent, 0.0), 1.0);
	return dismissing ? powf(p, 0.618f) : powf(p, 1.618f);
}

- (void)_repositionPopupContentMovingBottomBar:(BOOL)bottomBar animated:(BOOL)animated
{
	CGFloat percent = [self _percentFromPopupBarForBottomBarDisplacement];
	
	// AMR (round 13): feed the strip's glass mask the shared morph radius
	// EVERY tick — pane, blur, and mask take one silhouette; the mask's
	// per-layout square reset can never square a corner again. Direction:
	// the same commit/drag logic as the bar-content alpha above.
	{
		BOOL dismissing;
		if(_popupControllerTargetState == _LNPopupPresentationStateTransitioning)
		{
			dismissing = (_stateBeforeDismissStarted != LNPopupPresentationStateBarPresented);
		}
		else
		{
			dismissing = (_popupControllerTargetState != LNPopupPresentationStateOpen);
		}
		// AMR (round 26): -1 = "the app's shared glass pane owns the crop". The
		// strip must contribute NO shape of its own — neither this morph radius
		// nor the screen-corner fallback — otherwise two silhouettes of the same
		// surface exist and can disagree (owner: "the glass has a set corner
		// radius and then the glass is cropped by another corner radius").
		[self.popupContentView ln_amrSetGlassCornerRadius:-1];
	}
	
	CGFloat barHeight = (_bottomBar.isHidden ? 0 : _bottomBar.bounds.size.height) + _cachedInsets.bottom;
	CGFloat heightForContent = _containerController.view.bounds.size.height; // - (1.0 - percent) * barHeight;
	
	if(bottomBar && _containerController.bottomDockingViewForPopupBar == nil && !LNPopupEnvironmentHasGlass())
	{
		CGRect bottomBarFrame = _cachedDefaultFrame;
		bottomBarFrame.origin.y -= _cachedInsets.bottom;
		bottomBarFrame.origin.y += (percent * (bottomBarFrame.size.height + _cachedInsets.bottom));
		_bottomBar.frame = bottomBarFrame;
	}
	
	[self.popupBar layoutIfNeeded];
	// AMR (owner spec Q15/Q31 + round 25): on DISMISS the bar's text/buttons
	// reappear IMMEDIATELY, with no fade, at ¼ of the dismissal — never the
	// framework's gradual 1-percent crossfade. On OPEN they now stay visible for
	// the whole ride (owner round 25: "the music bar should hang at the top of
	// the glass shape when clicking" — the bar is part of the open stack,
	// glass -> bar contents -> background blur -> NP UI). The app-side chrome
	// driver owns their opacity and hands them over to the background blur as it
	// ramps in from half way up.
	// Direction: explicit transitions carry it in _popupControllerTargetState;
	// interactive drags run in Transitioning state, where
	// _stateBeforeDismissStarted distinguishes drag-open (BarPresented)
	// from drag-dismiss (Open).
	BOOL openingTransition;
	if(_popupControllerTargetState == _LNPopupPresentationStateTransitioning)
	{
		openingTransition = (_stateBeforeDismissStarted == LNPopupPresentationStateBarPresented);
	}
	else
	{
		openingTransition = (_popupControllerTargetState == LNPopupPresentationStateOpen);
	}
	self.popupBar.contentView.contentView.alpha = openingTransition
		? 1.0
		: (percent <= 0.75 ? 1.0 : 0.0);
	
	UIViewController* controllerForContent;
	CGRect contentFrame;
	CGRect contentControllerFrame;
	
	if(_containerController.popupOpensOverSplitViewController && _containerController.splitViewController != nil)
	{
		controllerForContent = _containerController.splitViewController;
		contentFrame = controllerForContent.view.bounds;
		contentControllerFrame = contentFrame;
		heightForContent = controllerForContent.view.bounds.size.height;
		
		if(self.popupControllerPublicState == LNPopupPresentationStateBarPresented && self.popupControllerTargetState == _LNPopupPresentationStateTransitioning)
		{
			//If the user is dragging to open, the content frame should be relative to popup bar's frame in the popup bar's container.
			CGRect barFrame = [controllerForContent.view convertRect:self.popupBar.bounds fromView:self.popupBar];
			contentFrame.origin.y = barFrame.origin.y + barFrame.size.height;
		}
		else
		{
			//In all other cases, we want the content frame should be over full split view controller's view..
			contentFrame.origin.y = self.popupBar.frame.origin.y + self.popupBar.frame.size.height;
		}
	}
	else
	{
		controllerForContent = _containerController;
		contentFrame = controllerForContent.view.bounds;
		contentControllerFrame = contentFrame;
		contentFrame.origin.x = self.popupBar.frame.origin.x;
		// AMR (owner spec Q6/Q16): the bar HANGS FROM THE SHEET'S TOP EDGE —
		// the strip couples to the bar's TOP, not its bottom. The bar rides
		// ON the popover (glass/blur/NP UI) instead of floating a bar-height
		// above it, and the strip still reaches fullscreen at the open park
		// (bar parked at y=0, strip origin y=0).
		contentFrame.origin.y = self.popupBar.frame.origin.y;
	}
	
	CGFloat fractionalHeight = heightForContent;// MAX(heightForContent - (self.popupBar.frame.origin.y + self.popupBar.frame.size.height), 0);
	contentFrame.size.height = ceil(fractionalHeight);
	
	if(self.popupControllerTargetState <= LNPopupPresentationStateBarPresented)
	{
		// AMR (owner spec, round 9 — "it should be basic geometry honestly"):
		// the close path used to set the strip's height to 0 INSIDE the commit
		// spring — the whole sheet squashed vertically ("aggressive vertical
		// collapse right above the music bar"). During the COMMIT (internal
		// state still Transitioning) the strip morphs into the BAR'S OWN
		// frame: it lands exactly on the capsule band, top edge riding the
		// bar (Q6/Q16), and the bar's capsule covers it.
		//
		// Round 15 (owner report): the collapse was VERTICAL-ONLY — the
		// strip kept its full width while shrinking height, so its sides
		// slammed into the capsule's 9pt side margins as sharp horizontal
		// edges. Contract BOTH axes into the capsule footprint: width =
		// screen − 2×9pt margin, centered; height = capsule height.
		BOOL closingCommit = (_popupControllerInternalState == _LNPopupPresentationStateTransitioning);
		if(closingCommit)
		{
			// AMR (round 26): the strip used to shrink into the capsule footprint
			// right here (width - 2*9, capsule height) with masksToBounds on. That
			// is what cropped the app's glass pane with a second radius and then
			// clipped it away for a stretch — owner: "the glass is cropped by
			// another corner radius, which at one point abruptly crops the glass to
			// match the music bar" and "the glass disappears for a bit right before
			// the music bar contents appear". The app's own crop already lands on
			// the capsule's MEASURED rect, so the strip keeps its frame and the
			// pane is the shape.
		}
		else
		{
			contentFrame.size.height = 0;
		}
	}
	
	if([self.popupContentView isDescendantOfView:controllerForContent.view] == NO && self.popupContentView.superview != nil)
	{
		contentFrame = [self.popupContentView.superview convertRect:contentFrame fromView:controllerForContent.view];
	}
	
	self.popupContentView.frame = contentFrame;
	
	_containerController.popupContentViewController.view.frame = contentControllerFrame;
	self.popupContentView.contentView.frame = contentControllerFrame;
	
	[self.popupContentView _repositionPopupCloseButtonAnimated:YES];
}

- (CGFloat)_percentFromPopupBar
{
	// AMR: normalized 0..1 against the bar's own travel (dock top → open
	// top). The open bar now parks at y=0 (top of the view — owner spec),
	// so the old maxY-ratio capped at ~0.93 and left the docked bottom bar
	// 7% visible at open.
	CGFloat barHeight = self.popupBar.frame.size.height;
	CGFloat dockReference = _cachedDefaultFrame.origin.y - _cachedInsets.bottom;
	CGFloat span = dockReference - barHeight;
	if(span <= 0)
	{
		return 1.0;
	}
	return 1.0 - ((CGRectGetMaxY(self.popupBar.frame) - barHeight) / span);
}

- (CGFloat)_percentFromPopupBarForBottomBarDisplacement
{
	CGFloat percent = [self _percentFromPopupBar];
	
	return _ln_smoothstep(0.0, 1.0, percent);
}

- (void)_setContentToState:(LNPopupPresentationState)state
{
	[self _setContentToState:state animated:YES];
}

- (void)_setContentToState:(LNPopupPresentationState)state animated:(BOOL)animated
{
	CGRect targetFrame = self.popupBar.frame;
	if(state == LNPopupPresentationStateOpen)
	{
		targetFrame = [self _frameForOpenPopupBar];
	}
	else if(state == LNPopupPresentationStateBarPresented || (state == _LNPopupPresentationStateTransitioning && (_popupControllerTargetState == LNPopupPresentationStateBarHidden || _popupControllerTargetState == LNPopupPresentationStateBarPresented)))
	{
		targetFrame = [self _frameForClosedPopupBar];
	}
	else
	{
		CGRect closedFrame = [self _frameForClosedPopupBar];
		targetFrame.size = closedFrame.size;
	}
	
	_cachedDefaultFrame = [_containerController _defaultFrameForBottomDockingViewForPopupBar:_popupBar];
	if(LNPopupEnvironmentHasGlass())
	{
		_cachedInsets = UIEdgeInsetsZero;
	}
	else
	{
		_cachedInsets = [_containerController insetsForBottomDockingView];
	}
	CGFloat offset = [_containerController _ln_popupOffsetForPopupBar:_popupBar];
	_cachedInsets.bottom -= offset;
	
	self.popupBar.frame = targetFrame;
	
	if(state != _LNPopupPresentationStateTransitioning)
	{
		[_containerController setNeedsStatusBarAppearanceUpdate];
		[_containerController setNeedsUpdateOfHomeIndicatorAutoHidden];
	}
	
	[self _repositionPopupContentMovingBottomBar:_containerController._ln_ignoringLayoutDuringTransition == NO animated:animated];
}

- (void)_addContentControllerSubview:(UIViewController*)currentContentController
{
	if(currentContentController == nil)
	{
		return;
	}
	
	[currentContentController viewWillMoveToPopupContainerContentView:self.popupContentView];
	currentContentController.view.translatesAutoresizingMaskIntoConstraints = YES;
	currentContentController.view.autoresizingMask = UIViewAutoresizingNone;
	currentContentController.view.frame = self.popupContentView.contentView.bounds;
	[self.popupContentView.contentView addSubview:currentContentController.view];
	currentContentController.popupPresentationContainerViewController = self.containerController;
	[currentContentController viewDidMoveToPopupContainerContentView:self.popupContentView];
}

- (void)_removeContentControllerFromContentView:(UIViewController*)oldContentController
{
	if(oldContentController == nil)
	{
		return;
	}
	
	[oldContentController viewWillMoveToPopupContainerContentView:nil];
	[oldContentController.view removeFromSuperview];
	if(@available(iOS 17.0, *))
	{
		[oldContentController.traitOverrides removeTrait:LNPopupBarEnvironmentTrait.class];
	}
	oldContentController.popupPresentationContainerViewController = nil;
	[oldContentController viewDidMoveToPopupContainerContentView:nil];
}

- (void)_generateSoftFeedbackWithIntensity:(CGFloat)intensity
{
	if(_wantsFeedbackGeneration == NO)
	{
		return;
	}
	
	[_softFeedbackGenerator prepare];
	[_softFeedbackGenerator impactOccurredWithIntensity:intensity];
}

- (void)_generateRigidFeedbackWithIntensity:(CGFloat)intensity force:(BOOL)force
{
	if(force == NO && _wantsFeedbackGeneration == NO)
	{
		return;
	}
	
	[_rigidFeedbackGenerator prepare];
	[_rigidFeedbackGenerator impactOccurredWithIntensity:intensity];
}

- (BOOL)_validateViewForTransition:(UIView*)viewToValidate
{
	if(viewToValidate == nil)
	{
		return NO;
	}
	
	if(viewToValidate == self.popupContentView || [viewToValidate isDescendantOfView:self.popupContentView] == NO)
	{
		return NO;
	}
	
	return YES;
}

- (_LNPopupTransitionView*)_customTransitionViewForTransitionFromState:(LNPopupPresentationState)fromState toState:(LNPopupPresentationState)state userView:(out id<LNPopupTransitionView> _Nonnull __strong * _Nonnull)userView
{
	//Normally, only LNPopupUI should provide a custom transition view
	_LNPopupTransitionView* userTransitionView = (id)[self.currentContentController _ln_transitionViewForPopupTransitionFromPresentationState:fromState toPresentationState:state view:userView];
	
	if(userTransitionView == nil || [userTransitionView isKindOfClass:_LNPopupTransitionView.class] == NO)
	{
		return nil;
	}
	
	return userTransitionView;
}

- (UIView*)_supportedUserViewForTransitionFromState:(LNPopupPresentationState)fromState toState:(LNPopupPresentationState)state
{
	UIView* userView = [self.currentContentController viewForPopupTransitionFromPresentationState:fromState toPresentationState:state];
	
	if([self _validateViewForTransition:userView] == NO)
	{
		return nil;
	}
	
	return userView;
}

- (void)animateOpenTransitionIfNeededWithAnimator:(UIViewPropertyAnimator*)animator customTransitionView:(_LNPopupTransitionView*)customTransitionView userViewForTransition:(UIView*)userView otherAnimations:(void(^)(void))otherAnimations triggeredByGesture:(BOOL)triggeredByGesture
{
	LNPopupInteractionStyle resolvedStyle = _LNPopupResolveInteractionStyleFromInteractionStyle(_containerController.popupInteractionStyle, _popupControllerPublicState, nullptr);
	BOOL allowContentTransition = self.popupControllerPublicState != LNPopupPresentationStateBarHidden;
	
	_LNPopupTransitionOpenAnimator* handler;
	if([userView conformsToProtocol:@protocol(LNPopupTransitionView)])
	{
		handler = [[_LNPopupTransitionPreferredOpenAnimator alloc] initWithTransitionView:allowContentTransition ? customTransitionView : nil userView:allowContentTransition ? userView : nil popupBar:self.popupBar popupContentView:self.popupContentView effectiveInteractionStyle:resolvedStyle allowContentTransition:allowContentTransition];
	}
	else
	{
		handler = [[_LNPopupTransitionGenericOpenAnimator alloc] initWithTransitionView:allowContentTransition ? customTransitionView : nil userView:allowContentTransition ? userView : nil popupBar:self.popupBar popupContentView:self.popupContentView effectiveInteractionStyle:resolvedStyle allowContentTransition:allowContentTransition];
	}
	
	[handler animateWithAnimator:animator otherAnimations:otherAnimations];
	_AMRNativeMorphJoin(YES, triggeredByGesture, animator);
}

- (void)animateCloseTransitionIfNeededWithAnimator:(UIViewPropertyAnimator*)animator customTransitionView:(_LNPopupTransitionView*)userTransitionView userViewForTransition:(UIView*)userView otherAnimations:(void(^)(void))otherAnimations triggeredByGesture:(BOOL)triggeredByGesture
{
	_LNPopupTransitionCloseAnimator* handler;
	
	if([userView conformsToProtocol:@protocol(LNPopupTransitionView)])
	{
		handler = [[_LNPopupTransitionPreferredCloseAnimator alloc] initWithTransitionView:userTransitionView userView:userView popupBar:self.popupBar popupContentView:self.popupContentView currentContentController:self.currentContentController containerController:self.containerController];
	}
	else
	{
		handler = [[_LNPopupTransitionGenericCloseAnimator alloc] initWithTransitionView:userTransitionView userView:userView popupBar:self.popupBar popupContentView:self.popupContentView currentContentController:self.currentContentController containerController:self.containerController];
	}
	
	[handler animateWithAnimator:animator otherAnimations:otherAnimations];
	_AMRNativeMorphJoin(NO, triggeredByGesture, animator);
}

- (void)_transitionToState:(LNPopupPresentationState)state notifyDelegate:(BOOL)notifyDelegate animated:(BOOL)animated triggeredByGesture:(BOOL)triggeredByGesture velocity:(CGPoint)velocity allowPopupBarAlphaModification:(BOOL)allowBarAlpha allowFeedbackGeneration:(BOOL)allowFeedbackGeneration forceFeedbackGenerationAtStart:(BOOL)forceFeedbackAtStart completion:(void(^)(void))completion
{
	if(state == _popupControllerInternalState)
	{
		return;
	}
	
	if(_popupControllerInternalState == LNPopupPresentationStateBarPresented)
	{
		[_currentContentController beginAppearanceTransition:YES animated:NO];
		[UIView performWithoutAnimation:^{
			if(notifyDelegate == YES && state == _LNPopupPresentationStateTransitioning)
			{
				_popupContentView.hidden = NO;
				[_currentContentController _userFacing_viewWillAppear:NO];
			}
			
			[self.popupContentView _applyBackgroundEffectWithContentViewController:_currentContentController popupBar:self.popupBar];
			
			self.popupContentView.currentPopupContentViewController = _currentContentController;
			[self.popupContentView.contentView sendSubviewToBack:_currentContentController.view];
			
			[self.popupContentView.contentView setNeedsLayout];
			[self.popupContentView.contentView layoutIfNeeded];
			if(notifyDelegate == YES && state == _LNPopupPresentationStateTransitioning)
			{
				[_currentContentController _userFacing_viewIsAppearing:NO];
				[_currentContentController _userFacing_viewDidAppear:NO];
			}
		}];
		[_currentContentController endAppearanceTransition];
	};
	
	BOOL shouldNotifyDelegateWillClose = NO;
	if(_popupControllerPublicState == LNPopupPresentationStateOpen && state == LNPopupPresentationStateBarPresented)
	{
		[_currentContentController.view endEditing:YES];
		
		if(notifyDelegate)
		{
			shouldNotifyDelegateWillClose = YES;
		}
	}
	
	BOOL shouldNotifyDelegateWillOpen = NO;
	if(notifyDelegate && (_popupControllerPublicState == LNPopupPresentationStateBarPresented || _popupControllerPublicState == LNPopupPresentationStateBarHidden) && state == LNPopupPresentationStateOpen)
	{
		shouldNotifyDelegateWillOpen = YES;
	}
	
	if(state != _LNPopupPresentationStateTransitioning)
	{
		[self _start120HzHack];
	}
	
	LNPopupPresentationState stateAtStart = _popupControllerInternalState;
	LNPopupPresentationState publicStateAtStart = _popupControllerPublicState;
	_popupControllerInternalState = _LNPopupPresentationStateTransitioning;
	_popupControllerTargetState = state;
	
	// AMR (owner spec, round 8): announce the transition at the EXACT
	// gesture moment, with direction — the app-side driver otherwise notices
	// a frame late (morph starts at the stale dock frame = "art adjusts to
	// the bottom then goes to the final position"; NP art slot rides visible
	// for frames = art in two places; bar visibly flies instead of vanishing
	// to 0 immediately). Direction: open sweeps always START from
	// BarPresented; dismissals (and the pre-drag Transitioning setup, which
	// only runs when heading down) start from Open.
	// AMR (spike, native morph): decide ownership for THIS flight HERE, at the
	// announce, because the announce is the tick path's only chance to stand
	// down before it builds an overlay the seam would supersede a few
	// statements later. Same inputs the seam join uses, so the two agree:
	//   * a pre-drag / in-drag setup has no animator to ride -> fully tick;
	//   * a gesture release gets the spring animator -> native ART, tick GLASS
	//     (the tick owns the finger-exact shaping and the settle);
	//   * a tap -> native ART and GLASS.
	id<AMRNativeMorphHook> amrHook = _AMRNativeMorphHook();
	BOOL amrNativeFlight = (amrHook != nil && state != _LNPopupPresentationStateTransitioning);
	// Every CLOSE (tap or swipe) gives the glass to the driver: one spring, one value. Gesture
	// cancels back to open stay tick-owned.
	BOOL amrNativeGlass = (amrNativeFlight && (triggeredByGesture == NO || state == LNPopupPresentationStateBarPresented));
	// AMR (round 54): the pre-drag Transitioning setup is NOT a commit — the
	// finger is down and nothing app-side may start until release. `deferred`
	// tells the driver to record direction + baseline only.
	// AMR (owner bug, 2026-10-20): direction must come from the TARGET, not
	// from where the sheet happened to be when this call started. A drag
	// release arrives here with stateAtStart == Transitioning for BOTH a
	// commit and a cancel, so the old test labelled every release a dismiss.
	// A top-half cancel then ran the close art/bar/backdrop/corners while the
	// sheet opened: art jumped, bar hung from the top, bottom stayed black,
	// corners flipped round. state == Open is the open direction (tap open,
	// cancel); state == BarPresented is a close. The pre-drag setup is
	// Transitioning and is a dismiss setup by construction.
	BOOL amrOpening = (state == LNPopupPresentationStateOpen);
	[self.popupBar ln_amrAnnounceTransitionOpening:amrOpening
										 nativeArt:amrNativeFlight
										  nativeGlass:amrNativeGlass
										   deferred:(state == _LNPopupPresentationStateTransitioning)];
	
	BOOL resolvedIsAutomatic = NO;
	LNPopupInteractionStyle resolvedStyle = _LNPopupResolveInteractionStyleFromInteractionStyle(_containerController.popupInteractionStyle, _popupControllerPublicState, &resolvedIsAutomatic);
	
	void (^updatePopupBarAlpha)(void) = ^ {
		if(allowBarAlpha)
		{
			// AMR (owner spec, round 25): the OPEN state no longer squashes the
			// bar (frame height -> 0) and fades its container out. The bar is
			// part of the open stack again — "the music bar should hang at the
			// top of the glass shape when clicking" (glass -> bar contents ->
			// background blur -> NP UI) — so it rides the glass's top edge at
			// its real capsule size and the app-side chrome driver owns its
			// opacity (0 at open rest, 1 while flying, crossfaded into the
			// background blur as that ramps in from half way up). Every other
			// state keeps the framework's own behaviour.
			BOOL amrKeepBar = (state == LNPopupPresentationStateOpen);
			BOOL barLaidOut = (state < _LNPopupPresentationStateTransitioning) || amrKeepBar;
			CGRect frame = self.popupBar.frame;
			frame.size.height = barLaidOut ? _LNPopupBarHeightForPopupBar(self.popupBar) : 0.0;
			self.popupBar.frame = frame;
			self.popupBar.layoutContainer.alpha = barLaidOut ? 1.0 : 0.0;
		}
		else
		{
			self.popupBar.layoutContainer.alpha = 1.0;
		}
	};
	
	if(state == LNPopupPresentationStateBarPresented)
	{
		[self.popupBar _setTitleViewMarqueesPaused:NO];
	}
	
	void (^animationBlock)(void) = ^
	{
		if(shouldNotifyDelegateWillOpen == YES)
		{
			if(allowFeedbackGeneration == YES && (forceFeedbackAtStart || resolvedStyle == LNPopupInteractionStyleSnap))
			{
				[self _generateSoftFeedbackWithIntensity:0.9];
			}
			
			if(_LNCallDelegateObjectObjectBool(_containerController, _currentContentController, @selector(popupPresentationController:willOpenPopupWithContentController:animated:), animated) == NO)
			{
				_LNCallDelegateObjectBool(_containerController, @selector(popupPresentationControllerWillOpenPopup:animated:), animated);
			}
		}
		
		if(shouldNotifyDelegateWillClose == YES)
		{
			// AMR: no dismiss/close haptic (user request) — the rigid pop at
			// dismissal completion is removed; the opening haptic (willOpen)
			// is untouched.
			#if 0
			if(allowFeedbackGeneration == YES && (forceFeedbackAtStart || resolvedStyle == LNPopupInteractionStyleSnap))
			{
				[self _generateRigidFeedbackWithIntensity:0.9 force:NO];
			}
			#endif
			
			if(_LNCallDelegateObjectObjectBool(_containerController, _currentContentController, @selector(popupPresentationController:willClosePopupWithContentController:animated:), animated) == NO)
			{
				_LNCallDelegateObjectBool(_containerController, @selector(popupPresentationControllerWillClosePopup:animated:), animated);
			}
		}
		
		if(state != _LNPopupPresentationStateTransitioning)
		{
			updatePopupBarAlpha();
		}
		
		if(state == LNPopupPresentationStateOpen && stateAtStart == LNPopupPresentationStateBarPresented)
		{
			[UIView performWithoutAnimation:^{
				_popupContentView.hidden = NO;
			}];
			[_currentContentController _userFacing_viewWillAppear:animated];
		}
		
		if(state == LNPopupPresentationStateBarPresented)
		{
			[_currentContentController beginAppearanceTransition:NO animated:animated];
			[_currentContentController _userFacing_viewWillDisappear:animated];
		}
		
		[self _setContentToState:state animated:animated];
		[_containerController.view layoutIfNeeded];
		
		if(state == LNPopupPresentationStateOpen && stateAtStart == LNPopupPresentationStateBarPresented)
		{
			[_currentContentController _userFacing_viewIsAppearing:animated];
		}
	};
	
	void (^completionBlock)(UIViewAnimatingPosition) = ^(UIViewAnimatingPosition position) {
		// Spike: retire the native art overlay with the flight it rode. Runs for
		// BOTH outcomes — an interrupted flight must clear immediately, and an
		// early return here would strand the overlay on screen.
		_AMRNativeMorphFinish(position == UIViewAnimatingPositionEnd);
		if(position != UIViewAnimatingPositionEnd)
		{
			return;
		}
		
		if(state != _LNPopupPresentationStateTransitioning)
		{
			updatePopupBarAlpha();
		}
		
		if(state == LNPopupPresentationStateBarPresented)
		{
			[_currentContentController endAppearanceTransition];
			[_currentContentController _userFacing_viewDidDisappear:animated];
			
			// AMR (round 9): the close path now morphs the strip into the bar's
			// frame (see _repositionPopupContentMovingBottomBar), so there is
			// nothing left to animate here — the build-26 completion transform
			// stacked a SECOND shrink on the spring's own motion ("aggressive
			// vertical collapse"). Just reset any transform and hide the strip:
			// it already sits exactly on the capsule band, covered by the bar's
			// own (restored) glass.
			self.popupContentView.transform = CGAffineTransformIdentity;
			self.popupContentView.hidden = YES;
			
			[self _cleanupGestureRecognizersForController:_currentContentController];
			
			[_currentContentController.viewForPopupInteractionGestureRecognizer removeGestureRecognizer:self.popupContentView.popupInteractionGestureRecognizer];
			[self.popupBar.contentView addGestureRecognizer:self.popupContentView.popupInteractionGestureRecognizer];
			
			_popupContentView.accessibilityViewIsModal = NO;
			UIAccessibilityPostNotification(UIAccessibilityScreenChangedNotification, nil);
			
//			if(allowFeedbackGeneration == YES && (forceFeedbackAtStart == false && resolvedStyle != LNPopupInteractionStyleSnap))
//			{
//				[self _generateSoftFeedbackWithIntensity:0.8];
//			}
		}
		
		_popupControllerInternalState = state;
		if(state != _LNPopupPresentationStateTransitioning)
		{
			[_containerController _ln_setPopupPresentationState:state];
			[self _end120HzHack];
		}
		
		if(state == LNPopupPresentationStateBarPresented && _popupControllerPublicState == LNPopupPresentationStateBarPresented && publicStateAtStart != _popupControllerPublicState)
		{
			if(_LNCallDelegateObjectObjectBool(_containerController, _currentContentController, @selector(popupPresentationController:didClosePopupWithContentController:animated:), animated) == NO)
			{
				_LNCallDelegateObjectBool(_containerController, @selector(popupPresentationControllerDidClosePopup:animated:), animated);
			}
		}
		
		if(state == LNPopupPresentationStateOpen)
		{
			if(stateAtStart == LNPopupPresentationStateBarPresented)
			{
				[_currentContentController _userFacing_viewDidAppear:animated];
			}
			
			[self.popupBar _setTitleViewMarqueesPaused:YES];
			
			[self.popupBar removeGestureRecognizer:self.popupContentView.popupInteractionGestureRecognizer];
			[_currentContentController.viewForPopupInteractionGestureRecognizer addGestureRecognizer:self.popupContentView.popupInteractionGestureRecognizer];
			[self _fixupGestureRecognizersForController:_currentContentController];
			
			_popupContentView.accessibilityViewIsModal = YES;
			UIAccessibilityPostNotification(UIAccessibilityScreenChangedNotification, _popupContentView.popupCloseButton);
			
//			if(allowFeedbackGeneration == YES && (forceFeedbackAtStart == false && resolvedStyle != LNPopupInteractionStyleSnap))
//			{
//				[self _generateSoftFeedbackWithIntensity:0.8];
//			}
			
			if(_popupControllerPublicState == LNPopupPresentationStateOpen && publicStateAtStart != _popupControllerPublicState)
			{
				if(_LNCallDelegateObjectObjectBool(_containerController, _currentContentController, @selector(popupPresentationController:didOpenPopupWithContentController:animated:), animated) == NO)
				{
					_LNCallDelegateObjectBool(_containerController, @selector(popupPresentationControllerDidOpenPopup:animated:), animated);
				}
			}
		}
		
		if(completion)
		{
			completion();
		}
	};
	
//	[self _clearRunningPopupAnimators];
	
	_LNPopupTransitionView* transitionView;
	UIView<LNPopupTransitionView>* userView;
	if((self.popupBar.resolvedIsCompact == NO || self.popupBar.resolvedIsFloating) &&
	   // AMR TEST 1d: the app uses .drag; without it the art transition target was never requested.
	   (resolvedStyle == LNPopupInteractionStyleSnap || resolvedStyle == LNPopupInteractionStyleDrag || resolvedIsAutomatic == YES) &&
	   ((stateAtStart == LNPopupPresentationStateBarPresented && state == LNPopupPresentationStateOpen) ||
		(state == LNPopupPresentationStateBarPresented)))
	{
		//Normally, only LNPopupUI should provide a custom transition view
		transitionView = [self _customTransitionViewForTransitionFromState:publicStateAtStart toState:state userView:&userView];
		
		if(transitionView == nil)
		{
			userView = (id)[self _supportedUserViewForTransitionFromState:publicStateAtStart toState:state];
		}
	}
	
	// Measured, not chosen: 0.45s.
	//
	// This was `0.5 / 0.75` = 0.667s, a historical "AMR 0.75x, run at 3/4
	// speed" tuning applied to the FRAMEWORK's animation, i.e. to the sheet
	// itself. That made the whole open 48% slower than the recording we are
	// matching, and no amount of tuning inside NativeMorphDriver could fix it
	// — the driver is handed this duration (`[hook setFlightDuration:
	// animator.duration]`) and can only follow it.
	//
	// The number comes from the owner's reference recording (2026-10-28 22:23,
	// Donda tap-open): scripts/motion-extract/segment.py tracks the popover's
	// leading edge by coverage and finds it moving across frames 187..214 at
	// 60fps = 0.450s exactly, travelling 371 -> 0 px of 422.
	//
	// The owner's earlier "the ascent should read quicker" ask is honoured by
	// this change too, not overridden by it: 0.45s is quicker than the 0.667s
	// that shipped, which is the direction that ask pointed.
	// AMR TEST 1d: 0.45 too fast, 0.9 "wayy too slow" (owner) -> compromise 0.65s open, 0.52s close.
	CGFloat animationDuration = 0.65;
	// AMR: down faster than up (owner: ascent reads quicker). The close flight
	// runs ~20% quicker than open.
	// AMR TEST 1g: Apple's close main motion is ~0.22s, then the glass settles; 0.52 read slow.
	if(state == LNPopupPresentationStateBarPresented) { animationDuration = 0.40; }
#if DEBUG
	if(__LNEnableSlowTransitionsDebug())
	{
		animationDuration = 4.0;
	}
#endif

	if(state != _LNPopupPresentationStateTransitioning)
	{
//		auto vector = CGVectorMake(0.0, triggeredByGesture ? velocity.y / (3 * self.popupContentView.bounds.size.height) : 0.0);
//		NSLog(@"ANIM %@ %@", @(velocity), @(vector.dy));
		// Damping measured from the reference recording, not assumed.
		//
		// A tap used to be dampingRatio 1.0 — critically damped, the only
		// curve UIKit offers that never overshoots, which is why the open read
		// as a linear push rather than a spring. Fitting the recorded edge
		// track (fast rise to ~93% in 0.13s, then a long slow settle) against
		// candidate models gives zeta 0.78 at omega 14 rad/s: slightly
		// under-damped, the shape of a spring settling rather than easing.
		// rmse 0.098 vs 0.120 for easeOutCubic and 0.089 linear on the
		// leap-free window; the spring wins on shape.
		//
		// 0.78 is kept (not the naive 1.0) because that is what the recording
		// shows. Gesture releases stay 0.87 — a finger throw carries velocity
		// this tap case has none of.
		// AMR TEST 1: Apple's open has NO overshoot (owner + HD trace); 0.78 overshot 14pt.
		// Opens from the bar are critically damped; closes keep their spring.
		CGFloat amrDamping = stateAtStart == LNPopupPresentationStateBarPresented ? 1.0 : (triggeredByGesture ? 0.87 : 0.78);
		id<UITimingCurveProvider> parameters = [[UISpringTimingParameters alloc] initWithDampingRatio:amrDamping initialVelocity:{}];
		if(state == LNPopupPresentationStateBarPresented)
		{
			// AMR close (HD trace f106-135): tap and swipe are ONE spring, zeta 0.8 (bounce 0.2) —
			// the same value NativeMorphDriver's glass frame spring uses. A swipe only adds the
			// finger's velocity, normalized by the travel left.
			// Nov 10 2026, owner's recordings frame by frame: Apple's close (from release) fits an
			// ease-out cubic over 0.27s (u = 0.20/0.48/0.67/0.83/0.91 at frames 1/3/5/7/9). The 0.5s
			// spring docked ~9 frames later with the tall art hanging near the top (owner: "closes slower").
			animationDuration = 0.27;
			parameters = [[UICubicTimingParameters alloc] initWithControlPoint1:CGPointMake(0.215, 0.61) controlPoint2:CGPointMake(0.355, 1.0)];
		}
		if(stateAtStart == LNPopupPresentationStateBarPresented && state == LNPopupPresentationStateOpen)
		{
			// AMR TEST 1h: Apple's tap-open is a fast-start ease-out, u = 1 - e^(-t/0.096s), fitted to
			// the owner's HD trace (99% at 0.44s, matching the ~0.47s visible end). Expressed as a FIXED
			// 0.50s cubic (rmse 0.003 vs that exponential). 1g's mass/stiffness spring reported duration
			// NaN and was cut off at ~0.32s / 92% — the "snap at the end".
			// Nov 10 2026, owner's recordings frame by frame (box top, 60 fps): Apple's open is an
			// ease-out cubic over ~0.40s (u = 0.09/0.31/0.51/0.79/0.92 at frames 1/3/5/9/13). The old
			// 0.50s (0.16,0.85,0.38,1) curve ran ahead for 4 frames, then crawled ~25pt behind.
			animationDuration = 0.40;
			parameters = [[UICubicTimingParameters alloc] initWithControlPoint1:CGPointMake(0.215, 0.61) controlPoint2:CGPointMake(0.355, 1.0)];
		}
		
//		if(triggeredByGesture && vector.dy != 0.0)
//		{
//			parameters = [[UISpringTimingParameters alloc] initWithDampingRatio:0.9 initialVelocity:vector];
//		}
		_runningPopupAnimation = [[UIViewPropertyAnimator alloc] initWithDuration:animationDuration timingParameters:parameters];
		_runningPopupAnimation.userInteractionEnabled = state == LNPopupPresentationStateOpen;
		
		if(stateAtStart == LNPopupPresentationStateBarPresented)
		{
			[self animateOpenTransitionIfNeededWithAnimator:_runningPopupAnimation customTransitionView:transitionView userViewForTransition:userView otherAnimations:animationBlock triggeredByGesture:triggeredByGesture];
		}
		else if(state == LNPopupPresentationStateBarPresented)
		{
			[self animateCloseTransitionIfNeededWithAnimator:_runningPopupAnimation customTransitionView:transitionView userViewForTransition:userView otherAnimations:animationBlock triggeredByGesture:triggeredByGesture];
		}
		else
		{
			[_runningPopupAnimation addAnimations:animationBlock];
		}
		
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-retain-cycles"
		[_runningPopupAnimation addCompletion:completionBlock];
		[_runningPopupAnimation addCompletion:^(UIViewAnimatingPosition finalPosition) {
			_runningPopupAnimation = nil;
			if(animated)
			{
				[self _endTransitioningLock];
			}
		}];
#pragma clang diagnostic pop
		[self _addEventQueueResumptionStep:_runningPopupAnimation];
		
		if(animated)
		{
			[self _beginTransitionLockWithUserInteractionEnabled:state == LNPopupPresentationStateOpen];
		}
		
		[_runningPopupAnimation startAnimation];
		
		if(animated == NO)
		{
			UIViewPropertyAnimator* retained = _runningPopupAnimation;
			[retained stopAnimation:NO];
			[retained finishAnimationAtPosition:UIViewAnimatingPositionEnd];
		}
	}
}

- (void)_popupBarLongPressGestureRecognized:(UILongPressGestureRecognizer*)lpgr
{
	if(self.popupBar.customBarViewController != nil && self.popupBar.customBarViewController.wantsDefaultHighlightGestureRecognizer == NO)
	{
		return;
	}
	
	switch(lpgr.state)
	{
		case UIGestureRecognizerStateBegan:
			[self.popupBar setHighlighted:YES animated:YES];
			break;
		case UIGestureRecognizerStateCancelled:
		case UIGestureRecognizerStateEnded:
			[self.popupBar setHighlighted:NO animated:YES];
			break;
		default:
			break;
	}
}

- (void)_beginTransitionLockWithUserInteractionEnabled:(BOOL)userInteractionEnabled
{
	[UIViewController _ln_beginTransitioningLockWithWindow:_containerController.view.window userInteractionsEnabled:userInteractionEnabled allowedViews:@[self.popupBar, self.popupContentView] lockRotation:_lockedRotationWindow == nil];
	_lockedRotationWindow = _containerController.view.window;
}

- (void)_endTransitioningLock
{
//	NSLog(@"_endTransitioningLock %@", _lockedRotationWindow);
	if(_lockedRotationWindow)
	{
		[UIViewController _ln_endTransitioningLockWithWindow:_lockedRotationWindow unlockingRotation:YES];
		_lockedRotationWindow = nil;
	}
}

- (void)_popupBarTapGestureRecognized:(UITapGestureRecognizer*)tgr
{
	if(self.popupBar.customBarViewController != nil && self.popupBar.customBarViewController.wantsDefaultTapGestureRecognizer == NO)
	{
		return;
	}
	
	switch(tgr.state)
	{
		case UIGestureRecognizerStateEnded:
		{
			[_containerController.view setNeedsLayout];
			[_containerController.view layoutIfNeeded];
			_gesturesIgnored = YES;
			[self openPopupAnimated:YES completion:^{
				_gesturesIgnored = NO;
			}];
		}	break;
		default:
			break;
	}
}

- (void)_popupBarPresentationByUserPanGestureHandler_began:(UIPanGestureRecognizer*)pgr
{
	if(LNPopupBar.isCatalystApp)
	{
		UIEvent* event = self.popupBar.window._ln_currentEvent;
		if(event != nil && event.type == 22 /*NSEventTypeScrollWheel*/)
		{
			return;
		}
	}
	
	if(self.popupBar.customBarViewController != nil && self.popupBar.customBarViewController.wantsDefaultPanGestureRecognizer == NO)
	{
		return;
	}
	
	LNPopupInteractionStyle resolvedStyle = _LNPopupResolveInteractionStyleFromInteractionStyle(_containerController.popupInteractionStyle, _popupControllerPublicState, nullptr);
	// AMR (animation spec Q8/invariant 3): the content strip must stay SQUARE
	// during every visible transition moment — screen-corner rounding here
	// made the background blur's corners rounded mid-drag. At fullscreen the
	// physical screen rounds the corners invisibly, which is exactly the
	// owner-specified behavior.
	
	if(resolvedStyle == LNPopupInteractionStyleNone)
	{
		//Ignore all events.
		return;
	}
	
	if(resolvedStyle == LNPopupInteractionStyleScroll && [pgr.view isKindOfClass:UIScrollView.class] == NO)
	{
		//Ignore non-scroll events.
		return;
	}
	
	[self _start120HzHack];
	[self _beginTransitionLockWithUserInteractionEnabled:YES];
	
	CGPoint velocity = [pgr velocityInView:self.popupBar];
	BOOL isVertical = fabs(velocity.y) > fabs(velocity.x);
	
	if(resolvedStyle == LNPopupInteractionStyleSnap)
	{
		if((_popupControllerInternalState == LNPopupPresentationStateBarPresented && isVertical && velocity.y < 0))
		{
			[self _end120HzHack];
			
			pgr.enabled = NO;
			pgr.enabled = YES;
			
			_gesturesIgnored = YES;
			dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.15 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
				[self openPopupAnimated:YES completion:^{
					_gesturesIgnored = NO;
				}];
			});
		}
		else if((_popupControllerInternalState == LNPopupPresentationStateBarPresented && [pgr velocityInView:self.popupBar].y > 0))
		{
			[self _end120HzHack];
			[self _endTransitioningLock];
			
			pgr.enabled = NO;
			pgr.enabled = YES;
		}
		else
		{
			[self _end120HzHack];
			[self _endTransitioningLock];
		}
	}
	
	if(resolvedStyle == LNPopupInteractionStyleDrag && _popupControllerInternalState == LNPopupPresentationStateBarPresented && (isVertical == NO || [pgr velocityInView:self.popupBar].y > 0))
	{
		[self _end120HzHack];
		[self _endTransitioningLock];
		
		pgr.enabled = NO;
		pgr.enabled = YES;
	}
	
	// AMR (owner spec, round 13): an OPEN swipe on the bar NEVER finger-
	// tracks. Commit immediately — exactly like the tap path — so the
	// owner can never hold the opening animation at a frame; swipe-up and
	// tap are the same animation (invariant 1). The strip sweeps the full
	// choreography under the spring from the commit.
	if(_popupControllerInternalState == LNPopupPresentationStateBarPresented && isVertical && velocity.y < 0 && resolvedStyle != LNPopupInteractionStyleNone && resolvedStyle != LNPopupInteractionStyleScroll)
	{
		[self _end120HzHack];
		
		pgr.enabled = NO;
		pgr.enabled = YES;
		
		_gesturesIgnored = YES;
		[self openPopupAnimated:YES completion:^{
			_gesturesIgnored = NO;
		}];
	}
}

- (CGFloat)rubberbandFromHeight:(CGFloat)height
{
	/*
	 f(x, d, c) = (x * d * c) / (d + c * x)
	 
	 where,
	 x – distance from the edge
	 c – constant (UIScrollView uses 0.55)
	 d – dimension, either width or height
	 */
	CGFloat c = _containerController.popupSnapPercent, x = height, d = self.popupBar.superview.bounds.size.height;
	
	return (x * d * c) / (d + c * x);
}

- (void)_popupBarPresentationByUserPanGestureHandler_changed:(UIPanGestureRecognizer*)pgr
{
	if(LNPopupBar.isCatalystApp && self.popupBar.window._ln_currentEvent.type == 22 /*NSEventTypeScrollWheel*/)
	{
		return;
	}
	
	LNPopupInteractionStyle resolvedStyle = _LNPopupResolveInteractionStyleFromInteractionStyle(_containerController.popupInteractionStyle, _popupControllerPublicState, nullptr);
	
	if(resolvedStyle == LNPopupInteractionStyleNone)
	{
		//Ignore all events.
		return;
	}
	
	if(resolvedStyle == LNPopupInteractionStyleScroll && [pgr.view isKindOfClass:UIScrollView.class] == NO)
	{
		//Ignore non-scroll events.
		return;
	}
	
	CGPoint translation = [pgr translationInView:pgr.view];
	BOOL isVerticalPan = fabs(translation.y) > fabs(translation.x);
	
	if(CGPointEqualToPoint(translation, CGPointZero))
	{
		return;
	}
	
	if(pgr != _popupContentView.popupInteractionGestureRecognizer)
	{
		UIScrollView* possibleScrollView = (id)pgr.view;
		if([possibleScrollView isKindOfClass:[UIScrollView class]] && [NSStringFromClass(pgr.class) hasPrefix:@"UIScrollView"] && !LNPopupBar.isCatalystApp)
		{
			//If not scrolling only vertically, ignore the scroll view's pan gesture recognizer.
			if(possibleScrollView._ln_scrollingOnlyVertically == NO)
			{
				if(isVerticalPan == NO)
				{
					_popupContentView.popupInteractionGestureRecognizer.enabled = NO;
					_popupContentView.popupInteractionGestureRecognizer.enabled = YES;
				}
				else if(_dismissGestureStarted == YES)
				{
					pgr.enabled = NO;
					pgr.enabled = YES;
				}
				
				return;
			}
			
			id<UIGestureRecognizerDelegate> delegate = _popupContentView.popupInteractionGestureRecognizer.delegate;
			
			if(([delegate respondsToSelector:@selector(gestureRecognizer:shouldRequireFailureOfGestureRecognizer:)] && [delegate gestureRecognizer:_popupContentView.popupInteractionGestureRecognizer shouldRequireFailureOfGestureRecognizer:pgr] == YES) ||
			   ([delegate respondsToSelector:@selector(gestureRecognizer:shouldRecognizeSimultaneouslyWithGestureRecognizer:)] && [delegate gestureRecognizer:_popupContentView.popupInteractionGestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:pgr] == NO) ||
			   (_dismissGestureStarted == NO && (possibleScrollView._ln_isAtTop == NO || translation.y < 0)))
			{
				return;
			}
			
			if(_dismissGestureStarted == NO)
			{
				_dismissScrollViewStartingContentOffset = possibleScrollView.contentOffset.y;
			}
			
			if(_popupBar.frame.origin.y > _cachedOpenPopupFrame.origin.y)
			{
				possibleScrollView.contentOffset = CGPointMake(possibleScrollView.contentOffset.x, _dismissScrollViewStartingContentOffset);
			}
		}
		else
		{
			return;
		}
	}
	
	if(_dismissGestureStarted == NO && (resolvedStyle == LNPopupInteractionStyleDrag || resolvedStyle == LNPopupInteractionStyleScroll || _popupControllerInternalState > LNPopupPresentationStateBarPresented))
	{
		// AMR: no haptic when the OPEN popup is dragged down to dismiss —
		// feedback only for the bar drag-up (opening) case.
		BOOL allowFeedback = (_popupControllerInternalState == LNPopupPresentationStateBarPresented && translation.y < 0);
		
		if(resolvedStyle != LNPopupInteractionStyleSnap && allowFeedback)
		{
			[self _generateSoftFeedbackWithIntensity:0.8];
		}
		
		_lastSeenMovement = CACurrentMediaTime();
		BOOL prevState = self.popupBar.barHighlightGestureRecognizer.enabled;
		self.popupBar.barHighlightGestureRecognizer.enabled = NO;
		self.popupBar.barHighlightGestureRecognizer.enabled = prevState;
		// AMR (round 14, trace-proven ¼-bar killer): the OPEN commit zeroed
		// the bar's frame height (updatePopupBarAlpha, Open state). The
		// dismiss drag then traveled a ZERO-HEIGHT bar — alpha 1 at ¼ yet
		// physically invisible. Restore the real capsule geometry BEFORE the
		// drag location is captured.
		CGRect amrBarFrame = self.popupBar.frame;
		CGFloat amrBarHeight = _LNPopupBarHeightForPopupBar(self.popupBar);
		if(amrBarFrame.size.height != amrBarHeight)
		{
			amrBarFrame.size.height = amrBarHeight;
			self.popupBar.frame = amrBarFrame;
		}
		self.popupBar.layoutContainer.alpha = 1.0;
		_lastPopupBarLocation = self.popupBar.center;
		
		_statusBarThresholdDir = _popupControllerInternalState == LNPopupPresentationStateOpen ? 1 : -1;
		
		_stateBeforeDismissStarted = _popupControllerInternalState;
		
		[self _transitionToState:_LNPopupPresentationStateTransitioning notifyDelegate:YES animated:NO triggeredByGesture:NO velocity:CGPointZero allowPopupBarAlphaModification:YES allowFeedbackGeneration:NO forceFeedbackGenerationAtStart:NO completion:nil];
		
		_cachedDefaultFrame = [_containerController _defaultFrameForBottomDockingViewForPopupBar:_popupBar];
		if(LNPopupEnvironmentHasGlass())
		{
			_cachedInsets = UIEdgeInsetsZero;
		}
		else
		{
			_cachedInsets = [_containerController insetsForBottomDockingView];
		}
		_cachedOpenPopupFrame = [self _frameForOpenPopupBar];
		
		_dismissGestureStarted = YES;
		// AMR (owner spec, round 53): the app-side morph driver must hold its
		// flight open while the finger is down — reaching the dock (p ~ 0)
		// mid-drag otherwise reads as "flight over" and the teardown
		// (overlay retired, glass ended, chrome restored) plays before
		// release. The driver holds on this signal until the release post.
		[[NSNotificationCenter defaultCenter] postNotificationName:@"LNPopupBarAMRInteractiveDrag" object:nil userInfo:@{@"active": @(YES)}];
		
		if(pgr != _popupContentView.popupInteractionGestureRecognizer)
		{
			_dismissStartingOffset = [pgr translationInView:self.popupBar.superview].y;
		}
		else
		{
			_dismissStartingOffset = 0;
		}
	}
	
	if(_dismissGestureStarted == YES)
	{
		CGFloat targetCenterY = MIN(_lastPopupBarLocation.y + [pgr translationInView:self.popupBar.superview].y, _cachedDefaultFrame.origin.y - self.popupBar.frame.size.height / 2 - _cachedInsets.bottom) - _dismissStartingOffset;
		targetCenterY = MAX(targetCenterY, _cachedOpenPopupFrame.origin.y + self.popupBar.frame.size.height / 2);
		
		CGFloat realTargetCenterY = targetCenterY;
		
		if(resolvedStyle == LNPopupInteractionStyleSnap)
		{
			//Rubberband the pull gesture in snap mode.
			targetCenterY = [self rubberbandFromHeight:targetCenterY];
			
			//Offset the rubberband pull so that it starts where it should.
			targetCenterY -= (self.popupBar.frame.size.height / 2) + [self rubberbandFromHeight:self.popupBar.frame.size.height / -2];
		}
		
		CGFloat currentCenterY = self.popupBar.center.y;
		
		self.popupBar.center = CGPointMake(self.popupBar.center.x, targetCenterY);
		[self _repositionPopupContentMovingBottomBar:(resolvedStyle == LNPopupInteractionStyleDrag || resolvedStyle == LNPopupInteractionStyleScroll) animated:YES];
		_lastSeenMovement = CACurrentMediaTime();
		
		[_popupContentView.popupCloseButton _setButtonContainerTransitioning];
		
		if(resolvedStyle == LNPopupInteractionStyleSnap && realTargetCenterY / self.popupBar.superview.bounds.size.height > _containerController.popupSnapPercent)
		{
			_dismissGestureStarted = NO;
			[[NSNotificationCenter defaultCenter] postNotificationName:@"LNPopupBarAMRInteractiveDrag" object:nil userInfo:@{@"active": @(NO)}];
			
			pgr.enabled = NO;
			pgr.enabled = YES;
			
			_popupContentView.popupInteractionGestureRecognizer.enabled = NO;
			_popupContentView.popupInteractionGestureRecognizer.enabled = YES;
			
			_gesturesIgnored = YES;
			// Match the open path: only force feedback at start in snap style, so a
			// drag-style swipe doesn't get both the drag-start haptic and a commit haptic.
			[self closePopupAnimated:YES triggeredByGesture:YES velocity:[pgr velocityInView:pgr.view] allowFeedbackGeneration:YES forceFeedbackGenerationAtStart:resolvedStyle == LNPopupInteractionStyleSnap completion:^ {
				[_popupContentView.popupCloseButton _setButtonContainerStationary];
				_gesturesIgnored = NO;
			}];
		}
		
		CGFloat statusBarHeightThreshold = [LNPopupController _statusBarHeightForView:_containerController.view] / 2.0;
		
		if((_statusBarThresholdDir == 1 && currentCenterY < targetCenterY && _popupContentView.frame.origin.y >= statusBarHeightThreshold)
		   || (_statusBarThresholdDir == -1 && currentCenterY > targetCenterY && _popupContentView.frame.origin.y < statusBarHeightThreshold))
		{
			_statusBarThresholdDir = -_statusBarThresholdDir;
			
			[UIView animateWithDuration:0.3 delay:0.0 usingSpringWithDamping:500 initialSpringVelocity:0 options:0 animations:^{
				[_containerController setNeedsStatusBarAppearanceUpdate];
				[_containerController setNeedsUpdateOfHomeIndicatorAutoHidden];
			} completion:nil];
		}
	}
}

- (void)_popupBarPresentationByUserPanGestureHandler_endedOrCancelled:(UIPanGestureRecognizer*)pgr
{
	if(_dismissGestureStarted == NO)
	{
		[self _end120HzHack];
		[self _endTransitioningLock];
	}
	else
	{
		LNPopupInteractionStyle resolvedStyle = _LNPopupResolveInteractionStyleFromInteractionStyle(_containerController.popupInteractionStyle, _popupControllerPublicState, nullptr);
		
		LNPopupPresentationState targetState;
		if(resolvedStyle == LNPopupInteractionStyleSnap)
		{
			targetState = _popupControllerPublicState;
		}
		else
		{
			targetState = _stateBeforeDismissStarted;
		}
		
		// AMR (owner spec, round 12): an OPEN drag always completes to
		// fullscreen, regardless of where the finger lifts — the owner must
		// never be able to "hold" the opening animation at a frame. (Tap
		// already opens; a downward swipe on the docked bar never starts the
		// open drag, so nothing else changes.)
		if(_stateBeforeDismissStarted == LNPopupPresentationStateBarPresented)
		{
			targetState = LNPopupPresentationStateOpen;
		}
		else if(resolvedStyle == LNPopupInteractionStyleDrag || resolvedStyle == LNPopupInteractionStyleScroll)
		{
			// AMR (owner spec, round 52): a dismiss drag only COMMITS when the
			// SHEET is in the bottom half of the screen; releasing with the
			// sheet still above the midpoint springs back to fullscreen. The
			// sheet tracks the finger during the drag; only release commits or
			// cancels. The 20pt dead zone keeps tap/wiggle releases on an open
			// sheet from dismissing; below it the framework's velocity/
			// threshold logic runs unchanged.
			BOOL amrDecidedByReleasePoint = NO;
			if(_stateBeforeDismissStarted == LNPopupPresentationStateOpen)
			{
				CGFloat amrTravel = fabs([pgr translationInView:_containerController.view].y);
				if(amrTravel > 20.0)
				{
					// Owner (2026-10-20): judge the SHEET, not the finger. A
					// low grab plus a small drag put the finger below the
					// midpoint while the sheet was still more than half open,
					// so 1/4-screen drags dismissed. percent > 0.5 = sheet top
					// above the screen midpoint = spring back; < 0.5 = dismiss.
					// A forceful flick overrides position: down dismisses, up
					// springs back (owner: "swipe down with force" must swipe).
					CGFloat amrPercent = [self _percentFromPopupBar];
					CGFloat amrVelocity = [pgr velocityInView:_containerController.view].y;
					const CGFloat amrFlickVelocity = 650.0;
					if(amrVelocity > amrFlickVelocity)
					{
						targetState = LNPopupPresentationStateBarPresented;
					}
					else if(amrVelocity < -amrFlickVelocity)
					{
						targetState = LNPopupPresentationStateOpen;
					}
					else
					{
						targetState = amrPercent > 0.5 ? LNPopupPresentationStateOpen : LNPopupPresentationStateBarPresented;
					}
					amrDecidedByReleasePoint = YES;
				}
			}
			if(amrDecidedByReleasePoint == NO)
			{
			CGFloat barTransitionPercent = [self _percentFromPopupBar];
			BOOL hasPassedHeighThreshold = _stateBeforeDismissStarted == LNPopupPresentationStateBarPresented ? barTransitionPercent > LNPopupBarGestureHeightPercentThreshold : barTransitionPercent < (1.0 - LNPopupBarGestureHeightPercentThreshold);
			CGFloat panVelocity = [pgr velocityInView:_containerController.view].y;
			
			if(panVelocity <= 0)
			{
				if(_stateBeforeDismissStarted == LNPopupPresentationStateOpen && barTransitionPercent < 0.5)
				{
					targetState = LNPopupPresentationStateBarPresented;
				}
				else
				{
					targetState = LNPopupPresentationStateOpen;
				}
			}
			else if(panVelocity > 0 && barTransitionPercent != 1.0)
			{
				targetState = LNPopupPresentationStateBarPresented;
			}
			else if(hasPassedHeighThreshold == YES)
			{
				targetState = _stateBeforeDismissStarted == LNPopupPresentationStateBarPresented ? LNPopupPresentationStateOpen : LNPopupPresentationStateBarPresented;
			}
			}
		}
		
		[_popupContentView.popupCloseButton _setButtonContainerStationary];
		_gesturesIgnored = YES;
		if(targetState == LNPopupPresentationStateOpen)
		{
			// AMR (owner bug, 2026-10-21): a drag that began at Open and is
			// released back to Open is a CANCELLED dismiss. Tell the driver
			// BEFORE the open animator is built so it can (a) seed the art
			// from the live now-playing slot, not the music bar, and (b) keep
			// the bar/capsule hidden on the way back. The later transition
			// announce is not guaranteed on every path, so this is the
			// authoritative cancel edge.
			if(_stateBeforeDismissStarted == LNPopupPresentationStateOpen)
			{
				id<AMRNativeMorphHook> amrCancelHook = _AMRNativeMorphHook();
				if(amrCancelHook != nil)
				{
					[amrCancelHook prepareCancelOpen];
				}
			}
			[self openPopupAnimated:YES allowFeedbackGeneration:targetState != _stateBeforeDismissStarted forceFeedbackGenerationAtStart:resolvedStyle == LNPopupInteractionStyleSnap trollState:resolvedStyle == LNPopupInteractionStyleSnap completion:^{
				self.popupContentView.applyScreenCorners = NO;
				_gesturesIgnored = NO;
			}];
		}
		else
		{
			[self closePopupAnimated:YES triggeredByGesture:YES velocity:[pgr velocityInView:pgr.view] allowFeedbackGeneration:targetState != _stateBeforeDismissStarted forceFeedbackGenerationAtStart:resolvedStyle == LNPopupInteractionStyleSnap completion:^{
				self.popupContentView.applyScreenCorners = NO;
				_gesturesIgnored = NO;
			}];
		}
	}
	
	_dismissGestureStarted = NO;
	// AMR (round 53): release — the driver may now end the flight.
	[[NSNotificationCenter defaultCenter] postNotificationName:@"LNPopupBarAMRInteractiveDrag" object:nil userInfo:@{@"active": @(NO)}];
}

- (void)_popupBarPresentationByUserPanGestureHandler:(UIPanGestureRecognizer*)pgr
{
	if(_dismissalOverride || _gesturesIgnored)
	{
		return;
	}
	
	switch(pgr.state)
	{
		case UIGestureRecognizerStateBegan:
			[self _popupBarPresentationByUserPanGestureHandler_began:pgr];
			break;
		case UIGestureRecognizerStateChanged:
			[self _popupBarPresentationByUserPanGestureHandler_changed:pgr];
			break;
		case UIGestureRecognizerStateEnded:
		case UIGestureRecognizerStateCancelled:
			[self _popupBarPresentationByUserPanGestureHandler_endedOrCancelled:pgr];
			break;
		default:
			break;
	}
}

- (UIBarPosition)positionForBar:(id <UIBarPositioning>)bar
{
	return UIBarPositionAny;
}

- (void)_closePopupContent
{
	[self closePopupAnimated:YES completion:nil];
}

- (void)_reconfigureBarItems
{
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
	[self.popupBar setLeadingBarButtonItems:_currentPopupItem.leadingBarButtonItems];
	[self.popupBar setTrailingBarButtonItems:_currentPopupItem.trailingBarButtonItems];
#pragma clang diagnostic pop
}

- (void)_popupItem:(LNPopupItem*)popupItem didChangeToValue:(id)value forKey:(NSString*)key
{
	if(self.popupBar.customBarViewController)
	{
		[self.popupBar.customBarViewController popupItemDidUpdate];
	}
	else
	{
		NSString* reconfigureSelector = [NSString stringWithFormat:@"_popupItem_update_%@", key];
		
		if([self respondsToSelector:NSSelectorFromString(reconfigureSelector)])
		{
			void (*configureDispatcher)(id, SEL) = (void(*)(id, SEL))objc_msgSend;
			configureDispatcher(self, NSSelectorFromString(reconfigureSelector));
		}
		else
		{
			[self.popupBar setValue:value forKey:key];
		}
	}
}

- (void)_reconfigureContentWithOldContentController:(__kindof UIViewController*)oldContentController newContentController:(__kindof UIViewController*)newContentController
{
	if(oldContentController == newContentController)
	{
		return;
	}
	
	if(_popupControllerInternalState > LNPopupPresentationStateBarPresented)
	{
		[oldContentController beginAppearanceTransition:NO animated:NO];
		[oldContentController _userFacing_viewWillDisappear:NO];
		[newContentController beginAppearanceTransition:YES animated:NO];
		[newContentController _userFacing_viewWillAppear:NO];
	}
	
	_LNPopupTransitionCoordinator* coordinator = [_LNPopupTransitionCoordinator new];
	[newContentController willTransitionToTraitCollection:_containerController.traitCollection withTransitionCoordinator:coordinator];
	[newContentController viewWillTransitionToSize:_containerController.view.bounds.size withTransitionCoordinator:coordinator];
	newContentController.view.translatesAutoresizingMaskIntoConstraints = YES;
	newContentController.view.autoresizingMask = UIViewAutoresizingNone;
	newContentController.view.frame = _containerController.view.bounds;
	newContentController.view.clipsToBounds = NO;
	
	self.popupContentView.currentPopupContentViewController = newContentController;
	
	[self _addContentControllerSubview:newContentController];
	
	if(oldContentController != nil)
	{
		[self.popupContentView.contentView insertSubview:newContentController.view belowSubview:oldContentController.view];
	}
	else
	{
		[self.popupContentView.contentView sendSubviewToBack:newContentController.view];
	}
	
	[self _removeContentControllerFromContentView:oldContentController];
	
	if(_popupControllerInternalState > LNPopupPresentationStateBarPresented)
	{
		[newContentController _userFacing_viewIsAppearing:NO];
		[newContentController _userFacing_viewDidAppear:NO];
		[newContentController endAppearanceTransition];
		[oldContentController _userFacing_viewDidDisappear:NO];
		[oldContentController endAppearanceTransition];
		
		UIAccessibilityPostNotification(UIAccessibilityScreenChangedNotification, nil);
		
		[self _cleanupGestureRecognizersForController:oldContentController];
		[self _fixupGestureRecognizersForController:newContentController];
	}
	
	if(_popupControllerPublicState == LNPopupPresentationStateOpen)
	{
		[newContentController.viewForPopupInteractionGestureRecognizer addGestureRecognizer:self.popupContentView.popupInteractionGestureRecognizer];
	}
	
	_currentContentController = newContentController;
	
	if(self.popupBar.usesContentControllersAsDataSource)
	{
		[self _commitPopupItem:newContentController.popupItem updateContainerController:NO notifyDelegate:NO];
	}
	else
	{
		newContentController.popupItem = self.popupBar.popupItem;
	}
}

- (void)_commitPopupItem:(LNPopupItem*)newPopupItem updateContainerController:(BOOL)update notifyDelegate:(BOOL)notify
{
	if(_currentPopupItem == newPopupItem)
	{
		return;
	}
	
	LNPopupItem* previousItem = _currentPopupItem;
	previousItem.itemDelegate = nil;
	_currentPopupItem = newPopupItem;
	_currentPopupItem.itemDelegate = self;
	
	[self.popupBar _setPopupItem:_currentPopupItem];
	
	if(update)
	{
		_currentContentController.popupItem = newPopupItem;
	}
	
	if(notify && [self.popupBar.delegate respondsToSelector:@selector(popupBar:didDisplayPopupItem:previousPopupItem:)])
	{
		[self.popupBar.delegate popupBar:self.popupBar didDisplayPopupItem:newPopupItem previousPopupItem:previousItem];
	}
	
	if(self.popupBar.customBarViewController != nil)
	{
		if([self.popupBar.customBarViewController respondsToSelector:@selector(popupItemDidChange:)])
		{
			[self.popupBar.customBarViewController popupItemDidChange:previousItem];
		}
		else
		{
			[self.popupBar.customBarViewController popupItemDidUpdate];
		}
	}
	else
	{
		for(NSString* key in __LNPopupItemObservedKeys)
		{
			[self _popupItem:_currentPopupItem didChangeToValue:[_currentPopupItem valueForKey:key] forKey:key];
		}
	}
}

- (void)_configurePopupBarFromBottomBar
{
	[self _configurePopupBarFromBottomBarModifyingGroupingIdentifier:YES];
}

- (void)_configurePopupBarFromBottomBarModifyingGroupingIdentifier:(BOOL)modifyingGroupingIdentifier
{
	if(ln_unavailable(iOS 17.0, *))
	{
		if(modifyingGroupingIdentifier == YES)
		{
			self.popupBar.effectGroupingIdentifier = _bottomBar._ln_effectGroupingIdentifierIfAvailable;
			//Schedule one more effect identifier refresh, in case it's not yet ready at this point.
			dispatch_async(dispatch_get_main_queue(), ^{
				self.popupBar.effectGroupingIdentifier = _bottomBar._ln_effectGroupingIdentifierIfAvailable;
			});
		}
	}
	
	if(self.popupBar.inheritsAppearanceFromDockingView == NO)
	{
		return;
	}
	
	UIBarAppearance* appearanceToUse = nil;
	
	static NSString* vPTIS = LNPopupHiddenString("visualProvider.toolbarIsSmall");
	
	//visualProvider.toolbarIsSmall
	if([_bottomBar isKindOfClass:UIToolbar.class] &&  [[_bottomBar valueForKeyPath:vPTIS] boolValue] == YES)
	{
		UIToolbar* toolbar = (UIToolbar*)_bottomBar;
		appearanceToUse = toolbar.compactAppearance;
	}
	
	if(appearanceToUse == nil && [_bottomBar isKindOfClass:UITabBar.class])
	{
		UITabBar* tabBar = (UITabBar*)_bottomBar;
		appearanceToUse = tabBar.selectedItem.standardAppearance ?: tabBar.standardAppearance;
	}
	
	if(appearanceToUse == nil && [_bottomBar respondsToSelector:@selector(standardAppearance)])
	{
		appearanceToUse = [(id<_LNPopupBarSupport>)_bottomBar standardAppearance];
	}
	
	UIColor* bottomBarTintColor = _bottomBar.tintColor;
	if(_bottomBar.window != nil || [_bottomBar.superview.tintColor isEqual:bottomBarTintColor] == NO)
	{
		self.popupBar.systemTintColor = bottomBarTintColor;
	}
	else
	{
		self.popupBar.systemTintColor = nil;
	}
	
	self.popupBar.systemAppearance = appearanceToUse;
}

- (void)_updateBarExtensionStyleFromPopupBar
{
	if(_containerController._ln_bottomBarExtension_nocreate == nil)
	{
		return;
	}
	
	_containerController._ln_bottomBarExtension_nocreate.effect = _containerController.popupBar.backgroundView.effect;
	[_containerController.popupBar _applyGroupingIdentifierToVisualEffectView:_containerController._ln_bottomBarExtension_nocreate.effectView];
	
	_containerController._ln_bottomBarExtension_nocreate.foregroundColor = _containerController.popupBar.backgroundView.foregroundColor;
	_containerController._ln_bottomBarExtension_nocreate.foregroundImage = _containerController.popupBar.backgroundView.foregroundImage;
	_containerController._ln_bottomBarExtension_nocreate.foregroundImageContentMode = _containerController.popupBar.backgroundView.foregroundImageContentMode;
	[_containerController._ln_bottomBarExtension_nocreate hideOrShowImageViewIfNecessary];
}

- (LNPopupBar*)popupBar
{
	if(_popupBar)
	{
		return _popupBar;
	}
	
	_popupBar = [[LNPopupBar alloc] initWithFrame:[self _frameForClosedPopupBar]];
	_popupBar.hidden = YES;
	_popupBar.barContainingController = _containerController;
	_popupBar._barDelegate = self;
	_popupBar.popupOpenGestureRecognizer = [[LNPopupOpenTapGestureRecognizer alloc] initWithPopupController:self action:@selector(_popupBarTapGestureRecognized:)];
	[_popupBar.contentView addGestureRecognizer:_popupBar.popupOpenGestureRecognizer];
	
	_popupBar.barHighlightGestureRecognizer = [[LNPopupLongPressGestureRecognizer alloc] initWithTarget:self action:@selector(_popupBarLongPressGestureRecognized:)];
	_popupBar.barHighlightGestureRecognizer.minimumPressDuration = 0;
	_popupBar.barHighlightGestureRecognizer.cancelsTouchesInView = NO;
	_popupBar.barHighlightGestureRecognizer.delaysTouchesBegan = NO;
	_popupBar.barHighlightGestureRecognizer.delaysTouchesEnded = NO;
	[_popupBar.contentView addGestureRecognizer:_popupBar.barHighlightGestureRecognizer];
	
	
	if(@available(iOS 17.0, *))
	{
		[_popupBar.traitOverrides setNSIntegerValue:LNPopupBarEnvironmentRegular forTrait:LNPopupBarEnvironmentTrait.class];
	}
	
	return _popupBar;
}

- (LNPopupContentView*)popupContentView
{
	if(_popupContentView)
	{
		return _popupContentView;
	}
	
	_popupContentView = [[LNPopupContentView alloc] initWithFrame:_containerController.view.bounds];
	_popupContentView.clipsToBounds = YES;
	[_popupContentView.popupCloseButton addTarget:self action:@selector(_closePopupContent) forControlEvents:UIControlEventTouchUpInside];
	
	_popupContentView.preservesSuperviewLayoutMargins = YES;
	_popupContentView.contentView.preservesSuperviewLayoutMargins = YES;
	
	_popupContentView.popupInteractionGestureRecognizer = [[LNPopupInteractionPanGestureRecognizer alloc] initWithTarget:self action:@selector(_popupBarPresentationByUserPanGestureHandler:) popupController:self];
	
	return _popupContentView;
}

- (void)dealloc
{
	//Cannot use self.popupBar in this method because it returns nil when the popup state is LNPopupPresentationStateBarHidden.
	if(_popupBar)
	{
		[_popupBar removeFromSuperview];
	}
	
	if(_lockedRotationWindow)
	{
		[UIViewController _ln_endTransitioningLockWithWindow:_lockedRotationWindow unlockingRotation:YES];
	}
	
	[self _startObservingTabBarContainerLayer:nil];
	_tabBarContainer = nil;
}

static void __LNPopupControllerDeeplyEnumerateSubviewsUsingBlock(UIView* view, void (^block)(UIView* view))
{
	block(view);
	
	[view.subviews enumerateObjectsUsingBlock:^(__kindof UIView * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
		__LNPopupControllerDeeplyEnumerateSubviewsUsingBlock(obj, block);
	}];
}

- (void)_fixupGestureRecognizer:(UIGestureRecognizer*)obj
{
	if([obj isKindOfClass:[UIPanGestureRecognizer class]] && [obj.view isDescendantOfView:_currentContentController.viewForPopupInteractionGestureRecognizer] && obj != _popupContentView.popupInteractionGestureRecognizer)
	{
		[obj addTarget:self action:@selector(_popupBarPresentationByUserPanGestureHandler:)];
	}
}

- (void)_fixupGestureRecognizersForController:(UIViewController*)vc
{
	__LNPopupControllerDeeplyEnumerateSubviewsUsingBlock(vc.viewForPopupInteractionGestureRecognizer, ^(UIView *view) {
		[view.gestureRecognizers enumerateObjectsUsingBlock:^(__kindof UIGestureRecognizer * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
			[self _fixupGestureRecognizer:obj];
		}];
	});
}

- (void)_unfixupGestureRecognizer:(UIGestureRecognizer*)obj
{
	if([obj isKindOfClass:[UIPanGestureRecognizer class]] && [obj.view isDescendantOfView:_currentContentController.viewForPopupInteractionGestureRecognizer] && obj != _popupContentView.popupInteractionGestureRecognizer)
	{
		[obj removeTarget:self action:@selector(_popupBarPresentationByUserPanGestureHandler:)];
	}
}

- (void)_cleanupGestureRecognizersForController:(UIViewController*)vc
{
	__LNPopupControllerDeeplyEnumerateSubviewsUsingBlock(vc.viewForPopupInteractionGestureRecognizer, ^(UIView *view) {
		[view.gestureRecognizers enumerateObjectsUsingBlock:^(__kindof UIGestureRecognizer * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
			[self _unfixupGestureRecognizer:obj];
		}];
	});
}

- (BOOL)_hasRunningAnimators
{
	return _runningBarAnimation != nil || _runningBarSidecarAnimation != nil || _runningPopupAnimation != nil;
}

- (void)_resumeEventQueue
{
	if(self._hasRunningAnimators)
	{
		return;
	}
	
	if(_eventQueue.count == 0)
	{
		return;
	}
	
	_LNPopupControllerEvent* event = _eventQueue[0];
	_eventQueue = [_eventQueue subarrayWithRange:NSMakeRange(1, _eventQueue.count - 1)];
	
	event.isRunning = YES;
	event.operation();
}

- (void)_enqueueEvent:(_LNPopupControllerEvent*)event
{
//	NSArray* before = [_eventQueue copy];
	
	_eventQueue = [[_eventQueue ?: @[] filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(_LNPopupControllerEvent* evaluatedObject, id bindings) {
		return evaluatedObject.isRunning == YES || [event.coalescedOperations containsObject:evaluatedObject.name] == NO;
	}]] arrayByAddingObject:event];
	
//	NSLog(@"_eventQueue before: %@\n_eventQueue after: %@", before, _eventQueue);
	
	[self _resumeEventQueue];
}

- (void)_addEventQueueResumptionStep:(UIViewPropertyAnimator*)animator
{
	[animator addCompletion:^(UIViewAnimatingPosition finalPosition) {
		[self _resumeEventQueue];
	}];
}

//- (void)_clearRunningBarAnimators
//{
//	if(_runningBarAnimation != nil)
//	{
//		UIViewPropertyAnimator* retained = _runningBarAnimation;
//		[retained stopAnimation:NO];
//		[retained finishAnimationAtPosition:UIViewAnimatingPositionCurrent];
//		_runningBarAnimation = nil;
//	}
//	
//	if(_runningBarSidecarAnimation != nil)
//	{
//		UIViewPropertyAnimator* retained = _runningBarSidecarAnimation;
//		[retained stopAnimation:NO];
//		[retained finishAnimationAtPosition:UIViewAnimatingPositionCurrent];
//		_runningBarSidecarAnimation = nil;
//	}
//}
//
//- (void)_clearRunningPopupAnimators
//{
//	if(_runningPopupAnimation != nil)
//	{
//		UIViewPropertyAnimator* retained = _runningPopupAnimation;
//		[retained stopAnimation:NO];
//		[retained finishAnimationAtPosition:UIViewAnimatingPositionCurrent];
//		_runningPopupAnimation = nil;
//	}
//}

- (void)presentPopupBarWithContentViewController:(UIViewController*)contentViewController openPopup:(BOOL)open animated:(BOOL)animated completion:(void(^)(void))completionBlock
{
	if(self.popupBar.usesContentControllersAsDataSource == NO && _currentPopupItem == nil)
	{
		if(self.popupBar.dataSource == nil)
		{
			NSAssert(false, @"Attempted to present popup bar <%@: %p> with content view controller %@ without setting a popup item first or providing a data source. This is a developer error.", self.popupBar.class, self.popupBar, contentViewController);
			return;
		}
		
		if([self.popupBar.dataSource respondsToSelector:@selector(initialPopupItemForPopupBar:)] == NO)
		{
			NSAssert(false, @"Attempted to present popup bar <%@: %p> with content view controller %@ without setting a popup item first or implementing initialPopupItemForPopupBar: by data source %@. This is a developer error.", self.popupBar.class, self.popupBar, contentViewController, self.popupBar.dataSource);
			return;
		}
		
		LNPopupItem* item = [self.popupBar.dataSource initialPopupItemForPopupBar:self.popupBar];
		if(item == nil)
		{
			NSAssert(false, @"Popup bar <%@: %p> data source %@ return nil from initialPopupItemForPopupBar:. This is a developer error.", self.popupBar.class, self.popupBar, self.popupBar.dataSource);
			return;
		}
		
		[self _commitPopupItem:item updateContainerController:NO notifyDelegate:YES];
	}
	
	[self _enqueueEvent:[_LNPopupControllerEvent presentEventWithOperation:^{
		[self _presentPopupBarWithContentViewController:contentViewController openPopup:open animated:animated completion:completionBlock];
	}]];
}

- (void)_presentPopupBarWithContentViewController:(UIViewController*)contentViewController openPopup:(BOOL)open animated:(BOOL)animated completion:(void(^)(void))completionBlock
{
	_containerController.popupContentViewController = contentViewController;
	
	NSInteger value = LNPopupBarEnvironmentRegular;
	
	if(@available(iOS 26.0, *))
	{
		if([_containerController isKindOfClass:UITabBarController.class] && _containerController.bottomDockingViewForPopupBar == nil)
		{
			UITabBar* bar = [_containerController tabBar];
			value = self.popupBar.inheritsBottomBarMetrics && bar._ln_wantsMinimizedPopupBar ? LNPopupBarEnvironmentInline : LNPopupBarEnvironmentRegular;
		}
	}

	if(@available(iOS 17.0, *))
	{
		[contentViewController.traitOverrides setNSIntegerValue:value forTrait:LNPopupBarEnvironmentTrait.class];
		[self.popupBar.traitOverrides setNSIntegerValue:value forTrait:LNPopupBarEnvironmentTrait.class];
	}
	
	[self _start120HzHack];
	
	UIViewController* old = _currentContentController;
	[self _reconfigureContentWithOldContentController:old newContentController:_containerController.popupContentViewController];
	
	if(_popupControllerTargetState == LNPopupPresentationStateBarHidden)
	{
		_dismissalOverride = NO;
		
		if(open)
		{
			_popupControllerInternalState = LNPopupPresentationStateBarPresented;
		}
		else
		{
			_popupControllerInternalState = _LNPopupPresentationStateTransitioning;
		}
		_popupControllerTargetState = LNPopupPresentationStateBarPresented;
		
		self.bottomBar = _containerController.bottomDockingViewForPopup_internalOrDeveloper;
		_bottomBar.attachedPopupController = self;
		
		self.popupBar.hidden = NO;
		
		if([_containerController.view isKindOfClass:[UIScrollView class]])
		{
			os_log_t customLog = __LNPopupFrameworkLogger("UnsupportedPresentation");
			os_log_with_type(customLog, OS_LOG_TYPE_DEBUG, "%{public}@: Attempted to present popup bar with content view controller %{public}@ on %{public}@ whose view %{public}@ is a scroll view. This is unsupported and may result in unexpected behavior.", __LNPopupFrameworkName(), contentViewController, _containerController, _containerController.view);
		}
		
		[self _configurePopupBarFromBottomBar];
		
		[self.popupBar.contentView addGestureRecognizer:self.popupContentView.popupInteractionGestureRecognizer];
		
		[self _setContentToState:LNPopupPresentationStateBarPresented animated:animated];
		
		[_containerController.view setNeedsLayout];
		[_containerController.view layoutIfNeeded];
		
		self.popupBar.clipsToBounds = NO;
		
		if(animated)
		{
			[UIView performWithoutAnimation:^{
				self.popupBar.floatingBackgroundShadowView.alpha = 0.0;
				if(@available(iOS 26.0, *))
				if(LNPopupEnvironmentHasGlass())
				{
					CGRect frame = [self _frameForClosedPopupBarForBarHeight:_LNPopupBarHeightForPopupBar(self.popupBar)];
					self.popupBar.contentView.effect = [_LNPopupGlassEffect effectWithStyle:UIGlassEffectStyleClear];
					self.popupBar.contentView.contentView.alpha = 0.0;
					self.popupBar.contentView.contentView.layer.filters = @[__LNPopupEmptyBlurFilter()];
					[self.popupBar.contentView.contentView.layer setValue:@5 forKeyPath:__LNPopupBlurFilterUpdateKey];
					
					UIView* target;
					if(self.popupBar.activeAppearance.floatingBackgroundEffect.ln_isGlass)
					{
						target = self.popupBar.layoutContainer;
					}
					else
					{
						target = self.popupBar;
					}
					self.popupBar.os26TransitionView = [_LNPopupTransitionView transitionViewWithSourceView:target];
					self.popupBar.os26TransitionView.matchesTransform = NO;
					self.popupBar.os26TransitionView.matchesPosition = NO;
					self.popupBar.os26TransitionView.frame = frame;
					self.popupBar.os26TransitionView.transform = CGAffineTransformMakeScale(1.05, 1.05);
					self.popupBar.os26TransitionView.alpha = 0.0;
				}
			}];
		}
		
		dispatch_block_t animations = ^{
			_LNCallDelegateObjectBool(_containerController, @selector(popupPresentationControllerWillPresentPopupBar:animated:), animated);
			[self.popupBar.customBarViewController _userFacing_viewWillAppear:animated];
			
			[self _updateTabBarWithState:LNPopupPresentationStateBarPresented];
			
			[_bottomBar _ln_triggerBarAppearanceRefreshIfNeededTriggeringLayout:YES];
			_containerController._ln_bottomBarExtension_nocreate.alpha = 1.0;
			
			CGRect barFrame = [self _frameForClosedPopupBarForBarHeight:_LNPopupBarHeightForPopupBar(self.popupBar)];
			self.popupBar.frame = barFrame;
			
			[self.popupBar setNeedsLayout];
			[self.popupBar layoutIfNeeded];
			
			if(animated && LNPopupEnvironmentHasGlass())
			{
				self.popupBar.os26TransitionView.transform = CGAffineTransformIdentity;
				self.popupBar.os26TransitionView.alpha = 1.0;
				self.popupBar.floatingBackgroundShadowView.alpha = 1.0;
				[self.popupBar.contentView.contentView.layer setValue:@0 forKeyPath:__LNPopupBlurFilterUpdateKey];
			}
			
			[self.popupBar.customBarViewController _userFacing_viewIsAppearing:animated];
			
			_LNPopupSupportSetPopupInsetsForViewController(_containerController, self.popupBar, YES, UIEdgeInsetsMake(0, 0, barFrame.size.height - [_containerController _ln_popupOffsetForPopupBar:self.popupBar], 0));
			
			if(open)
			{
				// Feedback is generated inside _transitionToState (via
				// _openPopupAnimated:forceFeedbackGenerationAtStart:) — generating it
				// here as well caused a double haptic on open.
				if(_LNCallDelegateObjectObjectBool(_containerController, _currentContentController, @selector(popupPresentationController:willOpenPopupWithContentController:animated:), animated) == NO)
				{
					_LNCallDelegateObjectBool(_containerController, @selector(popupPresentationControllerWillOpenPopup:animated:), animated);
				}
				
				[self _openPopupAnimated:animated allowFeedbackGeneration:YES forceFeedbackGenerationAtStart:YES completion:completionBlock];
			}
		};
		
		CGFloat animationDuration = LNPopupBarTransitionDuration;
#if DEBUG
		if(__LNEnableSlowTransitionsDebug())
		{
			animationDuration = 4.0;
		}
#endif
		
		if(animated && LNPopupEnvironmentHasGlass())
		{
			dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(animationDuration * 0.75 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
				[UIView animateWithDuration:animationDuration * 0.25 delay:0.0 usingSpringWithDamping:500 initialSpringVelocity:0 options:UIViewAnimationOptionAllowAnimatedContent | UIViewAnimationOptionBeginFromCurrentState animations:^{
					self.popupBar.contentView.contentView.alpha = 1.0;
				} completion:nil];
			});
			
			dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
				[UIView animateWithDuration:animationDuration delay:0.0 usingSpringWithDamping:500 initialSpringVelocity:0 options:UIViewAnimationOptionAllowAnimatedContent | UIViewAnimationOptionBeginFromCurrentState animations:^{
					self.popupBar.contentView.effect = [self.popupBar.activeAppearance floatingBackgroundEffectForPopupBar:self.popupBar containerController:self.containerController traitCollection:self.popupBar.traitCollection];
				} completion:nil];
			});
		}
		
		dispatch_block_t middle = nil;
		if(!LNPopupEnvironmentHasGlass())
		{
			middle = ^{
				self.popupBar.floatingBackgroundShadowView.alpha = 1.0;
			};
		}
		
		void (^completion)(UIViewAnimatingPosition) = ^(UIViewAnimatingPosition finalPosition) {
			if(finalPosition != UIViewAnimatingPositionEnd)
			{
				return;
			}
			
			if(animated && LNPopupEnvironmentHasGlass())
			{
				[self.popupBar.os26TransitionView removeFromSuperview];
				self.popupBar.os26TransitionView = nil;
				
				[self.containerController _layoutPopupBarOrderForUse];
			}
			
			if(!open)
			{
				_popupControllerInternalState = LNPopupPresentationStateBarPresented;
				
				if(_popupContentView.frame.size.height == 0)
				{
					_popupContentView.hidden = YES;
				}
				
				[_containerController _ln_setPopupPresentationState:LNPopupPresentationStateBarPresented];
				
				[self _end120HzHack];
			}
			
			[self.popupBar.customBarViewController _userFacing_viewDidAppear:animated];
			_LNCallDelegateObjectBool(_containerController, @selector(popupPresentationControllerDidPresentPopupBar:animated:), animated);
			
			self.popupBar.acceptsSizing = YES;
			
			if(completionBlock != nil && !open)
			{
				completionBlock();
			}
		};
		
		_containerController._ln_bottomBarExtension_nocreate.alpha = 0.0;
		
//		[self _clearRunningBarAnimators];
//		[self _clearRunningPopupAnimators];
		
		_runningBarAnimation = [[UIViewPropertyAnimator alloc] initWithDuration:animationDuration dampingRatio:500 animations:animations];
		[_runningBarAnimation addCompletion:completion];
		[_runningBarAnimation addCompletion:^(UIViewAnimatingPosition finalPosition) {
			_runningBarAnimation = nil;
		}];
		[self _addEventQueueResumptionStep:_runningBarAnimation];

		[_runningBarAnimation startAnimation];
		
		if(middle != nil)
		{
			_runningBarSidecarAnimation = [[UIViewPropertyAnimator alloc] initWithDuration:animationDuration * 0.6 dampingRatio:500 animations:middle];
			[_runningBarSidecarAnimation addCompletion:^(UIViewAnimatingPosition finalPosition) {
				_runningBarSidecarAnimation = nil;
			}];
			[self _addEventQueueResumptionStep:_runningBarSidecarAnimation];
		}
		if(animated == NO)
		{
			[_runningBarSidecarAnimation startAnimation];
			
			UIViewPropertyAnimator* retained1 = _runningBarAnimation;
			UIViewPropertyAnimator* retained2 = _runningBarSidecarAnimation;
			
			[retained1 stopAnimation:NO];
			[retained1 finishAnimationAtPosition:UIViewAnimatingPositionEnd];
			
			[retained2 stopAnimation:NO];
			[retained2 finishAnimationAtPosition:UIViewAnimatingPositionEnd];
		}
		else
		{
			[_runningBarSidecarAnimation startAnimationAfterDelay:0.2];
		}
	}
	else
	{
		if(open)
		{
			[self openPopupAnimated:animated completion:completionBlock];
		}
		else
		{
			[self _end120HzHack];
			
			if(completionBlock != nil)
			{
				completionBlock();
			}
			
			[self _resumeEventQueue];
		}
	}
}

- (void)openPopupAnimated:(BOOL)animated completion:(void(^)(void))completionBlock
{
	[self openPopupAnimated:animated allowFeedbackGeneration:YES forceFeedbackGenerationAtStart:YES trollState:NO completion:completionBlock];
}

- (void)openPopupAnimated:(BOOL)animated allowFeedbackGeneration:(BOOL)allowFeedbackGeneration forceFeedbackGenerationAtStart:(BOOL)forceFeedbackAtStart trollState:(BOOL)trollState completion:(void(^)(void))completionBlock
{
//	NSLog(@"Open\n%@", NSThread.callStackSymbols);
	
	[self _enqueueEvent:[_LNPopupControllerEvent openEventWithOperation:^{
		if(trollState)
		{
			_popupControllerInternalState = _LNPopupPresentationStateTransitioning;
			_popupControllerTargetState = _LNPopupPresentationStateTransitioning;
		}
		[self _openPopupAnimated:animated allowFeedbackGeneration:allowFeedbackGeneration forceFeedbackGenerationAtStart:forceFeedbackAtStart completion:completionBlock];
	}]];
}

- (void)_openPopupAnimated:(BOOL)animated allowFeedbackGeneration:(BOOL)allowFeedbackGeneration forceFeedbackGenerationAtStart:(BOOL)forceFeedbackAtStart completion:(void(^)(void))completionBlock
{
	[self _start120HzHack];
	
#if TARGET_OS_MACCATALYST
	[_catalystHelper startHidingToolbarWithScene:self.popupBar.window.windowScene];
#endif
	
	LNPopupInteractionStyle resolvedStyle = _LNPopupResolveInteractionStyleFromInteractionStyle(_containerController.popupInteractionStyle, _popupControllerPublicState, nullptr);
	// AMR (animation spec Q8/invariant 3): the content strip must stay SQUARE
	// during every visible transition moment — screen-corner rounding here
	// made the background blur's corners rounded mid-drag. At fullscreen the
	// physical screen rounds the corners invisibly, which is exactly the
	// owner-specified behavior.
	
	// AMR (owner, 2026-10-20): square on the way UP, round only on a
	// committed dismissal. The close path turns screen corners on at its
	// start; the open path used to turn them off only at completion, so a
	// cancelled drag stayed rounded for the whole spring-back. Force square
	// before the open transition begins.
	self.popupContentView.applyScreenCorners = NO;
	// ROUND 50: opening is square by definition. A previous dismissal left
	// the strip's top pair rounded at the bar radius; hand the silhouette
	// back before the sheet starts moving up.
	[self.popupContentView ln_amrSetGlassCornerRadius:-1];

	if(_popupControllerTargetState != LNPopupPresentationStateOpen)
	{
		[_containerController.view setNeedsLayout];
		[_containerController.view layoutIfNeeded];
		[self _transitionToState:LNPopupPresentationStateOpen notifyDelegate:YES animated:animated triggeredByGesture:NO velocity:CGPointZero allowPopupBarAlphaModification:YES allowFeedbackGeneration:allowFeedbackGeneration forceFeedbackGenerationAtStart:forceFeedbackAtStart completion:^{
			self.popupContentView.applyScreenCorners = NO;
			
			if(completionBlock)
			{
				completionBlock();
			}
		}];
	}
	else if(completionBlock != nil)
	{
		completionBlock();
	}
}

- (void)closePopupAnimated:(BOOL)animated completion:(void(^)(void))completionBlock
{
	[self closePopupAnimated:animated triggeredByGesture:NO velocity:CGPointZero allowFeedbackGeneration:YES forceFeedbackGenerationAtStart:YES completion:completionBlock];
}

- (void)closePopupAnimated:(BOOL)animated triggeredByGesture:(BOOL)triggeredByGesture velocity:(CGPoint)velocity allowFeedbackGeneration:(BOOL)allowFeedbackGeneration forceFeedbackGenerationAtStart:(BOOL)forceFeedbackAtStart completion:(void(^)(void))completionBlock
{
	[self _enqueueEvent:[_LNPopupControllerEvent closeEventWithOperation:^{
		[self _closePopupAnimated:animated triggeredByGesture:triggeredByGesture velocity:velocity allowFeedbackGeneration:allowFeedbackGeneration forceFeedbackGenerationAtStart:forceFeedbackAtStart completion:completionBlock];
	}]];
}

- (void)_closePopupAnimated:(BOOL)animated triggeredByGesture:(BOOL)triggeredByGesture velocity:(CGPoint)velocity allowFeedbackGeneration:(BOOL)allowFeedbackGeneration forceFeedbackGenerationAtStart:(BOOL)forceFeedbackAtStart completion:(void(^)(void))completionBlock
{
#if TARGET_OS_MACCATALYST
	[_catalystHelper restore];
#endif
	
	self.popupContentView.applyScreenCorners = YES;
	
	if(_popupControllerTargetState != LNPopupPresentationStateBarPresented)
	{
		[self _transitionToState:LNPopupPresentationStateBarPresented notifyDelegate:YES animated:animated triggeredByGesture:triggeredByGesture velocity:velocity allowPopupBarAlphaModification:YES allowFeedbackGeneration:allowFeedbackGeneration forceFeedbackGenerationAtStart:forceFeedbackAtStart completion:^{
			self.popupContentView.applyScreenCorners = NO;
			
			if(completionBlock)
			{
				completionBlock();
			}
		}];
	}
	else if(completionBlock != nil)
	{
		completionBlock();
	}
}

- (void)dismissPopupBarAnimated:(BOOL)animated completion:(void(^)(void))completionBlock
{
	[self _enqueueEvent:[_LNPopupControllerEvent dismissEventWithOperation:^{
		[self _dismissPopupBarAnimated:animated completion:completionBlock];
	}]];
}

static NSString* __LNPopupBlurFilterInputRadius = LNPopupHiddenString("inputRadius");
static NSString* __LNPopupBlurFilterName = LNPopupHiddenString("gaussianBlur");
static NSString* __LNPopupBlurFilterUpdateKey = [NSString stringWithFormat:@"filters.%@.%@", __LNPopupBlurFilterName, __LNPopupBlurFilterInputRadius];

id __LNPopupEmptyBlurFilter(void)
{
	static Class cls = NSClassFromString(LNPopupHiddenString("CAFilter"));
	static SEL sel = NSSelectorFromString(LNPopupHiddenString("filterWithName:"));
	
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-performSelector-leaks"
	id rv = [cls performSelector:sel withObject:__LNPopupBlurFilterName];
#pragma clang diagnostic pop
	[rv setValue:@0 forKey:__LNPopupBlurFilterInputRadius];
	
	return rv;
}

- (void)_updateTabBarWithState:(LNPopupPresentationState)state
{
	if(@available(iOS 27.0, *))
	{
		if([_containerController isKindOfClass:UITabBarController.class] == NO)
		{
			return;
		}
		
		BOOL wantsLayoutAdjustment = [_containerController adjustsTabBarLayoutForPopupBar];
		UITabBar* tabBar = [_containerController tabBar];
		NSUInteger hosted = [[tabBar valueForKeyPath:hostedElementKey] unsignedIntegerValue];
		
		auto layout = ^{
			[_containerController.view setNeedsLayout];
			[_containerController.view layoutIfNeeded];
		};
		
		if(hosted == 0 && (self.popupBar.inheritsBottomBarMetrics == YES && wantsLayoutAdjustment && state != LNPopupPresentationStateBarHidden))
		{
			[tabBar setValue:@4 forKeyPath:hostedElementKey];
			layout();
		}
		else if(hosted == 2 && (self.popupBar.inheritsBottomBarMetrics == YES && wantsLayoutAdjustment && state != LNPopupPresentationStateBarHidden))
		{
			[tabBar setValue:@6 forKeyPath:hostedElementKey];
			layout();
		}
		else if(hosted == 4 && (self.popupBar.inheritsBottomBarMetrics == NO || wantsLayoutAdjustment == NO || state == LNPopupPresentationStateBarHidden))
		{
			[tabBar setValue:@0 forKeyPath:hostedElementKey];
			layout();
		}
		else if(hosted == 6 && (self.popupBar.inheritsBottomBarMetrics == NO || wantsLayoutAdjustment == NO || state == LNPopupPresentationStateBarHidden))
		{
			[tabBar setValue:@2 forKeyPath:hostedElementKey];
			layout();
		}
	}
	
//	if(@available(iOS 27.0, *))
//		if([_containerController isKindOfClass:UITabBarController.class] && self.popupBar.inheritsBottomBarMetrics)
//		{
//			[[_containerController tabBar] setValue:@4 forKeyPath:hostedElementKey];
//			[_containerController.view setNeedsLayout];
//			[_containerController.view layoutIfNeeded];
//		}
//	
//	if(@available(iOS 27.0, *))
//		if([_containerController isKindOfClass:UITabBarController.class] && self.popupBar.inheritsBottomBarMetrics)
//		{
//			NSUInteger currentValue = [[[_containerController tabBar] valueForKeyPath:hostedElementKey] unsignedIntegerValue];
//			
//			if(currentValue == 4)
//			{
//				[[_containerController tabBar] setValue:@0 forKeyPath:hostedElementKey];
//				[_containerController.view setNeedsLayout];
//				[_containerController.view layoutIfNeeded];
//			}
//		}
//	
//	if(@available(iOS 27.0, *))
//	{
//		[[_containerController tabBar] setValue:@(popupBar.inheritsBottomBarMetrics ? 4 : 0) forKeyPath:hostedElementKey];
//		[_containerController.view setNeedsLayout];
//		[_containerController.view layoutIfNeeded];
//	}
}

- (void)_dismissPopupBarAnimated:(BOOL)animated completion:(void(^)(void))completionBlock
{
	[self _start120HzHack];
	
	if(_dismissalOverride == YES)
	{
		if(completionBlock != nil) { completionBlock(); }
		return;
	}
	
	if(_popupControllerInternalState != LNPopupPresentationStateBarHidden)
	{
		self.popupBar.acceptsSizing = NO;
		if(!LNPopupEnvironmentHasGlass())
		{
			self.popupBar.clipsToBounds = YES;
		}
		
		void (^dismissalAnimationCompletionBlock)(void) = ^
		{
			_popupControllerInternalState = _LNPopupPresentationStateTransitioning;
			_popupControllerTargetState = LNPopupPresentationStateBarHidden;
			
//			[self _clearRunningBarAnimators];
//			[self _clearRunningPopupAnimators];
			
			__weak decltype(self) weakSelf = self;
			
			if(animated && LNPopupEnvironmentHasGlass())
			{
				[UIView performWithoutAnimation:^{
					CGRect frame = [self _frameForClosedPopupBarForBarHeight:_LNPopupBarHeightForPopupBar(self.popupBar)];
					
					UIView* target;
					if(self.popupBar.contentView.effect.ln_isGlass)
					{
						target = self.popupBar.layoutContainer;
					}
					else
					{
						target = self.popupBar;
					}
					self.popupBar.os26TransitionView = [_LNPopupTransitionView transitionViewWithSourceView:target];
					self.popupBar.os26TransitionView.matchesTransform = NO;
					self.popupBar.os26TransitionView.frame = frame;
					self.popupBar.contentView.contentView.layer.filters = @[__LNPopupEmptyBlurFilter()];
				}];
			}
			
			CGFloat animationDuration = LNPopupBarTransitionDuration;
#if DEBUG
			if(__LNEnableSlowTransitionsDebug())
			{
				animationDuration = 4.0;
			}
#endif
			
			__block CGRect newBarFrame;
			_runningBarAnimation = [[UIViewPropertyAnimator alloc] initWithDuration:animationDuration dampingRatio:500 animations:^{
				__strong decltype(weakSelf) self = weakSelf;
				if(self == nil)
				{
					return;
				}
				
				_LNCallDelegateObjectBool(_containerController, @selector(popupPresentationControllerWillDismissPopupBar:animated:), animated);
				[self.popupBar.customBarViewController _userFacing_viewWillDisappear:animated];
				
				[_bottomBar _ln_triggerBarAppearanceRefreshIfNeededTriggeringLayout:YES];
				
				newBarFrame = self.popupBar.frame;
				newBarFrame.size.height = 0;
				self.popupBar.frame = newBarFrame;
				
				self.popupBar.floatingBackgroundShadowView.alpha = 0.0;
				
				self.popupBar.shadowView.alpha = 0.0;
				_LNPopupSupportSetPopupInsetsForViewController(_containerController, self.popupBar, YES, UIEdgeInsetsZero);
				
				CGFloat currentBarAlpha = self.popupBar.layoutContainer.alpha;
				if(!LNPopupEnvironmentHasGlass() && animated)
				{
					[UIView animateWithDuration:animationDuration delay:0.0 usingSpringWithDamping:500 initialSpringVelocity:0 options:UIViewAnimationOptionAllowAnimatedContent animations:^{
						if(_containerController.shouldFadePopupBarOnDismiss)
						{
							self.popupBar.layoutContainer.alpha = 0.0;
						}
						_containerController._ln_bottomBarExtension_nocreate.alpha = 0.0;
					} completion:^(BOOL finished) {
						self.popupBar.layoutContainer.alpha = currentBarAlpha;
					}];
				}
		
				if(@available(iOS 26, *))
				if(animated && LNPopupEnvironmentHasGlass())
				{
					self.popupBar.contentView.effect = [_LNPopupGlassEffect effectWithStyle:UIGlassEffectStyleClear];
					self.popupBar.os26TransitionView.transform = CGAffineTransformMakeScale(1.05, 1.05);
					self.popupBar.os26TransitionView.alpha = 0.0;
					[self.popupBar.contentView.contentView.layer setValue:@20 forKeyPath:__LNPopupBlurFilterUpdateKey];
				}
				
				[self _updateTabBarWithState:LNPopupPresentationStateBarHidden];
			}];
			
			if(animated && LNPopupEnvironmentHasGlass())
			{
				dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(animationDuration * 0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
					[UIView animateWithDuration:animationDuration * 0.4 delay:0.0 usingSpringWithDamping:500 initialSpringVelocity:0 options:UIViewAnimationOptionAllowAnimatedContent | UIViewAnimationOptionBeginFromCurrentState animations:^{
						self.popupBar.contentView.contentView.alpha = 0.0;
					} completion:nil];
				});
			}
			
			[_runningBarAnimation addCompletion:^(UIViewAnimatingPosition finalPosition) {
				__strong decltype(weakSelf) self = weakSelf;
				if(self == nil)
				{
					return;
				}
				
				if(finalPosition != UIViewAnimatingPositionEnd)
				{
					return;
				}
				
				if(animated && LNPopupEnvironmentHasGlass())
				{
					[self.popupBar.os26TransitionView removeFromSuperview];
					self.popupBar.os26TransitionView = nil;
					
					self.popupBar.contentView.contentView.alpha = 1.0;
					self.popupBar.contentView.contentView.layer.filters = nil;
					[self.popupBar.contentView clearEffect];
					self.popupBar.contentView.effect = [self.popupBar.activeAppearance floatingBackgroundEffectForPopupBar:self.popupBar containerController:self.containerController traitCollection:self.popupBar.traitCollection];
					
					[self.containerController _layoutPopupBarOrderForUse];
				}
				
				self.popupBar.shadowView.alpha = 1.0;
				
				[self.popupBar.customBarViewController _userFacing_viewDidDisappear:animated];
				
				[self _removeContentControllerFromContentView:_currentContentController];
				
				if(NSProcessInfo.processInfo.operatingSystemVersion.majorVersion < 26)
				{
					CGRect bottomBarFrame = [_containerController _defaultFrameForBottomDockingViewForPopupBar:_popupBar];
					bottomBarFrame.origin.y -= _cachedInsets.bottom;
					_bottomBar.frame = bottomBarFrame;
				}
				
				self.popupBar.hidden = YES;
				[self.popupBar removeFromSuperview];
				
				[self.popupContentView removeFromSuperview];
				self.popupContentView.popupInteractionGestureRecognizer = nil;
				_popupContentView = nil;
				
				_LNPopupSupportSetPopupInsetsForViewController(_containerController, self.popupBar, YES, UIEdgeInsetsZero);
				
				_currentContentController = nil;
				
				_effectiveStatusBarUpdateController = nil;
				
				[_containerController _ln_setPopupPresentationState:LNPopupPresentationStateBarHidden];
				
				_LNCallDelegateObjectBool(_containerController, @selector(popupPresentationControllerDidDismissPopupBar:animated:), animated);
				
				_bottomBar.attachedPopupController = nil;
				self.bottomBar = nil;
				
				[self _end120HzHack];
				
				_popupControllerInternalState = LNPopupPresentationStateBarHidden;
				
				if(completionBlock != nil) { completionBlock(); }
			}];
			[_runningBarAnimation addCompletion:^(UIViewAnimatingPosition finalPosition) {
				_runningBarAnimation = nil;
			}];
			[self _addEventQueueResumptionStep:_runningBarAnimation];
			
			[_runningBarAnimation startAnimation];
			
			if(animated == NO)
			{
				UIViewPropertyAnimator* retained = _runningBarAnimation;
				[retained stopAnimation:NO];
				[retained finishAnimationAtPosition:UIViewAnimatingPositionEnd];
			}
		};
		
		_dismissalOverride = YES;
		
		if(_popupControllerTargetState != LNPopupPresentationStateBarPresented)
		{
			self.popupContentView.popupInteractionGestureRecognizer.enabled = NO;
			self.popupContentView.popupInteractionGestureRecognizer.enabled = YES;
			
			[self _transitionToState:LNPopupPresentationStateBarPresented notifyDelegate:YES animated:animated triggeredByGesture:NO velocity:CGPointZero allowPopupBarAlphaModification:YES allowFeedbackGeneration:YES forceFeedbackGenerationAtStart:YES completion:dismissalAnimationCompletionBlock];
		}
		else
		{
			dismissalAnimationCompletionBlock();
		}
	}
}

#pragma mark Application Events

- (void)_applicationDidEnterBackground
{
	[self.popupBar _setTitleViewMarqueesPaused:YES];
}

- (void)_applicationWillEnterForeground
{
	[self.popupBar _setTitleViewMarqueesPaused:_popupControllerInternalState != LNPopupPresentationStateBarPresented];
}

#pragma mark _LNPopupBarDelegate

- (void)_removeInteractionGestureForPopupBar:(LNPopupBar*)bar
{
	BOOL oldVal = _popupContentView.popupInteractionGestureRecognizer.enabled;
	_popupContentView.popupInteractionGestureRecognizer.enabled = NO;
	_popupContentView.popupInteractionGestureRecognizer.enabled = oldVal;
}

- (void)_traitCollectionForPopupBarDidChange:(LNPopupBar*)bar
{
	[self _configurePopupBarFromBottomBar];
}

- (void)_popupBarMetricsDidChange:(LNPopupBar*)bar
{
	[self _popupBarMetricsDidChange:bar shouldLayout:YES];
}

- (void)_popupBarMetricsDidChange:(LNPopupBar*)bar shouldLayout:(BOOL)layout
{
	if(self.popupBar.acceptsSizing == NO)
	{
		//Ignore frame changes before a bar is fully presented.
		return;
	}
	
	CGRect barFrame = self.popupBar.frame;
	if(barFrame.size.height > 0)
	{
		CGFloat currentHeight = barFrame.size.height;
		barFrame.size.height = _LNPopupBarHeightForPopupBar(self.popupBar);
		barFrame.origin.y -= (barFrame.size.height - currentHeight);
		self.popupBar.frame = barFrame;
	}
	
	[_containerController _ln_updatePopupBarContainerInsets];
	
	if(layout)
	{
		[_containerController.view layoutIfNeeded];
	}
}

- (void)_popupBarStyleDidChange:(LNPopupBar*)bar
{
	[self _updateBarExtensionStyleFromPopupBar];
	if(LNPopupBar.isCatalystApp == NO)
	{
		[_containerController.popupBar _applyGroupingIdentifierToVisualEffectView:self.popupContentView.effectView];
	}
}

- (void)_popupBar:(LNPopupBar *)bar updateCustomBarController:(LNPopupCustomBarViewController *)customController cleanup:(BOOL)cleanup
{
	if(cleanup)
	{
		customController.popupController = nil;
	}
	else
	{
		customController.popupController = self;
	}
}

- (void)_popupBar:(LNPopupBar *)bar setUserPopupItem:(LNPopupItem *)newItem
{
	if(bar.usesContentControllersAsDataSource)
	{
		os_log_t customLog = __LNPopupFrameworkLogger("UnsupportedPopupItem");
		os_log_with_type(customLog, OS_LOG_TYPE_DEBUG, "%{public}@: Attempted to set popup item %{public}@ on popup bar <%{public}@: %{public}p> with usesContentControllersAsDataSource == true; ignoring.", __LNPopupFrameworkName(), newItem, bar, bar);
		return;
	}
	
	if(_popupControllerPublicState != LNPopupPresentationStateBarHidden && newItem == nil)
	{
		NSAssert(false, @"Attempted to set new popup item for popup bar <%@: %p> while the bar is presented.", bar, bar);
		return;
	}
	
	[self _commitPopupItem:newItem updateContainerController:YES notifyDelegate:YES];
}

- (void)_popupBar:(LNPopupBar*)bar setPagedPopupItem:(LNPopupItem*)newItem
{
	[self _popupBar:bar setUserPopupItem:newItem];
}

- (void)_popupBarInheritsBottomBarMetricsDidChange:(LNPopupBar*)popupBar
{
	if(self.popupControllerPublicState == LNPopupPresentationStateBarHidden || [_containerController isKindOfClass:UITabBarController.class] == NO)
	{
		return;
	}
	
	[self _updateTabBarWithState:self.popupControllerPublicState];
}

- (void)_generatePagingFeedbackForPopupBar:(LNPopupBar*)bar
{
	if(bar.allowHapticFeedbackGenerationOnItemPaging)
	{
		[self _generateRigidFeedbackWithIntensity:1.0 force:YES];
	}
}

#pragma mark _LNPopupTabBarMinimizationDelegate

- (void)_startObservingTabBarContainerLayer:(CALayer*)containerLayer
{
	if(_observedTabBarContainerLayer == containerLayer)
	{
		return;
	}
	
	if(_observedTabBarContainerLayer != nil)
	{
		[_observedTabBarContainerLayer removeObserver:self forKeyPath:@"sublayerTransform"];
		_observedTabBarContainerLayer = nil;
	}
	
	if(containerLayer == nil)
	{
		_popupBar.layer.sublayerTransform = CATransform3DIdentity;
		return;
	}
	
	_observedTabBarContainerLayer = containerLayer;
	[_observedTabBarContainerLayer addObserver:self forKeyPath:@"sublayerTransform" options:NSKeyValueObservingOptionNew | NSKeyValueObservingOptionInitial context:NULL];
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context
{
	if([keyPath isEqualToString:@"sublayerTransform"] == NO)
	{
		return;
	}
	
	if(_popupBar.inheritsBottomBarMetrics)
	{
		_popupBar.layer.sublayerTransform = _observedTabBarContainerLayer.sublayerTransform;
	}
	else
	{
		_popupBar.layer.sublayerTransform = CATransform3DIdentity;
	}
}

- (void)_noteTabBarContainer:(UIView*)container
{
	if(_tabBarContainer == container && _tabBarContainer.layer == _observedTabBarContainerLayer)
	{
		return;
	}
	
	_tabBarContainer = container;
	[self _startObservingTabBarContainerLayer:_tabBarContainer.layer];
}

- (void)tabBar:(UITabBar *)tabBar didMinimize:(BOOL)wasMinimized API_AVAILABLE(ios(26.0))
{
	[_containerController _ln_setIgnoringLayoutDuringTransition:YES];
	
	dispatch_async(dispatch_get_main_queue(), ^{
		NSInteger newValue = self.popupBar.inheritsBottomBarMetrics && wasMinimized ? LNPopupBarEnvironmentInline : LNPopupBarEnvironmentRegular;
		
		void (^updateMargins)(void) = ^{
			[_containerController _ln_setIgnoringLayoutDuringTransition:NO];
			[_containerController.popupContentViewController.traitOverrides setNSIntegerValue:newValue forTrait:LNPopupBarEnvironmentTrait.class];
			[self.popupBar.traitOverrides setNSIntegerValue:newValue forTrait:LNPopupBarEnvironmentTrait.class];
			self.popupBar._hackyMarginsInSuperviewSemanticContext = [self.containerController _ln_popupBarMarginsForPopupBar:self.popupBar];
			[self.popupBar layoutIfNeeded];
//			[self.popupBar.toolbar forceLayoutOnButtons];
		};
		void (^layoutVerticalBarPosition)(void) = ^{
			[self.containerController _ln_layoutPopupBarAndContent];
		};
		
		if(self.popupBar.traitCollection.popupBarEnvironment == newValue)
		{
			[UIView _ln_animateUsingSwiftUIWithDuration:0.4 animations:^{
				updateMargins();
				layoutVerticalBarPosition();
			} completion:nil];
		}
		else
		{
			auto animator = [[UIViewPropertyAnimator alloc] initWithDuration:0.4 dampingRatio:1.0 animations:nil];
			
			[animator addAnimations:updateMargins delayFactor:wasMinimized ? 0.0 : 0.2];
			[animator ln_addAnimations:layoutVerticalBarPosition delayFactor:wasMinimized ? 0.2 : 0.0 durationFactor:wasMinimized ? 0.8 : 0.35];
			[animator startAnimation];
		}
	});
}

#pragma mark Utils

static NSString* __LNPopupFrameworkName(void)
{
	static NSString* frameworkName;
	static dispatch_once_t onceToken;
	dispatch_once(&onceToken, ^{
		frameworkName = NSClassFromString(@"__LNPopupUI") ? @"LNPopupUI" : @"LNPopupController";
	});
	return frameworkName;
}

static os_log_t __LNPopupFrameworkLogger(const char* category)
{
	static NSString* subsystem;
	static dispatch_once_t onceToken;
	dispatch_once(&onceToken, ^{
		subsystem = [NSString stringWithFormat:@"com.LeoNatan.%@", __LNPopupFrameworkName()];
	});
	return os_log_create(subsystem.UTF8String, category);
}

- (void)_check120HzHackAndNotifyIfNeeded
{
	static dispatch_once_t onceToken;
	dispatch_once(&onceToken, ^{
		if(@available(iOS 15.0, *))
		{
			if(UIDevice.currentDevice.userInterfaceIdiom == UIUserInterfaceIdiomPhone && UIScreen.mainScreen.maximumFramesPerSecond > 60 && [[NSBundle.mainBundle objectForInfoDictionaryKey:@"CADisableMinimumFrameDurationOnPhone"] boolValue] == NO)
			{
				os_log_t customLog = __LNPopupFrameworkLogger("ProMotion");
				os_log_with_type(customLog, OS_LOG_TYPE_DEBUG, "%{public}@: This device supports ProMotion, but %{public}s does not enable the full range of refresh rates by setting the “CADisableMinimumFrameDurationOnPhone” Info.plist key to “true”. See https://developer.apple.com/documentation/quartzcore/optimizing_promotion_refresh_rates_for_iphone_13_pro_and_ipad_pro", __LNPopupFrameworkName(), NSBundle.mainBundle.bundleURL.lastPathComponent.UTF8String);
			}
		}
	});
}

- (void)_start120HzHack
{
	[self _check120HzHackAndNotifyIfNeeded];
	
	if(_displayLinkFor120Hz != nil)
	{
		return;
	}
	
	_displayLinkFor120Hz = [CADisplayLink displayLinkWithTarget:self selector:@selector(_120HzTick)];
	CGFloat max = UIScreen.mainScreen.maximumFramesPerSecond;
	if(@available(iOS 15.0, *))
	{
		_displayLinkFor120Hz.preferredFrameRateRange = CAFrameRateRangeMake(max, max, max);
	}
	else
	{
		_displayLinkFor120Hz.preferredFramesPerSecond = max;
	}
	[_displayLinkFor120Hz addToRunLoop:NSRunLoop.currentRunLoop forMode:NSRunLoopCommonModes];
}

- (void)_end120HzHack
{
	[_displayLinkFor120Hz invalidate];
	_displayLinkFor120Hz = nil;
}

+ (CGFloat)_statusBarHeightForView:(UIView*)view
{
	if(LNPopupBar.isCatalystApp)
	{
		return 0;
	}

	if(view == nil || view.window == nil)
	{
		return 0;
	}
	
	if(view.window.safeAreaInsets.top == 0)
	{
		//Probably 🤷‍♂️ an old iPhone
		return view.window.windowScene.statusBarManager.statusBarHidden ? 0 : 20;
	}
	
	return view.window.safeAreaInsets.top;
}

- (void)_120HzTick {}

- (NSString*)_stateDescription:(LNPopupPresentationState)state
{
	switch (state) {
		case LNPopupPresentationStateBarHidden:
			return @"barHidden";
		case LNPopupPresentationStateBarPresented:
			return @"barPresented";
		case LNPopupPresentationStateOpen:
			return @"popupOpen";
		case _LNPopupPresentationStateTransitioning:
			return @"transitioning";
		default:
			return [NSString stringWithFormat:@"Unknown: %@", @(state)];
			break;
	}
}

- (NSString *)description
{
	/*
	 @property (nonatomic) LNPopupPresentationState popupControllerPublicState;
	 @property (nonatomic) LNPopupPresentationState popupControllerInternalState;
	 @property (nonatomic) LNPopupPresentationState popupControllerTargetState;
	 */
	return [NSString stringWithFormat:@"<%@: %p> publicState: %@ internalState: %@ targetState: %@", self.class, self, [self _stateDescription:self.popupControllerPublicState], [self _stateDescription:self.popupControllerInternalState], [self _stateDescription:self.popupControllerTargetState]];
}

- (NSString *)debugDescription
{
	return self.description;
}

@end

@interface LNPopupController (PopupItemUpdateSupport) @end
@implementation LNPopupController (PopupItemUpdateSupport)

- (void)_popupItem_update_title
{
	self.popupBar.attributedTitle = _currentPopupItem.attributedTitle;
}

- (void)_popupItem_update_subtitle
{
	self.popupBar.attributedSubtitle = _currentPopupItem.attributedSubtitle;
}

- (void)_popupItem_update_progress
{
	[UIView performWithoutAnimation:^{
		[self.popupBar.progressView setProgress:_currentPopupItem.progress animated:NO];
	}];
}

- (void)_popupItem_update_accessibilityLabel
{
	self.popupBar.accessibilityCenterLabel = _currentPopupItem.accessibilityLabel;
}

- (void)_popupItem_update_accessibilityHint
{
	self.popupBar.accessibilityCenterHint = _currentPopupItem.accessibilityHint;
}

- (void)_popupItem_update_leadingBarButtonItems
{
	[self _reconfigureBarItems];
}

- (void)_popupItem_update_trailingBarButtonItems
{
	[self _reconfigureBarItems];
}

- (void)_popupItem_update_standardAppearance
{
	[self.popupBar _setNeedsRecalcActiveAppearanceChain];
}

- (void)_popupItem_update_inlineAppearance
{
	[self.popupBar _setNeedsRecalcActiveAppearanceChain];
}

- (void)_popupItem_update_identifier
{
	
}

- (void)_popupItem_update_userInfo
{
	
}

@end

CF_EXTERN_C_END

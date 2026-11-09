//
//  LNPopupTransitionUtils.swift
//  LNPopupUI
//
//  Created by Léo Natan on 28/3/25.
//  Copyright © 2020-2025 Léo Natan. All rights reserved.
//

import SwiftUI
import ObjectiveC

private
class LNPopupUITransitionHelperView : UIView {
	enum HelperType {
		case background
		case foreground
	}
	
	let helperType: HelperType
	
	init(_ helperType: HelperType) {
		self.helperType = helperType
		
		super.init(frame: .zero)
		
		switch helperType {
		case .background:
			backgroundColor = .clear
		case .foreground:
			backgroundColor = .clear
		}
	}
	
	required
	init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}
	
	/// The hosting controller this helper registered with (AMR: so it can
	/// hand the role back when it leaves the window).
	private weak var registeredHost: AnyObject?

	override
	func didMoveToWindow() {
		super.didMoveToWindow()
		
		// AMR: a target leaving (Now Playing's tall cover when full-bleed ends)
		// hands the role to another target still on screen (the square art);
		// otherwise the lookup kept pointing at the removed view and nothing flew.
		if window == nil {
			if let host = registeredHost as? LNPopupContentHostingControllerTransitionSupport,
			   let hostView = (host as? UIViewController)?.viewIfLoaded {
				let isMine = helperType == .foreground ? host.foregroundViewForTransitionViewLookup === self
					: host.backgroundViewForTransitionViewLookup === self
				if isMine {
					let replacement = Self.firstHelper(of: helperType, in: hostView, excluding: self)
					if helperType == .foreground { host.foregroundViewForTransitionViewLookup = replacement }
					else { host.backgroundViewForTransitionViewLookup = replacement }
				}
			}
			return
		}
		
		let ancestorAny = self.value(forKey: ancestorKey)
		amrTxLog("TX helper \(helperType == .foreground ? "fg" : "bg") window=\(window == nil ? "nil" : "set") ancestor=\(ancestorAny.map { String(describing: type(of: $0)) } ?? "nil")")
		guard let ancestorVC = ancestorAny as? LNPopupContentHostingControllerTransitionSupport else {
			return
		}
		
		registeredHost = ancestorVC as AnyObject
		switch helperType {
		case .background:
			ancestorVC.backgroundViewForTransitionViewLookup = self
		case .foreground:
			ancestorVC.foregroundViewForTransitionViewLookup = self
		}
	}

	private static func firstHelper(of type: HelperType, in root: UIView, excluding: UIView) -> UIView? {
		if let helper = root as? LNPopupUITransitionHelperView, helper !== excluding,
		   helper.helperType == type, helper.window != nil { return helper }
		for sub in root.subviews {
			if let found = firstHelper(of: type, in: sub, excluding: excluding) { return found }
		}
		return nil
	}
	
	override var intrinsicContentSize: CGSize {
		return subviews.first?.intrinsicContentSize ?? CGSize(width: -1.0, height: -1.0)
	}
}

fileprivate
var ancestorKey: String = {
	//viewControllerForAncestor
	let b64d = "dmlld0NvbnRyb2xsZXJGb3JBbmNlc3Rvcg==".data(using: .utf8)!
	let str = String(data: Data(base64Encoded: b64d)!, encoding: .utf8)!
	return str
}()

internal
struct LNPopupUITransitionBackground: UIViewRepresentable {
	func makeUIView(context: Context) -> UIView {
		return LNPopupUITransitionHelperView(.background)
	}
	
	func updateUIView(_ uiView: UIView, context: Context) {}
}

internal
struct LNPopupUITransitionForeground: UIViewRepresentable {
	func makeUIView(context: Context) -> UIView {
		return LNPopupUITransitionHelperView(.foreground)
	}
	
	func updateUIView(_ uiView: UIView, context: Context) {}
}

internal
var shouldIgnoreCornerAndShadowsSetKey: UInt8 = 0

internal
var swizzleCALayer: () -> Void = {
	let cls = CALayer.self
	
	let setMasksToBoundsSel = #selector(setter: CALayer.masksToBounds)
	let setMasksToBoundsM = class_getInstanceMethod(cls, setMasksToBoundsSel)!
	let setMasksToBoundsImp = method_getImplementation(setMasksToBoundsM)
	let setMasksToBoundsOrig = unsafeBitCast(setMasksToBoundsImp, to: (@convention(c) (CALayer?, Selector, Bool) -> Void).self)
	let setMasksToBoundsNewImp: @convention(block) (CALayer, Bool) -> Void = { layer, masksToBounds in
		if objc_getAssociatedObject(layer, &shouldIgnoreCornerAndShadowsSetKey) as? Bool == true {
			return
		}
		setMasksToBoundsOrig(layer, setMasksToBoundsSel, masksToBounds)
	}
	method_setImplementation(setMasksToBoundsM, imp_implementationWithBlock(setMasksToBoundsNewImp))
	
	let setCornerRadiusSel = #selector(setter: CALayer.cornerRadius)
	let setCornerRadiusM = class_getInstanceMethod(cls, setCornerRadiusSel)!
	let setCornerRadiusImp = method_getImplementation(setCornerRadiusM)
	let setCornerRadiusOrig = unsafeBitCast(setCornerRadiusImp, to: (@convention(c) (CALayer?, Selector, CGFloat) -> Void).self)
	let setCornerRadiusNewImp: @convention(block) (CALayer, CGFloat) -> Void = { layer, cornerRadius in
		if objc_getAssociatedObject(layer, &shouldIgnoreCornerAndShadowsSetKey) as? Bool == true {
			return
		}
		setCornerRadiusOrig(layer, setCornerRadiusSel, cornerRadius)
	}
	method_setImplementation(setCornerRadiusM, imp_implementationWithBlock(setCornerRadiusNewImp))
	
	let setShadowOpacitySel = #selector(setter: CALayer.shadowOpacity)
	let setShadowOpacityM = class_getInstanceMethod(cls, setShadowOpacitySel)!
	let setShadowOpacityImp = method_getImplementation(setShadowOpacityM)
	let setShadowOpacityOrig = unsafeBitCast(setShadowOpacityImp, to: (@convention(c) (CALayer?, Selector, Float) -> Void).self)
	let setShadowOpacityNewImp: @convention(block) (CALayer, Float) -> Void = { layer, shadowOpacity in
		if objc_getAssociatedObject(layer, &shouldIgnoreCornerAndShadowsSetKey) as? Bool == true {
			return
		}
		setShadowOpacityOrig(layer, setShadowOpacitySel, shadowOpacity)
	}
	method_setImplementation(setShadowOpacityM, imp_implementationWithBlock(setShadowOpacityNewImp))
	
	return {}
}()

internal
protocol LNPopupContentHostingControllerTransitionSupport: AnyObject {
	var backgroundViewForTransitionViewLookup: UIView? { get set }
	var foregroundViewForTransitionViewLookup: UIView? { get set }
}

extension LNPopupContentHostingController: LNPopupContentHostingControllerTransitionSupport { }

//
//  LayerBasedTransition.swift
//  LNPopupUI
//
//  Created by Léo Natan on 20/9/25.
//  Copyright © 2020-2025 Léo Natan. All rights reserved.
//

import SwiftUI
import os.log

fileprivate
let logger = {
	Logger(subsystem: "com.LeoNatan.LNPopupUI", category: "Transitions")
}()

@available(iOS 26.0, *) internal
class LNPopupUILayerTransitionHelper: NSObject, LNPopupTransitionView {
	let sourceLayer: CALayer
	
	let shadowLayer: CALayer?
	var origShadowOpacity: Float = 0.0
	
	let cornerRadiusLayers: [CALayer]?
	var originalMasksToBoundsValues: [Bool] = []
	
	init(sourceLayer: CALayer, isFallback: Bool) {
		swizzleCALayer()
		
		self.sourceLayer = sourceLayer
		
		if sourceLayer.masksToBounds == false, sourceLayer.shadowOpacity > 0.0 {
			shadowLayer = sourceLayer
			cornerRadiusLayers = sourceLayer.sublayers
		} else {
			shadowLayer = nil
			cornerRadiusLayers = [sourceLayer]
		}
		
		super.init()
	}
	
	@objc
	var alpha: CGFloat {
		get {
			CGFloat(sourceLayer.opacity)
		}
		set {
			sourceLayer.opacity = Float(newValue)
		}
	}
	
	var cornerRadius: CGFloat {
		get {
			cornerRadiusLayers?.first?.cornerRadius ?? 0.0
		}
		set {
			cornerRadiusLayers?.forEach { $0.cornerRadius = newValue }
		}
	}
	
	var shadow: NSShadow? {
		get {
			nil
		}
		set {}
	}
	var supportsShadow: Bool {
		false
	}
	
	@objc(_transitionWillBeginToState:)
	func transitionWillBegin(to state: UIViewController.PopupPresentationState) {
		originalMasksToBoundsValues = cornerRadiusLayers?.map { $0.masksToBounds } ?? []
		cornerRadiusLayers?.forEach {
			$0.masksToBounds = true
			objc_setAssociatedObject($0, &shouldIgnoreCornerAndShadowsSetKey, true, .OBJC_ASSOCIATION_RETAIN)
		}
		if let shadowLayer {
			origShadowOpacity = shadowLayer.shadowOpacity
			if state == .open {
				UIView.performWithoutAnimation {
					shadowLayer.shadowOpacity = 0.0
				}
				shadowLayer.shadowOpacity = origShadowOpacity
			} else {
				shadowLayer.shadowOpacity = 0.0
			}
			objc_setAssociatedObject(shadowLayer, &shouldIgnoreCornerAndShadowsSetKey, true, .OBJC_ASSOCIATION_RETAIN)
		}
	}
	
	@objc(_transitionDidEnd)
	func transitionDidEnd() {
		cornerRadiusLayers?.forEach { objc_setAssociatedObject($0, &shouldIgnoreCornerAndShadowsSetKey, nil, .OBJC_ASSOCIATION_RETAIN) }
		cornerRadiusLayers?.enumerated().forEach { $1.masksToBounds = originalMasksToBoundsValues[$0] }
		if let shadowLayer {
			objc_setAssociatedObject(shadowLayer, &shouldIgnoreCornerAndShadowsSetKey, nil, .OBJC_ASSOCIATION_RETAIN)
			shadowLayer.shadowOpacity = origShadowOpacity
		}
	}
}

extension LNPopupContentHostingController {
	@available(iOS 26.0, *)
	func layerBasedTransitionViewForPopupTransition(from fromState: UIViewController.PopupPresentationState, to toState: UIViewController.PopupPresentationState, view outView: UnsafeMutablePointer<LNPopupTransitionView>) -> UIView? {
		guard let (layerForTransition, isFallback) = findTransitionLayer(),
			  let cls = NSClassFromString("_LNPopupTransitionView") as Any as? NSObjectProtocol else {
			return nil
		}
		
		let transitionView = cls.perform(Selector(("transitionViewWithSourceLayer:")), with: layerForTransition).takeUnretainedValue() as? UIView
		
		outView.pointee = LNPopupUILayerTransitionHelper(sourceLayer: layerForTransition, isFallback: isFallback)
		
		return transitionView
	}
	
	@available(iOS 26.0, *)
	fileprivate
	func findTransitionLayer() -> (CALayer, Bool)? {
		// AMR: on the first open SwiftUI hasn't mounted the content yet (the sheet is 0 tall), so the
		// target didn't exist until mid-flight and the art didn't fly at all. Mount it at full size now.
		if foregroundViewForTransitionViewLookup == nil, let window = viewIfLoaded?.window {
			UIView.performWithoutAnimation {
				let frame = view.frame
				view.frame = window.bounds
				view.setNeedsLayout()
				view.layoutIfNeeded()
				view.frame = frame
			}
		}
		//iOS 26 changes how non-UIViews are handled
		amrTxLog("TX lookup fg=\(foregroundViewForTransitionViewLookup == nil ? "nil" : "set") wrapper=\(foregroundViewForTransitionViewLookup?.superview == nil ? "nil" : "set") container=\(foregroundViewForTransitionViewLookup?.superview?.superview == nil ? "nil" : "set") sublayers=\(foregroundViewForTransitionViewLookup?.superview?.superview?.layer.sublayers?.count ?? -1) index=\(foregroundViewForTransitionViewLookup?.superview.flatMap { w in w.superview?.layer.sublayers?.firstIndex(of: w.layer) } ?? -1)")
		guard let foregroundViewForTransitionViewLookup,
			  let foregroundWrapper = foregroundViewForTransitionViewLookup.superview,
			  let foregroundContainer = foregroundWrapper.superview,
			  let indexOfForeground = foregroundContainer.layer.sublayers?.firstIndex(of: foregroundWrapper.layer) else {
			return nil
		}
		
		if indexOfForeground > 1 {
			logger.warning("Unsupported view for popup transition, results will not be optimal. Consider simplifying your transition target view.")
			return (foregroundContainer.layer, true)
		} else if let layer = foregroundContainer.layer.sublayers?.first {
			return (layer, false)
		}
		
		return nil
	}
}

// AMR TEST 1c diagnostics: why the art transition target is not found.
internal func amrTxLog(_ line: String) {
	#if DEBUG
	guard let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
	let url = dir.appendingPathComponent("amr-tx.log")
	let data = Data((line + "\n").utf8)
	if let h = try? FileHandle(forWritingTo: url) { h.seekToEndOfFile(); h.write(data); try? h.close() } else { try? data.write(to: url) }
	#endif
}

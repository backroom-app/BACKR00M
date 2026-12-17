# Dock-matched Liquid Glass — the approved recipe

Confirmed by the user on Dec 16, 2026 as matching the macOS Dock exactly.
Also the rim style to use around images in BACKR00M. Code: `Sources/Glass.swift`.
Source: DockPlayer `docs/DOCK-GLASS.md` at 310ebcc. The owner said "never lose this": this copy is canonical for Backroom image rims.

## 1. Base
Apple's public **clear** glass: `NSGlassEffectView` with `style = .clear`
(iOS: `UIGlassEffect(style: .clear)` / SwiftUI `.glassEffect(.clear)`).

## 2. No fog (the Dock has zero blur)
On the glass's backdrop layer (`CABackdropLayer` with filter `glassBackground`):
- `inputBlurRadius` = 0 (stock ~7pt)
- `inputFaceColorMatrixFillColor` = white, alpha 0 (stock faint white haze)

`layer.setValue(v, forKeyPath: "filters.glassBackground.<key>")`. The system rebuilds
these on layout and when other apps activate, so reapply after both.
Leave edge refraction at stock — it is not the problem.

## 3. Rim — built the way the Dock builds it (DockCore `RimLayerController`)
Topmost sublayer of the glass view's layer:
- `CASDFLayer`, `smoothness` 8, `compositingFilter` = `"plusL"` (adds light, doesn't paint white)
  - child `CASDFElementLayer`, frame = glass bounds, `cornerRadius` = glass radius, `cornerCurve` continuous
- `effect` = `CASDFKeyFillHighlightEffect`:
  - `keyColor` / `fillColor` = white α1
  - **`keyAmount` / `fillAmount` = 0.07** (very dim — 0.5 is a solid white line, 0.15 still too bright)
  - `keyAngle` 0 (top), `fillAngle` π (bottom)
  - `keyHeight` / `fillHeight` 0.75, `keySpread` / `fillSpread` 0.8727, `curvature` 0.7
  - `diffuseAmountScale` 0.15, `diffuseHeightScale` 8, `diffuseSpreadScale` 0.65

Don't try to revive the glass's own hidden highlight layer (`@2`): it ships at opacity 0,
light colors alpha 0, and its SDF shape source is 0×0.

## 4. Window / panel
- Glass must not fill its window edge to edge, or the window clips its shadow into a
  hard dark line — leave ~30pt transparent room.
- A never-key panel gets the flatter "subdued" glass; override `_subduedState` → 0 and
  ignore `_windowChangedKeyState`.

## Rejected as "fake" (don't do these)
Drawn gradient strokes, white/black tints or overlays, `inputRingShadow*` (dark outline),
the white-milky glass variants (e.g. `_variant` 6).

All private API (KVC on CA filters, private `CASDF*` classes): fine for personal apps,
not App Store-safe.

## Unreleased

- Add `ColorWipeTransition` with a `WipeDirection` (left to right, right to left, top to bottom, bottom to top) to choose the sweep direction.
- `ColorWipeTransition` has a `curvature` option to bow the leading edge.
- Add `LiquidWaveTransition`: crests of color roll across the screen, with `waves`, `amplitude` and `spins` controls.
- Add `LiquidWashTransition`: colors wash through the page with uneven fronts and soft edges, with `turbulence` and `softness` controls.
- Add `FoamWaveTransition`: layered foam billows out of a corner, with droplets, and washes the page in. It starts from `tapPosition` when given.

## 0.1.0

- First version: `AnimatedTransition`, `RippleTransition`, `AnimatedPageRoute`, `AnimatedPage` and `context.pushAnimated`.

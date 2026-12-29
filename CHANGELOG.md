## Unreleased

- Add `SplashTransition`: a cartoon wave rushes in, floods the screen and drains away.
- Add `FoamSplashTransition`: a streak of foam falls, bursts into two-tone blobs over the screen, then rises and breaks into droplets.
- Add `ColorWipeTransition` with a `WipeDirection` (left to right, right to left, top to bottom, bottom to top) to choose the sweep direction.
- `ColorWipeTransition` has a `curvature` option to bow the leading edge.
- Add `LiquidWaveTransition`: liquid rolls in as crests, or rises in spikes with `spikes`, and can throw a spray of droplets with `droplets`. Controls include `waves`, `amplitude`, `spins`.
- Add `DissolveTransition`: small squares appear in random order.
- Add `CheckerboardTransition`: squares wipe in, every other one a beat later.
- Add `BlindsTransition`: parallel slats open up.
- Add `CombTransition`: interlocking strips slide in from opposite sides.
- Add `HoneycombTransition`: hexagons spin into place, spreading from the tap.
- Add `GlitterTransition`: small hexagons flip over in a glinting sweep.
- Add `VortexTransition`: a cloud of tiles spirals into place.
- Add `ShredTransition`: thin shreds arrive from above and below.
- The slideshow effects take a list of `colors`.
- Add `SceneTransition`, for effects that move both pages, and `TransitionPreview`. The minimum Flutter version is now 3.27.
- Add the subtle slideshow effects: `CrossFadeTransition`, `PushTransition`, `SplitTransition`, `RevealTransition`, `CutTransition`, `RandomBarsTransition`, `ShapeTransition`, `UncoverTransition`, `CoverTransition`, `FlashTransition`.
- Add the exciting slideshow effects: `FallOverTransition`, `DrapeTransition`, `CurtainsTransition`, `WindTransition`, `PrestigeTransition`, `FractureTransition`, `CrushTransition`, `PeelOffTransition`, `PageCurlTransition`, `AeroplaneTransition`, `OrigamiTransition`, `ClockTransition`, `SwitchTransition`, `FlipTransition`, `GalleryTransition`, `CubeTransition`, `DoorsTransition`, `BoxTransition`, `ZoomTransition`.
- Add the dynamic slideshow effects: `PanTransition`, `FerrisWheelTransition`, `ConveyorTransition`, `RotateTransition`, `WindowTransition`, `OrbitTransition`, `FlyThroughTransition`.
- Add `randomTransition`, `slideshowTransitions` and `NoTransition`.

## 0.1.0

- First version: `AnimatedTransition`, `RippleTransition`, `AnimatedPageRoute`, `AnimatedPage` and `context.pushAnimated`.

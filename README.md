# animated_page_transition

Animated page transitions for Flutter: a wavy multi-color ripple, a directional color wipe, a liquid wave that can also splash, a falling foam splash and a cartoon wave splash. No third-party runtime dependencies.

## Install

```yaml
dependencies:
  animated_page_transition:
    path: ../animated_page_transition
```

## Use

```dart
import 'package:animated_page_transition/animated_page_transition.dart';

// From the center
context.pushAnimated(const NextPage());

// From where the user tapped, with your own colors
GestureDetector(
  onTapUp: (details) => context.pushAnimated(
    const NextPage(),
    tapPosition: details.globalPosition,
    transition: const RippleTransition(colors: [Colors.orange, Colors.red]),
  ),
  child: const Text('Open'),
);
```

With `Navigator.pages` or go_router:

```dart
GoRoute(
  path: '/next',
  pageBuilder: (context, state) =>
      AnimatedPage(key: state.pageKey, child: const NextPage()),
);
```

## Ripple settings

| `RippleTransition` field | Default | Effect |
|---|---|---|
| `DissolveTransition` | Small squares appear in random order | `blockSize` 28 |
| `CheckerboardTransition` | Squares wipe in, every other one a beat later | `columns` 8, `direction` |
| `BlindsTransition` | Parallel slats open up | `slats` 8, `direction` |
| `CombTransition` | Interlocking strips slide in from opposite sides | `teeth` 10, `direction` |
| `HoneycombTransition` | Hexagons spin into place, spreading from the tap | `cellRadius` 52, `backdrop` |
| `GlitterTransition` | Small hexagons flip over in a glinting sweep | `cellRadius` 26, `direction` |
| `VortexTransition` | A cloud of tiles spirals into place | `tileSize` 34, `direction`, `backdrop` |
| `ShredTransition` | Thin shreds arrive from above and below | `strips` 28, `backdrop` |
| `colors` | 3 blues and purple | Ring colors and ring count |
| `duration` | 1100 ms | Speed of push and pop |
| `curve` | `easeInOutCubic` | Easing of each ring |
| `stagger` | 0.12 | Delay between rings |
| `waveHeight` | 18 | Edge wobble, 0 for a circle |
| `waveCount` | 8 | Number of bumps |
| `waveSpins` | 1 | Rotation of the bumps |

## Color wipe

`ColorWipeTransition` sweeps solid color blocks across the screen, then wipes the new page in from the same edge. Choose the sweep direction with `direction`.

```dart
context.pushAnimated(
  const NextPage(),
  transition: const ColorWipeTransition(
    direction: WipeDirection.bottomToTop,
    curvature: 0.3,
    colors: [Colors.pink, Colors.purple],
  ),
);
```

| `ColorWipeTransition` field | Default | Effect |
|---|---|---|
| `colors` | 3 pinks and purples | Block colors, first block leading. May be empty |
| `direction` | `WipeDirection.leftToRight` | Edge the wipe starts from: `leftToRight`, `rightToLeft`, `topToBottom` or `bottomToTop` |
| `curvature` | 0 | Bow of the leading edge. 0 is straight, positive bulges the middle ahead, negative pulls it back. About ±0.5 is a strong arc |
| `duration` | 1000 ms | Speed of push and pop |
| `curve` | `easeInOutCubic` | Easing of each block and the page |
| `stagger` | 0.12 | Delay between blocks |

`tapPosition` is ignored by the color wipe, because the wipe always starts from its edge.

## Liquid wave

`LiquidWaveTransition` brings liquid in from an edge. By default it rolls in as crests. Set `spikes` for a splash: the front rises in sharp spikes instead. Set `droplets` to throw a spray of detached droplets clear of the front. It uses the same `direction` as the color wipe.

```dart
// Rolling crests
context.pushAnimated(
  const NextPage(),
  transition: const LiquidWaveTransition(
    direction: WipeDirection.topToBottom,
    waves: 3,
    amplitude: 0.1,
  ),
);

// A splash from the bottom with a spray of droplets
context.pushAnimated(
  const NextPage(),
  transition: const LiquidWaveTransition(
    direction: WipeDirection.bottomToTop,
    spikes: 7,
    amplitude: 0.2,
    droplets: true,
  ),
);
```

| `LiquidWaveTransition` field | Default | Effect |
|---|---|---|
| `colors` | 3 blues and purple | Layer colors, first layer leading. May be empty |
| `direction` | `WipeDirection.leftToRight` | Edge the liquid comes in from |
| `waves` | 2 | Number of rolling crests across the screen. Used when `spikes` is 0 |
| `amplitude` | 0.08 | Height of the crests or spikes, as a fraction of the sweep length |
| `spins` | 0.5 | How far the crests or spikes travel, in cycles. Negative reverses |
| `spikes` | 0 | Number of sharp spikes across the screen. 0 gives rolling crests |
| `droplets` | false | Whether a spray of detached droplets is thrown clear of the front |
| `duration` | 1100 ms | Speed of push and pop |
| `curve` | `easeInOutCubic` | Easing of each layer and the page |
| `stagger` | 0.12 | Delay between layers |

## Foam splash

`FoamSplashTransition` drops a streak of foam onto the screen. It bursts into big blobs that cover everything, then rises to reveal the new page, breaking into drips and droplets that float up and vanish. It is drawn flat in two tones, with a thick rim under each blob and a drop shadow.

```dart
context.pushAnimated(
  const NextPage(),
  transition: const FoamSplashTransition(
    color: Color(0xFF57BBB0),
    borderColor: Color(0xFF136862),
  ),
);
```

| `FoamSplashTransition` field | Default | Effect |
|---|---|---|
| `color` | light teal | Face of each blob |
| `borderColor` | dark teal | Rim around the blobs |
| `shadowColor` | 40% black | Drop shadow. Transparent turns it off |
| `rim` | 0.2 | Rim thickness as a fraction of blob size, 0 to 0.5 |
| `droplets` | 60 | Loose droplets left behind. 0 also removes the drip strings |
| `duration` | 2500 ms | Speed of push and pop |

`tapPosition` is ignored, because the foam always falls from the top. Pop plays the animation backwards.

## Splash

`SplashTransition` is a cartoon wave. A splash rushes in from the right, throws up foam, floods the screen with streaked water and bubbles, then drains away to reveal the new page. It plays 41 hand-drawn frames as vector shapes, so it stays sharp at any size and needs no asset files.

```dart
context.pushAnimated(
  const NextPage(),
  transition: const SplashTransition(),
);
```

| `SplashTransition` field | Default | Effect |
|---|---|---|
| `foamColor` | pale aqua | The foam |
| `shadeColor` | light teal | Shaded side of the foam |
| `waterColor` | blue teal | Body of the water |
| `deepColor` | dark teal | Streaks and shadows in the water |
| `duration` | 2800 ms | Speed of push and pop |

The artwork is 16:9 and covers the screen, so tall screens crop its sides. The view follows the incoming splash, then settles on the middle. `tapPosition` is ignored. Pop plays the animation backwards.

## Slideshow effects

Transitions modelled on presentation slide effects. Each takes a `duration` and a list of `colors`, and has a `copyWith`. `colors` is empty by default.

- `DissolveTransition`, `CheckerboardTransition` and `BlindsTransition` run a layer of each color through the pattern ahead of the page, spaced by `stagger` (0.12).
- The others wash their moving pieces in the colors, clearing as the pieces land. `GlitterTransition` also glints in them instead of white.

```dart
context.pushAnimated(
  const NextPage(),
  transition: const DissolveTransition(colors: [Colors.teal, Colors.indigo]),
);
```

`CombTransition`, `HoneycombTransition`, `GlitterTransition`, `VortexTransition` and `ShredTransition` move pieces of the new page: they draw a snapshot of it while animating, so content that changes on that page is frozen until the transition ends. Pop plays each effect backwards, which is where the old page appears to break apart.

| Transition | Effect | Settings and defaults |
|---|---|---|

## Moving both pages

These effects move the old page as well as the new one. They draw pictures of both pages while animating, so anything changing on them is frozen until the transition ends, and platform views cannot be captured. Pop plays the effect backwards.

```dart
context.pushAnimated(const NextPage(), transition: const CubeTransition());
```

Each takes `duration`, `direction`, `colors` (washed over the moving pages, empty by default) and `backdrop` (seen where neither page covers the screen), and has a `copyWith`. They work with `AnimatedPageRoute`, `AnimatedPage` and `context.pushAnimated`, and the page you are leaving can be any modal route, such as a `MaterialPageRoute`. To show one without a `Navigator`, use `TransitionPreview`.

To write your own, extend `SceneTransition` and draw the frame in `paint`. `Scene` has helpers for flat pages (`draw`), 3D placement (`place`), bending sheets (`sheet`) and shards (`triangle`).

### Subtle

| Transition | Effect |
|---|---|
| `CrossFadeTransition` | The old page fades into the new one. |
| `PushTransition` | The new page pushes the old one off the screen. |
| `SplitTransition` | The old page parts from the middle to show the new one. |
| `RevealTransition` | The old page drifts away as it fades, and the new one settles in. |
| `CutTransition` | A hard cut through black. |
| `RandomBarsTransition` | The new page appears in thin bars, in random order. |
| `ShapeTransition` | The new page opens in a circle that grows from the tap. |
| `UncoverTransition` | The old page slides away from over the new one. |
| `CoverTransition` | The new page slides in over the old one. |
| `FlashTransition` | A burst of light, behind which the page changes. |

### Exciting

| Transition | Effect |
|---|---|
| `FallOverTransition` | The old page topples away, hinged at its foot. |
| `DrapeTransition` | The new page drops in like a hanging sheet. |
| `CurtainsTransition` | The old page is drawn apart like a pair of curtains. |
| `WindTransition` | The old page is blown away, rippling as it goes. |
| `PrestigeTransition` | The old page is whipped away like a magician's cloth. |
| `FractureTransition` | The old page shatters and its shards fall away. |
| `CrushTransition` | The old page is crumpled into a ball and tossed away. |
| `PeelOffTransition` | The old page is peeled off from its bottom corner. |
| `PageCurlTransition` | The old page curls over like the leaf of a book. |
| `AeroplaneTransition` | The old page folds into a paper plane and flies off. |
| `OrigamiTransition` | The old page folds into a bird and flaps away. |
| `ClockTransition` | The new page is swept in like the hand of a clock. |
| `SwitchTransition` | The pages swap places, one passing behind the other. |
| `FlipTransition` | The page turns over, with the new one on its back. |
| `GalleryTransition` | The pages pass by like pictures on a gallery wall. |
| `CubeTransition` | The pages are two sides of a turning cube. |
| `DoorsTransition` | The old page swings open like a pair of doors. |
| `BoxTransition` | Seen from inside a box that turns to the next wall. |
| `ZoomTransition` | The new page grows from the tap to fill the screen. |

### Dynamic

| Transition | Effect |
|---|---|
| `PanTransition` | The view pans from one page to the next, stepping back on the way. |
| `FerrisWheelTransition` | The pages ride round a wheel below the screen. |
| `ConveyorTransition` | The pages ride past on a belt, angled to the viewer. |
| `RotateTransition` | The old page turns away on a hinge as the new one swings in. |
| `WindowTransition` | The new page closes in from both sides like window shutters. |
| `OrbitTransition` | The view circles round from one page to the next. |
| `FlyThroughTransition` | The view flies through the old page to reach the new one. |

### Random and none

`randomTransition()` returns one of `slideshowTransitions` at random; call it once per navigation. `NoTransition` shows the new page at once.

```dart
context.pushAnimated(const NextPage(), transition: randomTransition());
```

## Run the example

The example is a small studio: pick a transition, play, loop or scrub it in the preview, and change its colors, motion and shape.

```bash
cd example
flutter create .
flutter run
```

## Add a transition

1. Create `lib/src/transitions/<name>_transition.dart`.
2. Extend `AnimatedTransition` and implement `duration` and `build`.
3. Export it from `lib/animated_page_transition.dart`.

```dart
class FadeTransitionEffect extends AnimatedTransition {
  const FadeTransitionEffect();

  @override
  Duration get duration => const Duration(milliseconds: 400);

  @override
  Widget build(context, animation, origin, child) =>
      FadeTransition(opacity: animation, child: child);
}

context.pushAnimated(const NextPage(), transition: const FadeTransitionEffect());
```

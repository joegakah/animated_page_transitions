# animated_page_transition

Animated page transitions for Flutter: a wavy multi-color ripple, a directional color wipe, and liquid wave and wash transitions, and a foam wave. No third-party runtime dependencies.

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

`LiquidWaveTransition` rolls bands of color across the screen in regular crests, then the new page rolls in behind them. It uses the same `direction` as the color wipe.

```dart
context.pushAnimated(
  const NextPage(),
  transition: const LiquidWaveTransition(
    direction: WipeDirection.topToBottom,
    waves: 3,
    amplitude: 0.1,
  ),
);
```

| `LiquidWaveTransition` field | Default | Effect |
|---|---|---|
| `colors` | 3 blues and purple | Band colors, first band leading. May be empty |
| `direction` | `WipeDirection.leftToRight` | Edge the wave starts from |
| `waves` | 2 | Number of crests across the screen. 0 is a flat front |
| `amplitude` | 0.08 | Height of the crests, as a fraction of the sweep length |
| `spins` | 0.5 | How far the crests travel, in cycles. Negative reverses |
| `duration` | 1100 ms | Speed of push and pop |
| `curve` | `easeInOutCubic` | Easing of each band and the page |
| `stagger` | 0.12 | Delay between bands |

## Liquid wash

`LiquidWashTransition` washes colors through the page like spilled liquid. Each front is uneven and churns as it goes, and the edges are soft.

```dart
context.pushAnimated(
  const NextPage(),
  transition: const LiquidWashTransition(
    direction: WipeDirection.rightToLeft,
    turbulence: 0.15,
    softness: 20,
  ),
);
```

| `LiquidWashTransition` field | Default | Effect |
|---|---|---|
| `colors` | 3 pinks and purples | Wash colors, first wash leading. May be empty |
| `direction` | `WipeDirection.leftToRight` | Edge the liquid flows from |
| `turbulence` | 0.1 | How uneven the front is, as a fraction of the sweep length. 0 is straight |
| `softness` | 14 | Blur of each color's edge, in logical pixels. 0 is a hard edge |
| `duration` | 1400 ms | Speed of push and pop |
| `curve` | `easeInOutCubic` | Easing of each wash and the page |
| `stagger` | 0.14 | Delay between washes |

Both liquid transitions ignore `tapPosition`, like the color wipe.

## Foam wave

`FoamWaveTransition` billows foam out of a corner in layered crests, with droplets flying off the leading edge, and washes the new page in behind it. It starts from the tap position when you pass `tapPosition`, and from the bottom-right corner otherwise.

```dart
context.pushAnimated(
  const NextPage(),
  transition: const FoamWaveTransition(crests: 7, billow: 0.16),
);
```

| `FoamWaveTransition` field | Default | Effect |
|---|---|---|
| `colors` | 4 foam to dark-teal shades | Layer colors, outermost foam first. May be empty |
| `crests` | 5 | Number of billows around the front |
| `billow` | 0.12 | Height of the billows, as a fraction of the screen diagonal |
| `spins` | 0.3 | How far the billows travel, in cycles. Negative reverses |
| `droplets` | true | Whether droplets fly off the leading edge |
| `duration` | 1300 ms | Speed of push and pop |
| `curve` | `easeInOutCubic` | Easing of each layer and the page |
| `stagger` | 0.1 | Delay between layers |

## Run the example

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

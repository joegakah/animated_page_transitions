# animated_page_transition

Animated page transitions for Flutter: a wavy multi-color ripple and a directional color wipe. No third-party runtime dependencies.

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

import 'dart:math' as math;

import 'animated_transition.dart';
import 'transitions/aeroplane_transition.dart';
import 'transitions/box_transition.dart';
import 'transitions/clock_transition.dart';
import 'transitions/conveyor_transition.dart';
import 'transitions/cover_transition.dart';
import 'transitions/cross_fade_transition.dart';
import 'transitions/crush_transition.dart';
import 'transitions/cube_transition.dart';
import 'transitions/curtains_transition.dart';
import 'transitions/cut_transition.dart';
import 'transitions/doors_transition.dart';
import 'transitions/drape_transition.dart';
import 'transitions/fall_over_transition.dart';
import 'transitions/ferris_wheel_transition.dart';
import 'transitions/flash_transition.dart';
import 'transitions/flip_transition.dart';
import 'transitions/fly_through_transition.dart';
import 'transitions/fracture_transition.dart';
import 'transitions/gallery_transition.dart';
import 'transitions/orbit_transition.dart';
import 'transitions/origami_transition.dart';
import 'transitions/page_curl_transition.dart';
import 'transitions/pan_transition.dart';
import 'transitions/peel_off_transition.dart';
import 'transitions/prestige_transition.dart';
import 'transitions/push_transition.dart';
import 'transitions/random_bars_transition.dart';
import 'transitions/reveal_transition.dart';
import 'transitions/rotate_transition.dart';
import 'transitions/shape_transition.dart';
import 'transitions/split_transition.dart';
import 'transitions/switch_transition.dart';
import 'transitions/uncover_transition.dart';
import 'transitions/wind_transition.dart';
import 'transitions/window_transition.dart';
import 'transitions/zoom_transition.dart';

/// Every effect that [randomTransition] picks from.
const slideshowTransitions = <AnimatedTransition>[
  CrossFadeTransition(),
  PushTransition(),
  SplitTransition(),
  RevealTransition(),
  CutTransition(),
  RandomBarsTransition(),
  ShapeTransition(),
  UncoverTransition(),
  CoverTransition(),
  FlashTransition(),
  FallOverTransition(),
  DrapeTransition(),
  CurtainsTransition(),
  WindTransition(),
  PrestigeTransition(),
  FractureTransition(),
  CrushTransition(),
  PeelOffTransition(),
  PageCurlTransition(),
  AeroplaneTransition(),
  OrigamiTransition(),
  ClockTransition(),
  SwitchTransition(),
  FlipTransition(),
  GalleryTransition(),
  CubeTransition(),
  DoorsTransition(),
  BoxTransition(),
  ZoomTransition(),
  PanTransition(),
  FerrisWheelTransition(),
  ConveyorTransition(),
  RotateTransition(),
  WindowTransition(),
  OrbitTransition(),
  FlyThroughTransition(),
];

/// One of [slideshowTransitions] at random. Call it once per navigation.
AnimatedTransition randomTransition([math.Random? random]) {
  final from = random ?? math.Random();
  return slideshowTransitions[from.nextInt(slideshowTransitions.length)];
}

import 'package:animated_page_transition/animated_page_transition.dart';

import 'scene_checks.dart';

void main() {
  sceneTests(const [
    PanTransition(),
    FerrisWheelTransition(),
    ConveyorTransition(),
    RotateTransition(),
    WindowTransition(),
    OrbitTransition(),
    FlyThroughTransition(),
  ]);
}

import 'package:page_motion/page_motion.dart';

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

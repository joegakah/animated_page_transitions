# animated_page_transition

Flutter package of animated page transitions. Ripple is the first one.

## Layout
- `lib/animated_page_transition.dart`: public exports
- `lib/src/animated_transition.dart`: `AnimatedTransition` base class
- `lib/src/animated_page_route.dart`: route, page and `context.pushAnimated`
- `lib/src/transitions/`: one file per transition
- `example/`: demo app with live controls

## Commands
- `flutter pub get`
- `flutter analyze`
- `flutter test`
- `dart format .`
- `cd example && flutter create . && flutter run`

## Status
The code has not yet been compiled or tested. Start by running analyze and test,
then fix any errors.

## Rules
- No third-party runtime dependencies.
- Each transition extends `AnimatedTransition`, keeps a stable widget tree shape
  and gets a test. Export it from the main library file.
- Update README.md and CHANGELOG.md when the public API changes.

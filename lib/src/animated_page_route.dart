import 'package:flutter/material.dart';

import 'animated_transition.dart';
import 'outgoing_page.dart';
import 'transitions/ripple_transition.dart';

/// A route that opens [page] with an animated transition. For `Navigator.push`.
class AnimatedPageRoute<T> extends PageRouteBuilder<T> {
  /// Creates an animated route.
  AnimatedPageRoute({
    required Widget page,
    this.transition = const RippleTransition(),
    this.origin,
    super.settings,
  }) : super(
          transitionDuration: transition.duration,
          reverseTransitionDuration: transition.duration,
          pageBuilder: (context, animation, secondaryAnimation) => page,
        );

  /// The animation to play.
  final AnimatedTransition transition;

  /// Start of the transition in the navigator's coordinates. Null means center.
  final Offset? origin;

  final _outgoing = OutgoingPage();

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      transition.needsOutgoingPage ? _outgoing.delegate : null;

  @override
  void dispose() {
    _outgoing.dispose();
    super.dispose();
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return OutgoingPageScope(
      outgoing: _outgoing,
      child: Builder(
        builder: (context) =>
            transition.build(context, animation, origin, child),
      ),
    );
  }
}

/// A [Page] with an animated transition, for `Navigator.pages` and packages like go_router.
class AnimatedPage<T> extends Page<T> {
  /// Creates an animated page.
  const AnimatedPage({
    required this.child,
    this.transition = const RippleTransition(),
    this.origin,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  /// The page content.
  final Widget child;

  /// The animation to play.
  final AnimatedTransition transition;

  /// Start of the transition in the navigator's coordinates. Null means center.
  final Offset? origin;

  @override
  Route<T> createRoute(BuildContext context) => _AnimatedRoute<T>(this);
}

// Reads from `settings` so that an updated AnimatedPage is picked up.
class _AnimatedRoute<T> extends PageRoute<T> {
  _AnimatedRoute(AnimatedPage<T> page) : super(settings: page);

  AnimatedPage<T> get _page => settings as AnimatedPage<T>;

  final _outgoing = OutgoingPage();

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      _page.transition.needsOutgoingPage ? _outgoing.delegate : null;

  @override
  void dispose() {
    _outgoing.dispose();
    super.dispose();
  }

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => _page.transition.duration;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return _page.child;
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return OutgoingPageScope(
      outgoing: _outgoing,
      child: Builder(
        builder: (context) =>
            _page.transition.build(context, animation, _page.origin, child),
      ),
    );
  }
}

/// Shortcut for pushing an [AnimatedPageRoute].
extension AnimatedNavigation on BuildContext {
  /// Pushes [page] with an animation.
  ///
  /// [tapPosition] is a global position, such as `details.globalPosition`.
  Future<T?> pushAnimated<T>(
    Widget page, {
    AnimatedTransition transition = const RippleTransition(),
    Offset? tapPosition,
  }) {
    final navigator = Navigator.of(this);
    final box = navigator.context.findRenderObject()! as RenderBox;
    return navigator.push<T>(
      AnimatedPageRoute<T>(
        page: page,
        transition: transition,
        origin: tapPosition == null ? null : box.globalToLocal(tapPosition),
      ),
    );
  }
}

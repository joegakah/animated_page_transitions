import 'package:flutter/material.dart';

import 'animated_transition.dart';
import 'outgoing_page.dart';

/// Shows a transition between two widgets without a `Navigator`, for previews.
///
/// [animation] runs from 0, showing [from], to 1, showing [to].
class TransitionPreview extends StatefulWidget {
  /// Creates a preview.
  const TransitionPreview({
    super.key,
    required this.transition,
    required this.animation,
    required this.from,
    required this.to,
    this.origin,
  });

  /// The transition to show.
  final AnimatedTransition transition;

  /// Drives the transition.
  final Animation<double> animation;

  /// The page being left.
  final Widget from;

  /// The page being opened.
  final Widget to;

  /// Where the transition starts from, for those that use it.
  final Offset? origin;

  @override
  State<TransitionPreview> createState() => _TransitionPreviewState();
}

class _TransitionPreviewState extends State<TransitionPreview> {
  final _outgoing = OutgoingPage();

  @override
  void dispose() {
    _outgoing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OutgoingPageScope(
      outgoing: _outgoing,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (widget.transition.needsOutgoingPage)
            PageCapture(
              outgoing: _outgoing,
              animation: widget.animation,
              child: widget.from,
            )
          else
            widget.from,
          Builder(
            builder: (context) => widget.transition.build(
              context,
              widget.animation,
              widget.origin,
              widget.to,
            ),
          ),
        ],
      ),
    );
  }
}

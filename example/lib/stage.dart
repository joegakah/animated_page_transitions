import 'dart:async';

import 'package:animated_page_transition/animated_page_transition.dart';
import 'package:flutter/material.dart';

import 'pages.dart';

/// Plays a transition in a frame, with controls to loop and scrub through it.
class Stage extends StatefulWidget {
  const Stage({super.key, required this.name, required this.transition});

  /// Name of the transition. A new name plays it from the start.
  final String name;

  final AnimatedTransition transition;

  @override
  State<Stage> createState() => _StageState();
}

class _StageState extends State<Stage> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.transition.duration,
  )..addStatusListener(_onStatus);

  Offset? _origin;
  bool _loop = false;
  Timer? _pause;

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void didUpdateWidget(Stage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = widget.transition.duration;
    if (oldWidget.name != widget.name) {
      _origin = null;
      _pause?.cancel();
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pause?.cancel();
    _controller.dispose();
    super.dispose();
  }

  // When looping, rest a moment at each end and then play the other way.
  void _onStatus(AnimationStatus status) {
    _pause?.cancel();
    final atEnd = status == AnimationStatus.completed ||
        status == AnimationStatus.dismissed;
    if (_loop && atEnd) {
      _pause = Timer(const Duration(milliseconds: 700), _toggle);
    }
    if (mounted) setState(() {});
  }

  // Plays toward whichever page is not showing.
  void _toggle() {
    if (_controller.value < 0.5) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  void _playOrPause() {
    if (_controller.isAnimating) {
      _controller.stop();
      setState(() {});
    } else {
      _toggle();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: GestureDetector(
              key: const ValueKey('stage'),
              behavior: HitTestBehavior.opaque,
              onTapUp: (details) {
                // A tap is where the effects that have an origin start from.
                if (_controller.value < 0.5) _origin = details.localPosition;
                _toggle();
              },
              child: AbsorbPointer(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const FromPage(),
                    KeyedSubtree(
                      key: ValueKey(widget.name),
                      child: widget.transition.build(
                        context,
                        _controller,
                        _origin,
                        const ToPage(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton.filled(
              tooltip: _controller.isAnimating ? 'Pause' : 'Play',
              onPressed: _playOrPause,
              icon: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => Icon(
                  _controller.isAnimating ? Icons.pause : Icons.play_arrow,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Replay',
              onPressed: () => _controller.forward(from: 0),
              icon: const Icon(Icons.replay),
            ),
            IconButton(
              tooltip: 'Loop',
              isSelected: _loop,
              color: _loop ? scheme.primary : null,
              onPressed: () {
                setState(() => _loop = !_loop);
                _pause?.cancel();
                if (_loop && !_controller.isAnimating) _toggle();
              },
              icon: const Icon(Icons.all_inclusive),
            ),
            Expanded(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => Slider(
                  value: _controller.value,
                  onChanged: (v) {
                    _pause?.cancel();
                    _controller.value = v;
                  },
                ),
              ),
            ),
            IconButton(
              tooltip: 'Open full screen',
              onPressed: () {
                _pause?.cancel();
                _controller.stop();
                context.pushAnimated<void>(
                  Builder(
                    builder: (context) =>
                        ToPage(onBack: () => Navigator.of(context).pop()),
                  ),
                  transition: widget.transition,
                );
              },
              icon: const Icon(Icons.fullscreen),
            ),
          ],
        ),
      ],
    );
  }
}

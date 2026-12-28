import 'package:flutter/material.dart';
import 'package:animated_page_transition/animated_page_transition.dart';

void main() => runApp(const TransitionDemoApp());

// ============================================================
// Demo app for animated_page_transition
// ============================================================

class TransitionDemoApp extends StatelessWidget {
  const TransitionDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF4361EE)),
      home: const HomePage(),
    );
  }
}

const _palettes = <String, List<Color>>{
  'Ocean': [Color(0xFF4CC9F0), Color(0xFF4361EE), Color(0xFF7209B7)],
  'Sunset': [Color(0xFFFFBE0B), Color(0xFFFB5607), Color(0xFFFF006E)],
  'Forest': [Color(0xFFB7E4C7), Color(0xFF52B788), Color(0xFF1B4332)],
  'Mono': [Color(0xFFBDBDBD), Color(0xFF616161), Color(0xFF212121)],
};

const _curves = <String, Curve>{
  'Smooth': Curves.easeInOutCubic,
  'Fast start': Curves.easeOutQuart,
  'Slow start': Curves.easeInCubic,
  'Overshoot': Curves.easeOutBack,
  'Linear': Curves.linear,
};

const _directions = <String, WipeDirection>{
  'Left to right': WipeDirection.leftToRight,
  'Right to left': WipeDirection.rightToLeft,
  'Top to bottom': WipeDirection.topToBottom,
  'Bottom to top': WipeDirection.bottomToTop,
};

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isWipe = false;
  RippleTransition _ripple = const RippleTransition();
  ColorWipeTransition _wipe = const ColorWipeTransition();
  String _palette = 'Ocean';
  String _curve = 'Smooth';
  String _direction = 'Left to right';

  AnimatedTransition get _current => _isWipe ? _wipe : _ripple;

  List<Color> get _colors => _isWipe ? _wipe.colors : _ripple.colors;

  Widget _slider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Row(
      children: [
        SizedBox(width: 110, child: Text(label)),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 48,
          child: Text(
            value.toStringAsFixed(max <= 1 ? 2 : 0),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  // Duration, easing and ring delay are shared by both transitions.
  void _updateShared({
    Duration? duration,
    Curve? curve,
    double? stagger,
  }) {
    setState(() {
      _ripple = _ripple.copyWith(
        duration: duration,
        curve: curve,
        stagger: stagger,
      );
      _wipe = _wipe.copyWith(
        duration: duration,
        curve: curve,
        stagger: stagger,
      );
    });
  }

  void _updateRipple(RippleTransition Function(RippleTransition) change) =>
      setState(() => _ripple = change(_ripple));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page transitions')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Ripple')),
              ButtonSegment(value: true, label: Text('Color wipe')),
            ],
            selected: {_isWipe},
            onSelectionChanged: (selection) =>
                setState(() => _isWipe = selection.first),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in _palettes.entries)
                ChoiceChip(
                  label: Text(entry.key),
                  avatar: CircleAvatar(backgroundColor: entry.value[1]),
                  showCheckmark: false,
                  selected: _palette == entry.key,
                  onSelected: (_) {
                    setState(() {
                      _palette = entry.key;
                      _ripple = _ripple.copyWith(colors: entry.value);
                      _wipe = _wipe.copyWith(colors: entry.value);
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isWipe) ...[
            Row(
              children: [
                const SizedBox(width: 110, child: Text('Direction')),
                DropdownButton<String>(
                  value: _direction,
                  items: [
                    for (final name in _directions.keys)
                      DropdownMenuItem(value: name, child: Text(name)),
                  ],
                  onChanged: (name) {
                    setState(() {
                      _direction = name!;
                      _wipe = _wipe.copyWith(direction: _directions[name]);
                    });
                  },
                ),
              ],
            ),
          ],
          Row(
            children: [
              const SizedBox(width: 110, child: Text('Easing')),
              DropdownButton<String>(
                value: _curve,
                items: [
                  for (final name in _curves.keys)
                    DropdownMenuItem(value: name, child: Text(name)),
                ],
                onChanged: (name) {
                  _curve = name!;
                  _updateShared(curve: _curves[name]);
                },
              ),
            ],
          ),
          _slider(
            'Duration (ms)',
            _current.duration.inMilliseconds.toDouble(),
            300,
            3000,
            (v) => _updateShared(
              duration: Duration(milliseconds: v.round()),
            ),
          ),
          _slider(
            'Block delay',
            _ripple.stagger,
            0,
            0.25,
            (v) => _updateShared(stagger: v),
          ),
          if (_isWipe)
            _slider(
              'Curvature',
              _wipe.curvature,
              -0.5,
              0.5,
              (v) => setState(() => _wipe = _wipe.copyWith(curvature: v)),
            ),
          if (!_isWipe) ...[
            _slider('Wave height', _ripple.waveHeight, 0, 60,
                (v) => _updateRipple((r) => r.copyWith(waveHeight: v))),
            _slider('Wave count', _ripple.waveCount.toDouble(), 2, 16,
                (v) => _updateRipple((r) => r.copyWith(waveCount: v.round()))),
            _slider('Wave spins', _ripple.waveSpins, -3, 3,
                (v) => _updateRipple((r) => r.copyWith(waveSpins: v))),
          ],
          const SizedBox(height: 20),
          // The ripple starts exactly where you tap. A wipe ignores the tap.
          GestureDetector(
            onTapUp: (details) => context.pushAnimated<void>(
              const SecondPage(),
              transition: _current,
              tapPosition: details.globalPosition,
            ),
            child: Container(
              height: 160,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _colors.last,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Text(
                'Tap anywhere here',
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SecondPage extends StatelessWidget {
  const SecondPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF10002B),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Back'),
        ),
      ),
    );
  }
}

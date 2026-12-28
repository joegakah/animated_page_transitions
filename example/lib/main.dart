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
  // One of 'Ripple', 'Wipe', 'Wave', 'Wash' or 'Foam'.
  String _kind = 'Ripple';
  RippleTransition _ripple = const RippleTransition();
  ColorWipeTransition _wipe = const ColorWipeTransition();
  LiquidWaveTransition _wave = const LiquidWaveTransition();
  LiquidWashTransition _wash = const LiquidWashTransition();
  FoamWaveTransition _foam = const FoamWaveTransition();
  String _palette = 'Ocean';
  String _curve = 'Smooth';
  String _direction = 'Left to right';

  AnimatedTransition get _current => switch (_kind) {
        'Wipe' => _wipe,
        'Wave' => _wave,
        'Wash' => _wash,
        'Foam' => _foam,
        _ => _ripple,
      };

  List<Color> get _colors => switch (_kind) {
        'Wipe' => _wipe.colors,
        'Wave' => _wave.colors,
        'Wash' => _wash.colors,
        'Foam' => _foam.colors,
        _ => _ripple.colors,
      };

  double get _stagger => switch (_kind) {
        'Wipe' => _wipe.stagger,
        'Wave' => _wave.stagger,
        'Wash' => _wash.stagger,
        'Foam' => _foam.stagger,
        _ => _ripple.stagger,
      };

  bool get _hasDirection =>
      _kind == 'Wipe' || _kind == 'Wave' || _kind == 'Wash';

  Widget _slider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged, {
    int? divisions,
  }) {
    return Row(
      children: [
        SizedBox(width: 110, child: Text(label)),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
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

  // Duration, easing, block delay and colors are shared by every transition.
  void _setShared({
    Duration? duration,
    Curve? curve,
    double? stagger,
    List<Color>? colors,
  }) {
    setState(() {
      _ripple = _ripple.copyWith(
        duration: duration,
        curve: curve,
        stagger: stagger,
        colors: colors,
      );
      _wipe = _wipe.copyWith(
        duration: duration,
        curve: curve,
        stagger: stagger,
        colors: colors,
      );
      _wave = _wave.copyWith(
        duration: duration,
        curve: curve,
        stagger: stagger,
        colors: colors,
      );
      _wash = _wash.copyWith(
        duration: duration,
        curve: curve,
        stagger: stagger,
        colors: colors,
      );
      _foam = _foam.copyWith(
        duration: duration,
        curve: curve,
        stagger: stagger,
        colors: colors,
      );
    });
  }

  // Direction applies to the wipe and both liquid transitions.
  void _setDirection(WipeDirection direction) {
    setState(() {
      _wipe = _wipe.copyWith(direction: direction);
      _wave = _wave.copyWith(direction: direction);
      _wash = _wash.copyWith(direction: direction);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page transitions')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Ripple', label: Text('Ripple')),
              ButtonSegment(value: 'Wipe', label: Text('Wipe')),
              ButtonSegment(value: 'Wave', label: Text('Wave')),
              ButtonSegment(value: 'Wash', label: Text('Wash')),
              ButtonSegment(value: 'Foam', label: Text('Foam')),
            ],
            selected: {_kind},
            onSelectionChanged: (selection) =>
                setState(() => _kind = selection.first),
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
                    _palette = entry.key;
                    _setShared(colors: entry.value);
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (_hasDirection)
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
                    _direction = name!;
                    _setDirection(_directions[name]!);
                  },
                ),
              ],
            ),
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
                  _setShared(curve: _curves[name]);
                },
              ),
            ],
          ),
          _slider(
            'Duration (ms)',
            _current.duration.inMilliseconds.toDouble(),
            300,
            3000,
            (v) => _setShared(duration: Duration(milliseconds: v.round())),
          ),
          _slider(
            'Block delay',
            _stagger,
            0,
            0.25,
            (v) => _setShared(stagger: v),
          ),
          if (_kind == 'Ripple') ...[
            _slider(
              'Wave height',
              _ripple.waveHeight,
              0,
              60,
              (v) => setState(() => _ripple = _ripple.copyWith(waveHeight: v)),
            ),
            _slider(
              'Wave count',
              _ripple.waveCount.toDouble(),
              2,
              16,
              (v) => setState(
                () => _ripple = _ripple.copyWith(waveCount: v.round()),
              ),
            ),
            _slider(
              'Wave spins',
              _ripple.waveSpins,
              -3,
              3,
              (v) => setState(() => _ripple = _ripple.copyWith(waveSpins: v)),
            ),
          ],
          if (_kind == 'Wipe')
            _slider(
              'Curvature',
              _wipe.curvature,
              -0.5,
              0.5,
              (v) => setState(() => _wipe = _wipe.copyWith(curvature: v)),
            ),
          if (_kind == 'Wave') ...[
            _slider(
              'Crests',
              _wave.waves.toDouble(),
              0,
              8,
              (v) => setState(() => _wave = _wave.copyWith(waves: v.round())),
              divisions: 8,
            ),
            _slider(
              'Amplitude',
              _wave.amplitude,
              0,
              0.3,
              (v) => setState(() => _wave = _wave.copyWith(amplitude: v)),
            ),
            _slider(
              'Travel',
              _wave.spins,
              -2,
              2,
              (v) => setState(() => _wave = _wave.copyWith(spins: v)),
            ),
          ],
          if (_kind == 'Wash') ...[
            _slider(
              'Turbulence',
              _wash.turbulence,
              0,
              0.3,
              (v) => setState(() => _wash = _wash.copyWith(turbulence: v)),
            ),
            _slider(
              'Softness',
              _wash.softness,
              0,
              30,
              (v) => setState(() => _wash = _wash.copyWith(softness: v)),
            ),
          ],
          if (_kind == 'Foam') ...[
            _slider(
              'Crests',
              _foam.crests.toDouble(),
              0,
              12,
              (v) => setState(() => _foam = _foam.copyWith(crests: v.round())),
              divisions: 12,
            ),
            _slider(
              'Billow',
              _foam.billow,
              0,
              0.3,
              (v) => setState(() => _foam = _foam.copyWith(billow: v)),
            ),
            _slider(
              'Travel',
              _foam.spins,
              -2,
              2,
              (v) => setState(() => _foam = _foam.copyWith(spins: v)),
            ),
          ],
          const SizedBox(height: 20),
          // The ripple starts exactly where you tap. The others ignore the tap.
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

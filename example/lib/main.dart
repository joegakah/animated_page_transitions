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
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF4361EE),
        useMaterial3: true,
        cardTheme: const CardThemeData(
          elevation: 0,
          margin: EdgeInsets.zero,
        ),
      ),
      home: const HomePage(),
    );
  }
}

// ------------------------------------------------------------
// Options
// ------------------------------------------------------------

/// One picker card per transition.
class _Kind {
  const _Kind(this.name, this.icon, this.blurb);

  final String name;
  final IconData icon;
  final String blurb;
}

const _kinds = <_Kind>[
  _Kind('Ripple', Icons.water_drop_outlined, 'Wavy rings spread out'),
  _Kind('Wipe', Icons.format_color_fill, 'Blocks sweep across'),
  _Kind('Wave', Icons.waves, 'Liquid rolls or splashes in'),
  _Kind('Foam', Icons.bubble_chart_outlined, 'Foam splashes down and rises'),
  _Kind('Dissolve', Icons.blur_on, 'Squares appear at random'),
  _Kind('Chequerboard', Icons.grid_view, 'Alternating squares wipe in'),
  _Kind('Blinds', Icons.view_week_outlined, 'Slats open up'),
  _Kind('Comb', Icons.table_rows_outlined, 'Strips interlock'),
  _Kind('Honeycomb', Icons.hexagon_outlined, 'Hexagons spin into place'),
  _Kind('Glitter', Icons.auto_awesome, 'Hexagons flip and glint'),
  _Kind('Vortex', Icons.cyclone, 'Tiles spiral in'),
  _Kind('Shred', Icons.content_cut, 'Shreds from top and bottom'),
];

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

// ------------------------------------------------------------
// Home page
// ------------------------------------------------------------

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

/// The one setting each slideshow effect has: its label, default and range.
const _effects =
    <String, ({String label, double value, double min, double max})>{
  'Dissolve': (label: 'Block size', value: 28, min: 8, max: 80),
  'Chequerboard': (label: 'Columns', value: 8, min: 2, max: 20),
  'Blinds': (label: 'Slats', value: 8, min: 2, max: 30),
  'Comb': (label: 'Teeth', value: 10, min: 2, max: 30),
  'Honeycomb': (label: 'Cell radius', value: 52, min: 24, max: 120),
  'Glitter': (label: 'Cell radius', value: 26, min: 14, max: 70),
  'Vortex': (label: 'Tile size', value: 34, min: 20, max: 90),
  'Shred': (label: 'Shreds', value: 28, min: 6, max: 80),
};

class _HomePageState extends State<HomePage> {
  // One of the names in [_kinds].
  String _kind = 'Ripple';
  RippleTransition _ripple = const RippleTransition();
  ColorWipeTransition _wipe = const ColorWipeTransition();
  LiquidWaveTransition _wave = const LiquidWaveTransition();
  FoamSplashTransition _foam = const FoamSplashTransition();
  final _amounts = {
    for (final entry in _effects.entries) entry.key: entry.value.value,
  };
  // Empty until the duration slider is used, so each effect has its default.
  final _durations = <String, Duration>{};
  String _palette = 'Ocean';
  String _curve = 'Smooth';
  String _direction = 'Left to right';

  // Builds the selected slideshow effect from its settings.
  AnimatedTransition _effect() {
    final amount = _amounts[_kind]!;
    final duration = _durations[_kind];
    final direction = _wipe.direction;
    return switch (_kind) {
      'Dissolve' =>
        DissolveTransition(blockSize: amount).copyWith(duration: duration),
      'Chequerboard' => CheckerboardTransition(
          columns: amount.round(),
          direction: direction,
        ).copyWith(duration: duration),
      'Blinds' => BlindsTransition(
          slats: amount.round(),
          direction: direction,
        ).copyWith(duration: duration),
      'Comb' => CombTransition(teeth: amount.round(), direction: direction)
          .copyWith(duration: duration),
      'Honeycomb' =>
        HoneycombTransition(cellRadius: amount).copyWith(duration: duration),
      'Glitter' => GlitterTransition(cellRadius: amount, direction: direction)
          .copyWith(duration: duration),
      'Vortex' => VortexTransition(tileSize: amount, direction: direction)
          .copyWith(duration: duration),
      _ => ShredTransition(strips: amount.round()).copyWith(duration: duration),
    };
  }

  bool get _isEffect => _effects.containsKey(_kind);

  AnimatedTransition get _current => _isEffect
      ? _effect()
      : switch (_kind) {
          'Wipe' => _wipe,
          'Wave' => _wave,
          'Foam' => _foam,
          _ => _ripple,
        };

  List<Color> get _colors => _isEffect
      ? _palettes[_palette]!
      : switch (_kind) {
          'Wipe' => _wipe.colors,
          'Wave' => _wave.colors,
          'Foam' => [_foam.color, _foam.borderColor],
          _ => _ripple.colors,
        };

  double get _stagger => switch (_kind) {
        'Wipe' => _wipe.stagger,
        'Wave' => _wave.stagger,
        _ => _ripple.stagger,
      };

  bool get _hasDirection => const {
        'Wipe',
        'Wave',
        'Chequerboard',
        'Blinds',
        'Comb',
        'Glitter',
        'Vortex',
      }.contains(_kind);

  // Duration, easing, block delay and colors are shared by every transition.
  void _setShared({
    Duration? duration,
    Curve? curve,
    double? stagger,
    List<Color>? colors,
  }) {
    setState(() {
      if (duration != null) {
        for (final name in _effects.keys) {
          _durations[name] = duration;
        }
      }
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
      // Foam has one face and one rim color, taken from the palette.
      _foam = _foam.copyWith(
        duration: duration,
        color: colors?[0],
        borderColor: colors?[1],
      );
    });
  }

  // Direction applies to the wipe and the wave.
  void _setDirection(WipeDirection direction) {
    setState(() {
      _wipe = _wipe.copyWith(direction: direction);
      _wave = _wave.copyWith(direction: direction);
    });
  }

  // ----------------------------------------------------------
  // Pieces
  // ----------------------------------------------------------

  Widget _sectionCard(String title, List<Widget> children) {
    return Card(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _slider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged, {
    int? divisions,
  }) {
    final text = value.toStringAsFixed(max <= 1 ? 2 : 0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label),
              Text(
                text,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
            ],
          ),
          Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _dropdownRow(
    String label,
    String value,
    Iterable<String> names,
    ValueChanged<String?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          DropdownButton<String>(
            value: value,
            underline: const SizedBox.shrink(),
            items: [
              for (final name in names)
                DropdownMenuItem(value: name, child: Text(name)),
            ],
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  // Preview gradients need at least two colors.
  List<Color> get _gradient {
    final c = _colors;
    if (c.isEmpty) return const [Color(0xFF9E9E9E), Color(0xFF616161)];
    if (c.length == 1) return [c.first, c.first];
    return c;
  }

  Widget _picker() {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final kind in _kinds)
          SizedBox(
            width: 150,
            child: Card(
              color: _kind == kind.name
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color:
                      _kind == kind.name ? scheme.primary : Colors.transparent,
                  width: 2,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => setState(() => _kind = kind.name),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(kind.icon, color: scheme.primary),
                      const SizedBox(height: 10),
                      Text(
                        kind.name,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        kind.blurb,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _preview() {
    final theme = Theme.of(context);
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: GestureDetector(
        // The ripple starts exactly where you tap. The others ignore the tap.
        onTapUp: (details) => context.pushAnimated<void>(
          const SecondPage(),
          transition: _current,
          tapPosition: details.globalPosition,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _gradient,
            ),
            boxShadow: [
              BoxShadow(
                color: _gradient.last.withValues(alpha: 0.35),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _kind,
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tap to open',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _styleControls() {
    return [
      if (!_isEffect)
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
      const SizedBox(height: 8),
      if (_hasDirection)
        _dropdownRow('Direction', _direction, _directions.keys, (name) {
          _direction = name!;
          _setDirection(_directions[name]!);
        }),
      // The foam has its own fall, splash and rise timing.
      if (_kind != 'Foam' && !_isEffect)
        _dropdownRow('Easing', _curve, _curves.keys, (name) {
          _curve = name!;
          _setShared(curve: _curves[name]);
        }),
    ];
  }

  List<Widget> _timingControls() {
    return [
      _slider(
        'Duration (ms)',
        _current.duration.inMilliseconds.toDouble(),
        300,
        3000,
        (v) => _setShared(duration: Duration(milliseconds: v.round())),
      ),
      if (_kind != 'Foam' && !_isEffect)
        _slider(
          'Block delay',
          _stagger,
          0,
          0.25,
          (v) => _setShared(stagger: v),
        ),
    ];
  }

  List<Widget> _shapeControls() {
    final effect = _effects[_kind];
    if (effect != null) {
      return [
        _slider(
          effect.label,
          _amounts[_kind]!,
          effect.min,
          effect.max,
          (v) => setState(() => _amounts[_kind] = v.roundToDouble()),
        ),
      ];
    }
    switch (_kind) {
      case 'Ripple':
        return [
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
        ];
      case 'Wipe':
        return [
          _slider(
            'Curvature',
            _wipe.curvature,
            -0.5,
            0.5,
            (v) => setState(() => _wipe = _wipe.copyWith(curvature: v)),
          ),
        ];
      case 'Wave':
        return [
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
          // Splash settings. With no spikes the front is a rolling wave.
          _slider(
            'Spikes (0 = waves)',
            _wave.spikes.toDouble(),
            0,
            12,
            (v) => setState(() => _wave = _wave.copyWith(spikes: v.round())),
            divisions: 12,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Droplets'),
            value: _wave.droplets,
            onChanged: (v) =>
                setState(() => _wave = _wave.copyWith(droplets: v)),
          ),
        ];
      case 'Foam':
        return [
          _slider(
            'Rim',
            _foam.rim,
            0,
            0.5,
            (v) => setState(() => _foam = _foam.copyWith(rim: v)),
          ),
          _slider(
            'Droplets',
            _foam.droplets.toDouble(),
            0,
            150,
            (v) => setState(() => _foam = _foam.copyWith(droplets: v.round())),
          ),
        ];
      default:
        return const [];
    }
  }

  // ----------------------------------------------------------
  // Layout
  // ----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final kind = _kinds.firstWhere((k) => k.name == _kind);

    final main = [
      _sectionCard('Transition', [_picker()]),
      const SizedBox(height: 16),
      _preview(),
      const SizedBox(height: 8),
      Center(
        child: Text(
          kind.blurb,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    ];

    final controls = [
      _sectionCard('Style', _styleControls()),
      const SizedBox(height: 16),
      _sectionCard('Timing', _timingControls()),
      const SizedBox(height: 16),
      _sectionCard('Shape', _shapeControls()),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Page transitions'),
        centerTitle: false,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          const padding = EdgeInsets.all(20);
          if (constraints.maxWidth >= 900) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 6,
                  child: ListView(padding: padding, children: main),
                ),
                Expanded(
                  flex: 5,
                  child: ListView(padding: padding, children: controls),
                ),
              ],
            );
          }
          return ListView(
            padding: padding,
            children: [...main, const SizedBox(height: 16), ...controls],
          );
        },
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'You made it',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back'),
            ),
          ],
        ),
      ),
    );
  }
}

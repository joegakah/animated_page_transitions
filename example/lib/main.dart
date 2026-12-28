import 'dart:math' as math;

import 'package:animated_page_transition/animated_page_transition.dart';
import 'package:flutter/material.dart';

import 'catalog.dart';
import 'stage.dart';

void main() => runApp(const TransitionDemoApp());

class TransitionDemoApp extends StatelessWidget {
  const TransitionDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C6CFF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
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

// Null keeps the transition's own easing.
const _curves = <String, Curve?>{
  'Default': null,
  'Fast start': Curves.easeOutQuart,
  'Slow start': Curves.easeInCubic,
  'Overshoot': Curves.easeOutBack,
  'Linear': Curves.linear,
};

const _directions = <WipeDirection, IconData>{
  WipeDirection.leftToRight: Icons.arrow_forward,
  WipeDirection.rightToLeft: Icons.arrow_back,
  WipeDirection.topToBottom: Icons.arrow_downward,
  WipeDirection.bottomToTop: Icons.arrow_upward,
};

const _backdrops = <String, Color?>{
  'Dark': null,
  'Light': Color(0xFFECECF4),
  'None': Colors.transparent,
};

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Entry _entry = entries.first;

  // Per transition, so that each keeps its own tuning.
  final _values = {
    for (final entry in entries)
      entry.name: {for (final p in entry.params) p.id: p.value},
  };
  final _durations = <String, Duration>{};

  // 'Original', a preset, or 'Custom'.
  String _palette = 'Original';
  final _hues = [190.0, 260.0, 320.0];

  String _curve = 'Default';
  String _backdrop = 'Dark';
  // Null until chosen, so each transition has its own.
  WipeDirection? _direction;
  int _random = 0;
  double? _stagger;
  bool _droplets = false;

  List<Color>? get _colors => switch (_palette) {
        'Original' => null,
        'Custom' => [
            for (final hue in _hues)
              HSVColor.fromAHSV(1, hue, 0.75, 0.95).toColor(),
          ],
        _ => _palettes[_palette],
      };

  AnimatedTransition get _transition => _entry.build(
        Style(
          values: _values[_entry.name]!,
          direction: _direction,
          random: _random,
          colors: _colors,
          duration: _durations[_entry.name],
          curve: _curves[_curve],
          stagger: _stagger,
          backdrop: _backdrops[_backdrop],
          droplets: _droplets,
        ),
      );

  void _select(Entry entry) => setState(() {
        _entry = entry;
        _random = math.Random().nextInt(slideshowTransitions.length);
      });

  void _reset() {
    setState(() {
      _values[_entry.name] = {for (final p in _entry.params) p.id: p.value};
      _durations.remove(_entry.name);
      _palette = 'Original';
      _curve = 'Default';
      _backdrop = 'Dark';
      _direction = null;
      _stagger = null;
      _droplets = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final transition = _transition;
    final stage = Stage(name: _entry.name, transition: transition);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Page transitions'),
        centerTitle: false,
        actions: [
          TextButton.icon(
            onPressed: _reset,
            icon: const Icon(Icons.restart_alt),
            label: const Text('Reset'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Wide: library, stage and settings side by side.
            if (constraints.maxWidth >= 1000) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: 220, child: _library()),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _heading(),
                          const SizedBox(height: 12),
                          Expanded(child: stage),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 340, child: _settings(transition)),
                ],
              );
            }
            // Narrow: stage on top, then a strip of names, then settings.
            return Column(
              children: [
                SizedBox(
                  height: constraints.maxHeight * 0.48,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                    child: stage,
                  ),
                ),
                _strip(),
                Expanded(child: _settings(transition)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _heading() {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_entry.name, style: text.headlineSmall),
        Text(_entry.blurb, style: text.bodyMedium),
      ],
    );
  }

  Widget _library() {
    final theme = Theme.of(context);
    return ListView(
      key: const ValueKey('library'),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 16),
      children: [
        for (final group in catalog.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 0, 4),
            child: Text(
              group.key,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          for (final entry in group.value)
            ListTile(
              dense: true,
              shape: const StadiumBorder(),
              leading: Icon(entry.icon),
              title: Text(entry.name),
              selected: entry == _entry,
              selectedTileColor: theme.colorScheme.secondaryContainer,
              onTap: () => _select(entry),
            ),
        ],
      ],
    );
  }

  Widget _strip() {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          for (final entry in entries)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                avatar: Icon(entry.icon, size: 18),
                showCheckmark: false,
                label: Text(entry.name),
                selected: entry == _entry,
                onSelected: (_) => _select(entry),
              ),
            ),
        ],
      ),
    );
  }

  Widget _card(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
    bool whole = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(value.toStringAsFixed(whole ? 0 : 2)),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          onChanged: (v) => onChanged(whole ? v.roundToDouble() : v),
        ),
      ],
    );
  }

  Widget _paletteChip(String name, List<Color>? colors) {
    return ChoiceChip(
      showCheckmark: false,
      selected: _palette == name,
      onSelected: (_) => setState(() => _palette = name),
      avatar: colors == null
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(colors: [...colors, colors.first]),
              ),
              child: const SizedBox.expand(),
            ),
      label: Text(name),
    );
  }

  List<Widget> _colorControls() {
    return [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _paletteChip('Original', null),
          for (final palette in _palettes.entries)
            _paletteChip(palette.key, palette.value),
          _paletteChip('Custom', _palette == 'Custom' ? _colors : null),
        ],
      ),
      if (_palette == 'Custom') ...[
        const SizedBox(height: 8),
        for (var i = 0; i < _hues.length; i++)
          Row(
            children: [
              CircleAvatar(radius: 10, backgroundColor: _colors![i]),
              Expanded(
                child: Slider(
                  value: _hues[i],
                  max: 360,
                  activeColor: _colors![i],
                  semanticFormatterCallback: (v) => 'Hue ${v.round()}',
                  onChanged: (v) => setState(() => _hues[i] = v),
                ),
              ),
            ],
          ),
      ],
      if (_entry.backdrop) ...[
        const SizedBox(height: 12),
        const Text('Backdrop'),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: [
            for (final name in _backdrops.keys)
              ButtonSegment(value: name, label: Text(name)),
          ],
          selected: {_backdrop},
          onSelectionChanged: (v) => setState(() => _backdrop = v.first),
        ),
      ],
    ];
  }

  Widget _settings(AnimatedTransition transition) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      children: [
        _card('Colors', _colorControls()),
        _card('Motion', [
          if (_entry.timed)
            _slider(
              'Duration (ms)',
              transition.duration.inMilliseconds.toDouble(),
              300,
              4000,
              (v) => setState(
                () =>
                    _durations[_entry.name] = Duration(milliseconds: v.round()),
              ),
              whole: true,
            ),
          if (_entry.stagger)
            _slider(
              'Color delay',
              _stagger ?? 0.12,
              0,
              0.25,
              (v) => setState(() => _stagger = v),
            ),
          if (_entry.easing)
            DropdownButtonFormField<String>(
              key: ValueKey(_curve),
              initialValue: _curve,
              decoration: const InputDecoration(labelText: 'Easing'),
              items: [
                for (final name in _curves.keys)
                  DropdownMenuItem(value: name, child: Text(name)),
              ],
              onChanged: (name) => setState(() => _curve = name!),
            ),
          if (_entry.direction) ...[
            const SizedBox(height: 12),
            const Text('Direction'),
            const SizedBox(height: 8),
            SegmentedButton<WipeDirection>(
              showSelectedIcon: false,
              segments: [
                for (final d in _directions.entries)
                  ButtonSegment(value: d.key, icon: Icon(d.value)),
              ],
              selected: {_direction ?? _entry.defaultDirection},
              onSelectionChanged: (v) => setState(() => _direction = v.first),
            ),
          ],
        ]),
        if (_entry.params.isNotEmpty)
          _card('Shape', [
            for (final p in _entry.params)
              _slider(
                p.label,
                _values[_entry.name]![p.id]!,
                p.min,
                p.max,
                (v) => setState(() => _values[_entry.name]![p.id] = v),
                whole: p.whole,
              ),
            if (_entry.droplets)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Droplets'),
                value: _droplets,
                onChanged: (v) => setState(() => _droplets = v),
              ),
          ]),
      ],
    );
  }
}

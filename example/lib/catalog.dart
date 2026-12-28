import 'package:animated_page_transition/animated_page_transition.dart';
import 'package:flutter/material.dart';

/// A numeric setting of one transition.
class Param {
  const Param(
    this.id,
    this.label,
    this.value,
    this.min,
    this.max, {
    this.whole = false,
  });

  final String id;
  final String label;
  final double value;
  final double min;
  final double max;

  /// Whether only whole numbers make sense.
  final bool whole;
}

/// The choices made in the demo. Null keeps each transition's own default.
class Style {
  const Style({
    required this.values,
    required this.direction,
    this.colors,
    this.duration,
    this.curve,
    this.stagger,
    this.backdrop,
    this.droplets = false,
  });

  final Map<String, double> values;
  final WipeDirection direction;
  final List<Color>? colors;
  final Duration? duration;
  final Curve? curve;
  final double? stagger;
  final Color? backdrop;
  final bool droplets;

  double operator [](String id) => values[id]!;
  int whole(String id) => values[id]!.round();
}

/// Everything the demo needs to know about one transition.
class Entry {
  const Entry(
    this.name,
    this.icon,
    this.blurb,
    this.build, {
    this.params = const [],
    this.direction = false,
    this.easing = false,
    this.stagger = false,
    this.backdrop = false,
    this.droplets = false,
  });

  final String name;
  final IconData icon;
  final String blurb;
  final AnimatedTransition Function(Style style) build;
  final List<Param> params;

  // Which of the shared settings apply.
  final bool direction;
  final bool easing;
  final bool stagger;
  final bool backdrop;
  final bool droplets;
}

/// The transitions, by group.
final catalog = <String, List<Entry>>{
  'Liquid': [
    Entry(
      'Ripple',
      Icons.water_drop_outlined,
      'Wavy rings spread from your tap',
      (s) => const RippleTransition().copyWith(
        colors: s.colors,
        duration: s.duration,
        curve: s.curve,
        stagger: s.stagger,
        waveHeight: s['height'],
        waveCount: s.whole('count'),
        waveSpins: s['spins'],
      ),
      params: const [
        Param('height', 'Wave height', 18, 0, 60, whole: true),
        Param('count', 'Wave count', 8, 2, 16, whole: true),
        Param('spins', 'Wave spins', 1, -3, 3),
      ],
      easing: true,
      stagger: true,
    ),
    Entry(
      'Wave',
      Icons.waves,
      'Liquid rolls or splashes in',
      (s) => const LiquidWaveTransition().copyWith(
        colors: s.colors,
        duration: s.duration,
        curve: s.curve,
        stagger: s.stagger,
        direction: s.direction,
        waves: s.whole('waves'),
        amplitude: s['amplitude'],
        spins: s['spins'],
        spikes: s.whole('spikes'),
        droplets: s.droplets,
      ),
      params: const [
        Param('waves', 'Crests', 2, 0, 8, whole: true),
        Param('amplitude', 'Amplitude', 0.08, 0, 0.3),
        Param('spins', 'Travel', 0.5, -2, 2),
        Param('spikes', 'Spikes (0 = waves)', 0, 0, 12, whole: true),
      ],
      direction: true,
      easing: true,
      stagger: true,
      droplets: true,
    ),
    Entry(
      'Foam',
      Icons.bubble_chart_outlined,
      'Foam splashes down, then rises',
      (s) => const FoamSplashTransition().copyWith(
        color: s.colors?[0],
        borderColor: s.colors?[1],
        duration: s.duration,
        rim: s['rim'],
        droplets: s.whole('droplets'),
      ),
      params: const [
        Param('rim', 'Rim', 0.2, 0, 0.5),
        Param('droplets', 'Droplets', 60, 0, 150, whole: true),
      ],
    ),
  ],
  'Patterns': [
    Entry(
      'Wipe',
      Icons.format_color_fill,
      'Color blocks sweep across',
      (s) => const ColorWipeTransition().copyWith(
        colors: s.colors,
        duration: s.duration,
        curve: s.curve,
        stagger: s.stagger,
        direction: s.direction,
        curvature: s['curvature'],
      ),
      params: const [Param('curvature', 'Curvature', 0, -0.5, 0.5)],
      direction: true,
      easing: true,
      stagger: true,
    ),
    Entry(
      'Dissolve',
      Icons.blur_on,
      'Squares appear at random',
      (s) => const DissolveTransition().copyWith(
        colors: s.colors,
        duration: s.duration,
        stagger: s.stagger,
        blockSize: s['size'],
      ),
      params: const [Param('size', 'Block size', 28, 8, 80, whole: true)],
      stagger: true,
    ),
    Entry(
      'Chequerboard',
      Icons.grid_view,
      'Alternating squares wipe in',
      (s) => const CheckerboardTransition().copyWith(
        colors: s.colors,
        duration: s.duration,
        stagger: s.stagger,
        direction: s.direction,
        columns: s.whole('columns'),
      ),
      params: const [Param('columns', 'Columns', 8, 2, 20, whole: true)],
      direction: true,
      stagger: true,
    ),
    Entry(
      'Blinds',
      Icons.view_week_outlined,
      'Slats open up',
      (s) => const BlindsTransition().copyWith(
        colors: s.colors,
        duration: s.duration,
        stagger: s.stagger,
        direction: s.direction,
        slats: s.whole('slats'),
      ),
      params: const [Param('slats', 'Slats', 8, 2, 30, whole: true)],
      direction: true,
      stagger: true,
    ),
    Entry(
      'Comb',
      Icons.table_rows_outlined,
      'Strips interlock from both sides',
      (s) => const CombTransition().copyWith(
        colors: s.colors,
        duration: s.duration,
        direction: s.direction,
        teeth: s.whole('teeth'),
      ),
      params: const [Param('teeth', 'Teeth', 10, 2, 30, whole: true)],
      direction: true,
    ),
  ],
  'Pieces': [
    Entry(
      'Honeycomb',
      Icons.hexagon_outlined,
      'Hexagons spin into place from your tap',
      (s) => const HoneycombTransition().copyWith(
        colors: s.colors,
        duration: s.duration,
        backdrop: s.backdrop,
        cellRadius: s['radius'],
      ),
      params: const [Param('radius', 'Cell radius', 52, 24, 120, whole: true)],
      backdrop: true,
    ),
    Entry(
      'Glitter',
      Icons.auto_awesome,
      'Hexagons flip and glint',
      (s) => const GlitterTransition().copyWith(
        colors: s.colors,
        duration: s.duration,
        direction: s.direction,
        cellRadius: s['radius'],
      ),
      params: const [Param('radius', 'Cell radius', 26, 14, 70, whole: true)],
      direction: true,
    ),
    Entry(
      'Vortex',
      Icons.cyclone,
      'Tiles spiral into place',
      (s) => const VortexTransition().copyWith(
        colors: s.colors,
        duration: s.duration,
        direction: s.direction,
        backdrop: s.backdrop,
        tileSize: s['size'],
      ),
      params: const [Param('size', 'Tile size', 34, 20, 90, whole: true)],
      direction: true,
      backdrop: true,
    ),
    Entry(
      'Shred',
      Icons.content_cut,
      'Shreds arrive from top and bottom',
      (s) => const ShredTransition().copyWith(
        colors: s.colors,
        duration: s.duration,
        backdrop: s.backdrop,
        strips: s.whole('strips'),
      ),
      params: const [Param('strips', 'Shreds', 28, 6, 80, whole: true)],
      backdrop: true,
    ),
  ],
};

final entries = [for (final group in catalog.values) ...group];

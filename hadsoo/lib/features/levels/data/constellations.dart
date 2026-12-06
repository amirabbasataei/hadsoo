import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../core/strings.dart';

/// The stars of a run of levels, one star per level, and the figure they draw.
/// Positions and the [figure] path live in a 0 to 1 square, so the drawing
/// scales to any size.
class Constellation {
  const Constellation({
    required this.id,
    required this.name,
    required this.story,
    required this.fromLevel,
    required this.toLevel,
    required this.stars,
    required this.links,
    required this.figure,
  });

  factory Constellation.fromJson(Map<String, dynamic> json, int number) {
    return Constellation(
      id: json['id'] as String,
      name: json['name'] as String? ?? Strings.unnamedConstellation(number),
      story: json['story'] as String?,
      fromLevel: json['fromLevel'] as int,
      toLevel: json['toLevel'] as int,
      stars: [
        for (final s in json['stars'] as List)
          Offset((s[0] as num).toDouble(), (s[1] as num).toDouble()),
      ],
      links: [
        for (final l in json['links'] as List) (l[0] as int, l[1] as int),
      ],
      figure: json['figure'] as String?,
    );
  }

  final String id;

  /// A generated name until the constellation has its own.
  final String name;

  /// One sentence shown when the constellation is complete.
  final String? story;
  final int fromLevel;
  final int toLevel;

  /// In the order the levels are played.
  final List<Offset> stars;

  /// Pairs of star indexes.
  final List<(int, int)> links;

  /// SVG path data of the picture the stars outline, once it is drawn.
  final String? figure;

  bool contains(int level) => level >= fromLevel && level <= toLevel;
}

class Sky {
  const Sky({
    required this.id,
    required this.name,
    required this.constellations,
  });

  final String id;
  final String name;
  final List<Constellation> constellations;
}

/// Which constellation, and which of its stars, a level is.
class LevelStar {
  const LevelStar(this.constellation, this.index);

  final Constellation constellation;
  final int index;
}

/// Everything in `assets/config/constellations.json`.
class Constellations {
  const Constellations(this.skies);

  factory Constellations.fromJson(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    var number = 0;
    return Constellations([
      for (final sky in json['skies'] as List)
        Sky(
          id: sky['id'] as String,
          name: sky['name'] as String,
          constellations: [
            for (final c in sky['constellations'] as List)
              Constellation.fromJson(c as Map<String, dynamic>, ++number),
          ],
        ),
    ]);
  }

  static Future<Constellations> load(AssetBundle bundle) async =>
      Constellations.fromJson(
        await bundle.loadString('assets/config/constellations.json'),
      );

  final List<Sky> skies;

  List<Constellation> get all => [
    for (final sky in skies) ...sky.constellations,
  ];

  Sky skyOf(Constellation constellation) =>
      skies.firstWhere((s) => s.constellations.contains(constellation));

  LevelStar starOf(int level) {
    final constellation = all.firstWhere((c) => c.contains(level));
    return LevelStar(constellation, level - constellation.fromLevel);
  }
}

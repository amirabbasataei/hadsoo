import 'package:equatable/equatable.dart';

import '../data/constellations.dart';

/// One constellation of the album: shown once every one of its levels is solved.
class AlbumEntry extends Equatable {
  const AlbumEntry({
    required this.constellation,
    required this.earned,
    required this.golden,
  });

  final Constellation constellation;

  /// Stars earned on its levels, in level order; one per level once finished.
  final List<int> earned;
  final bool golden;

  bool get finished => earned.length == constellation.stars.length;
  int get totalStars => earned.fold(0, (sum, stars) => sum + stars);
  int get possibleStars => constellation.stars.length * 3;

  @override
  List<Object?> get props => [constellation.id, earned, golden];
}

class AlbumSky extends Equatable {
  const AlbumSky({required this.sky, required this.entries});

  final Sky sky;
  final List<AlbumEntry> entries;

  int get finished => entries.where((e) => e.finished).length;

  @override
  List<Object?> get props => [sky.id, entries];
}

class AlbumState extends Equatable {
  const AlbumState({this.skies = const []});

  final List<AlbumSky> skies;

  bool get loaded => skies.isNotEmpty;
  int get finished => skies.fold(0, (sum, s) => sum + s.finished);
  int get total => skies.fold(0, (sum, s) => sum + s.entries.length);

  @override
  List<Object?> get props => [skies];
}

import 'package:equatable/equatable.dart';

import '../data/constellations.dart';

/// What the sky map shows: the constellation being worked on, the one finished
/// before it and the one waiting after it.
class SkyMapState extends Equatable {
  const SkyMapState({
    this.coins = 0,
    this.level = 1,
    this.finished = false,
    this.sky,
    this.current,
    this.earned = const [],
    this.previous,
    this.previousEarned = const [],
    this.next,
    this.completed = false,
    this.golden = false,
    this.reward = 0,
  });

  /// True once the first load is done; until then only the sky is shown.
  bool get loaded => current != null;

  final int coins;

  /// The level to play next; the last level once everything is finished.
  final int level;

  /// Every level is solved.
  final bool finished;
  final Sky? sky;
  final Constellation? current;

  /// Stars earned on the levels of [current] solved so far, in level order.
  final List<int> earned;
  final Constellation? previous;
  final List<int> previousEarned;
  final Constellation? next;

  /// [current] has just been finished and is shown being traced, with its name,
  /// story, score and [reward] (the coins it paid, more if it is [golden]).
  final bool completed;
  final bool golden;
  final int reward;

  /// Which constellation of [sky] this is, counting from 1, and how many it has.
  int get numberInSky => sky!.constellations.indexOf(current!) + 1;
  int get skySize => sky!.constellations.length;

  int get totalStars => earned.fold(0, (sum, stars) => sum + stars);

  /// The most stars the constellation can give: three per level.
  int get possibleStars => current!.stars.length * 3;

  @override
  List<Object?> get props => [
    coins,
    level,
    finished,
    sky?.id,
    current?.id,
    earned,
    previous?.id,
    previousEarned,
    next?.id,
    completed,
    golden,
    reward,
  ];
}

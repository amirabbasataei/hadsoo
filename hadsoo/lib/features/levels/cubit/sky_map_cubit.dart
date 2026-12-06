import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/database/app_database.dart';
import '../../../data/words/level_config.dart';
import '../../../data/words/word_lists.dart';
import '../data/constellations.dart';
import 'sky_map_state.dart';

class SkyMapCubit extends Cubit<SkyMapState> {
  SkyMapCubit(this._config, this._constellations, this._words, this._db)
    : super(const SkyMapState());

  final LevelConfig _config;
  final Constellations _constellations;
  final WordLists _words;
  final AppDatabase _db;

  /// Reads the progress. Called again whenever the player comes back from a
  /// level.
  Future<void> load() async {
    final finishedLevels = await _db.highestFinishedLevel();
    final finished = finishedLevels >= _config.lastLevel;
    final level = finished ? _config.lastLevel : finishedLevels + 1;
    final coins = await _db.coinBalance(startingCoins: _config.startingCoins);

    final all = _constellations.all;
    final current = _constellations.starOf(level).constellation;
    final index = all.indexOf(current);
    final previous = index > 0 ? all[index - 1] : null;
    final earned = await _starsOf(current);
    final previousEarned = previous == null ? <int>[] : await _starsOf(previous);
    if (isClosed) return;
    emit(
      SkyMapState(
        coins: coins,
        level: level,
        finished: finished,
        sky: _constellations.skyOf(current),
        current: current,
        earned: earned,
        previous: previous,
        previousEarned: previousEarned,
        next: index < all.length - 1 ? all[index + 1] : null,
      ),
    );
  }

  /// The word of a level that is already solved.
  String wordOf(int level) => _words.answerFor(_config, level);

  Future<List<int>> _starsOf(Constellation c) =>
      _db.starsEarned(fromLevel: c.fromLevel, toLevel: c.toLevel);
}

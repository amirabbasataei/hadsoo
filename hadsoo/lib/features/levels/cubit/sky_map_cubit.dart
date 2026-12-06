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
  /// level. [finished] names the constellation that level has just completed,
  /// which is then shown being revealed until the player moves on.
  Future<void> load({String? finished}) async {
    final finishedLevels = await _db.highestFinishedLevel();
    final allDone = finishedLevels >= _config.lastLevel;
    final level = allDone ? _config.lastLevel : finishedLevels + 1;
    final coins = await _db.coinBalance(startingCoins: _config.startingCoins);

    final all = _constellations.all;
    var current = _constellations.starOf(level).constellation;
    var earned = await _starsOf(current);
    final done = all.where((c) => c.id == finished).firstOrNull;
    final doneEarned = done == null ? null : await _starsOf(done);
    // Only a constellation that really is complete can be revealed.
    final revealing = done != null && doneEarned!.length == done.stars.length;
    if (revealing) {
      current = done;
      earned = doneEarned;
    }
    final index = all.indexOf(current);
    final previous = index > 0 && !revealing ? all[index - 1] : null;
    final previousEarned = previous == null ? <int>[] : await _starsOf(previous);
    if (isClosed) return;
    emit(
      SkyMapState(
        coins: coins,
        level: level,
        finished: allDone,
        sky: _constellations.skyOf(current),
        current: current,
        earned: earned,
        previous: previous,
        previousEarned: previousEarned,
        next: index < all.length - 1 ? all[index + 1] : null,
        completed: revealing,
        golden: _config.isGolden(earned) && earned.length == current.stars.length,
        reward: _config.completionReward(earned),
      ),
    );
  }

  /// The word of a level that is already solved.
  String wordOf(int level) => _words.answerFor(_config, level);

  Future<List<int>> _starsOf(Constellation c) =>
      _db.starsEarned(fromLevel: c.fromLevel, toLevel: c.toLevel);
}

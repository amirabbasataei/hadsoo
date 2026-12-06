import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/database/app_database.dart';
import '../../../data/words/level_config.dart';
import '../data/constellations.dart';
import 'album_state.dart';

class AlbumCubit extends Cubit<AlbumState> {
  AlbumCubit(this._config, this._constellations, this._db)
    : super(const AlbumState());

  final LevelConfig _config;
  final Constellations _constellations;
  final AppDatabase _db;

  Future<void> load() async {
    final stars = await _db.allStars();
    if (isClosed) return;
    emit(
      AlbumState(
        skies: [
          for (final sky in _constellations.skies)
            AlbumSky(
              sky: sky,
              entries: [
                for (final c in sky.constellations) _entry(c, stars),
              ],
            ),
        ],
      ),
    );
  }

  AlbumEntry _entry(Constellation c, Map<int, int> stars) {
    final earned = [
      for (var level = c.fromLevel; level <= c.toLevel; level++)
        if (stars[level] != null) stars[level]!,
    ];
    final finished = earned.length == c.stars.length;
    return AlbumEntry(
      constellation: c,
      earned: earned,
      golden: finished && _config.isGolden(earned),
    );
  }
}

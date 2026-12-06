import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';

import '../../data/database/app_database.dart';
import '../../data/words/level_config.dart';
import '../../data/words/word_lists.dart';
import '../../features/game/cubit/game_cubit.dart';
import '../../features/levels/cubit/album_cubit.dart';
import '../../features/levels/cubit/sky_map_cubit.dart';
import '../../features/levels/data/constellations.dart';
import '../audio/audio_service.dart';

final getIt = GetIt.instance;

/// Loads the static game data and registers everything the app needs.
Future<void> setupDi() async {
  final config = LevelConfig.fromJson(
    await rootBundle.loadString('assets/config/levels.json'),
  );
  final words = await WordLists.load(rootBundle, config);
  getIt
    ..registerSingleton<LevelConfig>(config)
    ..registerSingleton<WordLists>(words)
    ..registerSingleton<Constellations>(await Constellations.load(rootBundle))
    ..registerLazySingleton<AppDatabase>(AppDatabase.new)
    ..registerLazySingleton<AudioService>(AudioService.new)
    ..registerFactory<GameCubit>(
      () => GameCubit(getIt(), getIt(), getIt(), getIt(), getIt()),
    )
    ..registerFactory<SkyMapCubit>(
      () => SkyMapCubit(getIt(), getIt(), getIt(), getIt()),
    )
    ..registerFactory<AlbumCubit>(() => AlbumCubit(getIt(), getIt(), getIt()));
}

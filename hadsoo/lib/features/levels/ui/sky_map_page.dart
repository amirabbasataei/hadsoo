import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/service_locator.dart';
import '../../../core/router/app_router.dart';
import '../cubit/sky_map_cubit.dart';
import '../cubit/sky_map_state.dart';
import 'sky_map_screen.dart';

/// The first screen after the splash: the sky map. It opens the level the
/// player is on, and reads the progress again when the player comes back. A
/// level that finished a constellation sends back its id, and the map reveals
/// it.
class SkyMapPage extends StatelessWidget {
  const SkyMapPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<SkyMapCubit>()..load(),
    child: const _SkyMapView(),
  );
}

class _SkyMapView extends StatelessWidget {
  const _SkyMapView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SkyMapCubit>();
    return BlocBuilder<SkyMapCubit, SkyMapState>(
      builder: (context, state) => SkyMapScreen(
        state: state,
        wordOf: cubit.wordOf,
        onPlay: () async {
          final finished = await context.push<String>(
            AppRoutes.gameFor(state.level),
          );
          cubit.load(finished: finished);
        },
        onContinue: cubit.load,
        onAlbum: () => context.push(AppRoutes.album),
      ),
    );
  }
}

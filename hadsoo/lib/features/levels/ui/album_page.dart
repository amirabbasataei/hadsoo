import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/service_locator.dart';
import '../../../core/router/app_router.dart';
import '../cubit/album_cubit.dart';
import '../cubit/album_state.dart';
import 'album_screen.dart';

class AlbumPage extends StatelessWidget {
  const AlbumPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<AlbumCubit>()..load(),
    child: BlocBuilder<AlbumCubit, AlbumState>(
      builder: (context, state) => AlbumScreen(
        state: state,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoutes.map),
      ),
    ),
  );
}

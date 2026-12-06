import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/audio/audio_service.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/sky_image.dart';
import '../cubit/game_cubit.dart';
import '../cubit/game_state.dart';
import 'game_screen.dart';
import 'win_timeline.dart';

class GamePage extends StatelessWidget {
  const GamePage({super.key, required this.level});

  final int level;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<GameCubit>()..start(level),
    child: _GameView(audio: getIt<AudioService>()),
  );
}

/// Back, and the Android back button, return to the sky map. [finished] names
/// a constellation this level has just completed, for the map to show.
void _back(BuildContext context, [String? finished]) =>
    context.canPop() ? context.pop(finished) : context.go(AppRoutes.map);

class _GameView extends StatefulWidget {
  const _GameView({required this.audio});

  final AudioService audio;

  @override
  State<_GameView> createState() => _GameViewState();
}

class _GameViewState extends State<_GameView>
    with SingleTickerProviderStateMixin {
  /// Plays the level-complete sequence; its value is the time in seconds.
  late final AnimationController _sequence = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (WinTimeline.duration * 1000).round()),
    upperBound: WinTimeline.duration,
  );

  List<(double, Sfx)> _cues = const [];
  double _heard = 0;

  @override
  void initState() {
    super.initState();
    _sequence.addListener(_playCues);
  }

  /// Plays the sounds whose time the sequence has just passed.
  void _playCues() {
    final t = _sequence.value;
    for (final (at, sfx) in _cues) {
      if (at > _heard && at <= t) widget.audio.play(sfx);
    }
    _heard = t;
  }

  @override
  void dispose() {
    _sequence.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<GameCubit>();
    return BlocConsumer<GameCubit, GameState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: (context, state) {
        if (state.status == GameStatus.won) {
          _cues = WinTimeline.cues(state.reward!.stars);
          _heard = 0;
          _sequence.forward(from: 0);
        } else {
          _cues = const [];
          _sequence.value = 0;
        }
      },
      builder: (context, state) {
        if (state.status == GameStatus.loading) return const SkyImage(SkyImage.desert);
        return GameScreen(
          state: state,
          sequence: _sequence,
          onLetter: cubit.typeLetter,
          onDelete: cubit.deleteLetter,
          onSubmit: cubit.submit,
          onBack: () => _back(context),
          onHint: cubit.useHint,
          onShowCategory: cubit.showCategory,
          onNext: () => state.completesConstellation
              ? _back(context, state.constellation!.id)
              : cubit.nextLevel(),
          onExtraGuess: cubit.buyExtraGuess,
          onRestart: cubit.restart,
        );
      },
    );
  }
}

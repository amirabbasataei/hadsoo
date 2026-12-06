import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/night_colors.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/coin_badge.dart';
import '../../../core/widgets/round_icon.dart';
import '../../../core/widgets/sky_image.dart';
import '../cubit/sky_map_state.dart';
import 'sky_map_canvas.dart';
import 'sky_map_sheet.dart';
import 'solved_star_popup.dart';

/// The sky map for a given [state]: where the player is among the
/// constellations, and a way into the next level. [wordOf] gives the word of a
/// solved level. A constellation just finished is traced, and then its name,
/// story, score and reward appear; [onContinue] leaves that.
class SkyMapScreen extends StatefulWidget {
  const SkyMapScreen({
    super.key,
    required this.state,
    required this.wordOf,
    required this.onPlay,
    required this.onContinue,
    required this.onAlbum,
    this.tracing,
  });

  final SkyMapState state;
  final String Function(int level) wordOf;
  final VoidCallback onPlay;
  final VoidCallback onContinue;
  final VoidCallback onAlbum;

  /// Drives the reveal of a finished constellation, from 0 to 1. Without it the
  /// screen plays the reveal itself.
  final Animation<double>? tracing;

  @override
  State<SkyMapScreen> createState() => _SkyMapScreenState();
}

class _SkyMapScreenState extends State<SkyMapScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );

  /// The solved level whose popup is open.
  int? _solved;

  Animation<double> get _tracing => widget.tracing ?? _clock;

  @override
  void initState() {
    super.initState();
    if (widget.state.completed) _clock.forward();
  }

  @override
  void didUpdateWidget(SkyMapScreen old) {
    super.didUpdateWidget(old);
    if (widget.state.completed && !old.state.completed) _clock.forward(from: 0);
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final top = math.max(MediaQuery.paddingOf(context).top + 8, 34.0);
    final solved = _solved;
    return DefaultTextStyle(
      style: AppText.night(14),
      child: Stack(
        children: [
          const Positioned.fill(child: SkyImage(SkyImage.mountains)),
          if (state.loaded) ...[
            AnimatedBuilder(
              animation: _tracing,
              builder: (context, _) {
                final t = state.completed ? _tracing.value : 1.0;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: top + 70),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _Header(state),
                    ),
                    Expanded(
                      child: SkyMapCanvas(
                        state: state,
                        tracing: t,
                        onPlay: widget.onPlay,
                        onSolved: (level) => setState(() => _solved = level),
                      ),
                    ),
                    // The name, story and reward appear once the figure has.
                    Opacity(
                      opacity: state.completed
                          ? ((t - .85) / .15).clamp(0, 1)
                          : 1,
                      child: IgnorePointer(
                        ignoring: t < 1,
                        child: SkyMapSheet(
                          state: state,
                          onPlay: widget.onPlay,
                          onContinue: widget.onContinue,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            Positioned(
              top: top,
              left: 20,
              right: 20,
              child: Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: Text(
                      Strings.skyMap,
                      style: AppText.night(20, weight: FontWeight.w600),
                    ),
                  ),
                  RoundIconButton(
                    icon: AppIcons.album,
                    label: Strings.album,
                    onPressed: widget.onAlbum,
                  ),
                  AnimatedBuilder(
                    animation: _tracing,
                    // The reward is in the counter once it is announced.
                    builder: (context, _) => CoinBadge(
                      state.completed && _tracing.value < 1
                          ? state.coins - state.reward
                          : state.coins,
                    ),
                  ),
                ],
              ),
            ),
            if (solved != null)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _solved = null),
                  child: ColoredBox(
                    color: NightColors.glass,
                    child: Center(
                      child: SolvedStarPopup(
                        level: solved,
                        word: widget.wordOf(solved),
                        stars: state.earned[solved - state.current!.fromLevel],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Which sky and constellation this is, and how far through it the player is.
class _Header extends StatelessWidget {
  const _Header(this.state);

  final SkyMapState state;

  @override
  Widget build(BuildContext context) {
    final levels = state.current!.stars.length;
    final solved = state.earned.length;
    final muted = AppText.night(12, color: NightColors.muted);
    final under = !state.finished && !state.completed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Row(
          children: [
            Text(
              Strings.constellationInSky(
                state.sky!.name,
                state.numberInSky,
                state.skySize,
              ),
              style: muted,
            ),
            const Spacer(),
            if (under) Text(Strings.ofTotal(solved, levels), style: muted),
          ],
        ),
        if (under)
          Row(
            spacing: 3,
            children: [
              for (var i = 0; i < levels; i++)
                Expanded(
                  child: Container(
                    height: 2,
                    color: i < solved ? NightColors.brass : NightColors.hairline,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

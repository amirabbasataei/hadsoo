import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/night_colors.dart';
import '../../../core/widgets/coin_badge.dart';
import '../../../core/widgets/sky_image.dart';
import '../cubit/sky_map_state.dart';
import 'sky_map_canvas.dart';
import 'sky_map_sheet.dart';
import 'solved_star_popup.dart';

/// The sky map for a given [state]: where the player is among the
/// constellations, and a way into the next level. [wordOf] gives the word of a
/// solved level.
class SkyMapScreen extends StatefulWidget {
  const SkyMapScreen({
    super.key,
    required this.state,
    required this.wordOf,
    required this.onPlay,
  });

  final SkyMapState state;
  final String Function(int level) wordOf;
  final VoidCallback onPlay;

  @override
  State<SkyMapScreen> createState() => _SkyMapScreenState();
}

class _SkyMapScreenState extends State<SkyMapScreen> {
  /// The solved level whose popup is open.
  int? _solved;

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
            Column(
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
                    onPlay: widget.onPlay,
                    onSolved: (level) => setState(() => _solved = level),
                  ),
                ),
                SkyMapSheet(state: state, onPlay: widget.onPlay),
              ],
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
                  CoinBadge(state.coins),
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
            if (!state.finished)
              Text(Strings.ofTotal(solved, levels), style: muted),
          ],
        ),
        if (!state.finished)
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

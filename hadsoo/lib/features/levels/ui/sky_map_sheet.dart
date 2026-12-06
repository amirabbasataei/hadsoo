import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/night_colors.dart';
import '../../../core/widgets/paper_button.dart';
import '../../../core/widgets/tappable.dart';
import '../cubit/sky_map_state.dart';

/// The dark foot of the sky map; it fades in so the landscape stays visible.
/// It names the constellation (hidden until it is finished), shows the score
/// and offers the next level.
class SkyMapSheet extends StatelessWidget {
  const SkyMapSheet({super.key, required this.state, required this.onPlay});

  final SkyMapState state;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(
      24,
      34,
      24,
      math.max(28, MediaQuery.paddingOf(context).bottom),
    ),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x00080D18), Color(0xE6080D18), NightColors.paperInk],
        stops: [0, .22, .6],
      ),
    ),
    child: state.finished ? _Finished(state) : _Playing(state, onPlay),
  );
}

class _Playing extends StatelessWidget {
  const _Playing(this.state, this.onPlay);

  final SkyMapState state;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              Strings.unknownConstellation,
              style: AppText.night(19, weight: FontWeight.w600),
            ),
          ),
          Text(
            Strings.ofTotal(state.totalStars, state.possibleStars),
            style: AppText.night(
              17,
              color: NightColors.brass,
              weight: FontWeight.w600,
            ),
          ),
        ],
      ),
      Tappable(
        label: Strings.continueLevel(state.level),
        onTap: onPlay,
        child: PaperButton(Strings.continueLevel(state.level)),
      ),
    ],
  );
}

class _Finished extends StatelessWidget {
  const _Finished(this.state);

  final SkyMapState state;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      Text(
        state.current!.name,
        textAlign: TextAlign.center,
        style: AppText.night(26, weight: FontWeight.w600),
      ),
      Text(
        Strings.skyFinished,
        textAlign: TextAlign.center,
        style: AppText.night(13, color: NightColors.muted, height: 1.8),
      ),
    ],
  );
}

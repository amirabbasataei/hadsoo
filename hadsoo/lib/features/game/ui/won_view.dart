import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/night_colors.dart';
import '../../../core/utils/persian_digits.dart';
import '../../../core/widgets/coin_badge.dart';
import '../../../core/widgets/dusk_sheet.dart';
import '../../../core/widgets/paper_button.dart';
import '../../../core/widgets/sequence.dart';
import '../../../core/widgets/tappable.dart';
import '../cubit/game_state.dart';
import 'flying_coins.dart';
import 'game_top_bar.dart';
import 'win_timeline.dart';
import 'won_sky.dart';

const _rewardHeight = 30.0;
const _buttonHeight = 50.0;
const _sheetGap = 14.0;

/// What a won level shows once the board has given way: the solved word, the
/// stars earned, the constellation with the level's new star, the reward and
/// the way on. [top] is where the top bar starts.
class WonView extends StatelessWidget {
  const WonView({
    super.key,
    required this.state,
    required this.sequence,
    required this.top,
    required this.onNext,
  });

  final GameState state;
  final Animation<double> sequence;
  final double top;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final reward = state.reward!;
    final onward = state.completesConstellation
        ? Strings.seeConstellation
        : Strings.nextLevel;
    final screen = MediaQuery.sizeOf(context);
    final bottom = math.max(28.0, MediaQuery.paddingOf(context).bottom);
    return SequenceBuilder(
      sequence: sequence,
      builder: (context, t) => Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: top + 50),
              SizedBox(
                height: 36,
                child: Center(
                  child: _rise(
                    t,
                    0,
                    Text(
                      Strings.solvedIn(reward.stars, state.guesses.length),
                      style: AppText.night(22, weight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _rise(t, 1, SolvedWord(state.answer)),
                ),
              ),
              const SizedBox(height: 18),
              EarnedStars(stars: reward.stars, t: t),
              Expanded(
                child: WonSky(
                  constellation: state.constellation!,
                  earned: state.earned,
                  t: t,
                ),
              ),
              Fx(
                opacity: WinTimeline.sheetOpacity(t),
                dy: WinTimeline.sheetDy(t),
                child: DuskSheet(
                  padding: EdgeInsets.fromLTRB(24, 16, 24, bottom),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: _sheetGap,
                    children: [
                      _RewardRow(reward.coins),
                      IgnorePointer(
                        ignoring: t < WinTimeline.sheetDone,
                        child: Tappable(
                          label: onward,
                          onTap: onNext,
                          child: PaperButton(onward),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            top: top + 44,
            left: GameTopBar.endPadding,
            child: IgnorePointer(
              child: Fx(
                opacity: WinTimeline.floatOpacity(t),
                dy: WinTimeline.floatDy(t),
                scale: WinTimeline.floatScale(t),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '+${reward.coins.fa}',
                    style: AppText.night(
                      22,
                      color: NightColors.brass,
                      weight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: FlyingCoins(
              sequence: sequence,
              flights: WinTimeline.flights(reward.stars),
              start: Offset(
                screen.width / 2,
                screen.height - bottom - _buttonHeight - _sheetGap - _rewardHeight / 2,
              ),
              target: Offset(
                GameTopBar.endPadding + CoinBadge.coinCentre,
                top + CoinBadge.height / 2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rise(double t, int step, Widget child) => Fx(
    opacity: WinTimeline.riseOpacity(t, step),
    dy: WinTimeline.riseDy(t, step),
    child: child,
  );
}

class _RewardRow extends StatelessWidget {
  const _RewardRow(this.coins);

  final int coins;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _rewardHeight,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 10,
      children: [
        Text(
          Strings.reward,
          style: AppText.night(13, color: NightColors.muted),
        ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            '+${coins.fa}',
            style: AppText.night(
              22,
              color: NightColors.brass,
              weight: FontWeight.w800,
            ),
          ),
        ),
        const BrassCoin(),
      ],
    ),
  );
}

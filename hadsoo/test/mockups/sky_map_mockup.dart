// A visual draft of the constellation map, for review only. Nothing here is part
// of the app.
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:hadsoo/core/utils/persian_digits.dart';
import 'package:hadsoo/core/widgets/app_icons.dart';

import 'constellation_painter.dart';
import 'mockup_ui.dart';

enum SkyMapMoment { playing, completed, golden }

class SkyMapMockup extends StatelessWidget {
  const SkyMapMockup(this.moment, {super.key, required this.sky});

  final SkyMapMoment moment;
  final ui.Image sky;

  /// Stars earned on each solved level of the cypress.
  List<int> get _earned => switch (moment) {
    SkyMapMoment.playing => const [3, 2, 3, 1, 3, 2],
    SkyMapMoment.completed => const [3, 2, 3, 1, 3, 2, 2, 3, 2, 2],
    SkyMapMoment.golden => const [3, 2, 3, 1, 3, 2, 3, 3, 2, 3],
  };

  bool get _done => moment != SkyMapMoment.playing;

  @override
  Widget build(BuildContext context) {
    final earned = _earned;
    final total = earned.fold(0, (a, b) => a + b);
    return DefaultTextStyle(
      style: mockupStyle(14),
      child: Stack(
        children: [
          Positioned.fill(
            child: RawImage(
              image: sky,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.high,
            ),
          ),
          Positioned.fill(
            child: CustomPaint(painter: ConstellationPainter(moment, earned)),
          ),
          if (!_done) ...[
            Positioned(
              // Left of the current star's leader line.
              left: cypress[6].dx + 44,
              top: cypress[6].dy - 9,
              child: Text(
                'مرحله ${17.fa}',
                style: mockupStyle(
                  12,
                  color: atlasGold,
                  weight: FontWeight.w600,
                ),
              ),
            ),
            _label(const Offset(70, 678), 'انار', inkText),
            _label(const Offset(133, 280), 'ناشناخته', mutedText),
          ],
          const Positioned(top: 34, left: 20, right: 20, child: _TopBar()),
          Positioned(
            top: 104,
            left: 20,
            right: 20,
            child: _Header(solved: earned.length, done: _done),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _Sheet(
              child: _done
                  ? _Completed(
                      golden: moment == SkyMapMoment.golden,
                      total: total,
                    )
                  : _Play(total: total),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(Offset center, String text, Color color) => Positioned(
    left: center.dx - 50,
    top: center.dy - 8,
    width: 100,
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: mockupStyle(11, color: color.withValues(alpha: .85)),
    ),
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) => Row(
    spacing: 10,
    children: [
      Expanded(
        child: Text(
          'نقشه آسمان',
          style: mockupStyle(20, weight: FontWeight.w600),
        ),
      ),
      const RoundIcon(AppIcons.stats),
      const RoundIcon(AppIcons.settings),
      const CoinBadge(350),
    ],
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.solved, required this.done});

  final int solved;
  final bool done;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      Row(
        children: [
          Text(
            'آسمان سرِ شب  ·  صورت فلکی ${1.fa} از ${4.fa}',
            style: mockupStyle(12, color: mutedText),
          ),
          const Spacer(),
          if (!done)
            Text(
              '${solved.fa} از ${10.fa}',
              style: mockupStyle(12, color: mutedText),
            ),
        ],
      ),
      if (!done)
        Row(
          spacing: 3,
          children: [
            for (var i = 0; i < 10; i++)
              Expanded(
                child: Container(
                  height: 2,
                  color: i < solved ? atlasGold : hairline,
                ),
              ),
          ],
        ),
    ],
  );
}

/// The dark foot of the screen; it fades in so the landscape stays visible.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(24, 34, 24, 28),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x00080D18), Color(0xE6080D18), nightInk],
        stops: [0, .22, .6],
      ),
    ),
    child: child,
  );
}

class _Play extends StatelessWidget {
  const _Play({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Text(
                  'صورت فلکی ناشناخته',
                  style: mockupStyle(19, weight: FontWeight.w600),
                ),
                Text(
                  'برای نشان طلایی ${24.fa} امتیاز لازم است',
                  style: mockupStyle(12, color: mutedText),
                ),
              ],
            ),
          ),
          Text(
            '${total.fa} از ${30.fa}',
            style: mockupStyle(17, color: atlasGold, weight: FontWeight.w600),
          ),
        ],
      ),
      const PaperButton('ادامه مرحله ۱۷'),
    ],
  );
}

class _Completed extends StatelessWidget {
  const _Completed({required this.golden, required this.total});

  final bool golden;
  final int total;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Text(
        golden ? 'سرو  ·  نشان طلایی' : 'سرو',
        textAlign: TextAlign.center,
        style: mockupStyle(
          26,
          color: golden ? atlasGold : inkText,
          weight: FontWeight.w600,
        ),
      ),
      Text(
        'در شعر فارسی، سرو نشانِ آزادگی است؛ درختی که در هیچ فصلی رنگ نمی‌بازد.',
        textAlign: TextAlign.center,
        style: mockupStyle(13, color: mutedText, height: 1.8),
      ),
      Container(height: 1, color: hairline),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          Text('امتیاز ${total.fa} از ${30.fa}', style: mockupStyle(13)),
          const SizedBox(width: 24),
          Text('پاداش ${(golden ? 100 : 50).fa}', style: mockupStyle(13)),
          const BrassCoin(),
        ],
      ),
      const PaperButton('ادامه سفر'),
    ],
  );
}

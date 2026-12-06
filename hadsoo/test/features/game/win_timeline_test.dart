import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/core/audio/audio_service.dart';
import 'package:hadsoo/features/game/ui/win_timeline.dart';

void main() {
  test('win cues: fanfare, a bell per star, a chime per coin, in order', () {
    final cues = WinTimeline.cues(2);
    final sounds = [for (final (_, sfx) in cues) sfx];
    expect(sounds.first, Sfx.win);
    expect(sounds.where((s) => s == Sfx.star1), hasLength(1));
    expect(sounds.where((s) => s == Sfx.star2), hasLength(1));
    expect(sounds.contains(Sfx.star3), isFalse);
    expect(sounds.where((s) => s == Sfx.coin), hasLength(4));
    expect(cues.every((c) => c.$1 > 0 && c.$1 < WinTimeline.duration), isTrue);
  });

  test('the board gives way to the sky, then the star lights, then coins fly', () {
    // A word of seven letters: its last tile has finished hopping before the
    // board starts to fade.
    expect(WinTimeline.hop(2.1, 6), 0);
    expect(WinTimeline.playOpacity(2.1), 1);
    expect(WinTimeline.playOpacity(2.7), 0);
    expect(WinTimeline.skyOpacity(2.3), 0);
    expect(WinTimeline.skyOpacity(2.9), 1);

    expect(WinTimeline.ignition(3.4), 0);
    expect(WinTimeline.ignition(4.2), 1);
    expect(WinTimeline.sheetOpacity(4.1), 0);
    expect(WinTimeline.sheetOpacity(WinTimeline.sheetDone), 1);

    // Every coin of the most generous win is in the counter before the end,
    // and none leaves before the reward is shown.
    final flights = WinTimeline.flights(3);
    expect(WinTimeline.landed(WinTimeline.landingTime(0) - .01, flights), 0);
    expect(WinTimeline.landed(WinTimeline.duration, flights), flights);
    expect(WinTimeline.landingTime(0), greaterThan(WinTimeline.sheetDone));
    expect(WinTimeline.floatOpacity(WinTimeline.duration), 0);
  });
}

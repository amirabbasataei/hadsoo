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
}

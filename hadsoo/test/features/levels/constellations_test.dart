import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/core/utils/svg_path.dart';
import 'package:hadsoo/data/words/level_config.dart';
import 'package:hadsoo/features/levels/data/constellations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final config = LevelConfig.fromJson(
    File('assets/config/levels.json').readAsStringSync(),
  );
  final constellations = Constellations.fromJson(
    File('assets/config/constellations.json').readAsStringSync(),
  );
  final all = constellations.all;

  test('the file is bundled with the app', () async {
    final loaded = await Constellations.load(rootBundle);
    expect(loaded.all.length, all.length);
  });

  test('constellations cover the levels in order, without gaps or overlap', () {
    var next = 1;
    for (final c in all) {
      expect(c.fromLevel, next, reason: c.id);
      expect(c.toLevel, greaterThanOrEqualTo(c.fromLevel), reason: c.id);
      next = c.toLevel + 1;
    }
    expect(next - 1, config.lastLevel);
  });

  test('every level has exactly one star', () {
    for (final c in all) {
      expect(c.stars.length, c.toLevel - c.fromLevel + 1, reason: c.id);
    }
  });

  test('a constellation never mixes word lengths', () {
    for (final c in all) {
      expect(
        config.wordLengthFor(c.toLevel),
        config.wordLengthFor(c.fromLevel),
        reason: c.id,
      );
    }
  });

  test('skies follow the word lengths: 1, 4, 9, 10 and 7 constellations', () {
    final ranges = [
      for (final sky in constellations.skies)
        (
          sky.id,
          sky.constellations.first.fromLevel,
          sky.constellations.last.toLevel,
          sky.constellations.length,
        ),
    ];
    expect(ranges, [
      ('dusk', 1, 10, 1),
      ('nightfall', 11, 50, 4),
      ('midnight', 51, 142, 9),
      ('predawn', 143, 242, 10),
      ('daybreak', 243, 312, 7),
    ]);
    final midnight = constellations.skies[2].constellations;
    expect(midnight.map((c) => c.stars.length), [...List.filled(8, 10), 12]);
  });

  test(
    'ids are unique, the cypress opens the second sky, the simurgh ends',
    () {
      expect(all.map((c) => c.id).toSet().length, all.length);
      expect(constellations.skies[1].constellations.first.id, 'sarv');
      expect(all.last.id, 'simorgh');
      expect(all.last.name, 'سیمرغ');
    },
  );

  test('a level is a star of a constellation', () {
    final first = constellations.starOf(1);
    expect((first.constellation.id, first.index), ('anar', 0));
    final last = constellations.starOf(10);
    expect((last.constellation.id, last.index), ('anar', 9));
    final cypress = constellations.starOf(11);
    expect((cypress.constellation.id, cypress.index), ('sarv', 0));
    final end = constellations.starOf(312);
    expect((end.constellation.id, end.index), ('simorgh', 9));
    expect(() => constellations.starOf(313), throwsStateError);
  });

  test('a constellation without a name gets its number', () {
    expect(all[5].name, 'صورت فلکی ۶');
    expect(all[5].story, isNull);
    expect(all[5].figure, isNull);
  });

  group('every constellation', () {
    for (final c in all) {
      test('${c.id}: stars are inside the box and clear of each other', () {
        for (final s in c.stars) {
          expect(s.dx, inInclusiveRange(.02, .98));
          expect(s.dy, inInclusiveRange(.02, .98));
        }
        for (var i = 0; i < c.stars.length; i++) {
          for (var j = i + 1; j < c.stars.length; j++) {
            expect(
              (c.stars[i] - c.stars[j]).distance,
              greaterThan(.09),
              reason: 'stars $i and $j',
            );
          }
        }
      });

      test('${c.id}: links join its stars into one piece', () {
        final seen = <(int, int)>{};
        final reached = {0};
        for (final (a, b) in c.links) {
          expect(a, isNot(b));
          expect(a, inInclusiveRange(0, c.stars.length - 1));
          expect(b, inInclusiveRange(0, c.stars.length - 1));
          expect(seen.add((math.min(a, b), math.max(a, b))), isTrue);
        }
        var grew = true;
        while (grew) {
          grew = false;
          for (final (a, b) in c.links) {
            if (reached.contains(a) != reached.contains(b)) {
              reached.addAll([a, b]);
              grew = true;
            }
          }
        }
        expect(reached.length, c.stars.length);
      });
    }
  });

  group('the first five constellations are drawn', () {
    for (final c in all.take(5)) {
      test('${c.id} has a name, a story and a figure in the box', () {
        expect(c.story, isNotEmpty);
        final bounds = parseSvgPath(c.figure!).getBounds();
        expect(bounds.left, greaterThanOrEqualTo(0));
        expect(bounds.top, greaterThanOrEqualTo(0));
        expect(bounds.right, lessThanOrEqualTo(1));
        expect(bounds.bottom, lessThanOrEqualTo(1));
      });
    }

    test('the rest are placeholders', () {
      expect(all.skip(5).where((c) => c.figure != null), isEmpty);
    });
  });
}

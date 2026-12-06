import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/data/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('opens the current schema', () async {
    expect(db.schemaVersion, 1);
    expect(await db.select(db.levelResults).get(), isEmpty);
    expect(await db.select(db.playerWallet).get(), isEmpty);
  });

  test('the wallet starts with the configured coins and keeps them', () async {
    expect(await db.coinBalance(startingCoins: 25), 25);
    expect(await db.coinBalance(startingCoins: 999), 25);
  });

  test('the highest finished level is 0 until a level is won', () async {
    expect(await db.highestFinishedLevel(), 0);
    await db.recordWin(level: 1, stars: 3, coins: 30, startingCoins: 0);
    await db.recordWin(level: 2, stars: 1, coins: 10, startingCoins: 0);
    expect(await db.highestFinishedLevel(), 2);
  });

  test('the stars of a range of levels come in level order', () async {
    await db.recordWin(level: 12, stars: 1, coins: 10, startingCoins: 0);
    await db.recordWin(level: 11, stars: 3, coins: 30, startingCoins: 0);
    await db.recordWin(level: 10, stars: 2, coins: 20, startingCoins: 0);
    expect(await db.starsEarned(fromLevel: 11, toLevel: 20), [3, 1]);
    expect(await db.starsEarned(fromLevel: 21, toLevel: 30), isEmpty);
  });

  test('spending takes coins only when the balance covers them', () async {
    expect(await db.spendCoins(cost: 30, startingCoins: 100), 70);
    expect(await db.spendCoins(cost: 80, startingCoins: 100), isNull);
    expect(await db.coinBalance(startingCoins: 100), 70);
    expect(await db.spendCoins(cost: 70, startingCoins: 100), 0);
  });

  test('a win adds coins and keeps the best star count', () async {
    final first = await db.recordWin(
      level: 4,
      stars: 2,
      coins: 20,
      startingCoins: 100,
    );
    expect(first.balance, 120);
    final again = await db.recordWin(
      level: 4,
      stars: 1,
      coins: 10,
      startingCoins: 100,
    );
    expect(again.balance, 130);
    final rows = await db.select(db.levelResults).get();
    expect(rows.single.stars, 2);
  });

  group('finishing a constellation of levels 5 to 7', () {
    Future<WinResult> win(int level, int stars) => db.recordWin(
      level: level,
      stars: stars,
      coins: 10,
      startingCoins: 0,
      fromLevel: 5,
      toLevel: 7,
      bonusFor: (earned) => 100 + earned.length,
    );

    test('pays the bonus with the last level, and only then', () async {
      final a = await win(5, 3);
      final b = await win(6, 2);
      expect((a.bonus, a.balance), (0, 10));
      expect(a.earned, [3]);
      expect((b.bonus, b.balance), (0, 20));
      expect(b.earned, [3, 2]);
      final c = await win(7, 1);
      expect(c.bonus, 103);
      expect(c.balance, 20 + 10 + 103);
      expect(c.earned, [3, 2, 1]);
      expect(await db.coinBalance(startingCoins: 0), 133);
    });

    test('never pays twice, whatever is replayed', () async {
      await win(5, 1);
      await win(6, 1);
      await win(7, 1);
      final replay = await win(7, 3);
      expect(replay.bonus, 0);
      expect(replay.balance, 143);
      final older = await win(5, 3);
      expect(older.bonus, 0);
      expect(await db.starsEarned(fromLevel: 5, toLevel: 7), [3, 1, 3]);
    });

    test('a level given no range is a constellation of its own', () async {
      final r = await db.recordWin(
        level: 9,
        stars: 3,
        coins: 30,
        startingCoins: 0,
        bonusFor: (_) => 999,
      );
      expect(r.bonus, 999);
    });
  });
}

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

  test('the first level to play follows the highest finished level', () async {
    expect(await db.levelToPlay(lastLevel: 10), 1);
    await db.recordWin(level: 1, stars: 3, coins: 30, startingCoins: 0);
    await db.recordWin(level: 2, stars: 1, coins: 10, startingCoins: 0);
    expect(await db.levelToPlay(lastLevel: 10), 3);
    expect(await db.levelToPlay(lastLevel: 2), 2);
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
    expect(
      await db.recordWin(level: 4, stars: 2, coins: 20, startingCoins: 100),
      120,
    );
    expect(
      await db.recordWin(level: 4, stars: 1, coins: 10, startingCoins: 100),
      130,
    );
    final rows = await db.select(db.levelResults).get();
    expect(rows.single.stars, 2);
  });
}

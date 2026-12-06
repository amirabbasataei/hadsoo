import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Best result per finished level.
class LevelResults extends Table {
  IntColumn get level => integer()();
  IntColumn get stars => integer()();

  @override
  Set<Column> get primaryKey => {level};
}

/// Single-row table (id 0) holding the coin balance.
class PlayerWallet extends Table {
  IntColumn get id => integer()();
  IntColumn get coins => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [LevelResults, PlayerWallet])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'hadso'));

  @override
  int get schemaVersion => 1;

  /// Coin balance; creates the wallet with [startingCoins] on first use.
  Future<int> coinBalance({required int startingCoins}) async {
    final row = await (select(
      playerWallet,
    )..where((w) => w.id.equals(0))).getSingleOrNull();
    if (row != null) return row.coins;
    await into(playerWallet).insert(
      PlayerWalletCompanion.insert(id: const Value(0), coins: startingCoins),
    );
    return startingCoins;
  }

  /// The highest finished level, or 0 when none is. Levels are finished in
  /// order, so the next one to play is the one after it.
  Future<int> highestFinishedLevel() async {
    final highest =
        await (selectOnly(levelResults)..addColumns([levelResults.level.max()]))
            .map((r) => r.read(levelResults.level.max()))
            .getSingle();
    return highest ?? 0;
  }

  /// Stars earned on the finished levels from [fromLevel] to [toLevel], in
  /// level order. Levels are finished in order, so this is the start of the
  /// range.
  Future<List<int>> starsEarned({
    required int fromLevel,
    required int toLevel,
  }) async {
    final rows =
        await (select(levelResults)
              ..where((r) => r.level.isBetweenValues(fromLevel, toLevel))
              ..orderBy([(r) => OrderingTerm.asc(r.level)]))
            .get();
    return [for (final r in rows) r.stars];
  }

  /// Saves a win: keeps the best star count for the level and adds the coins.
  Future<int> recordWin({
    required int level,
    required int stars,
    required int coins,
    required int startingCoins,
  }) => transaction(() async {
    final previous = await (select(
      levelResults,
    )..where((r) => r.level.equals(level))).getSingleOrNull();
    final best = previous == null || stars > previous.stars
        ? stars
        : previous.stars;
    await into(levelResults).insertOnConflictUpdate(
      LevelResultsCompanion.insert(level: Value(level), stars: best),
    );
    final balance = await coinBalance(startingCoins: startingCoins) + coins;
    await _saveCoins(balance);
    return balance;
  });

  /// Takes [cost] coins if the balance covers it and returns the new balance,
  /// or null (nothing spent) when the player cannot afford it.
  Future<int?> spendCoins({required int cost, required int startingCoins}) =>
      transaction(() async {
        final balance = await coinBalance(startingCoins: startingCoins);
        if (balance < cost) return null;
        await _saveCoins(balance - cost);
        return balance - cost;
      });

  Future<void> _saveCoins(int coins) =>
      into(playerWallet).insertOnConflictUpdate(
        PlayerWalletCompanion.insert(id: const Value(0), coins: coins),
      );
}

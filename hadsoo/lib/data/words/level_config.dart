import 'dart:convert';

/// Stars and coins earned for finishing within a number of guesses.
class StarTier {
  const StarTier({
    required this.upToGuess,
    required this.stars,
    required this.coins,
  });

  final int upToGuess;
  final int stars;
  final int coins;
}

class LevelReward {
  const LevelReward({required this.stars, required this.coins});

  final int stars;
  final int coins;
}

/// Guess limit and reward tiers for one word length.
class LengthRules {
  const LengthRules({required this.maxGuesses, required this.tiers});

  final int maxGuesses;
  final List<StarTier> tiers;

  /// Reward for solving the word on the given (1-based) guess. A bought extra
  /// guess lies past the last tier and earns that tier's reward.
  LevelReward rewardForGuess(int guessNumber) {
    final tier = tiers.firstWhere(
      (t) => guessNumber <= t.upToGuess,
      orElse: () => tiers.last,
    );
    return LevelReward(stars: tier.stars, coins: tier.coins);
  }

  /// Most stars still possible when [guessesUsed] guesses are already spent.
  int maxStarsAfter(int guessesUsed) {
    final next = guessesUsed + 1;
    if (next > maxGuesses) return 0;
    return rewardForGuess(next).stars;
  }
}

class LevelBand {
  const LevelBand({
    required this.fromLevel,
    required this.toLevel,
    required this.wordLength,
  });

  final int fromLevel;
  final int toLevel;
  final int wordLength;
}

/// Everything tunable about levels, read from `assets/config/levels.json`.
class LevelConfig {
  const LevelConfig({
    required this.startingCoins,
    required this.hintCost,
    required this.toastDuration,
    required this.extraGuessCost,
    required this.constellationReward,
    required this.goldenReward,
    required this.goldenPercent,
    required this.bands,
    required this.rules,
  });

  factory LevelConfig.fromJson(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    return LevelConfig(
      startingCoins: json['startingCoins'] as int,
      hintCost: json['hintCost'] as int,
      toastDuration: Duration(milliseconds: json['toastMillis'] as int),
      extraGuessCost: json['extraGuessCost'] as int,
      constellationReward: json['constellationReward'] as int,
      goldenReward: json['goldenReward'] as int,
      goldenPercent: json['goldenPercent'] as int,
      bands: [
        for (final b in json['bands'] as List)
          LevelBand(
            fromLevel: b['fromLevel'] as int,
            toLevel: b['toLevel'] as int,
            wordLength: b['wordLength'] as int,
          ),
      ],
      rules: {
        for (final e in (json['wordLengths'] as Map<String, dynamic>).entries)
          int.parse(e.key): LengthRules(
            maxGuesses: e.value['maxGuesses'] as int,
            tiers: [
              for (final t in e.value['tiers'] as List)
                StarTier(
                  upToGuess: t['upToGuess'] as int,
                  stars: t['stars'] as int,
                  coins: t['coins'] as int,
                ),
            ],
          ),
      },
    );
  }

  final int startingCoins;

  /// Coins a hint (one letter revealed in its place) costs.
  final int hintCost;
  final Duration toastDuration;

  /// Coins one more guess costs after the last one is used up.
  final int extraGuessCost;

  /// Coins for finishing a constellation, and for a golden one (at least
  /// [goldenPercent] of the stars it can give).
  final int constellationReward;
  final int goldenReward;
  final int goldenPercent;
  final List<LevelBand> bands;
  final Map<int, LengthRules> rules;

  /// The most stars a level can give.
  static const maxStarsPerLevel = 3;

  int get lastLevel => bands.last.toLevel;

  /// Stars a constellation of [levels] levels needs to be golden, rounded up.
  int goldenThreshold(int levels) =>
      (levels * maxStarsPerLevel * goldenPercent + 99) ~/ 100;

  /// Whether a finished constellation with these [earned] stars is golden.
  bool isGolden(List<int> earned) =>
      earned.fold(0, (sum, stars) => sum + stars) >=
      goldenThreshold(earned.length);

  /// Coins for finishing a constellation with these [earned] stars.
  int completionReward(List<int> earned) =>
      isGolden(earned) ? goldenReward : constellationReward;

  Set<int> get wordLengths => {for (final b in bands) b.wordLength};

  LevelBand _bandFor(int level) =>
      bands.firstWhere((b) => level >= b.fromLevel && level <= b.toLevel);

  int wordLengthFor(int level) => _bandFor(level).wordLength;

  LengthRules rulesFor(int level) => rules[wordLengthFor(level)]!;

  /// Position of the level's word in the answers of its length: the number of
  /// earlier levels with the same word length.
  int wordIndexFor(int level) {
    final length = wordLengthFor(level);
    var index = 0;
    for (final b in bands) {
      if (b.wordLength != length) continue;
      if (level > b.toLevel) {
        index += b.toLevel - b.fromLevel + 1;
      } else if (level >= b.fromLevel) {
        index += level - b.fromLevel;
      }
    }
    return index;
  }
}

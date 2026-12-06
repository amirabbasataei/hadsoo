# CLAUDE.md

Guidance for Claude Code when working in this repository.

## Project overview

A Persian (Farsi) word-guessing puzzle game for Android, played as a series of levels.
App name: «ستاره». Keep the app name in one place and never hard-code it elsewhere: `Strings.appName` in Dart, the `app_name` string resource for the Android label. Latin identifiers keep the earlier base `hadsoo` (Dart package name, asset prefixes); only visible names changed. The Android application id (`com.ataei.hadsoo`) must be confirmed with the owner before the first release, because it cannot be changed after publishing. The launcher icon comes from `assets/new-logo.png` (layers by `tool/launcher/make_layers.ps1`, then `dart run flutter_launcher_icons`).

- Platform: Android only, built with Flutter.
- Distribution: Cafe Bazaar only for now (Iranian app store).
- Fully offline. There is NO backend, NO server, NO user accounts.
- Single player. No multiplayer, no leaderboard, no daily word (all deferred, see "Out of scope").

## Hard rules (never break these)

1. Never use the word "Wordle" anywhere: app name, package id, class names, asset names, strings, comments meant for release, store text. It is a trademark of its owner. Use neutral names like "word", "guess", "kalameh".
2. The visual identity must be original and clearly different from existing Persian games, in particular «زینو» (Zino). Do not copy its layout, colors, icons, tile style or wording. If a design decision feels close to an existing game, pick something different.
3. No network dependency for gameplay. The game must be fully playable in airplane mode. Network is only used by the ad SDK and the Cafe Bazaar billing client.
4. Do not add a backend, Firebase, Supabase or any server component without explicit approval from the owner.

## Tech stack (decided, do not change without approval)

| Concern | Choice |
|---|---|
| Language / framework | Dart / Flutter |
| State management | `flutter_bloc`: Cubit by default, Bloc (with events) only where distinct events genuinely make the flow clearer |
| Project structure | Feature-first folders |
| Routing | `go_router` |
| Dependency injection | `get_it` |
| Ads | Tapsell (`tapsell_mediation`), planned. Both Tapsell packages are out of `pubspec.yaml` for now; ask the owner before adding them back when ads are built |
| State classes | `equatable` for Bloc/Cubit states and value models |
| Local data | `drift` (SQLite) |
| Purchases | Cafe Bazaar in-app billing via Poolakey (Flutter package/wrapper) |

Before adding ANY other dependency, check `pubspec.yaml`, and ask the owner. This is a small offline game; prefer a few lines of code over a new package. Do not add `freezed`, `dartz`, `injectable` or similar helpers unless they are already in `pubspec.yaml` or the owner approves. `equatable` IS approved and should be used for Bloc/Cubit states.

### State management rules (Bloc / Cubit)
- Use Cubit for almost everything. Use Bloc only when separate events with different handling make the code simpler.
- One Cubit per screen or per clearly separate responsibility. Do not create a global "god" cubit.
- States are simple immutable classes extending `Equatable` (override `props`). Keep them small. Do not model every tiny UI detail as a state.
- Cubits take their dependencies (DAOs, services) through the constructor. Widgets never call `get_it` directly inside `build`; provide cubits with `BlocProvider(create: (_) => getIt<XCubit>())` at the page level.

### Routing rules (go_router)
- All routes are declared in one place (`core/router/`). Route paths are constants, not string literals scattered around.
- Pass only simple values (ids, level numbers) through routes. Load data in the destination cubit.

### Dependency injection rules (get_it)
- All registrations live in one file (`core/di/`).
- Database, ad service, billing service, repositories/DAOs: lazy singletons. Cubits: factories.
- Keep it flat and readable. No DI abstractions on top of get_it.

### Local data rules (drift)
- Drift stores everything that changes: level progress (level number, stars, completion), coins, settings, and the cached "ads removed" flag.
- Static content (word lists, level config) is NOT in the database. It ships as asset files (JSON) and is read-only.
- Keep `schemaVersion` up to date and write a real migration whenever a table changes. There is no server to recover from a broken migration.
- Keep the schema minimal. Prefer one small table per concept; a single-row table or a simple key-value table is fine for settings and player state.
- Generated files: run `dart run build_runner build --delete-conflicting-outputs` after changing tables.

## Code quality rules

- AVOID OVER-ENGINEERING. Build the simplest thing that satisfies the current scope. No abstract interfaces, repository layers, use-case classes, mappers or generic base classes unless there is a second implementation or a clear, current need. A plain service class is fine.
- NO CODE DUPLICATION. If the same UI or logic appears twice, extract it before adding a third copy.
- Widgets must be reusable wherever it makes sense: buttons, dialogs, coin display, letter tile, keyboard key, star rating row, level cell, top bar. Shared widgets live in `core/widgets/` and take simple parameters. Feature-specific widgets stay inside their feature.
- Prefer small widget classes over big `build` methods and over helper methods that return widgets.
- Use `const` constructors wherever possible.
- Keep files short and focused. If a file grows past a few hundred lines, split it.
- No dead code, no commented-out code, no TODO without an owner-approved reason.
- Names in English. User-visible text is Persian and lives in one strings file.

## Project structure (feature-first)

```
lib/
  core/
    di/              get_it registrations
    router/          go_router config and route constants
    theme/           colors, text styles, theme
    widgets/         reusable widgets shared across features
    utils/           text normalization, Persian number formatting
    strings.dart     all user-visible Persian strings
  features/
    game/            board, keyboard, feedback logic
      cubit/
      data/
      ui/
    levels/          level map / selection, progression
    shop/            coins, hints, remove-ads purchase
    settings/
    ads/             thin wrapper around the ad package (no abstract interface)
  data/
    database/        drift database, tables, DAOs
    words/           loaders for word lists and level config assets
  main.dart
assets/
  words/             answers_<n>.json, guesses_<n>.json (n = 3..7), categories.json, fa.txt (source dictionary, not bundled)
  config/            levels.json, constellations.json
  fonts/
  sky/               background images (JPEG), generated from tool/sky/
tool/
  sky/               the sky renderer; not part of the app
```

Do not create folders or layers that would be empty or have a single trivial file. Adjust the structure if the code clearly calls for it, but keep it feature-first.

## Visual style (night sky)

The game is moving to a realistic night-sky look, phase by phase (`docs/PLAN.md`). The approved drafts are in `test/mockups/goldens/`; never delete them.

- Colors are in `core/theme/night_colors.dart`, text uses `AppText.night`. `AppColors`, `Keycap` and the other Twilight pieces remain only for the splash until phase 11 of `docs/PLAN.md`; do not use them in new work.
- Backgrounds ship as JPEG images (quality 92; PNG was ten times larger) and are never computed on the phone. After changing `tool/sky/`, run `flutter test --update-goldens test/sky/sky_assets_test.dart` on Windows: it converts with `tool/sky/png_to_jpeg.ps1`.
- Scored tiles and keys are mineral colors, each with a mark (✓ correct, ○ present, ✕ absent, bulb for a hint).
- Keys are at least 48 high. Their width shrinks on phones narrower than the design; every screen must fit 360×640.
- A won level has no panel. `WinTimeline` (seconds) drives it: the winning row flips and hops, the board and keyboard fade out (`PlayLayer`), and `WonView` fades in with the solved word, the stars earned, the constellation (`ConstellationPainter.ignition` lights the level's new star and draws its link) and a sheet with the reward and the next-level button; the coins fly from the reward to the top-bar badge. The sheet's button works only once `WinTimeline.sheetDone` has passed. There is no share button until the owner asks for sharing.
- A lost level keeps the board and puts `OutOfGuessesPanel` where the keyboard was, with exactly the keyboard's height (`GameKeyboard.sheetPadding`, `keysHeight`) so the board does not move.
- The top bar shows only buttons that lead somewhere (stats and settings are hidden until those screens exist). Back in the game, like the Android back button, returns to the sky map.

## Constellations

Every level is one star of a constellation (`assets/config/constellations.json`, model in `features/levels/data/constellations.dart`). Skies hold constellations in play order; each has explicit `fromLevel`/`toLevel`, one star per level, so the file must keep matching `levels.json`: constellations never mix word lengths and a sky starts where a word length starts (tests enforce this).

- Star positions, `links` (star index pairs) and the optional `figure` (SVG path using only the commands `parseSvgPath` supports) all live in a 0 to 1 square. The painter fits that square into the largest centered square of its canvas and scales sizes from a 380 px design side.
- `name`, `story` and `figure` are optional while a constellation is a placeholder. A missing name becomes `Strings.unnamedConstellation(n)`. The first five constellations (انار, سرو, ماهی, بادگیر, سه‌تار) are drawn; phases 8 and 9 of `docs/PLAN.md` replace the placeholders.
- `ConstellationPainter` (`features/levels/ui/`) takes the stars earned so far; the marks it draws come from `StarCanvas` in `core/widgets/`, which the drafts share. `AppDatabase.starsEarned` supplies the list, no schema change.
- Review the shapes with `test/features/levels/goldens/constellation_<id>.png` (under way, complete, golden).

### Sky map

The first screen after the splash (routes: `/` → `/map` → `/game/:level`, all in `core/router/app_router.dart`). `SkyMapCubit` reads the progress (`AppDatabase.highestFinishedLevel`; levels are finished in order, so the level to play is the next one) and is loaded again whenever the player returns from a level. `SkyMapCanvas` draws the current constellation in the middle, the finished one before it small in one corner and the hidden one after it in the other (`SkyMapLayout`), joined by dotted lines. The `ConstellationPainter` `scale` parameter keeps the small copies readable.

- The next star, and the continue button, open the level by passing its number to the game route. A solved star opens a popup with its word and stars; a locked star does nothing. Solved levels cannot be replayed.
- The constellation's name stays «صورت فلکی ناشناخته» until it is finished (phase 7); with all 312 levels solved the last constellation is shown finished and there is no button.
- The middle constellation keeps clear of the two corners. A test enforces that for every shape that has a `figure`; the placeholders of phases 8 and 9 do not meet it yet, and their new shapes must.
- Backgrounds are `SkyImage(SkyImage.desert)` for the game and `SkyImage(SkyImage.mountains)` for the map; the splash decodes both while it plays.

## Scope for v1

### Level mode (the core of the game)
- Levels progress by word length, starting easy and growing slowly (312 levels in total). The shipped table in `assets/config/levels.json` (must stay config-driven):
  - Levels 1–10: 3-letter words (10 levels, a short warm-up)
  - Levels 11–50: 4-letter words (40 levels)
  - Levels 51–142: 5-letter words (92 levels)
  - Levels 143–242: 6-letter words (100 levels)
  - Levels 243–312: 7-letter words (70 levels)
  - No 8-letter levels: clean, common 8-letter words are too scarce (see "Word frequency analysis").
- Starting at 5 letters is too hard for new players, and too many 3-letter levels would be boring. The curve is chosen so the length rises only after the player has seen enough words of the current length.
- The progression table must allow changing the number of levels per length, or capping the length, without code changes.
- Each level is one target word. Levels are deterministic: level N always has the same word for every player. Order words within a length from more common to less common.
- On completing a level the player gets 1–3 stars based on the number of guesses used (thresholds are config per word length). Coins fly from the level-result area to the coin counter in the top bar when coins are awarded.
- Number of allowed guesses depends on word length (config, tune after playtesting): 5 for 3-letter words, 6 for longer words. Star thresholds: 3-letter 2/4/5 guesses for 3/2/1 stars; 4- and 5-letter 3/5/6; 6- and 7-letter 4/5/6. Coins are 30/20/10 for every length for now (owner has not decided on scaling).
- Progression table, guess counts, star thresholds, coin rewards, hint costs and ad frequency live in a config file, not in widget code.

### Coins and hints
- Coins are a soft currency stored locally in drift.
- Coins are spent on hints (for example: reveal one correct letter in its position). Hint types and prices are config values. Confirm the exact hint types with the owner before implementing another.
- The category hint is free: a chip under the board, closed until tapped, with no effect on stars or coins. It stays open through a restart of the level, closes on the next one and is not saved.
- Coins are earned from: finishing levels (amount depends on stars) and watching rewarded ads.

### Ads (not built yet; Tapsell via `tapsell_mediation`)
- The Tapsell packages are not in `pubspec.yaml` at the moment. Add them back only when ads are built, with the owner's approval.
- Follow the package README for initialization and showing ads; do not guess its API.
- Ad keys and zone ids are never committed. Load them from a gitignored local config or build-time `--dart-define`.
- Rewarded ad: the player can watch an ad to receive coins. Reward amount is config.
- Interstitial ad: shown after every N completed levels (N is config; do not hard-code it). Rules:
  - Never show an ad in the middle of a guess or while the keyboard is being used.
  - Show only at natural breaks (level result screen -> next level).
  - No interstitials during the first few levels (grace period, config).
  - If an ad fails to load or show, fail silently and let the player continue. Never block progress on an ad.
- All ad calls go through one small `AdService` class so ad rules (N levels, grace period, ads removed) live in one place.

### Remove ads (in-app purchase)
- Sold through Cafe Bazaar in-app billing (Poolakey).
- Product type: non-consumable, one-time. Product id: `remove_ads` (confirm with the owner).
- NEVER consume this purchase. A consumed purchase disappears from the user's purchase list and the user would have to pay again.
- Purchases belong to the user's Bazaar account, so a reinstall or a new phone with the same account must restore it. On every app launch (when Bazaar is reachable) query the user's purchased products and, if `remove_ads` is present, disable ads. Also provide a "Restore purchase" button in settings.
- Cache the "ads removed" flag in drift so the offline experience is correct, and re-verify it against Bazaar when online. The Bazaar purchase list is the source of truth.
- If ads are removed: no interstitials. Rewarded ads for coins stay available as an optional choice, unless the owner decides otherwise.
- Purchase verification uses the RSA public key from the Bazaar developer panel, on-device. Do not commit the key; load it from a gitignored local config or `--dart-define`.
- Keep billing code in one small `BillingService` class. Do not build an abstraction for other stores until one is actually needed.

## Out of scope for now (do not build)

- Daily word / daily challenge (needs a leaderboard to be worthwhile, deferred)
- Leaderboards, online duels, private rooms, friends
- Accounts, cloud save, any backend
- Google Play release and Play Billing

## Persian and RTL requirements

- The whole UI is RTL. Use `Directionality`, `EdgeInsetsDirectional`, `AlignmentDirectional`; avoid hard-coded left/right.
- Use a Persian-friendly font bundled in the app (for example Vazirmatn). Do not rely on system fonts.
- Show numbers as Persian digits (۰۱۲۳۴۵۶۷۸۹) in the UI, but keep internal values as normal integers.
- Each letter is shown in its own tile in its isolated form. Do not render the word as connected text inside the grid.
- Tiles fill from right to left. The first typed letter goes in the rightmost tile.
- The on-screen keyboard follows the standard Persian layout and includes پ چ ژ گ and the Persian ی and ک.
- No Persian text hard-coded inside widgets; use `core/strings.dart`.

### Text normalization (applies to word lists AND user input)
Normalize both sides the same way before comparing:
- Arabic ي -> Persian ی, Arabic ك -> Persian ک
- Remove tatweel (ـ) and diacritics (harakat)
- Decide and document how ZWNJ (نیم‌فاصله), آ vs ا, ة/ه and ئ/ی forms are handled. The answer list and the valid-guess list must contain only normalized words.
- Word lists must be validated by a script or test: correct length after normalization, only allowed letters, no duplicates, no profanity, no proper nouns unless intended.

## Word frequency analysis (basis for the level counts)

Source: the OpenSubtitles Persian frequency list (hermitdave/FrequencyWords, `fa_full`, 2018) matched against `assets/words/fa.txt` (24k dictionary words) after normalization. It is a spoken-language list, so it is noisy; it was used only for ordering and sizing, not copied. Dictionary words per length and how many occur at least 1000 times in the corpus:

| Length | Dictionary words | Freq ≥ 1000 | Levels used |
|---|---|---|---|
| 3 | 1945 | 468 | 10 |
| 4 | 4672 | 602 | 40 |
| 5 | 5382 | 521 | 92 |
| 6 | 3792 | 230 | 100 |
| 7 | 2457 | 99 | 70 |
| 8 | 1156 | 21 | 0 |

Most frequent words are function words, verb forms, slang and names, which do not make good answers. Answers were therefore hand-picked from the frequent words (nouns, adjectives, everyday words; no proper nouns, conjugated verbs, slang or profanity) and then ordered from most to least frequent inside each length. 6- and 7-letter answers are the rarest, so those bands are the ones to shrink first if playtesting shows they feel obscure. 8 letters would need words below frequency 500, which are mostly obscure, so they are left out.

How the files are built:
- `answers_<n>.json`: curated answers, most common first. Level N's word is the next unused answer of its length (`LevelConfig.wordIndexFor`), so reordering or editing a list changes which word a level has; do it before release only.
- `guesses_<n>.json`: every normalized dictionary word of that length from `fa.txt` that can be typed on the keyboard. A test enforces that this is exactly the case.
- `categories.json`: categories (id, Persian label, words), the most specific fit for each answer. Changing an answer means changing it here too; a test requires every answer in exactly one category and no label containing one of its words.

## Game logic notes

- Feedback uses three states: correct (right letter, right place), present (letter exists elsewhere), absent. Use the standard two-pass algorithm so duplicate letters are handled correctly (mark exact matches first, then consume remaining letters for "present").
- Do not rely on color alone: add a second cue (icon, pattern or border) so color-blind players can tell states apart.
- Two lists per word length: `answers` (words that can be the level word) and `valid_guesses` (a larger set a player may enter). Every answer must also be a valid guess.
- Show a short toast when the entered word is not in `valid_guesses`; this does not consume a guess.
- After a level is solved, show the word and, if available, its meaning.
- Running out of guesses never reveals the word. The player may buy one extra guess per attempt (`extraGuessCost`; it earns the lowest reward tier) or start the same level over.

## Testing

Write unit tests for logic that is easy to get wrong, and skip tests for trivial UI:
- Feedback algorithm, especially duplicate letters
- Text normalization and word-list validation
- Level progression table (correct word length per level, no gaps)
- Star calculation and coin rewards
- Ad gating (interstitial every N levels, grace period, disabled when ads are removed)
- Cubit tests (`bloc_test`) for the game and shop cubits, using fakes or mocks for services
- Drift migrations (at least a test that opens the current schema)

## Commands

```
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter run
flutter build apk --release      # build for Cafe Bazaar upload
```

Run `flutter analyze` and `flutter test` before saying a task is done.

`flutter build apk --release` currently fails: the installed Flutter wants Gradle 9.3.1 and the project pins 9.1.0. The duplicate-namespace manifest merge error that followed came from the two Tapsell packages, which are removed now; a build past the Gradle check has not been verified yet (the attempt with `--android-skip-build-dependency-validation` crashed the Flutter tool).

## Working agreements for Claude

- Keep changes small and focused; finish with a short summary of what changed and why.
- Ask before adding dependencies, changing the database schema, changing the config/data format, or changing any "Hard rules" above.
- If a requirement is unclear (hint types, reward amounts, N for interstitials), do not guess silently: use a config value with a clearly marked default and mention it in your summary.
- Before writing a new widget or helper, search the codebase for an existing one that can be reused or extended.
- Do not add online features, tracking or permissions that are not needed for the scope above.
- Never commit secrets (Bazaar RSA key, Tapsell keys).

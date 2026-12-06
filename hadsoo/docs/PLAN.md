# «ستاره» — phased implementation plan

Turns the approved drafts in `test/mockups/` into the game: new name, a free
category hint, a realistic night-sky look, and a constellation level map.

Each phase is sized for one working session and leaves the app runnable. Do the
phases in order.

## How to run a phase

Start the session with: "Read `CLAUDE.md` and `docs/PLAN.md`, then do phase N."

Every phase ends with:

- `flutter analyze` and `flutter test` run, results reported.
- Golden screenshots of every screen the phase changed, shown to the owner.
- `CLAUDE.md` updated where the phase changed a rule or a fact.
- The phase ticked in the status table, and one commit once the owner approves.

Standing rules: follow `CLAUDE.md`; user-visible text only in
`core/strings.dart`; ask before adding a dependency or changing the database
schema; never delete the draft images in `test/mockups/goldens/`.

## Status

| # | Phase | Done |
|---|---|---|
| 1 | Rename to «ستاره» | ☑ |
| 2 | Free category hint | ☑ |
| 3 | Visual foundation and playing screen | ☑ |
| 4 | Constellation data and drawing | ☑ |
| 5 | Win and loss screens | ☑ |
| 6 | Sky map | ☐ |
| 7 | Constellation completion and rewards | ☐ |
| 8 | Remaining constellations, part A | ☐ |
| 9 | Remaining constellations, part B | ☐ |
| 10 | Sky album | ☐ |
| 11 | Splash, launcher icon, release check | ☐ |

## Starting point

- Branch `dev`. `test/mockups/` holds the approved drafts and may still be
  uncommitted: commit it before phase 1.
- 8 tests in `test/design_golden_test.dart` already fail: the old reference
  images show a mirrored keyboard. Phases 3 and 5 replace them.
- `flutter analyze` reports 4 deprecation notices about `material.dart`.
- The loss flow (answer stays hidden, one extra guess for 20 coins, restart) is
  already implemented and keeps its behavior; only its look changes.

## Decisions

Defaults to build with unless the owner says otherwise.

| Topic | Default |
|---|---|
| First screen after the splash | Sky map |
| "Next level" after a win | Goes straight to the next level; the map opens on back, or when a constellation completes |
| Replaying a solved level | Not possible; tapping its star shows the word and stars |
| Locked part of a constellation | Faint dotted lines visible; name and figure hidden |
| Golden constellation | At least 80% of its possible stars (rounded up) |
| Completion reward | 50 coins, or 100 if golden (config values) |
| Category hint | Free, hidden until tapped, no effect on stars or coins |
| Latin identifiers | Dart package stays `hadsoo`; only visible names change |

Still open (owner must answer before release):

1. Application id. It is `com.ataei.hadsoo` and cannot change after publishing.
2. Whether Cafe Bazaar already has a game called «ستاره». The name is common;
   check for confusion before release.
3. A restarted level can still earn 3 stars. Limiting that needs a schema change.
4. New players start with 0 coins, so early on they cannot buy an extra guess.

---

## Phase 1 — Rename to «ستاره»

**Tasks**

- `Strings.appName` = «ستاره».
- `android:label` in `AndroidManifest.xml` shows «ستاره» (use a string resource).
- Make the splash wordmark fit: the new name is one letter longer.
- The splash loader already spells «ستاره» (`Strings.splashWord`). Pick another
  five-letter word that is not a level answer.
- «ستاره» is currently the answer of level 55. Replace it in `answers_5.json`
  with another common word from `guesses_5.json`, in the same position. It stays
  a valid guess.
- Update the name in `CLAUDE.md`, `README.md` and the `pubspec.yaml`
  description.
- Regenerate the native splash image (steps are in
  `test/features/splash/native_splash_test.dart`). The splash design references
  will change; replace them after the owner approves the screenshots.

The launcher icon still spells the old name until phase 11. Do not release in
between.

**Done when** no «حدسو» is left in code or docs, the word-list tests pass, and
the splash screenshot is approved.

## Phase 2 — Free category hint

Ships on the current look, so players get help early.

**Data**

- New `assets/words/categories.json`: category ids with Persian labels, and one
  category per answer (all 312). List it in `pubspec.yaml`.
- Starting set: people, jobs, animals, nature, food, home objects, clothing,
  tools and vehicles, places, time, body and health, feelings and qualities,
  actions and events, ideas and knowledge, art and play.
- Choose the most specific category that fits. The longer lists have many
  abstract words; flag the ones where the category helps little.
- Show the owner the full word → category table for review.

**Logic and UI**

- Load categories with the word lists; add `category` and `categoryShown` to
  `GameState`.
- Under the board, a closed chip «نمایش دسته». Tapping it shows «دسته: …».
- It stays open through a restart of the same level and closes on the next level.
  It is not saved to the database.
- The chip stays visible with the extra seventh row and the out-of-guesses panel,
  without overlapping on a short screen.

**Tests** every answer has exactly one known category; no label contains its
word; cubit: reveal is free, survives restart, resets on the next level.
**Screenshots** chip closed, chip open, seven rows with chip.

## Phase 3 — Visual foundation and playing screen

Reference: `test/mockups/goldens/game_desert.png`.

**Tasks**

- Backgrounds ship as images, not computed on the phone. Move the sky renderer
  (`night_sky.dart`, `sky_noise.dart`, `desert_dunes.dart`) to `tool/sky/`, let
  the drafts import it from there, and add a test that writes
  `assets/sky/desert.jpg` and `assets/sky/mountains.jpg` with
  `--update-goldens`, as the native splash test does. (Approved change: JPEG
  instead of PNG, about 0.27 MB and 0.23 MB instead of 2.5 MB and 2 MB.)
- Render at 1080 px wide or more. Report the APK size added; if the images are
  too large, propose a format change before doing it.
- Scale backgrounds to cover, anchored at the bottom, so the horizon stays.
- Theme: colors and text styles of the new style in `core/theme/`.
- Move the shared pieces of the drafts into `core/widgets/` (round icon button,
  coin badge, buttons, bottom sheet) and restyle tile, keyboard, top bar, status
  row, message toast and category chip. Keep the ✓ ○ ✕ marks.
- Hide top-bar buttons that have no screen yet (stats, settings).
- Fix the keyboard on narrow phones: it is about 410 wide and must fit 360.
- Keys are 48 high in the draft and 54 today. Keep at least 48 and ask the owner
  to try it on a phone.

**Tests** replace `design_reference/gameplay.png` and its test with a new golden
(owner approves removing the old image). Add layout tests at 360×640, 360×800 and
411×914 for 3- and 7-letter words, with six and seven rows.

## Phase 4 — Constellation data and drawing

**Data** `assets/config/constellations.json`: skies, and per constellation an id,
Persian name, one-sentence story, star positions (in a 0–1 box), links and figure
outline (SVG path using only the commands `parseSvgPath` supports).

| Sky | Levels | Constellations |
|---|---|---|
| غروب | 1–10 | 1 (انار) |
| سرِ شب | 11–50 | 4 (سرو first) |
| نیمه‌شب | 51–142 | 9 (eight of 10 stars, one of 12) |
| سحر | 143–242 | 10 |
| سپیده | 243–312 | 7 (سیمرغ last) |

**Tasks**

- A loader and a small model in `features/levels/data/`: which constellation and
  star a level is.
- A constellation painter based on `constellation_painter.dart`: solved stars
  sized by stars earned with one dot per star, current star with a reticle,
  locked stars, links, and the revealed figure (normal and golden).
- Real shapes for the first five constellations. The others get star positions
  and links only, with a generated placeholder name.
- A DAO query for the stars of a range of levels. No schema change.

**Tests** constellations cover levels 1–312 without gaps or overlap and respect
the word-length bands; star count equals level count.
**Screenshots** each of the five shapes, in progress and complete.

## Phase 5 — Win and loss screens

References: `win_*_stars.png`, `lost*.png`.

**Tasks**

- Win: the board gives way to the sky; the solved word, the earned stars, the
  constellation with the new star flaring, the reward and "next level".
- Adapt the win timeline: tiles flip, board fades, star ignites, link draws,
  coins fly to the badge. Keep the sound cues in step.
- The share button does nothing today: leave it out unless the owner wants
  sharing built.
- Loss: restyle the out-of-guesses panel (affordable, not affordable, extra used).
- Remove widgets that are no longer used.

**Tests** replace `complete_*.png` and `storyboard_*.png` with new goldens (owner
approves removing the old ones); replace the images of
`out_of_guesses_golden_test.dart`; update the page and timeline tests.
**Screenshots** win with 1 and 3 stars, four storyboard frames, three loss states.

## Phase 6 — Sky map

References: `sky_map_playing.png`.

**Tasks**

- `features/levels/`: a cubit and page over the mountain background, showing the
  current constellation, the finished one before it, the hidden one after it,
  progress, and a button to continue.
- Routes: splash → map → game. The level number is passed to the game route.
- Back in the game returns to the map; Android back works the same.
- Tapping the current star starts the level; tapping a solved star shows its word
  and stars; locked stars do nothing.
- All 312 levels solved: show a finished sky, with no level to start.

**Tests** cubit: current constellation from saved results, including a fresh
install, mid-game progress and everything solved; navigation test
splash → map → game → map.
**Screenshots** fresh install, mid-constellation, solved-star popup, finished.

## Phase 7 — Constellation completion and rewards

References: `sky_map_completed.png`, `sky_map_golden.png`.

**Tasks**

- Solving a constellation's last level leads to the map: links draw one by one,
  the figure appears, then name, story, score and reward.
- Reward and golden threshold in config.
- Pay the reward inside the same transaction as the win, once only: replaying
  the last level must never pay again. No schema change; if one turns out to be
  needed, stop and ask.
- An interrupted app must not lose the reward. The completion screen may be
  skipped after a restart.

**Tests** threshold for 10 and 12 stars; normal and golden reward; paid once;
cubit test for the completion flow.
**Screenshots** normal and golden completion.

## Phase 8 and 9 — Remaining constellations

26 shapes, 13 per session, in play order.

- Propose the list of names and stories first; the owner approves it. Persian
  subjects, no real people, facts in the stories checked.
- For each: star positions, links, figure outline.
- Stars must not overlap, and must stay clear of the header and bottom panel.
- A contact-sheet golden of all shapes of the session.

**Done when** (after phase 9) no placeholder is left.

## Phase 10 — Sky album

Not drafted yet: make a golden draft and get approval first, in the same session.

- A screen listing the skies and the completed constellations (golden ones
  marked), opening one to see its figure and story.
- Unfinished ones show «؟؟؟». Reached from the map's top bar.

**Tests** cubit for locked, completed and golden entries.

## Phase 11 — Splash, launcher icon, release check

Draft the splash and icon as goldens first; build after approval.

- Splash and wordmark in the night-sky style; regenerate the native splash.
- New launcher icon (legacy, adaptive and monochrome) without the old name;
  regenerate with `flutter_launcher_icons`.
- Remove the old sky, unused colors, fonts and assets. Drafts stay.
- Settle the open decisions. Set up release signing: the build still signs with
  debug keys (keys are never committed).
- Release APK; check size, airplane mode, a narrow and a tall phone, and an
  upgrade over the previous build with saved progress.

---

## Not in this plan

Rewarded and interstitial ads, remove-ads purchase, shop, settings screen, win
streaks, special levels. Each needs its own plan.

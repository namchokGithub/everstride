# Phase 8: Cozy fantasy UI redesign plan

> **Status: In progress.** PRs 1 to 6 are implemented. The unticked live checks
> and the final artwork remain.
>
> **For agentic workers:** Use superpowers:executing-plans or
> superpowers:subagent-driven-development to run this plan one PR at a time.

**Goal:** Make the app match the layout and UI elements of
`Everstride premium cozy fantasy UX board.png`. The final artwork arrives later
and must drop in without code changes.

**Smallest change that meets the goal:** Replace the presentation layer. Keep
every repository, use case, reward value, and Quest rule as it is. Only PR 6
changes the database.

**Tech stack:** Flutter, Riverpod 3, GoRouter, Drift. No new package.

## 1. What the board changes

| #   | Board screen | Current screen                 | Main change                                                                   |
| --- | ------------ | ------------------------------ | ----------------------------------------------------------------------------- |
| 1   | Splash       | `splash_screen.dart`           | Logo sits in the upper third, over a full-screen scene                        |
| 2   | Onboarding   | `onboarding_screen.dart`       | Centered headline at the top, page dots, button at the bottom                 |
| 3   | Permission   | `permission_screen.dart`       | Illustration, one sentence, two pill buttons. The four bullets go away        |
| 4   | Camp         | `home_screen.dart`             | Full-screen scene, status pills, step counter with a bar, floating navigation |
| 5   | Adventure    | `adventure_screen.dart`        | Scene card, three-part difficulty control, reward tiles, supply tiles         |
| 6   | In progress  | None                           | New screen between Begin and Result                                           |
| 7   | Result       | `adventure_result_screen.dart` | Treasure chest scene and two reward pills                                     |
| 8   | Character    | `character_screen.dart`        | Full-screen character with a stats panel on the right                         |
| 9   | Journal      | `journal_screen.dart`          | Book header, Quests and Activity tabs, parchment list                         |
| 10  | Settings     | `menu_screen.dart`             | Profile card, grouped rows, separate Sign Out button                          |

The board has no Sign In screen and no dialogs. They get the same colors and
components, with no layout change.

## 2. Decisions

### Needs your answer

Each item has a recommendation. Approving the plan accepts all four.

**D1. In progress screen.** The board shows a progress bar and **End Early**.
`adventure-system.md` says that an Adventure resolves immediately, and it defers
duration and ending early to a later design.

- **Recommended:** Save the cost and rewards first, as today. Then play a
  2.5-second exploring screen, then show the result. The button keeps its place
  and shape but says **Skip**, because **End Early** suggests lost rewards.
- Alternative: Design real timed Adventures. That needs new game rules, a run
  table, and recovery after the app closes. It should be its own phase.

**D2. Trail Supplies.** The board shows three items. The game has one option: 30
Gold for 50% more EXP and Gold.

- **Recommended:** Show the three pictures as the contents of one bundle.
  Tapping any tile selects all three. One line below the tiles shows the price
  and the effect.
- Alternative: Make three separate items. Each one needs a price and an effect
  that you decide first.

**D3. Navigation.** The board shows the navigation bar only on Camp. The other
screens have a back button.

- **Recommended:** Follow the board. Going from Journal to Character takes two
  taps instead of one.
- Alternative: Keep the bar on every main screen and drop the back buttons.

**D4. Dark mode.** The app follows the system dark mode today. The board shows
only light screens.

- **Recommended:** Keep dark mode for the cream screens, using the values in
  section 3. Scene screens look the same in both modes. **Appearance** then
  offers System, Light, and Dark.
- Alternative: Ship light only and hide the **Appearance** row.

### Decided in this plan

- **Steps sync.** The board has no sync button, and today the app syncs only when
  the player taps one. Camp will sync when it opens and when the app returns to
  the foreground, if permission is granted. Tapping the step counter also syncs.
- **Date picker.** It moves from Camp to **Journal > Activity**, which shows the
  steps for the chosen day. Camp always shows today.
- **Quest status.** An empty ring means in progress. A **Claim** button replaces
  the ring when the Quest is ready. A gold check means claimed. An expired Quest
  is dimmed and labeled. Claiming stays manual, as `quests.md` requires.
- **Quest text.** Titles change to the board text, such as "Walk 1,000 steps".
  A small reward line stays, because the player needs to know what a Quest pays.
- **Onboarding.** The board draws one page and three dots. Pages 2 and 3 use the
  board tagline. Draft copy: "Explore gentle trails." and "Grow with every step."
  **Get Started** works on every page.
- **Player name.** The app stores no display name. The profile card shows the
  account email, or "Guest".
- **Goals.** The row edits the daily step goal, which is fixed at 10,000 today.
  The goal changes only the Camp bar. It never affects rewards.
- **Typo.** The board says "paeceful". The app keeps "peaceful".
- **Level up.** The board does not show it. The result screen keeps the current
  message, placed between the chest and the reward pills.

## 3. Visual system

### Approaches considered

| Approach                                                     | Result                                            | Cost                                                  |
| ------------------------------------------------------------ | ------------------------------------------------- | ----------------------------------------------------- |
| A. Change only the Material theme                            | New colors, old layouts. Does not match the board | Small                                                 |
| **B. Shared tokens and a small component set (recommended)** | Matches the board, and text still scales          | Medium                                                |
| C. Use images for buttons and panels                         | Closest to the painted look                       | Needs an image per state, and breaks with larger text |

### Colors

The light values were sampled from the board, then adjusted where text was hard
to read. White text on the board's button measures 3.86:1 at the middle of the
gradient. Small text needs 4.5:1, so the button gradient is darker than the
board.

| Token                           | Light                  | Dark                   | Use                                          |
| ------------------------------- | ---------------------- | ---------------------- | -------------------------------------------- |
| `surface`                       | `#F8E9DF`              | `#2A1B36`              | Screen background                            |
| `panel`                         | `#FBEFE5`              | `#3A2849`              | Cards, pills, secondary buttons              |
| `ink`                           | `#4A1C5C`              | `#F6EAF8`              | Headings and values                          |
| `inkMuted`                      | `#6B4A78`              | `#C9B3D1`              | Supporting text                              |
| `primaryTop` to `primaryBottom` | `#9460AC` to `#7F4B98` | Same                   | Buttons, selected segment, bar fill          |
| `track`                         | `#E0CCC3`              | `#54406A`              | Empty part of a bar                          |
| `gold`                          | `#F4D6A9`              | Same                   | Claimed check, dividers. Never used for text |
| `danger` on `dangerPanel`       | `#B3261E` on `#FCE1DB` | `#FF9A92` on `#4A2530` | Sign Out and errors                          |

Measured contrast: white on the button is at least 4.64:1, `inkMuted` on
`surface` is 6.16:1, and `danger` on `dangerPanel` is 5.27:1. The dark text pairs
measure at least 6.44:1. White text on the sky measures about 3.1:1, so the step
counter needs a soft dark shadow or a gradient behind it.

### Type

The board uses a friendly humanist sans, and the wordmark is a picture. The app
uses Noto Sans, the closest match to the board among Alegreya Sans, Nunito Sans,
and Noto Sans. The font ships inside the app, so it works offline.

| Role                        | Size and weight |
| --------------------------- | --------------- |
| Step count                  | 48, bold        |
| Screen title, hero headline | 28, bold        |
| Main button                 | 22, bold        |
| Section label, card title   | 18, bold        |
| Body, list row              | 16, medium      |
| Supporting text             | 14, regular     |

### Sizes

These come from the board, scaled to a phone 412 dp wide. Use them as targets.

| Element                    | Size in dp             |
| -------------------------- | ---------------------- |
| Status pill                | 44 high, fully rounded |
| Camp **Adventure** button  | 322 x 80               |
| Camp navigation panel      | 393 x 103, radius 24   |
| Round back button and gear | 48 x 48                |
| Adventure scene card       | 394 x 192, radius 16   |
| Segmented control          | 48 high                |
| Reward tile                | 178 x 72               |
| Supply tile                | 113 x 91               |
| Quest row                  | 103 high               |
| Settings row               | 62 high                |

Panels are translucent cream with a 1.5 dp light border and a soft purple shadow.
They do not use a live blur, which costs frame time over a full-screen picture.

### Components

All files go in `lib/app/ui/`.

| File                     | Widget                                          | Used on                                                  |
| ------------------------ | ----------------------------------------------- | -------------------------------------------------------- |
| `cozy_button.dart`       | `CozyButton` (primary, secondary, danger)       | All screens                                              |
| `cozy_panel.dart`        | `CozyPanel`                                     | All screens                                              |
| `cozy_segmented.dart`    | `CozySegmented<T>`                              | Adventure, Journal                                       |
| `cozy_progress_bar.dart` | `CozyProgressBar`                               | Camp, In progress, Character, Journal                    |
| `cozy_header.dart`       | `CozyHeader` (back button and centered title)   | Adventure, Journal, Character, Settings                  |
| `stat_pill.dart`         | `StatPill`                                      | Camp, In progress, Result, Character                     |
| `scene_scaffold.dart`    | `SceneScaffold` (full-screen art and safe area) | Splash, Onboarding, Camp, In progress, Result, Character |
| `game_art.dart`          | `GameArt` enum and `ArtImage`                   | All screens                                              |

## 4. Artwork that arrives later

`GameArt` lists every picture with its final path and a fallback. If a file is
missing, `ArtImage` shows the fallback: the current `bg.png` for scenes, and a
Material icon for small art. When you add a file with the right name, it appears
after the next build.

Put files in `everstride-mobile/lib/assets/art/`. Deliver scenes without text,
buttons, or panels painted in. Use WebP.

| Files                                                                                                            | Size in px             | Notes                                                                                                               |
| ---------------------------------------------------------------------------------------------------------------- | ---------------------- | ------------------------------------------------------------------------------------------------------------------- |
| `scene_splash`, `scene_onboarding_1` to `_3`, `scene_camp`, `scene_exploring`, `scene_result`, `scene_character` | 1440 x 3120            | Full screen. Keep the character inside the middle 70% of the height, because shorter phones crop the top and bottom |
| `card_greenwood`                                                                                                 | 1200 x 600             | Adventure scene card                                                                                                |
| `permission_link`, `journal_book`                                                                                | 900 wide, transparent  | Centered illustrations                                                                                              |
| `avatar`                                                                                                         | 256 x 256              | Camp and Settings                                                                                                   |
| `nav_camp`, `nav_adventure`, `nav_journal`, `nav_character`                                                      | 192 x 192, transparent | Navigation                                                                                                          |
| `ic_energy`, `ic_gold`, `ic_exp`, `ic_steps`, `ic_compass`, `ic_leaf`, `ic_mountain`                             | 192 x 192, transparent | Small icons                                                                                                         |
| `supply_potion`, `supply_pouch`, `supply_riceball`                                                               | 256 x 256, transparent | Trail Supplies                                                                                                      |
| `frame_corner`, `laurel`                                                                                         | 192 x 192, transparent | Journal corners and the result headline                                                                             |

Settings row icons, arrows, and checks stay as code-drawn icons.

## 5. Rules for every PR

- Do not change reward values, costs, or the order of spend and grant.
- Widgets do not call Supabase or Health Connect directly.
- Every tap target is at least 48 x 48 dp. Every icon-only control has a label.
- Layouts work at 360 x 640 dp and at 200% text size. Content scrolls if needed.
- When the system asks for reduced motion, skip the decorative animation.
- Update the existing widget tests in the same PR as the screen they cover.
- Do not commit or push without permission for that run.

## 6. Work order

```text
PR 1 Foundation
  ├─ PR 2 Camp and navigation ─┬─ PR 4 Adventure flow
  │                            ├─ PR 5 Journal, Character, Settings ── PR 6 Goals and Appearance
  └─ PR 3 Entry screens
```

PR 3 can run beside PR 2. PR 4 and PR 5 can run beside each other. PRs 2, 4, and
5 change how the app is used, so you review them on a device before merge.

### PR 1: Foundation

**Files:** Create `lib/app/ui/*`, `lib/app/theme/cozy_colors.dart`,
`lib/app/theme/cozy_text.dart`,
`lib/assets/fonts/`, `lib/assets/art/`, and `test/app/ui/`. Change
`app_theme.dart` and `pubspec.yaml`. Copy the board into
`everstride-docs/image/ux-board.png`.

- [x] Compare the three fonts with the board, pick one, and add it with its license.
- [x] Add `CozyColors` as a `ThemeExtension` with the light and dark values.
- [x] Build the eight component files. Keep the old `AppTheme` constants until PR 5.
- [x] Unit: each text and background pair in `CozyColors` passes 4.5:1. A missing
      art file shows its fallback. `CozySegmented` reports the selected item to
      screen readers.
- [x] Live: a debug-only `/ui-kit` route shows every component in both modes.
      Compare its screenshot with the board.

### PR 2: Camp and navigation

**Files:** Replace `home_screen.dart` with `camp_screen.dart`. Change
`router.dart`, `app_shell.dart`, `steps_controller.dart`,
`health_sync_controller.dart`, and `menu_screen.dart` (header only). Update the
shell and home tests.

- [x] Replace the tabs with a plain `ShellRoute`. Camp stays at `/home`. The other
      screens, including the result and Sign In, open on top of it.
      `/menu` becomes `/settings`.
- [x] Keep `AppShell` as the wrapper that watches
      `playerCloudSyncControllerProvider`, so Cloud Backup runs on every screen.
- [x] Add a provider for today's steps, separate from the selected date.
- [x] Make `sync()` return early while a sync is running. Two syncs at once could
      credit the same steps twice.
- [x] Sync when Camp opens and when the app resumes. Do neither without permission.
- [x] Wait for the player to load before any sync. On a new install, loading
      credits the steps already stored as rewarded. A sync that finishes first
      would have the same steps credited twice.
- [x] Keep the two Health Connect states, unavailable and permission denied, as a
      panel in place of the step counter.
- [x] Add a temporary date row to Journal so that the date picker is never missing.
- [x] Unit: two `sync()` calls at once run the use case once. Resume without
      permission does not sync. Cloud sync still pushes while Journal covers Camp.
      Each navigation item opens its screen, and back returns to Camp.
- [ ] Live: add 500 debug steps, reopen the app, and see Energy rise by 5 once.

### PR 3: Entry screens

**Files:** `splash_screen.dart`, `onboarding_screen.dart`,
`permission_screen.dart`, and their tests.

- [x] Rebuild the three screens. Keep `resolveSplashDestination` and the current
      permission logic.
- [x] Permission copy: "Use step data for gameplay."
- [x] Unit: **Not now** completes onboarding and opens Camp. **Get Started** works
      from every page.
- [ ] Live: a fresh install reaches Camp through both **Continue** and **Not now**.

### PR 4: Adventure flow

**Files:** `adventure_screen.dart`, `adventure_result_screen.dart`, and
`router.dart`. Create `adventure_progress_screen.dart`. Update the Adventure tests,
`adventure-system.md`, and `DECISIONS.md`.

- [x] Rebuild the Adventure screen. Keep `_startAdventure` and its double-tap guard.
- [x] Build the supply tiles as one control. When Gold is below 30, disable it and
      say how much is needed.
- [x] After the spend succeeds, open the progress screen with the finished
      `AdventureResult`. The screen never grants anything.
- [x] The timer, **Skip**, and the back button all lead to the result once.
      Reduced motion goes straight to the result.
- [x] Rebuild the result screen. Show the Gold spent on supplies when it applies.
- [x] Unit: tapping **Skip** as the timer ends opens one result. Rapid **Begin**
      taps spend once. Hard with supplies shows 135 EXP and 54 Gold.
- [ ] Live: close the app during the progress screen and reopen it. Energy is spent
      once and the rewards are present.

### PR 5: Journal, Character, and Settings

**Files:** `journal_screen.dart`, `character_screen.dart`, `auth_screen.dart`, and
`quest_catalog.dart`. Rename `menu_screen.dart` to `settings_screen.dart`. Update
their tests and `quests.md`.

- [x] Build Journal with the Quests and Activity tabs. Move the temporary date row
      into Activity.
- [x] Build Character with the stats panel.
- [x] Build Settings with Account, Data & Sync, and About. Keep the restore or
      replace prompt, backup errors with **Retry**, and the debug tools.
- [x] Show **Sign Out** only when the player is signed in.
- [x] Remove the old `AppTheme` colors. Stop bundling the old logos that nothing
      uses. The files stay in `lib/assets/branding/`.
- [x] Unit: all four Quest states render, and a failed claim keeps its message.
      Signed-out Settings has no **Sign Out**. The restore or replace prompt appears.
- [ ] Live: claim a Quest, then sign in with an existing backup and choose Restore.

### PR 6: Goals and Appearance

**Files:** `app_database.dart` and its generated file, the app settings repository,
`main.dart`, `settings_screen.dart`, `camp_screen.dart`, and their tests.

- [x] Raise `schemaVersion` from 8 to 9. Add `dailyStepGoal` (default 10,000) and
      `themeMode` (default `system`) to `AppSettings`.
- [x] Both values stay on the device. The cloud snapshot does not change.
- [x] Goals accepts 1,000 to 50,000 in steps of 500.
- [x] Unit: upgrading from version 8 keeps the player, the linked account, and the
      onboarding flag. Saving one setting does not reset another.
- [x] Live: install the PR 5 build, play, then install this build over it. Progress
      is intact and both settings survive a restart.

## 7. Checks for every PR

- [ ] `dart format .` and `flutter analyze` report no problems.
- [ ] The related test files pass. Ask before running the full suite.
- [ ] Put an emulator screenshot of each changed screen beside its board crop.
      Check position, size, and order. Ignore the artwork.
- [ ] Repeat at 360 x 640 dp, at 200% text size, and with TalkBack.
- [ ] Performance: on the same Android phone in profile mode, record 90th
      percentile frame time on `main` first. The new screen fails above 16.7 ms.
- [ ] Update `PROGRESS.md`, `FEATURE.md`, and `development/testing.md` when a PR
      changes what they describe.

## 8. Not included

- Timed Adventures, separate supply items, and new trails
- Display names and avatar choices
- Goals that affect rewards
- Multi-device save safety (Phase 7.1)
- iOS and tablet layouts

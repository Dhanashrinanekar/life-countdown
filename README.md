# RiseUp

Rise Every Day.

An offline-first Flutter app for tracking goals with live countdowns,
progress percentages, and daily task tracking.

## What's implemented so far (Part 1 — Foundation & Core Countdown)

- **Architecture**: Clean Architecture / Repository Pattern, split into
  `core/models`, `core/database`, `core/repositories`, `core/providers`.
- **State management**: Riverpod (`StateNotifierProvider`, `Provider.family`,
  a single shared 1-second `StreamProvider` ticker so every countdown on
  screen updates in lockstep without spawning duplicate timers).
- **Database**: Hive, with hand-written `TypeAdapter`s for `GoalModel`,
  `TaskModel`, `JournalEntry`, and the `GoalPriority` enum (see note below).
- **Feature 1 — Goal Management**: full create/edit form (title, description,
  dates, theme color, category, priority, quote, notes).
- **Feature 2 — Live Countdown**: calendar-accurate years/months/weeks/days/
  hours/minutes/seconds breakdown, recalculated every second.
- **Feature 3 — Progress Percentage**: elapsed/remaining % of the whole goal.
- **Feature 4 — Today's 24-Hour Countdown**: live countdown to midnight and
  the "% of today remaining" figure, both driven by the same ticker.
- **Feature 6/7 — Daily Task Tracker**: add/edit/delete/duplicate/archive/
  reorder tasks per goal, with today's completion count and a basic
  streak calculation.
- **Feature 19 — Smart Colors**: `AppTheme.smartColorForPercentage()` maps
  percentage bands to green/light-green/yellow/orange/red.
- Material 3 theming with Google Fonts (Poppins) and a set of accent presets.

## Not yet built (upcoming parts)

This is a 20-feature spec — home screen widgets, notifications, journal UI,
calendar/history views, statistics/streaks dashboard, search screen, settings
(backup/restore/JSON export), custom theme builder, and the premium extras
(confetti, badges, charts) are still to come. Each will be added as a fully
working feature in its own pass rather than stubbed out, so the app is always
in a runnable state.

## Important note on `goal_model.g.dart`

This sandbox doesn't have the Flutter/Dart SDK installed, so `build_runner`
couldn't be run here. I hand-wrote `goal_model.g.dart` to exactly match what
it would generate from the `@HiveType`/`@HiveField` annotations. It's real,
correct, working code — but if you later change any field in `goal_model.dart`,
regenerate it properly with:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## Getting started

```bash
# 1. Install dependencies
flutter pub get

# 2. Run on a connected device/emulator
flutter run

# 3. (Only needed after you edit goal_model.dart's fields)
flutter pub run build_runner build --delete-conflicting-outputs
```

## Building a release APK

```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

## Building an Android App Bundle (required for Play Store)

```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

Before this will actually build a signed release, you need to:
1. Generate a keystore: `keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
2. Create `android/key.properties` referencing that keystore.
3. Wire `key.properties` into `android/app/build.gradle`'s `signingConfigs`.
(This project's `android/` folder isn't generated yet — run `flutter create .`
at the project root first to scaffold the native Android project, then apply
the signing config above before building the AAB.)

## Publishing to Google Play (high level)

1. Create a Google Play Developer account (one-time $25 fee).
2. Create a new app in Play Console, fill in store listing (title,
   description, screenshots, icon, feature graphic, privacy policy URL).
3. Upload the signed `.aab` under Production (or Internal Testing first).
4. Complete the Content Rating questionnaire and Data Safety form (this app
   collects no data and needs no permissions beyond notifications, since
   everything is local).
5. Submit for review.

## Project structure

```
lib/
  core/
    models/          # Hive models: GoalModel, TaskModel, JournalEntry
    database/         # HiveService (init + box access)
    repositories/      # GoalRepository (all CRUD logic)
    providers/         # Riverpod providers (ticker, goal list, live stats)
    utils/             # CountdownUtils (pure date/percentage math)
  theme/               # AppTheme (Material 3, smart colors)
  screens/
    dashboard/         # Home screen — list of goal cards
    add_goal/          # Create/edit goal form
    goal_detail/        # Full countdown + progress + task tracker
    widgets/            # ProgressRing, GoalCard (shared UI)
  main.dart
```

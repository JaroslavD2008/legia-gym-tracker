# 🏋️ Legia Gym Tracker

A personal, **offline-first** workout tracker for Android, built with Flutter.
Made for training at Legia Gym: reusable workout templates, fast set logging with
your **previous performance shown next to every exercise**, streaks based on your
own weekly schedule, progress charts, personal records and a membership
expiration countdown with reminders.

All data lives only on your phone (SQLite). No account, no internet, no ads.

<p align="center">
  <img src="docs/screenshots/dashboard.png" width="240" alt="Dashboard">
  <img src="docs/screenshots/workout.png" width="240" alt="Workout tracking">
  <img src="docs/screenshots/exercise_progress.png" width="240" alt="Exercise progress">
</p>

## Features

### ⚡ Fast workout logging
- Start a workout from a template in one tap — all exercises, sets and target reps appear automatically.
- **"Last time" panel** above each exercise shows exactly what you lifted the previous time (date, every set), regardless of which template it was done in.
- Sets are **prefilled** with last time's values; type over them or just tap ✓.
- Per-set arrows and an exercise badge show whether you **improved, maintained or decreased**.
- Add/remove/copy sets, add exercises mid-workout, skip exercises, notes per exercise.
- Everything is **saved instantly** — close the app and resume later.
- **Rest timer** starts automatically after each completed set (presets 60/90/120/180 s, ±15 s, pause, vibration and sound, notification when the app is in the background).

<p align="center">
  <img src="docs/screenshots/rest_timer.png" width="240" alt="Rest timer">
  <img src="docs/screenshots/templates.png" width="240" alt="Workout templates">
  <img src="docs/screenshots/progress.png" width="240" alt="Statistics">
</p>

### 📋 Workout templates
Push Day, Pull Day, Leg Day… create, edit, duplicate, delete and reorder exercises with drag & drop.
Each exercise has default sets, target reps, optional rest time and notes.
One tap adds starter Push / Pull / Legs / Full Body templates.

### 📚 Exercise library
74 built-in exercises grouped by muscle (chest, back, shoulders, biceps, triceps, legs, abs, forearms, cardio)
and equipment. Search, filter, and add your own exercises for the exact machines at your gym.

### 🔥 Schedule & streak
Pick your training days (e.g. Mon Push, Wed Pull, Fri Legs). **Rest days never break the streak** —
only a missed scheduled training day resets it. Calendar with completed / missed / planned days,
weekly completion and monthly consistency.

<p align="center">
  <img src="docs/screenshots/schedule.png" width="240" alt="Schedule and streak">
  <img src="docs/screenshots/charts.png" width="240" alt="Statistics charts">
  <img src="docs/screenshots/membership.png" width="240" alt="Membership tracker">
</p>

### 📈 Progress & statistics
Day / week / month / year / all-time filters: workouts, total volume, sets, reps, average duration,
workouts per week, streaks. Charts for training volume, weekly frequency, monthly activity and sets per
muscle group. Per-exercise charts of estimated 1RM, weight, volume and reps with full history.
All numbers are computed from your recorded workouts — nothing is made up.

### 🏆 Personal records, goals & achievements
Records are detected automatically. Strength is judged by **estimated 1RM** (Epley, 1–12 reps),
so a heavier set with far fewer reps isn't counted as a strength PR; *heaviest weight* is tracked separately.
Set goals (e.g. Bench Press 80 kg) and watch the progress bar fill up.

### 💳 Membership
Enter your Legia Gym membership expiration date to get a countdown, status (active / expiring soon / expired),
local reminders (default 7 days and 1 day before), one-tap renewal and the history of all periods.

### ⚙️ Settings
Dark / light theme, kg / lb, rest timer preferences, reminder time, JSON backup & restore, CSV export.

## Tech stack

| Area | Choice |
|---|---|
| UI | Flutter (Material 3), custom dark theme |
| State | Riverpod 3 |
| Database | SQLite via Drift (migrations, foreign keys, indexes, transactions) |
| Charts | fl_chart |
| Notifications | flutter_local_notifications |
| Localization | ARB files (`lib/l10n`) — English now, ready for more languages |

```
lib/
  app/            app root, bottom navigation
  core/           database, theme, notifications, utilities, providers
  features/       dashboard, workouts, templates, exercises, progress, history,
                  schedule, membership, personal_records, rest_timer, settings
                  (each with data / domain / presentation)
  shared/         reusable widgets and models
```

## Getting started

```bash
flutter pub get
dart run build_runner build   # generate Drift code
flutter run
```

Run checks:

```bash
flutter analyze
flutter test
```

The screenshots were taken with `flutter run -t tool/demo_main.dart`, which starts the app on a
temporary in-memory database filled with sample workouts. The real app (`lib/main.dart`) starts empty.

## Design notes
- Weights are stored in kg; pounds are display-only.
- Editing the schedule creates a new version effective from today, so past days are judged by the plan that was active then.
- Deleting a template keeps your workout history; exercises used in history are archived instead of deleted.
- Personal records are rebuilt from history in a transaction whenever a workout is finished, edited or deleted.
- To change the database schema, bump `schemaVersion` in `lib/core/database/app_database.dart` and add an `onUpgrade` step.

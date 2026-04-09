# PocketRant

> A private 5-minute pressure valve for daily frustrations.

You're furious at your coworker, your commute, or the printer — again. You can't say it out loud. Open PocketRant, pick your mood, type until you feel better (optional 5-minute timer), then rate how you feel after. Over time, stats reveal whether venting actually helps you — or if you're just constitutionally irritable.

---

## Features

- **Mood tracking** — log how you feel before and after each rant
- **5-minute timer** — optional countdown to keep rants focused
- **Rant history** — browse, read, and delete past entries
- **Rant stats** — total words spilled, most common mood, felt-better rate
- **Offline-first** — everything lives on-device via `shared_preferences`

---

## Tech stack

| Layer | Package | Why |
|---|---|---|
| State management | [`flutter_riverpod`](https://pub.dev/packages/flutter_riverpod) | Compile-safe providers, clean async state via `AsyncNotifier`, and trivial DI via `ProviderScope` overrides — making tests not require any mocking framework |
| Navigation | [`go_router`](https://pub.dev/packages/go_router) | Flutter-team maintained, declarative routes, deep-link ready, and supports passing typed `extra` between screens |
| Persistence | [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Zero setup, no codegen, sufficient for a flat list of JSON-serializable records; swap for Isar/Drift if query complexity grows |
| IDs | [`uuid`](https://pub.dev/packages/uuid) | RFC 4122 v4 IDs without a backend — avoids collision-prone timestamp IDs |
| Date formatting | [`intl`](https://pub.dev/packages/intl) | `DateFormat.jm()` / `DateFormat.MMMd()` handle locale-aware formatting that `DateTime.toString()` does not |

---

## Getting started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) ≥ 3.3.0
- Dart ≥ 3.3.0

### Setup

```bash
# 1. Clone the repo
git clone <repo-url> pocket_rant
cd pocket_rant

# 2. Generate platform directories (ios/, android/, web/, etc.)
flutter create . --org com.example

# 3. Install dependencies
flutter pub get
```

### Run

**1. List available devices and simulators**

```bash
flutter devices
```

If no iOS simulator appears, launch one first:

```bash
open -a Simulator                        # opens the default iOS simulator
# or pick a specific model:
xcrun simctl boot "iPhone 16 Pro"
```

**2. Run the app**

```bash
# Runs on whichever device/simulator is available
flutter run

# Target a specific platform by device ID or alias
flutter run -d chrome                    # web
flutter run -d macos                     # macOS desktop
flutter run -d <device-id>              # paste an ID from `flutter devices`
```

**Hot reload** (`r`) and **hot restart** (`R`) work in the terminal while `flutter run` is active.

### Test

Tests are pure Dart unit tests — no device or simulator needed.

| File | Covers |
|---|---|
| `test/rant_model_test.dart` | `Rant` model — word count, `feltBetter` logic, JSON round-trip |
| `test/rant_stats_test.dart` | `RantStats` — totals, percentages, most-common mood |
| `test/rants_notifier_test.dart` | `RantsNotifier` — add, delete, setMoodAfter, persistence across container restarts |

```bash
# Run all tests
flutter test

# Run a single file
flutter test test/rants_notifier_test.dart

# Run with coverage report
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

### Analyze

```bash
flutter analyze
```

---

## Project structure

```
lib/
├── main.dart               # Entry point — initializes SharedPreferences, ProviderScope
├── app.dart                # MaterialApp.router + go_router config
├── models/
│   └── rant.dart           # Rant model, Mood enum, JSON serialization
├── providers/
│   └── rants_provider.dart # AsyncNotifier, derived providers, RantStats
├── screens/
│   ├── home_screen.dart    # Rant list + stats sheet
│   ├── compose_screen.dart # Write a new rant
│   └── detail_screen.dart  # View a rant + log post-rant mood
├── widgets/
│   ├── rant_card.dart      # List item with mood indicators
│   ├── mood_selector.dart  # Chip-based mood picker
│   └── rant_timer.dart     # Self-contained countdown timer widget
└── theme/
    └── app_theme.dart      # Material 3 light + dark themes
```

---

## Architecture notes

**State** — `RantsNotifier` (an `AsyncNotifier`) is the single source of truth. It loads from `SharedPreferences` on build and persists on every mutation. Derived providers (`rantByIdProvider`, `rantStatsProvider`) are computed from it with no extra sync.

**Dependency injection** — `SharedPreferences` is injected via a `ProviderScope` override in `main()`. Tests can swap it out without touching production code.

**Navigation** — `go_router` with nested routes (`/`, `/compose`, `/rant/:id`). The detail screen accepts an `extra` boolean to trigger the post-rant mood prompt when arriving directly from compose.

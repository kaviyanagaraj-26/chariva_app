# CHARIVA — Implementation Plan

## Goal
- **Statement**: CHARIVA is an offline-first culture & heritage mobile app that celebrates Traditional Story Characters from folklore, epics and myths, built for readers, students and culture enthusiasts.
- **Outcome**: Opening CHARIVA shows a curated, searchable gallery of traditional story characters; tapping one reveals its origin, traits, moral and folk tales; users can read tales, test their knowledge with a quiz, and save favourites — all working offline, backed by a native C++ core on Android with a pure-Dart fallback on web.
- **Frontend**: Flutter (Dart), Material 3, light + dark themes, 5-item bottom navigation.
- **Backend**: C++17 native core (`Source-Code/native/chariva_core`) exposing catalog lookup, search/filter, quiz scoring and favourites serialization over `dart:ffi`, with a pure-Dart implementation of the same interface for web (where native FFI is unavailable).

## Screens
| Screen | Purpose |
|---|---|
| Home (`Characters`) | Hero banner, search bar, culture/region filter chips, responsive character grid |
| Character Detail | Emblem, culture/era metadata, traits, moral, linked tales, favourite toggle |
| Stories | Browse all folk tales by culture/character, reading time and moral |
| Tale Reader | Full story text with Indonesian-style cultural notes and moral highlight |
| Quiz | Culture & character multiple-choice quiz with instant feedback and best score |
| Favorites | Saved characters, quick access to details, offline/backend status card |
| About | Heritage note, data source, backend engine status, theme toggle |

**Bottom navigation items**: `Characters`, `Stories`, `Quiz`, `Favorites`, `About`.

## Data model & offline-first persistence
- `StoryCharacter`: `id`, `name`, `epithet`, `culture`, `region`, `era`, `category`, `summary`, `traits`, `moral`, `accent` (hex), `emblem` (icon key), `taleIds`.
- `FolkTale`: `id`, `title`, `characterId`, `culture`, `readingMinutes`, `paragraphs`, `moral`.
- `QuizQuestion`: `id`, `prompt`, `options`, `answerIndex`, `characterId`, `explanation`.
- Bundled JSON assets under `Source-Code/assets/data/` (`characters.json`, `tales.json`, `quiz.json`) — 12 characters across traditions (e.g. Ramayana, Mahabharata, Nusantara folklore, Greek, Egyptian, Norse, Japanese, African), 12 tales, 12 quiz questions.
- Favourites and quiz best score stored locally with `shared_preferences`; catalog is read-only and ships with the app, so every screen works offline.
- `CharivaBackend` abstract interface with two implementations: `NativeCharivaBackend` (C++ via `dart:ffi`, Android/desktop) and `DartCharivaBackend` (same logic in Dart, web/fallback). State is held in `AppState` (`ChangeNotifier`).

## Theme
- Material 3 (`useMaterial3: true`), seeded heritage palette: deep saffron `#B45309` / maroon `#7C2D12` with warm sand surfaces.
- Full light + dark `ColorScheme` via `ThemeData.from` / `ColorScheme.fromSeed`, adaptive surfaces, `Card` + `Chip` + `NavigationBar` components, responsive `GridView` (2 columns phone, 3–4 tablet).

## `lib/` folder structure
```
Source-Code/
  lib/
    main.dart
    app/
      chariva_app.dart
      theme.dart
    models/
      story_character.dart
      folk_tale.dart
      quiz_question.dart
    data/
      catalog_json.dart
      bundled_catalog.dart
    backend/
      chariva_backend.dart
      dart_chariva_backend.dart
      native_chariva_backend.dart
    state/
      app_state.dart
    screens/
      home_screen.dart
      character_detail_screen.dart
      stories_screen.dart
      tale_reader_screen.dart
      quiz_screen.dart
      favorites_screen.dart
      about_screen.dart
    widgets/
      character_card.dart
      hero_banner.dart
      culture_chip.dart
      section_header.dart
      empty_state.dart
      app_shell.dart
  assets/data/
    characters.json
    tales.json
    quiz.json
  native/chariva_core/
    CMakeLists.txt
    chariva_core.h
    chariva_core.cpp
    chariva_cli.cpp
    README.md
  test/
    widget_test.dart
    backend_test.dart
```

## Milestones
| Milestone | Delivers | Screenshot | Verification |
|---|---|---|---|
| M1 | Flutter project (`chariva`, `com.example.chariva`), JSON assets, models, catalog loader, M3 theme, `AppShell` with bottom nav + placeholder screens | `01-home-shell.png` | `flutter analyze`, `flutter test` |
| M2 | `AppState` + backend interface + Dart backend; Home catalog with search, culture filters and character cards | `02-character-catalog.png` | `flutter analyze`, `flutter test` |
| M3 | Character detail screen, linked tales, favourite toggle and persistence | `03-character-detail.png` | `flutter analyze`, `flutter test` |
| M4 | C++17 core (`chariva_core.h/.cpp`, CMake, CLI harness) + `dart:ffi` bridge wired into `AppState`; backend status on About | `04-cpp-backend.png` | `g++` CLI run + `flutter analyze`, `flutter test` |
| M5 | Stories list + Tale Reader screen and `Favorites` screen | `05-stories-reader.png` | `flutter analyze`, `flutter test` |
| M6 | Quiz screen (scoring, feedback, best score), About/theme toggle, polish, widget & unit tests, release builds | `06-quiz-and-about.png` | `flutter analyze`, `flutter test` |

## Verification
- At each milestone: `flutter analyze` -> 0 errors; `flutter test` -> passing.
- C++ core: compiled and executed with `g++ -std=c++17` CLI harness to verify search, filter, quiz scoring and favourites serialization.
- Web preview and screenshots: `flutter run -d chrome --web-port=8080`, real screen capture via `System.Drawing` to `assets/screenshots/NN-short-name.png`.
- Release artifacts (Step 5): `flutter build apk --release`, `flutter build appbundle --release` — **Android SDK is currently missing**, so if it remains unavailable these builds will be reported as blocked rather than fabricated.

## Risks / open questions
- **Android SDK missing** (`flutter doctor` fails Android toolchain): native FFI `.so` packaging, `flutter build apk` and `flutter build appbundle` cannot be verified in this environment unless the SDK is installed. Report plainly.
- **Chrome web preview**: FFI is unsupported on web, so the app uses `DartCharivaBackend` there; the identical `CharivaBackend` contract keeps behaviour consistent.
- **Screenshot capture** depends on an interactive desktop session with Chrome focused/maximized; if capture fails, report "screenshot not captured" rather than fabricating.
- **Keylogger** requires Visual Studio "Desktop development with C++" (currently not installed); will be reported per `PROMPT.md` Step 5.

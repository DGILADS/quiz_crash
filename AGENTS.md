# AGENTS.md — Quiz Crash

## Quick start

```bash
cd quiz_crash
flutter pub get
flutter analyze       # zero errors (warnings in tests are low-priority)
flutter test           # 85 tests, all pass
flutter run -d macos   # or chrome, android, ios, linux, windows
```

## Project structure

Single Flutter app (no monorepo). Key source layout:

```
quiz_crash/
├── lib/main.dart → core/main.dart → core/app.dart (app entrypoint)
├── lib/
│   ├── core/           # App, constants, event bus, GameContext wiring
│   ├── data/           # JSON repository + service implementations
│   ├── domain/         # Entities, contracts (interfaces), enums
│   ├── presentation/   # FlameGame subclass, overlays, screens, states, widgets
│   └── testing/        # Mock service implementations for tests
├── assets/
│   ├── audio/          # Optional .mp3 files (game runs silently without them)
│   ├── fonts/          # Orbitron (titles/HUD), Inter (body/menus), JetBrains Mono (debug)
│   └── images/         # Placeholder only — all visuals are Canvas-drawn
└── test/               # 85 tests across 5 subdirectories
```

## Architecture facts an agent would likely miss

- **State machine**: Game uses a state pattern (`presentation/states/` implementing `IGameState`). Transitions flow through `GameEventBus` (FIFO queue drained each frame), **not** direct method calls. To add a new game state, implement `IGameState` and add a case in `QuizCrashGame._processEvent()`.

- **JSON loading path is unusual**: Questions and config are loaded via `rootBundle.loadString('lib/data/...')`, **not** `assets/`. The path is `lib/data/game_config.json`, `lib/data/questions_pt.json`, `lib/data/questions_en.json`. These files are also declared under `flutter.assets` in `pubspec.yaml` — both conventions work, but the runtime path is `lib/data/...`.

- **Canvas rendering, not sprites**: Background, Earth, Meteor, Explosion, and Particles override `render(Canvas)`. No sprite images are used. Adding images means replacing Canvas primitives with Flame `SpriteComponent`.

- **Audio is entirely optional**: `AudioServiceImpl` wraps every `FlameAudio.play()` in try/catch. Missing `.mp3` files produce a debug log line — no crash, no error state. Don't waste time generating audio assets.

- **No code generation needed**: `freezed` and `json_serializable` are declared in `dev_dependencies` but the entities are hand-written. Do **not** run `build_runner`.

- **English questions array is empty**: `questions_en.json` contains `{"questions": []}`. The game falls to `ErrorState` if the locale is `en`. Add questions there to enable English.

## Commands

| What | Command |
|---|---|
| Install deps | `flutter pub get` |
| Static analysis | `flutter analyze` |
| All tests | `flutter test` |
| Single test file | `flutter test test/path/to/file_test.dart` |
| Run (any platform) | `flutter run` |
| Run (specific) | `flutter run -d macos` / `-d chrome` / `-d android` |
| Build APK | `flutter build apk` |
| Build macOS | `flutter build macos` |
| Build web | `flutter build web` |

## Test conventions

- Tests are grouped by layer: `test/core/`, `test/data/`, `test/edge_cases/`, `test/integration/`, `test/presentation/`
- Mocks live in `lib/testing/` — hand-written stubs, no mockito/mocktail
- Integration tests (`test/integration/`) simulate full game flow via `GameEventBus` — no widget tree required
- Edge case tests cover: dt clamping, empty pools, invalid phase configs, streak capping, pause/resume timer freeze
- No tests require a physical device or external service

## Game config

`lib/data/game_config.json` controls all tuning:
- 5 phases with increasing meteor speed, decreasing time
- Score formula: `(basePoints + timeBonus + streakBonus) × multiplier`
- Wrong answer penalty: time loss (−3s) + net correct penalty (−0.5)
- Debounce: answer tap (300ms), pause button (500ms)

## Ownership

| Directory | Purpose |
|---|---|
| `domain/` | Pure Dart — no Flutter dependency. Entities, enums, abstract contracts. |
| `data/` | Implements domain contracts. JSON parsing, TimerService, ScoreService, DifficultyService, AudioService. |
| `presentation/game/components/` | Flame `PositionComponent` subclasses for game visuals |
| `presentation/states/` | Game state machine (IGameState interface) |
| `presentation/overlays/` | Flutter widgets rendered on top of the Flame game |
| `core/` | Wiring: app entry, event bus, GameContext (dependency container) |

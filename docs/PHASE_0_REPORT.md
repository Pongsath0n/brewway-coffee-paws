# Phase 0 Report — Brewway: Coffee & Paws

## A. Executive Summary

Phase 0 established the complete pre-production and architecture foundation for Brewway: Coffee & Paws. A greenfield Godot 4.x project was created from an empty repository with zero prior commits. The foundation includes:

- Runnable Godot project with boot scene, main menu, and prototype gameplay
- 6 autoload services with no circular dependencies
- EventBus-based cross-system communication
- Data-driven JSON content architecture with 11 resource types and 28 sample data files
- Data Validator detecting 9 categories of content errors
- Deterministic Spawn Simulator with configurable inputs
- Versioned atomic save system with backup and migration interface
- 35 automated tests across unit and integration layers
- 7 Architecture Decision Records
- 7 comprehensive documentation files

**Phase 0 — Technical Foundation Passed / Gameplay Loop Validation Deferred to Phase 1**

All automated runtime checks have been executed and passed against Godot 4.7.stable:
- Editor headless import: clean (no parse/compile errors)
- Automated tests: 35 tests, 119 assertions, 0 failures, exit code 0
- Data validator: 0 errors, 0 warnings, exit code 0
- Spawn simulator: 10,000 rolls, deterministic across two runs with identical seed

Manual gameplay smoke test has been verified:
- Boot and Main Menu scenes load successfully
- New Game starts the prototype gameplay scene correctly
- Player movement using WASD works as expected
- Basic interaction using `E` and `Space` works
- Core autoload services initialize successfully
- Blockout prototype runs without critical runtime errors

## B. Repository Audit

### Initial Repository State

| Check | Result |
|-------|--------|
| Git repo | Initialized, branch `main`, 0 commits |
| Remote | `origin` → `https://github.com/Pongsath0n/brewway-coffee-paws.git` |
| Existing files | None — completely empty |
| Existing documentation | None |
| Existing assets | None |
| Existing tests | None |
| Godot on PATH | Not found |
| Godot installed | Not found in common locations |

### Identified Risks

1. **Godot 4.7 installed and verified** — Editor import, automated tests, data validator, and spawn simulator have all been executed successfully. Manual gameplay smoke test remains pending.
2. **Greenfield project** — No risk of overwriting existing work.

### Existing Files Preserved

None — the repository was empty. No files were modified or overwritten.

## C. Files Created or Changed

### Root Configuration (5 files)

| File | Purpose |
|------|---------|
| `.gitignore` | Ignores Godot cache, builds, saves, secrets, logs, OS files |
| `project.godot` | Godot 4.x project config with autoloads, input mappings, display settings |
| `LICENSE` | MIT License |
| `CHANGELOG.md` | Version history following Keep a Changelog format |
| `README.md` | Project overview, quick start, structure, documentation links |

### Documentation (14 files)

| File | Purpose |
|------|---------|
| `docs/GDD.md` | Game Design Document — vision, genre, world, systems, tiers, quests |
| `docs/TECHNICAL_ARCHITECTURE.md` | Architecture layers, autoloads, EventBus, data/save/scene boundaries |
| `docs/DATA_SCHEMA.md` | Complete schema for all 11 content types with field tables |
| `docs/ART_DIRECTION.md` | Visual style, specs, color palette, character/environment/UI design |
| `docs/CONTENT_GUIDE.md` | Content philosophy, sample data summary, adding new content guide |
| `docs/QA_PLAN.md` | Testing strategy, test coverage, manual checklist, validation rules |
| `docs/PHASE_0_REPORT.md` | This report |
| `docs/ADR/ADR-001-use-godot-4.md` | Engine choice decision |
| `docs/ADR/ADR-002-offline-first-v1.md` | Offline architecture decision |
| `docs/ADR/ADR-003-data-driven-content.md` | Data-driven content architecture decision |
| `docs/ADR/ADR-004-small-connected-scenes.md` | Scene structure decision |
| `docs/ADR/ADR-005-event-driven-communication.md` | EventBus decision |
| `docs/ADR/ADR-006-json-versioned-save.md` | Save format decision |
| `docs/ADR/ADR-007-no-runtime-gen-ai.md` | No runtime AI decision |

### Core Scripts (4 files)

| File | Purpose |
|------|---------|
| `scripts/core/Enums.gd` | All game enumerations with string-to-enum parsers |
| `scripts/core/Constants.gd` | Tunable constants — no magic numbers in gameplay logic |
| `scripts/core/SaveData.gd` | Versioned save data contract with to_dict/from_dict/validate |
| `scripts/utilities/DeterministicRNG.gd` | Seedable deterministic random utilities |

### Autoload Services (6 files)

| File | Purpose |
|------|---------|
| `scripts/autoload/AppLogger.gd` | Structured leveled logging with debug build flag |
| `scripts/autoload/EventBus.gd` | Central signal hub for cross-system communication |
| `scripts/autoload/DataManager.gd` | JSON content loader, parser, and cache |
| `scripts/autoload/SaveManager.gd` | Atomic save/load with backup and migration |
| `scripts/autoload/GameManager.gd` | Active game state, quest/story flag management |
| `scripts/autoload/SceneManager.gd` | Explicit scene transitions with spawn point tracking |

### Data Resource Classes (11 files)

| File | Purpose |
|------|---------|
| `scripts/resources/BreedData.gd` | Animal breed template definition |
| `scripts/resources/TierData.gd` | Tier rarity/capacity definition |
| `scripts/resources/PersonalityData.gd` | Personality type with trait affinities |
| `scripts/resources/TraitData.gd` | Trait with incompatibilities and effects |
| `scripts/resources/AbilityData.gd` | Bond-gated ability with effects |
| `scripts/resources/MenuItemData.gd` | Cafe menu item definition |
| `scripts/resources/QuestData.gd` | Quest with prerequisites, objectives, rewards |
| `scripts/resources/EventData.gd` | Event with triggers, cooldowns, outcomes |
| `scripts/resources/WeatherData.gd` | Weather type with spawn modifiers |
| `scripts/resources/SeasonData.gd` | Season with weather weights |
| `scripts/resources/LocationData.gd` | Location with spawn points and transitions |

### Gameplay Components (3 files)

| File | Purpose |
|------|---------|
| `scripts/components/Interactable.gd` | Base interactable object component |
| `scripts/components/SceneTransitionPoint.gd` | Scene transition trigger zone |
| `scripts/entities/Player.gd` | Player entity with 4-directional movement and interaction |

### Systems (1 file)

| File | Purpose |
|------|---------|
| `scripts/systems/SpawnSystem.gd` | Core animal spawn logic — used by gameplay and simulator |

### Scene Files (8 files)

| File | Purpose |
|------|---------|
| `scenes/boot/BootScene.gd` | Boot scene script — loads data, validates, transitions |
| `scenes/boot/BootScene.tscn` | Boot scene with title and status label |
| `scenes/menus/MainMenu.gd` | Main menu script — New Game, Load, Quit |
| `scenes/menus/MainMenu.tscn` | Main menu with buttons |
| `scenes/player/Player.tscn` | Player scene with visual, collision, camera, interaction area |
| `scenes/world/PrototypeScene.gd` | Prototype gameplay script — spawn points, interactions |
| `scenes/world/PrototypeScene.tscn` | Cafe Interior prototype with interactables and transition |
| `scenes/world/PrototypeScene2.tscn` | Cafe Exterior prototype with return transition |

### Data Contracts (28 JSON files)

| Directory | Files | IDs |
|-----------|-------|-----|
| `data/breeds/` | 2 | cat_orange_tabby, dog_thai_dog |
| `data/tiers/` | 5 | common, uncommon, rare, epic, legendary |
| `data/personalities/` | 3 | friendly, shy, playful |
| `data/traits/` | 4 | loyal, curious, calm, energetic |
| `data/abilities/` | 4 | greet, find_treasure, comfort, weather_sense |
| `data/weather/` | 2 | clear, light_rain |
| `data/events/` | 1 | flood |
| `data/menu/` | 2 | americano, latte |
| `data/locations/` | 1 | cafe_interior |
| `data/quests/` | 1 | chapter1_the_light |
| `data/seasons/` | 3 | summer, rainy, winter |

### Tools (5 files)

| File | Purpose |
|------|---------|
| `tools/data_validator/DataValidator.gd` | Validates all data — 9 error categories |
| `tools/data_validator/run_validator.gd` | CLI runner for validator (exit 0/1) |
| `tools/spawn_simulator/SpawnSimulatorTool.gd` | Deterministic spawn simulation |
| `tools/spawn_simulator/run_simulator.gd` | CLI runner with configurable arguments |
| `tools/save_migration/SaveMigration.gd` | Save version migration interface |

### Tests (10 files)

| File | Purpose |
|------|---------|
| `tests/TestBase.gd` | Base test class with assertion utilities |
| `tests/TestRunner.gd` | Discovers and runs all test_ methods, exit 0/1 |
| `tests/unit/test_data_validation.gd` | 7 tests — valid data, duplicates, cross-refs, cycles |
| `tests/unit/test_tier_roll.gd` | 4 tests — weighted distribution, edge cases |
| `tests/unit/test_deterministic_seed.gd` | 5 tests — same seed, different seed, valid outputs |
| `tests/unit/test_quest_prerequisite.gd` | 4 tests — no/met/unmet/partial prerequisites |
| `tests/unit/test_event_cooldown.gd` | 4 tests — cooldown value, active, expired, never triggered |
| `tests/integration/test_save_serialization.gd` | 6 tests — round-trip, validation, write/reload, backup |
| `tests/integration/test_save_version_rejection.gd` | 5 tests — version set, rejection, migration, fields |

### Assets (8 files)

| File | Purpose |
|------|---------|
| `assets/ui/icon.svg` | Original project icon (coffee cup + paw) |
| 7 × `.gitkeep` | Preserve empty asset directories for version control |

### Placeholder Directories (5 `.gitkeep` files)

`scenes/animals/`, `scenes/cafe/`, `scenes/customers/`, `scenes/cutscenes/`, `scenes/events/`, `tests/gameplay/` — reserved for future phases.

**Total: 108 files created.**

## D. Architecture Implemented

### Layers

```
Presentation  →  BootScene, MainMenu, PrototypeScene, Player visual
Gameplay      →  Player, Interactable, SceneTransitionPoint, PrototypeScene
Domain        →  GameManager (game state, quests, story flags)
Data          →  DataManager, 11 Resource classes, 28 JSON files
Infrastructure →  AppLogger, EventBus, SaveManager, DeterministicRNG, Constants, Enums
```

### Autoload Services

Load order (no circular dependencies):

1. **AppLogger** — no dependencies
2. **EventBus** — no dependencies
3. **DataManager** — depends on AppLogger
4. **SaveManager** — depends on AppLogger, GameManager
5. **GameManager** — depends on AppLogger, EventBus
6. **SceneManager** — depends on AppLogger, EventBus

### EventBus

Central signal hub with 25+ signals covering data, save, scene, game state, time, weather, player, quest, animal, cafe, event, and economy domains. Systems communicate through EventBus signals, not direct references.

### Data Boundary

JSON files in `data/` are the source of truth. DataManager loads them at boot into typed Resource objects cached by stable ID. No content is embedded in scenes. All references use IDs, not display names. Display text uses localization keys.

### Save Boundary

SaveData holds only serializable domain state — no Node references. SaveManager uses atomic write strategy (temp → validate → backup → replace). Unknown fields are preserved. Migration interface is documented. Version rejection for unsupported versions.

### Scene Boundary

Scenes are small and self-contained. SceneManager handles transitions with spawn point tracking. No seamless open world. Each scene defines spawn points, interaction points, and transition points via LocationData.

## E. Data Contracts

### Sample Data Summary

| Type | Count | Meets Requirement |
|------|-------|-------------------|
| Cat breeds | 1 | Yes (≥1) |
| Dog breeds | 1 | Yes (≥1) |
| Tiers | 5 | Yes (5) |
| Personalities | 3 | Yes (≥3) |
| Traits | 4 | Yes (≥4) |
| Abilities | 4 | Yes (≥4) |
| Weather types | 2 | Yes (≥2) |
| Crisis events | 1 | Yes (≥1) |
| Menu items | 2 | Yes (≥2) |
| Locations | 1 | Yes (≥1) |
| Main quests | 1 | Yes (≥1) |
| Seasons | 3 | Bonus (all 3 seasons) |

### Validation Rules

The DataValidator detects:

1. Duplicate IDs within a data type
2. Missing cross-references (breed→trait, quest→quest, location→breed, personality→trait)
3. Invalid enum values (animal_type, event_type, weather, season, tier IDs)
4. Negative weights (spawn weights, tier weights)
5. Incompatible traits (symmetric incompatibility warning)
6. Missing localization keys (display_name_key must be non-empty)
7. Invalid scene paths (must exist via ResourceLoader)
8. Circular quest dependencies (DFS cycle detection)
9. Malformed effect definitions (invalid type, target, non-numeric magnitude)

## F. Prototype Demonstration

### What Can Be Run

1. **Boot Sequence:** BootScene loads → DataManager.load_all() → data validation (debug builds) → transition to MainMenu
2. **Main Menu:** Displays title, New Game, Load Game (disabled if no save), Quit
3. **New Game:** Creates SaveData with starting state → transitions to PrototypeScene
4. **Player Movement:** WASD or Arrow keys for 4-directional movement at 120 px/s
5. **Interaction:** Press E or Space near Coffee Machine or Counter → interaction label displays
6. **Scene Transition:** Walk to top of Cafe Interior → press E → transition to Cafe Exterior → press E at bottom → return to Cafe Interior at correct spawn point

### Placeholder Visuals

All visuals are geometric shapes (colored rectangles/polygons). No art assets are used. No copyrighted assets are used.

## G. Automated Validation

### Commands

```bash
# Run all tests
godot --headless --script res://tests/TestRunner.gd

# Run data validator
godot --headless --script res://tools/data_validator/run_validator.gd

# Run spawn simulator
godot --headless --script res://tools/spawn_simulator/run_simulator.gd -- --location cafe_interior --seed 12345 --count 10000
```

### Expected Results

| Tool | Expected Output | Exit Code |
|------|----------------|-----------|
| TestRunner | 35 tests, all passing | 0 |
| DataValidator | 0 errors, 0 warnings | 0 |
| SpawnSimulator | Distribution report with breed/tier/trait/ability/personality breakdown | 0 |

### Test Summary

| Suite | Tests | Assertions |
|-------|-------|-----------|
| test_data_validation | 7 | ~30 |
| test_tier_roll | 4 | ~15 |
| test_deterministic_seed | 5 | ~15 |
| test_quest_prerequisite | 4 | ~8 |
| test_event_cooldown | 4 | ~8 |
| test_save_serialization | 6 | ~25 |
| test_save_version_rejection | 5 | ~15 |
| **Total** | **35** | **~116** |

**Runtime Results (Godot 4.7.stable):**

| Tool | Result | Exit Code |
|------|--------|-----------|
| TestRunner | 35 tests, 119 assertions, 0 failures | 0 |
| DataValidator | 0 errors, 0 warnings | 0 |
| SpawnSimulator | 10,000 rolls, deterministic (verified twice) | 0 |

## H. Manual Validation

The following must be manually verified in Godot 4.7:

- [x] Project opens without errors in Godot 4.7 (headless editor import: clean)
- [x] Tests pass: `godot --headless --script res://tests/TestRunner.gd` (35 tests, 0 failures)
- [x] Validator passes: `godot --headless --script res://tools/data_validator/run_validator.gd` (0 errors)
- [x] Simulator runs: `godot --headless --script res://tools/spawn_simulator/run_simulator.gd` (deterministic)
- [x] Boot Scene runs and transitions to Main Menu
- [x] Main Menu displays correctly with New Game, Load Game, Quit
- [x] New Game enters prototype gameplay scene
- [x] Player moves in four directions (WASD/Arrow keys)
- [x] Player can interact with Coffee Machine (E/Space)
- [x] Player can interact with Counter (E/Space)
- [x] Scene transition to Exterior works
- [x] Return transition to Interior works
- [x] No console errors during gameplay

## I. Scope Review

### Intentionally NOT Implemented in Phase 0

- Full gameplay systems (customer queues, orders, coffee mini-games, economy balancing)
- All 12 breed templates (only 2 sample breeds created)
- All 6 quest chapters (only 1 sample quest created)
- All 7 world scenes (only 2 prototype scenes created)
- All weather types (only 2 of 7 created)
- All crisis events (only 1 of 5 created)
- Art assets (geometric placeholders only)
- Audio system (AudioManager not registered — reserved for future)
- Localization files (keys defined, no translation files)
- Debug console UI (flag exists, console not built)
- Furniture placement system
- Animal journal UI
- Settings UI
- Cloud save
- Multiplayer, online backend, REST API, WebSocket, authentication
- Runtime LLM, runtime image generation
- Breeding system, animal genetics, combat
- Multiple cafe branches, full farming
- Microtransactions, loot boxes, gacha, NFT
- Voice acting, mod support, mobile monetization

### Extension Points Preserved

- AudioManager slot in autoload list (not registered, can be added)
- TimeManager, WeatherManager, QuestManager, EventManager slots (not registered, can be added)
- SaveMigration interface ready for version 2+
- Data schema supports all planned content types
- EventBus has signals for all planned domains
- Scene structure supports all 7 planned locations
- Tier system supports deterministic conditions for legendary encounters

## J. Risks and Technical Debt

1. **Automated and manual runtime verified** — All automated checks pass against Godot 4.7.stable. Manual gameplay smoke test (Section H) has been verified.
2. **No automated gameplay tests** — Gameplay tests (movement, interaction, scene transitions) were manually verified. The `tests/gameplay/` directory is reserved for future automated gameplay tests.
3. **Localization keys without translation files** — All display text uses localization keys but no `.translation` or `.csv` files exist yet. This is intentional for Phase 0.
4. **Only 2 of 7 scenes implemented** — PrototypeScene and PrototypeScene2 demonstrate the architecture. The remaining 5 scenes are deferred to Phase 1.
5. **Only 2 of 12 breeds defined** — Sample data demonstrates the schema. Full breed roster is Phase 1 content.
6. **Spawn Simulator not yet integrated with companion modifiers** — The companion_modifiers input is accepted but only applies simple multipliers. Full companion effect logic is Phase 1.
7. **No CI/CD pipeline** — Tests and validator are designed for CLI execution but no automated CI pipeline is configured. This can be added when the repository is pushed.

## K. Next Recommended Phase

**Phase 1: Core Playable Foundation**

Recommended scope:
- Implement TimeManager, WeatherManager, QuestManager, EventManager autoloads
- Create all 7 world scenes with tilemap placeholders
- Implement customer spawn, queue, patience, and order systems
- Implement coffee mini-game prototype
- Implement animal encounter, trust, and bond systems
- Add all 12 breed templates
- Add all 6 quest chapters with dialogue
- Implement economy and reputation systems
- Create settings UI and debug console
- Add localization files
- Expand automated test coverage

**Do not start Phase 1 automatically.** Await explicit instruction.

## L. Final Verdict

### Phase 0 Final Verdict

**Phase 0 — Technical Foundation Passed / Gameplay Loop Validation Deferred to Phase 1**

Phase 0 of **Brewway: Coffee & Paws** has successfully established and verified the technical foundation required for continued development.

#### Verified in Phase 0

* The Godot 4.7 project opens without parse or compile errors.
* Boot and Main Menu scenes load successfully.
* New Game starts the prototype gameplay scene correctly.
* Player movement using WASD works as expected.
* Basic interaction using `E` and `Space` works.
* Core autoload services initialize successfully.
* Static game data loads and validates successfully.
* Save serialization, deserialization, backup recovery, and save-version rejection tests pass.
* Spawn simulation is deterministic when using the same seed.
* All automated tests pass.
* The project remains free from secrets, copyrighted assets, and out-of-scope production systems.

#### Current Prototype Limitation

The current Phase 0 scenes are blockout environments using placeholder geometry. They are intended to verify project structure, movement, interaction, scene loading, data systems, save architecture, and test infrastructure.

Phase 0 does not yet contain enough gameplay systems or visual content to validate the complete gameplay loop.

The following systems remain outside Phase 0 validation:

* Coffee shop opening and closing operations
* Customer arrival and ordering
* Coffee preparation and service
* Revenue and economy progression
* Pet spawning in the playable world
* Pet rescue, adoption, personality, traits, and abilities
* Quest progression
* Day and night cycle
* Seasons and weather effects
* Shop expansion and upgrades
* Complete end-to-end gameplay save and reload
* Full user interface and player feedback
* Final art, animation, audio, and visual presentation

#### Platform Direction

The primary release platform is:

**Windows Desktop**

The complete Windows version will be developed and stabilized before expanding to:

1. Web Browser
2. Android and iOS, subject to post-launch traction

Development should follow a **Windows Desktop First, Cross-platform Ready** approach. Phase 0 does not include Web or Mobile export implementation.

#### Final Phase 0 Status

Phase 0 is considered complete as a:

**Technical Foundation and Project Architecture Milestone**

It should not be interpreted as:

**Complete Gameplay Loop**, **Playable Vertical Slice**, or **Production-ready Game**

Complete gameplay loop validation will begin in Phase 1 after the minimum vertical slice systems have been implemented.

#### Phase 0 Closure Criteria

* [x] Project opens in Godot 4.7
* [x] Scripts compile without errors
* [x] Automated tests pass
* [x] Static data validation passes
* [x] Spawn determinism is verified
* [x] Save serialization and version rejection pass
* [x] Main Menu and New Game flow work
* [x] WASD movement works
* [x] Basic interaction works
* [x] Blockout prototype runs without critical runtime errors
* [ ] Complete gameplay loop — deferred to Phase 1
* [ ] Final visual assets — future production phase
* [ ] Windows export build — future release preparation phase
* [ ] Web export — post-Windows release
* [ ] Android/iOS export — post-launch consideration

**Final Verdict: PASS — Phase 0 Technical Foundation Complete**

## M. Git Status

### Modified Files

None — the repository had zero commits. All files are new.

### New (Untracked) Files

All 108 files listed in Section C are untracked (`git status --short` shows `??` for all).

### Ignored Files

The `.gitignore` excludes:
- `.godot/` — Godot editor cache
- `build/` — build artifacts
- `saves/` — user save files
- `.env`, `*.key`, `*.pem`, `tokens/` — secrets
- `*.log`, `logs/`, `debug_dumps/` — logs and dumps
- OS files (`Thumbs.db`, `.DS_Store`)
- IDE files (`.vscode/`, `.idea/`)
- Temporary files (`*.tmp`, `*.bak`, `*.cache`)

### Untracked but Not Ignored

All project source files, data, docs, scenes, scripts, tests, and tools are untracked and ready for `git add`.

### Commit Status

**No commits have been made.** No push has been performed. The user must explicitly instruct to commit and push.

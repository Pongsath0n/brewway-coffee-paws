# Technical Architecture — Brewway: Coffee & Paws

## 1. Engine

Godot 4.x (targeting 4.3+). Renderer: GL Compatibility (for broad compatibility and pixel art rendering).

## 2. Architecture Layers

```
Presentation  →  UI scenes, visual effects, camera
Gameplay      →  Player, interactables, scene transitions, cafe operations
Domain        →  Game state, quest logic, event logic, animal logic
Data          →  DataManager, JSON content, resource classes
Infrastructure →  SaveManager, AppLogger, EventBus, deterministic RNG
```

Each layer depends only on the layer below it. Circular dependencies are prohibited.

## 3. Autoload Services

Registered in `project.godot` in dependency order:

| Service | File | Responsibility |
|---------|------|---------------|
| AppLogger | `scripts/autoload/AppLogger.gd` | Structured leveled logging with debug build flag |
| EventBus | `scripts/autoload/EventBus.gd` | Central signal hub for cross-system communication |
| DataManager | `scripts/autoload/DataManager.gd` | Loads, validates, and caches JSON content data |
| SaveManager | `scripts/autoload/SaveManager.gd` | Versioned atomic save/load with backup and migration |
| GameManager | `scripts/autoload/GameManager.gd` | Holds active SaveData, game mode, quest/story state |
| SceneManager | `scripts/autoload/SceneManager.gd` | Explicit scene transitions with spawn point tracking |

**Load order:** AppLogger → EventBus → DataManager → SaveManager → GameManager → SceneManager

No circular dependencies exist in this ordering. Each manager has a clearly documented responsibility. No single manager owns every system.

## 4. EventBus

The EventBus is the primary mechanism for cross-system communication. Systems emit and listen to signals on the EventBus rather than holding direct references to each other.

Signal naming convention: `<domain>_<action>` (e.g., `data_loaded`, `save_completed`, `scene_changed`).

See `scripts/autoload/EventBus.gd` for the full signal list.

## 5. Data Architecture

Content is stored as JSON files in `data/` subdirectories. Each JSON file is parsed into a typed Resource class via a `from_dict()` static method.

**Data boundary:** JSON is the source of truth for content. Resources are runtime representations. No content is embedded in gameplay scenes.

| Data Type | Directory | Resource Class |
|-----------|-----------|---------------|
| Breeds | `data/breeds/` | `BreedData` |
| Tiers | `data/tiers/` | `TierData` |
| Personalities | `data/personalities/` | `PersonalityData` |
| Traits | `data/traits/` | `TraitData` |
| Abilities | `data/abilities/` | `AbilityData` |
| Menu Items | `data/menu/` | `MenuItemData` |
| Quests | `data/quests/` | `QuestData` |
| Events | `data/events/` | `EventData` |
| Weather | `data/weather/` | `WeatherData` |
| Seasons | `data/seasons/` | `SeasonData` |
| Locations | `data/locations/` | `LocationData` |

All references use stable IDs, not display names. Display text uses localization keys (e.g., `breed.cat_orange_tabby.name`).

## 6. Save Architecture

### Save Contract

```
save_version: int
game_version: String
slot_id: String
timestamp: String
world_state: { current_scene, current_day, current_time_phase, current_season, current_weather }
cafe_state: { cafe_level, cafe_reputation, money, cat_reputation, dog_reputation }
animal_instances: Array
quest_runtime: { quest_status, story_flags }
event_runtime: { event_cooldowns, event_history }
journal: { discovered, entries }
settings: Dictionary
```

### Atomic Save Strategy

1. Serialize to temporary file (`.tmp`)
2. Validate serialized data
3. Preserve backup of existing primary (`.bak`)
4. Replace primary with temp

Invalid save data does NOT overwrite a valid backup. Unknown fields are preserved, not silently discarded.

### Migration Interface

`tools/save_migration/SaveMigration.gd` provides a documented migration interface. Only version 1 exists currently. Future versions will add migration functions.

## 7. Scene Architecture

Scenes are small and connected through explicit transitions. No seamless open world.

| Scene | File | Purpose |
|-------|------|---------|
| Boot | `scenes/boot/BootScene.tscn` | Loads data, validates, transitions to menu |
| Main Menu | `scenes/menus/MainMenu.tscn` | New Game, Load Game, Quit |
| Prototype (Interior) | `scenes/world/PrototypeScene.tscn` | Player movement, interaction, transition demo |
| Prototype (Exterior) | `scenes/world/PrototypeScene2.tscn` | Scene transition target |
| Player | `scenes/player/Player.tscn` | Player entity with movement and interaction |

Scene transitions go through `SceneManager.change_scene()` which tracks the pending spawn point so the destination scene can position the player correctly.

## 8. Deterministic RNG

`scripts/utilities/DeterministicRNG.gd` wraps Godot's `RandomNumberGenerator` to provide seedable, reproducible random utilities. All gameplay-affecting randomness goes through this class. The Spawn Simulator uses it to produce deterministic results.

## 9. Coding Standards

- Typed GDScript where practical
- Clear names, no hidden global state, no magic numbers
- Constants or data definitions for tunable values
- Comments explain why, not obvious syntax
- One responsibility per class
- No hardcoded display strings in domain logic — use localization keys
- Explicit error handling, structured logging
- Deterministic random utilities
- No silent exceptions or validation failures
- Composition over deep inheritance

## 10. Debug Build Flag

`AppLogger.is_debug()` returns `OS.is_debug_build()`. Debug builds log at DEBUG level; release builds log at INFO level. The `debug_toggle` input action is reserved for debug console activation in future phases.

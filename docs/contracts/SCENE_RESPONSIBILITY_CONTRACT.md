# Scene Responsibility Contract — Phase 1

## Purpose

Defines the responsibility, inputs, outputs, owned state, and lifecycle for each Phase 1 scene. Establishes clear boundaries between scenes and prevents state leakage.

## Current Phase 0 Scenes

| Scene | Path | Script | Status |
|-------|------|--------|--------|
| Boot Scene | `res://scenes/boot/BootScene.tscn` | `scenes/boot/BootScene.gd` | Functional |
| Main Menu | `res://scenes/menus/MainMenu.tscn` | `scenes/menus/MainMenu.gd` | Functional |
| Player | `res://scenes/player/Player.tscn` | `scripts/entities/Player.gd` | Functional (embedded in PrototypeScene) |
| Prototype Interior | `res://scenes/world/PrototypeScene.tscn` | `scenes/world/PrototypeScene.gd` | Functional |
| Prototype Exterior | `res://scenes/world/PrototypeScene2.tscn` | (inherits PrototypeScene.gd) | Functional |
| SceneManager (autoload) | `scripts/autoload/SceneManager.gd` | Autoload singleton | Functional (Phase 1B deferred-mode contract enforced) |

## Proposed Phase 1 Scene Structure

No file reorganization during Phase 1A. The following migration plan is proposed for Phase 1B+:

```
scenes/
├── boot/
│   └── BootScene.tscn              (existing, keep)
├── menus/
│   ├── MainMenu.tscn               (existing, keep)
│   └── IntroOverlay.tscn           (new, Phase 1B)
├── world/
│   ├── CafeInterior.tscn           (rename from PrototypeScene.tscn, Phase 1B)
│   └── CafeExterior.tscn           (rename from PrototypeScene2.tscn, Phase 1B)
├── actors/
│   ├── player/
│   │   └── Player.tscn             (existing, keep)
│   ├── customers/
│   │   └── Customer.tscn           (new, Phase 1D)
│   └── pets/
│       └── Pet.tscn                (new, Phase 1G)
├── gameplay/
│   ├── CoffeeStation.tscn          (new, Phase 1E — embedded in CafeInterior)
│   ├── DeliveryCounter.tscn        (new, Phase 1F — embedded in CafeInterior)
│   └── ShopController.tscn         (new, Phase 1C — embedded in CafeInterior)
└── ui/
    ├── OrderPanel.tscn             (new, Phase 1D)
    ├── InteractionPrompt.tscn      (new, Phase 1B)
    └── DaySummary.tscn             (new, Phase 1I)
```

## Scene Contracts

### Boot Scene

| Field | Value |
|-------|-------|
| Purpose | Entry point. Loads all data resources, validates in debug, transitions to Main Menu. |
| Path | `res://scenes/boot/BootScene.tscn` |
| Inputs | None |
| Outputs | DataManager populated, transition to MainMenu |
| Required child nodes | StatusLabel (Label, optional) |
| Owned state | None (delegates to autoloads) |
| External dependencies | DataManager, DataValidator, SceneManager, AppLogger |
| Signals emitted | None directly (DataManager emits data_loaded) |
| Save responsibility | None |
| Lifecycle | Load -> DataManager.load_all() -> validate (debug) -> SceneManager.change_scene(MAIN_MENU) -> unload |

### Main Menu

| Field | Value |
|-------|-------|
| Purpose | Player entry point for New Game, Load Game, Quit. |
| Path | `res://scenes/menus/MainMenu.tscn` |
| Inputs | Button presses (New Game, Load Game, Quit) |
| Outputs | GameManager.start_new_game() or GameManager.load_game(), scene transition |
| Required child nodes | VBoxContainer, NewGameButton, LoadGameButton, QuitButton, StatusLabel |
| Owned state | None |
| External dependencies | GameManager, SaveManager, SceneManager, AppLogger |
| Signals emitted | None directly (GameManager emits game_mode_changed) |
| Save responsibility | None |
| Lifecycle | Load -> set game_mode(MENU) -> enable/disable Load button -> await input -> transition -> unload |

### Intro Scene / Intro Overlay

| Field | Value |
|-------|-------|
| Purpose | Brief narrative intro before entering the cafe for the first time. |
| Path | `res://scenes/menus/IntroOverlay.tscn` (new, Phase 1B) |
| Inputs | Player input to advance/skip |
| Outputs | Scene transition to CafeInterior, story_flag "intro_completed" set |
| Required child nodes | RichTextLabel, TextureRect (background), SkipButton |
| Owned state | intro_step (session-only) |
| External dependencies | GameManager (story flags), SceneManager |
| Signals emitted | None |
| Save responsibility | Sets story_flag "intro_completed" via GameManager.set_story_flag() |
| Lifecycle | Load -> display text -> await input -> set flag -> transition to CafeInterior -> unload |

### Cafe Interior

| Field | Value |
|-------|-------|
| Purpose | Primary gameplay scene. Contains player, shop controls, coffee station, delivery counter, customers. |
| Path | `res://scenes/world/CafeInterior.tscn` (renamed from PrototypeScene.tscn) |
| Inputs | Player movement, interaction input, spawn point from SceneManager (deferred transitions remain SceneManager-owned; scenes must not call `change_scene` directly outside SceneTransitionPoint helpers) |
| Outputs | Order events, shop state events, day progression |
| Required child nodes | Player, ShopController, CoffeeStation, DeliveryCounter, CustomerSpawner, InteractionPrompt (UI), SceneLabel, SceneTransitionPoint nodes (must call SceneManager and mark viewport input handled) |
| Owned state | shop_status (runtime, via ShopController), active customers (session), active orders (session) |
| External dependencies | DataManager, GameManager, SceneManager, EventBus, TimeManager, QuestManager |
| Signals emitted | Via EventBus: shop_opened, shop_closed, customer_spawned, order_created, order_completed, order_failed, drink_prepared |
| Save responsibility | ShopController writes shop_status to GameManager.current_save on save. Session state (customers, orders) is NOT saved. |
| Lifecycle | Load -> set game_mode(GAMEPLAY) -> position player at spawn point -> init ShopController from SaveData -> await gameplay -> transition or day end -> unload. Scene transitions are requested through SceneTransitionPoint, which guards duplicate requests and defers to SceneManager’s TEST_EXECUTOR / REAL_RUNTIME / HEADLESS_RECORD modes. |

### Cafe Exterior

| Field | Value |
|-------|-------|
| Purpose | Exterior exploration area. Pet encounters occur here. |
| Path | `res://scenes/world/CafeExterior.tscn` (renamed from PrototypeScene2.tscn) |
| Inputs | Player movement, interaction input, spawn point from SceneManager (same deferred transition contract as interior) |
| Outputs | Pet encounter events, pet trust changes |
| Required child nodes | Player, PetSpawner, PetEncounterController, InteractionPrompt (UI), SceneLabel, SceneTransitionPoint nodes |
| Owned state | active pets (session), encounter state (session) |
| External dependencies | DataManager, GameManager, SceneManager, EventBus, QuestManager |
| Signals emitted | Via EventBus: pet_spawned, pet_discovered, pet_trust_changed |
| Save responsibility | Pet discovery and trust are persisted via GameManager.current_save. Session state (active pet nodes) is NOT saved. |
| Lifecycle | Load -> set game_mode(GAMEPLAY) -> position player at spawn point -> init PetSpawner -> await gameplay -> transition back to interior via SceneTransitionPoint -> unload. Deferred transition requests follow the SceneManager ownership rules (one transition in flight, duplicate guard). |

### Player

| Field | Value |
|-------|-------|
| Purpose | Player avatar with 4-directional movement and interaction. |
| Path | `res://scenes/player/Player.tscn` |
| Inputs | move_up/move_down/move_left/move_right, interact |
| Outputs | EventBus.player_moved, EventBus.player_interacted (via Interactable) |
| Required child nodes | Area2D (interaction range), Sprite2D/placeholder |
| Owned state | _nearest_interactable (session-only), position (session-only) |
| External dependencies | EventBus, Interactable, GameConstants |
| Signals emitted | player_moved(position), player_interacted(target) — via EventBus |
| Save responsibility | None. Player position is session-only. |
| Lifecycle | Instantiated by parent scene on _ready(). Destroyed when parent scene unloads. |

### Customer

| Field | Value |
|-------|-------|
| Purpose | Individual customer entity with patience, order, and state. |
| Path | `res://scenes/actors/customers/Customer.tscn` (new, Phase 1D) |
| Inputs | Spawn position, order definition from OrderManager |
| Outputs | Order events, patience timer expiry |
| Required child nodes | Area2D (interaction), Sprite2D/placeholder, PatienceTimer (Timer) |
| Owned state | customer_id (session), patience (session), order_id (session), state (session) |
| External dependencies | OrderManager, EventBus |
| Signals emitted | Via EventBus: customer_ready_to_order (via order_created), order_failed (on patience expiry) |
| Save responsibility | None. Customers are session-only. |
| Lifecycle | Spawned by CustomerSpawner -> approaches counter -> orders -> waits -> receives drink or patience expires -> despawn. |

### Pet

| Field | Value |
|-------|-------|
| Purpose | Individual pet entity for encounter gameplay. |
| Path | `res://scenes/actors/pets/Pet.tscn` (new, Phase 1G) |
| Inputs | Spawn position, breed/tier/personality from PetSpawner |
| Outputs | Pet encounter events, trust changes |
| Required child nodes | Area2D (interaction), Sprite2D/placeholder |
| Owned state | pet_instance_id (session), trust (persisted via event), discovered (persisted via event) |
| External dependencies | PetEncounterController, EventBus, DataManager |
| Signals emitted | Via EventBus: pet_discovered, pet_trust_changed |
| Save responsibility | Trust and discovery state are persisted via GameManager.current_save through events. The Pet node itself is session-only. |
| Lifecycle | Spawned by PetSpawner -> player approaches -> player interacts -> trust increases -> player leaves -> pet despawns (session). Persistent state survives in SaveData. |

### Day Summary

| Field | Value |
|-------|-------|
| Purpose | End-of-day report showing orders served, revenue, animals discovered. |
| Path | `res://scenes/ui/DaySummary.tscn` (new, Phase 1I) |
| Inputs | Day summary data from GameManager.current_save |
| Outputs | Player confirmation to proceed to next day |
| Required child nodes | VBoxContainer, Labels for stats, ContinueButton |
| Owned state | None (display only) |
| External dependencies | GameManager, TimeManager, SceneManager |
| Signals emitted | Via EventBus: day_ended (via TimeManager) |
| Save responsibility | Triggers save before transitioning to next day. |
| Lifecycle | Triggered by day_ended event -> display summary -> await player confirmation -> advance day -> save -> transition to CafeInterior -> unload. |

## Transition Map

```
BootScene
  └─→ MainMenu
        ├─→ IntroOverlay ─→ CafeInterior
        └─→ CafeInterior (load game)

CafeInterior
  ├─→ CafeExterior (via SceneTransitionPoint)
  └─→ DaySummary ─→ CafeInterior (next day)

CafeExterior
  └─→ CafeInterior (via SceneTransitionPoint)
```

## Scene Migration Plan

| Step | Action | Phase | Risk |
|------|--------|-------|------|
| 1 | Create IntroOverlay scene | 1B | None — new file |
| 2 | Rename PrototypeScene.tscn -> CafeInterior.tscn | 1B | Low — update Constants.gd and location JSON |
| 3 | Rename PrototypeScene2.tscn -> CafeExterior.tscn | 1B | Low — update Constants.gd and location JSON |
| 4 | Create Customer.tscn | 1D | None — new file |
| 5 | Create Pet.tscn | 1G | None — new file |
| 6 | Create UI scenes (OrderPanel, InteractionPrompt, DaySummary) | 1B-1I | None — new files |

### Rename Procedure (Step 2-3)

1. Update `GameConstants.SCENE_PROTOTYPE` to `SCENE_CAFE_INTERIOR` with new path.
2. Update `GameConstants.SCENE_PROTOTYPE_2` to `SCENE_CAFE_EXTERIOR` with new path.
3. Update `data/locations/cafe_interior.json` scene_path.
4. Update `GameManager.start_new_game()` to use new constant.
5. Update `MainMenu.gd` to use new constant.
6. Rename the .tscn and .gd files.
7. Run tests and validator to confirm no broken references.

## Current Scene Limitations

| Scene | Limitation | Phase to Address |
|-------|-----------|-----------------|
| PrototypeScene | No shop state machine, no customer spawning, no coffee station | 1C-1F |
| PrototypeScene2 | No pet spawning, no encounter gameplay | 1G |
| MainMenu | No settings, no save slot selection | Future |
| BootScene | No loading bar, no error recovery UI | Future |
| Player | No animation, no directional facing sprite | Future |

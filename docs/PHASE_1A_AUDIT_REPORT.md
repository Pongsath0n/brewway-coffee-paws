# Phase 1A Audit Report — Brewway: Coffee & Paws

## 1. Executive Summary

Phase 1A is a documentation-first audit of the Phase 0 technical foundation to determine whether it can safely support the Phase 1 minimum gameplay loop. No gameplay features were implemented. No code was changed. No commits or pushes were performed.

The audit found **zero BLOCKER-severity gaps** and **25 HIGH-severity gaps**, all with defined owners, target phases, and implementation actions. The Phase 0 architecture is sound and can support Phase 1 with controlled, documented extensions.

**Final Verdict: PASS WITH REQUIRED CHANGES — Architecture Gaps Assigned**

## 2. Phase 0 Baseline Results

All four baseline verification commands were executed against Godot 4.7.stable.official.5b4e0cb0f:

| Command | Result | Exit Code |
|---------|--------|-----------|
| Editor headless import | Clean — no parse/compile errors | 0 |
| TestRunner | 35 tests, 119 assertions, 0 failures | 0 |
| DataValidator | 0 errors, 0 warnings | 0 |
| SpawnSimulator | 10,000 rolls, 10,000 successful, 0 failed | 0 |

**No Phase 0 regressions detected.** The baseline is stable and ready for Phase 1 planning.

## 3. Current Architecture Overview

### Directory Structure

```
D:\brewway-coffee-paws/
├── .gitignore
├── CHANGELOG.md
├── LICENSE
├── README.md
├── project.godot
├── assets/          (icon.svg + .gitkeep placeholders)
├── data/            (28 JSON files across 11 subdirectories)
├── docs/            (7 ADRs + 7 documentation files)
├── scenes/          (5 .tscn files + .gd scripts)
├── scripts/
│   ├── autoload/    (6 autoload services)
│   ├── components/  (Interactable, SceneTransitionPoint)
│   ├── core/        (Constants, Enums, SaveData)
│   ├── entities/    (Player)
│   ├── resources/   (11 resource classes)
│   ├── systems/     (SpawnSystem)
│   ├── utilities/   (DeterministicRNG)
│   └── ui/          (.gitkeep)
├── tests/           (TestBase, TestRunner, 7 test files)
└── tools/           (DataValidator, SaveMigration, SpawnSimulatorTool)
```

### Autoload Registration (project.godot)

```
AppLogger → EventBus → DataManager → SaveManager → GameManager → SceneManager
```

Load order is correct. No circular dependencies.

### Main Scene

`res://scenes/boot/BootScene.tscn` — Boot scene loads data, then transitions to Main Menu.

### Input Actions

| Action | Keys |
|--------|------|
| move_up | W, Up Arrow |
| move_down | S, Down Arrow |
| move_left | A, Left Arrow |
| move_right | D, Right Arrow |
| interact | E, Space |
| debug_toggle | F12 |

### Class Name Declarations (18)

SaveData, GameConstants, GameEnums, Player, Interactable, SceneTransitionPoint, BreedData, TierData, PersonalityData, TraitData, AbilityData, MenuItemData, QuestData, EventData, WeatherData, SeasonData, LocationData, SpawnSystem, DeterministicRNG, DataValidator, SaveMigration, SpawnSimulatorTool

### Physics Layers

| Layer | Name |
|-------|------|
| 1 | Player |
| 2 | NPC |
| 3 | Animals |
| 4 | Interactables |
| 5 | Walls |
| 6 | SceneTransitions |

### Renderer

GL Compatibility (targeting broad compatibility including future Web/Mobile).

## 4. Autoload and Dependency Audit

### AppLogger

| Field | Value |
|-------|-------|
| Responsibility | Structured leveled logging (INFO, WARN, ERROR, DEBUG) |
| State | None (stateless) |
| Dependencies | None |
| Consumers | All autoloads, all scenes, all tools |
| Phase 1 suitability | Fully suitable — no changes needed |
| Risk | None |
| Recommendation | **Keep** |

### EventBus

| Field | Value |
|-------|-------|
| Responsibility | Central signal hub for cross-system communication |
| State | None (signal-only) |
| Dependencies | None |
| Consumers | GameManager, SceneManager, all gameplay systems |
| Phase 1 suitability | Suitable — needs new signals for Phase 1 events |
| Risk | Signal naming inconsistency (animal_* vs pet_*) |
| Recommendation | **Extend** — add shop_*, order_*, pet_*, day_*, drink_* signals |

### DataManager

| Field | Value |
|-------|-------|
| Responsibility | Load, parse, cache JSON content data |
| State | _cache (Dictionary), _loaded (bool) |
| Dependencies | AppLogger, EventBus |
| Consumers | BootScene, SpawnSystem, DataValidator, tests, tools |
| Phase 1 suitability | Suitable — may need new data types registered |
| Risk | _DATA_REGISTRY is hardcoded — new types need code changes |
| Recommendation | **Extend** — register new data types (customers, recipes) as needed |

### SaveManager

| Field | Value |
|-------|-------|
| Responsibility | Atomic save/load with backup and migration |
| State | _active_slot (String) |
| Dependencies | AppLogger, EventBus, GameManager, GameConstants, SaveData |
| Consumers | GameManager, MainMenu, tests |
| Phase 1 suitability | Suitable — needs schema extension in _build_save_data |
| Risk | _build_save_data pulls from GameManager.current_save — new fields must be added there |
| Recommendation | **Extend** — add Phase 1 fields to _build_save_data, implement v1->v2 migration |

### GameManager

| Field | Value |
|-------|-------|
| Responsibility | Holds active SaveData, game mode, quest status, story flags |
| State | current_save (SaveData), game_mode (GameMode), is_debug (bool) |
| Dependencies | AppLogger, EventBus, SaveManager, SaveData, GameEnums, GameConstants |
| Consumers | MainMenu, PrototypeScene, tests |
| Phase 1 suitability | Suitable — needs start_new_game() extension and day reset logic |
| Risk | Currently owns quest status directly — should delegate to QuestManager |
| Recommendation | **Narrow** — delegate quest management to QuestManager autoload |

### SceneManager

| Field | Value |
|-------|-------|
| Responsibility | Scene transitions with spawn point tracking |
| State | _current_scene_path (String), _pending_spawn_point (String) |
| Dependencies | AppLogger, EventBus |
| Consumers | BootScene, MainMenu, PrototypeScene, SceneTransitionPoint |
| Phase 1 suitability | Fully suitable — no changes needed |
| Risk | None |
| Recommendation | **Keep** |

### New Autoload Candidates

| Candidate | Verdict | Rationale |
|-----------|---------|-----------|
| TimeManager | **Add as Autoload (Phase 1C)** | Owns current_day and current_time_phase — must survive scene changes |
| QuestManager | **Add as Autoload (Phase 1H)** | Owns quest progress and completion — must survive scene changes |
| OrderManager | **Scene-scoped (NOT Autoload)** | Orders are session-only, tied to CafeInterior scene |
| EconomyManager | **NOT needed** | Money and reputation are already in GameManager.current_save. No separate manager required. |
| PetManager | **NOT needed as Autoload** | Pet discovery and trust are in GameManager.current_save. PetSpawner and PetEncounterController are scene-scoped. |

## 5. Runtime State Audit

See `docs/contracts/GAMEPLAY_STATE_CONTRACT.md` for the full ownership matrix.

### Key Findings

1. **GameManager.current_save is the single persistent state container.** All persistent state flows through it. This is correct and should be maintained.
2. **No system currently owns time progression.** current_day and current_time_phase are in SaveData but nothing mutates them during gameplay. TimeManager autoload is required.
3. **Quest status is a simple enum Dictionary.** No objective progress tracking exists. QuestManager autoload is required.
4. **animal_instances is untyped.** No PetRuntimeState class exists. Must be created for Phase 1G.
5. **No shop state exists in save.** shop_status, unlocked_menu_ids are missing from SaveData.

### State Duplication Risks

| Risk | Mitigation |
|------|------------|
| money in multiple managers | GameManager.current_save is the single source. EconomyManager not needed. |
| shop_status in SaveData AND ShopController | ShopController owns runtime, SaveData snapshots on save. |
| quest_status in GameManager AND QuestManager | QuestManager becomes authoritative. GameManager delegates. |
| current_scene in SaveData vs SceneManager | SaveData is persistent, SceneManager is session-only. No conflict. |

## 6. Save Schema Audit

See `docs/contracts/PHASE_1_SAVE_SCHEMA.md` for the full schema contract.

### Current Schema (v1)

The existing schema covers: save metadata, world state (scene, day, time, season, weather), cafe state (level, reputation, money, cat/dog reputation), animal instances (untyped), quest runtime (status enum, story flags), event runtime, journal, settings.

### Phase 1 Schema (v2) — Required Extensions

| New Section | Fields | Phase |
|-------------|--------|-------|
| shop_state | status, unlocked_menu_ids | 1C, 1D |
| pet_state | discovered_pet_ids, pet_runtime_states | 1G |
| quest_runtime (extended) | quest_progress, completed_quest_ids, quest_rewards_granted | 1H |
| day_summary | completed_order_ids, revenue, orders_served, animals_discovered | 1I |

### Save Version Decision

**Must increment from 1 to 2.** New required fields with no Phase 0 equivalent. v1 saves must be migrated automatically.

### Idempotency Rules

| Mechanism | Rule |
|-----------|------|
| List append | Check `if not list.has(id)` before append |
| Count increment | Check `if count < required` before increment |
| Reward granting | Check `if not rewards_granted.has(reward_id)` before granting |
| State set | Use absolute values, not deltas |
| State machine | Reject invalid transitions |

## 7. EventBus Audit

See `docs/contracts/GAMEPLAY_EVENT_CONTRACT.md` for the full event vocabulary.

### Existing Signals (27)

The EventBus currently has 27 signals across 11 domains: data, save, scene, game state, time, weather, player, quest, animal, cafe, event, economy.

### Phase 1 New Signals Required (16)

| Signal | Phase |
|--------|-------|
| day_started(day: int) | 1C |
| day_ended(day: int) | 1I |
| shop_opened | 1C |
| shop_closed | 1C |
| customer_spawned(customer_id: String) | 1D |
| order_created(order_id, customer_id, recipe_id) | 1D |
| order_completed(order_id, recipe_id, reward) | 1F |
| order_failed(order_id, reason) | 1D |
| drink_prepared(order_id, recipe_id, correct) | 1E |
| pet_spawned(pet_instance_id, breed_id) | 1G |
| pet_discovered(pet_instance_id, breed_id) | 1G |
| pet_trust_changed(pet_instance_id, new_trust) | 1G |
| quest_objective_progressed(quest_id, objective_id, count) | 1H |
| money_changed(new_total: int) | 1F |
| reputation_changed(new_total: int) | 1F |
| interaction_prompt_shown(label_key: String) | 1B |

### Naming Convention Issue

Existing signals use `animal_*` prefix. Phase 1 uses `pet_*` prefix. Recommendation: add `pet_*` signals, deprecate `animal_*` in a future phase.

## 8. Scene Responsibility Audit

See `docs/contracts/SCENE_RESPONSIBILITY_CONTRACT.md` for full scene contracts.

### Current Scenes

| Scene | Status | Phase 1 Action |
|-------|--------|----------------|
| BootScene | Functional | Keep as-is |
| MainMenu | Functional | Keep, add intro transition |
| PrototypeScene | Functional blockout | Rename to CafeInterior, add gameplay components |
| PrototypeScene2 | Functional blockout | Rename to CafeExterior, add pet encounter |
| Player | Functional | Keep, add to all gameplay scenes |

### Scene Migration Plan

1. Phase 1B: Create IntroOverlay, rename scenes
2. Phase 1C: Add ShopController to CafeInterior
3. Phase 1D: Add CustomerSpawner, Customer, OrderPanel to CafeInterior
4. Phase 1E: Add CoffeeStation to CafeInterior
5. Phase 1F: Add DeliveryCounter to CafeInterior
6. Phase 1G: Add PetSpawner, Pet, PetEncounterController to CafeExterior
7. Phase 1I: Add DaySummary UI

## 9. Data Model Audit

### Existing Resource Classes (11)

| Class | Fields | Phase 1 Status |
|-------|--------|----------------|
| BreedData | id, display_name_key, animal_type, base_spawn_weight, base_traits, visual_variants, min_cafe_level | Adequate |
| TierData | id, display_name_key, tier, weight, trait_capacity, ability_capacity, visual_variation_multiplier, story_potential | Adequate |
| PersonalityData | id, display_name_key, trait_affinities, behavior_modifiers | Adequate |
| TraitData | id, display_name_key, category, incompatible_traits, effect | Adequate |
| AbilityData | id, display_name_key, category, min_bond_level, effect | Adequate |
| MenuItemData | id, display_name_key, base_price, ingredients, difficulty, category, unlock_cafe_level | Needs extension or RecipeData for preparation steps |
| QuestData | id, display_name_key, chapter, prerequisites, objectives, rewards, flags_set, flags_required | Objectives are untyped Array[Dictionary] |
| EventData | id, display_name_key, event_type, trigger_conditions, cooldown, possible_outcomes, effects | Adequate (not in Phase 1 scope) |
| WeatherData | id, display_name_key, customer_modifier, animal_modifier, visual_effects, is_crisis_trigger | Adequate |
| SeasonData | id, display_name_key, weather_weights, duration_days | Adequate |
| LocationData | id, display_name_key, scene_path, animal_spawn_weights, npc_ids, transition_points, spawn_points, interaction_points | Adequate |

### New Resource Classes Required

| Class | Purpose | Phase |
|-------|---------|-------|
| CustomerData | Customer archetype definition (appearance, patience, order preferences) | 1D |
| RecipeData | Recipe definition (ingredients, preparation steps, correct sequence) | 1E |
| PetRuntimeState | Persistent pet runtime state (trust, discovery, encounter history) | 1G |

### Static vs Runtime Separation

| Static (JSON) | Runtime (SaveData) |
|---------------|---------------------|
| Breed definition | Pet instance (trust, discovered) |
| Recipe definition | Active order (status, prepared drink) |
| Customer archetype | Spawned customer (patience, position) |
| Quest definition | Quest progress (objective counts) |
| Menu item definition | Unlocked menu IDs |
| Tier definition | Rolled tier for a specific pet |

No runtime progress is stored in JSON files. This separation is correct.

## 10. Quest Contract Audit

### Current Quest: "chapter1_the_light"

| Objective | Type | Target | Count |
|-----------|------|--------|-------|
| enter_shop | reach_location | cafe_interior | (none) |
| turn_on_lights | interact | light_switch | (none) |
| first_customer | serve_customer | (none) | 1 |

### Phase 1 Required Quest: "a_new_beginning"

| Objective | Type | Target | Count | Progression Event |
|-----------|------|--------|-------|-------------------|
| enter_shop | reach_location | cafe_interior | 1 | scene_changed to cafe_interior |
| open_shop | interact | shop_open_button | 1 | shop_opened |
| serve_first_customer | serve_customer | (any) | 1 | order_completed |
| close_shop | interact | shop_close_button | 1 | shop_closed |
| enter_exterior | reach_location | cafe_exterior | 1 | scene_changed to cafe_exterior |
| meet_stray | pet_discover | (any) | 1 | pet_discovered |
| end_day | day_end | (none) | 1 | day_ended |

### Quest Progression Rules

1. **Sequential progression** — Objectives must be completed in order.
2. **Event-driven** — Progression is based on domain events, not UI state.
3. **Idempotent** — Each objective can only be completed once. `quest_progress` tracks counts.
4. **Reward prevention** — `quest_rewards_granted` prevents duplicate rewards after reload.
5. **Completion prevention** — `completed_quest_ids` prevents restarting a completed quest.

### Objective ID Format

`<quest_id>.<objective_id>` (e.g., `a_new_beginning.enter_shop`)

## 11. Time and Shop State Audit

### Time Model

| Phase | Enum Value | Description |
|-------|------------|-------------|
| MORNING | 0 | Shop can be opened |
| AFTERNOON | 1 | Shop is open, customers arrive |
| EVENING | 2 | Shop can be closed |
| NIGHT | 3 | Exterior exploration, day can be ended |

### Time Ownership

| State | Owner | Persistence |
|-------|-------|-------------|
| current_day | TimeManager (autoload) | Yes |
| current_time_phase | TimeManager (autoload) | Yes |

### Time Transition Model

**Event-based, not clock-based.** Time phases advance through player actions:
- MORNING → AFTERNOON: Player opens the shop
- AFTERNOON → EVENING: Player closes the shop
- EVENING → NIGHT: Player transitions to exterior
- NIGHT → MORNING (next day): Player ends the day

### Shop State Machine

```
closed → open → closed → day_ended
```

Simplified from the candidate list. States removed:
- `opening` — Unnecessary; transition is instantaneous
- `serving` — Unnecessary; serving happens while `open`
- `closing` — Unnecessary; transition is instantaneous

### Legal Transitions

| From | To | Trigger |
|------|----|---------| 
| closed | open | Player interacts with shop open button |
| open | closed | Player interacts with shop close button |
| closed | day_ended | Player ends the day |

### Illegal Transitions (Rejected)

| Attempt | Rejection Reason |
|---------|-----------------|
| open → open | Shop already open |
| closed → closed | Shop already closed |
| open → day_ended | Must close shop first |
| day_ended → open | Must advance to next day first |

## 12. Order and Recipe Contract Audit

### Order Contract

| Field | Type | Description |
|-------|------|-------------|
| order_id | String | Unique per session (e.g., "order_0001") |
| customer_id | String | Reference to spawned customer |
| recipe_id | String | Reference to MenuItemData/RecipeData |
| status | OrderStatus enum | CREATED, ACCEPTED, PREPARING, READY, COMPLETED, FAILED |
| created_day | int | Day the order was created |
| reward | int | Calculated reward (base_price + tips) |
| completion_event_id | String | Event ID emitted on completion (for idempotency) |

### Order States (Simplified)

```
created → accepted → preparing → ready → completed
                 └→ failed
```

Removed `cancelled` — Phase 1 does not have player-initiated cancellation.

### Iced Americano Recipe

| Ingredient | Type |
|------------|------|
| coffee | Boolean step (added or not) |
| water | Boolean step |
| ice | Boolean step |

**Phase 1 uses boolean steps** (ingredient present or absent). No quantities. This is the simplest model that can be extended later.

### Recipe Matching Rules

| Scenario | Behavior |
|----------|----------|
| Correct ingredients, correct order | Drink prepared, order ready |
| Correct ingredients, wrong order | Drink prepared (order doesn't matter in Phase 1) |
| Missing ingredient | Drink rejected, player can retry |
| Extra ingredient | Drink rejected, player can retry |
| Duplicate ingredient | Drink rejected, player can retry |

### Reward Calculation

| Component | Owner |
|-----------|-------|
| Base price | MenuItemData.base_price |
| Tip | 0 in Phase 1 (no tip system) |
| Total reward | OrderManager calculates: base_price only |
| Money mutation | GameManager.current_save.money += reward |

### Order Completion Idempotency

1. `order_completed` event emitted with order_id.
2. `day_summary.completed_order_ids` checked before append.
3. If order_id already in list, event is a duplicate — ignore.
4. Money is set to new total (not incremented) — idempotent by replacement.

## 13. Pet Encounter Contract Audit

### Spawn System Investigation

The spawn simulator with `--location cafe_interior --seed 12345 --count 10000` produced **100% cat_orange_tabby** despite the location having weights `cat_orange_tabby: 60, dog_thai_dog: 40` and clear weather having `animal_modifier: 1.0`.

**This is a pre-existing issue, not a Phase 0 regression.** The same behavior was observed during Phase 0 verification. Possible causes:
1. DeterministicRNG seeding issue (setting both seed and state to the same value)
2. Dictionary key ordering affecting weighted_roll_dict
3. Integer truncation in weather modifier application

**Classification:** MEDIUM severity, assigned to Phase 1G for investigation. The location data is valid (both breeds referenced, weights are positive). The issue is in the spawn logic or RNG, not the data.

### Pet Runtime State Contract

| Field | Type | Category |
|-------|------|----------|
| pet_instance_id | String | Generated runtime |
| breed_id | String | Static definition reference |
| tier | String (enum name) | Generated runtime |
| personality_id | String | Generated runtime |
| trait_ids | Array[String] | Generated runtime |
| ability_ids | Array[String] | Generated runtime |
| discovered | bool | Persistent state |
| trust | int | Persistent state |
| first_encounter_day | int | Persistent state |
| last_encounter_day | int | Persistent state |
| current_location_id | String | Persistent state |

### Encounter Flow

```
Spawn (PetSpawner)
→ Discover (player approaches, pet_discovered emitted)
→ Approach (player enters interaction range)
→ Interact (player presses E, pet_trust_changed emitted)
→ Record Encounter (state persisted to SaveData)
```

### Duplicate Pet Encounter After Save/Load

1. `discovered_pet_ids` is checked before emitting `pet_discovered`.
2. If pet_instance_id is already discovered, no duplicate discovery event.
3. Trust is set to the persisted value (not re-initialized).
4. The pet can be encountered again in the same location, but trust continues from the saved value.

## 14. Cross-platform Readiness Audit

### Findings

| ID | Finding | Classification | Details |
|----|---------|----------------|---------|
| X001 | `DirAccess.remove_absolute()` in SaveManager._delete_file | Future Web compatibility risk | remove_absolute uses OS-specific absolute paths. Should use user://-relative paths. |
| X002 | No touch input mappings | Future Mobile compatibility risk | Only keyboard/mouse input actions defined. |
| X003 | Fixed 1280x720 viewport | Acceptable Phase 1 limitation | canvas_items stretch mode is set, which handles scaling. |
| X004 | All save paths use `user://` | No issue | Correct cross-platform path usage. |
| X005 | All resource paths use `res://` | No issue | Correct cross-platform path usage. |
| X006 | No hardcoded Windows paths in game code | No issue | All paths use Godot path schemes. |
| X007 | No native plugins or GDExtensions | No issue | Pure GDScript. |
| X008 | No OS.shell_open or OS.execute calls | No issue | No shell commands. |
| X009 | GL Compatibility renderer | No issue | Compatible with Web and Mobile. |
| X010 | No blocking file I/O outside save/load | No issue | Save/load is user-initiated. |

### Summary

| Classification | Count |
|----------------|-------|
| Blocker for Windows | 0 |
| Future Web compatibility risk | 1 |
| Future Mobile compatibility risk | 1 |
| Acceptable Phase 1 limitation | 1 |

**No Windows blockers.** The architecture is clean for Windows Desktop. Two minor future-platform risks are noted but do not affect Phase 1.

## 15. Testing Strategy

### Test Matrix

#### Unit Tests

| Test | Phase | Priority |
|------|-------|----------|
| test_game_state_default_creation | 1B | HIGH |
| test_shop_state_transitions | 1C | HIGH |
| test_time_phase_transitions | 1C | HIGH |
| test_recipe_matching | 1E | MEDIUM |
| test_order_status_transitions | 1D | HIGH |
| test_reward_calculation | 1F | MEDIUM |
| test_quest_objective_progression | 1H | HIGH |
| test_quest_idempotency | 1H | HIGH |
| test_pet_trust_mutation | 1G | MEDIUM |
| test_save_default_value_handling | 1I | HIGH |

#### Integration Tests

| Test | Phase | Priority |
|------|-------|----------|
| test_new_game_creates_expected_state | 1B | HIGH |
| test_opening_shop_triggers_event | 1C | HIGH |
| test_completing_order_updates_money_and_quest | 1F | HIGH |
| test_pet_interaction_updates_trust_and_quest | 1G | HIGH |
| test_ending_day_creates_summary | 1I | HIGH |
| test_save_load_restores_phase1_state | 1I | HIGH |
| test_reload_no_duplicate_order_rewards | 1I | HIGH |
| test_reload_no_duplicate_quest_rewards | 1I | HIGH |
| test_unsupported_save_version_rejected | 1I | HIGH |
| test_backup_recovery_functional | 1I | HIGH |

#### Manual Tests

| Test | Phase |
|------|-------|
| New Game to Day Summary complete loop | 1J |
| WASD movement | 1J |
| Interaction prompt | 1J |
| Customer flow | 1J |
| Coffee preparation | 1J |
| Delivery | 1J |
| Exterior transition | 1J |
| Pet interaction | 1J |
| End Day | 1J |
| Save and reload | 1J |
| No critical console errors | 1J |

### Test Creation Strategy

1. **Write tests before implementation** for state machines and idempotency (TDD for Phase 1C, 1H, 1I).
2. **Write tests alongside implementation** for gameplay features (Phase 1D, 1E, 1F, 1G).
3. **Run full test suite after each sub-phase** to detect regressions.
4. **Manual tests in Phase 1J** after all automated tests pass.

## 16. Gap and Risk Register

See `docs/PHASE_1_GAP_MATRIX.md` for the complete 58-item gap matrix.

### Top Risks

| Risk | Severity | Mitigation |
|------|----------|------------|
| Save schema migration breaks existing saves | HIGH | Implement v1->v2 migration with defaults for all new fields |
| Quest reward duplication after reload | HIGH | quest_rewards_granted list checked before granting |
| Order reward duplication after reload | HIGH | Orders are session-only; completed_order_ids checked |
| Pet trust reset after reload | MEDIUM | PetRuntimeState persisted with absolute trust value |
| Spawn system 100% cat bias | MEDIUM | Investigate in Phase 1G; not a Phase 0 regression |
| Scene rename breaks references | LOW | Update Constants.gd, location JSON, and GameManager together |

## 17. Recommended Phase 1 Architecture

### New Autoloads

```
AppLogger → EventBus → DataManager → SaveManager → GameManager → SceneManager → TimeManager → QuestManager
```

TimeManager and QuestManager are added after SceneManager. They depend on EventBus and GameManager but not on each other.

### Scene-Scoped Systems

All gameplay systems that don't need to survive scene changes are scene-scoped components:

- ShopController (in CafeInterior)
- CustomerSpawner (in CafeInterior)
- CustomerController (per customer node)
- OrderManager (in CafeInterior)
- CoffeeStation (in CafeInterior)
- DeliveryCounter (in CafeInterior)
- PetSpawner (in CafeExterior)
- PetEncounterController (in CafeExterior)

### Data Flow

```
Player Input
  → Scene Component (ShopController, CoffeeStation, etc.)
    → EventBus signal
      → Autoload (TimeManager, QuestManager, GameManager)
        → State mutation (SaveData)
          → EventBus notification
            → UI update
```

## 18. Phase 1 Implementation Sequence

| Sub-Phase | Name | Scope | Dependencies |
|-----------|------|-------|-------------|
| 1B | New Game and Intro | Extend start_new_game(), create IntroOverlay, rename scenes, add InteractionPrompt, set default quest active | None |
| 1C | Time and Shop State | Create TimeManager autoload, ShopController component, ShopStatus enum, shop state machine, time phase transitions | 1B |
| 1D | Customer and Order | Create CustomerData, CustomerSpawner, CustomerController, OrderManager, OrderStatus enum, OrderPanel UI | 1C |
| 1E | Coffee Preparation | Create RecipeData (or extend MenuItemData), CoffeeStation component, Iced Americano recipe, preparation mini-game | 1D |
| 1F | Delivery and Economy | Create DeliveryCounter, order completion validation, reward calculation, money_changed event | 1E |
| 1G | Pet Encounter | Create PetRuntimeState, PetSpawner, PetEncounterController, Pet node, investigate spawn bias, pet_discovered/pet_trust_changed events | 1C |
| 1H | Quest Integration | Create QuestManager autoload, update quest JSON with 7 objectives, objective progression, reward granting, idempotency | 1C, 1D, 1F, 1G |
| 1I | Save/Load and Day Summary | Extend SaveData to v2, implement v1->v2 migration, extend _build_save_data, create DaySummary UI, day reset logic, save/load integration tests | 1B-1H |
| 1J | Regression and Manual Loop QA | Full automated test suite run, manual gameplay loop test, console error check | 1B-1I |

### Critical Path

```
1B → 1C → 1D → 1E → 1F → 1H → 1I → 1J
                    1G ↗
```

1G (Pet Encounter) can be developed in parallel with 1D-1F since it occurs in a different scene.

## 19. Final Phase 1A Verdict

```
PASS WITH REQUIRED CHANGES — Architecture Gaps Assigned
```

### Justification

The Phase 0 architecture is fundamentally sound:
- Clean autoload hierarchy with no circular dependencies
- Data-driven content architecture with JSON resources
- EventBus for decoupled communication
- Versioned atomic save system with backup and migration interface
- Deterministic RNG for reproducible gameplay
- Comprehensive data validator
- 35 passing automated tests

25 HIGH-severity gaps exist, but every gap has:
- A defined owner (which system or file to change)
- A target phase (1B through 1I)
- A specific implementation action
- No foundational defect requiring redesign

No BLOCKER-severity gaps were found. No foundational defect prevents responsible Phase 1 development.

### Conditions for Phase 1 Proceeding

1. All contract documents must be reviewed and approved before Phase 1B begins.
2. The save version increment (v1 → v2) must be implemented in Phase 1I before any save/load testing.
3. Quest idempotency tests must be written before quest implementation (TDD for Phase 1H).
4. The spawn system 100% cat bias must be investigated in Phase 1G before pet encounter gameplay is finalized.

### ADR Recommendations

New ADRs needed:

| ADR | Title | Phase |
|-----|-------|-------|
| ADR-008 | Authoritative Runtime State Ownership | 1A |
| ADR-009 | Scene-Scoped Systems vs Autoload Services | 1A |
| ADR-010 | Windows-First Cross-Platform Strategy | 1A |

Existing ADRs that remain sufficient:
- ADR-001 (Godot 4) — No change needed
- ADR-002 (Offline-first) — No change needed
- ADR-003 (Data-driven content) — No change needed
- ADR-004 (Small connected scenes) — No change needed
- ADR-005 (Event-driven communication) — No change needed
- ADR-006 (JSON versioned save) — Extended by ADR-008, no replacement
- ADR-007 (No runtime Gen AI) — No change needed

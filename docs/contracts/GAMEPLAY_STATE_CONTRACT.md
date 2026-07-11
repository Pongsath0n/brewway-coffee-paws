# Gameplay State Contract — Phase 1

## Purpose

Defines authoritative ownership for every piece of runtime state in the Phase 1 minimum gameplay loop. Prevents state duplication, clarifies save boundaries, and establishes which system mutates which state.

## State Classification

Every runtime value falls into exactly one of five categories:

1. **Persistent** — Saved to disk, survives reload
2. **Session-only** — Exists during gameplay, not saved, reset on load
3. **Derived** — Computed from other state, never stored
4. **Data definition** — Static content loaded from JSON, never mutated
5. **UI presentation** — Visual state owned by UI nodes, never saved

## Ownership Matrix

| State | Category | Authoritative Owner | Save Required | Derived? | Phase 1 Phase |
|-------|----------|-------------------|---------------|----------|---------------|
| save_version | Persistent | SaveData | Yes | No | 1B |
| slot_id | Persistent | SaveData | Yes | No | 1B |
| current_day | Persistent | TimeManager (autoload) | Yes | No | 1C |
| current_time_phase | Persistent | TimeManager (autoload) | Yes | No | 1C |
| current_season | Persistent | SaveData | Yes | No | 1B |
| current_weather | Persistent | SaveData | Yes | No | 1B |
| current_scene_id | Persistent | SaveData | Yes | No | 1B |
| safe_spawn_point | Session-only | SceneManager (autoload) | No | No | 1B |
| money | Persistent | GameManager.current_save | Yes | No | 1F |
| cafe_reputation | Persistent | GameManager.current_save | Yes | No | 1F |
| cat_reputation | Persistent | GameManager.current_save | Yes | No | 1G |
| dog_reputation | Persistent | GameManager.current_save | Yes | No | 1G |
| cafe_level | Persistent | GameManager.current_save | Yes | No | Future |
| shop_status | Persistent | ShopController (scene-scoped) | Yes | No | 1C |
| shop_level | Persistent | GameManager.current_save | Yes | No | Future |
| unlocked_menu_ids | Persistent | GameManager.current_save | Yes | No | 1D |
| active_orders | Session-only | OrderManager (scene-scoped) | No* | No | 1D |
| completed_order_ids_today | Persistent | DaySummary (GameManager) | Yes | No | 1F |
| orders_served_today | Derived | DaySummary | Yes (snapshot) | Yes | 1F |
| day_revenue | Persistent (until summary) | DaySummary | Yes | Yes | 1F |
| animals_discovered_today | Persistent (until summary) | DaySummary | Yes | Yes | 1G |
| active_quest_ids | Persistent | QuestManager (autoload) | Yes | No | 1H |
| quest_progress | Persistent | QuestManager (autoload) | Yes | No | 1H |
| completed_quest_ids | Persistent | QuestManager (autoload) | Yes | No | 1H |
| quest_objective_counts | Persistent | QuestManager (autoload) | Yes | No | 1H |
| quest_rewards_granted | Persistent | QuestManager (autoload) | Yes | No | 1H |
| discovered_pet_ids | Persistent | GameManager.current_save | Yes | No | 1G |
| pet_runtime_states | Persistent | GameManager.current_save | Yes | No | 1G |
| pet_trust | Persistent | PetRuntimeState (inside animal_instances) | Yes | No | 1G |
| pet_instance_id | Generated runtime | PetSpawner (scene-scoped) | Yes (once discovered) | No | 1G |
| story_flags | Persistent | GameManager.current_save | Yes | No | 1H |
| event_cooldowns | Persistent | GameManager.current_save | Yes | No | Future |
| event_history | Persistent | GameManager.current_save | Yes | No | Future |
| journal_discovered | Persistent | GameManager.current_save | Yes | No | Future |
| journal_entries | Persistent | GameManager.current_save | Yes | No | Future |
| settings | Persistent | GameManager.current_save | Yes | No | Future |
| game_mode | Session-only | GameManager | No | No | 1B |
| is_debug | Derived | GameManager | No | Yes (OS.is_debug_build) | 1B |
| player_position | Session-only | Player node | No | No | 1B |
| nearest_interactable | Session-only | Player node | No | No | 1B |
| customer_path_position | Session-only | Customer node | No | No | 1D |
| customer_patience | Session-only | Customer node | No | No | 1D |
| active_ui_panel | UI presentation | UI scene | No | No | 1D |
| interaction_prompt_visible | UI presentation | UI scene | No | No | 1B |

\* Active orders are session-only by design. If the player saves during an active order, the order is abandoned and not persisted. See Save Schema Contract for edge case handling.

## Initial New Game Values

| State | Initial Value | Set By |
|-------|---------------|--------|
| save_version | 1 (GameConstants.SAVE_VERSION) | SaveData |
| slot_id | "slot_1" (parameter) | GameManager.start_new_game() |
| current_day | 1 | GameManager.start_new_game() |
| current_time_phase | MORNING (0) | GameManager.start_new_game() |
| current_season | SUMMER (0) | GameManager.start_new_game() |
| current_weather | CLEAR (0) | GameManager.start_new_game() |
| current_scene_id | "res://scenes/world/PrototypeScene.tscn" | GameManager.start_new_game() |
| money | 500 | GameManager.start_new_game() |
| cafe_reputation | 0 | GameManager.start_new_game() |
| cat_reputation | 0 | GameManager.start_new_game() |
| dog_reputation | 0 | GameManager.start_new_game() |
| cafe_level | LEVEL_1 (0) | GameManager.start_new_game() |
| shop_status | "closed" | ShopController._ready() |
| unlocked_menu_ids | ["americano"] | GameManager.start_new_game() |
| active_orders | [] | OrderManager._ready() |
| completed_order_ids_today | [] | DaySummary reset |
| active_quest_ids | ["chapter1_the_light"] | QuestManager.start_quest() |
| quest_progress | {} | QuestManager |
| completed_quest_ids | [] | QuestManager |
| quest_rewards_granted | [] | QuestManager |
| discovered_pet_ids | [] | Default |
| pet_runtime_states | [] | Default |
| story_flags | {} | Default |
| game_mode | GAMEPLAY | GameManager.set_game_mode() |

## State Mutation Rules

1. **Single writer principle** — Each state field has exactly one authoritative owner. Other systems may read but not write directly.
2. **EventBus for mutation** — Systems that need to change state they don't own emit an event. The authoritative owner listens and mutates.
3. **Direct calls for owned state** — A system may mutate its own state directly without events.
4. **No cross-references to Nodes in saved state** — SaveData stores IDs and primitive types only.
5. **Duplicate prevention** — Any state that tracks "completed" or "granted" must check before mutating.

## State Reset Rules

1. **New Game** — All persistent state reset to initial values. Session-only state is irrelevant (new scene loads).
2. **Load Game** — Persistent state restored from save. Session-only state reinitialized by scene _ready().
3. **Scene Transition** — Session-only state in the outgoing scene is discarded. Persistent state in autoloads is preserved.
4. **Day End** — Day-specific state (completed_order_ids_today, day_revenue) is snapshotted to day_summary, then reset for the next day.

## Serialization Boundaries

```
┌─────────────────────────────────────────────────────────┐
│                    SaveData (Persistent)                  │
│  save_version, slot_id, current_day, current_time_phase, │
│  current_season, current_weather, current_scene_id,      │
│  money, cafe_reputation, cat_reputation, dog_reputation, │
│  cafe_level, unlocked_menu_ids, shop_status,             │
│  completed_order_ids_today, day_revenue, orders_served,  │
│  animals_discovered_today, active_quest_ids,             │
│  quest_progress, completed_quest_ids, quest_rewards,     │
│  discovered_pet_ids, pet_runtime_states, story_flags,    │
│  event_cooldowns, event_history, journal, settings       │
└─────────────────────────────────────────────────────────┘
          │ to_dict() / from_dict()
          ▼
┌─────────────────────────────────────────────────────────┐
│                    JSON File (user://)                    │
└─────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────┐
│              Session-only (NOT saved)                     │
│  game_mode, player_position, nearest_interactable,       │
│  customer nodes, customer_patience, active_orders,       │
│  active_ui_panel, interaction_prompt_visible             │
└─────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────┐
│              Data definitions (NOT saved)                 │
│  BreedData, TierData, PersonalityData, TraitData,        │
│  AbilityData, MenuItemData, QuestData, EventData,        │
│  WeatherData, SeasonData, LocationData                   │
│  (loaded from res://data/*.json by DataManager)          │
└─────────────────────────────────────────────────────────┘
```

## State Duplication Risks

| Risk | Description | Mitigation |
|------|-------------|------------|
| money in GameManager AND SaveManager._build_save_data | SaveManager reads from GameManager.current_save.money. If a separate EconomyManager also tracks money, values could diverge. | EconomyManager must not store money. It emits money_changed; GameManager.current_save is the single source. |
| shop_status in SaveData AND ShopController | ShopController owns runtime shop_status. SaveData snapshots it during save. On load, ShopController initializes from SaveData. | ShopController reads initial status from SaveData on _ready(), then owns it. SaveManager._build_save_data pulls from ShopController. |
| quest_status in GameManager AND QuestManager | GameManager.current_save.quest_status is a Dictionary of quest_id -> QuestStatus enum. QuestManager needs richer progress tracking. | QuestManager becomes the authoritative owner. GameManager.current_save stores quest_progress Dictionary. quest_status enum is derived from quest_progress. |
| animal_instances in SaveData is untyped Array | Currently Array of untyped Dictionaries. Risk of schema drift between save and runtime. | Introduce PetRuntimeState class with to_dict/from_dict. animal_instances becomes Array of PetRuntimeState. |
| current_scene in SaveData vs SceneManager._current_scene_path | Two sources of truth for current scene. | SaveData.current_scene is persistent (saved). SceneManager._current_scene_path is session-only (runtime). SaveManager pulls from SaveData, not SceneManager. |

## New Autoloads Required for Phase 1

| Autoload | Responsibility | State Owned | Phase |
|----------|---------------|-------------|-------|
| TimeManager | Day progression, time phase transitions | current_day, current_time_phase | 1C |
| QuestManager | Quest activation, objective tracking, completion, reward granting | active_quest_ids, quest_progress, completed_quest_ids, quest_rewards_granted | 1H |

## Scene-Scoped Systems (NOT Autoloads)

| System | Responsibility | State Owned | Phase |
|--------|---------------|-------------|-------|
| ShopController | Shop state machine (open/close/serve) | shop_status (runtime), initialized from SaveData | 1C |
| CustomerSpawner | Customer spawn timing and selection | spawn_timer, customer_pool | 1D |
| CustomerController | Individual customer AI and state | customer state (patience, order, position) | 1D |
| OrderManager | Order lifecycle (create, accept, complete, fail) | active_orders (session-only) | 1D |
| CoffeeStation | Coffee preparation mini-game | preparation_state, ingredient_steps | 1E |
| DeliveryCounter | Order delivery validation | delivery_state | 1F |
| PetSpawner | Pet encounter spawn | spawn timing, encounter pool | 1G |
| PetEncounterController | Pet interaction and trust | encounter_state (session), trust mutation via event | 1G |

# Gameplay Event Contract — Phase 1

## Purpose

Defines the approved event vocabulary for Phase 1. Establishes publishers, subscribers, payloads, and idempotency rules for each event.

## Event Design Principles

1. **Events decouple systems** — Use events when the publisher and subscriber should not know about each other.
2. **Direct calls for ownership** — Use direct function calls when the caller clearly owns and controls the callee.
3. **Events mutate save state** — Every event with a persistent consequence must have an idempotency strategy.
4. **Stable names** — Event names are snake_case, domain-prefixed, and never renamed after release.
5. **Typed payloads** — Every event payload has a documented type contract.

## Existing Phase 0 Events

| Event | Publisher | Subscribers | Payload | Persistent? | Phase |
|-------|-----------|-------------|---------|-------------|-------|
| data_loaded(data_type: String) | DataManager | BootScene, tests | data_type: String | No | 0 |
| data_load_failed(data_type: String, reason: String) | DataManager | BootScene | data_type, reason | No | 0 |
| save_completed(slot_id: String) | SaveManager | UI, GameManager | slot_id: String | No (notification) | 0 |
| save_failed(slot_id: String, reason: String) | SaveManager | UI | slot_id, reason | No | 0 |
| load_completed(slot_id: String) | SaveManager | UI, GameManager | slot_id: String | No (notification) | 0 |
| load_failed(slot_id: String, reason: String) | SaveManager | UI | slot_id, reason | No | 0 |
| scene_change_requested(scene_path: String, spawn_point: String) | SceneManager | (none currently) | scene_path, spawn_point | No | 0 |
| scene_changed(scene_path: String) | SceneManager | (none currently) | scene_path: String | No | 0 |
| game_mode_changed(mode: GameEnums.GameMode) | GameManager | (none currently) | mode: GameEnums.GameMode | No | 0 |
| game_paused | (future) | (future) | (none) | No | Future |
| game_resumed | (future) | (future) | (none) | No | Future |
| time_phase_changed(phase: GameEnums.TimePhase) | (future TimeManager) | (none currently) | phase: GameEnums.TimePhase | Yes | 1C |
| day_advanced(day: int) | (future TimeManager) | (none currently) | day: int | Yes | 1C |
| weather_changed(weather: GameEnums.WeatherType) | (future) | (none currently) | weather: GameEnums.WeatherType | Yes | Future |
| player_interacted(target: Node) | Interactable | PrototypeScene | target: Node | No | 0 |
| player_moved(position: Vector2) | Player | (none currently) | position: Vector2 | No | 0 |
| quest_started(quest_id: String) | GameManager | (future QuestManager) | quest_id: String | Yes | 0/1H |
| quest_completed(quest_id: String) | GameManager | (future QuestManager) | quest_id: String | Yes | 0/1H |
| quest_failed(quest_id: String) | GameManager | (future QuestManager) | quest_id: String | Yes | 0/1H |
| animal_encountered(animal_id: String, breed_id: String, tier: GameEnums.TierId) | (future) | (none currently) | animal_id, breed_id, tier | Yes | 1G |
| animal_bond_changed(animal_id: String, bond: int) | (future) | (none currently) | animal_id, bond: int | Yes | 1G |
| cafe_reputation_changed(reputation: int) | (future) | (none currently) | reputation: int | Yes | 1F |
| cafe_level_changed(level: GameEnums.CafeLevel) | (future) | (none currently) | level: GameEnums.CafeLevel | Yes | Future |
| event_started(event_id: String) | (future) | (none currently) | event_id: String | Yes | Future |
| event_resolved(event_id: String, outcome: String) | (future) | (none currently) | event_id, outcome | Yes | Future |
| money_changed(amount: int) | (future) | (none currently) | amount: int (new total) | Yes | 1F |
| purchase_made(item_id: String, cost: int) | (future) | (none currently) | item_id, cost | Yes | Future |

## New Phase 1 Events

### Domain Events (mutate save state)

| Event | Publisher | Subscribers | Payload | Persistent? | Idempotency | Phase |
|-------|-----------|-------------|---------|-------------|-------------|-------|
| day_started(day: int) | TimeManager | ShopController, QuestManager, UI | day: int | Yes | Day only increments once per day_started emit; TimeManager guards against double-emit | 1C |
| day_ended(day: int) | TimeManager | QuestManager, SaveManager, UI | day: int | Yes | Day summary snapshot is idempotent; day_ended only fires once per day | 1I |
| shop_opened | ShopController | QuestManager, CustomerSpawner, UI | (none) | Yes (shop_status) | ShopController state machine rejects open-if-already-open | 1C |
| shop_closed | ShopController | QuestManager, CustomerSpawner, UI | (none) | Yes (shop_status) | ShopController state machine rejects close-if-already-closed | 1C |
| customer_spawned(customer_id: String) | CustomerSpawner | CustomerController, UI | customer_id: String | No (session) | N/A — session-only entity | 1D |
| order_created(order_id: String, customer_id: String, recipe_id: String) | OrderManager | QuestManager, UI | order_id, customer_id, recipe_id | No (session) | N/A — session-only entity | 1D |
| order_completed(order_id: String, recipe_id: String, reward: int) | OrderManager | QuestManager, EconomyManager, DaySummary, UI | order_id, recipe_id, reward: int | Yes (completed_order_ids_today) | completed_order_ids_today checked before append; duplicate order_id rejected | 1F |
| order_failed(order_id: String, reason: String) | OrderManager | QuestManager, UI | order_id, reason | No (session) | N/A — session-only entity | 1D |
| drink_prepared(order_id: String, recipe_id: String, correct: bool) | CoffeeStation | OrderManager, UI | order_id, recipe_id, correct: bool | No (session) | N/A — session-only state | 1E |
| pet_spawned(pet_instance_id: String, breed_id: String) | PetSpawner | PetEncounterController, UI | pet_instance_id, breed_id | No (session) | N/A — session-only entity | 1G |
| pet_discovered(pet_instance_id: String, breed_id: String) | PetEncounterController | QuestManager, DaySummary, GameManager | pet_instance_id, breed_id | Yes (discovered_pet_ids) | discovered_pet_ids checked before append; duplicate pet_instance_id rejected | 1G |
| pet_trust_changed(pet_instance_id: String, new_trust: int) | PetEncounterController | QuestManager, GameManager, UI | pet_instance_id, new_trust: int | Yes (pet_runtime_states) | Trust is set (not added); idempotent by replacement | 1G |
| quest_objective_progressed(quest_id: String, objective_id: String, count: int) | QuestManager | UI | quest_id, objective_id, count: int | Yes (quest_progress) | QuestManager checks current count before incrementing; completed objectives are not incremented | 1H |
| quest_completed(quest_id: String) | QuestManager | GameManager, UI, DaySummary | quest_id: String | Yes (completed_quest_ids) | completed_quest_ids checked; reward only granted if not already in quest_rewards_granted | 1H |
| money_changed(new_total: int) | GameManager | UI | new_total: int | Yes (money) | Money is set (not added); idempotent by replacement | 1F |
| reputation_changed(new_total: int) | GameManager | UI | new_total: int | Yes (cafe_reputation) | Reputation is set (not added); idempotent by replacement | 1F |

### UI Notification Events (no save mutation)

| Event | Publisher | Subscribers | Payload | Phase |
|-------|-----------|-------------|---------|-------|
| interaction_prompt_shown(label_key: String) | Interactable / Player | UI | label_key: String | 1B |
| interaction_prompt_hidden | Interactable / Player | UI | (none) | 1B |
| order_panel_opened(order_id: String) | OrderManager | UI | order_id: String | 1D |
| order_panel_closed | UI | (none) | (none) | 1D |
| day_summary_shown(summary: Dictionary) | DaySummary | UI | summary: Dictionary | 1I |

### Scene Lifecycle Events (existing, no changes)

| Event | Publisher | Subscribers | Payload | Phase |
|-------|-----------|-------------|---------|-------|
| scene_change_requested(scene_path: String, spawn_point: String) | SceneManager | (transition effects) | scene_path, spawn_point | 0 |
| scene_changed(scene_path: String) | SceneManager | (scene-specific init) | scene_path: String | 0 |

### Debug Events (existing, no changes)

| Event | Publisher | Subscribers | Payload | Phase |
|-------|-----------|-------------|---------|-------|
| game_mode_changed(mode: GameEnums.GameMode) | GameManager | (debug overlay) | mode: GameEnums.GameMode | 0 |

## Events Deferred Beyond Phase 1

| Event | Reason | Future Phase |
|-------|--------|-------------|
| weather_changed | Weather system not in Phase 1 minimum loop | Phase 2+ |
| cafe_level_changed | Shop upgrades not in Phase 1 | Phase 2+ |
| event_started / event_resolved | Crisis events not in Phase 1 | Phase 2+ |
| purchase_made | Shop economy expansion not in Phase 1 | Phase 2+ |
| game_paused / game_resumed | Pause menu not in Phase 1 | Phase 2+ |
| animal_bond_changed | Renamed to pet_trust_changed for Phase 1 clarity. animal_bond_changed may be deprecated. | Phase 2+ |

## Idempotency Rules Summary

| Pattern | Rule |
|---------|------|
| List append (completed_order_ids, discovered_pet_ids, completed_quest_ids) | Check `if not list.has(id)` before append |
| Count increment (quest_objective_progressed) | Check `if quest_progress[obj_id] < required_count` before increment |
| Reward granting (quest rewards, order rewards) | Check `if not quest_rewards_granted.contains(reward_id)` before granting |
| State set (money, reputation, trust) | Set absolute value, not delta. Idempotent by replacement. |
| State machine transition (shop_status) | Reject invalid transitions. State machine enforces idempotency. |

## EventBus Usage Rules

1. **Do not emit events for internal state changes** within a single system. Use direct calls.
2. **Do emit events when a state change affects another system's domain.**
3. **Do not subscribe to events you emit.** This creates loops.
4. **Do not pass Node references in events** that cross scene boundaries. Pass IDs.
5. **Do not use EventBus as a replacement for function return values.** Events are fire-and-forget.

# Phase 1 Save Schema Contract

## Purpose

Defines the minimum save schema extension required for Phase 1. Compares with the existing Phase 0 schema and recommends the smallest compatible extension.

## Current Phase 0 Schema

The existing `SaveData` class (`scripts/core/SaveData.gd`) serializes to:

```json
{
    "save_version": 1,
    "game_version": "0.1.0-phase0",
    "slot_id": "slot_1",
    "timestamp": "2025-07-11T12:00:00Z",
    "world_state": {
        "current_scene": "res://scenes/world/PrototypeScene.tscn",
        "current_day": 1,
        "current_time_phase": 0,
        "current_season": 0,
        "current_weather": 0
    },
    "cafe_state": {
        "cafe_level": 0,
        "cafe_reputation": 0,
        "money": 500,
        "cat_reputation": 0,
        "dog_reputation": 0
    },
    "animal_instances": [],
    "quest_runtime": {
        "quest_status": {},
        "story_flags": {}
    },
    "event_runtime": {
        "event_cooldowns": {},
        "event_history": []
    },
    "journal": {
        "discovered": [],
        "entries": []
    },
    "settings": {}
}
```

## Proposed Phase 1 Schema Extension

The schema extends the existing structure with new fields. Existing fields remain unchanged. Unknown fields are preserved (forward-compatible).

```json
{
    "save_version": 2,
    "game_version": "0.2.0-phase1",
    "slot_id": "slot_1",
    "timestamp": "2025-07-11T12:00:00Z",
    "world_state": {
        "current_scene": "res://scenes/world/PrototypeScene.tscn",
        "current_day": 1,
        "current_time_phase": 0,
        "current_season": 0,
        "current_weather": 0
    },
    "cafe_state": {
        "cafe_level": 0,
        "cafe_reputation": 0,
        "money": 500,
        "cat_reputation": 0,
        "dog_reputation": 0
    },
    "shop_state": {
        "status": "closed",
        "unlocked_menu_ids": ["americano"]
    },
    "animal_instances": [],
    "pet_state": {
        "discovered_pet_ids": [],
        "pet_runtime_states": []
    },
    "quest_runtime": {
        "quest_status": {},
        "story_flags": {},
        "quest_progress": {},
        "completed_quest_ids": [],
        "quest_rewards_granted": []
    },
    "day_summary": {
        "completed_order_ids": [],
        "revenue": 0,
        "orders_served": 0,
        "animals_discovered": 0
    },
    "event_runtime": {
        "event_cooldowns": {},
        "event_history": []
    },
    "journal": {
        "discovered": [],
        "entries": []
    },
    "settings": {}
}
```

## Field Specification

### New Fields

| Field | Type | Required | Default | Validation | Phase |
|-------|------|----------|---------|------------|-------|
| shop_state.status | String | Yes | "closed" | Must be one of: "closed", "opening", "open", "serving", "closing", "day_ended" | 1C |
| shop_state.unlocked_menu_ids | Array[String] | Yes | ["americano"] | Each ID must exist in DataManager "menu_items" | 1D |
| pet_state.discovered_pet_ids | Array[String] | Yes | [] | Each ID must be a valid pet_instance_id format | 1G |
| pet_state.pet_runtime_states | Array[Dictionary] | Yes | [] | Each entry must have: pet_instance_id, breed_id, tier, trust | 1G |
| quest_runtime.quest_progress | Dictionary | Yes | {} | Keys are quest_id, values are Dictionary of objective_id -> count | 1H |
| quest_runtime.completed_quest_ids | Array[String] | Yes | [] | Each ID must exist in DataManager "quests" | 1H |
| quest_runtime.quest_rewards_granted | Array[String] | Yes | [] | Each entry is a reward identifier | 1H |
| day_summary.completed_order_ids | Array[String] | Yes | [] | Unique within the array | 1I |
| day_summary.revenue | int | Yes | 0 | >= 0 | 1I |
| day_summary.orders_served | int | Yes | 0 | >= 0 | 1I |
| day_summary.animals_discovered | int | Yes | 0 | >= 0 | 1I |

### Existing Fields (Unchanged)

| Field | Type | Required | Default | Validation |
|-------|------|----------|---------|------------|
| save_version | int | Yes | 2 | >= 1 |
| game_version | String | Yes | "0.2.0-phase1" | Non-empty |
| slot_id | String | Yes | "slot_1" | Non-empty |
| timestamp | String | No | "" | ISO 8601 format |
| world_state.current_scene | String | Yes | "" | Must be a valid scene path |
| world_state.current_day | int | Yes | 1 | >= 1 |
| world_state.current_time_phase | int | Yes | 0 | 0-3 |
| world_state.current_season | int | Yes | 0 | 0-2 |
| world_state.current_weather | int | Yes | 0 | 0-6 |
| cafe_state.cafe_level | int | Yes | 0 | 0-3 |
| cafe_state.cafe_reputation | int | Yes | 0 | >= 0 |
| cafe_state.money | int | Yes | 0 | >= 0 |
| cafe_state.cat_reputation | int | Yes | 0 | >= 0 |
| cafe_state.dog_reputation | int | Yes | 0 | >= 0 |
| animal_instances | Array | Yes | [] | (Deprecated — superseded by pet_state.pet_runtime_states in Phase 1) |
| quest_runtime.quest_status | Dictionary | Yes | {} | (Deprecated — superseded by quest_progress + completed_quest_ids) |
| quest_runtime.story_flags | Dictionary | Yes | {} | |
| event_runtime.event_cooldowns | Dictionary | Yes | {} | |
| event_runtime.event_history | Array | Yes | [] | |
| journal.discovered | Array | Yes | [] | |
| journal.entries | Array | Yes | [] | |
| settings | Dictionary | Yes | {} | |

## Save Version Decision

**The save version MUST increment from 1 to 2 when the Phase 1 schema becomes active.**

Rationale:
- The schema adds new required fields with no Phase 0 equivalent.
- A v1 save loaded by Phase 1 code needs migration to populate defaults for new fields.
- Keeping version 1 would make it impossible to distinguish between Phase 0 saves (without shop_state) and Phase 1 saves (with shop_state).

### Migration Strategy (v1 -> v2)

```gdscript
static func _migrate_v1_to_v2(save: SaveData) -> SaveData:
    # Add Phase 1 defaults for new fields
    save.shop_status = "closed"
    save.unlocked_menu_ids = ["americano"]
    save.discovered_pet_ids = []
    save.pet_runtime_states = save.animal_instances  # Migrate old animal_instances
    save.quest_progress = {}
    save.completed_quest_ids = []
    save.quest_rewards_granted = []
    save.day_completed_order_ids = []
    save.day_revenue = 0
    save.day_orders_served = 0
    save.day_animals_discovered = 0
    save.save_version = 2
    AppLogger.info("SaveMigration", "Migrated save from v1 to v2")
    return save
```

### Backward Compatibility

- v1 saves can be loaded and migrated to v2 automatically.
- v2 saves cannot be loaded by Phase 0 code (version rejection — existing behavior).
- Unknown fields in v2 saves are preserved (forward-compatible).

## Pet Runtime State Schema

Each entry in `pet_state.pet_runtime_states`:

```json
{
    "pet_instance_id": "pet_0001",
    "breed_id": "cat_orange_tabby",
    "tier": "common",
    "personality_id": "friendly",
    "trait_ids": ["curious"],
    "ability_ids": [],
    "discovered": true,
    "trust": 0,
    "first_encounter_day": 1,
    "last_encounter_day": 1,
    "current_location_id": "cafe_exterior"
}
```

| Field | Type | Persistent | Category |
|-------|------|-----------|----------|
| pet_instance_id | String | Yes | Generated runtime |
| breed_id | String | Yes | Static definition reference |
| tier | String | Yes | Generated runtime |
| personality_id | String | Yes | Generated runtime |
| trait_ids | Array[String] | Yes | Generated runtime |
| ability_ids | Array[String] | Yes | Generated runtime |
| discovered | bool | Yes | Runtime state |
| trust | int | Yes | Runtime state |
| first_encounter_day | int | Yes | Runtime state |
| last_encounter_day | int | Yes | Runtime state |
| current_location_id | String | Yes | Runtime state |

## Edge Cases

### Saving During an Active Order

Active orders are session-only and NOT persisted. If the player saves during an active order:
1. The order is abandoned (not written to save).
2. `day_summary.completed_order_ids` only contains already-completed orders.
3. On reload, the customer and order do not exist. The player must wait for a new customer.
4. No duplicate reward is possible because the order was never completed.

### Saving During a Scene Transition

1. `SaveManager._build_save_data()` reads `GameManager.current_save` for persistent state.
2. Scene-specific session state (customer nodes, active orders) is not in `current_save`.
3. `world_state.current_scene` stores the destination scene path (set by SceneManager before transition).
4. On reload, the player spawns at `safe_spawn_point` in the saved scene.

### Safe Recovery When a Runtime Entity No Longer Exists

1. `pet_state.pet_runtime_states` stores all data needed to reconstruct a pet encounter.
2. If a pet's `current_location_id` no longer matches the loaded scene, the pet is dormant until the player visits that location.
3. `quest_progress` stores objective counts. If a quest objective references a scene entity that no longer exists, the objective remains at its current count (no regression).
4. `day_summary.completed_order_ids` are historical records. They are never replayed.

### Duplicate Reward Prevention

| Scenario | Prevention Mechanism |
|----------|---------------------|
| Reload after completing a quest | `completed_quest_ids` checked before granting rewards. `quest_rewards_granted` checked before granting individual rewards. |
| Reload after completing an order | Orders are session-only. Completed orders are in `day_summary.completed_order_ids`. On reload, no active orders exist. |
| Reload after discovering a pet | `discovered_pet_ids` checked before emitting `pet_discovered`. Duplicate discovery is silently ignored. |
| Reload after gaining trust | `pet_runtime_states[].trust` is an absolute value, not a delta. Setting it again to the same value is idempotent. |

### Duplicate Quest Completion Prevention

1. `QuestManager` checks `completed_quest_ids.has(quest_id)` before processing completion.
2. If already completed, `quest_completed` event is NOT emitted.
3. Rewards are NOT granted again.
4. The quest remains in `completed_quest_ids` permanently.

## Save Validation Extension

The existing `SaveData.validate()` function must be extended with:

```gdscript
# Shop state validation
if shop_status != "closed" and shop_status != "opening" and shop_status != "open" \
    and shop_status != "serving" and shop_status != "closing" and shop_status != "day_ended":
    errors.append("shop_status must be a valid state")

# Day summary validation
if day_revenue < 0:
    errors.append("day_revenue must not be negative")
if day_orders_served < 0:
    errors.append("day_orders_served must not be negative")
if day_animals_discovered < 0:
    errors.append("day_animals_discovered must not be negative")

# Pet state validation
for pet_state in pet_runtime_states:
    if pet_state.trust < 0:
        errors.append("pet trust must not be negative")
```

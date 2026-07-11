# Data Schema — Brewway: Coffee & Paws

## 1. Overview

All content is defined as JSON files in `data/` subdirectories. Each file represents one content entry with a stable `id`. The DataManager loads all JSON files at boot, parses them into typed Resource objects, and caches them by ID.

All references between content entries use stable IDs, never display names. Display text uses localization keys.

## 2. Breed Data

**Directory:** `data/breeds/`
**Resource class:** `BreedData`

```json
{
    "id": "cat_orange_tabby",
    "display_name_key": "breed.cat_orange_tabby.name",
    "description_key": "breed.cat_orange_tabby.desc",
    "animal_type": "cat",
    "base_spawn_weight": 100,
    "base_traits": ["curious"],
    "visual_variants": ["classic", "mackerel", "spotted"],
    "min_cafe_level": 1
}
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| id | String | Yes | Stable unique identifier |
| display_name_key | String | Yes | Localization key for display name |
| description_key | String | No | Localization key for description |
| animal_type | String | Yes | "cat" or "dog" |
| base_spawn_weight | int | Yes | Base weight for spawn rolls (≥0) |
| base_traits | Array<String> | No | Trait IDs this breed tends to have |
| visual_variants | Array<String> | No | Visual variant identifiers |
| min_cafe_level | int | Yes | Minimum cafe level for this breed to appear (1-4) |

## 3. Tier Data

**Directory:** `data/tiers/`
**Resource class:** `TierData`

```json
{
    "id": "common",
    "display_name_key": "tier.common.name",
    "weight": 55,
    "trait_capacity": 1,
    "ability_capacity": 0,
    "visual_variation_multiplier": 1.0,
    "story_potential": 1
}
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| id | String | Yes | One of: common, uncommon, rare, epic, legendary |
| display_name_key | String | Yes | Localization key |
| weight | int | Yes | Spawn weight (≥0) |
| trait_capacity | int | Yes | Max traits an animal of this tier can have (≥0) |
| ability_capacity | int | Yes | Max abilities (≥0) |
| visual_variation_multiplier | float | No | Multiplier for visual variant count |
| story_potential | int | No | Narrative importance (1-5) |

## 4. Personality Data

**Directory:** `data/personalities/`
**Resource class:** `PersonalityData`

```json
{
    "id": "friendly",
    "display_name_key": "personality.friendly.name",
    "description_key": "personality.friendly.desc",
    "trait_affinities": { "loyal": 1.5, "curious": 1.2 },
    "behavior_modifiers": { "approach_speed": 1.3, "trust_gain_rate": 1.2 }
}
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| id | String | Yes | Stable unique identifier |
| display_name_key | String | Yes | Localization key |
| description_key | String | No | Localization key |
| trait_affinities | Dictionary<String, float> | No | Trait ID → weight multiplier |
| behavior_modifiers | Dictionary | No | Behavior parameter modifiers |

## 5. Trait Data

**Directory:** `data/traits/`
**Resource class:** `TraitData`

```json
{
    "id": "curious",
    "display_name_key": "trait.curious.name",
    "description_key": "trait.curious.desc",
    "category": "exploration",
    "incompatible_traits": ["calm"],
    "effect": { "type": "encounter_rate_bonus", "magnitude": 0.10, "target": "self" }
}
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| id | String | Yes | Stable unique identifier |
| display_name_key | String | Yes | Localization key |
| description_key | String | No | Localization key |
| category | String | No | Trait category |
| incompatible_traits | Array<String> | No | Trait IDs that cannot coexist with this one |
| effect | Dictionary | No | Effect definition (see Effect Schema) |

## 6. Ability Data

**Directory:** `data/abilities/`
**Resource class:** `AbilityData`

```json
{
    "id": "greet",
    "display_name_key": "ability.greet.name",
    "description_key": "ability.greet.desc",
    "category": "social",
    "min_bond_level": 1,
    "effect": { "type": "customer_mood_bonus", "magnitude": 5, "target": "area" }
}
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| id | String | Yes | Stable unique identifier |
| display_name_key | String | Yes | Localization key |
| description_key | String | No | Localization key |
| category | String | No | Ability category |
| min_bond_level | int | Yes | Minimum bond level to unlock (≥0) |
| effect | Dictionary | No | Effect definition (see Effect Schema) |

## 7. Menu Item Data

**Directory:** `data/menu/`
**Resource class:** `MenuItemData`

```json
{
    "id": "latte",
    "display_name_key": "menu.latte.name",
    "description_key": "menu.latte.desc",
    "base_price": 50,
    "ingredients": ["espresso", "milk", "foam"],
    "difficulty": 2,
    "category": "coffee",
    "unlock_cafe_level": 1
}
```

## 8. Quest Data

**Directory:** `data/quests/`
**Resource class:** `QuestData`

```json
{
    "id": "chapter1_the_light",
    "display_name_key": "quest.chapter1_the_light.name",
    "description_key": "quest.chapter1_the_light.desc",
    "chapter": 1,
    "prerequisites": [],
    "objectives": [
        { "id": "enter_shop", "type": "reach_location", "target": "cafe_interior" }
    ],
    "rewards": { "money": 100, "reputation": 10 },
    "flags_set": ["chapter1_complete", "cafe_opened"],
    "flags_required": []
}
```

Valid objective types: `reach_location`, `interact`, `serve_customer`, `collect`, `talk`.

## 9. Event Data

**Directory:** `data/events/`
**Resource class:** `EventData`

```json
{
    "id": "flood",
    "display_name_key": "event.flood.name",
    "description_key": "event.flood.desc",
    "event_type": "crisis",
    "trigger_conditions": { "weather": "heavy_rain", "min_day": 3 },
    "cooldown": 14,
    "possible_outcomes": [ { "id": "repair_quickly", "cost": 200 } ],
    "effects": [ { "type": "cafe_closed", "duration": 1 } ]
}
```

Valid event types: `crisis`, `community`, `seasonal`, `weather`.

## 10. Weather Data

**Directory:** `data/weather/`
**Resource class:** `WeatherData`

```json
{
    "id": "light_rain",
    "display_name_key": "weather.light_rain.name",
    "customer_modifier": 0.7,
    "animal_modifier": 1.3,
    "visual_effects": ["rain_particles", "puddles"],
    "is_crisis_trigger": false
}
```

Valid weather IDs: `clear`, `cloudy`, `light_rain`, `heavy_rain`, `storm`, `heat_wave`, `cold_morning`.

## 11. Season Data

**Directory:** `data/seasons/`
**Resource class:** `SeasonData`

```json
{
    "id": "summer",
    "display_name_key": "season.summer.name",
    "weather_weights": { "clear": 50, "cloudy": 25, "light_rain": 15 },
    "duration_days": 14
}
```

Valid season IDs: `summer`, `rainy`, `winter`.

## 12. Location Data

**Directory:** `data/locations/`
**Resource class:** `LocationData`

```json
{
    "id": "cafe_interior",
    "display_name_key": "location.cafe_interior.name",
    "scene_path": "res://scenes/world/PrototypeScene.tscn",
    "animal_spawn_weights": { "cat_orange_tabby": 60, "dog_thai_dog": 40 },
    "npc_ids": ["npc_barista_mentor"],
    "transition_points": [ { "id": "to_exterior", "target_scene": "...", "target_spawn": "from_interior" } ],
    "spawn_points": [ { "id": "default", "position": { "x": 320, "y": 360 } } ],
    "interaction_points": [ { "id": "coffee_machine", "position": { "x": 200, "y": 200 } } ]
}
```

## 13. Effect Schema

Effects are used in traits, abilities, and events:

```json
{
    "type": "encounter_rate_bonus",
    "magnitude": 0.10,
    "target": "self"
}
```

| Field | Type | Required | Valid Values |
|-------|------|----------|-------------|
| type | String | Yes | trust_gain_bonus, encounter_rate_bonus, patience_bonus, speed_bonus, customer_mood_bonus, item_find_chance, patience_restore, weather_forecast, cafe_closed, money_cost |
| magnitude | float/int | No | Numeric effect strength |
| target | String | No | self, area, customer, player |

## 14. Save Data Schema

See [TECHNICAL_ARCHITECTURE.md](TECHNICAL_ARCHITECTURE.md) Section 6 for the save contract.

## 15. Validation Rules

The Data Validator checks for:

- Duplicate IDs within a data type
- Missing cross-references (breed → trait, quest → quest, location → breed, etc.)
- Invalid enum values (animal_type, event_type, weather IDs, season IDs, tier IDs)
- Negative weights
- Incompatible traits (symmetric incompatibility check)
- Missing localization keys (display_name_key must be non-empty)
- Invalid scene paths (must exist via ResourceLoader)
- Circular quest dependencies (DFS cycle detection)
- Malformed effect definitions (invalid type, target, or non-numeric magnitude)

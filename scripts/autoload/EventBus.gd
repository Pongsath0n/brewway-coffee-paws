extends Node

## Central event bus for cross-system communication.
## Systems emit and listen to signals here instead of holding
## direct references to each other, avoiding circular dependencies.
##
## Signal naming convention: <domain>_<action>
## Example: data_loaded, save_completed, scene_changed

# --- Data signals ---
signal data_loaded(data_type: String)
signal data_load_failed(data_type: String, reason: String)

# --- Save signals ---
signal save_completed(slot_id: String)
signal save_failed(slot_id: String, reason: String)
signal load_completed(slot_id: String)
signal load_failed(slot_id: String, reason: String)

# --- Scene signals ---
signal scene_change_requested(scene_path: String, spawn_point: String)
signal scene_changed(scene_path: String)

# --- Game state signals ---
signal game_mode_changed(mode: GameEnums.GameMode)
signal game_paused
signal game_resumed
signal new_game_started(slot_id: String)

# --- Time signals ---
signal time_phase_changed(phase: GameEnums.TimePhase)
signal day_advanced(day: int)

# --- Weather signals ---
signal weather_changed(weather: GameEnums.WeatherType)

# --- Player signals ---
signal player_interacted(target: Node)
signal player_moved(position: Vector2)

# --- Quest signals ---
signal quest_started(quest_id: String)
signal quest_completed(quest_id: String)
signal quest_failed(quest_id: String)

# --- Animal signals ---
signal animal_encountered(animal_id: String, breed_id: String, tier: GameEnums.TierId)
signal animal_bond_changed(animal_id: String, bond: int)

# --- Cafe signals ---
signal cafe_reputation_changed(reputation: int)
signal cafe_level_changed(level: GameEnums.CafeLevel)

# --- Event signals ---
signal event_started(event_id: String)
signal event_resolved(event_id: String, outcome: String)

# --- Economy signals ---
signal money_changed(amount: int)
signal purchase_made(item_id: String, cost: int)

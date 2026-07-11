class_name SaveData
extends RefCounted

## Versioned save data contract for Brewway: Coffee & Paws.
## Only serializable domain state is stored — never Node references
## or runtime memory addresses.
##
## All persisted records use stable IDs. Unknown fields in loaded
## saves are preserved, not silently discarded.

var save_version: int = GameConstants.SAVE_VERSION
var game_version: String = GameConstants.GAME_VERSION
var slot_id: String = "slot_1"
var timestamp: String = ""

# World state
var current_scene: String = ""
var current_day: int = 1
var current_time_phase: int = GameEnums.TimePhase.MORNING
var current_season: int = GameEnums.Season.SUMMER
var current_weather: int = GameEnums.WeatherType.CLEAR

# Cafe state
var cafe_level: int = GameEnums.CafeLevel.LEVEL_1
var cafe_reputation: int = 0
var money: int = 0
var cat_reputation: int = 0
var dog_reputation: int = 0

# Animal instances (runtime state of encountered/resident animals)
var animal_instances: Array = []

# Quest runtime
var quest_status: Dictionary = {}
var story_flags: Dictionary = {}

# Event runtime
var event_cooldowns: Dictionary = {}
var event_history: Array = []

# Journal
var journal_discovered: Array = []
var journal_entries: Array = []

# Settings
var settings: Dictionary = {}


func to_dict() -> Dictionary:
	return {
		"save_version": save_version,
		"game_version": game_version,
		"slot_id": slot_id,
		"timestamp": timestamp,
		"world_state": {
			"current_scene": current_scene,
			"current_day": current_day,
			"current_time_phase": current_time_phase,
			"current_season": current_season,
			"current_weather": current_weather,
		},
		"cafe_state": {
			"cafe_level": cafe_level,
			"cafe_reputation": cafe_reputation,
			"money": money,
			"cat_reputation": cat_reputation,
			"dog_reputation": dog_reputation,
		},
		"animal_instances": animal_instances,
		"quest_runtime": {
			"quest_status": quest_status,
			"story_flags": story_flags,
		},
		"event_runtime": {
			"event_cooldowns": event_cooldowns,
			"event_history": event_history,
		},
		"journal": {
			"discovered": journal_discovered,
			"entries": journal_entries,
		},
		"settings": settings,
	}


static func from_dict(data: Dictionary) -> SaveData:
	var save := SaveData.new()
	save.save_version = int(data.get("save_version", GameConstants.SAVE_VERSION))
	save.game_version = str(data.get("game_version", "0.0.0"))
	save.slot_id = str(data.get("slot_id", "slot_1"))
	save.timestamp = str(data.get("timestamp", ""))

	var world: Dictionary = data.get("world_state", {})
	save.current_scene = str(world.get("current_scene", ""))
	save.current_day = int(world.get("current_day", 1))
	save.current_time_phase = int(world.get("current_time_phase", GameEnums.TimePhase.MORNING))
	save.current_season = int(world.get("current_season", GameEnums.Season.SUMMER))
	save.current_weather = int(world.get("current_weather", GameEnums.WeatherType.CLEAR))

	var cafe: Dictionary = data.get("cafe_state", {})
	save.cafe_level = int(cafe.get("cafe_level", GameEnums.CafeLevel.LEVEL_1))
	save.cafe_reputation = int(cafe.get("cafe_reputation", 0))
	save.money = int(cafe.get("money", 0))
	save.cat_reputation = int(cafe.get("cat_reputation", 0))
	save.dog_reputation = int(cafe.get("dog_reputation", 0))

	save.animal_instances = data.get("animal_instances", [])

	var quest_rt: Dictionary = data.get("quest_runtime", {})
	save.quest_status = quest_rt.get("quest_status", {})
	save.story_flags = quest_rt.get("story_flags", {})

	var event_rt: Dictionary = data.get("event_runtime", {})
	save.event_cooldowns = event_rt.get("event_cooldowns", {})
	save.event_history = event_rt.get("event_history", [])

	var journal: Dictionary = data.get("journal", {})
	save.journal_discovered = journal.get("discovered", [])
	save.journal_entries = journal.get("entries", [])

	save.settings = data.get("settings", {})
	return save


func validate() -> Array[String]:
	var errors: Array[String] = []
	if save_version < 1:
		errors.append("save_version must be >= 1")
	if slot_id.is_empty():
		errors.append("slot_id must not be empty")
	if money < 0:
		errors.append("money must not be negative")
	if cafe_reputation < 0:
		errors.append("cafe_reputation must not be negative")
	if cat_reputation < 0:
		errors.append("cat_reputation must not be negative")
	if dog_reputation < 0:
		errors.append("dog_reputation must not be negative")
	if current_day < 1:
		errors.append("current_day must be >= 1")
	if cafe_level < 0 or cafe_level > 3:
		errors.append("cafe_level must be 0-3")
	if current_time_phase < 0 or current_time_phase > 3:
		errors.append("current_time_phase must be 0-3")
	if current_season < 0 or current_season > 2:
		errors.append("current_season must be 0-2")
	if current_weather < 0 or current_weather > 6:
		errors.append("current_weather must be 0-6")
	return errors

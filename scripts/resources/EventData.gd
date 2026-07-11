class_name EventData
extends Resource

## Data definition for a game event (crisis, community, seasonal, weather).
## Events have trigger conditions, cooldowns, possible outcomes,
## and effects. The architecture supports multiple player responses
## and persistent consequences.

@export var id: String = ""
@export var display_name_key: String = ""
@export var description_key: String = ""
@export var event_type: GameEnums.EventType = GameEnums.EventType.CRISIS
@export var trigger_conditions: Dictionary = {}
@export var cooldown: int = 0
@export var possible_outcomes: Array[Dictionary] = []
@export var effects: Array[Dictionary] = []


static func from_dict(data: Dictionary) -> EventData:
	var resource := EventData.new()
	resource.id = data.get("id", "")
	resource.display_name_key = data.get("display_name_key", "")
	resource.description_key = data.get("description_key", "")
	resource.event_type = GameEnums.event_type_from_string(data.get("event_type", "crisis"))
	resource.trigger_conditions = data.get("trigger_conditions", {})
	resource.cooldown = int(data.get("cooldown", 0))
	resource.possible_outcomes.assign(data.get("possible_outcomes", []))
	resource.effects.assign(data.get("effects", []))
	return resource


func to_dict() -> Dictionary:
	return {
		"id": id,
		"display_name_key": display_name_key,
		"description_key": description_key,
		"event_type": GameEnums.EventType.keys()[event_type].to_lower(),
		"trigger_conditions": trigger_conditions,
		"cooldown": cooldown,
		"possible_outcomes": possible_outcomes,
		"effects": effects,
	}

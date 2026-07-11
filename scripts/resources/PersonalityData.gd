class_name PersonalityData
extends Resource

## Data definition for an animal personality type.
## Personalities influence trait affinities and behavior modifiers.

@export var id: String = ""
@export var display_name_key: String = ""
@export var description_key: String = ""
@export var trait_affinities: Dictionary = {}
@export var behavior_modifiers: Dictionary = {}


static func from_dict(data: Dictionary) -> PersonalityData:
	var resource := PersonalityData.new()
	resource.id = data.get("id", "")
	resource.display_name_key = data.get("display_name_key", "")
	resource.description_key = data.get("description_key", "")
	var ta: Dictionary = data.get("trait_affinities", {})
	for key in ta.keys():
		resource.trait_affinities[key] = float(ta[key])
	resource.behavior_modifiers = data.get("behavior_modifiers", {})
	return resource


func to_dict() -> Dictionary:
	return {
		"id": id,
		"display_name_key": display_name_key,
		"description_key": description_key,
		"trait_affinities": trait_affinities,
		"behavior_modifiers": behavior_modifiers,
	}

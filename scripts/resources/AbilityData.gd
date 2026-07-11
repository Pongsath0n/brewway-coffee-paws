class_name AbilityData
extends Resource

## Data definition for an animal ability.
## Abilities are unlocked based on tier capacity and bond level.
## Abilities provide gameplay effects, not raw stat boosts.

@export var id: String = ""
@export var display_name_key: String = ""
@export var description_key: String = ""
@export var category: String = ""
@export var min_bond_level: int = 0
@export var effect: Dictionary = {}


static func from_dict(data: Dictionary) -> AbilityData:
	var resource := AbilityData.new()
	resource.id = data.get("id", "")
	resource.display_name_key = data.get("display_name_key", "")
	resource.description_key = data.get("description_key", "")
	resource.category = data.get("category", "")
	resource.min_bond_level = int(data.get("min_bond_level", 0))
	resource.effect = data.get("effect", {})
	return resource


func to_dict() -> Dictionary:
	return {
		"id": id,
		"display_name_key": display_name_key,
		"description_key": description_key,
		"category": category,
		"min_bond_level": min_bond_level,
		"effect": effect,
	}

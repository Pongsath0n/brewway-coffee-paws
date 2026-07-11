class_name TraitData
extends Resource

## Data definition for an animal trait.
## Traits are assigned based on tier capacity and personality affinities.
## Some traits are mutually incompatible.

@export var id: String = ""
@export var display_name_key: String = ""
@export var description_key: String = ""
@export var category: String = ""
@export var incompatible_traits: Array[String] = []
@export var effect: Dictionary = {}


static func from_dict(data: Dictionary) -> TraitData:
	var resource := TraitData.new()
	resource.id = data.get("id", "")
	resource.display_name_key = data.get("display_name_key", "")
	resource.description_key = data.get("description_key", "")
	resource.category = data.get("category", "")
	resource.incompatible_traits.assign(data.get("incompatible_traits", []))
	resource.effect = data.get("effect", {})
	return resource


func to_dict() -> Dictionary:
	return {
		"id": id,
		"display_name_key": display_name_key,
		"description_key": description_key,
		"category": category,
		"incompatible_traits": incompatible_traits,
		"effect": effect,
	}

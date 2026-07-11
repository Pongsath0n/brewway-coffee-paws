class_name BreedData
extends Resource

## Data definition for an animal breed template.
## Breed quantity is intentionally limited (~12 in V1).
## Variety comes from tier, traits, abilities, and relationships.

@export var id: String = ""
@export var display_name_key: String = ""
@export var description_key: String = ""
@export var animal_type: GameEnums.AnimalType = GameEnums.AnimalType.CAT
@export var base_spawn_weight: int = 100
@export var base_traits: Array[String] = []
@export var visual_variants: Array[String] = []
@export var min_cafe_level: int = 1


static func from_dict(data: Dictionary) -> BreedData:
	var resource := BreedData.new()
	resource.id = data.get("id", "")
	resource.display_name_key = data.get("display_name_key", "")
	resource.description_key = data.get("description_key", "")
	resource.animal_type = GameEnums.animal_type_from_string(data.get("animal_type", "cat"))
	resource.base_spawn_weight = int(data.get("base_spawn_weight", 100))
	resource.base_traits.assign(data.get("base_traits", []))
	resource.visual_variants.assign(data.get("visual_variants", []))
	resource.min_cafe_level = int(data.get("min_cafe_level", 1))
	return resource


func to_dict() -> Dictionary:
	return {
		"id": id,
		"display_name_key": display_name_key,
		"description_key": description_key,
		"animal_type": GameEnums.AnimalType.keys()[animal_type].to_lower(),
		"base_spawn_weight": base_spawn_weight,
		"base_traits": base_traits,
		"visual_variants": visual_variants,
		"min_cafe_level": min_cafe_level,
	}

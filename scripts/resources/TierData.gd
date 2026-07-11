class_name TierData
extends Resource

## Data definition for an animal tier.
## Tier influences rarity, trait/ability capacity, visual variation,
## and story potential. Legendary encounters require meaningful conditions,
## not raw random chance.

@export var id: String = ""
@export var display_name_key: String = ""
@export var tier: GameEnums.TierId = GameEnums.TierId.COMMON
@export var weight: int = 55
@export var trait_capacity: int = 1
@export var ability_capacity: int = 0
@export var visual_variation_multiplier: float = 1.0
@export var story_potential: int = 1


static func from_dict(data: Dictionary) -> TierData:
	var resource := TierData.new()
	resource.id = data.get("id", "")
	resource.display_name_key = data.get("display_name_key", "")
	resource.tier = GameEnums.tier_from_string(data.get("id", "common"))
	resource.weight = int(data.get("weight", 55))
	resource.trait_capacity = int(data.get("trait_capacity", 1))
	resource.ability_capacity = int(data.get("ability_capacity", 0))
	resource.visual_variation_multiplier = float(data.get("visual_variation_multiplier", 1.0))
	resource.story_potential = int(data.get("story_potential", 1))
	return resource


func to_dict() -> Dictionary:
	return {
		"id": id,
		"display_name_key": display_name_key,
		"weight": weight,
		"trait_capacity": trait_capacity,
		"ability_capacity": ability_capacity,
		"visual_variation_multiplier": visual_variation_multiplier,
		"story_potential": story_potential,
	}

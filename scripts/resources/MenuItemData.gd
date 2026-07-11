class_name MenuItemData
extends Resource

## Data definition for a cafe menu item.
## Menu items are selected daily and prepared through coffee mini-games.

@export var id: String = ""
@export var display_name_key: String = ""
@export var description_key: String = ""
@export var base_price: int = 0
@export var ingredients: Array[String] = []
@export var difficulty: int = 1
@export var category: String = ""
@export var unlock_cafe_level: int = 1


static func from_dict(data: Dictionary) -> MenuItemData:
	var resource := MenuItemData.new()
	resource.id = data.get("id", "")
	resource.display_name_key = data.get("display_name_key", "")
	resource.description_key = data.get("description_key", "")
	resource.base_price = int(data.get("base_price", 0))
	resource.ingredients.assign(data.get("ingredients", []))
	resource.difficulty = int(data.get("difficulty", 1))
	resource.category = data.get("category", "")
	resource.unlock_cafe_level = int(data.get("unlock_cafe_level", 1))
	return resource


func to_dict() -> Dictionary:
	return {
		"id": id,
		"display_name_key": display_name_key,
		"description_key": description_key,
		"base_price": base_price,
		"ingredients": ingredients,
		"difficulty": difficulty,
		"category": category,
		"unlock_cafe_level": unlock_cafe_level,
	}

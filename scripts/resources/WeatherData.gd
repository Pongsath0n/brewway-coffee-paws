class_name WeatherData
extends Resource

## Data definition for a weather type.
## Weather influences customer spawn, customer demand, animal spawn,
## cafe operation, events, and ambient presentation.

@export var id: String = ""
@export var display_name_key: String = ""
@export var weather_type: GameEnums.WeatherType = GameEnums.WeatherType.CLEAR
@export var customer_modifier: float = 1.0
@export var animal_modifier: float = 1.0
@export var visual_effects: Array[String] = []
@export var is_crisis_trigger: bool = false


static func from_dict(data: Dictionary) -> WeatherData:
	var resource := WeatherData.new()
	resource.id = data.get("id", "")
	resource.display_name_key = data.get("display_name_key", "")
	resource.weather_type = GameEnums.weather_from_string(data.get("id", "clear"))
	resource.customer_modifier = float(data.get("customer_modifier", 1.0))
	resource.animal_modifier = float(data.get("animal_modifier", 1.0))
	resource.visual_effects.assign(data.get("visual_effects", []))
	resource.is_crisis_trigger = bool(data.get("is_crisis_trigger", false))
	return resource


func to_dict() -> Dictionary:
	return {
		"id": id,
		"display_name_key": display_name_key,
		"customer_modifier": customer_modifier,
		"animal_modifier": animal_modifier,
		"visual_effects": visual_effects,
		"is_crisis_trigger": is_crisis_trigger,
	}

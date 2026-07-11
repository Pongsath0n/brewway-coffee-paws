class_name SeasonData
extends Resource

## Data definition for a season.
## Seasons determine weather probability weights and duration.

@export var id: String = ""
@export var display_name_key: String = ""
@export var season: GameEnums.Season = GameEnums.Season.SUMMER
@export var weather_weights: Dictionary = {}
@export var duration_days: int = 14


static func from_dict(data: Dictionary) -> SeasonData:
	var resource := SeasonData.new()
	resource.id = data.get("id", "")
	resource.display_name_key = data.get("display_name_key", "")
	resource.season = GameEnums.season_from_string(data.get("id", "summer"))
	var ww: Dictionary = data.get("weather_weights", {})
	for key in ww.keys():
		resource.weather_weights[key] = int(ww[key])
	resource.duration_days = int(data.get("duration_days", 14))
	return resource


func to_dict() -> Dictionary:
	return {
		"id": id,
		"display_name_key": display_name_key,
		"weather_weights": weather_weights,
		"duration_days": duration_days,
	}

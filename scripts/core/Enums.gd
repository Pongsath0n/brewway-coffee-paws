class_name GameEnums

## Global enumeration definitions for Brewway: Coffee & Paws.
## All gameplay code references enums from here to ensure type safety
## and avoid magic strings scattered across systems.

enum TimePhase {
	MORNING,
	AFTERNOON,
	EVENING,
	NIGHT,
}

enum Season {
	SUMMER,
	RAINY,
	WINTER,
}

enum WeatherType {
	CLEAR,
	CLOUDY,
	LIGHT_RAIN,
	HEAVY_RAIN,
	STORM,
	HEAT_WAVE,
	COLD_MORNING,
}

enum TierId {
	COMMON,
	UNCOMMON,
	RARE,
	EPIC,
	LEGENDARY,
}

enum AnimalType {
	CAT,
	DOG,
}

enum CafeLevel {
	LEVEL_1,
	LEVEL_2,
	LEVEL_3,
	LEVEL_4,
}

enum GameMode {
	BOOT,
	MENU,
	GAMEPLAY,
}

enum ResidenceStatus {
	STRAY,
	VISITOR,
	RESIDENT,
	COMPANION,
}

enum QuestStatus {
	LOCKED,
	AVAILABLE,
	ACTIVE,
	COMPLETED,
	FAILED,
}

enum EventType {
	CRISIS,
	COMMUNITY,
	SEASONAL,
	WEATHER,
}

static func time_phase_from_string(value: String) -> TimePhase:
	match value.to_lower():
		"morning": return TimePhase.MORNING
		"afternoon": return TimePhase.AFTERNOON
		"evening": return TimePhase.EVENING
		"night": return TimePhase.NIGHT
		_: push_error("Invalid TimePhase string: %s" % value)
	return TimePhase.MORNING

static func season_from_string(value: String) -> Season:
	match value.to_lower():
		"summer": return Season.SUMMER
		"rainy": return Season.RAINY
		"winter": return Season.WINTER
		_: push_error("Invalid Season string: %s" % value)
	return Season.SUMMER

static func weather_from_string(value: String) -> WeatherType:
	match value.to_lower():
		"clear": return WeatherType.CLEAR
		"cloudy": return WeatherType.CLOUDY
		"light_rain": return WeatherType.LIGHT_RAIN
		"heavy_rain": return WeatherType.HEAVY_RAIN
		"storm": return WeatherType.STORM
		"heat_wave": return WeatherType.HEAT_WAVE
		"cold_morning": return WeatherType.COLD_MORNING
		_: push_error("Invalid WeatherType string: %s" % value)
	return WeatherType.CLEAR

static func tier_from_string(value: String) -> TierId:
	match value.to_lower():
		"common": return TierId.COMMON
		"uncommon": return TierId.UNCOMMON
		"rare": return TierId.RARE
		"epic": return TierId.EPIC
		"legendary": return TierId.LEGENDARY
		_: push_error("Invalid TierId string: %s" % value)
	return TierId.COMMON

static func animal_type_from_string(value: String) -> AnimalType:
	match value.to_lower():
		"cat": return AnimalType.CAT
		"dog": return AnimalType.DOG
		_: push_error("Invalid AnimalType string: %s" % value)
	return AnimalType.CAT

static func event_type_from_string(value: String) -> EventType:
	match value.to_lower():
		"crisis": return EventType.CRISIS
		"community": return EventType.COMMUNITY
		"seasonal": return EventType.SEASONAL
		"weather": return EventType.WEATHER
		_: push_error("Invalid EventType string: %s" % value)
	return EventType.CRISIS

static func residence_status_from_string(value: String) -> ResidenceStatus:
	match value.to_lower():
		"stray": return ResidenceStatus.STRAY
		"visitor": return ResidenceStatus.VISITOR
		"resident": return ResidenceStatus.RESIDENT
		"companion": return ResidenceStatus.COMPANION
		_: push_error("Invalid ResidenceStatus string: %s" % value)
	return ResidenceStatus.STRAY

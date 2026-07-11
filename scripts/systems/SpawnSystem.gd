class_name SpawnSystem
extends RefCounted

## Core animal spawn logic for Brewway: Coffee & Paws.
## Used by both gameplay systems and the development spawn simulator.
##
## Spawn rolls are deterministic when the same seed and inputs are used.
## Tier weights, breed weights, and personality affinities are all
## data-driven and configurable.

const VALID_EFFECT_TYPES: Array[String] = [
	"trust_gain_bonus", "encounter_rate_bonus", "patience_bonus",
	"speed_bonus", "customer_mood_bonus", "item_find_chance",
	"patience_restore", "weather_forecast", "cafe_closed",
	"money_cost"
]


class SpawnInput:
	var location_id: String = ""
	var time_phase: GameEnums.TimePhase = GameEnums.TimePhase.MORNING
	var season: GameEnums.Season = GameEnums.Season.SUMMER
	var weather: GameEnums.WeatherType = GameEnums.WeatherType.CLEAR
	var reputation: int = 0
	var companion_modifiers: Dictionary = {}
	var seed: int = GameConstants.DEFAULT_SEED

	func to_key() -> String:
		return "%s|%d|%d|%d|%d|%d|%s" % [
			location_id, time_phase, season, weather, reputation, seed,
			str(companion_modifiers)
		]


class SpawnResult:
	var breed_id: String = ""
	var tier: GameEnums.TierId = GameEnums.TierId.COMMON
	var personality_id: String = ""
	var trait_ids: Array[String] = []
	var ability_ids: Array[String] = []
	var visual_variant: String = ""
	var success: bool = false
	var failure_reason: String = ""

	func to_dict() -> Dictionary:
		return {
			"breed_id": breed_id,
			"tier": GameEnums.TierId.keys()[tier].to_lower(),
			"personality_id": personality_id,
			"trait_ids": trait_ids,
			"ability_ids": ability_ids,
			"visual_variant": visual_variant,
			"success": success,
			"failure_reason": failure_reason,
		}


class SimulationResult:
	var total_rolls: int = 0
	var successful_spawns: int = 0
	var failed_spawns: int = 0
	var breed_distribution: Dictionary = {}
	var tier_distribution: Dictionary = {}
	var trait_distribution: Dictionary = {}
	var ability_distribution: Dictionary = {}
	var personality_distribution: Dictionary = {}

	func to_dict() -> Dictionary:
		return {
			"total_rolls": total_rolls,
			"successful_spawns": successful_spawns,
			"failed_spawns": failed_spawns,
			"breed_distribution": breed_distribution,
			"tier_distribution": tier_distribution,
			"trait_distribution": trait_distribution,
			"ability_distribution": ability_distribution,
			"personality_distribution": personality_distribution,
		}


var _rng: DeterministicRNG


func _init(seed: int = GameConstants.DEFAULT_SEED) -> void:
	_rng = DeterministicRNG.new(seed)


func set_seed(seed: int) -> void:
	_rng.set_seed(seed)


func roll_spawn(input: SpawnInput) -> SpawnResult:
	_rng.set_seed(input.seed)

	var result := SpawnResult.new()

	# Get location data for breed weights
	var location: LocationData = DataManager.get_data("locations", input.location_id)
	if location == null:
		result.failure_reason = "Location not found: %s" % input.location_id
		return result

	if location.animal_spawn_weights.is_empty():
		result.failure_reason = "No spawn weights for location: %s" % input.location_id
		return result

	# Roll breed
	var breed_id: String = _roll_breed(location, input)
	if breed_id.is_empty():
		result.failure_reason = "No breed selected"
		return result
	result.breed_id = breed_id

	# Roll tier
	result.tier = _roll_tier(input)

	# Roll personality
	result.personality_id = _roll_personality()

	# Roll traits based on tier capacity and personality
	result.trait_ids = _roll_traits(result.tier, result.personality_id, breed_id)

	# Roll abilities based on tier capacity
	result.ability_ids = _roll_abilities(result.tier)

	# Roll visual variant
	var breed: BreedData = DataManager.get_data("breeds", breed_id)
	if breed != null and breed.visual_variants.size() > 0:
		result.visual_variant = _rng.pick(breed.visual_variants)

	result.success = true
	return result


func simulate(input: SpawnInput, count: int) -> SimulationResult:
	var result := SimulationResult.new()
	result.total_rolls = count

	for i in range(count):
		# Each roll gets a deterministic but unique seed derived from base seed
		var roll_input := SpawnInput.new()
		roll_input.location_id = input.location_id
		roll_input.time_phase = input.time_phase
		roll_input.season = input.season
		roll_input.weather = input.weather
		roll_input.reputation = input.reputation
		roll_input.companion_modifiers = input.companion_modifiers
		roll_input.seed = input.seed + i

		var spawn := roll_spawn(roll_input)

		if spawn.success:
			result.successful_spawns += 1
			_increment_count(result.breed_distribution, spawn.breed_id)
			_increment_count(result.tier_distribution, GameEnums.TierId.keys()[spawn.tier].to_lower())
			for trait_id in spawn.trait_ids:
				_increment_count(result.trait_distribution, trait_id)
			for ability_id in spawn.ability_ids:
				_increment_count(result.ability_distribution, ability_id)
			_increment_count(result.personality_distribution, spawn.personality_id)
		else:
			result.failed_spawns += 1

	return result


func _roll_breed(location: LocationData, input: SpawnInput) -> String:
	var weights: Dictionary = location.animal_spawn_weights.duplicate()

	# Apply weather modifier
	var weather_data: WeatherData = DataManager.get_data("weather", _weather_id(input.weather))
	if weather_data != null:
		for key in weights.keys():
			weights[key] = int(weights[key] * weather_data.animal_modifier)

	# Apply companion modifiers
	for key in weights.keys():
		if input.companion_modifiers.has(key):
			weights[key] = int(weights[key] * float(input.companion_modifiers[key]))

	if weights.is_empty():
		return ""

	return _rng.weighted_roll_dict(weights)


func _roll_tier(input: SpawnInput) -> GameEnums.TierId:
	var weights: Dictionary = GameConstants.TIER_WEIGHTS.duplicate()

	# Reputation can slightly shift weights — higher reputation slightly
	# increases chance of rarer tiers, but never enough to trivialize
	# legendary encounters.
	var rep_bonus: float = float(input.reputation) / 1000.0
	rep_bonus = clampf(rep_bonus, 0.0, 0.3)

	weights[GameEnums.TierId.COMMON] = int(weights[GameEnums.TierId.COMMON] * (1.0 - rep_bonus * 0.1))
	weights[GameEnums.TierId.LEGENDARY] = int(weights[GameEnums.TierId.LEGENDARY] * (1.0 + rep_bonus))

	return _rng.weighted_roll_dict(weights)


func _roll_personality() -> String:
	var personalities := DataManager.get_all("personalities")
	if personalities.is_empty():
		return ""
	var ids: Array = personalities.keys()
	return _rng.pick(ids)


func _roll_traits(tier: GameEnums.TierId, personality_id: String, breed_id: String) -> Array[String]:
	var capacity: int = GameConstants.TIER_TRAIT_CAPACITY.get(tier, 1)
	if capacity <= 0:
		return []

	var all_traits := DataManager.get_all("traits")
	if all_traits.is_empty():
		return []

	var personality: PersonalityData = DataManager.get_data("personalities", personality_id)
	var breed: BreedData = DataManager.get_data("breeds", breed_id)

	var available: Array[String] = []
	for trait_id in all_traits.keys():
		available.append(trait_id)

	# Add breed base traits with higher priority
	var priority_traits: Array[String] = []
	if breed != null:
		for bt in breed.base_traits:
			if available.has(bt):
				priority_traits.append(bt)

	var selected: Array[String] = []
	var incompatible: Array[String] = []

	# Try to include breed base traits first
	for pt in priority_traits:
		if selected.size() >= capacity:
			break
		if incompatible.has(pt):
			continue
		var trait_data: TraitData = DataManager.get_data("traits", pt)
		if trait_data == null:
			continue
		selected.append(pt)
		for inc in trait_data.incompatible_traits:
			incompatible.append(inc)

	# Fill remaining capacity with weighted random traits
	while selected.size() < capacity and available.size() > 0:
		var weights: Array = []
		var candidates: Array[String] = []
		for trait_id in available:
			if selected.has(trait_id) or incompatible.has(trait_id):
				continue
			var weight: float = 1.0
			if personality != null and personality.trait_affinities.has(trait_id):
				weight = personality.trait_affinities[trait_id]
			weights.append(weight)
			candidates.append(trait_id)

		if candidates.is_empty():
			break

		var idx: int = _rng.weighted_roll(weights)
		var chosen: String = candidates[idx]
		selected.append(chosen)

		var trait_data: TraitData = DataManager.get_data("traits", chosen)
		if trait_data != null:
			for inc in trait_data.incompatible_traits:
				incompatible.append(inc)

	return selected


func _roll_abilities(tier: GameEnums.TierId) -> Array[String]:
	var capacity: int = GameConstants.TIER_ABILITY_CAPACITY.get(tier, 0)
	if capacity <= 0:
		return []

	var all_abilities := DataManager.get_all("abilities")
	if all_abilities.is_empty():
		return []

	var ids: Array = all_abilities.keys()
	var selected: Array[String] = []

	for i in range(capacity):
		if ids.is_empty():
			break
		var idx: int = _rng.rand_int(ids.size())
		selected.append(ids[idx])
		ids.remove_at(idx)

	return selected


func _weather_id(weather: GameEnums.WeatherType) -> String:
	return GameEnums.WeatherType.keys()[weather].to_lower()


func _increment_count(dict: Dictionary, key: String) -> void:
	if dict.has(key):
		dict[key] = int(dict[key]) + 1
	else:
		dict[key] = 1

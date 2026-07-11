class_name DataValidator
extends RefCounted

## Data validation tool for Brewway: Coffee & Paws.
## Detects: duplicate IDs, missing references, invalid enum values,
## negative weights, incompatible traits, missing localization keys,
## invalid scene paths, circular quest dependencies, malformed effects.
##
## Returns a ValidationResult with errors and warnings.
## Exit code is non-zero when validation fails.

class ValidationResult:
	var errors: Array[String] = []
	var warnings: Array[String] = []
	var is_valid: bool = true

	func add_error(message: String) -> void:
		errors.append(message)
		is_valid = false

	func add_warning(message: String) -> void:
		warnings.append(message)

	func summary() -> String:
		return "Validation %s: %d errors, %d warnings" % [
			"PASSED" if is_valid else "FAILED",
			errors.size(),
			warnings.size()
		]

	func print_report() -> void:
		print("=== Data Validation Report ===")
		for e in errors:
			print("  ERROR: %s" % e)
		for w in warnings:
			print("  WARN:  %s" % w)
		print(summary())


const VALID_EVENT_TYPES: Array[String] = ["crisis", "community", "seasonal", "weather"]
const VALID_ANIMAL_TYPES: Array[String] = ["cat", "dog"]
const VALID_EFFECT_TYPES: Array[String] = [
	"trust_gain_bonus", "encounter_rate_bonus", "patience_bonus",
	"speed_bonus", "customer_mood_bonus", "item_find_chance",
	"patience_restore", "weather_forecast", "cafe_closed",
	"money_cost"
]
const VALID_EFFECT_TARGETS: Array[String] = ["self", "area", "customer", "player"]
const VALID_TIER_IDS: Array[String] = ["common", "uncommon", "rare", "epic", "legendary"]
const VALID_WEATHER_IDS: Array[String] = ["clear", "cloudy", "light_rain", "heavy_rain", "storm", "heat_wave", "cold_morning"]
const VALID_SEASON_IDS: Array[String] = ["summer", "rainy", "winter"]
const VALID_QUEST_TYPES: Array[String] = ["reach_location", "interact", "serve_customer", "collect", "talk"]


func validate_all() -> ValidationResult:
	var result := ValidationResult.new()

	# Load all data first
	DataManager.load_all()

	_validate_duplicate_ids(result)
	_validate_tiers(result)
	_validate_breeds(result)
	_validate_personalities(result)
	_validate_traits(result)
	_validate_abilities(result)
	_validate_menu_items(result)
	_validate_quests(result)
	_validate_events(result)
	_validate_weather(result)
	_validate_seasons(result)
	_validate_locations(result)
	_validate_cross_references(result)
	_validate_circular_quest_deps(result)

	return result


func _validate_duplicate_ids(result: ValidationResult) -> void:
	# DataManager already rejects duplicate IDs during load,
	# but we check again for completeness.
	for data_type in DataManager.get_data_types():
		var ids := DataManager.get_all_ids(data_type)
		var seen: Dictionary = {}
		for id in ids:
			if seen.has(id):
				result.add_error("Duplicate ID '%s' in %s" % [id, data_type])
			seen[id] = true


func _validate_tiers(result: ValidationResult) -> void:
	var tiers := DataManager.get_all("tiers")
	for id in tiers.keys():
		var tier: TierData = tiers[id]
		if not VALID_TIER_IDS.has(id):
			result.add_error("Invalid tier ID: '%s'" % id)
		if tier.weight < 0:
			result.add_error("Negative weight in tier '%s'" % id)
		if tier.trait_capacity < 0:
			result.add_error("Negative trait_capacity in tier '%s'" % id)
		if tier.ability_capacity < 0:
			result.add_error("Negative ability_capacity in tier '%s'" % id)
		if tier.display_name_key.is_empty():
			result.add_error("Missing display_name_key in tier '%s'" % id)


func _validate_breeds(result: ValidationResult) -> void:
	var breeds := DataManager.get_all("breeds")
	for id in breeds.keys():
		var breed: BreedData = breeds[id]
		if breed.display_name_key.is_empty():
			result.add_error("Missing display_name_key in breed '%s'" % id)
		if breed.base_spawn_weight < 0:
			result.add_error("Negative base_spawn_weight in breed '%s'" % id)
		if breed.min_cafe_level < 1 or breed.min_cafe_level > 4:
			result.add_error("Invalid min_cafe_level in breed '%s' (must be 1-4)" % id)
		# Validate base_traits reference valid trait IDs
		for trait_id in breed.base_traits:
			if DataManager.get_data("traits", trait_id) == null:
				result.add_error("Breed '%s' references missing trait '%s'" % [id, trait_id])


func _validate_personalities(result: ValidationResult) -> void:
	var personalities := DataManager.get_all("personalities")
	for id in personalities.keys():
		var p: PersonalityData = personalities[id]
		if p.display_name_key.is_empty():
			result.add_error("Missing display_name_key in personality '%s'" % id)
		# Validate trait_affinities reference valid trait IDs
		for trait_id in p.trait_affinities.keys():
			if DataManager.get_data("traits", trait_id) == null:
				result.add_error("Personality '%s' references missing trait '%s'" % [id, trait_id])


func _validate_traits(result: ValidationResult) -> void:
	var traits := DataManager.get_all("traits")
	for id in traits.keys():
		var t: TraitData = traits[id]
		if t.display_name_key.is_empty():
			result.add_error("Missing display_name_key in trait '%s'" % id)
		# Validate incompatible_traits reference valid trait IDs
		for inc_id in t.incompatible_traits:
			if DataManager.get_data("traits", inc_id) == null:
				result.add_error("Trait '%s' references missing incompatible trait '%s'" % [id, inc_id])
		# Check for symmetric incompatibility
		for inc_id in t.incompatible_traits:
			var inc_trait: TraitData = DataManager.get_data("traits", inc_id)
			if inc_trait != null and not inc_trait.incompatible_traits.has(id):
				result.add_warning("Trait '%s' marks '%s' as incompatible, but '%s' does not mark '%s'" % [id, inc_id, inc_id, id])
		# Validate effect
		_validate_effect(t.effect, "trait '%s'" % id, result)


func _validate_abilities(result: ValidationResult) -> void:
	var abilities := DataManager.get_all("abilities")
	for id in abilities.keys():
		var a: AbilityData = abilities[id]
		if a.display_name_key.is_empty():
			result.add_error("Missing display_name_key in ability '%s'" % id)
		if a.min_bond_level < 0:
			result.add_error("Negative min_bond_level in ability '%s'" % id)
		_validate_effect(a.effect, "ability '%s'" % id, result)


func _validate_menu_items(result: ValidationResult) -> void:
	var menus := DataManager.get_all("menu_items")
	for id in menus.keys():
		var m: MenuItemData = menus[id]
		if m.display_name_key.is_empty():
			result.add_error("Missing display_name_key in menu item '%s'" % id)
		if m.base_price < 0:
			result.add_error("Negative base_price in menu item '%s'" % id)
		if m.difficulty < 1 or m.difficulty > 5:
			result.add_warning("Menu item '%s' has difficulty %d (expected 1-5)" % [id, m.difficulty])
		if m.unlock_cafe_level < 1 or m.unlock_cafe_level > 4:
			result.add_error("Invalid unlock_cafe_level in menu item '%s' (must be 1-4)" % id)


func _validate_quests(result: ValidationResult) -> void:
	var quests := DataManager.get_all("quests")
	for id in quests.keys():
		var q: QuestData = quests[id]
		if q.display_name_key.is_empty():
			result.add_error("Missing display_name_key in quest '%s'" % id)
		if q.chapter < 1:
			result.add_error("Invalid chapter in quest '%s' (must be >= 1)" % id)
		# Validate prerequisites reference valid quest IDs
		for prereq_id in q.prerequisites:
			if DataManager.get_data("quests", prereq_id) == null:
				result.add_error("Quest '%s' references missing prerequisite quest '%s'" % [id, prereq_id])
		# Validate objective types
		for obj in q.objectives:
			var obj_type: String = obj.get("type", "")
			if not VALID_QUEST_TYPES.has(obj_type):
				result.add_error("Quest '%s' has invalid objective type '%s'" % [id, obj_type])


func _validate_events(result: ValidationResult) -> void:
	var events := DataManager.get_all("events")
	for id in events.keys():
		var e: EventData = events[id]
		if e.display_name_key.is_empty():
			result.add_error("Missing display_name_key in event '%s'" % id)
		if e.cooldown < 0:
			result.add_error("Negative cooldown in event '%s'" % id)
		# Validate effects
		for effect in e.effects:
			_validate_effect(effect, "event '%s'" % id, result)
		# Validate trigger conditions reference valid weather
		var trigger_weather: String = e.trigger_conditions.get("weather", "")
		if not trigger_weather.is_empty() and not VALID_WEATHER_IDS.has(trigger_weather):
			result.add_error("Event '%s' has invalid trigger weather '%s'" % [id, trigger_weather])


func _validate_weather(result: ValidationResult) -> void:
	var weather := DataManager.get_all("weather")
	for id in weather.keys():
		var w: WeatherData = weather[id]
		if not VALID_WEATHER_IDS.has(id):
			result.add_error("Invalid weather ID: '%s'" % id)
		if w.display_name_key.is_empty():
			result.add_error("Missing display_name_key in weather '%s'" % id)
		if w.customer_modifier < 0:
			result.add_error("Negative customer_modifier in weather '%s'" % id)
		if w.animal_modifier < 0:
			result.add_error("Negative animal_modifier in weather '%s'" % id)


func _validate_seasons(result: ValidationResult) -> void:
	var seasons := DataManager.get_all("seasons")
	for id in seasons.keys():
		var s: SeasonData = seasons[id]
		if not VALID_SEASON_IDS.has(id):
			result.add_error("Invalid season ID: '%s'" % id)
		if s.display_name_key.is_empty():
			result.add_error("Missing display_name_key in season '%s'" % id)
		if s.duration_days < 1:
			result.add_error("Invalid duration_days in season '%s' (must be >= 1)" % id)
		# Validate weather weights reference valid weather IDs
		for weather_id in s.weather_weights.keys():
			if not VALID_WEATHER_IDS.has(weather_id):
				result.add_error("Season '%s' references invalid weather '%s'" % [id, weather_id])
			if int(s.weather_weights[weather_id]) < 0:
				result.add_error("Negative weather weight in season '%s' for '%s'" % [id, weather_id])


func _validate_locations(result: ValidationResult) -> void:
	var locations := DataManager.get_all("locations")
	for id in locations.keys():
		var l: LocationData = locations[id]
		if l.display_name_key.is_empty():
			result.add_error("Missing display_name_key in location '%s'" % id)
		# Validate scene_path exists
		if l.scene_path.is_empty():
			result.add_error("Missing scene_path in location '%s'" % id)
		elif not ResourceLoader.exists(l.scene_path):
			result.add_error("Invalid scene_path in location '%s': '%s' does not exist" % [id, l.scene_path])
		# Validate animal_spawn_weights reference valid breed IDs
		for breed_id in l.animal_spawn_weights.keys():
			if DataManager.get_data("breeds", breed_id) == null:
				result.add_error("Location '%s' references missing breed '%s'" % [id, breed_id])
			if int(l.animal_spawn_weights[breed_id]) < 0:
				result.add_error("Negative spawn weight in location '%s' for breed '%s'" % [id, breed_id])
		# Validate transition points reference valid scenes
		for tp in l.transition_points:
			var target_scene: String = tp.get("target_scene", "")
			if not target_scene.is_empty() and not ResourceLoader.exists(target_scene):
				result.add_error("Location '%s' transition '%s' has invalid scene '%s'" % [id, tp.get("id", "?"), target_scene])


func _validate_cross_references(result: ValidationResult) -> void:
	# Verify that all breed base_traits exist
	var breeds := DataManager.get_all("breeds")
	for id in breeds.keys():
		var breed: BreedData = breeds[id]
		for trait_id in breed.base_traits:
			if not DataManager.get_all("traits").has(trait_id):
				result.add_error("Breed '%s' base_trait '%s' not found" % [id, trait_id])

	# Verify location animal_spawn_weights reference valid breeds
	var locations := DataManager.get_all("locations")
	for id in locations.keys():
		var loc: LocationData = locations[id]
		for breed_id in loc.animal_spawn_weights.keys():
			if not DataManager.get_all("breeds").has(breed_id):
				result.add_error("Location '%s' references unknown breed '%s'" % [id, breed_id])


func _validate_circular_quest_deps(result: ValidationResult) -> void:
	var quests := DataManager.get_all("quests")
	var visited: Dictionary = {}
	var recursion_stack: Dictionary = {}

	var quest_ids: Array = quests.keys()
	for qid in quest_ids:
		if not visited.has(qid):
			_dfs_quest(qid, quests, visited, recursion_stack, result)


func _dfs_quest(
	qid: String,
	quests: Dictionary,
	visited: Dictionary,
	recursion_stack: Dictionary,
	result: ValidationResult
) -> void:
	visited[qid] = true
	recursion_stack[qid] = true

	var quest: QuestData = quests.get(qid)
	if quest == null:
		recursion_stack.erase(qid)
		return

	for prereq_id in quest.prerequisites:
		if recursion_stack.has(prereq_id):
			result.add_error("Circular quest dependency detected: '%s' -> '%s'" % [qid, prereq_id])
		elif not visited.has(prereq_id):
			_dfs_quest(prereq_id, quests, visited, recursion_stack, result)

	recursion_stack.erase(qid)


func _validate_effect(effect: Dictionary, context: String, result: ValidationResult) -> void:
	if effect.is_empty():
		return

	var effect_type: String = effect.get("type", "")
	if effect_type.is_empty():
		result.add_error("Missing effect type in %s" % context)
	elif not VALID_EFFECT_TYPES.has(effect_type):
		result.add_error("Invalid effect type '%s' in %s" % [effect_type, context])

	var target: String = effect.get("target", "")
	if not target.is_empty() and not VALID_EFFECT_TARGETS.has(target):
		result.add_error("Invalid effect target '%s' in %s" % [target, context])

	if effect.has("magnitude"):
		var magnitude = effect["magnitude"]
		if typeof(magnitude) != TYPE_FLOAT and typeof(magnitude) != TYPE_INT:
			result.add_error("Effect magnitude must be numeric in %s" % context)

class_name SpawnSimulatorTool
extends RefCounted

## Development-only spawn simulation tool.
## Runs a large number of simulated animal spawn rolls without
## loading gameplay scenes. Deterministic when the same seed and
## inputs are used.
##
## Configurable inputs:
##   location, time_phase, season, weather, reputation,
##   companion_modifiers, num_simulations, seed
##
## Outputs:
##   breed distribution, tier distribution, trait distribution,
##   ability distribution, failed/empty spawn count

func run(config: Dictionary) -> Dictionary:
	# Ensure data is loaded
	if not DataManager.is_loaded():
		DataManager.load_all()

	# Build spawn input from config
	var input := SpawnSystem.SpawnInput.new()
	input.location_id = config.get("location", "cafe_interior")
	input.time_phase = _parse_time_phase(config.get("time_phase", "morning"))
	input.season = _parse_season(config.get("season", "summer"))
	input.weather = _parse_weather(config.get("weather", "clear"))
	input.reputation = int(config.get("reputation", 0))
	input.companion_modifiers = config.get("companion_modifiers", {})
	input.seed = int(config.get("seed", GameConstants.DEFAULT_SEED))

	var count: int = int(config.get("num_simulations", 1000))

	# Run simulation
	var spawn_system := SpawnSystem.new(input.seed)
	var result := spawn_system.simulate(input, count)

	return result.to_dict()


func run_and_print(config: Dictionary) -> void:
	var result := run(config)

	print("=== Spawn Simulation Results ===")
	print("Location: %s" % config.get("location", "cafe_interior"))
	print("Time Phase: %s" % config.get("time_phase", "morning"))
	print("Season: %s" % config.get("season", "summer"))
	print("Weather: %s" % config.get("weather", "clear"))
	print("Reputation: %d" % int(config.get("reputation", 0)))
	print("Seed: %d" % int(config.get("seed", GameConstants.DEFAULT_SEED)))
	print("Simulations: %d" % result["total_rolls"])
	print("")
	print("Successful spawns: %d" % result["successful_spawns"])
	print("Failed spawns: %d" % result["failed_spawns"])
	print("")

	_print_distribution("Breed Distribution", result["breed_distribution"])
	_print_distribution("Tier Distribution", result["tier_distribution"])
	_print_distribution("Trait Distribution", result["trait_distribution"])
	_print_distribution("Ability Distribution", result["ability_distribution"])
	_print_distribution("Personality Distribution", result["personality_distribution"])


func _print_distribution(title: String, dist: Dictionary) -> void:
	print("--- %s ---" % title)
	var total: int = 0
	for key in dist.keys():
		total += int(dist[key])

	if total == 0:
		print("  (no data)")
		return

	# Sort by count descending
	var entries: Array = []
	for key in dist.keys():
		entries.append({"key": key, "count": int(dist[key])})
	entries.sort_custom(func(a, b): return a["count"] > b["count"])

	for entry in entries:
		var pct: float = float(entry["count"]) / float(total) * 100.0
		print("  %s: %d (%.1f%%)" % [entry["key"], entry["count"], pct])
	print("")


func _parse_time_phase(value: String) -> GameEnums.TimePhase:
	return GameEnums.time_phase_from_string(value)

func _parse_season(value: String) -> GameEnums.Season:
	return GameEnums.season_from_string(value)

func _parse_weather(value: String) -> GameEnums.WeatherType:
	return GameEnums.weather_from_string(value)

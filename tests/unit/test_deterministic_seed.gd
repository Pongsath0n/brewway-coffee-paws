extends TestBase

## Tests for deterministic spawn simulation.
## Verifies that the same seed and inputs produce identical results,
## and that different seeds produce different results.

func test_same_seed_same_result() -> void:
	var config: Dictionary = {
		"location": "cafe_interior",
		"time_phase": "morning",
		"season": "summer",
		"weather": "clear",
		"reputation": 0,
		"seed": 12345,
		"num_simulations": 100,
	}

	var sim1 := SpawnSimulatorTool.new()
	var result1: Dictionary = sim1.run(config)

	var sim2 := SpawnSimulatorTool.new()
	var result2: Dictionary = sim2.run(config)

	# Compare key metrics
	assert_eq(result1["successful_spawns"], result2["successful_spawns"], "Same seed should produce same success count")
	assert_eq(result1["failed_spawns"], result2["failed_spawns"], "Same seed should produce same failure count")
	assert_eq(result1["breed_distribution"], result2["breed_distribution"], "Same seed should produce same breed distribution")
	assert_eq(result1["tier_distribution"], result2["tier_distribution"], "Same seed should produce same tier distribution")


func test_different_seed_different_result() -> void:
	var config1: Dictionary = {
		"location": "cafe_interior",
		"seed": 12345,
		"num_simulations": 100,
	}
	var config2: Dictionary = {
		"location": "cafe_interior",
		"seed": 99999,
		"num_simulations": 100,
	}

	var sim := SpawnSimulatorTool.new()
	var result1: Dictionary = sim.run(config1)
	var result2: Dictionary = sim.run(config2)

	# Distributions should differ (extremely unlikely to be identical with different seeds)
	var different: bool = result1["breed_distribution"] != result2["breed_distribution"] or \
						  result1["tier_distribution"] != result2["tier_distribution"]
	assert_true(different, "Different seeds should produce different distributions")


func test_spawn_produces_valid_tiers() -> void:
	var config: Dictionary = {
		"location": "cafe_interior",
		"seed": 42,
		"num_simulations": 500,
	}

	var sim := SpawnSimulatorTool.new()
	var result: Dictionary = sim.run(config)

	var tier_dist: Dictionary = result["tier_distribution"]
	var valid_tiers: Array[String] = ["common", "uncommon", "rare", "epic", "legendary"]

	for tier in tier_dist.keys():
		assert_true(valid_tiers.has(tier), "Tier '%s' should be valid" % tier)


func test_spawn_produces_valid_breeds() -> void:
	var config: Dictionary = {
		"location": "cafe_interior",
		"seed": 42,
		"num_simulations": 500,
	}

	var sim := SpawnSimulatorTool.new()
	var result: Dictionary = sim.run(config)

	var breed_dist: Dictionary = result["breed_distribution"]
	var valid_breeds: Array[String] = ["cat_orange_tabby", "dog_thai_dog"]

	for breed in breed_dist.keys():
		assert_true(valid_breeds.has(breed), "Breed '%s' should be valid" % breed)


func test_spawn_success_rate_is_reasonable() -> void:
	var config: Dictionary = {
		"location": "cafe_interior",
		"seed": 42,
		"num_simulations": 1000,
	}

	var sim := SpawnSimulatorTool.new()
	var result: Dictionary = sim.run(config)

	var success_rate: float = float(result["successful_spawns"]) / float(result["total_rolls"])
	assert_gt(success_rate, 0.9, "Spawn success rate should be high with valid data")

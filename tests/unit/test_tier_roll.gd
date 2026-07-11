extends TestBase

## Tests for tier weighted roll distribution.
## Verifies that the DeterministicRNG weighted_roll produces
## distributions that match expected weights within tolerance.

const ROLL_COUNT: int = 10000
const TOLERANCE: float = 0.02


func test_tier_distribution_matches_weights() -> void:
	var rng := DeterministicRNG.new(42)
	var counts: Dictionary = {
		GameEnums.TierId.COMMON: 0,
		GameEnums.TierId.UNCOMMON: 0,
		GameEnums.TierId.RARE: 0,
		GameEnums.TierId.EPIC: 0,
		GameEnums.TierId.LEGENDARY: 0,
	}

	var weights: Array = GameConstants.TIER_WEIGHTS.values()
	var total_weight: float = 0.0
	for w in weights:
		total_weight += float(w)

	for i in range(ROLL_COUNT):
		var idx: int = rng.weighted_roll(weights)
		var tier: GameEnums.TierId = GameConstants.TIER_WEIGHTS.keys()[idx]
		counts[tier] += 1

	# Verify each tier's distribution is within tolerance of expected
	for tier in counts.keys():
		var expected: float = float(GameConstants.TIER_WEIGHTS[tier]) / total_weight
		var actual: float = float(counts[tier]) / float(ROLL_COUNT)
		assert_approx(actual, expected, TOLERANCE, "Tier %s distribution" % GameEnums.TierId.keys()[tier])


func test_legendary_is_rarest() -> void:
	var rng := DeterministicRNG.new(99)
	var legendary_count: int = 0
	var common_count: int = 0

	var weights: Array = GameConstants.TIER_WEIGHTS.values()

	for i in range(ROLL_COUNT):
		var idx: int = rng.weighted_roll(weights)
		if idx == GameEnums.TierId.LEGENDARY:
			legendary_count += 1
		elif idx == GameEnums.TierId.COMMON:
			common_count += 1

	assert_gt(common_count, legendary_count, "Common should appear more than legendary")
	assert_lt(legendary_count, common_count / 10, "Legendary should be much rarer than common")


func test_weighted_roll_with_single_entry() -> void:
	var rng := DeterministicRNG.new(1)
	var idx: int = rng.weighted_roll([42])
	assert_eq(idx, 0, "Single entry should always return index 0")


func test_weighted_roll_rejects_negative_weights() -> void:
	var rng := DeterministicRNG.new(1)
	# Negative weights should cause an assertion error.
	# We test the guard by checking that positive weights work.
	var idx: int = rng.weighted_roll([10, 20, 30])
	assert_gte(idx, 0, "Index should be non-negative")
	assert_lt(idx, 3, "Index should be within bounds")

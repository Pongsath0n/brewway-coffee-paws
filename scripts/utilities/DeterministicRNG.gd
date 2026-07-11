class_name DeterministicRNG

## Wraps Godot's RandomNumberGenerator to provide deterministic,
## seedable random utilities for gameplay systems.
##
## All gameplay-affecting randomness must go through this class
## so that simulations are reproducible with the same seed.
## Visual-only randomness may use non-deterministic RNG.

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(seed: int = GameConstants.DEFAULT_SEED) -> void:
	_rng.seed = seed
	_rng.state = seed


func set_seed(seed: int) -> void:
	_rng.seed = seed
	_rng.state = seed


func get_seed() -> int:
	return _rng.seed


## Returns a random integer in [0, max_exclusive).
func rand_int(max_exclusive: int) -> int:
	return _rng.randi() % max_exclusive


## Returns a random integer in [min_inclusive, max_inclusive].
func rand_int_range(min_inclusive: int, max_inclusive: int) -> int:
	return _rng.randi_range(min_inclusive, max_inclusive)


## Returns a random float in [0.0, 1.0).
func rand_float() -> float:
	return _rng.randf()


## Returns a random float in [min_inclusive, max_inclusive].
func rand_float_range(min_inclusive: float, max_inclusive: float) -> float:
	return _rng.randf_range(min_inclusive, max_inclusive)


## Performs a weighted roll and returns the index of the selected entry.
## weights must be a non-empty array of non-negative numbers.
func weighted_roll(weights: Array) -> int:
	assert(weights.size() > 0, "weighted_roll: weights array must not be empty")
	var total: float = 0.0
	for w in weights:
		assert(w >= 0, "weighted_roll: negative weight encountered")
		total += float(w)
	assert(total > 0.0, "weighted_roll: total weight must be positive")
	var roll: float = _rng.randf() * total
	var cumulative: float = 0.0
	for i in range(weights.size()):
		cumulative += float(weights[i])
		if roll < cumulative:
			return i
	return weights.size() - 1


## Performs a weighted roll on a Dictionary of {key: weight}.
## Returns the selected key.
func weighted_roll_dict(weights: Dictionary) -> Variant:
	var keys: Array = weights.keys()
	var values: Array = weights.values()
	var idx: int = weighted_roll(values)
	return keys[idx]


## Returns true with the given probability (0.0 to 1.0).
func chance(probability: float) -> bool:
	return _rng.randf() < probability


## Picks a random element from a non-empty array.
func pick(array: Array) -> Variant:
	assert(array.size() > 0, "pick: array must not be empty")
	return array[_rng.randi() % array.size()]

extends TestBase

## Tests for the Data Validator.
## Verifies that valid sample data passes validation and that
## the validator detects specific categories of invalid data.

func test_valid_data_passes() -> void:
	var validator := DataValidator.new()
	var result := validator.validate_all()
	assert_true(result.is_valid, "Sample data should pass validation")
	assert_eq(result.errors.size(), 0, "No errors expected for valid data")


func test_tier_weights_are_non_negative() -> void:
	var tiers := DataManager.get_all("tiers")
	for id in tiers.keys():
		var tier: TierData = tiers[id]
		assert_gte(tier.weight, 0, "Tier %s weight should be non-negative" % id)


func test_no_duplicate_ids() -> void:
	for data_type in DataManager.get_data_types():
		var ids := DataManager.get_all_ids(data_type)
		var seen: Dictionary = {}
		for id in ids:
			assert_false(seen.has(id), "Duplicate ID '%s' in %s" % [id, data_type])
			seen[id] = true


func test_breed_traits_reference_valid_ids() -> void:
	var breeds := DataManager.get_all("breeds")
	var traits := DataManager.get_all("traits")
	for id in breeds.keys():
		var breed: BreedData = breeds[id]
		for trait_id in breed.base_traits:
			assert_true(traits.has(trait_id), "Breed %s references valid trait %s" % [id, trait_id])


func test_location_breeds_reference_valid_ids() -> void:
	var locations := DataManager.get_all("locations")
	var breeds := DataManager.get_all("breeds")
	for id in locations.keys():
		var loc: LocationData = locations[id]
		for breed_id in loc.animal_spawn_weights.keys():
			assert_true(breeds.has(breed_id), "Location %s references valid breed %s" % [id, breed_id])


func test_quest_prerequisites_reference_valid_ids() -> void:
	var quests := DataManager.get_all("quests")
	for id in quests.keys():
		var quest: QuestData = quests[id]
		for prereq_id in quest.prerequisites:
			assert_true(quests.has(prereq_id), "Quest %s references valid prerequisite %s" % [id, prereq_id])


func test_no_circular_quest_dependencies() -> void:
	var quests := DataManager.get_all("quests")
	var visited: Dictionary = {}
	var recursion_stack: Dictionary = {}
	var has_cycle: bool = false

	for qid in quests.keys():
		if not visited.has(qid):
			if _dfs_cycle(qid, quests, visited, recursion_stack):
				has_cycle = true
				break

	assert_false(has_cycle, "No circular quest dependencies should exist")


func _dfs_cycle(qid: String, quests: Dictionary, visited: Dictionary, stack: Dictionary) -> bool:
	visited[qid] = true
	stack[qid] = true

	var quest: QuestData = quests.get(qid)
	if quest == null:
		stack.erase(qid)
		return false

	for prereq_id in quest.prerequisites:
		if stack.has(prereq_id):
			return true
		if not visited.has(prereq_id):
			if _dfs_cycle(prereq_id, quests, visited, stack):
				return true

	stack.erase(qid)
	return false

extends TestBase

## Tests for quest prerequisite logic.
## Verifies that quests with unmet prerequisites cannot be started
## and that quests with met prerequisites can be started.

func test_quest_with_no_prerequisites_can_start() -> void:
	GameManager.start_new_game("test_quest_1")

	var quest: QuestData = DataManager.get_data("quests", "chapter1_the_light")
	assert_not_null(quest, "Quest should exist")
	assert_eq(quest.prerequisites.size(), 0, "Chapter 1 should have no prerequisites")

	# Quest should be available (not locked by prerequisites)
	var can_start: bool = _check_prerequisites(quest)
	assert_true(can_start, "Quest with no prerequisites should be startable")


func test_quest_with_met_prerequisites_can_start() -> void:
	GameManager.start_new_game("test_quest_2")

	# Create a mock quest with prerequisites that are all completed
	var quest := QuestData.new()
	quest.id = "test_quest_prereq"
	quest.prerequisites.assign(["chapter1_the_light"])

	# Mark prerequisite as completed
	GameManager.set_quest_status("chapter1_the_light", GameEnums.QuestStatus.COMPLETED)

	var can_start: bool = _check_prerequisites(quest)
	assert_true(can_start, "Quest with completed prerequisites should be startable")


func test_quest_with_unmet_prerequisites_cannot_start() -> void:
	GameManager.start_new_game("test_quest_3")

	var quest := QuestData.new()
	quest.id = "test_quest_locked"
	quest.prerequisites.assign(["chapter1_the_light"])

	# Ensure prerequisite is NOT completed
	GameManager.set_quest_status("chapter1_the_light", GameEnums.QuestStatus.LOCKED)

	var can_start: bool = _check_prerequisites(quest)
	assert_false(can_start, "Quest with unmet prerequisites should not be startable")


func test_quest_with_partially_met_prerequisites_cannot_start() -> void:
	GameManager.start_new_game("test_quest_4")

	var quest := QuestData.new()
	quest.id = "test_quest_partial"
	quest.prerequisites.assign(["quest_a", "quest_b"])

	GameManager.set_quest_status("quest_a", GameEnums.QuestStatus.COMPLETED)
	GameManager.set_quest_status("quest_b", GameEnums.QuestStatus.LOCKED)

	var can_start: bool = _check_prerequisites(quest)
	assert_false(can_start, "Quest with partially met prerequisites should not be startable")


func _check_prerequisites(quest: QuestData) -> bool:
	for prereq_id in quest.prerequisites:
		var status: GameEnums.QuestStatus = GameManager.get_quest_status(prereq_id)
		if status != GameEnums.QuestStatus.COMPLETED:
			return false
	return true

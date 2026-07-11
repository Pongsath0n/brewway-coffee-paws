extends TestBase


func before_each() -> void:
	GameManager.reset_session_to_menu()
	if SceneManager.has_method("reset_runtime_state"):
		SceneManager.reset_runtime_state()


func after_each() -> void:
	GameManager.reset_session_to_menu()
	if SceneManager.has_method("reset_runtime_state"):
		SceneManager.reset_runtime_state()


func test_new_game_creates_fresh_session() -> void:
	var ok := GameManager.start_new_game("unit_new_game")
	assert_true(ok, "New game should succeed")
	assert_not_null(GameManager.current_save, "current_save should exist")
	assert_true(GameManager.is_session_active(), "Session should be active")
	assert_true(GameManager.is_intro_pending(), "Intro should be pending")
	assert_false(GameManager.is_intro_completed(), "Intro should not be completed")
	assert_eq(GameManager.current_save.slot_id, "unit_new_game", "Slot id should match request")
	assert_eq(GameManager.current_save.money, 500, "Money should default to 500")
	assert_eq(GameManager.current_save.cafe_reputation, 0, "Reputation should start at 0")
	assert_eq(GameManager.get_current_scene_id_runtime(), GameConstants.SCENE_ID_CAFE_INTERIOR, "Runtime scene id should be cafe interior")
	assert_eq(GameManager.get_safe_spawn_point(), GameConstants.DEFAULT_CAFE_INTERIOR_SPAWN, "Spawn point should be default")


func test_new_game_resets_previous_values() -> void:
	var ok := GameManager.start_new_game("unit_reset_1")
	assert_true(ok, "Initial session should succeed")
	GameManager.current_save.money = 999
	GameManager.current_save.cafe_reputation = 77
	GameManager.reset_session_to_menu()
	ok = GameManager.start_new_game("unit_reset_2")
	assert_true(ok, "Second session should also succeed")
	assert_eq(GameManager.current_save.slot_id, "unit_reset_2", "Slot id should reset")
	assert_eq(GameManager.current_save.money, 500, "Money should reset to default")
	assert_eq(GameManager.current_save.cafe_reputation, 0, "Reputation should reset to default")


func test_new_game_duplicate_guard_during_intro() -> void:
	var ok := GameManager.start_new_game("unit_guard")
	assert_true(ok, "Initial new game should succeed")
	var duplicate := GameManager.start_new_game("unit_guard_2")
	assert_false(duplicate, "Duplicate start should be rejected while intro pending")


func test_intro_completion_advances_scene() -> void:
	var ok := GameManager.start_new_game("unit_intro")
	assert_true(ok, "New game should succeed")
	var completed := GameManager.complete_intro(false)
	assert_true(completed, "Intro completion should succeed")
	assert_true(GameManager.is_intro_completed(), "Intro flag should be set")
	assert_false(GameManager.is_intro_pending(), "Intro should no longer be pending")
	assert_eq(GameManager.get_current_scene_id_runtime(), GameConstants.SCENE_ID_CAFE_INTERIOR, "Scene id should be cafe interior")

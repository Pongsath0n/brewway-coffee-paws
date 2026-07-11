extends TestBase

var _new_game_slots: Array[String] = []


func before_each() -> void:
	GameManager.reset_session_to_menu()
	if SceneManager.has_method("reset_runtime_state"):
		SceneManager.reset_runtime_state()
	_new_game_slots.clear()
	if not EventBus.new_game_started.is_connected(_on_new_game_started):
		EventBus.new_game_started.connect(_on_new_game_started)


func after_each() -> void:
	if EventBus.new_game_started.is_connected(_on_new_game_started):
		EventBus.new_game_started.disconnect(_on_new_game_started)
	GameManager.reset_session_to_menu()
	if SceneManager.has_method("reset_runtime_state"):
		SceneManager.reset_runtime_state()


func _on_new_game_started(slot_id: String) -> void:
	_new_game_slots.append(slot_id)


func test_new_game_intro_flow_completes() -> void:
	var ok := GameManager.start_new_game("integration_intro")
	assert_true(ok, "New game should succeed")
	assert_eq(_new_game_slots.size(), 1, "Event should emit once")
	if _new_game_slots.size() != 1:
		return
	assert_eq(_new_game_slots[0], "integration_intro", "Event payload should match slot")
	assert_eq(
		SceneManager.get_last_requested_scene_id(),
		GameConstants.SCENE_ID_INTRO,
		"Intro scene should be requested"
	)
	assert_true(GameManager.is_intro_pending(), "Intro should be pending")
	var completed := GameManager.complete_intro(false)
	assert_true(completed, "Completing intro should succeed")
	assert_eq(
		SceneManager.get_last_requested_scene_id(),
		GameConstants.SCENE_ID_CAFE_INTERIOR,
		"Cafe interior should be requested after intro"
	)
	assert_true(GameManager.is_intro_completed(), "Intro flag should be completed")


func test_new_game_intro_skip() -> void:
	var ok := GameManager.start_new_game("integration_skip")
	assert_true(ok, "New game should succeed")
	var skipped := GameManager.complete_intro(true)
	assert_true(skipped, "Skipping intro should still complete flow")
	assert_eq(
		SceneManager.get_last_requested_scene_id(),
		GameConstants.SCENE_ID_CAFE_INTERIOR,
		"Cafe interior should be requested after skipping intro"
	)
	assert_true(GameManager.is_intro_completed(), "Intro should be marked complete after skip")

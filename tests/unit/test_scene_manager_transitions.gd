extends TestBase

var _executor_calls: Array[Dictionary] = []
var _executor_result_code: int = OK


func before_each() -> void:
	if SceneManager.has_method("reset_runtime_state"):
		SceneManager.reset_runtime_state()

	if SceneManager.has_method("_clear_test_runtime_overrides"):
		SceneManager.call("_clear_test_runtime_overrides")

	_executor_calls.clear()
	_executor_result_code = OK


func after_each() -> void:
	if SceneManager.has_method("_clear_test_runtime_overrides"):
		SceneManager.call("_clear_test_runtime_overrides")

	_executor_calls.clear()
	_executor_result_code = OK


func test_unknown_scene_id_is_rejected() -> void:
	var ok: bool = SceneManager.change_scene_by_id("unknown_scene")
	assert_false(ok, "Unknown scene ids should be rejected")


func test_records_scene_requests_in_headless_mode() -> void:
	var ok: bool = SceneManager.change_scene_by_id(
		GameConstants.SCENE_ID_INTRO
	)

	assert_true(ok, "Intro scene change should be recorded")
	assert_eq(
		SceneManager.get_last_requested_scene_id(),
		GameConstants.SCENE_ID_INTRO,
		"SceneManager should record last requested scene"
	)


func test_duplicate_scene_request_is_blocked() -> void:
	if SceneManager.has_method("reset_runtime_state"):
		SceneManager.reset_runtime_state(
			GameConstants.SCENE_ID_MAIN_MENU
		)

	var ok: bool = SceneManager.change_scene(
		GameConstants.SCENE_MAIN_MENU
	)

	assert_false(
		ok,
		"SceneManager should reject duplicate scene transitions"
	)


func test_transition_request_is_deferred() -> void:
	SceneManager.reset_runtime_state(
		GameConstants.SCENE_ID_MAIN_MENU
	)

	var override_enabled: bool = _enable_test_transition_executor()

	assert_true(
		override_enabled,
		"SceneManager should expose the test transition executor hooks"
	)

	if not override_enabled:
		return

	var ok: bool = SceneManager.change_scene(
		GameConstants.SCENE_INTRO
	)

	assert_true(
		ok,
		"Intro change should be accepted"
	)

	var deferred: bool = bool(
		SceneManager.call("_is_transition_deferred")
	)

	assert_true(
		deferred,
		"Transition should be deferred before execution"
	)

	SceneManager.call("_execute_deferred_transition")
	SceneManager.set_current_scene(GameConstants.SCENE_INTRO)

	assert_eq(
		_executor_calls.size(),
		1,
		"Deferred executor should run once"
	)
	assert_false(SceneManager.is_transition_in_progress(), "Transition flag should clear after execution")


func test_second_request_is_rejected_while_deferred() -> void:
	SceneManager.reset_runtime_state(GameConstants.SCENE_ID_MAIN_MENU)
	var override_enabled := _enable_test_transition_executor()
	assert_true(override_enabled, "Override hooks should be available")
	var first_ok := SceneManager.change_scene(GameConstants.SCENE_INTRO)
	assert_true(first_ok, "First transition should be accepted")
	var second_ok := SceneManager.change_scene_by_id(GameConstants.SCENE_ID_CAFE_INTERIOR)
	assert_false(second_ok, "Second request should be rejected while deferred transition pending")
	SceneManager.call("_execute_deferred_transition")
	SceneManager.set_current_scene(GameConstants.SCENE_INTRO)
	assert_eq(_executor_calls.size(), 1, "Only the first request should execute")


func test_boot_sync_preserves_pending_transition_metadata() -> void:
	SceneManager.reset_runtime_state(
		GameConstants.SCENE_ID_MAIN_MENU
	)

	var ok: bool = SceneManager.change_scene_by_id(
		GameConstants.SCENE_ID_CAFE_INTERIOR
	)

	assert_true(ok, "Cafe request should be accepted")
	assert_eq(
		SceneManager.get_last_requested_scene_id(),
		GameConstants.SCENE_ID_CAFE_INTERIOR,
		"Last requested id should reflect cafe transition"
	)

	SceneManager.set_current_scene(
		GameConstants.SCENE_BOOT
	)

	assert_eq(
		SceneManager.get_last_requested_scene_id(),
		GameConstants.SCENE_ID_CAFE_INTERIOR,
		"Boot sync must not overwrite pending cafe request"
	)


func test_intro_then_cafe_request_is_accepted() -> void:
	SceneManager.reset_runtime_state(
		GameConstants.SCENE_ID_MAIN_MENU
	)

	var intro_ok: bool = SceneManager.change_scene_by_id(
		GameConstants.SCENE_ID_INTRO
	)

	assert_true(
		intro_ok,
		"Intro transition should succeed"
	)

	SceneManager.set_current_scene(
		GameConstants.SCENE_INTRO
	)

	var cafe_ok: bool = SceneManager.change_scene_by_id(
		GameConstants.SCENE_ID_CAFE_INTERIOR
	)

	assert_true(
		cafe_ok,
		"Cafe transition should succeed after intro completes"
	)

	assert_eq(
		SceneManager.get_last_requested_scene_id(),
		GameConstants.SCENE_ID_CAFE_INTERIOR,
		"Cafe interior should remain the last requested scene"
	)


func test_cafe_to_exterior_request_remains_valid() -> void:
	SceneManager.reset_runtime_state(
		GameConstants.SCENE_ID_CAFE_INTERIOR
	)

	SceneManager.set_current_scene(
		GameConstants.SCENE_PROTOTYPE
	)

	var ok: bool = SceneManager.change_scene_by_id(
		GameConstants.SCENE_ID_CAFE_EXTERIOR
	)

	assert_true(
		ok,
		"Exterior transition should succeed from cafe interior"
	)

	assert_eq(
		SceneManager.get_last_requested_scene_id(),
		GameConstants.SCENE_ID_CAFE_EXTERIOR,
		"Exterior scene should be recorded as the last request"
	)


func test_exterior_to_cafe_request_remains_valid() -> void:
	SceneManager.reset_runtime_state(
		GameConstants.SCENE_ID_CAFE_EXTERIOR
	)

	SceneManager.set_current_scene(
		GameConstants.SCENE_PROTOTYPE_2
	)

	var ok: bool = SceneManager.change_scene_by_id(
		GameConstants.SCENE_ID_CAFE_INTERIOR
	)

	assert_true(
		ok,
		"Returning to cafe interior should succeed from exterior"
	)

	assert_eq(
		SceneManager.get_last_requested_scene_id(),
		GameConstants.SCENE_ID_CAFE_INTERIOR,
		"Cafe interior should be the last requested scene after exterior return"
	)


func test_same_scene_request_relies_on_completed_state() -> void:
	SceneManager.set_current_scene(
		GameConstants.SCENE_PROTOTYPE
	)

	var ok: bool = SceneManager.change_scene(
		GameConstants.SCENE_PROTOTYPE
	)

	assert_false(
		ok,
		"SceneManager should reject reloading the already active scene"
	)


func test_transition_flag_clears_when_scene_sets_current() -> void:
	SceneManager._transition_in_progress = true

	SceneManager.set_current_scene(
		GameConstants.SCENE_MAIN_MENU
	)

	assert_false(
		SceneManager.is_transition_in_progress(),
		"Transition flag should clear once scene completes"
	)


func test_headless_recording_is_distinct_from_completion() -> void:
	SceneManager.reset_runtime_state(
		GameConstants.SCENE_ID_MAIN_MENU
	)

	SceneManager.call(
		"_record_headless_transition",
		GameConstants.SCENE_PROTOTYPE,
		GameConstants.SCENE_ID_CAFE_INTERIOR,
		GameConstants.DEFAULT_CAFE_INTERIOR_SPAWN
	)

	assert_eq(
		SceneManager.get_headless_recorded_scene_id(),
		GameConstants.SCENE_ID_CAFE_INTERIOR,
		"Headless recording should capture scene id"
	)

	assert_ne(
		SceneManager.get_current_scene_id(),
		SceneManager.get_headless_recorded_scene_id(),
		"Headless recordings must not mutate the active scene"
	)


func test_override_cleanup_restores_headless_mode() -> void:
	SceneManager.reset_runtime_state(GameConstants.SCENE_ID_MAIN_MENU)
	var enabled := _enable_test_transition_executor()
	assert_true(enabled, "Override should be enabled for cleanup test")
	SceneManager.change_scene(GameConstants.SCENE_INTRO)
	SceneManager.call("_execute_deferred_transition")
	assert_eq(_executor_calls.size(), 1, "Override should execute once before cleanup")
	SceneManager.set_current_scene(GameConstants.SCENE_INTRO)
	SceneManager.call("_clear_test_runtime_overrides")
	_executor_calls.clear()
	var recorded_ok := SceneManager.change_scene_by_id(GameConstants.SCENE_ID_CAFE_INTERIOR)
	assert_true(recorded_ok, "Headless recording should still succeed after cleanup")
	assert_eq(
		SceneManager.get_headless_recorded_scene_id(),
		GameConstants.SCENE_ID_CAFE_INTERIOR,
		"Headless mode should record transitions when override is cleared"
	)


func test_test_executor_failure_clears_pending_state() -> void:
	SceneManager.reset_runtime_state(GameConstants.SCENE_ID_MAIN_MENU)
	var enabled := _enable_test_transition_executor()
	assert_true(enabled, "Override should be enabled for failure test")
	_set_executor_result(ERR_CANT_CREATE)
	var ok := SceneManager.change_scene(GameConstants.SCENE_INTRO)
	assert_true(ok, "Deferred request should still be accepted before executor failure")
	SceneManager.call("_execute_deferred_transition")
	assert_eq(_executor_calls.size(), 1, "Executor should have been invoked")
	assert_false(SceneManager.is_transition_in_progress(), "Transition flag must clear after executor failure")
	assert_eq(
		SceneManager.get_accepted_scene_id(),
		"",
		"Accepted scene metadata should stay empty on failure"
	)
	_set_executor_result(OK)


func test_boot_scene_sets_stable_scene_id() -> void:
	SceneManager.set_current_scene(GameConstants.SCENE_BOOT)
	assert_eq(
		SceneManager.get_current_scene_id(),
		GameConstants.SCENE_ID_BOOT,
		"Boot scene should resolve to a stable scene id"
	)


func test_reset_runtime_state_clears_test_overrides() -> void:
	var enabled := _enable_test_transition_executor()
	assert_true(enabled, "Override should enable before reset")
	SceneManager.reset_runtime_state(GameConstants.SCENE_ID_MAIN_MENU)
	var ok := SceneManager.change_scene(GameConstants.SCENE_INTRO)
	assert_true(ok, "Headless request should still be accepted after reset")
	assert_false(bool(SceneManager.call("_is_transition_deferred")), "Reset should clear deferred flag")
	assert_eq(_executor_calls.size(), 0, "Cleared overrides should prevent executor from running")
	assert_eq(
		SceneManager.get_headless_recorded_scene_id(),
		GameConstants.SCENE_ID_INTRO,
		"Headless recording should capture intro request after reset"
	)


func test_normal_headless_request_does_not_call_test_executor() -> void:
	SceneManager.reset_runtime_state(GameConstants.SCENE_ID_MAIN_MENU)
	if SceneManager.has_method("_set_test_transition_executor"):
		SceneManager.call("_set_test_transition_executor", Callable(self, "_fake_transition_executor"))
	var ok := SceneManager.change_scene_by_id(GameConstants.SCENE_ID_CAFE_INTERIOR)
	assert_true(ok, "Headless cafe request should succeed without explicit override")
	assert_eq(_executor_calls.size(), 0, "Executor must not run when not explicitly allowed")
	assert_eq(
		SceneManager.get_headless_recorded_scene_id(),
		GameConstants.SCENE_ID_CAFE_INTERIOR,
		"Headless record should capture cafe request"
	)


func test_test_executor_does_not_require_scene_tree() -> void:
	SceneManager.reset_runtime_state(GameConstants.SCENE_ID_MAIN_MENU)
	var runtime_available := bool(SceneManager.call("_can_issue_runtime_transition"))
	assert_false(runtime_available, "SceneManager should report runtime unavailable in headless tests")
	var enabled := _enable_test_transition_executor()
	assert_true(enabled, "Override should enable without a scene tree")
	var ok := SceneManager.change_scene(GameConstants.SCENE_PROTOTYPE)
	assert_true(ok, "Prototype transition should be accepted for test executor")
	var deferred := bool(SceneManager.call("_is_transition_deferred"))
	assert_true(deferred, "Deferred flag should be set for executor path")
	SceneManager.call("_execute_deferred_transition")
	SceneManager.set_current_scene(GameConstants.SCENE_PROTOTYPE)
	assert_eq(_executor_calls.size(), 1, "Executor should run even without a SceneTree")


func _enable_test_transition_executor() -> bool:
	if not SceneManager.has_method(
		"_set_test_allow_runtime_transitions"
	):
		return false

	if not SceneManager.has_method(
		"_set_test_transition_executor"
	):
		return false

	SceneManager.call(
		"_set_test_allow_runtime_transitions",
		true
	)

	SceneManager.call(
		"_set_test_transition_executor",
		Callable(self, "_fake_transition_executor")
	)

	return true


func _fake_transition_executor(
	scene_path: String,
	scene_id: String
) -> int:
	_executor_calls.append({
		"path": scene_path,
		"id": scene_id,
	})

	return _executor_result_code


func _set_executor_result(result_code: int) -> void:
	_executor_result_code = result_code

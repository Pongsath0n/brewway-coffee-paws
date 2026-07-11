extends Node

## SceneManager: Handles explicit scene transitions between small
## connected scenes. Not a seamless open world — each scene loads
## separately with defined spawn points.
##
## Tracks pending spawn point so the destination scene knows
## where to place the player.

const _SCENE_MAP: Dictionary = {
	GameConstants.SCENE_ID_BOOT: GameConstants.SCENE_BOOT,
	GameConstants.SCENE_ID_MAIN_MENU: GameConstants.SCENE_MAIN_MENU,
	GameConstants.SCENE_ID_INTRO: GameConstants.SCENE_INTRO,
	GameConstants.SCENE_ID_CAFE_INTERIOR: GameConstants.SCENE_PROTOTYPE,
	GameConstants.SCENE_ID_CAFE_EXTERIOR: GameConstants.SCENE_PROTOTYPE_2,
}

enum TransitionMode {
	NONE,
	TEST_EXECUTOR,
	REAL_RUNTIME,
	HEADLESS_RECORD,
}

var _current_scene_path: String = ""
var _current_scene_id: String = ""
var _pending_spawn_point: String = ""
var _last_requested_scene_path: String = ""
var _last_requested_scene_id: String = ""
var _headless_recorded_scene_path: String = ""
var _headless_recorded_scene_id: String = ""
var _transition_in_progress: bool = false
var _accepted_scene_path: String = ""
var _accepted_scene_id: String = ""
var _queued_scene_path: String = ""
var _queued_scene_id: String = ""
var _queued_spawn_point: String = ""
var _deferred_transition_pending: bool = false
var _pending_transition_mode: int = TransitionMode.NONE

var _test_allow_runtime_transitions: bool = false
var _test_transition_executor: Callable = Callable()


func _ready() -> void:
	AppLogger.info("SceneManager", "SceneManager initialized")


func change_scene(scene_path: String, spawn_point: String = "default", scene_id_override: String = "") -> bool:
	if scene_path.is_empty():
		AppLogger.error("SceneManager", "Cannot change scene — empty path provided")
		return false

	var scene_id := scene_id_override
	if scene_id.is_empty():
		scene_id = _scene_id_from_path(scene_path)
	_log_transition_request(scene_id, spawn_point)
	_log_transition_resolved(scene_id, scene_path)
	_last_requested_scene_path = scene_path
	_last_requested_scene_id = scene_id
	if _transition_in_progress:
		AppLogger.warn(
			"SceneManager",
			"Transition already in progress — rejecting request for: %s" % scene_path
		)
		return false
	if not scene_path.is_empty() and scene_path == _current_scene_path:
		AppLogger.warn("SceneManager", "Attempted to change to already-loaded scene: %s" % scene_path)
		return false

	_pending_spawn_point = spawn_point
	EventBus.scene_change_requested.emit(scene_path, spawn_point)
	var mode := _determine_transition_mode()
	match mode:
		TransitionMode.TEST_EXECUTOR, TransitionMode.REAL_RUNTIME:
			return _queue_deferred_transition(scene_path, scene_id, spawn_point, mode)
		TransitionMode.HEADLESS_RECORD:
			_record_headless_transition(scene_path, scene_id, spawn_point)
			return true
		_:
			AppLogger.error(
				"SceneManager",
				"Transition mode could not be determined for scene_id=%s path=%s" % [scene_id, scene_path]
			)
			return false


func change_scene_by_id(scene_id: String, spawn_point: String = "default") -> bool:
	var scene_path := get_scene_path(scene_id)
	if scene_path.is_empty():
		AppLogger.error("SceneManager", "Unknown scene id: %s" % scene_id)
		return false
	return change_scene(scene_path, spawn_point, scene_id)


func get_scene_path(scene_id: String) -> String:
	return _SCENE_MAP.get(scene_id, "")


func get_pending_spawn_point() -> String:
	return _pending_spawn_point


func set_current_scene(scene_path: String) -> void:
	_headless_recorded_scene_path = ""
	_headless_recorded_scene_id = ""
	_set_current_scene_internal(scene_path)


func get_current_scene() -> String:
	return _current_scene_path


func get_current_scene_id() -> String:
	return _current_scene_id


func get_last_requested_scene_path() -> String:
	return _last_requested_scene_path


func get_last_requested_scene_id() -> String:
	return _last_requested_scene_id


func get_accepted_scene_path() -> String:
	return _accepted_scene_path


func get_accepted_scene_id() -> String:
	return _accepted_scene_id


func is_transition_in_progress() -> bool:
	return _transition_in_progress


func get_headless_recorded_scene_path() -> String:
	return _headless_recorded_scene_path


func get_headless_recorded_scene_id() -> String:
	return _headless_recorded_scene_id


func get_scene_id_for_path(scene_path: String) -> String:
	return _scene_id_from_path(scene_path)


func reset_runtime_state(default_scene_id: String = GameConstants.SCENE_ID_MAIN_MENU) -> void:
	_clear_test_runtime_overrides()
	_pending_spawn_point = ""
	_last_requested_scene_path = ""
	_last_requested_scene_id = ""
	_headless_recorded_scene_path = ""
	_headless_recorded_scene_id = ""
	_transition_in_progress = false
	_accepted_scene_path = ""
	_accepted_scene_id = ""
	_queued_scene_path = ""
	_queued_scene_id = ""
	_queued_spawn_point = ""
	_deferred_transition_pending = false
	_pending_transition_mode = TransitionMode.NONE
	if default_scene_id.is_empty():
		_current_scene_path = ""
		_current_scene_id = ""
		return
	var default_path := get_scene_path(default_scene_id)
	if default_path.is_empty():
		_current_scene_path = ""
		_current_scene_id = ""
		return
	_current_scene_path = default_path
	_current_scene_id = default_scene_id


func _record_headless_transition(scene_path: String, scene_id: String, spawn_point: String) -> void:
	_headless_recorded_scene_path = scene_path
	_headless_recorded_scene_id = scene_id
	_transition_in_progress = false
	_pending_transition_mode = TransitionMode.NONE
	AppLogger.info(
		"SceneManager",
		"HEADLESS_TRANSITION_RECORDED scene_id=%s path=%s spawn=%s" % [
			scene_id,
			scene_path,
			spawn_point
		]
	)


func _determine_transition_mode() -> int:
	if _has_valid_test_executor():
		return TransitionMode.TEST_EXECUTOR
	if _has_real_runtime_tree():
		return TransitionMode.REAL_RUNTIME
	return TransitionMode.HEADLESS_RECORD


func _queue_deferred_transition(scene_path: String, scene_id: String, spawn_point: String, mode: int) -> bool:
	if _transition_in_progress:
		return false
	_transition_in_progress = true
	_queued_scene_path = scene_path
	_queued_scene_id = scene_id
	_queued_spawn_point = spawn_point
	_pending_transition_mode = mode
	if not _deferred_transition_pending:
		_deferred_transition_pending = true
		call_deferred("_execute_deferred_transition")
	AppLogger.info(
		"SceneManager",
		"SCENE_TRANSITION_DEFERRED scene_id=%s path=%s spawn=%s mode=%s transition_in_progress=%s deferred=%s" % [
			scene_id,
			scene_path,
			spawn_point,
			_transition_mode_label(mode),
			str(_transition_in_progress),
			str(_deferred_transition_pending)
		]
	)
	return true


func _can_issue_runtime_transition() -> bool:
	return is_inside_tree()


func _set_current_scene_internal(scene_path: String) -> void:
	_current_scene_path = scene_path
	_current_scene_id = _scene_id_from_path(scene_path)
	_transition_in_progress = false
	EventBus.scene_changed.emit(scene_path)
	AppLogger.info(
		"SceneManager",
		"SCENE_TRANSITION_COMPLETED scene_id=%s path=%s" % [_current_scene_id, scene_path]
	)


func _log_transition_request(scene_id: String, spawn_point: String) -> void:
	var inside := is_inside_tree()
	var tree_available := false
	if inside:
		var tree := get_tree()
		tree_available = tree != null
	AppLogger.info(
		"SceneManager",
		"SCENE_TRANSITION_REQUEST scene_id=%s spawn_point=%s is_inside_tree=%s tree_available=%s transition_in_progress=%s current_scene_id=%s last_requested_scene_id=%s" % [
			scene_id,
			spawn_point,
			str(inside),
			str(tree_available),
			str(_transition_in_progress),
			_current_scene_id,
			_last_requested_scene_id
		]
	)


func _log_transition_resolved(scene_id: String, scene_path: String) -> void:
	var resource_exists := not scene_path.is_empty() and ResourceLoader.exists(scene_path)
	AppLogger.info(
		"SceneManager",
		"SCENE_TRANSITION_RESOLVED scene_id=%s path=%s resource_exists=%s" % [
			scene_id,
			scene_path,
			str(resource_exists)
		]
	)


func _execute_deferred_transition() -> bool:
	if not _deferred_transition_pending:
		return false
	_deferred_transition_pending = false
	if _queued_scene_path.is_empty() or _pending_transition_mode == TransitionMode.NONE:
		_clear_pending_transition_state()
		return false
	var scene_path := _queued_scene_path
	var scene_id := _queued_scene_id
	var mode := _pending_transition_mode
	AppLogger.info(
		"SceneManager",
		"SCENE_TRANSITION_EXECUTE scene_id=%s path=%s mode=%s" % [
			scene_id,
			scene_path,
			_transition_mode_label(mode)
		]
	)
	var result := OK
	match mode:
		TransitionMode.TEST_EXECUTOR:
			if not _has_valid_test_executor():
				_clear_pending_transition_state()
				return false
			result = int(_test_transition_executor.call(scene_path, scene_id))
		TransitionMode.REAL_RUNTIME:
			var tree := get_tree()
			if tree == null:
				_clear_pending_transition_state()
				return false
			result = tree.change_scene_to_file(scene_path)
		_:
			_clear_pending_transition_state()
			return false
	AppLogger.info(
		"SceneManager",
		"SCENE_TRANSITION_ACCEPTED scene_id=%s path=%s mode=%s result_code=%s result_text=%s" % [
			scene_id,
			scene_path,
			_transition_mode_label(mode),
			str(result),
			error_string(result)
		]
	)
	if result != OK:
		AppLogger.error(
			"SceneManager",
			"SCENE_TRANSITION_FAILED scene_id=%s path=%s mode=%s code=%s" % [
				scene_id,
				scene_path,
				_transition_mode_label(mode),
				str(result)
			]
		)
		_clear_pending_transition_state()
		return false
	_accepted_scene_path = scene_path
	_accepted_scene_id = scene_id
	_queued_scene_path = ""
	_queued_scene_id = ""
	_queued_spawn_point = ""
	_pending_transition_mode = TransitionMode.NONE
	return true


func _is_transition_deferred() -> bool:
	return _deferred_transition_pending


func _set_test_allow_runtime_transitions(allow: bool) -> void:
	_test_allow_runtime_transitions = allow


func _set_test_transition_executor(executor: Callable) -> void:
	_test_transition_executor = executor


func _clear_test_runtime_overrides() -> void:
	_test_allow_runtime_transitions = false
	_test_transition_executor = Callable()
	if _pending_transition_mode == TransitionMode.TEST_EXECUTOR:
		_pending_transition_mode = TransitionMode.NONE
	if _deferred_transition_pending and _pending_transition_mode == TransitionMode.NONE:
		_deferred_transition_pending = false
		_clear_pending_transition_state()


func _has_valid_test_executor() -> bool:
	return _test_allow_runtime_transitions and _test_transition_executor.is_valid()


func _has_real_runtime_tree() -> bool:
	if not _can_issue_runtime_transition():
		return false
	var tree := get_tree()
	return tree != null


func _clear_pending_transition_state() -> void:
	_transition_in_progress = false
	_queued_scene_path = ""
	_queued_scene_id = ""
	_queued_spawn_point = ""
	_pending_transition_mode = TransitionMode.NONE


func _transition_mode_label(mode: int) -> String:
	match mode:
		TransitionMode.TEST_EXECUTOR:
			return "TEST_EXECUTOR"
		TransitionMode.REAL_RUNTIME:
			return "REAL_RUNTIME"
		TransitionMode.HEADLESS_RECORD:
			return "HEADLESS_RECORD"
		_:
			return "NONE"


func _scene_id_from_path(scene_path: String) -> String:
	for id in _SCENE_MAP.keys():
		if _SCENE_MAP[id] == scene_path:
			return id
	return ""

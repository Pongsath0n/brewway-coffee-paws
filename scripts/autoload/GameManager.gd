extends Node

## GameManager: Top-level game state coordinator.
## Holds the active SaveData and current game mode.
## Does NOT own every system — each manager is independent.
## Cross-system communication goes through EventBus.

var current_save: SaveData = null
var game_mode: GameEnums.GameMode = GameEnums.GameMode.BOOT
var is_debug: bool = false

var _session_active: bool = false
var _intro_pending: bool = false
var _intro_completed: bool = false
var _new_game_initializing: bool = false
var _current_scene_id: String = ""
var _safe_spawn_point: String = GameConstants.DEFAULT_CAFE_INTERIOR_SPAWN


func _ready() -> void:
	is_debug = OS.is_debug_build()
	AppLogger.info("GameManager", "GameManager initialized (debug=%s)" % str(is_debug))


func start_new_game(slot_id: String = "slot_1") -> bool:
	if _new_game_initializing:
		AppLogger.warn("GameManager", "New game already initializing")
		return false
	if _session_active and _intro_pending and not _intro_completed:
		AppLogger.warn("GameManager", "New game already active — intro pending")
		return false

	_new_game_initializing = true
	_clear_runtime_session()
	current_save = _create_initial_save(slot_id)
	_session_active = true
	_intro_pending = true
	_intro_completed = false
	_current_scene_id = GameConstants.SCENE_ID_CAFE_INTERIOR
	_safe_spawn_point = GameConstants.DEFAULT_CAFE_INTERIOR_SPAWN
	set_game_mode(GameEnums.GameMode.MENU)
	AppLogger.info("GameManager", "New game started (slot=%s)" % slot_id)
	EventBus.new_game_started.emit(slot_id)

	var intro_loaded := _show_intro_scene()
	_new_game_initializing = false
	if not intro_loaded:
		AppLogger.error("GameManager", "Unable to load intro scene; resetting to menu")
		reset_session_to_menu()
		return false
	return true


func load_game(slot_id: String = "slot_1") -> bool:
	var save := SaveManager.load_game(slot_id)
	if save == null:
		return false
	current_save = save
	_session_active = true
	_intro_pending = false
	_intro_completed = true
	_current_scene_id = SceneManager.get_scene_id_for_path(save.current_scene)
	_safe_spawn_point = GameConstants.DEFAULT_CAFE_INTERIOR_SPAWN
	set_game_mode(GameEnums.GameMode.GAMEPLAY)
	return true


func set_game_mode(mode: GameEnums.GameMode) -> void:
	if game_mode == mode:
		return
	game_mode = mode
	EventBus.game_mode_changed.emit(mode)
	AppLogger.info("GameManager", "Game mode changed to: %s" % GameEnums.GameMode.keys()[mode])


func get_story_flag(flag: String) -> bool:
	if current_save == null:
		return false
	return current_save.story_flags.get(flag, false)


func set_story_flag(flag: String, value: bool = true) -> void:
	if current_save == null:
		AppLogger.warn("GameManager", "Cannot set story flag — no active save")
		return
	current_save.story_flags[flag] = value


func get_quest_status(quest_id: String) -> GameEnums.QuestStatus:
	if current_save == null:
		return GameEnums.QuestStatus.LOCKED
	return current_save.quest_status.get(quest_id, GameEnums.QuestStatus.LOCKED)


func set_quest_status(quest_id: String, status: GameEnums.QuestStatus) -> void:
	if current_save == null:
		return
	current_save.quest_status[quest_id] = status
	match status:
		GameEnums.QuestStatus.ACTIVE:
			EventBus.quest_started.emit(quest_id)
		GameEnums.QuestStatus.COMPLETED:
			EventBus.quest_completed.emit(quest_id)
		GameEnums.QuestStatus.FAILED:
			EventBus.quest_failed.emit(quest_id)


func complete_intro(skipped: bool) -> bool:
	if not _session_active:
		AppLogger.warn("GameManager", "Cannot complete intro — no active session")
		return false
	if not _intro_pending or _intro_completed:
		AppLogger.warn("GameManager", "Intro already completed or not pending")
		return false
	AppLogger.info(
		"GameManager",
		"INTRO_COMPLETE_ACCEPTED intro_pending_before=%s session_active=%s target_scene_id=%s" % [
			str(_intro_pending),
			str(_session_active),
			GameConstants.SCENE_ID_CAFE_INTERIOR
		]
	)
	_intro_pending = false
	_intro_completed = true
	if current_save != null:
		current_save.story_flags["intro_completed"] = true
	return _enter_cafe_interior()


func reset_session_to_menu() -> void:
	_clear_runtime_session()
	set_game_mode(GameEnums.GameMode.MENU)


func is_session_active() -> bool:
	return _session_active


func is_intro_pending() -> bool:
	return _intro_pending


func is_intro_completed() -> bool:
	return _intro_completed


func get_current_scene_id_runtime() -> String:
	return _current_scene_id


func get_safe_spawn_point() -> String:
	return _safe_spawn_point


func set_safe_spawn_point(spawn_id: String) -> void:
	_safe_spawn_point = spawn_id


func _clear_runtime_session() -> void:
	current_save = null
	_session_active = false
	_intro_pending = false
	_intro_completed = false
	_current_scene_id = ""
	_safe_spawn_point = GameConstants.DEFAULT_CAFE_INTERIOR_SPAWN
	_new_game_initializing = false


func _create_initial_save(slot_id: String) -> SaveData:
	var save := SaveData.new()
	save.slot_id = slot_id
	save.current_scene = SceneManager.get_scene_path(GameConstants.SCENE_ID_CAFE_INTERIOR)
	if save.current_scene.is_empty():
		save.current_scene = GameConstants.SCENE_PROTOTYPE
	save.current_day = 1
	save.current_time_phase = GameEnums.TimePhase.MORNING
	save.current_season = GameEnums.Season.SUMMER
	save.current_weather = GameEnums.WeatherType.CLEAR
	save.cafe_level = GameEnums.CafeLevel.LEVEL_1
	save.money = 500
	save.cafe_reputation = 0
	save.cat_reputation = 0
	save.dog_reputation = 0
	save.quest_status.clear()
	save.quest_status[GameConstants.DEFAULT_QUEST_ID] = GameEnums.QuestStatus.ACTIVE
	save.story_flags.clear()
	return save


func _show_intro_scene() -> bool:
	var scene_path := SceneManager.get_scene_path(GameConstants.SCENE_ID_INTRO)
	if scene_path.is_empty():
		AppLogger.error("GameManager", "Intro scene path missing for id '%s'" % GameConstants.SCENE_ID_INTRO)
		return false
	var changed := SceneManager.change_scene_by_id(GameConstants.SCENE_ID_INTRO)
	if not changed:
		AppLogger.error("GameManager", "SceneManager rejected intro scene change request")
		return false
	return true


func _enter_cafe_interior() -> bool:
	var scene_path := SceneManager.get_scene_path(GameConstants.SCENE_ID_CAFE_INTERIOR)
	if scene_path.is_empty():
		AppLogger.error("GameManager", "Cafe interior scene path missing")
		return false
	var changed := SceneManager.change_scene_by_id(GameConstants.SCENE_ID_CAFE_INTERIOR, _safe_spawn_point)
	if not changed:
		AppLogger.error(
			"GameManager",
			"SceneManager rejected cafe interior transition (spawn=%s)" % _safe_spawn_point
		)
		return false
	_current_scene_id = GameConstants.SCENE_ID_CAFE_INTERIOR
	if current_save != null:
		current_save.current_scene = scene_path
	set_game_mode(GameEnums.GameMode.GAMEPLAY)
	return true

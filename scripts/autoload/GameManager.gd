extends Node

## GameManager: Top-level game state coordinator.
## Holds the active SaveData and current game mode.
## Does NOT own every system — each manager is independent.
## Cross-system communication goes through EventBus.

var current_save: SaveData = null
var game_mode: GameEnums.GameMode = GameEnums.GameMode.BOOT
var is_debug: bool = false


func _ready() -> void:
	is_debug = OS.is_debug_build()
	AppLogger.info("GameManager", "GameManager initialized (debug=%s)" % str(is_debug))


func start_new_game(slot_id: String = "slot_1") -> void:
	current_save = SaveData.new()
	current_save.slot_id = slot_id
	current_save.current_scene = GameConstants.SCENE_PROTOTYPE
	current_save.current_day = 1
	current_save.current_time_phase = GameEnums.TimePhase.MORNING
	current_save.current_season = GameEnums.Season.SUMMER
	current_save.current_weather = GameEnums.WeatherType.CLEAR
	current_save.cafe_level = GameEnums.CafeLevel.LEVEL_1
	current_save.money = 500
	current_save.cafe_reputation = 0
	current_save.cat_reputation = 0
	current_save.dog_reputation = 0
	set_game_mode(GameEnums.GameMode.GAMEPLAY)
	AppLogger.info("GameManager", "New game started (slot=%s)" % slot_id)


func load_game(slot_id: String = "slot_1") -> bool:
	var save := SaveManager.load_game(slot_id)
	if save == null:
		return false
	current_save = save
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

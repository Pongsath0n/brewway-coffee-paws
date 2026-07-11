extends Node2D

## Boot Scene: Entry point for the game.
## Loads all data resources, then transitions to the Main Menu.
## This ensures DataManager is fully populated before any gameplay scene loads.

@onready var _status_label: Label = get_node_or_null("StatusLabel")


func _ready() -> void:
	AppLogger.info("BootScene", "Boot sequence started")
	var current_scene_id := SceneManager.get_current_scene_id()
	var last_requested_id := SceneManager.get_last_requested_scene_id()
	AppLogger.info(
		"BootScene",
		"BOOT_ENTER_TREE scene_manager_current=%s scene_manager_requested=%s" % [
			current_scene_id,
			last_requested_id
		]
	)
	SceneManager.set_current_scene(GameConstants.SCENE_BOOT)
	AppLogger.info(
		"BootScene",
		"BOOT_SYNC scene_manager_current=%s scene_manager_requested=%s" % [
			SceneManager.get_current_scene_id(),
			SceneManager.get_last_requested_scene_id()
		]
	)
	if _status_label:
		_status_label.text = "Loading..."

	# Load all data resources
	DataManager.load_all()

	# Validate data in debug builds
	if OS.is_debug_build():
		var validator := DataValidator.new()
		var result := validator.validate_all()
		if not result.is_valid:
			AppLogger.error("BootScene", "Data validation failed: %s" % str(result.errors))
			if _status_label:
				_status_label.text = "Data validation FAILED — check logs"
			return
		AppLogger.info("BootScene", "Data validation passed")

	if _status_label:
		_status_label.text = "Ready"

	# Transition to main menu
	var success := SceneManager.change_scene(GameConstants.SCENE_MAIN_MENU)
	if not success:
		AppLogger.error("BootScene", "Failed to load Main Menu scene")

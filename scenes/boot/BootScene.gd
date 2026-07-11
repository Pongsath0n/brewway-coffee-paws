extends Node2D

## Boot Scene: Entry point for the game.
## Loads all data resources, then transitions to the Main Menu.
## This ensures DataManager is fully populated before any gameplay scene loads.

@onready var _status_label: Label = get_node_or_null("StatusLabel")


func _ready() -> void:
	AppLogger.info("BootScene", "Boot sequence started")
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
	SceneManager.change_scene(GameConstants.SCENE_MAIN_MENU)

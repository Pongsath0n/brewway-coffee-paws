extends Node2D

## Main Menu: Entry point for player interaction.
## Provides New Game, Load Game, and Quit options.
## Placeholder visual design for Phase 0.

@onready var _new_game_button: Button = get_node_or_null("VBoxContainer/NewGameButton")
@onready var _load_game_button: Button = get_node_or_null("VBoxContainer/LoadGameButton")
@onready var _quit_button: Button = get_node_or_null("VBoxContainer/QuitButton")
@onready var _status_label: Label = get_node_or_null("StatusLabel")

var _new_game_requested: bool = false


func _ready() -> void:
	SceneManager.set_current_scene(GameConstants.SCENE_MAIN_MENU)
	GameManager.set_game_mode(GameEnums.GameMode.MENU)

	if _new_game_button:
		_new_game_button.pressed.connect(_on_new_game)
	if _load_game_button:
		_load_game_button.pressed.connect(_on_load_game)
		_load_game_button.disabled = not SaveManager.has_save()
	if _quit_button:
		_quit_button.pressed.connect(_on_quit)

	AppLogger.info("MainMenu", "Main menu ready")


func _on_new_game() -> void:
	if _new_game_requested:
		AppLogger.warn("MainMenu", "New Game already requested")
		return
	_new_game_requested = true
	_update_status("")
	AppLogger.info("MainMenu", "Starting new game")
	var success := GameManager.start_new_game()
	if not success:
		_new_game_requested = false
		_update_status("Unable to start new game — see logs")
		return
	if _new_game_button:
		_new_game_button.disabled = true
	if _load_game_button:
		_load_game_button.disabled = true
	if _quit_button:
		_quit_button.disabled = true


func _on_load_game() -> void:
	AppLogger.info("MainMenu", "Loading game")
	if GameManager.load_game():
		var scene_path := GameManager.current_save.current_scene
		if scene_path.is_empty():
			scene_path = GameConstants.SCENE_PROTOTYPE
		var changed := SceneManager.change_scene(scene_path, GameConstants.DEFAULT_CAFE_INTERIOR_SPAWN)
		if not changed:
			_update_status("Scene transition failed — see logs")
	else:
		_update_status("Load failed — no valid save")


func _on_quit() -> void:
	get_tree().quit()


func _update_status(message: String) -> void:
	if _status_label:
		_status_label.text = message

extends Node2D

## Main Menu: Entry point for player interaction.
## Provides New Game, Load Game, and Quit options.
## Placeholder visual design for Phase 0.

@onready var _new_game_button: Button = get_node_or_null("VBoxContainer/NewGameButton")
@onready var _load_game_button: Button = get_node_or_null("VBoxContainer/LoadGameButton")
@onready var _quit_button: Button = get_node_or_null("VBoxContainer/QuitButton")
@onready var _status_label: Label = get_node_or_null("StatusLabel")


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
	AppLogger.info("MainMenu", "Starting new game")
	GameManager.start_new_game()
	SceneManager.change_scene(GameConstants.SCENE_PROTOTYPE, "default")


func _on_load_game() -> void:
	AppLogger.info("MainMenu", "Loading game")
	if GameManager.load_game():
		SceneManager.change_scene(GameConstants.SCENE_PROTOTYPE, "default")
	else:
		if _status_label:
			_status_label.text = "Load failed — no valid save"


func _on_quit() -> void:
	get_tree().quit()

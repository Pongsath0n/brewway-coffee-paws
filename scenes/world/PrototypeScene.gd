extends Node2D

## Prototype Gameplay Scene: Demonstrates player movement, interaction,
## and scene transition. Uses geometric placeholder visuals.
##
## This scene represents the Cafe Interior in Phase 0.
## A second scene (PrototypeScene2) represents the Cafe Exterior
## to demonstrate scene transitions.

@export var scene_display_name: String = "Cafe Interior"

@onready var _scene_label: Label = get_node_or_null("SceneLabel")
@onready var _interaction_label: Label = get_node_or_null("InteractionLabel")
var _scene_display_name: String = "Cafe Interior"
var _pending_spawn: String = ""


func _enter_tree() -> void:
	AppLogger.info(
		"PrototypeScene",
		"CAFE_INTERIOR_ENTER_TREE pending_spawn=%s" % SceneManager.get_pending_spawn_point()
	)


func _ready() -> void:
	SceneManager.set_current_scene(scene_file_path)
	GameManager.set_game_mode(GameEnums.GameMode.GAMEPLAY)

	_scene_display_name = scene_display_name
	_refresh_scene_label()

	# Position player at spawn point
	var player := get_node_or_null("Player")
	if player:
		var spawn_id: String = SceneManager.get_pending_spawn_point()
		if spawn_id.is_empty():
			spawn_id = "default"
		_pending_spawn = spawn_id
		_apply_spawn_point(player, spawn_id)

	# Connect interaction signals
	_connect_interactables()

	AppLogger.info(
		"PrototypeScene",
		"CAFE_INTERIOR_READY scene_name=%s spawn=%s" % [_scene_display_name, _pending_spawn]
	)



func set_scene_name(scene_label: String) -> void:
	scene_display_name = scene_label
	_scene_display_name = scene_label
	_refresh_scene_label()


func _refresh_scene_label() -> void:
	if _scene_label:
		_scene_label.text = _scene_display_name


func _apply_spawn_point(player: Node, spawn_id: String) -> void:
	# Load location data to find spawn point coordinates
	var locations := DataManager.get_all("locations")
	for loc_id in locations.keys():
		var loc: LocationData = locations[loc_id]
		if loc.scene_path == scene_file_path:
			for sp in loc.spawn_points:
				if sp.get("id", "") == spawn_id:
					var pos: Dictionary = sp.get("position", {})
					player.position = Vector2(
						float(pos.get("x", 320)),
						float(pos.get("y", 360))
					)
					return
	# Fallback to default position
	player.position = Vector2(320, 360)


func _connect_interactables() -> void:
	for child in get_children():
		if child is Interactable:
			child.interacted.connect(_on_interacted.bind(child))


func _on_interacted(target: Node) -> void:
	var label_key: String = ""
	if target is Interactable:
		label_key = target.interaction_label_key
	if _interaction_label:
		_interaction_label.text = "Interacted: %s" % label_key
		_interaction_label.visible = true
		get_tree().create_timer(2.0).timeout.connect(func(): _interaction_label.visible = false)
	AppLogger.info("PrototypeScene", "Player interacted with: %s" % target.name)

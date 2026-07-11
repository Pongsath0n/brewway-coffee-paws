extends Node2D

## Prototype Gameplay Scene: Demonstrates player movement, interaction,
## and scene transition. Uses geometric placeholder visuals.
##
## This scene represents the Cafe Interior in Phase 0.
## A second scene (PrototypeScene2) represents the Cafe Exterior
## to demonstrate scene transitions.

@onready var _scene_label: Label = get_node_or_null("SceneLabel")
@onready var _interaction_label: Label = get_node_or_null("InteractionLabel")

var _scene_name: String = "Cafe Interior"


func _ready() -> void:
	SceneManager.set_current_scene(scene_file_path)
	GameManager.set_game_mode(GameEnums.GameMode.GAMEPLAY)

	if _scene_label:
		_scene_label.text = _scene_name

	# Position player at spawn point
	var player := get_node_or_null("Player")
	if player:
		var spawn_id: String = SceneManager.get_pending_spawn_point()
		if spawn_id.is_empty():
			spawn_id = "default"
		_apply_spawn_point(player, spawn_id)

	# Connect interaction signals
	_connect_interactables()

	AppLogger.info("PrototypeScene", "%s ready (spawn=%s)" % [_scene_name, SceneManager.get_pending_spawn_point()])


func set_scene_name(name: String) -> void:
	_scene_name = name
	if _scene_label:
		_scene_label.text = _scene_name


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

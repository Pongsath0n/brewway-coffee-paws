class_name SceneTransitionPoint
extends Area2D

## Marks a transition point between connected scenes.
## When the player enters this area and presses interact,
## the scene changes to the configured target.

@export var target_scene: String = ""
@export var target_spawn_point: String = "default"
@export var transition_id: String = ""

var _player_inside: bool = false
var _transition_requested: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		_player_inside = true


func _on_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		_player_inside = false
		_transition_requested = false


func _exit_tree() -> void:
	_player_inside = false
	_transition_requested = false


func _unhandled_input(event: InputEvent) -> void:
	if not _player_inside:
		return
	if not event.is_action_pressed("interact"):
		return
	if not is_inside_tree():
		return
	if target_scene.is_empty():
		return
	if _transition_requested:
		return
	var viewport := get_viewport()
	_mark_input_handled(viewport)
	_request_transition()


func _request_transition() -> void:
	_transition_requested = true
	var changed := _perform_scene_transition()
	if not changed:
		_transition_requested = false
		AppLogger.warn(
			"SceneTransitionPoint",
			"Transition '%s' rejected for scene %s" % [transition_id, target_scene]
		)


func _perform_scene_transition() -> bool:
	return SceneManager.change_scene(target_scene, target_spawn_point)


func _mark_input_handled(viewport: Viewport) -> void:
	if viewport != null and is_instance_valid(viewport):
		viewport.set_input_as_handled()

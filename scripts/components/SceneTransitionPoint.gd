class_name SceneTransitionPoint
extends Area2D

## Marks a transition point between connected scenes.
## When the player enters this area and presses interact,
## the scene changes to the configured target.

@export var target_scene: String = ""
@export var target_spawn_point: String = "default"
@export var transition_id: String = ""

var _player_inside: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		_player_inside = true


func _on_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		_player_inside = false


func _unhandled_input(event: InputEvent) -> void:
	if _player_inside and event.is_action_pressed("interact"):
		if not target_scene.is_empty():
			SceneManager.change_scene(target_scene, target_spawn_point)
		get_viewport().set_input_as_handled()

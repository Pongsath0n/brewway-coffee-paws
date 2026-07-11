class_name Player
extends CharacterBody2D

## Player entity with 4-directional movement and interaction.
## Uses geometric placeholder visuals for Phase 0.

const SPEED: float = GameConstants.PLAYER_SPEED

var _nearest_interactable: Interactable = null


func _ready() -> void:
	add_to_group("player")
	# Find interaction area child
	for child in get_children():
		if child is Area2D and child.has_method("get_overlapping_areas"):
			child.area_entered.connect(_on_area_entered)
			child.area_exited.connect(_on_area_exited)
	AppLogger.info(
		"Player",
		"PLAYER_READY position=%s input_enabled=%s" % [
			str(global_position),
			str(is_physics_processing())
		]
	)


func _physics_process(_delta: float) -> void:
	var input_vector := Vector2.ZERO
	input_vector.x = Input.get_axis("move_left", "move_right")
	input_vector.y = Input.get_axis("move_up", "move_down")

	if input_vector != Vector2.ZERO:
		input_vector = input_vector.normalized()

	velocity = input_vector * SPEED
	move_and_slide()

	if position.length() > 0:
		EventBus.player_moved.emit(position)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		if _nearest_interactable != null:
			_nearest_interactable.interact()
			get_viewport().set_input_as_handled()


func _on_area_entered(area: Area2D) -> void:
	if area is Interactable:
		_nearest_interactable = area as Interactable


func _on_area_exited(area: Area2D) -> void:
	if area == _nearest_interactable:
		_nearest_interactable = null

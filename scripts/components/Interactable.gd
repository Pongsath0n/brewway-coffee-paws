class_name Interactable
extends Area2D

## Base component for interactable objects in the game world.
## Emits a signal when the player interacts with it.
## Derived classes can override interact() to define behavior.

signal interacted

@export var interaction_label_key: String = ""


func interact() -> void:
	interacted.emit()
	EventBus.player_interacted.emit(self)

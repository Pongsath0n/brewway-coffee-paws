extends Node

## SceneManager: Handles explicit scene transitions between small
## connected scenes. Not a seamless open world — each scene loads
## separately with defined spawn points.
##
## Tracks pending spawn point so the destination scene knows
## where to place the player.

var _current_scene_path: String = ""
var _pending_spawn_point: String = ""


func _ready() -> void:
	AppLogger.info("SceneManager", "SceneManager initialized")


func change_scene(scene_path: String, spawn_point: String = "default") -> void:
	if scene_path == _current_scene_path:
		AppLogger.warn("SceneManager", "Attempted to change to already-loaded scene: %s" % scene_path)
		return

	AppLogger.info("SceneManager", "Transitioning to: %s (spawn=%s)" % [scene_path, spawn_point])
	_pending_spawn_point = spawn_point
	EventBus.scene_change_requested.emit(scene_path, spawn_point)
	get_tree().change_scene_to_file(scene_path)


func get_pending_spawn_point() -> String:
	return _pending_spawn_point


func set_current_scene(scene_path: String) -> void:
	_current_scene_path = scene_path
	EventBus.scene_changed.emit(scene_path)
	AppLogger.info("SceneManager", "Scene changed to: %s" % scene_path)


func get_current_scene() -> String:
	return _current_scene_path

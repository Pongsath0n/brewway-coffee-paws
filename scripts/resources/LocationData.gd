class_name LocationData
extends Resource

## Data definition for a game location/scene.
## Each location loads separately and connects through explicit transitions.
## Locations define spawn points, animal spawn weights, NPC IDs,
## and transition points to other locations.

@export var id: String = ""
@export var display_name_key: String = ""
@export var scene_path: String = ""
@export var animal_spawn_weights: Dictionary = {}
@export var npc_ids: Array[String] = []
@export var transition_points: Array[Dictionary] = []
@export var spawn_points: Array[Dictionary] = []
@export var interaction_points: Array[Dictionary] = []


static func from_dict(data: Dictionary) -> LocationData:
	var resource := LocationData.new()
	resource.id = data.get("id", "")
	resource.display_name_key = data.get("display_name_key", "")
	resource.scene_path = data.get("scene_path", "")
	var asw: Dictionary = data.get("animal_spawn_weights", {})
	for key in asw.keys():
		resource.animal_spawn_weights[key] = int(asw[key])
	resource.npc_ids.assign(data.get("npc_ids", []))
	resource.transition_points.assign(data.get("transition_points", []))
	resource.spawn_points.assign(data.get("spawn_points", []))
	resource.interaction_points.assign(data.get("interaction_points", []))
	return resource


func to_dict() -> Dictionary:
	return {
		"id": id,
		"display_name_key": display_name_key,
		"scene_path": scene_path,
		"animal_spawn_weights": animal_spawn_weights,
		"npc_ids": npc_ids,
		"transition_points": transition_points,
		"spawn_points": spawn_points,
		"interaction_points": interaction_points,
	}

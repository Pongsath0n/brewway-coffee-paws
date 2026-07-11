class_name QuestData
extends Resource

## Data definition for a quest.
## Quests have prerequisites (other quest IDs), objectives, rewards,
## and story flags they set upon completion.
## Circular quest dependencies are detected by the data validator.

@export var id: String = ""
@export var display_name_key: String = ""
@export var description_key: String = ""
@export var chapter: int = 1
@export var prerequisites: Array[String] = []
@export var objectives: Array[Dictionary] = []
@export var rewards: Dictionary = {}
@export var flags_set: Array[String] = []
@export var flags_required: Array[String] = []


static func from_dict(data: Dictionary) -> QuestData:
	var resource := QuestData.new()
	resource.id = data.get("id", "")
	resource.display_name_key = data.get("display_name_key", "")
	resource.description_key = data.get("description_key", "")
	resource.chapter = int(data.get("chapter", 1))
	resource.prerequisites.assign(data.get("prerequisites", []))
	resource.objectives.assign(data.get("objectives", []))
	resource.rewards = data.get("rewards", {})
	resource.flags_set.assign(data.get("flags_set", []))
	resource.flags_required.assign(data.get("flags_required", []))
	return resource


func to_dict() -> Dictionary:
	return {
		"id": id,
		"display_name_key": display_name_key,
		"description_key": description_key,
		"chapter": chapter,
		"prerequisites": prerequisites,
		"objectives": objectives,
		"rewards": rewards,
		"flags_set": flags_set,
		"flags_required": flags_required,
	}

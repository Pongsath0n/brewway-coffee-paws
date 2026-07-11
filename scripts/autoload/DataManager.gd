extends Node

## DataManager: Central data loading and caching service.
## Loads JSON content files from res://data/ directories, parses them
## into typed Resource objects, and caches them by stable ID.
##
## All content is data-driven. Gameplay systems request data from
## DataManager rather than embedding content in scenes.

const DATA_ROOT: String = "res://data/"

var _cache: Dictionary = {}
var _loaded: bool = false

# Maps data type names to their directory and resource class.
const _DATA_REGISTRY: Dictionary = {
	"breeds": {"dir": "breeds/", "class": "BreedData"},
	"tiers": {"dir": "tiers/", "class": "TierData"},
	"personalities": {"dir": "personalities/", "class": "PersonalityData"},
	"traits": {"dir": "traits/", "class": "TraitData"},
	"abilities": {"dir": "abilities/", "class": "AbilityData"},
	"menu_items": {"dir": "menu/", "class": "MenuItemData"},
	"quests": {"dir": "quests/", "class": "QuestData"},
	"events": {"dir": "events/", "class": "EventData"},
	"weather": {"dir": "weather/", "class": "WeatherData"},
	"seasons": {"dir": "seasons/", "class": "SeasonData"},
	"locations": {"dir": "locations/", "class": "LocationData"},
}


func _ready() -> void:
	AppLogger.info("DataManager", "DataManager initialized")


func load_all() -> void:
	if _loaded:
		AppLogger.warn("DataManager", "Data already loaded, skipping")
		return

	for data_type in _DATA_REGISTRY.keys():
		_load_data_type(data_type)

	_loaded = true
	AppLogger.info("DataManager", "All data loaded (%d types)" % _DATA_REGISTRY.size())
	EventBus.data_loaded.emit("all")


func _load_data_type(data_type: String) -> void:
	var entry: Dictionary = _DATA_REGISTRY[data_type]
	var dir_path: String = DATA_ROOT + entry["dir"]
	var resource_class: String = entry["class"]

	var dir := DirAccess.open(dir_path)
	if dir == null:
		AppLogger.warn("DataManager", "Directory not found: %s" % dir_path)
		EventBus.data_load_failed.emit(data_type, "Directory not found: %s" % dir_path)
		return

	var count: int = 0
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".json"):
			var full_path := dir_path + file_name
			var json_result: Variant = _load_json_file(full_path)
			if json_result == null:
				AppLogger.error("DataManager", "Failed to parse: %s" % full_path)
				EventBus.data_load_failed.emit(data_type, "Parse error in %s" % file_name)
				file_name = dir.get_next()
				continue

			var resource := _dict_to_resource(json_result, resource_class)
			if resource == null:
				AppLogger.error("DataManager", "Failed to create resource from: %s" % full_path)
				file_name = dir.get_next()
				continue

			if not _cache.has(data_type):
				_cache[data_type] = {}

			var res_id: String = resource.get("id")
			if res_id.is_empty():
				AppLogger.error("DataManager", "Resource missing ID in: %s" % full_path)
				file_name = dir.get_next()
				continue

			if _cache[data_type].has(res_id):
				AppLogger.error("DataManager", "Duplicate ID '%s' in %s" % [res_id, full_path])
				file_name = dir.get_next()
				continue

			_cache[data_type][res_id] = resource
			count += 1

		file_name = dir.get_next()
	dir.list_dir_end()

	AppLogger.info("DataManager", "Loaded %d %s" % [count, data_type])
	EventBus.data_loaded.emit(data_type)


func _load_json_file(path: String) -> Variant:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		AppLogger.error("DataManager", "Cannot open file: %s" % path)
		return null

	var text := file.get_as_text()
	file.close()

	var json := JSON.new()
	var err := json.parse(text)
	if err != OK:
		AppLogger.error("DataManager", "JSON parse error in %s: %s (line %d)" % [path, json.get_error_message(), json.get_error_line()])
		return null

	return json.data


func _dict_to_resource(data: Variant, resource_class: String) -> Resource:
	if typeof(data) != TYPE_DICTIONARY:
		AppLogger.error("DataManager", "Expected dictionary, got %s" % typeof(data))
		return null

	var script_path := "res://scripts/resources/%s.gd" % resource_class
	var script := load(script_path)
	if script == null:
		AppLogger.error("DataManager", "Cannot load resource script: %s" % script_path)
		return null

	return script.call("from_dict", data)


func get_data(data_type: String, id: String) -> Resource:
	if not _cache.has(data_type):
		AppLogger.warn("DataManager", "Data type not loaded: %s" % data_type)
		return null
	if not _cache[data_type].has(id):
		AppLogger.warn("DataManager", "ID '%s' not found in %s" % [id, data_type])
		return null
	return _cache[data_type][id]


func get_all(data_type: String) -> Dictionary:
	if not _cache.has(data_type):
		return {}
	return _cache[data_type]


func get_all_ids(data_type: String) -> Array:
	if not _cache.has(data_type):
		return []
	return _cache[data_type].keys()


func is_loaded() -> bool:
	return _loaded


func get_data_types() -> Array:
	return _DATA_REGISTRY.keys()

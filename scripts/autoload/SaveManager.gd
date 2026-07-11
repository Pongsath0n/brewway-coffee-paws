extends Node

## SaveManager: Versioned save/load with atomic write strategy.
##
## Atomic save strategy:
## 1. Serialize to temporary file (.tmp)
## 2. Validate serialized data
## 3. Replace primary save file
## 4. Preserve recent backup (.bak)
##
## Invalid save data does NOT overwrite a valid backup.
## Unknown fields are preserved, not silently discarded.
## A documented migration interface exists even though only version 1 exists.

const DIR: String = GameConstants.SAVE_DIR
const EXT: String = GameConstants.SAVE_EXTENSION
const TEMP_EXT: String = GameConstants.TEMP_SUFFIX
const BAK_EXT: String = GameConstants.BACKUP_SUFFIX

var _active_slot: String = "slot_1"


func _ready() -> void:
	AppLogger.info("SaveManager", "SaveManager initialized")


func save_game(slot_id: String = _active_slot) -> bool:
	var save := _build_save_data(slot_id)
	var errors := save.validate()
	if errors.size() > 0:
		AppLogger.error("SaveManager", "Save validation failed: %s" % str(errors))
		EventBus.save_failed.emit(slot_id, "Validation failed: %s" % str(errors))
		return false

	_ensure_save_dir()

	var primary_path := _slot_path(slot_id)
	var temp_path := primary_path + TEMP_EXT
	var bak_path := primary_path + BAK_EXT

	# Step 1: Serialize to temporary file
	var json_string := JSON.stringify(save.to_dict(), "  ")
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		AppLogger.error("SaveManager", "Cannot open temp file: %s" % temp_path)
		EventBus.save_failed.emit(slot_id, "Cannot write temp file")
		return false
	file.store_string(json_string)
	file.close()

	# Step 2: Validate by reading back
	var verify: Variant = _load_file(temp_path)
	if verify == null:
		AppLogger.error("SaveManager", "Temp file verification failed: %s" % temp_path)
		_delete_file(temp_path)
		EventBus.save_failed.emit(slot_id, "Temp file verification failed")
		return false

	# Step 3: Preserve backup of existing primary
	if FileAccess.file_exists(primary_path):
		_delete_file(bak_path)
		var dir := DirAccess.open(DIR)
		if dir:
			dir.copy(primary_path, bak_path)

	# Step 4: Replace primary with temp
	_delete_file(primary_path)
	var dir := DirAccess.open(DIR)
	if dir:
		dir.rename(temp_path, primary_path)

	AppLogger.info("SaveManager", "Save completed: %s" % slot_id)
	EventBus.save_completed.emit(slot_id)
	return true


func load_game(slot_id: String = _active_slot) -> SaveData:
	var primary_path := _slot_path(slot_id)

	if not FileAccess.file_exists(primary_path):
		AppLogger.warn("SaveManager", "No save file for slot: %s" % slot_id)
		EventBus.load_failed.emit(slot_id, "No save file found")
		return null

	var data: Variant = _load_file(primary_path)
	if data == null:
		AppLogger.error("SaveManager", "Primary save corrupted, attempting backup: %s" % slot_id)
		var bak_path := primary_path + BAK_EXT
		if FileAccess.file_exists(bak_path):
			data = _load_file(bak_path)
			if data != null:
				AppLogger.warn("SaveManager", "Backup loaded for slot: %s" % slot_id)
			else:
				AppLogger.error("SaveManager", "Backup also corrupted for slot: %s" % slot_id)
				EventBus.load_failed.emit(slot_id, "Both primary and backup corrupted")
				return null
		else:
			AppLogger.error("SaveManager", "No backup available for slot: %s" % slot_id)
			EventBus.load_failed.emit(slot_id, "Primary corrupted, no backup")
			return null

	var save := SaveData.from_dict(data)

	# Migration check
	if save.save_version < GameConstants.SAVE_VERSION:
		AppLogger.info("SaveManager", "Migrating save from v%d to v%d" % [save.save_version, GameConstants.SAVE_VERSION])
		save = _migrate(save)
	elif save.save_version > GameConstants.SAVE_VERSION:
		AppLogger.error("SaveManager", "Save version %d is newer than supported %d" % [save.save_version, GameConstants.SAVE_VERSION])
		EventBus.load_failed.emit(slot_id, "Save version %d not supported (max %d)" % [save.save_version, GameConstants.SAVE_VERSION])
		return null

	var errors := save.validate()
	if errors.size() > 0:
		AppLogger.error("SaveManager", "Loaded save validation failed: %s" % str(errors))
		EventBus.load_failed.emit(slot_id, "Validation failed: %s" % str(errors))
		return null

	_active_slot = slot_id
	AppLogger.info("SaveManager", "Load completed: %s" % slot_id)
	EventBus.load_completed.emit(slot_id)
	return save


func has_save(slot_id: String = _active_slot) -> bool:
	return FileAccess.file_exists(_slot_path(slot_id))


func delete_save(slot_id: String) -> bool:
	var primary_path := _slot_path(slot_id)
	var bak_path := primary_path + BAK_EXT
	var deleted: bool = false
	if FileAccess.file_exists(primary_path):
		_delete_file(primary_path)
		deleted = true
	if FileAccess.file_exists(bak_path):
		_delete_file(bak_path)
		deleted = true
	return deleted


func list_slots() -> Array:
	var slots: Array = []
	var dir := DirAccess.open(DIR)
	if dir == null:
		return slots
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(EXT):
			slots.append(file_name.get_basename())
		file_name = dir.get_next()
	dir.list_dir_end()
	return slots


func _build_save_data(slot_id: String) -> SaveData:
	var save := SaveData.new()
	save.slot_id = slot_id
	save.timestamp = Time.get_datetime_string_from_system(false, true)
	save.save_version = GameConstants.SAVE_VERSION
	save.game_version = GameConstants.GAME_VERSION

	# Pull runtime state from GameManager if available
	if GameManager.current_save != null:
		var current := GameManager.current_save
		save.current_scene = current.current_scene
		save.current_day = current.current_day
		save.current_time_phase = current.current_time_phase
		save.current_season = current.current_season
		save.current_weather = current.current_weather
		save.cafe_level = current.cafe_level
		save.cafe_reputation = current.cafe_reputation
		save.money = current.money
		save.cat_reputation = current.cat_reputation
		save.dog_reputation = current.dog_reputation
		save.animal_instances = current.animal_instances.duplicate(true)
		save.quest_status = current.quest_status.duplicate(true)
		save.story_flags = current.story_flags.duplicate(true)
		save.event_cooldowns = current.event_cooldowns.duplicate(true)
		save.event_history = current.event_history.duplicate(true)
		save.journal_discovered = current.journal_discovered.duplicate(true)
		save.journal_entries = current.journal_entries.duplicate(true)
		save.settings = current.settings.duplicate(true)

	return save


func _migrate(save: SaveData) -> SaveData:
	# Migration interface — only version 1 exists currently.
	# Future migrations will be handled by SaveMigration tool.
	match save.save_version:
		1:
			# No migration needed for v1
			pass
		_:
			AppLogger.warn("SaveManager", "Unknown save version %d, attempting load as-is" % save.save_version)
	save.save_version = GameConstants.SAVE_VERSION
	save.game_version = GameConstants.GAME_VERSION
	return save


func _load_file(path: String) -> Variant:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		AppLogger.error("SaveManager", "Cannot open file: %s" % path)
		return null
	var text := file.get_as_text()
	file.close()

	var json := JSON.new()
	var err := json.parse(text)
	if err != OK:
		AppLogger.error("SaveManager", "JSON parse error in %s: %s (line %d)" % [path, json.get_error_message(), json.get_error_line()])
		return null

	return json.data


func _slot_path(slot_id: String) -> String:
	return DIR + slot_id + EXT


func _ensure_save_dir() -> void:
	if not DirAccess.dir_exists_absolute(DIR):
		DirAccess.make_dir_recursive_absolute(DIR)


func _delete_file(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)

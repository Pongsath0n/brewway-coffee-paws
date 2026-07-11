extends TestBase

## Integration tests for save version rejection and migration path.
## Verifies that saves with unsupported versions are rejected
## and that the migration interface is documented and ready.

func test_save_version_is_set() -> void:
	var save := SaveData.new()
	assert_eq(save.save_version, GameConstants.SAVE_VERSION, "New save should have current version")
	assert_eq(save.game_version, GameConstants.GAME_VERSION, "New save should have current game version")


func test_newer_save_version_is_rejected() -> void:
	# Create a save with a version higher than supported
	var save := SaveData.new()
	save.slot_id = "test_version_reject"
	save.save_version = GameConstants.SAVE_VERSION + 100
	save.money = 500

	# Write it to disk
	var path: String = GameConstants.SAVE_DIR + "test_version_reject" + GameConstants.SAVE_EXTENSION
	DirAccess.make_dir_recursive_absolute(GameConstants.SAVE_DIR)
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(save.to_dict(), "  "))
	file.close()

	# Attempt to load — should fail due to version mismatch
	var loaded: SaveData = SaveManager.load_game("test_version_reject")
	assert_is_null(loaded, "Save with unsupported newer version should be rejected")

	# Cleanup
	SaveManager.delete_save("test_version_reject")


func test_migration_interface_exists() -> void:
	var migration := SaveMigration.new()
	assert_not_null(migration, "SaveMigration should be instantiable")

	# Current version save should pass through migration unchanged
	var save := SaveData.new()
	save.save_version = GameConstants.SAVE_VERSION
	var migrated: SaveData = migration.migrate(save)
	assert_not_null(migrated, "Migration of current version should succeed")
	assert_eq(migrated.save_version, GameConstants.SAVE_VERSION, "Version should remain current")


func test_migration_rejects_future_version() -> void:
	var migration := SaveMigration.new()
	var save := SaveData.new()
	save.save_version = GameConstants.SAVE_VERSION + 50
	var migrated: SaveData = migration.migrate(save)
	assert_is_null(migrated, "Migration should reject future versions")


func test_save_dict_contains_required_fields() -> void:
	var save := SaveData.new()
	var dict: Dictionary = save.to_dict()

	assert_dict_has_key(dict, "save_version", "Save dict should have save_version")
	assert_dict_has_key(dict, "game_version", "Save dict should have game_version")
	assert_dict_has_key(dict, "slot_id", "Save dict should have slot_id")
	assert_dict_has_key(dict, "timestamp", "Save dict should have timestamp")
	assert_dict_has_key(dict, "world_state", "Save dict should have world_state")
	assert_dict_has_key(dict, "cafe_state", "Save dict should have cafe_state")
	assert_dict_has_key(dict, "animal_instances", "Save dict should have animal_instances")
	assert_dict_has_key(dict, "quest_runtime", "Save dict should have quest_runtime")
	assert_dict_has_key(dict, "event_runtime", "Save dict should have event_runtime")
	assert_dict_has_key(dict, "journal", "Save dict should have journal")
	assert_dict_has_key(dict, "settings", "Save dict should have settings")

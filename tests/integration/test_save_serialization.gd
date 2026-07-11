extends TestBase

## Integration tests for save serialization and deserialization.
## Verifies that SaveData round-trips through to_dict/from_dict
## without data loss, and that the SaveManager can write and
## reload valid state atomically.

func test_save_data_round_trip() -> void:
	var save := SaveData.new()
	save.slot_id = "test_roundtrip"
	save.current_day = 5
	save.current_time_phase = GameEnums.TimePhase.EVENING
	save.current_season = GameEnums.Season.RAINY
	save.current_weather = GameEnums.WeatherType.LIGHT_RAIN
	save.cafe_level = GameEnums.CafeLevel.LEVEL_2
	save.cafe_reputation = 150
	save.money = 1200
	save.cat_reputation = 80
	save.dog_reputation = 60
	save.animal_instances = [{"id": "animal_001", "breed_id": "cat_orange_tabby", "tier": "common"}]
	save.quest_status = {"chapter1_the_light": GameEnums.QuestStatus.COMPLETED}
	save.story_flags = {"chapter1_complete": true, "cafe_opened": true}
	save.event_cooldowns = {"flood": 15}
	save.event_history = [{"event_id": "flood", "day": 3, "outcome": "repair_quickly"}]
	save.journal_discovered = ["cat_orange_tabby", "dog_thai_dog"]
	save.journal_entries = [{"id": "entry_001", "animal_id": "cat_orange_tabby"}]
	save.settings = {"music_volume": 0.8, "sfx_volume": 1.0}

	var dict := save.to_dict()
	var restored := SaveData.from_dict(dict)

	assert_eq(restored.slot_id, "test_roundtrip", "slot_id should round-trip")
	assert_eq(restored.current_day, 5, "current_day should round-trip")
	assert_eq(restored.current_time_phase, GameEnums.TimePhase.EVENING, "time_phase should round-trip")
	assert_eq(restored.current_season, GameEnums.Season.RAINY, "season should round-trip")
	assert_eq(restored.current_weather, GameEnums.WeatherType.LIGHT_RAIN, "weather should round-trip")
	assert_eq(restored.cafe_level, GameEnums.CafeLevel.LEVEL_2, "cafe_level should round-trip")
	assert_eq(restored.cafe_reputation, 150, "cafe_reputation should round-trip")
	assert_eq(restored.money, 1200, "money should round-trip")
	assert_eq(restored.cat_reputation, 80, "cat_reputation should round-trip")
	assert_eq(restored.dog_reputation, 60, "dog_reputation should round-trip")
	assert_eq(restored.animal_instances.size(), 1, "animal_instances should round-trip")
	assert_eq(restored.quest_status.size(), 1, "quest_status should round-trip")
	assert_eq(restored.story_flags.size(), 2, "story_flags should round-trip")
	assert_eq(restored.event_cooldowns.size(), 1, "event_cooldowns should round-trip")
	assert_eq(restored.event_history.size(), 1, "event_history should round-trip")
	assert_eq(restored.journal_discovered.size(), 2, "journal_discovered should round-trip")
	assert_eq(restored.journal_entries.size(), 1, "journal_entries should round-trip")
	assert_eq(restored.settings.size(), 2, "settings should round-trip")


func test_save_data_validation_catches_negative_money() -> void:
	var save := SaveData.new()
	save.money = -100
	var errors := save.validate()
	assert_gt(errors.size(), 0, "Negative money should produce validation errors")


func test_save_data_validation_catches_invalid_cafe_level() -> void:
	var save := SaveData.new()
	save.cafe_level = 99
	var errors := save.validate()
	assert_gt(errors.size(), 0, "Invalid cafe_level should produce validation errors")


func test_save_data_validation_passes_for_valid_data() -> void:
	var save := SaveData.new()
	save.money = 500
	save.cafe_reputation = 10
	save.current_day = 1
	var errors := save.validate()
	assert_eq(errors.size(), 0, "Valid save data should have no validation errors")


func test_save_manager_write_and_reload() -> void:
	# Set up game state
	GameManager.start_new_game("test_save_reload")
	GameManager.current_save.current_day = 7
	GameManager.current_save.money = 999
	GameManager.current_save.cafe_reputation = 42

	# Save
	var save_ok: bool = SaveManager.save_game("test_save_reload")
	assert_true(save_ok, "Save should succeed")

	# Load
	var loaded: SaveData = SaveManager.load_game("test_save_reload")
	assert_not_null(loaded, "Load should succeed")
	assert_eq(loaded.current_day, 7, "current_day should persist")
	assert_eq(loaded.money, 999, "money should persist")
	assert_eq(loaded.cafe_reputation, 42, "cafe_reputation should persist")

	# Cleanup
	SaveManager.delete_save("test_save_reload")


func test_save_manager_preserves_backup() -> void:
	# First save creates the primary
	GameManager.start_new_game("test_backup")
	GameManager.current_save.money = 100
	SaveManager.save_game("test_backup")

	# Second save creates a backup of the first primary
	SaveManager.save_game("test_backup")

	# Corrupt the save by writing invalid JSON directly
	var path: String = GameConstants.SAVE_DIR + "test_backup" + GameConstants.SAVE_EXTENSION
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{ invalid json }")
	file.close()

	# Attempt load — should fall back to backup
	var loaded: SaveData = SaveManager.load_game("test_backup")
	# The backup should have the valid data
	assert_not_null(loaded, "Should load from backup when primary is corrupted")
	if loaded != null:
		assert_eq(loaded.money, 100, "Backup should have original money value")

	# Cleanup
	SaveManager.delete_save("test_backup")

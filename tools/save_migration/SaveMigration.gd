class_name SaveMigration
extends RefCounted

## Save migration interface for Brewway: Coffee & Paws.
## Handles upgrading save data between versions.
##
## Only version 1 exists currently. The interface is documented
## and ready for future migrations. Unknown save data is preserved,
## not silently discarded.

const MIGRATIONS: Dictionary = {
	# version_from: callable
	# 1: _migrate_v1_to_v2  (when v2 is introduced)
}


func migrate(save: SaveData) -> SaveData:
	var current_version: int = save.save_version

	while current_version < GameConstants.SAVE_VERSION:
		if MIGRATIONS.has(current_version):
			save = MIGRATIONS[current_version].call(save)
			current_version = save.save_version
		else:
			AppLogger.warn("SaveMigration", "No migration path from version %d" % current_version)
			break

	if save.save_version > GameConstants.SAVE_VERSION:
		AppLogger.error("SaveMigration", "Save version %d exceeds supported %d" % [save.save_version, GameConstants.SAVE_VERSION])
		return null

	return save


## Example migration template for future use:
## static func _migrate_v1_to_v2(save: SaveData) -> SaveData:
##     # Apply v1 -> v2 changes here
##     save.save_version = 2
##     AppLogger.info("SaveMigration", "Migrated save from v1 to v2")
##     return save

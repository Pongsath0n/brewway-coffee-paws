class_name GameConstants

## Global tunable constants for Brewway: Coffee & Paws.
## Gameplay logic must not use magic numbers — all tunable values
## live here or in data definitions.

const SAVE_VERSION: int = 1
const GAME_VERSION: String = "0.1.0-phase0"

const TILE_SIZE: int = 32
const VIEWPORT_WIDTH: int = 1280
const VIEWPORT_HEIGHT: int = 720

const DEFAULT_SEED: int = 12345

const MAX_RESIDENT_CAPACITY: int = 6
const MAX_COMPANION_SLOTS: int = 3

const TIER_WEIGHTS: Dictionary = {
	GameEnums.TierId.COMMON: 55,
	GameEnums.TierId.UNCOMMON: 27,
	GameEnums.TierId.RARE: 12,
	GameEnums.TierId.EPIC: 5,
	GameEnums.TierId.LEGENDARY: 1,
}

const TIER_TRAIT_CAPACITY: Dictionary = {
	GameEnums.TierId.COMMON: 1,
	GameEnums.TierId.UNCOMMON: 2,
	GameEnums.TierId.RARE: 2,
	GameEnums.TierId.EPIC: 3,
	GameEnums.TierId.LEGENDARY: 4,
}

const TIER_ABILITY_CAPACITY: Dictionary = {
	GameEnums.TierId.COMMON: 0,
	GameEnums.TierId.UNCOMMON: 1,
	GameEnums.TierId.RARE: 1,
	GameEnums.TierId.EPIC: 2,
	GameEnums.TierId.LEGENDARY: 3,
}

const SAVE_DIR: String = "user://saves/"
const SAVE_EXTENSION: String = ".json"
const BACKUP_SUFFIX: String = ".bak"
const TEMP_SUFFIX: String = ".tmp"

const DATA_DIR: String = "res://data/"

const PLAYER_SPEED: float = 120.0
const INTERACT_RANGE: float = 40.0

const SCENE_BOOT: String = "res://scenes/boot/BootScene.tscn"
const SCENE_MAIN_MENU: String = "res://scenes/menus/MainMenu.tscn"
const SCENE_INTRO: String = "res://scenes/menus/IntroOverlay.tscn"
const SCENE_PROTOTYPE: String = "res://scenes/world/PrototypeScene.tscn"
const SCENE_PROTOTYPE_2: String = "res://scenes/world/PrototypeScene2.tscn"

const SCENE_ID_BOOT: String = "boot"
const SCENE_ID_MAIN_MENU: String = "main_menu"
const SCENE_ID_INTRO: String = "intro"
const SCENE_ID_CAFE_INTERIOR: String = "cafe_interior"
const SCENE_ID_CAFE_EXTERIOR: String = "cafe_exterior"

const DEFAULT_CAFE_INTERIOR_SPAWN: String = "default"
const DEFAULT_UNLOCKED_MENU: PackedStringArray = ["americano"]
const DEFAULT_QUEST_ID: String = "chapter1_the_light"

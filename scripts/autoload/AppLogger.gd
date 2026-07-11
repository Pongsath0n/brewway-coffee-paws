extends Node

## Structured logging utility for Brewway: Coffee & Paws.
## Provides leveled logging with debug build flag support.
## All systems should route log output through AppLogger to maintain
## consistent formatting and to allow log level control at runtime.

enum LogLevel {
	DEBUG,
	INFO,
	WARNING,
	ERROR,
}

var _min_level: LogLevel = LogLevel.INFO
var _is_debug_build: bool = false


func _ready() -> void:
	_is_debug_build = OS.is_debug_build()
	if _is_debug_build:
		_min_level = LogLevel.DEBUG
	info("AppLogger", "AppLogger initialized (debug=%s)" % str(_is_debug_build))


func set_min_level(level: LogLevel) -> void:
	_min_level = level


func is_debug() -> bool:
	return _is_debug_build


func debug(scope: String, message: String) -> void:
	if _min_level <= LogLevel.DEBUG:
		_print_log("DEBUG", scope, message)


func info(scope: String, message: String) -> void:
	if _min_level <= LogLevel.INFO:
		_print_log("INFO", scope, message)


func warn(scope: String, message: String) -> void:
	if _min_level <= LogLevel.WARNING:
		_print_log("WARN", scope, message)


func error(scope: String, message: String) -> void:
	if _min_level <= LogLevel.ERROR:
		_print_log("ERROR", scope, message)
		push_error("[%s] %s" % [scope, message])


func _print_log(level_str: String, scope: String, message: String) -> void:
	var timestamp: String = Time.get_datetime_string_from_system(false, true)
	print("[%s] [%s] [%s] %s" % [timestamp, level_str, scope, message])

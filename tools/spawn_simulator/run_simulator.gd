extends SceneTree

## Command-line runner for the Spawn Simulator.
## Usage:
##   godot --headless --script res://tools/spawn_simulator/run_simulator.gd
##         -- --location cafe_interior --seed 12345 --count 10000
##
## Arguments (all optional, defaults shown):
##   --location     cafe_interior
##   --time_phase   morning
##   --season       summer
##   --weather      clear
##   --reputation   0
##   --seed         12345
##   --count        1000

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var config := _parse_args(args)

	var simulator_script: GDScript = load("res://tools/spawn_simulator/SpawnSimulatorTool.gd")
	var simulator: Variant = simulator_script.new()
	simulator.run_and_print(config)

	quit(0)


func _parse_args(args: PackedStringArray) -> Dictionary:
	var config: Dictionary = {}
	var i: int = 0
	while i < args.size():
		var arg: String = args[i]
		if arg.begins_with("--"):
			var key: String = arg.substr(2)
			if i + 1 < args.size() and not args[i + 1].begins_with("--"):
				config[key] = args[i + 1]
				i += 1
			else:
				config[key] = true
		i += 1

	# Map argument names to config keys
	var result: Dictionary = {}
	var key_map: Dictionary = {
		"location": "location",
		"time_phase": "time_phase",
		"season": "season",
		"weather": "weather",
		"reputation": "reputation",
		"seed": "seed",
		"count": "num_simulations",
	}

	for arg_key in key_map.keys():
		if config.has(arg_key):
			result[key_map[arg_key]] = config[arg_key]

	return result

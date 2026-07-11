extends SceneTree

## Command-line runner for the Data Validator.
## Usage: godot --headless --script res://tools/data_validator/run_validator.gd
## Exit code 0 = validation passed, 1 = validation failed.

func _initialize() -> void:
	var validator_script: GDScript = load("res://tools/data_validator/DataValidator.gd")
	var validator: Variant = validator_script.new()
	var result: Variant = validator.validate_all()
	result.print_report()

	if result.is_valid:
		print("\nAll data validation checks passed.")
		quit(0)
	else:
		print("\nData validation FAILED with %d errors." % result.errors.size())
		quit(1)

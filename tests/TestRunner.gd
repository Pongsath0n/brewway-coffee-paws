extends SceneTree

## Test Runner for Brewway: Coffee & Paws.
## Discovers and runs all test scripts in tests/unit/ and tests/integration/.
##
## Usage: godot --headless --script res://tests/TestRunner.gd
## Exit code 0 = all tests passed, 1 = some tests failed.

const TEST_DIRS: Array[String] = [
	"res://tests/unit/",
	"res://tests/integration/",
]

var _total_tests: int = 0
var _total_assertions: int = 0
var _total_failures: int = 0
var _failed_tests: Array[String] = []


func _initialize() -> void:
	print("=== Brewway Test Runner ===")
	print("")

	# Load data for tests that need it
	root.get_node("DataManager").load_all()

	for dir_path in TEST_DIRS:
		_run_tests_in_dir(dir_path)

	print("")
	print("=== Test Summary ===")
	print("Tests run: %d" % _total_tests)
	print("Assertions: %d" % _total_assertions)
	print("Failures: %d" % _total_failures)

	if _failed_tests.size() > 0:
		print("")
		print("Failed tests:")
		for ft in _failed_tests:
			print("  - %s" % ft)

	print("")
	var exit_code := 0
	if _total_failures == 0:
		print("ALL TESTS PASSED")
	else:
		print("TESTS FAILED")
		exit_code = 1
	quit(exit_code)


func _run_tests_in_dir(dir_path: String) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		print("Warning: Test directory not found: %s" % dir_path)
		return

	var test_files: Array[String] = []
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".gd") and file_name.begins_with("test_"):
			test_files.append(file_name)
		file_name = dir.get_next()
	dir.list_dir_end()

	test_files.sort()

	for test_file in test_files:
		var script_path: String = dir_path + test_file
		_run_test_script(script_path)


func _run_test_script(script_path: String) -> void:
	var script := load(script_path)
	if script == null:
		print("ERROR: Cannot load test script: %s" % script_path)
		return

	var test_instance: TestBase = script.new()
	if test_instance == null:
		print("ERROR: Cannot instantiate test: %s" % script_path)
		return

	var class_name_str: String = script_path.get_file().get_basename()
	test_instance.set_test_name(class_name_str)

	print("--- %s ---" % class_name_str)

	# Find all test methods
	var methods := test_instance.get_method_list()
	var test_methods: Array = []
	for m in methods:
		var method_name: String = m["name"]
		if method_name.begins_with("test_"):
			test_methods.append(method_name)

	test_methods.sort()

	var test_failures: int = 0

	for method_name in test_methods:
		var start_assertions: int = test_instance.get_assertions()
		var start_failures: int = test_instance.get_failures()
		_reset_runtime_state()
		test_instance.before_each()
		test_instance.setup()
		test_instance.call(method_name)
		test_instance.teardown()
		test_instance.after_each()
		_reset_runtime_state()

		var method_assertions: int = test_instance.get_assertions() - start_assertions
		var method_failures: int = test_instance.get_failures() - start_failures

		_total_tests += 1
		_total_assertions += method_assertions
		_total_failures += method_failures

		if method_failures > 0:
			test_failures += method_failures
			print("  %s: FAIL (%d assertions, %d failures)" % [method_name, method_assertions, method_failures])
		else:
			print("  %s: PASS (%d assertions)" % [method_name, method_assertions])

	if test_failures > 0:
		_failed_tests.append(class_name_str)


func _reset_runtime_state() -> void:
	if Engine.has_singleton("GameManager"):
		var game_manager := Engine.get_singleton("GameManager")
		if game_manager != null and game_manager.has_method("reset_session_to_menu"):
			game_manager.reset_session_to_menu()
	if Engine.has_singleton("SceneManager"):
		var scene_manager := Engine.get_singleton("SceneManager")
		if scene_manager != null and scene_manager.has_method("reset_runtime_state"):
			scene_manager.reset_runtime_state()

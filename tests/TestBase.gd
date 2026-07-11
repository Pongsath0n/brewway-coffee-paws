class_name TestBase
extends RefCounted

## Base class for all Brewway tests.
## Provides assertion utilities and test result tracking.
## Test functions must be prefixed with "test_".

var _assertions: int = 0
var _failures: int = 0
var _test_name: String = ""
var _failure_messages: Array[String] = []


func get_test_name() -> String:
	return _test_name


func set_test_name(test_name_value: String) -> void:
	_test_name = test_name_value


func get_assertions() -> int:
	return _assertions


func get_failures() -> int:
	return _failures


func get_failure_messages() -> Array[String]:
	return _failure_messages


func assert_true(condition: bool, message: String = "") -> void:
	_assertions += 1
	if not condition:
		_failures += 1
		var msg: String = "Expected true, got false"
		if not message.is_empty():
			msg += " — %s" % message
		_failure_messages.append(msg)
		print("  FAIL: %s" % msg)


func assert_false(condition: bool, message: String = "") -> void:
	_assertions += 1
	if condition:
		_failures += 1
		var msg: String = "Expected false, got true"
		if not message.is_empty():
			msg += " — %s" % message
		_failure_messages.append(msg)
		print("  FAIL: %s" % msg)


func assert_eq(actual: Variant, expected: Variant, message: String = "") -> void:
	_assertions += 1
	if actual != expected:
		_failures += 1
		var msg: String = "Expected %s, got %s" % [str(expected), str(actual)]
		if not message.is_empty():
			msg += " — %s" % message
		_failure_messages.append(msg)
		print("  FAIL: %s" % msg)


func assert_ne(actual: Variant, expected: Variant, message: String = "") -> void:
	_assertions += 1
	if actual == expected:
		_failures += 1
		var msg: String = "Expected not equal, but both were %s" % str(actual)
		if not message.is_empty():
			msg += " — %s" % message
		_failure_messages.append(msg)
		print("  FAIL: %s" % msg)


func assert_gt(actual: Variant, expected: Variant, message: String = "") -> void:
	_assertions += 1
	if not (actual > expected):
		_failures += 1
		var msg: String = "Expected %s > %s" % [str(actual), str(expected)]
		if not message.is_empty():
			msg += " — %s" % message
		_failure_messages.append(msg)
		print("  FAIL: %s" % msg)


func assert_gte(actual: Variant, expected: Variant, message: String = "") -> void:
	_assertions += 1
	if not (actual >= expected):
		_failures += 1
		var msg: String = "Expected %s >= %s" % [str(actual), str(expected)]
		if not message.is_empty():
			msg += " — %s" % message
		_failure_messages.append(msg)
		print("  FAIL: %s" % msg)


func assert_lt(actual: Variant, expected: Variant, message: String = "") -> void:
	_assertions += 1
	if not (actual < expected):
		_failures += 1
		var msg: String = "Expected %s < %s" % [str(actual), str(expected)]
		if not message.is_empty():
			msg += " — %s" % message
		_failure_messages.append(msg)
		print("  FAIL: %s" % msg)


func assert_not_null(value: Variant, message: String = "") -> void:
	_assertions += 1
	if value == null:
		_failures += 1
		var msg: String = "Expected non-null value"
		if not message.is_empty():
			msg += " — %s" % message
		_failure_messages.append(msg)
		print("  FAIL: %s" % msg)


func assert_is_null(value: Variant, message: String = "") -> void:
	_assertions += 1
	if value != null:
		_failures += 1
		var msg: String = "Expected null, got %s" % str(value)
		if not message.is_empty():
			msg += " — %s" % message
		_failure_messages.append(msg)
		print("  FAIL: %s" % msg)


func assert_approx(actual: float, expected: float, tolerance: float = 0.01, message: String = "") -> void:
	_assertions += 1
	if absf(actual - expected) > tolerance:
		_failures += 1
		var msg: String = "Expected ~%s (±%s), got %s" % [str(expected), str(tolerance), str(actual)]
		if not message.is_empty():
			msg += " — %s" % message
		_failure_messages.append(msg)
		print("  FAIL: %s" % msg)


func assert_contains(array: Array, value: Variant, message: String = "") -> void:
	_assertions += 1
	if not array.has(value):
		_failures += 1
		var msg: String = "Expected array to contain %s" % str(value)
		if not message.is_empty():
			msg += " — %s" % message
		_failure_messages.append(msg)
		print("  FAIL: %s" % msg)


func assert_dict_has_key(dict: Dictionary, key: Variant, message: String = "") -> void:
	_assertions += 1
	if not dict.has(key):
		_failures += 1
		var msg: String = "Expected dict to have key '%s'" % str(key)
		if not message.is_empty():
			msg += " — %s" % message
		_failure_messages.append(msg)
		print("  FAIL: %s" % msg)


func before_each() -> void:
	# Override for per-test setup prior to calling the test method.
	pass


func after_each() -> void:
	# Override for per-test cleanup after the test method completes.
	pass


func setup() -> void:
	# Override in subclasses for test setup
	pass


func teardown() -> void:
	# Override in subclasses for test teardown
	pass

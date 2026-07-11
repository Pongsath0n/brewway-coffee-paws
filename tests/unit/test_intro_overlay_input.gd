extends TestBase

const INTRO_SCENE := preload("res://scenes/menus/IntroOverlay.tscn")
const EXTERIOR_SCENE := preload("res://scenes/world/PrototypeScene2.tscn")

var _last_completion_count: int = 0
var _last_completion_skipped: bool = false


func before_each() -> void:
	_last_completion_count = 0
	_last_completion_skipped = false
	GameManager.reset_session_to_menu()
	if SceneManager.has_method("reset_runtime_state"):
		SceneManager.reset_runtime_state()


func after_each() -> void:
	GameManager.reset_session_to_menu()
	if SceneManager.has_method("reset_runtime_state"):
		SceneManager.reset_runtime_state()


func test_continue_button_advances_one_page() -> void:
	var intro := _spawn_intro()
	intro._on_continue_pressed()
	var page_index := intro.call("_get_page_index_for_tests")
	assert_eq(page_index, 1, "Continue button should advance exactly one page")
	_free_intro(intro)


func test_enter_advances_one_page() -> void:
	var intro := _spawn_intro()
	_send_key(intro, Key.ENTER)
	var page_index := intro.call("_get_page_index_for_tests")
	assert_eq(page_index, 1, "Enter key should advance one page")
	_free_intro(intro)


func test_space_advances_one_page() -> void:
	var intro := _spawn_intro()
	_send_key(intro, Key.SPACE)
	var page_index := intro.call("_get_page_index_for_tests")
	assert_eq(page_index, 1, "Space key should advance one page")
	_free_intro(intro)


func test_space_does_not_skip_directly_to_cafe() -> void:
	var intro := _spawn_intro()
	_send_key(intro, Key.SPACE)
	var page_index := intro.call("_get_page_index_for_tests")
	assert_eq(page_index, 1, "Space should remain on the next intro page")
	assert_eq(_last_completion_count, 0, "Space should not immediately complete the intro")
	_free_intro(intro)


func test_explicit_skip_completes_intro_once() -> void:
	var intro := _spawn_intro()
	intro._on_skip_pressed()
	assert_eq(_last_completion_count, 1, "Skip should complete intro once")
	assert_true(_last_completion_skipped, "Skip completion should set skipped flag")
	_free_intro(intro)


func test_final_continue_completes_intro_once() -> void:
	var intro := _spawn_intro()
	for i in range(3):
		intro._on_continue_pressed()
		intro.call("_unlock_input")
	assert_eq(_last_completion_count, 1, "Final continue should complete intro once")
	assert_false(_last_completion_skipped, "Continue completion should be non-skipped")
	_free_intro(intro)


func test_skip_then_continue_does_not_double_complete() -> void:
	var intro := _spawn_intro()
	intro._on_skip_pressed()
	intro.call("_unlock_input")
	intro._on_continue_pressed()
	assert_eq(_last_completion_count, 1, "Skip followed by continue should not double-complete")
	_free_intro(intro)


func test_repeated_space_same_frame_advances_once() -> void:
	var intro := _spawn_intro()
	_send_key(intro, Key.SPACE)
	_send_key(intro, Key.SPACE)
	var page_index := intro.call("_get_page_index_for_tests")
	assert_eq(page_index, 1, "Repeated Space presses in one frame should advance once")
	assert_true(intro.call("_is_input_locked_for_tests"), "Input lock should engage after first Space")
	intro.call("_unlock_input")
	_free_intro(intro)


func test_page_index_clamped_with_multiple_inputs() -> void:
	var intro := _spawn_intro()
	var total_pages: int = intro.call("_get_intro_page_count_for_tests")
	for i in range(total_pages + 3):
		intro._on_continue_pressed()
		intro.call("_unlock_input")
	var page_index := intro.call("_get_page_index_for_tests")
	assert_eq(page_index, total_pages - 1, "Page index should clamp to last page")
	assert_eq(_last_completion_count, 1, "Completion should only fire once after overflow inputs")
	_free_intro(intro)


func test_cafe_exterior_scene_reports_correct_title() -> void:
	var exterior_scene := EXTERIOR_SCENE.instantiate()
	assert_eq(exterior_scene.scene_display_name, "Cafe Exterior", "Exterior scene should report correct title")
	if exterior_scene.get_parent():
		exterior_scene.get_parent().remove_child(exterior_scene)
	exterior_scene.free()


func _spawn_intro() -> Node:
	var intro: Control = INTRO_SCENE.instantiate()
	intro.call("_set_complete_intro_callable", Callable(self, "_track_intro_completion"))
	var tree: SceneTree = Engine.get_main_loop()
	if tree == null:
		return intro
	tree.root.add_child(intro)
	intro.call("_initialize_for_tests")
	return intro


func _free_intro(intro: Node) -> void:
	if not is_instance_valid(intro):
		return
	var parent := intro.get_parent()
	if parent:
		parent.remove_child(intro)
	intro.free()


func _send_key(intro: Node, keycode: int) -> void:
	var event := InputEventKey.new()
	event.pressed = true
	event.echo = false
	event.keycode = keycode
	intro._unhandled_input(event)


func _track_intro_completion(skipped: bool) -> bool:
	_last_completion_count += 1
	_last_completion_skipped = skipped
	return true

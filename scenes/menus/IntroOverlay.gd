extends Control

signal intro_finished(skipped: bool)

const INTRO_PAGES: Array[String] = [
	"You have inherited a small, quiet space at the edge of town.",
	"It is not much yet, but it may become a place where people and stray animals feel welcome.",
	"Today is the first step toward building Brewway: Coffee & Paws."
]

var _text_label: RichTextLabel = null
var _page_indicator: Label = null
var _continue_button: Button = null
var _skip_button: Button = null

var _page_index: int = 0
var _completed: bool = false
var _input_locked: bool = false
var _complete_intro_callable: Callable = Callable(GameManager, "complete_intro")


func _ready() -> void:
	_cache_ui_refs()
	SceneManager.set_current_scene(scene_file_path)
	_update_page_content()
	_continue_button.pressed.connect(_on_continue_pressed)
	_skip_button.pressed.connect(_on_skip_pressed)


func _unhandled_input(event: InputEvent) -> void:
	if _completed:
		return
	if event.is_echo():
		return
	var handled := false
	if event.is_action_pressed("intro_continue"):
		handled = _advance_intro("input")
	elif event.is_action_pressed("intro_skip") or event.is_action_pressed("ui_cancel"):
		handled = _skip_intro("input")
	if handled:
		_mark_input_handled()


func _on_continue_pressed() -> void:
	_advance_intro("button")


func _on_skip_pressed() -> void:
	_skip_intro("button")


func _advance_intro(_source: String = "") -> bool:
	if _should_block_input():
		return false
	_lock_input()
	if _page_index < INTRO_PAGES.size() - 1:
		_page_index += 1
		_update_page_content()
		return true
	_complete_intro(false)
	return true


func _skip_intro(_source: String = "") -> bool:
	if _should_block_input():
		return false
	_lock_input()
	_complete_intro(true)
	return true


func _should_block_input() -> bool:
	return _completed or _input_locked


func _lock_input() -> void:
	_input_locked = true
	call_deferred("_unlock_input")


func _unlock_input() -> void:
	if _completed:
		return
	_input_locked = false


func _update_page_content() -> void:
	_cache_ui_refs()
	if _text_label:
		_text_label.text = INTRO_PAGES[_page_index]
		_text_label.scroll_to_line(0)
	if _page_indicator:
		_page_indicator.text = "%d / %d" % [_page_index + 1, INTRO_PAGES.size()]


func _mark_input_handled() -> void:
	var viewport := get_viewport()
	if viewport:
		viewport.set_input_as_handled()


func _complete_intro(skipped: bool) -> void:
	if _completed:
		return
	_completed = true
	_cache_ui_refs()
	if _continue_button:
		_continue_button.disabled = true
	if _skip_button:
		_skip_button.disabled = true
	AppLogger.info(
		"IntroOverlay",
		"INTRO_COMPLETE_REQUEST skipped=%s page_index=%s already_completed=%s inside_tree=%s" % [
			str(skipped),
			str(_page_index),
			str(_completed),
			str(is_inside_tree())
		]
	)
	intro_finished.emit(skipped)
	AppLogger.info("IntroOverlay", "Submitting intro completion (skipped=%s)" % str(skipped))
	var success := false
	if _complete_intro_callable.is_null():
		AppLogger.warn("IntroOverlay", "Complete intro callable missing; falling back to manager")
		success = GameManager.complete_intro(skipped)
	else:
		success = _complete_intro_callable.call(skipped)
	if not success:
		AppLogger.warn("IntroOverlay", "Intro completion rejected; returning to menu state")
		_gameplay_fallback()
	else:
		queue_free()


func _exit_tree() -> void:
	AppLogger.info("IntroOverlay", "INTRO_EXIT_TREE completed=%s" % str(_completed))


func _gameplay_fallback() -> void:
	GameManager.reset_session_to_menu()
	var changed := SceneManager.change_scene_by_id(GameConstants.SCENE_ID_MAIN_MENU)
	if not changed:
		AppLogger.error("IntroOverlay", "Fallback to Main Menu failed")


func _cache_ui_refs() -> void:
	if _text_label == null:
		_text_label = get_node_or_null("%IntroText")
	if _page_indicator == null:
		_page_indicator = get_node_or_null("%PageIndicator")
	if _continue_button == null:
		_continue_button = get_node_or_null("%ContinueButton")
	if _skip_button == null:
		_skip_button = get_node_or_null("%SkipButton")


func _set_complete_intro_callable(callable: Callable) -> void:
	_complete_intro_callable = callable


func _initialize_for_tests() -> void:
	_page_index = 0
	_completed = false
	_input_locked = false
	_cache_ui_refs()
	_update_page_content()


func _get_page_index_for_tests() -> int:
	return _page_index


func _is_input_locked_for_tests() -> bool:
	return _input_locked


func _get_intro_page_count_for_tests() -> int:
	return INTRO_PAGES.size()

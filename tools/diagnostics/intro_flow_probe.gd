extends SceneTree

const WAIT_FRAMES: int = 180

func _initialize() -> void:
	_log_info("Starting automated intro flow diagnostics")
	var flows := [
		{"label": "continue_mouse", "mode": "button", "skip": false, "repeat": false},
		{"label": "continue_enter", "mode": "enter", "skip": false, "repeat": false},
		{"label": "continue_space", "mode": "space", "skip": false, "repeat": false},
		{"label": "explicit_skip", "mode": "button", "skip": true, "repeat": false},
		{"label": "repeated_input", "mode": "space", "skip": false, "repeat": true},
		{"label": "second_new_game", "mode": "button", "skip": false, "repeat": false, "second_run": true},
	]
	for flow in flows:
		var ok := await _run_flow(flow)
		if not ok:
			quit(2)
		await _return_to_menu(flow.get("label", "unknown"))
	_log_info("All diagnostic flows completed successfully")
	quit(0)


func _run_flow(flow: Dictionary) -> bool:
	var label: String = str(flow.get("label", "unknown"))
	var skipped: bool = bool(flow.get("skip", false))
	var repeat: bool = bool(flow.get("repeat", false))
	var mode: String = str(flow.get("mode", "button"))
	var second_run: bool = bool(flow.get("second_run", false))
	_log_info("Running flow: %s (mode=%s skipped=%s repeat=%s second=%s)" % [
		label,
		mode,
		str(skipped),
		str(repeat),
		str(second_run),
	])
	var err := change_scene_to_file(GameConstants.SCENE_BOOT)
	if err != OK:
		_log_error("Unable to load Boot Scene: %s" % err)
		return false
	await _wait_frames(5)
	var menu_ok := await _wait_for_scene(GameConstants.SCENE_MAIN_MENU)
	if not menu_ok:
		_log_error("Main Menu never loaded from boot (%s)" % label)
		return false
	await _wait_frames(2)
	var menu := current_scene
	if menu == null or not menu.has_method("_on_new_game"):
		_log_error("Main Menu scene missing or unsupported (%s)" % label)
		return false
	menu._on_new_game()
	_log_info("New Game requested (%s)" % label)
	var intro_ok := await _wait_for_scene(GameConstants.SCENE_INTRO)
	if not intro_ok:
		_log_error("Intro scene never loaded (%s)" % label)
		return false
	var intro_scene := current_scene
	if intro_scene == null:
		_log_error("Intro scene missing at runtime (%s)" % label)
		return false
	if skipped:
		var skip_ok := await _trigger_skip(intro_scene, mode)
		if not skip_ok:
			return false
	else:
		var ok := await _advance_intro_pages(intro_scene, mode, repeat)
		if not ok:
			return false
	var cafe_ok := await _wait_for_scene(GameConstants.SCENE_PROTOTYPE)
	if not cafe_ok:
		_log_error("Cafe interior never loaded after intro (%s)" % label)
		return false
	_log_info("Cafe interior detected after intro (%s)" % label)
	if second_run:
		await _wait_frames(2)
		var gm: Object = null
		if Engine.has_singleton("GameManager"):
			gm = Engine.get_singleton("GameManager")
		if gm != null and gm.has_method("start_new_game"):
			gm.reset_session_to_menu()
			var ok_second: bool = gm.start_new_game("probe_second")
			if not ok_second:
				_log_error("Second new game session failed in flow %s" % label)
				return false
	return true


func _advance_intro_pages(intro_scene: Node, mode: String, repeat: bool) -> bool:
	var presses := 3
	var i := 0
	while i < presses:
		if not is_instance_valid(intro_scene):
			_log_info("Intro scene freed after %s presses" % i)
			return true
		if repeat and i == 0:
			var first := _dispatch_intro_input(intro_scene, mode)
			var second := _dispatch_intro_input(intro_scene, mode)
			if not first or not second:
				_log_error("Unable to dispatch repeated intro input (mode=%s)" % mode)
				return false
		else:
			var dispatched := _dispatch_intro_input(intro_scene, mode)
			if not dispatched:
				_log_error("Unable to dispatch intro continue input (mode=%s)" % mode)
				return false
		await _wait_frames(1)
		i += 1
	return true


func _trigger_skip(intro_scene: Node, mode: String) -> bool:
	if mode == "button":
		if intro_scene.has_method("_on_skip_pressed"):
			intro_scene._on_skip_pressed()
			return true
		_log_error("Intro scene missing skip handler for button mode")
		return false
	return _dispatch_intro_input(intro_scene, "skip")


func _dispatch_intro_input(intro_scene: Node, mode: String) -> bool:
	match mode:
		"button":
			if intro_scene.has_method("_on_continue_pressed"):
				intro_scene._on_continue_pressed()
				return true
			return false
		"enter":
			return _send_key_event(intro_scene, KEY_ENTER)
		"space":
			return _send_key_event(intro_scene, KEY_SPACE)
		"skip":
			return _send_key_event(intro_scene, KEY_ESCAPE)
		_:
			return false


func _send_key_event(intro_scene: Node, keycode: int) -> bool:
	if not intro_scene.has_method("_unhandled_input"):
		return false
	var event := InputEventKey.new()
	event.pressed = true
	event.echo = false
	event.keycode = keycode
	intro_scene._unhandled_input(event)
	return true


func _log_info(message: String) -> void:
	var logger := _get_logger()
	if logger:
		logger.info("IntroFlowProbe", message)
	else:
		print("[IntroFlowProbe][INFO] %s" % message)


func _log_error(message: String) -> void:
	var logger := _get_logger()
	if logger:
		logger.error("IntroFlowProbe", message)
	else:
		push_error("[IntroFlowProbe] %s" % message)


func _get_logger() -> Object:
	if Engine.has_singleton("AppLogger"):
		return Engine.get_singleton("AppLogger")
	return null


func _get_scene_manager() -> Object:
	if root == null:
		return null
	return root.get_node_or_null("SceneManager")


func _return_to_menu(reason: String) -> bool:
	var scene_manager := _get_scene_manager()
	if scene_manager == null:
		_log_error("SceneManager unavailable while returning to menu (%s)" % reason)
		return false
	if Engine.has_singleton("GameManager"):
		var gm := Engine.get_singleton("GameManager")
		if gm != null and gm.has_method("reset_session_to_menu"):
			gm.reset_session_to_menu()
	var changed: bool = scene_manager.change_scene(GameConstants.SCENE_MAIN_MENU)
	if not changed:
		_log_error("SceneManager rejected return-to-menu transition (%s)" % reason)
		return false
	var ok := await _wait_for_scene(GameConstants.SCENE_MAIN_MENU)
	if ok:
		_log_info("Returned to Main Menu (%s)" % reason)
	return ok


func _wait_for_scene(target_path: String) -> bool:
	for i in range(WAIT_FRAMES):
		await _wait_frames(1)
		var scene_manager := _get_scene_manager()
		if scene_manager and scene_manager.get_current_scene() == target_path:
			return true
	return false


func _wait_frames(count: int) -> void:
	for i in range(count):
		await process_frame

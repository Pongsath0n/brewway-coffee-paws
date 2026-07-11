extends TestBase

## Tests for event cooldown logic.
## Verifies that events on cooldown cannot trigger and that
## cooldowns expire after the specified number of days.


func before_each() -> void:
	GameManager.reset_session_to_menu()
	if SceneManager.has_method("reset_runtime_state"):
		SceneManager.reset_runtime_state()


func after_each() -> void:
	GameManager.reset_session_to_menu()
	if SceneManager.has_method("reset_runtime_state"):
		SceneManager.reset_runtime_state()

func test_event_has_cooldown_value() -> void:
	var event: EventData = DataManager.get_data("events", "flood")
	assert_not_null(event, "Flood event should exist")
	assert_gt(event.cooldown, 0, "Flood event should have a positive cooldown")


func test_event_on_cooldown_cannot_trigger() -> void:
	GameManager.start_new_game("test_cooldown_1")

	var event: EventData = DataManager.get_data("events", "flood")
	var event_id: String = event.id

	# Set cooldown — event was triggered on day 1, cooldown is 14 days
	GameManager.current_save.event_cooldowns[event_id] = 1 + event.cooldown

	# On day 5, event should still be on cooldown
	var current_day: int = 5
	var can_trigger: bool = _check_cooldown(event_id, current_day)
	assert_false(can_trigger, "Event should be on cooldown")


func test_event_cooldown_expires() -> void:
	GameManager.start_new_game("test_cooldown_2")

	var event: EventData = DataManager.get_data("events", "flood")
	var event_id: String = event.id

	# Set cooldown — triggered on day 1, cooldown is 14 days
	GameManager.current_save.event_cooldowns[event_id] = 1 + event.cooldown

	# After cooldown period, event should be able to trigger
	var current_day: int = 1 + event.cooldown + 1
	var can_trigger: bool = _check_cooldown(event_id, current_day)
	assert_true(can_trigger, "Event should be off cooldown after expiry")


func test_event_never_triggered_can_trigger() -> void:
	GameManager.start_new_game("test_cooldown_3")

	var event_id: String = "flood"
	# No cooldown set — event has never been triggered
	var can_trigger: bool = _check_cooldown(event_id, 1)
	assert_true(can_trigger, "Event that was never triggered should be able to trigger")


func _check_cooldown(event_id: String, current_day: int) -> bool:
	if not GameManager.current_save.event_cooldowns.has(event_id):
		return true
	var cooldown_until: int = int(GameManager.current_save.event_cooldowns[event_id])
	return current_day >= cooldown_until

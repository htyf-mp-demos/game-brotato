@tool
extends McpTestSuite


func suite_name() -> String:
	return "host_background_pause"


func _rules():
	var script := load("res://autoloads/pause_rules.gd")
	assert_true(script != null, "PauseRules script should exist")
	if script == null:
		return null
	return script


func test_host_background_is_paused_or_focus_out() -> void:
	var rules = _rules()
	if rules == null:
		return
	assert_true(rules.is_host_background_event(MainLoop.NOTIFICATION_APPLICATION_PAUSED))
	assert_true(rules.is_host_background_event(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT))
	assert_false(rules.is_host_background_event(MainLoop.NOTIFICATION_APPLICATION_RESUMED))
	assert_false(rules.is_host_background_event(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN))
	assert_true(rules.is_host_background_event(2017))


func test_arena_uses_htyf_sdk_autoload() -> void:
	var packed: PackedScene = load("res://scenes/arena/arena.tscn")
	assert_true(packed != null, "arena scene should load")
	if packed == null:
		return
	var arena: Node = packed.instantiate()
	assert_true(arena.get_node_or_null("HTYF-SDK") == null, "arena should not instance a second SDK; HtyfSdk is the autoload")
	assert_true(HtyfSdk != null, "HtyfSdk autoload should exist")
	assert_true(HtyfSdk.has_method("get_menu_button_bounding_client_rect_sync"), "HtyfSdk should expose sync menu rect")
	arena.free()

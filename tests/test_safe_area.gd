@tool
extends McpTestSuite


func suite_name() -> String:
	return "safe_area"


func _area():
	var script := load("res://autoloads/safe_area.gd")
	assert_true(script != null, "SafeArea script should exist")
	if script == null:
		return null
	return script.new()


func test_zero_capsule_does_not_move_slot() -> void:
	var area = _area()
	if area == null:
		return
	area.inject_viewport_rect(Rect2())
	assert_eq(area.slot_offset(Rect2(1800, 24, 96, 96)), Vector2.ZERO)
	area.free()


func test_overlapping_capsule_shifts_slot_left_and_down() -> void:
	var area = _area()
	if area == null:
		return
	area.inject_viewport_rect(Rect2(1760, 10, 150, 50))
	var offset: Vector2 = area.slot_offset(Rect2(1800, 24, 96, 96))
	assert_eq(offset, Vector2(-146, 46))
	area.free()


func test_far_from_capsule_does_not_move_slot() -> void:
	var area = _area()
	if area == null:
		return
	area.inject_viewport_rect(Rect2(1760, 10, 150, 50))
	assert_eq(area.slot_offset(Rect2(20, 20, 96, 96)), Vector2.ZERO)
	area.free()


func test_sdk_viewport_coordinates_are_not_scaled_twice() -> void:
	var area = _area()
	for ratio in [1.0, 3.0]:
		area.apply_viewport_result({"ready": true, "rect": {"left": 850, "top": 24, "width": 100, "height": 32}, "source": {"pixelRatio": ratio}})
		assert_eq(area.capsule_viewport, Rect2(850, 24, 100, 32))
	area.free()


func test_pending_result_clears_previous_valid_capsule() -> void:
	var area = _area()
	area.inject_viewport_rect(Rect2(1700, 24, 100, 32))
	area.apply_viewport_result({"ready": false, "rect": {"left": 1700, "top": 24, "width": 100, "height": 32}})
	assert_eq(area.capsule_viewport, Rect2())
	assert_false(area.last_ready)
	area.free()


func test_invalid_geometry_clears_exclusion() -> void:
	var area = _area()
	for rect in [Rect2(NAN, 0, 100, 32), Rect2(0, INF, 100, 32), Rect2(0, 0, -100, 32), Rect2(0, 0, 100, 0)]:
		area.inject_viewport_rect(rect)
		assert_eq(area.capsule_viewport, Rect2())
	area.apply_viewport_result({"ready": true, "rect": {"left": INF, "top": 24, "width": 100, "height": 32}})
	assert_false(area.last_ready)
	area.free()


func test_layout_update_releases_previously_overlapping_control() -> void:
	var area = _area()
	area.apply_viewport_result({"ready": true, "rect": {"left": 1760, "top": 10, "width": 150, "height": 50}})
	assert_true(area.slot_offset(Rect2(1800, 24, 96, 96)) != Vector2.ZERO)
	area.apply_viewport_result({"ready": true, "rect": {"left": 800, "top": 10, "width": 100, "height": 50}})
	assert_eq(area.slot_offset(Rect2(1800, 24, 96, 96)), Vector2.ZERO)
	assert_eq(area.slot_offset(Rect2(800, 100, 96, 96)), Vector2.ZERO)
	assert_true(area.debug_text().contains("fetch=2"))
	area.free()


func test_pause_lives_in_top_right_slot_and_keeps_size() -> void:
	var packed: PackedScene = load("res://scenes/arena/arena.tscn")
	assert_true(packed != null, "arena scene should load")
	if packed == null:
		return
	var arena: Node = packed.instantiate()
	var slot: Control = arena.get_node_or_null("%TopRightSlot")
	var button: Button = arena.get_node_or_null("%PauseButton")
	assert_true(slot != null, "GameUI should have %TopRightSlot")
	assert_true(button != null, "pause button should exist")
	if slot != null and button != null:
		assert_true(button.get_parent() == slot, "pause should live in the top-right slot")
		assert_eq(button.custom_minimum_size.x, 96.0)
		assert_eq(button.custom_minimum_size.y, 96.0)
		assert_eq(button.modulate.a, 1.0)
	arena.free()


func test_selection_continue_and_hint_live_in_the_same_slot() -> void:
	var packed: PackedScene = load("res://scenes/arena/arena.tscn")
	assert_true(packed != null, "arena scene should load")
	if packed == null:
		return
	var arena: Node = packed.instantiate()
	var slot: Control = arena.get_node_or_null("%TopRightSlot")
	var cont: Button = arena.get_node_or_null("%ContinueButtom")
	var hint: Label = arena.get_node_or_null("%SelectionHint")
	assert_true(slot != null, "GameUI should have %TopRightSlot")
	assert_true(cont != null, "continue should exist")
	assert_true(hint != null, "selection hint should exist")
	if slot != null and cont != null and hint != null:
		assert_true(cont.get_parent() == slot, "continue should live in the top-right slot")
		assert_true(hint.get_parent() == slot, "hint should live in the top-right slot")
		assert_eq(cont.text, "继续")
		assert_eq(hint.text, "请选择角色和武器")
		assert_eq(cont.offset_top, 32.0)
		assert_eq(cont.offset_right, -32.0)
		assert_eq(hint.offset_top, 45.0)
	arena.free()


func test_continue_slot_sits_above_selection_panel_for_clicks() -> void:
	var packed: PackedScene = load("res://scenes/arena/arena.tscn")
	assert_true(packed != null, "arena scene should load")
	if packed == null:
		return
	var arena: Node = packed.instantiate()
	var slot: Control = arena.get_node_or_null("%TopRightSlot")
	var selection: Control = arena.get_node_or_null("%SelectionPanel")
	assert_true(slot != null and selection != null, "slot and selection panel should exist")
	if slot != null and selection != null:
		assert_true(slot.get_parent() == selection.get_parent(), "slot and selection should share GameUI")
		assert_true(slot.get_index() > selection.get_index(), "continue slot must be after selection panel or clicks never reach 继续")
	arena.free()


func test_capsule_debug_overlay_lives_on_game_ui() -> void:
	var packed: PackedScene = load("res://scenes/arena/arena.tscn")
	assert_true(packed != null, "arena scene should load")
	if packed == null:
		return
	var arena: Node = packed.instantiate()
	var debug: Control = arena.get_node_or_null("%CapsuleDebug")
	var slot: Control = arena.get_node_or_null("%TopRightSlot")
	assert_true(debug != null, "GameUI should have %CapsuleDebug overlay")
	if debug != null:
		assert_eq(debug.get_parent().name, "GameUI")
		assert_eq(debug.mouse_filter, Control.MOUSE_FILTER_IGNORE)
		assert_true(slot == null or debug.get_parent() != slot, "debug overlay must not move with the slot")
	arena.free()


func test_fetch_capsule_button_calls_from_game_ui() -> void:
	var packed: PackedScene = load("res://scenes/arena/arena.tscn")
	assert_true(packed != null, "arena scene should load")
	if packed == null:
		return
	var arena: Node = packed.instantiate()
	var button: Button = arena.get_node_or_null("%FetchCapsuleButton")
	assert_true(button != null, "GameUI should have %FetchCapsuleButton")
	if button != null:
		assert_eq(button.get_parent().name, "GameUI")
		assert_eq(button.text, "获取胶囊")
		assert_eq(button.mouse_filter, Control.MOUSE_FILTER_STOP)
	arena.free()


func test_arena_uses_sdk_subscription_without_polling_timer() -> void:
	var packed: PackedScene = load("res://scenes/arena/arena.tscn")
	var arena: Node = packed.instantiate()
	assert_true(arena.get_node_or_null("CapsuleRectTimer") == null, "SDK owns layout updates; the game does not need a polling timer")
	arena.free()

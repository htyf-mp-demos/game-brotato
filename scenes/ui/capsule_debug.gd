extends Control
class_name CapsuleDebug

var _box: ColorRect
var _label: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ensure_children()
	SafeArea.changed.connect(_refresh)
	_refresh()


func _ensure_children() -> void:
	_box = ColorRect.new()
	_box.name = "CapsuleBox"
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.color = Color(1.0, 0.15, 0.45, 0.45)
	add_child(_box)

	_label = Label.new()
	_label.name = "CapsuleDebugLabel"
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_label.offset_left = 16.0
	_label.offset_top = -320.0
	_label.offset_right = 920.0
	_label.offset_bottom = -16.0
	_label.add_theme_font_size_override("font_size", 28)
	_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.2, 1.0))
	_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.92))
	_label.add_theme_constant_override("outline_size", 8)
	add_child(_label)


func _refresh() -> void:
	var rect := SafeArea.capsule_viewport
	_box.visible = rect.size.x > 0.0 and rect.size.y > 0.0
	_box.position = rect.position
	_box.size = rect.size
	var live_win := Vector2(DisplayServer.window_get_size())
	var live_vp := get_viewport().get_visible_rect().size
	_label.text = "%s\nlive_win=%s live_vp=%s" % [SafeArea.debug_text(), live_win, live_vp]

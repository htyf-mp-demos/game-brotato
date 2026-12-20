extends Control
class_name TopRightSlot


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	SafeArea.changed.connect(_apply_offset)
	for child in get_children():
		if child is CanvasItem:
			(child as CanvasItem).visibility_changed.connect(_apply_offset)
	_apply_offset()


func _apply_offset() -> void:
	position = Vector2.ZERO
	position = SafeArea.slot_offset(_occupied_rect())


func _occupied_rect() -> Rect2:
	var union := Rect2()
	var started := false
	for child in get_children():
		var control := child as Control
		if control == null or not control.visible:
			continue
		var rect := control.get_global_rect()
		if not started:
			union = rect
			started = true
		else:
			union = union.merge(rect)
	return union

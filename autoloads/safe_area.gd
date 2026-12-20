extends Node

## 已转换的根视口胶囊矩形变化；订阅者负责局部布局。
signal changed

const PADDING := 10.0

var capsule_viewport := Rect2()
var last_css := {}
var last_viewport_size := Vector2.ZERO
var last_css_window := Vector2.ZERO
var fetch_count := 0
var last_ready := false
var last_raw := ""


## 注入根视口像素矩形；缺失、非有限值或非正尺寸清空遮挡。
func inject_viewport_rect(rect: Rect2) -> void:
	capsule_viewport = rect if _valid_rect(rect) else Rect2()
	changed.emit()


## SDK 已完成 RN surface -> Godot viewport 转换，消费方不得再猜窗口尺寸。
func apply_viewport_result(result: Dictionary) -> void:
	fetch_count += 1
	last_raw = JSON.stringify(result)
	last_css = result.get("source", {}).duplicate()
	last_viewport_size = get_viewport().get_visible_rect().size if is_inside_tree() else Vector2.ZERO
	last_css_window = Vector2(_field(last_css, "windowWidth"), _field(last_css, "windowHeight"))
	var rect := _css_rect_from_data(result.get("rect", {}))
	last_ready = bool(result.get("ready", false)) and _valid_rect(rect)
	inject_viewport_rect(rect if last_ready else Rect2())


## 返回最近一次 SDK 原始结果和视口几何，供开发调试。
func debug_text() -> String:
	return "css L=%s T=%s W=%s H=%s R=%s B=%s\ncss_win=%s\nvp_size=%s\nview_rect=%s\nfetch=%s ready=%s\nraw=%s" % [
		last_css.get("left", 0),
		last_css.get("top", 0),
		last_css.get("width", 0),
		last_css.get("height", 0),
		last_css.get("right", 0),
		last_css.get("bottom", 0),
		last_css_window,
		last_viewport_size,
		capsule_viewport,
		fetch_count,
		last_ready,
		last_raw,
	]


## 输入、输出均为根视口像素，仅与胶囊相交的控件组需要偏移。
func slot_offset(occupied: Rect2) -> Vector2:
	if capsule_viewport.size.x <= 0.0 or capsule_viewport.size.y <= 0.0:
		return Vector2.ZERO
	if occupied.size.x <= 0.0 or occupied.size.y <= 0.0:
		return Vector2.ZERO
	var grown := capsule_viewport.grow(PADDING)
	if not occupied.intersects(grown):
		return Vector2.ZERO
	return Vector2(
		minf(0.0, grown.position.x - occupied.end.x),
		maxf(0.0, grown.end.y - occupied.position.y)
	)


func _css_rect_from_data(data: Dictionary) -> Rect2:
	var left := _field(data, "left")
	var top := _field(data, "top")
	var width := _field(data, "width")
	var height := _field(data, "height")
	var right := _field(data, "right")
	var bottom := _field(data, "bottom")
	if width <= 0.0 and right > left:
		width = right - left
	if height <= 0.0 and bottom > top:
		height = bottom - top
	return Rect2(left, top, width, height)


func _field(data: Dictionary, name: String) -> float:
	if data.has(name):
		return float(data[name])
	for key in data.keys():
		if str(key) == name:
			return float(data[key])
	return 0.0


func _valid_rect(rect: Rect2) -> bool:
	return rect.position.is_finite() and rect.size.is_finite() and rect.size.x > 0.0 and rect.size.y > 0.0

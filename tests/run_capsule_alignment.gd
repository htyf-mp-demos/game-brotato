extends SceneTree

func _initialize() -> void:
    call_deferred("run")

func run() -> void:
    root.size = Vector2i(2778, 1284)
    var sdk := root.get_node("HtyfSdk")
    var area := root.get_node("SafeArea")
    sdk._menu_button_bounding_client_rect = {"left": 798, "top": 27, "right": 887, "bottom": 59, "width": 89, "height": 32, "windowWidth": 0, "windowHeight": 0, "pixelRatio": 1}
    sdk._on_ipc_response(JSON.stringify({"type": "hostLayoutChanged", "payload": {"revision": 99, "surface": {"left": 0, "top": 0, "width": 926, "height": 428}, "capsule": {"left": 798.0 / 926, "top": 27.0 / 428, "width": 89.0 / 926, "height": 32.0 / 428}}}))
    var arena := Node2D.new()
    root.add_child(arena)
    arena.set_script(load("res://scenes/arena/arena.gd"))
    arena._bind_host_layout()
    for refresh in range(25):
        arena._request_menu_button_rect()
    var actual: Rect2 = root.get_final_transform() * area.capsule_viewport
    var expected := Rect2(2394, 81, 267, 96)
    print("After arena timer: expected ", expected, ", got ", actual)
    var passed := actual.is_equal_approx(expected)
    # 接收新布局后，定时刷新仍保留新的位置。
    sdk._on_ipc_response(JSON.stringify({"type": "hostLayoutChanged", "payload": {"revision": 100, "surface": {"left": 20, "top": 10, "width": 926, "height": 428}, "capsule": {"left": 700.0 / 926, "top": 40.0 / 428, "width": 89.0 / 926, "height": 32.0 / 428}}}))
    actual = root.get_final_transform() * area.capsule_viewport
    passed = passed and actual.is_equal_approx(Rect2(2100, 120, 267, 96))
    for refresh in range(25):
        arena._request_menu_button_rect()
    actual = root.get_final_transform() * area.capsule_viewport
    passed = passed and actual.is_equal_approx(Rect2(2100, 120, 267, 96))
    # 改变 Godot stretch 后，调用链仍使用实际窗口变换。
    root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
    arena._request_menu_button_rect()
    actual = root.get_final_transform() * area.capsule_viewport
    passed = passed and actual.is_equal_approx(Rect2(2100, 120, 267, 96))
    sdk._host_layout = {}
    arena._request_menu_button_rect()
    passed = passed and not area.last_ready and area.capsule_viewport == Rect2()
    print("Capsule alignment / host push / repeated refresh / letterbox / pending: ", "PASS" if passed else "FAIL")
    arena.free()
    quit(0 if passed else 1)

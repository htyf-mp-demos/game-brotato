extends SceneTree
## Godot 4.7 无窗口回归入口；测试断言或运行时错误均返回非零退出码。

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var runner := McpTestRunner.new()
	var suites: Array = []
	for file in DirAccess.get_files_at("res://tests"):
		if file.begins_with("test_") and file.ends_with(".gd"):
			var script = load("res://tests/" + file)
			if script == null or not script.can_instantiate():
				quit(1)
				return
			suites.append(script.new())
	var result := runner.run_suites(suites)
	print(JSON.stringify(result))
	quit(1 if result.get("failed", 0) > 0 else 0)

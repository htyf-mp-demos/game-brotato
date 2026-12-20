@tool
extends McpTestSuite


func suite_name() -> String:
	return "combat_stability"


func test_overlapping_enemies_do_not_create_invalid_repulsion() -> void:
	var repulsion := Enemy.flock_repulsion(Vector2.ZERO, 20.0)
	assert_eq(repulsion, Vector2.ZERO)
	assert_true(is_finite(repulsion.x))
	assert_true(is_finite(repulsion.y))


func test_flock_repulsion_points_away_and_stays_bounded() -> void:
	var repulsion := Enemy.flock_repulsion(Vector2(2.0, 0.0), 20.0)
	assert_true(repulsion.x > 0.0)
	assert_eq(repulsion.y, 0.0)
	assert_true(repulsion.length() <= 20.0)


func test_stopping_wave_invalidates_pending_spawns() -> void:
	var packed: PackedScene = load("res://scenes/arena/arena.tscn")
	assert_true(packed != null)
	if packed == null:
		return
	var arena := packed.instantiate()
	var spawner: Spawner = arena.get_node("Spawner")
	# 测试套件是 RefCounted；显式绑定计时器，避免异步启动整局。
	spawner.spawn_timer = spawner.get_node("SpawnTimer")
	spawner.wave_timer = spawner.get_node("WaveTimer")
	var generation_before := spawner.spawn_generation
	spawner.stop_wave()
	assert_true(spawner.spawn_generation > generation_before)
	assert_true(spawner.spawn_timer.is_stopped())
	assert_true(spawner.wave_timer.is_stopped())
	arena.free()

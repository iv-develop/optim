extends Node2D

var spawn_t = 0
var t = 0
var at = 0.0
var rt = 0.0

func _process(_dt: float) -> void:
	var player : Node2D = get_tree().get_first_node_in_group("player")
	
	# enemy side batches
	spawn_t += _dt
	t += _dt * (randf() + 0.1)
	if t > rt:
		at += 2.0
		rt = randf() * 10.0
	
	if spawn_t > SETTINGS.SPAWN_DELAY:
		spawn_t = 0
		if SETTINGS.BENCH && len(get_tree().get_nodes_in_group("enemy")) > SETTINGS.BENCH_ENEMY_COUNT:
			return
		var enemy
		if !SETTINGS.OPTIMIZED:
			enemy = load("res://naive/enemy.tscn").instantiate()
			get_tree().root.add_child(enemy)
		else:
			enemy = SETTINGS.pop_enemy()
		var a = Vector2.UP.rotated(randf_range(-PI, PI) * 0.5 + t + at)
		enemy.position = player.position + a * SETTINGS.SPAWN_RADIUS
	

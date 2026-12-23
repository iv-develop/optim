extends Node2D



func _ready() -> void:
	add_to_group("enemy")
	if SETTINGS.OPTIMIZE_PHYSICS:
		$Area2D.queue_free.call_deferred()
	else:
		$Area2D.area_entered.connect(on_collide)
	
	if !SETTINGS.OPTIMIZED:
		var unique_texture := (load("res://shared/endoskeleton.png") as Texture2D).duplicate() as Texture2D
		$sprite.texture = unique_texture
		$sprite.material = SETTINGS.unique_material()
		


var _cached_dir = Vector2.UP
var _cached_update_await = 0.5
var _cached_update_t = _cached_update_await
func _process(_delta: float) -> void:
	if !SETTINGS.OPTIMIZED:
		var m = get_tree().get_first_node_in_group("player").global_position
		var p = global_position
		var d = m - p
		$sprite.rotation = -d.angle_to(Vector2.DOWN)
		position += d.normalized() * _delta * SETTINGS.ENEMY_SPEED
	else:
		_cached_update_t += _delta
		if _cached_update_t > _cached_update_await:
			var m = get_tree().get_first_node_in_group("player").global_position
			var p = global_position
			var d = m - p
			$sprite.rotation = -d.angle_to(Vector2.DOWN)
			_cached_dir = d.normalized() 
			_cached_update_t = 0.0
		position += _cached_dir * _delta * SETTINGS.ENEMY_SPEED
	
	
	if SETTINGS.OPTIMIZE_PHYSICS:
		var lb = SETTINGS.BULLET_SIZE + SETTINGS.ENEMY_SIZE
		for b in get_tree().get_nodes_in_group("bullet"):
			if lb * lb > (b.global_position - global_position).length_squared():
				if !SETTINGS.BENCH:
					on_collide(b)
					break
		var p = get_tree().get_first_node_in_group("player")
		var pl = SETTINGS.PLAYER_SIZE + SETTINGS.ENEMY_SIZE
		if pl * pl > (p.global_position - global_position).length_squared():
			if !SETTINGS.BENCH:
				p.dead()

func on_collide(node: Area2D):
	#if SETTINGS.BENCH: return
	if !node.is_in_group("bullet"): return
	if process_mode == Node.PROCESS_MODE_DISABLED: return
	
	var counter
	if SETTINGS.OPTIMIZED:
		counter = SETTINGS.pop_counter()
	else:
		counter = load("res://naive/counter.tscn").instantiate()
		get_tree().root.add_child.call_deferred(counter)
	counter.global_position = position
	SETTINGS.KILL_COUNT += 1
	counter.text = str(SETTINGS.KILL_COUNT)
	if SETTINGS.OPTIMIZED:
		var ep = SETTINGS.pop_enemy_particle()
		ep.global_position = position
		SETTINGS.push_enemy.call_deferred(self)
	else:
		var ep = load("res://naive/enemy_particles.tscn").instantiate()
		get_tree().root.add_child.call_deferred(ep)
		ep.global_position = position
		queue_free()

func disable():
	process_mode = Node.PROCESS_MODE_DISABLED
	remove_from_group("enemy")
	if !SETTINGS.OPTIMIZE_PHYSICS:
		$Area2D.monitorable = false
		$Area2D.monitoring = false
	hide()
	

func enable():
	process_mode = Node.PROCESS_MODE_INHERIT
	add_to_group("enemy")
	if !SETTINGS.OPTIMIZE_PHYSICS:
		$Area2D.monitorable = true
		$Area2D.monitoring = true
	show()

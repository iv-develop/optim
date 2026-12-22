extends Node2D

func _ready() -> void:
	add_to_group("player")

var defeated = preload("res://naive/defeated.tscn")
var shotgun = 0
func _process(_dt: float) -> void:
	shotgun += _dt 
	if shotgun > SETTINGS.SHOTGUN_RELOAD:
		shotgun = 0.0
		for i in range(randi_range(5, 7)):
			var bullet
			if !SETTINGS.OPTIMIZED:
				bullet = load("res://naive/bullet.tscn").instantiate()
				get_tree().root.add_child(bullet)
			else:
				bullet = SETTINGS.pop_bullet()
				
			var r = $sprite.rotation + randf_range(-PI, PI) * 0.1
			bullet.rotation = r
			var v = -Vector2.UP.rotated(r)
			bullet.vel = v * randf_range(0.9, 1.3)
			bullet.position = $sprite/shotgun.global_position - v * 20.0
			var t = get_tree().create_tween()
			var s = Color.WHITE
			var e = s
			s.a = 0.0
			bullet.modulate = s
			t.tween_property(bullet, "modulate", e, 0.1)
	var x = Input.get_axis("a", "d")
	var y = Input.get_axis("w", "s")
	position += _dt * Vector2(x, y) * SETTINGS.PLAYER_SPEED
	
	var m = get_global_mouse_position()
	var nearest = null
	#var nearest_d = 1000000000000
	#for node in get_tree().get_nodes_in_group("enemy"):
	#	var _d = (global_position - node.global_position).length()
	#	if _d < nearest_d:
	#		nearest = node
	#		nearest_d = _d
	
	if nearest:
		m = nearest.global_position
	
	var p = global_position
	var d = m - p
	$sprite.rotation = -d.angle_to(Vector2.DOWN)

func immortal():
	$Area2D.monitorable = false
	$Area2D.monitoring = false


func _on_area_2d_area_entered(area: Area2D) -> void:
	if !area.is_in_group("enemy"): return
	get_tree().get_first_node_in_group("canvas").add_child.call_deferred(defeated.instantiate())
	

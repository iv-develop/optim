extends Node2D


var l = randf_range(SETTINGS.MIN_PARTICLE_LIFETIME, SETTINGS.MAX_PARTICLE_LIFETIME);
func _ready() -> void:
	add_to_group("particle")
	rotation_degrees = 90 * randf()

var vel = Vector2.ZERO
var t = 0
func _process(_dt: float) -> void:
	t += _dt
	var progress = t / l
	scale = Vector2(1.0 - progress, 1.0 - progress)
	vel *= 0.99999
	var s = max(scale.x, 0.0)
	scale = Vector2(s, s)
	position += vel
	
	if t > l && SETTINGS.OPTIMIZED:
		queue_free()

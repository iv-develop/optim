extends Node2D

@onready var particles = $GPUParticles2D
func _ready() -> void:
	if !SETTINGS.OPTIMIZED:
		particles.queue_free()
	else:
		add_to_group("gpu_particle")
		particles.finished.connect(func(): SETTINGS.push_enemy_particle.call_deferred(self))
		particles.restart()
		


func _process(_dt: float) -> void:
	if SETTINGS.OPTIMIZED:
		return
	if !SETTINGS.NAIVE_PARTICLES_ENABLED:
		return
	for _a in range(SETTINGS.DEATH_PARTICLES):
		var particle : Node2D = load("res://naive/particle.tscn").instantiate()
		particle.self_modulate.a = 1.0
		get_tree().get_first_node_in_group("canvas_group").add_child.call_deferred(particle)
		#for part in SETTINGS.DEATH_PARTICLES:
		var p = position
		var angle = randf_range(-PI, PI)
		var vel = Vector2.UP.rotated(angle)
		particle.position = Vector2(p.x, p.y) + vel
		particle.vel = vel * 0.6 * randf()

func disable():
	process_mode = Node.PROCESS_MODE_DISABLED
	remove_from_group("gpu_particle")
	hide()
	if particles:
		particles.emitting = false

func enable():
	process_mode = Node.PROCESS_MODE_INHERIT
	add_to_group("gpu_particle")
	show()
	if particles:
		particles.restart()

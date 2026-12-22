extends Node2D


var player
@onready var particles = $GPUParticles2D
func _ready() -> void:
	_after_ready.call_deferred()

func _after_ready():
	player = get_tree().get_first_node_in_group("player")
	var cl = CanvasGroup.new()
	player.add_child(cl)
	var w = Color.WHITE
	w.a = 0.4
	cl.self_modulate = w
	self.reparent(cl, false)
	if !SETTINGS.OPTIMIZED:
		if particles:
			particles.queue_free()
	else:
		var p : ParticleProcessMaterial = particles.process_material
		particles.amount = SETTINGS.PARTICLE_MAX
		var r = Vector3(SETTINGS.PARTICLE_RANGE  * 2.0, SETTINGS.PARTICLE_RANGE  * 2.0, 1.0)
		p.emission_box_extents = r
		var rect = Rect2()
		rect.position = -Vector2(r.x, r.y) * 0.5
		rect.size = Vector2(r.x, r.y)
		particles.visibility_rect = rect
		particles.amount_ratio = SETTINGS.SPAWN_DELAY
		particles.randomness = SETTINGS.MAX_PARTICLE_LIFETIME - SETTINGS.MIN_PARTICLE_LIFETIME
		particles.lifetime = SETTINGS.MIN_PARTICLE_LIFETIME

func _process(_delta: float) -> void:
	if !SETTINGS.OPTIMIZED:
		var missing_particles = SETTINGS.PARTICLE_MAX - len(get_tree().get_nodes_in_group("particle"))
		if missing_particles > 0:
			var particle : Node2D = load("res://naive/particle.tscn").instantiate()
			get_tree().root.add_child(particle)
			var p = player.position
			var pr = SETTINGS.PARTICLE_RANGE
			var px = randf_range(-pr, pr)
			var py = randf_range(-pr, pr)
			particle.position = Vector2(p.x + px, p.y + py)
	

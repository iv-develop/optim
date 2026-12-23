extends Node

var OPTIMIZED = false
var BENCH = true
var OPTIMIZE_PHYSICS = true
var NAIVE_PARTICLES_ENABLED = true
var BENCH_ENEMY_COUNT = 300


var ENEMY_SPEED = 20.0
var PLAYER_SPEED = 35.0
var SHOTGUN_RELOAD = 1.0
var BULLET_SPEED = 500.0
var SPAWN_DELAY = 0.01
var SPAWN_RADIUS = 100.0
var DEATH_PARTICLES = 50

var PLAYER_SIZE = 13.0
var ENEMY_SIZE = 13.0
var BULLET_SIZE = 13.0

var KILL_COUNT = 0

var PARTICLE_RANGE = 500
var PARTICLE_MAX = 10000
var MIN_PARTICLE_LIFETIME = 2.0
var MAX_PARTICLE_LIFETIME = 5.0

func _ready():
	if SETTINGS.OPTIMIZE_PHYSICS:
		if !SETTINGS.OPTIMIZED:
			SETTINGS.OPTIMIZE_PHYSICS = false
	after_ready.call_deferred()

func after_ready():
	get_tree().get_first_node_in_group("player").immortal()
	SPAWN_DELAY = 0.005

func unique_material() -> ShaderMaterial:
	var shader = Shader.new()
	shader.code = "shader_type canvas_item;\nuniform vec4 tint : source_color = vec4(1.0);\nvoid fragment() { COLOR *= tint; }"
	var m := ShaderMaterial.new()
	m.shader = shader
	return m

var ENEMY_POOL = []

var _enemy = preload("res://naive/enemy.tscn")
func pop_enemy() -> Node2D:
	if len(ENEMY_POOL) == 0:
		var b = _enemy.instantiate()
		get_tree().root.add_child(b)
		return b
	var e = ENEMY_POOL.pop_back()
	e.enable()
	return e

func push_enemy(enemy: Node2D):
	if !is_instance_valid(enemy) or enemy.is_queued_for_deletion():
		return
	if enemy.process_mode == Node.PROCESS_MODE_DISABLED:
		return
	enemy.disable()
	ENEMY_POOL.append(enemy)

var BULLET_POOL = []

var _bullet = preload("res://naive/bullet.tscn")
func pop_bullet() -> Node2D:
	if len(BULLET_POOL) == 0:
		var b = _bullet.instantiate()
		get_tree().root.add_child(b)
		return b
	var e = BULLET_POOL.pop_back()
	e.enable()
	return e

func push_bullet(bullet: Node2D):
	if !is_instance_valid(bullet) or bullet.is_queued_for_deletion():
		return
	if bullet.process_mode == Node.PROCESS_MODE_DISABLED:
		return
	bullet.disable()
	BULLET_POOL.append(bullet)

var ENEMY_PARTICLE_POOL = []

var _enemy_particle = preload("res://naive/enemy_particles.tscn")
func pop_enemy_particle() -> Node2D:
	if len(ENEMY_PARTICLE_POOL) == 0:
		var e = _enemy_particle.instantiate()
		get_tree().get_first_node_in_group("canvas_group").add_child.call_deferred(e)
		return e
	var p = ENEMY_PARTICLE_POOL.pop_back()
	p.enable()
	return p

func push_enemy_particle(particle: Node2D):
	if !is_instance_valid(particle) or particle.is_queued_for_deletion():
		return
	if particle.process_mode == Node.PROCESS_MODE_DISABLED:
		return
	particle.disable()
	ENEMY_PARTICLE_POOL.append(particle)

var COUNTER_POOL = []

var _counter = preload("res://naive/counter.tscn")
func pop_counter() -> Label:
	if len(COUNTER_POOL) == 0:
		var e = _counter.instantiate()
		get_tree().root.add_child(e)
		return e
	var c = COUNTER_POOL.pop_back()
	c.enable()
	return c

func push_counter(counter: Label):
	if !is_instance_valid(counter) or counter.is_queued_for_deletion():
		return
	if counter.process_mode == Node.PROCESS_MODE_DISABLED:
		return
	counter.disable()
	COUNTER_POOL.append(counter)

func clear_pools() -> void:
	for pool in [ENEMY_POOL, BULLET_POOL, ENEMY_PARTICLE_POOL, COUNTER_POOL]:
		for node in pool:
			if is_instance_valid(node):
				node.queue_free.call_deferred()
		pool.clear()

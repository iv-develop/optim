extends Node

var OPTIMIZED = false
var BENCH = true

var ENEMY_SPEED = 20.0
var PLAYER_SPEED = 35.0
var SHOTGUN_RELOAD = 1.0
var BULLET_SPEED = 500.0
var SPAWN_DELAY = 0.07
var SPAWN_RADIUS = 500.0
var DEATH_PARTICLES = 50

var KILL_COUNT = 0

var PARTICLE_RANGE = 500
var PARTICLE_MAX = 10000
var MIN_PARTICLE_LIFETIME = 2.0
var MAX_PARTICLE_LIFETIME = 5.0


func _ready():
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
	if particle.process_mode == Node.PROCESS_MODE_DISABLED:
		return
	particle.disable()
	ENEMY_PARTICLE_POOL.append(particle)

var COUNTER_POOL = []

var _counter = preload("res://naive/counter.tscn")
func pop_counter() -> Label:
	if len(COUNTER_POOL) == 0:
		var c = _counter.instantiate()
		get_tree().root.add_child(c)
		return c
	var c = COUNTER_POOL.pop_back()
	c.enable()
	return c

func push_counter(counter: Label):
	if counter.process_mode == Node.PROCESS_MODE_DISABLED:
		return
	counter.disable()
	COUNTER_POOL.append(counter)

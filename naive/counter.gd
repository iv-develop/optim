extends Label

var v = 7
var a = 100
var vel = Vector2.UP * 25.0
var avel : float = 0
var _tween : Tween

func _ready() -> void:
	add_to_group("counter")
	_reset_motion()

func _reset_motion() -> void:
	scale = Vector2.ONE
	vel = Vector2.UP * 25.0
	rotation = randf_range(-PI/v, PI/v)
	avel = randf_range(-PI/a, PI/a)
	var asignum = -1
	if avel > 0.0:
		asignum = 1
	avel += asignum * 0.002
	vel = vel.rotated(rotation)
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = get_tree().create_tween()
	_tween.tween_property(self, "scale", Vector2.ONE * 1.3, 0.1)
	_tween.tween_property(self, "scale", Vector2(), 0.7)

func _process(_dt: float) -> void:
	position += vel * _dt * 3.0
	rotation += avel
	vel -= vel * 2.4 * _dt
	avel -= avel * 2.5 * _dt
	if scale.x == 0.0 && SETTINGS.OPTIMIZED:
		SETTINGS.push_counter.call_deferred(self)

func disable() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	remove_from_group("counter")
	if _tween and _tween.is_valid():
		_tween.kill()
	hide()

func enable() -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	add_to_group("counter")
	show()
	_reset_motion()

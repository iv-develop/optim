extends Area2D

func _ready() -> void:
	add_to_group("bullet")
	if SETTINGS.OPTIMIZE_PHYSICS:
		$CollisionShape2D.queue_free.call_deferred()
	if !SETTINGS.OPTIMIZED:
		$Sprite2D.material = SETTINGS.unique_material()

var vel
var t = 0
func _process(_dt: float) -> void:
	t += _dt
	position += vel * _dt * SETTINGS.BULLET_SPEED
	if t > 2.0 && SETTINGS.OPTIMIZED:
		SETTINGS.push_bullet.call_deferred(self)

func disable():
	process_mode = Node.PROCESS_MODE_DISABLED
	remove_from_group("bullet")
	monitorable = false
	monitoring = false
	hide()
	

func enable():
	process_mode = Node.PROCESS_MODE_INHERIT
	add_to_group("bullet")
	monitorable = true
	monitoring = true
	show()
	t = 0

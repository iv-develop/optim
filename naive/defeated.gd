extends Control

@onready var shadow = $CenterContainer/VBoxContainer/Label/Shadow
@onready var label = $CenterContainer/VBoxContainer/Label
func _ready() -> void:
	var t = "Killed: " + str(SETTINGS.KILL_COUNT) + \
		"\n Another run?" + \
		"\n(PRESS SPACE)"
	label.text = t
	shadow.text = label.text
	get_tree().root.process_mode = Node.PROCESS_MODE_DISABLED
	

var t = 0
func _process(_dt: float) -> void:
	t += _dt * 1.0
	var p = sin(t * 2.0) * 3.0 + 8.0
	var px = cos(t * 0.01) * 3.0 + 8.0
	var a = (cos(t * 3.0)) * 0.05
	#var s = (sin(t * 0.2) * 0.5 + 1.0)
	var s = (sin(t * 0.5) * 0.5 + 0.5) * 0.1 + 1.0
	#shadow.scale = Vector2.ONE * s
	shadow.rotation = a
	shadow.position = Vector2(px, p)
	label.scale = Vector2.ONE * s
	if Input.is_key_pressed(KEY_SPACE):
		SETTINGS.KILL_COUNT = 0
		SETTINGS.clear_pools()
		for node in get_tree().get_nodes_in_group("enemy"):
			node.queue_free.call_deferred()
		for node in get_tree().get_nodes_in_group("particle"):
			node.queue_free.call_deferred()
		for node in get_tree().get_nodes_in_group("gpu_particle"):
			node.queue_free.call_deferred()
		for node in get_tree().get_nodes_in_group("counter"):
			node.queue_free.call_deferred()
		for node in get_tree().get_nodes_in_group("bullet"):
			node.queue_free.call_deferred()
		get_tree().root.process_mode = Node.PROCESS_MODE_ALWAYS
		self.queue_free.call_deferred()

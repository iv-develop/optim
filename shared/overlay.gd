extends Control

var _vp: RID

func _ready() -> void:
	_vp = get_tree().root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(_vp, true)

func _process(delta: float) -> void:
	var enemy_count = 0
	var a := get_tree().get_nodes_in_group("enemy")
	for n in a:
		if !n.process_mode == PROCESS_MODE_DISABLED:
			enemy_count += 1
	var bullet_pool = len(SETTINGS.BULLET_POOL)
	var enemy_pool = len(SETTINGS.ENEMY_POOL)
	var enemy_particle_pool = len(SETTINGS.ENEMY_PARTICLE_POOL)
	var counter_pool = len(SETTINGS.COUNTER_POOL)
	var d  := {
		"fps": Engine.get_frames_per_second(),
		"ms": delta * 1000.0,
		"enemies": enemy_count,
		"bullet_pool": bullet_pool,
		"enemy_pool": enemy_pool,
		"enemy_particle_pool": enemy_particle_pool,
		"counter_pool": counter_pool,
		"script": Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
		"gpu": RenderingServer.viewport_get_measured_render_time_gpu(_vp),
		"draw": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"objects": Performance.get_monitor(Performance.OBJECT_COUNT),
		"nodes": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"orphans": Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),
		"mem": Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		"vram": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0
	}
	var r = ""
	for key in d: 
		r += key + ": " + str(d[key]) + "\n"
	$RichTextLabel.text = r

extends Node3D
class_name LevelManager

signal level_loaded(level_id: String)

const LEVELS := {
	"sandbox_motel": {
		"title": "第 1 区 · 苍白松汽车旅馆（回溯验证片）",
		"station_name": "苍白松汽车旅馆",
		"script": "res://levels/sandbox/motel_wing.gd",
	},
	"sandbox_town": {
		"title": "第 2 区 · 锈铁老街与矿轨电车站（回溯验证片）",
		"station_name": "锈铁老街电车站",
		"script": "res://levels/sandbox/town_square.gd",
	},
}

var game
var current_level: Node3D = null
var current_level_id := ""

func setup(owner_game) -> void:
	game = owner_game

func has_level(level_id: String) -> bool:
	return LEVELS.has(level_id)

func get_level_meta(level_id: String) -> Dictionary:
	return LEVELS.get(level_id, {})

func load_level(level_id: String, spawn_id := "default", override_transform := {}) -> bool:
	if not LEVELS.has(level_id):
		push_error("Unknown level_id: " + level_id)
		return false
	if is_instance_valid(current_level):
		remove_child(current_level)
		current_level.free()
		current_level = null
	var script_res = load(LEVELS[level_id]["script"])
	if script_res == null:
		push_error("Failed to load level script: " + str(LEVELS[level_id]["script"]))
		return false
	current_level = script_res.new()
	current_level_id = level_id
	add_child(current_level)
	current_level.build(game)
	game.state.current_level_id = level_id
	game.state.current_spawn_id = spawn_id
	if not override_transform.is_empty():
		var p: Vector3 = override_transform["pos"]
		game.player.place(p, float(override_transform.get("yaw", 0.0)), float(override_transform.get("pitch", 0.0)))
	else:
		var spawn: Dictionary = current_level.get_spawn(spawn_id)
		game.player.place(spawn["pos"], float(spawn.get("yaw", 0.0)), float(spawn.get("pitch", 0.0)))
	if current_level.has_method("get_title_camera_transform"):
		var cam_t: Dictionary = current_level.get_title_camera_transform()
		game.title_camera.position = cam_t["pos"]
		game.title_camera.look_at(cam_t["look_at"])
		game.title_camera.fov = float(cam_t.get("fov", 71.0))
	game.focused_node = null
	game.audio.set_level_profile(current_level.get_audio_profile())
	level_loaded.emit(level_id)
	return true

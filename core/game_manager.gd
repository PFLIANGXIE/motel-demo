extends Node3D

const WorldStateScript := preload("res://core/world_state.gd")
const LevelManagerScript := preload("res://core/level_manager.gd")
const AudioDirectorScript := preload("res://world_kit/audio_director.gd")
const PlayerScript := preload("res://player/player.gd")
const InterfaceScript := preload("res://ui/interface.gd")

var state: WorldState
var levels: LevelManager
var audio: AudioDirector
var player
var hud
var title_camera := Camera3D.new()
var film_layer := CanvasLayer.new()
var film_rect := ColorRect.new()

var mode := "boot"
var focused_node: Node = null
var active_doc_id := ""
var has_save := false
var closing := false
var save_file := "user://amberfall-v2.json"
var settings_file := "user://settings.json"
var verify_dir := ""
var frames_dir := ""
var autosave_timer := 0.0
var write_warning := false

func _ready() -> void:
	get_tree().auto_accept_quit = false
	_setup_input_actions()
	_parse_cmdline_args()

	state = WorldStateScript.new()
	if verify_dir == "" and frames_dir == "":
		state.load_settings(settings_file)

	levels = LevelManagerScript.new()
	add_child(levels)
	levels.setup(self)

	audio = AudioDirectorScript.new()
	add_child(audio)

	player = PlayerScript.new()
	add_child(player)
	player.setup(self)

	add_child(title_camera)
	_setup_film_postprocess()

	hud = InterfaceScript.new()
	add_child(hud)
	hud.setup(self)

	apply_settings()
	has_save = not state.read_save_dict(save_file).is_empty()
	levels.load_level("01_motel", "default")
	set_mode("title")

	if verify_dir != "" or frames_dir != "":
		var suite = load("res://qa/verify_suite.gd").new()
		add_child(suite)
		suite.call_deferred("start", self, verify_dir, frames_dir)

func _setup_input_actions() -> void:
	var keys := {
		"walk_forward": KEY_W,
		"walk_back": KEY_S,
		"walk_left": KEY_A,
		"walk_right": KEY_D,
		"hurry": KEY_SHIFT,
	}
	for id in keys:
		if not InputMap.has_action(id):
			InputMap.add_action(id)
		var ev := InputEventKey.new()
		ev.physical_keycode = keys[id]
		InputMap.action_add_event(id, ev)

func _parse_cmdline_args() -> void:
	var args := OS.get_cmdline_user_args()
	for flag in ["--verify", "--frames"]:
		var i := args.find(flag)
		if i >= 0 and i + 1 < args.size():
			if flag == "--verify":
				verify_dir = args[i + 1]
			else:
				frames_dir = args[i + 1]
	if verify_dir != "" or frames_dir != "":
		var slot := verify_dir if verify_dir != "" else frames_dir
		DirAccess.make_dir_recursive_absolute(slot)
		save_file = slot.path_join("qa-save.json")
		settings_file = slot.path_join("qa-settings.json")

func _setup_film_postprocess() -> void:
	film_layer.layer = 3
	add_child(film_layer)
	film_layer.add_child(film_rect)
	film_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	film_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/retro_pixel.gdshader")
	film_rect.material = mat

func apply_settings() -> void:
	if player:
		player.yaw_sensitivity = 0.00225 * float(state.settings.get("mouse_sens", 1.0))
		player.camera.fov = float(state.settings.get("fov", 74.0))
	if audio:
		audio.apply_volumes(
			float(state.settings.get("master_vol", 0.9)),
			float(state.settings.get("sfx_vol", 0.9)),
			float(state.settings.get("amb_vol", 0.85))
		)
	var mat := film_rect.material as ShaderMaterial
	if mat:
		var preset := int(state.settings.get("pixel_preset", 1))
		var resolutions := [Vector2(320.0, 180.0), Vector2(480.0, 270.0), Vector2(640.0, 360.0), Vector2(1280.0, 720.0)]
		var idx := clampi(preset, 0, 3)
		mat.set_shader_parameter("enable_pixel", idx < 3)
		mat.set_shader_parameter("pixel_resolution", resolutions[idx])
	film_layer.visible = true

func set_mode(next: String) -> void:
	mode = next
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if next == "play" else Input.MOUSE_MODE_VISIBLE
	if next in ["title", "confirm"]:
		title_camera.make_current()
	else:
		player.camera.make_current()
	if next != "play":
		focused_node = null
	hud.show_mode(next)

func start_new_game() -> void:
	state.reset_new_game("01_motel")
	state.unlock_station("01_motel")
	player.lamp_on = false
	player.torch.visible = false
	player.equip("empty", false)
	levels.load_level("01_motel", "default")
	set_mode("play")
	persist()
	hud.toast("WASD 移动 · F 手电 · E 交互 · I 物品栏 · J 线索档案 · Esc 暂停", 5.0)

func resume_game() -> void:
	var data := state.read_save_dict(save_file)
	if data.is_empty():
		start_new_game()
		return
	state.apply_save_dict(data)
	var pos_arr: Array = data.get("position", [0.0, 0.05, 0.0])
	var override_t := {
		"pos": Vector3(float(pos_arr[0]), float(pos_arr[1]), float(pos_arr[2])),
		"yaw": float(data.get("yaw", 0.0)),
		"pitch": float(data.get("pitch", 0.0)),
	}
	levels.load_level(state.current_level_id, state.current_spawn_id, override_t)
	var hand_id := str(data.get("hand", "empty"))
	if hand_id == "crowbar" and not state.inventory.has_item("crowbar"):
		hand_id = "empty"
	player.equip(hand_id, false)
	player.lamp_on = bool(data.get("lamp", false))
	player.torch.visible = player.lamp_on
	set_mode("play")

func travel_to_level(level_id: String, spawn_id := "default", toast_msg := "") -> void:
	if not levels.has_level(level_id):
		return
	audio.sound("switch", -12)
	levels.load_level(level_id, spawn_id)
	set_mode("play")
	persist()
	if toast_msg != "":
		hud.toast(toast_msg, 3.6)

func open_document(doc_id: String) -> void:
	active_doc_id = doc_id
	set_mode("document")

func open_tram_menu() -> void:
	set_mode("tram")

func leave_to_title() -> void:
	persist()
	set_mode("title")

func persist() -> void:
	if closing or levels.current_level == null:
		return
	var payload := state.build_save_payload(
		player.global_position,
		player.rotation.y,
		player.head.rotation.x,
		player.status,
		player.lamp_on
	)
	if state.write_atomic_json(save_file, payload):
		has_save = true
		autosave_timer = 0.0
	elif not write_warning:
		hud.toast("存档写入失败，请检查磁盘权限。", 4.0)
		write_warning = true

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and mode != "boot":
		if mode in ["play", "pause", "inventory", "document", "tram", "settings"]:
			persist()
		quit_game()
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and mode == "play" and verify_dir == "" and frames_dir == "":
		persist()
		set_mode("pause")

func quit_game(exit_code := 0) -> void:
	if closing:
		return
	closing = true
	audio.silence()
	await get_tree().create_timer(0.12).timeout
	get_tree().quit(exit_code)

func _input(event: InputEvent) -> void:
	if mode == "boot":
		return
	if event is InputEventMouseMotion and mode == "play" and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		player.look(event.relative)
		return
	if event is InputEventMouseButton and event.pressed and mode == "play":
		if event.button_index == MOUSE_BUTTON_LEFT:
			player.action()
		elif event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			_cycle_hand(1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var code: Key = event.physical_keycode if event.physical_keycode != 0 else event.keycode
	if code == KEY_F11:
		var win := get_window()
		win.mode = Window.MODE_WINDOWED if win.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		get_viewport().set_input_as_handled()
		return
	match mode:
		"play":
			match code:
				KEY_1:
					if state.inventory.has_item("crowbar"):
						player.equip("crowbar")
					else:
						hud.toast("尚未取得撬棍", 2.0)
				KEY_2, KEY_3:
					player.equip("empty")
				KEY_F:
					player.lamp_on = not player.lamp_on
					player.torch.visible = player.lamp_on
					audio.sound("switch", -14)
				KEY_E:
					use_focused()
				KEY_I, KEY_TAB:
					set_mode("inventory")
				KEY_J:
					active_doc_id = state.documents[-1] if not state.documents.is_empty() else ""
					set_mode("document")
				KEY_ESCAPE:
					persist()
					set_mode("pause")
				_:
					return
		"inventory":
			if code in [KEY_I, KEY_TAB, KEY_ESCAPE]:
				set_mode("play")
			else:
				return
		"document":
			if code in [KEY_J, KEY_ESCAPE, KEY_E]:
				set_mode("play")
			else:
				return
		"tram":
			if code in [KEY_ESCAPE]:
				set_mode("play")
			else:
				return
		"settings":
			if code == KEY_ESCAPE:
				state.save_settings(settings_file)
				set_mode("pause" if has_save and levels.current_level != null else "title")
			else:
				return
		"pause":
			if code in [KEY_ESCAPE, KEY_TAB]:
				set_mode("play")
			else:
				return
		"confirm":
			if code == KEY_ESCAPE:
				set_mode("title")
			else:
				return
		_:
			return
	get_viewport().set_input_as_handled()

func _cycle_hand(step: int) -> void:
	var hands: Array[String] = ["empty"]
	if state.inventory.has_item("crowbar"):
		hands.append("crowbar")
	if hands.size() <= 1:
		return
	var idx := posmod(hands.find(player.status) + step, hands.size())
	player.equip(hands[idx])

func use_focused() -> void:
	if levels.current_level == null:
		return
	var target: Node = levels.current_level.pick_interactable(player.camera.global_position, -player.camera.global_basis.z)
	if target == null:
		return
	if target.has_method("interact"):
		target.interact(self)

func strike() -> void:
	var eye: Vector3 = player.camera.global_position
	var end: Vector3 = eye - player.camera.global_basis.z * 1.85
	var query := PhysicsRayQueryParameters3D.create(eye, end, 1 | 4)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var collider = hit.get("collider")
		if collider != null and collider.has_method("on_crowbar_strike"):
			collider.on_crowbar_strike(self)
		audio.sound("impact", -12, randf_range(0.92, 1.05))

func _physics_process(delta: float) -> void:
	if mode == "boot" or levels.current_level == null:
		return
	var cam := get_viewport().get_camera_3d()
	if cam and levels.current_level.has_method("update_atmosphere"):
		levels.current_level.update_atmosphere(cam.global_position, delta)
	if mode != "play":
		return
	focused_node = levels.current_level.pick_interactable(player.camera.global_position, -player.camera.global_basis.z)
	if levels.current_level.has_method("zone_at"):
		audio.zone = levels.current_level.zone_at(player.global_position)
	if levels.current_level.has_method("get_outdoor_mix"):
		audio.street_mix = levels.current_level.get_outdoor_mix()
	autosave_timer += delta
	if autosave_timer > 15.0 and player.is_on_floor():
		persist()

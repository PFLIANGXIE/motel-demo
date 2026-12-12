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
var active_lock: MechanicalLock
var active_doc_id := ""
var doc_sheet_only := false
var pending_bag_tab := ""
var pending_bag_item := ""
var has_save := false
var closing := false
var save_file := "user://amberfall-v2.json"
var settings_file := "user://settings.json"
var verify_dir := ""
var frames_dir := ""
var autosave_timer := 0.0
var write_warning := false
var held_item := ""
var torch_flicker := 0.0

const PIXEL_PRESETS := [
	{"res": Vector2(480.0, 270.0), "steps": 26.0, "dither": 0.56, "name": "浓重复古 480×270"},
	{"res": Vector2(560.0, 315.0), "steps": 30.0, "dither": 0.52, "name": "标准复古 560×315"},
	{"res": Vector2(640.0, 360.0), "steps": 36.0, "dither": 0.46, "name": "清晰像素 640×360"},
	{"res": Vector2(1280.0, 720.0), "steps": 64.0, "dither": 0.0, "name": "关闭像素化（原生）"},
]
const TORCH_DRAIN_PER_SEC := 100.0 / 540.0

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
		var suite_script: Script = load("res://qa/verify_suite.gd")
		if not suite_script or not suite_script.can_instantiate():
			get_tree().quit(2)
			return
		var suite = suite_script.new()
		add_child(suite)
		suite.call_deferred("start", self, verify_dir, frames_dir)

func _setup_input_actions() -> void:
	var keys := {
		"walk_forward": KEY_W,
		"walk_back": KEY_S,
		"walk_left": KEY_A,
		"walk_right": KEY_D,
		"hurry": KEY_SHIFT,
		"jump": KEY_SPACE,
		"crouch": KEY_CTRL,
		"crouch_toggle": KEY_C,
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
		AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), true)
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
		var idx := clampi(int(state.settings.get("pixel_preset", 1)), 0, PIXEL_PRESETS.size() - 1)
		var p: Dictionary = PIXEL_PRESETS[idx]
		mat.set_shader_parameter("enable_pixel", idx < 3)
		mat.set_shader_parameter("pixel_resolution", p["res"])
		mat.set_shader_parameter("color_steps", p["steps"])
		mat.set_shader_parameter("dither_strength", p["dither"])
	film_layer.visible = true

func set_mode(next: String) -> void:
	if next != "lock":
		active_lock = null
	mode = next
	if frames_dir == "":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if next == "play" else Input.MOUSE_MODE_VISIBLE
	if next in ["title", "confirm"]:
		title_camera.make_current()
	else:
		player.camera.make_current()
	if next != "play":
		focused_node = null
	hud.show_mode(next)

func is_dev_mode() -> bool:
	return state != null and bool(state.settings.get("dev_mode", false))

func toggle_dev_mode() -> void:
	state.settings["dev_mode"] = not is_dev_mode()
	if verify_dir == "" and frames_dir == "":
		state.save_settings(settings_file)
	audio.sound("switch", -18.0, 1.25 if is_dev_mode() else 0.9)
	if is_instance_valid(hud):
		hud.refresh_play_style()
		hud.toast("已切换：开发者模式（完整提示与调试）[F9]" if is_dev_mode() else "已切换：游玩者模式（沉浸无提示）[F9]", 2.4)

func start_new_game() -> void:
	state.reset_new_game("01_motel")
	state.unlock_station("01_motel")
	player.lamp_on = false
	player.torch.visible = false
	held_item = ""
	player.equip("empty", false)
	levels.load_level("01_motel", "default")
	set_mode("play")
	persist()
	if is_dev_mode():
		hud.toast("WASD 移动 · E 交互 · F 手电 · 1-5 快捷栏 · I 携行箱 · J 档案 · F9 切模式 · Esc 暂停", 5.5)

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
	# Former courtyard/upper-wing coordinates may now be inside walls or in mid-air.
	if state.current_level_id == "01_motel" and not data.get("flags", {}).get("motel_expanded", false):
		override_t.clear()
	levels.load_level(state.current_level_id, state.current_spawn_id, override_t)
	var hand_id := str(data.get("hand", "empty"))
	if hand_id == "crowbar" and not state.inventory.has_item("crowbar"):
		hand_id = "empty"
	held_item = ""
	player.equip(hand_id, false)
	player.lamp_on = bool(data.get("lamp", false)) and state.torch_charge > 0.0
	player.torch.visible = player.lamp_on
	set_mode("play")

func travel_to_level(level_id: String, spawn_id := "default", toast_msg := "", delay := 0.0) -> void:
	if mode == "travel" or not levels.has_level(level_id):
		return
	var tram := mode == "tram"
	persist()
	set_mode("travel")
	audio.sound("switch", -12)
	await hud.depart(delay, level_id if tram else "")
	if closing:
		return
	levels.load_level(level_id, spawn_id)
	set_mode("play")
	hud.arrive()
	persist()
	if toast_msg != "":
		hud.toast(toast_msg, 3.6)

## Classic survival-horror closed-door room transit: rapid radial edge blackout -> cross doorway -> reveal room.
func transit_through_door(dest_pos: Vector3, dest_yaw: float, toast_msg := "", pre_delay := 0.0) -> void:
	if mode == "travel":
		return
	set_mode("travel")
	if pre_delay > 0.0:
		var wait := InteractionMotion.motion(self)
		wait.tween_interval(pre_delay)
		await wait.finished
		if closing:
			return
	audio.sound("switch", -15.0, 0.86)
	audio.sound("impact", -15.0, 0.82)
	await hud.door_fade_in(0.21, 0.08)
	if closing:
		return
	player.place(dest_pos, dest_yaw, 0.0)
	if levels.current_level != null:
		var eye: Vector3 = player.camera.global_position
		if levels.current_level.has_method("update_atmosphere"):
			levels.current_level.update_atmosphere(eye, 2.0)
		if levels.current_level.has_method("update_active_lights"):
			levels.current_level.update_active_lights(eye, 0.0, true)
		if levels.current_level.has_method("zone_at"):
			audio.zone = levels.current_level.zone_at(player.global_position)
		if levels.current_level.has_method("get_outdoor_mix"):
			audio.street_mix = levels.current_level.get_outdoor_mix()
	audio.sound("impact", -17.0, 0.68)
	await hud.door_fade_out(0.21)
	if closing:
		return
	set_mode("play")
	if toast_msg != "":
		hud.toast(toast_msg, 2.8)
	persist()

func open_document(doc_id: String, sheet_only := false) -> void:
	active_doc_id = doc_id
	doc_sheet_only = sheet_only
	set_mode("document")

func open_inventory_at(tab_id := "", item_id := "") -> void:
	pending_bag_tab = tab_id
	pending_bag_item = item_id
	set_mode("inventory")

# ---------------------------------------------------------------- items / quickbar

func equip_hand(hand_id: String, audible := true) -> void:
	held_item = ""
	player.equip(hand_id, audible)

func hotbar_select(slot: int) -> void:
	var inv := state.inventory
	if slot < 0 or slot >= InventorySystem.HOTBAR_SIZE:
		return
	var id: String = inv.hotbar[slot]
	if id == "":
		if is_dev_mode():
			hud.toast("快捷栏 [%d] 为空 —— 在携行箱 [I] 中选中物品后按数字键绑定" % (slot + 1), 2.4)
		audio.sound("switch", -22, 0.7)
		hud.flash_hotbar(slot)
		return
	inv.selected_slot = slot
	var def := inv.get_def(id)
	var doc_id := str(def.get("doc_id", ""))
	if doc_id != "":
		hud.flash_hotbar(slot)
		open_document(doc_id, true)
		return
	var hand := str(def.get("hand_id", ""))
	if hand != "":
		if player.status == hand:
			equip_hand("empty")
		else:
			equip_hand(hand)
	elif str(def.get("use", "")) != "" or id == "flashlight":
		use_item(id)
	else:
		if held_item == id:
			held_item = ""
			audio.sound("equip", -20, 0.9)
		else:
			player.equip("empty", false)
			held_item = id
			audio.sound("equip", -18, 1.1)
			if is_dev_mode():
				hud.toast("取出：%s —— 对准目标按 E 使用" % inv.display_name(id), 2.4)
	hud.flash_hotbar(slot)

func use_item(id: String) -> void:
	var inv := state.inventory
	if not inv.has_item(id):
		return
	var def := inv.get_def(id)
	var doc_id := str(def.get("doc_id", ""))
	if doc_id != "":
		open_document(doc_id, true)
		return
	var hand := str(def.get("hand_id", ""))
	if id == "flashlight":
		toggle_torch()
		return
	if hand != "":
		equip_hand("empty" if player.status == hand else hand)
		return
	match str(def.get("use", "")):
		"battery":
			if state.torch_charge >= 99.0:
				hud.toast("手电还有电。" if not is_dev_mode() else "手电电量已满，暂时不需要更换电池。", 2.2)
				return
			inv.remove_item(id, 1)
			state.torch_charge = 100.0
			player.reach_for_target("dry_battery")
			PixelMotion.glint(hud.play_hud.torch_panel, Color(1.2, 2.2, 1.15))
			audio.sound("switch", -12, 1.2)
			hud.toast("换上了新电池。" if not is_dev_mode() else ("换上干电池 —— 手电电量恢复至 100%%（剩余 %d 节）" % inv.count_of(id)), 2.6)
			persist()
		_:
			if is_dev_mode():
				hud.toast("「%s」无法直接使用 —— 对准对应目标按 E 时会自动使用。" % inv.display_name(id), 2.8)
			else:
				hud.toast("眼下派不上用场。", 2.0)

func examine_item(id: String) -> void:
	var inv := state.inventory
	if not inv.has_item(id):
		return
	var first: bool = not bool(inv.examined.get(id, false))
	inv.examined[id] = true
	var def := inv.get_def(id)
	var doc_key := str(def.get("examine_doc", ""))
	if first and doc_key != "" and not state.documents.has(doc_key):
		var doc_title := str(def.get("examine_doc_title", "《%s》背面字迹" % inv.display_name(id)))
		state.collect_document(doc_key, doc_title, str(def.get("source", "")), str(def.get("back", "")), "neat")
		if is_dev_mode():
			hud.toast("检视发现新线索 —— 已记入档案 [J]", 2.8)
	audio.sound("equip", -20, 1.3)
	persist()

func combine_items(a: String, b: String) -> bool:
	var r := state.inventory.combine(a, b)
	if r.is_empty():
		audio.sound("switch", -14, 0.55)
		hud.toast("这两样东西对不上。", 2.2)
		return false
	if held_item == a or held_item == b:
		held_item = ""
	audio.sound("impact", -16, 1.4)
	hud.toast(str(r.get("msg", "组合成功。")), 3.4)
	persist()
	return true

func toggle_torch() -> void:
	if not state.inventory.has_item("flashlight"):
		return
	if not player.lamp_on and state.torch_charge <= 0.0:
		audio.sound("switch", -16, 0.6)
		hud.toast("电池耗尽了。" if not is_dev_mode() else "手电没电了 —— 打开携行箱〔补给〕使用干电池。", 2.8)
		return
	player.lamp_on = not player.lamp_on
	player.switch_lamp()
	audio.sound("switch", -14)
	if is_instance_valid(hud):
		hud.wake_hotbar()

func _update_torch(delta: float) -> void:
	if not player.lamp_on:
		return
	state.torch_charge = maxf(0.0, state.torch_charge - delta * TORCH_DRAIN_PER_SEC)
	var c := state.torch_charge
	var energy := 2.35 * (0.38 + 0.62 * clampf(c / 30.0, 0.0, 1.0))
	if c < 15.0:
		torch_flicker -= delta
		if torch_flicker <= 0.0:
			torch_flicker = randf_range(0.05, 0.9 * maxf(0.15, c / 15.0))
			if randf() < 0.35:
				energy *= 0.25
	player.torch.light_energy = energy
	if c <= 0.0:
		player.lamp_on = false
		player.torch.visible = false
		audio.sound("switch", -14, 0.55)
		hud.toast("手电闪了两下，灭了。" if not is_dev_mode() else "手电闪了两下，熄灭了。需要更换干电池。", 3.0)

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
		if mode in ["play", "pause", "inventory", "document", "tram", "settings", "lock", "travel"]:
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
	if code == KEY_F9:
		toggle_dev_mode()
		get_viewport().set_input_as_handled()
		return
	match mode:
		"play":
			match code:
				KEY_1, KEY_2, KEY_3, KEY_4, KEY_5:
					hotbar_select(int(code - KEY_1))
				KEY_F:
					toggle_torch()
				KEY_E:
					use_focused()
				KEY_I, KEY_TAB:
					open_inventory_at("items")
				KEY_J:
					active_doc_id = state.documents[-1] if not state.documents.is_empty() else ""
					open_inventory_at("docs")
				KEY_ESCAPE:
					persist()
					set_mode("pause")
				_:
					return
		"inventory":
			if code == KEY_ESCAPE:
				if not hud.inventory_cancel():
					set_mode("play")
			elif code in [KEY_I, KEY_TAB]:
				if is_instance_valid(hud.backpack_view) and hud.backpack_view.active_page == "docs":
					hud.backpack_view.active_page = "items"
					hud.backpack_view._render()
				elif not hud.inventory_cancel():
					set_mode("play")
			elif code == KEY_J:
				if is_instance_valid(hud.backpack_view) and hud.backpack_view.active_page == "items":
					hud.backpack_view.active_page = "docs"
					hud.backpack_view.combine_source = ""
					hud.backpack_view._render()
				else:
					set_mode("play")
			elif not hud.handle_inventory_key(code):
				return
		"document":
			if code in [KEY_ESCAPE, KEY_E]:
				set_mode("play")
			elif code == KEY_J:
				if active_doc_id != "":
					open_inventory_at("docs", InventorySystem.note_item_id(active_doc_id))
				else:
					open_inventory_at("docs")
			elif code in [KEY_I, KEY_TAB]:
				open_inventory_at("items")
			elif code >= KEY_1 and code <= KEY_5:
				var slot := int(code - KEY_1)
				var hid: String = state.inventory.hotbar[slot]
				var hdoc := str(state.inventory.get_def(hid).get("doc_id", "")) if hid != "" else ""
				if hdoc != "" and hdoc != active_doc_id:
					open_document(hdoc, true)
				else:
					set_mode("play")
			elif not hud.handle_document_key(code):
				return
		"lock":
			hud.lock_view.handle_key(code)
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
	# Wheel cycles: empty hand + every quickbar slot holding an equippable tool.
	var hands: Array[String] = ["empty"]
	for id in state.inventory.hotbar:
		var h := str(state.inventory.get_def(id).get("hand_id", "")) if id != "" else ""
		if h != "" and not hands.has(h):
			hands.append(h)
	if hands.size() <= 1:
		return
	var idx := posmod(hands.find(player.status) + step, hands.size())
	equip_hand(hands[idx])

func use_focused() -> void:
	if mode != "play" or levels.current_level == null:
		return
	var target: Node = levels.current_level.pick_interactable(player.camera.global_position, -player.camera.global_basis.z)
	if target == null:
		return
	if target.has_method("interact"):
		var item := ""
		if "required_item" in target and state.inventory.has_item(target.required_item) and not state.is_door_unlocked(target.uid):
			item = target.required_item
		player.reach_for_target(item)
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
	if cam:
		if levels.current_level.has_method("update_atmosphere"):
			levels.current_level.update_atmosphere(cam.global_position, delta)
		if levels.current_level.has_method("update_active_lights"):
			levels.current_level.update_active_lights(cam.global_position, delta)
	if mode != "play":
		return
	_update_torch(delta)
	focused_node = levels.current_level.pick_interactable(player.camera.global_position, -player.camera.global_basis.z)
	if levels.current_level.has_method("zone_at"):
		audio.zone = levels.current_level.zone_at(player.global_position)
	if levels.current_level.has_method("get_outdoor_mix"):
		audio.street_mix = levels.current_level.get_outdoor_mix()
	autosave_timer += delta
	if autosave_timer > 15.0 and player.is_on_floor():
		persist()

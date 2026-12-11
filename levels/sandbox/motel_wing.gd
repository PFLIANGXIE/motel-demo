extends BaseLevel

func construct() -> void:
	setup_sky("212629", "5e6563", "515856", 0.34)
	palette["office_paint"] = SurfacePalette.make_room_paint(palette, "8b8274", 0.0, 3.4, Vector4(-8.0, -2.0, -5.0, 3.0), 0.24)

	add_spawn("default", Vector3(0.0, 0.05, 5.2), 0.0, 0.02)
	add_spawn("from_town", Vector3(4.5, 0.05, -5.6), PI, 0.0)
	add_spawn("tram_arrival", Vector3(-6.2, 0.05, -6.2), -PI * 0.35, 0.0)

	# Forecourt wet asphalt & highway bounds
	floor_slab(-9.0, 9.0, -8.5, 8.5, 0.0, "wet_asphalt")
	wall("z", 8.5, -9.0, 9.0, 0.0, 3.2, "brick", "cement", 0.6)
	wall("x", 9.0, -8.5, 8.5, 0.0, 4.4, "brick", "cement", 0.7)
	wall("x", -9.0, -8.5, 8.5, 0.0, 4.4, "brick", "cement", 0.7)
	wall("z", -8.5, -9.0, 3.0, 0.0, 4.2, "brick", "cement", 0.7)
	wall("z", -8.5, 6.2, 9.0, 0.0, 4.2, "brick", "cement", 0.7)

	# Motel Front Desk Office (West wing: x -8.5..-2.2, z -3.5..3.5)
	floor_slab(-8.5, -2.2, -3.5, 3.5, 0.02, "motel_carpet")
	floor_slab(-8.6, -2.0, -3.6, 3.6, 3.4, "slats")
	wall("z", -3.5, -8.5, -2.2, 0.0, 3.4, "office_paint", "motel_wood", 1.1)
	wall("z", 3.5, -8.5, -2.2, 0.0, 3.4, "office_paint", "motel_wood", 1.1)
	wall("x", -2.2, -3.5, -1.1, 0.0, 3.4, "cladding", "motel_wood", 1.1)
	wall("x", -2.2, 1.1, 3.5, 0.0, 3.4, "cladding", "motel_wood", 1.1)
	wall("x", -2.2, -1.1, 1.1, 2.45, 3.4, "cladding")

	# Red flickering Motel Neon Sign above office awning
	box(Vector3(-1.95, 2.55, 0.0), Vector3(0.85, 0.14, 7.2), "rust_iron")
	box(Vector3(-1.55, 3.15, 0.0), Vector3(0.14, 0.58, 3.8), "coal")
	box(Vector3(-1.46, 3.15, 0.0), Vector3(0.06, 0.36, 3.3), "neon_red")
	light(Vector3(-0.7, 3.15, 0.0), Color("ff5c42"), 2.1, 8.5)

	# Reception desk & warm interior lamp
	box(Vector3(-5.8, 0.54, 0.0), Vector3(0.95, 1.08, 3.8), "motel_wood", true)
	box(Vector3(-5.8, 1.10, 0.0), Vector3(1.10, 0.08, 3.95), "cream")
	strip(Vector3(-5.2, 3.22, 0.0), Color("ffd296"), 7.5, false)

	# Document: Motel Ledger on desk
	var ledger := DocumentProp.new()
	ledger.uid = "doc_motel_ledger"
	ledger.doc_id = "motel_ledger"
	ledger.doc_title = "苍白松旅馆登记簿（1988年10月）"
	ledger.doc_meta = "苍白松汽车旅馆 · 前台"
	ledger.doc_body = "【十月十七日 · 庆功秋夜前夕】\n\n201 室 · 汉森夫妇 —— 品相：良 / 情绪稳定 / 建议保留至终期。\n202 室 · 老柯林（矿井司泵）—— 品相：衰败初期 / 咳血 / 移交三号洗煤厂修补。\n204 室 · 编号 #07 异议者 —— 拒绝签字、试图撬开道闸。\n批注（你的字迹）：「已用深矿黑琥珀封死 204 室门缝。切勿开启，直至热融清理。」"
	ledger.prompt_text = "翻阅《苍白松旅馆登记簿》"
	ledger.position = Vector3(-5.55, 1.18, 0.85)
	add_child(ledger)
	box(Vector3.ZERO, Vector3(0.42, 0.05, 0.58), "oxide", false, ledger)
	box(Vector3(0.0, 0.03, 0.0), Vector3(0.36, 0.02, 0.50), "paper", false, ledger)
	ledger.bind_to(self)

	# Pickup: Industrial Crowbar leaning by office counter
	var bar := PickupItem.new()
	bar.uid = "pickup_motel_crowbar"
	bar.item_id = "crowbar"
	bar.auto_equip = true
	bar.toast_override = "已取得：工业撬棍（按 1 装备，左键挥击）"
	bar.position = Vector3(-5.15, 0.52, -1.55)
	add_child(bar)
	tube(Vector3(0.0, -0.45, 0.0), Vector3(0.08, 0.45, 0.0), 0.028, 0.028, "rust_iron", bar, 6)
	tube(Vector3(0.08, 0.45, 0.0), Vector3(0.18, 0.36, 0.0), 0.026, 0.015, "black_amber", bar, 6)
	bar.sync_state(game)
	bar.bind_to(self)

	# Pickup: Motel Highway Gate Key on desk key hook
	var key_pick := PickupItem.new()
	key_pick.uid = "pickup_motel_gate_key"
	key_pick.item_id = "motel_gate_key"
	key_pick.position = Vector3(-5.55, 1.18, -0.55)
	add_child(key_pick)
	box(Vector3.ZERO, Vector3(0.18, 0.03, 0.09), "brass", false, key_pick)
	cylinder(Vector3(-0.07, 0.02, 0.0), 0.04, 0.02, "brass", key_pick, 10)
	key_pick.sync_state(game)
	key_pick.bind_to(self)

	# Room 204 (East wing: x 3.2..8.6, z -2.5..3.5) — Sealed with pulsing Black Amber!
	floor_slab(3.2, 8.6, -2.5, 3.5, 0.02, "timber")
	floor_slab(3.1, 8.7, -2.6, 3.6, 3.4, "slats")
	wall("z", -2.5, 3.2, 8.6, 0.0, 3.4, "plaster_dusk", "motel_wood", 1.0)
	wall("z", 3.5, 3.2, 8.6, 0.0, 3.4, "plaster_dusk", "motel_wood", 1.0)
	wall("x", 3.2, -2.5, -0.75, 0.0, 3.4, "brick", "cement", 0.8)
	wall("x", 3.2, 0.75, 3.5, 0.0, 3.4, "brick", "cement", 0.8)
	wall("x", 3.2, -0.75, 0.75, 2.35, 3.4, "brick")
	light(Vector3(6.2, 2.6, 0.5), Color("ffaa47"), 1.6, 6.2)

	# Room 204 Door + Black Amber Seal (Backtracking target!)
	var door_body := StaticBody3D.new()
	door_body.collision_layer = 1
	door_body.position = Vector3(3.2, 0.0, 0.0)
	add_child(door_body)
	box(Vector3(0.0, 1.18, 0.0), Vector3(0.14, 2.36, 1.50), "motel_wood", false, door_body)
	collision(Vector3(0.0, 1.18, 0.0), Vector3(0.24, 2.36, 1.52), Vector3.ZERO, door_body)

	var amber_seal := Node3D.new()
	amber_seal.position = Vector3(3.04, 1.15, 0.0)
	add_child(amber_seal)
	box(Vector3.ZERO, Vector3(0.22, 2.15, 1.56), "black_amber", false, amber_seal)
	oval(Vector3(-0.08, -0.45, 0.42), Vector3(0.26, 0.65, 0.58), "black_amber", amber_seal)
	oval(Vector3(-0.06, 0.55, -0.38), Vector3(0.24, 0.72, 0.64), "black_amber", amber_seal)
	light(Vector3(2.45, 1.25, 0.0), Color("f59833"), 1.35, 4.6)

	var door204 := LockedDoor.new()
	door204.uid = "door_motel_204_amber"
	door204.required_item = "amber_solvent"
	door204.prompt_text = "检查 204 室黑琥珀封层"
	door204.locked_hint = "门缝被厚重的黑琥珀彻底封死，普通撬棍无法撼动。（需后期带回：工业热融溶剂）"
	door204.unlock_toast = "热融溶剂嘶嘶作响，黑琥珀封层崩裂溶解——204 室打开了。"
	door204.unlock_flag = "motel_204_melted"
	door204.open_offset = Vector3(0.55, 0.0, 1.15)
	door204.open_rotation_y = PI * 0.45
	door204.position = Vector3(2.85, 1.25, 0.0)
	add_child(door204)
	door204.configure_body(door_body, amber_seal)
	door204.sync_state(game)
	door204.bind_to(self)

	# Inside Room 204: Truth Evidence #1 (Oath & Dissident Tape)
	box(Vector3(6.6, 0.42, 0.4), Vector3(1.1, 0.84, 1.8), "motel_wood", true)
	var tape := PickupItem.new()
	tape.uid = "pickup_oath_tape"
	tape.item_id = "oath_tape"
	tape.set_flag_on_pickup = "truth_evidence_oath"
	tape.toast_override = "回收关键证物：《维护员誓词与异议录音》（1/3）"
	tape.position = Vector3(6.35, 0.90, 0.4)
	add_child(tape)
	box(Vector3.ZERO, Vector3(0.32, 0.09, 0.22), "coal", false, tape)
	box(Vector3(0.0, 0.05, 0.0), Vector3(0.24, 0.02, 0.14), "neon_amber", false, tape)
	tape.sync_state(game)
	tape.bind_to(self)

	# Highway Gate Portal to Town Square (North-East: x 4.6, z -8.2)
	for x in [3.0, 6.2]:
		tube(Vector3(x, 0.0, -8.3), Vector3(x, 3.0, -8.3), 0.11, 0.11, "rust_iron")
	rod(Vector3(3.0, 1.25, -8.3), Vector3(6.2, 1.25, -8.3), 0.09, "oxide")
	light(Vector3(4.6, 2.9, -7.8), Color("d5e2df"), 1.7, 7.2)

	var gate_portal := LevelPortal.new()
	gate_portal.uid = "portal_motel_highway_gate"
	gate_portal.required_item = "motel_gate_key"
	gate_portal.prompt_text = "开启公路道闸，前往锈铁老街"
	gate_portal.locked_hint = "公路道闸挂着重锁，铭牌写着「GATE-01」。"
	gate_portal.target_level = "sandbox_town"
	gate_portal.target_spawn = "from_motel"
	gate_portal.travel_toast = "已穿过雾区公路道闸，进入锈铁老街。"
	gate_portal.position = Vector3(4.6, 1.25, -7.9)
	add_child(gate_portal)
	gate_portal.bind_to(self)

	# Mine-Rail Tram Stop at Motel (North-West: x -6.2, z -7.8)
	box(Vector3(-6.2, 0.22, -7.8), Vector3(3.8, 0.44, 2.0), "cement", true)
	box(Vector3(-6.2, 1.35, -8.25), Vector3(1.1, 1.6, 0.35), "steel")
	box(Vector3(-6.2, 1.75, -8.06), Vector3(0.75, 0.26, 0.06), "neon_amber")
	var tram_stop := LevelPortal.new()
	tram_stop.uid = "tram_motel_stop"
	tram_stop.is_tram_station = true
	tram_stop.station_id = "sandbox_motel"
	tram_stop.required_flag = "tram_powered"
	tram_stop.prompt_text = "呼叫矿轨电车"
	tram_stop.locked_hint = "矿轨电车控制柱没有通电，需要在老街变电所合闸。"
	tram_stop.position = Vector3(-6.2, 1.35, -7.8)
	add_child(tram_stop)
	tram_stop.bind_to(self)

	# Atmosphere: rain & drifting mist banks
	add_rain(Vector3(0.5, 7.2, 0.0), Vector3(7.5, 0.1, 8.0), 260)
	add_mist_plane(Vector3(0.5, 1.4, -7.2), Vector2(14.0, 3.6), 0.32, 1.7)
	add_mist_plane(Vector3(0.5, 1.1, 3.2), Vector2(12.0, 2.4), 0.22, 4.1)

func get_title_camera_transform() -> Dictionary:
	return {"pos": Vector3(-0.6, 2.0, 6.4), "look_at": Vector3(0.8, 1.5, -2.5), "fov": 70.0}

func get_audio_profile() -> Dictionary:
	return {
		"rain_db": -13.0,
		"shelter_db": -22.0,
		"air_db": -25.0,
		"emitters": [
			{"id": "amber_hum", "clip": "motor", "pos": Vector3(3.0, 1.2, 0.0), "reach": 6.5, "unit": 1.6, "db": -16.0},
		],
	}

func zone_at(p: Vector3) -> String:
	if p.x < -2.2 and p.z > -3.5 and p.z < 3.5:
		return "苍白松旅馆 · 前台"
	if p.x > 3.2 and p.z > -2.5 and p.z < 3.5:
		return "苍白松旅馆 · 204 室"
	if p.x < -3.5 and p.z < -6.2:
		return "矿轨电车站台"
	return "雾中公路 · 苍白松前院"

func update_atmosphere(cam_pos: Vector3, delta: float) -> void:
	var indoor := (cam_pos.x < -2.3 and absf(cam_pos.z) < 3.5) or (cam_pos.x > 3.2 and cam_pos.z > -2.5 and cam_pos.z < 3.5)
	var target := 0.05 if indoor else 0.95
	outdoor_mix = lerpf(outdoor_mix, target, 1.0 - exp(-delta * 4.0))
	air.fog_density = lerpf(0.16, 0.78, outdoor_mix)
	air.ambient_light_energy = lerpf(0.20, 0.34, outdoor_mix)

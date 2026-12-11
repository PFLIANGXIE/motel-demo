extends BaseLevel
## Chapter 2: Rust-Belt Fog Alley + Crimson Darkroom + Pitch-Black Red-Beacon B1 Underground Mine-Rail Tunnel

var stalker: SpecimenStalker = null
var red_beacon: OmniLight3D = null
var beacon_clock := 0.0

func construct() -> void:
	setup_sky("14181d", "474f52", "3b4346", 0.34)
	air.ambient_light_color = Color("707679")
	air.ambient_light_energy = 0.045

	var wet_mat := palette["wet_asphalt"] as ShaderMaterial
	wet_mat.set_shader_parameter("lamp_a", Vector3(-4.2, 2.2, 5.5))
	wet_mat.set_shader_parameter("lamp_a_color", Vector3(0.78, 0.14, 0.12))
	wet_mat.set_shader_parameter("lamp_b", Vector3(0.0, 2.9, 1.5))
	wet_mat.set_shader_parameter("lamp_b_color", Vector3(0.75, 0.10, 0.08))
	wet_mat.set_shader_parameter("lamp_c", Vector3(6.0, 4.4, 6.2))
	wet_mat.set_shader_parameter("lamp_c_color", Vector3(0.55, 0.32, 0.10))

	add_spawn("default", Vector3(0.0, 0.05, 9.2), 0.0, 0.0)
	add_spawn("from_motel", Vector3(0.0, 0.05, 9.2), 0.0, 0.0)
	add_spawn("tram_arrival", Vector3(-3.2, 0.05, -5.8), -PI * 0.5, 0.0)

	_build_south_fog_alley_and_darkroom()
	_build_b1_underground_red_tunnel()
	_spawn_stalker()

	# Rain strictly outside in the south fog alley (z: 2.5..10.5)
	add_rain(Vector3(2.4, 8.2, 6.5), Vector3(6.4, 0.1, 3.8), 180)
	add_mist_plane(Vector3(0.0, 1.5, 11.4), Vector2(18.0, 4.0), 0.38, 2.2)

func _build_south_fog_alley_and_darkroom() -> void:
	# South outdoor entry alley (x: -10.5..10.5, z: 2.2..10.8)
	floor_slab(-10.8, 10.8, 2.2, 10.8, 0.0, "wet_asphalt")
	wall("x", -10.6, 2.2, 10.8, 0.0, 6.8, "brick", "cement", 0.9)
	wall("x", 10.6, 2.2, 10.8, 0.0, 6.8, "brick", "cement", 0.9)
	wall("z", 10.6, -10.6, -2.0, 0.0, 4.2, "brick", "cement", 0.8)
	wall("z", 10.6, 2.0, 10.6, 0.0, 4.2, "brick", "cement", 0.8)

	# Sodium streetlamp on east wall
	tube(Vector3(9.8, 0.0, 6.4), Vector3(9.8, 4.8, 6.4), 0.08, 0.06, "rust_iron")
	rod(Vector3(9.8, 4.75, 6.4), Vector3(8.2, 4.65, 6.4), 0.07, "rust_iron")
	box(Vector3(8.1, 4.55, 6.4), Vector3(0.46, 0.14, 0.28), "neon_amber")
	spot_light(Vector3(8.1, 4.40, 6.4), Vector3(4.5, 0.0, 6.4), Color("ffb05c"), 3.6, 9.5, 52.0, true)

	# South return gate to Motel
	for x in [-2.0, 2.0]:
		tube(Vector3(x, 0.0, 10.5), Vector3(x, 3.2, 10.5), 0.11, 0.11, "rust_iron")
	var foot_back := LevelPortal.new()
	foot_back.uid = "portal_town_to_motel"
	foot_back.prompt_text = "沿雾中公路返回苍白松汽车旅馆"
	foot_back.target_level = "01_motel"
	foot_back.target_spawn = "from_town"
	foot_back.travel_toast = "已沿雾中公路返回苍白松汽车旅馆。"
	foot_back.position = Vector3(0.0, 1.25, 10.2)
	add_child(foot_back)
	foot_back.bind_to(self)

	# === CRIMSON DARKROOM (x: -10.5..-4.5, z: 2.5..9.2) ===
	floor_slab(-10.5, -4.5, 2.5, 9.2, 0.02, "dark_tile")
	floor_slab(-10.6, -4.4, 2.4, 9.3, 3.3, "dark_concrete")
	wall("z", 2.5, -10.5, -4.5, 0.0, 3.3, "red_wallpaper", "trim", 0.85)
	wall("z", 9.2, -10.5, -4.5, 0.0, 3.3, "red_wallpaper", "trim", 0.85)
	wall("x", -4.5, 2.5, 3.6, 0.0, 3.3, "brick", "cement", 0.8)
	wall("x", -4.5, 3.6, 5.2, 2.40, 3.3, "brick")
	wall("x", -4.5, 5.2, 9.2, 0.0, 1.05, "brick", "cement", 0.8)
	wall("x", -4.5, 5.2, 9.2, 2.50, 3.3, "brick")
	box(Vector3(-4.5, 1.78, 7.2), Vector3(0.06, 1.44, 3.8), "glass")

	# Deep blood-red darkroom safelight
	box(Vector3(-7.4, 3.08, 6.0), Vector3(0.55, 0.16, 0.24), "neon_red")
	light(Vector3(-7.4, 2.60, 6.0), Color("ff241a"), 2.8, 8.2)
	light(Vector3(-3.6, 1.75, 7.0), Color("e0241a"), 1.35, 5.0)

	# Developing sink & Black Amber emulsion trays
	box(Vector3(-9.6, 0.48, 6.2), Vector3(1.15, 0.96, 4.2), "steel", true)
	for z_t in [4.8, 6.2, 7.6]:
		box(Vector3(-9.5, 1.00, z_t), Vector3(0.76, 0.10, 0.95), "coal")
		box(Vector3(-9.5, 1.04, z_t), Vector3(0.68, 0.04, 0.86), "black_amber" if z_t == 6.2 else "glass")
	rod(Vector3(-8.4, 2.55, 3.6), Vector3(-6.0, 2.55, 8.0), 0.024, "steel")
	for i in 5:
		var t := (i + 0.5) / 5.0
		box(Vector3(lerpf(-8.4, -6.0, t), 2.20, lerpf(3.6, 8.0, t)), Vector3(0.03, 0.62, 0.22), "paper")

	var memo := DocumentProp.new()
	memo.uid = "doc_darkroom_memo"
	memo.doc_id = "darkroom_memo"
	memo.doc_title = "照相馆修片与裁切指令"
	memo.doc_meta = "第2章 · 血红暗房"
	memo.doc_body = "【视觉归档组内部便笺】\n\n庆功夜合影底片全部重洗：把后排哭泣的家属与矿井坍塌纪念碑全部裁掉，用黑琥珀乳剂补绘笑脸。镇民在镜框里看见的必须是「毫无遗憾的 1988 年秋」。\n\n注：剪断储油井铁链用的矿区液压钳放在暗房工作台上。"
	memo.prompt_text = "查看《照相馆修片与裁切指令》"
	memo.position = Vector3(-9.3, 1.08, 4.8)
	add_child(memo)
	box(Vector3.ZERO, Vector3(0.30, 0.02, 0.40), "paper", false, memo)
	memo.bind_to(self)

	box(Vector3(-6.8, 0.44, 8.3), Vector3(1.8, 0.88, 0.85), "timber", true)
	var cutters := PickupItem.new()
	cutters.uid = "pickup_bolt_cutters"
	cutters.item_id = "bolt_cutters"
	cutters.toast_override = "已取得：矿区液压钳（可返回苍白松加油站剪开地下储油井铁链）"
	cutters.position = Vector3(-6.8, 0.94, 8.3)
	add_child(cutters)
	rod(Vector3(-0.32, 0.0, -0.08), Vector3(0.24, 0.0, 0.06), 0.045, "red", cutters)
	rod(Vector3(-0.32, 0.0, 0.08), Vector3(0.24, 0.0, -0.06), 0.045, "red", cutters)
	box(Vector3(0.28, 0.0, 0.0), Vector3(0.18, 0.05, 0.14), "steel", false, cutters)
	cutters.sync_state(game)
	cutters.bind_to(self)

func _build_b1_underground_red_tunnel() -> void:
	# === PITCH-BLACK RED-BEACON B1 UNDERGROUND TRANSIT & SUBSTATION (x: -10.6..10.6, z: -13.0..2.2, y: 0..3.6) ===
	# Inspired by B1 NORTH pitch-black underground garage lit by piercing crimson emergency lamps!
	floor_slab(-10.8, 10.8, -13.2, 2.2, 0.0, "dark_tile")
	floor_slab(-10.8, 10.8, -13.2, 2.4, 3.65, "dark_concrete")
	wall("x", -10.6, -13.2, 2.2, 0.0, 3.65, "dark_concrete", "trim", 0.9)
	wall("x", 10.6, -13.2, 2.2, 0.0, 3.65, "dark_concrete", "trim", 0.9)
	wall("z", -13.2, -10.6, 10.6, 0.0, 3.65, "dark_concrete", "trim", 0.9)
	# Entry bulkhead wall at z = 2.2 with wide central tunnel portal (x: -2.4..2.4)
	wall("z", 2.2, -10.6, -2.4, 0.0, 3.65, "dark_concrete", "cement", 0.9)
	wall("z", 2.2, 2.4, 10.6, 0.0, 3.65, "dark_concrete", "cement", 0.9)
	wall("z", 2.2, -2.4, 2.4, 2.75, 3.65, "dark_concrete")

	# Heavy industrial concrete columns, overhead structural ribs & ceiling conduits
	for z_rib in [-10.0, -6.0, -2.0, 1.0]:
		box(Vector3(0.0, 3.45, z_rib), Vector3(21.0, 0.36, 0.42), "dark_concrete")
	for x_pipe in [-3.4, -2.9, 2.9, 3.4]:
		tube(Vector3(x_pipe, 3.22, -13.0), Vector3(x_pipe, 3.22, 2.1), 0.11, 0.11, "steel")
	for x_col in [-2.6, 2.6]:
		for z_col in [-9.8, -2.2]:
			box(Vector3(x_col, 1.82, z_col), Vector3(0.55, 3.65, 0.55), "dark_concrete", true)

	# Hanging overhead directional signboard ("B1 NORTH" vibe)
	for x_s in [-1.0, 1.0]:
		tube(Vector3(x_s, 3.6, 0.4), Vector3(x_s, 2.75, 0.4), 0.025, 0.025, "steel")
	box(Vector3(0.0, 2.65, 0.4), Vector3(2.8, 0.42, 0.09), "coal")
	box(Vector3(0.0, 2.65, 0.46), Vector3(2.4, 0.10, 0.03), "bone")

	# Piercing Blood-Red Emergency Beacons down the center spine!
	box(Vector3(0.0, 3.30, -3.5), Vector3(0.28, 0.24, 0.28), "neon_red")
	red_beacon = light(Vector3(0.0, 2.95, -3.5), Color("ff1e14"), 3.2, 11.5)
	box(Vector3(0.0, 3.30, -10.8), Vector3(0.28, 0.24, 0.28), "neon_red")
	light(Vector3(0.0, 2.95, -10.8), Color("ff1e14"), 2.6, 10.5)
	# Subtle occult ritual circle painted in center of B1 floor
	PropsKit.ritual_seal_decal(self, Vector3(0.0, 0.02, -6.2), 2.8, false)

	# === WEST B1: MINE-RAIL TRAM CAR & PLATFORM ===
	box(Vector3(-5.0, 0.20, -5.8), Vector3(2.4, 0.40, 7.6), "cement", true)
	PropsKit.mine_tram_car(self, Vector3(-7.4, 0.0, -5.8), 0.0)
	light(Vector3(-4.8, 2.85, -5.8), Color("ffb052"), 1.65, 6.8)

	var tram_portal := LevelPortal.new()
	tram_portal.uid = "tram_town_station"
	tram_portal.is_tram_station = true
	tram_portal.station_id = "02_town"
	tram_portal.required_flag = "tram_powered"
	tram_portal.prompt_text = "登上矿轨电车（跨图往返）"
	tram_portal.locked_hint = "矿轨电车尚未通电，请先到东侧变电所合上总闸。"
	tram_portal.position = Vector3(-5.2, 1.35, -5.8)
	add_child(tram_portal)
	tram_portal.bind_to(self)

	# === EAST B1: SUBSTATION BREAKER & AMBER SOLVENT ===
	box(Vector3(9.4, 1.2, -9.2), Vector3(1.6, 2.4, 2.0), "steel", true)
	PropsKit.amber_cluster(self, Vector3(9.5, 1.1, -2.1), Vector3(1.1, 1.5, 1.0), null, true)

	box(Vector3(10.05, 1.40, -5.2), Vector3(0.45, 1.80, 1.40), "steel", true)
	var ind := box(Vector3(9.80, 1.92, -5.2), Vector3(0.08, 0.22, 0.36), "neon_red")
	var breaker := Mechanism.new()
	breaker.uid = "mech_town_tram_breaker"
	breaker.flag_key = "tram_powered"
	breaker.active_prompt = "合上地下变电所总闸（恢复矿轨电车供电）"
	breaker.done_prompt = "全镇矿轨供电已恢复"
	breaker.activate_toast = "变电所总闸合上——矿轨电车通电，可随时折返苍白松汽车旅馆！"
	breaker.indicator_mesh = ind
	breaker.active_material = palette["neon_amber"]
	breaker.inactive_material = palette["neon_red"]
	breaker.position = Vector3(9.65, 1.40, -5.2)
	add_child(breaker)
	breaker.activated.connect(func(g):
		g.state.unlock_station("01_motel")
		g.state.unlock_station("02_town")
	)
	breaker.sync_state(game)
	breaker.bind_to(self)

	box(Vector3(7.4, 0.46, -10.4), Vector3(1.6, 0.92, 1.0), "timber", true)
	light(Vector3(7.4, 2.2, -10.4), Color("ffaa42"), 1.3, 4.8)
	var solvent := PickupItem.new()
	solvent.uid = "pickup_amber_solvent"
	solvent.item_id = "amber_solvent"
	solvent.toast_override = "已取得：工业热融溶剂（可折返苍白松 2F 融开 204 室黑琥珀封门）"
	solvent.position = Vector3(7.4, 1.08, -10.4)
	add_child(solvent)
	cylinder(Vector3.ZERO, 0.14, 0.34, "oxide", solvent, 12)
	cylinder(Vector3(0.0, 0.20, 0.0), 0.05, 0.08, "brass", solvent, 10)
	box(Vector3(0.0, 0.02, 0.14), Vector3(0.14, 0.12, 0.02), "neon_amber", false, solvent)
	solvent.sync_state(game)
	solvent.bind_to(self)

	var notice := DocumentProp.new()
	notice.uid = "doc_mining_notice"
	notice.doc_id = "mining_notice"
	notice.doc_title = "黑珀镇矿务局紧急通告"
	notice.doc_meta = "第2章 · B1 地下变电所"
	notice.doc_body = "【致全体留守镇民与维护班组】\n\n外界矿价崩盘与大裁员已不可逆转，但黑珀镇不会死去。\n凡自愿签署《秋祭永驻协议》者，均由三号洗煤厂统一注浆封存。\n若发现任何试图拆解封层、散发悲观言论之次品，维护员有权立即以铁器镇压并送回深井。"
	notice.prompt_text = "阅读《黑珀镇矿务局紧急通告》"
	notice.position = Vector3(10.35, 1.55, 0.2)
	add_child(notice)
	box(Vector3.ZERO, Vector3(0.04, 0.56, 0.42), "paper", false, notice)
	notice.bind_to(self)

func _spawn_stalker() -> void:
	stalker = SpecimenStalker.new()
	add_child(stalker)
	stalker.global_position = Vector3(1.2, 0.05, -6.6)
	stalker.setup(game, palette, [
		Vector3(0.2, 0.05, -7.8),
		Vector3(6.8, 0.05, -7.2),
		Vector3(5.2, 0.05, -2.8),
	])

func get_audio_profile() -> Dictionary:
	return {
		"rain_db": -14.0,
		"shelter_db": -22.0,
		"air_db": -22.0,
		"emitters": [
			{"id": "substation_hum", "clip": "motor", "pos": Vector3(9.6, 1.4, -5.2), "reach": 9.0, "unit": 2.2, "db": -14.0},
			{"id": "darkroom_static", "clip": "static", "pos": Vector3(-7.4, 1.6, 6.0), "reach": 6.5, "unit": 1.6, "db": -18.5},
		],
	}

func zone_at(p: Vector3) -> String:
	if p.z > 2.2:
		if p.x < -4.5:
			return "锈铁老街 · 血红暗房"
		return "锈铁老街 · 雾中入口巷"
	if p.x < -3.5:
		return "B1 地下矿轨 · 电车站台"
	if p.x > 4.5:
		return "B1 地下矿轨 · 变电所"
	return "B1 地下矿轨 · 红色警戒通道"

func update_atmosphere(cam_pos: Vector3, delta: float) -> void:
	beacon_clock += delta
	if is_instance_valid(red_beacon):
		red_beacon.light_energy = 2.6 + 0.9 * sin(beacon_clock * 3.8)
	var is_outdoor := cam_pos.z > 2.3 and cam_pos.x > -4.4
	outdoor_mix = lerpf(outdoor_mix, 0.95 if is_outdoor else 0.02, 1.0 - exp(-delta * 4.5))
	air.fog_light_color = Color("12090a").lerp(Color("3c4547"), outdoor_mix)
	air.fog_density = lerpf(0.32, 0.76, outdoor_mix)
	air.fog_depth_begin = lerpf(2.5, 3.2, outdoor_mix)
	air.fog_depth_end = lerpf(18.0, 26.0, outdoor_mix)
	air.ambient_light_energy = lerpf(0.032, 0.22, outdoor_mix)

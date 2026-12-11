extends BaseLevel
## Chapter 2 Entry Slice: Rust-Belt Fog Street, Crimson Darkroom, Mine-Rail Tram & Substation

var stalker: SpecimenStalker = null

func construct() -> void:
	setup_sky("191e23", "50585a", "434c4e", 0.42)
	palette["darkroom_paint"] = SurfacePalette.make_room_paint(palette, "664444", 0.0, 3.4, Vector4(-10.5, -4.5, 0.5, 7.5), 0.30)

	var wet_mat := palette["wet_asphalt"] as ShaderMaterial
	wet_mat.set_shader_parameter("lamp_a", Vector3(-4.2, 2.2, 4.0))
	wet_mat.set_shader_parameter("lamp_a_color", Vector3(0.75, 0.14, 0.12))
	wet_mat.set_shader_parameter("lamp_b", Vector3(6.2, 4.4, -4.5))
	wet_mat.set_shader_parameter("lamp_b_color", Vector3(0.56, 0.34, 0.10))
	wet_mat.set_shader_parameter("lamp_c", Vector3(-5.8, 2.8, -5.8))
	wet_mat.set_shader_parameter("lamp_c_color", Vector3(0.45, 0.30, 0.12))

	add_spawn("default", Vector3(0.0, 0.05, 8.8), 0.0, 0.0)
	add_spawn("from_motel", Vector3(0.0, 0.05, 8.8), 0.0, 0.0)
	add_spawn("tram_arrival", Vector3(-3.2, 0.05, -5.6), -PI * 0.5, 0.0)

	_build_street_and_horizon()
	_build_west_darkroom()
	_build_west_tram_depot()
	_build_east_substation_and_yard()
	_build_south_return_gate()
	_spawn_stalker()

	add_rain(Vector3(2.8, 8.4, -1.5), Vector3(6.8, 0.1, 11.2), 280)
	add_mist_plane(Vector3(0.0, 1.8, -12.6), Vector2(22.0, 4.8), 0.40, 2.2)
	add_mist_plane(Vector3(0.5, 1.3, -4.0), Vector2(12.0, 2.6), 0.24, 4.8)

func _build_street_and_horizon() -> void:
	floor_slab(-10.8, 10.8, -13.5, 10.8, 0.0, "wet_asphalt")
	box(Vector3(0.0, -0.14, -24.0), Vector3(36.0, 0.24, 22.0), "asphalt")
	# Side brick facades & north industrial chain-link barricade
	wall("x", -10.6, -13.5, 10.8, 0.0, 7.2, "brick", "cement", 0.9)
	wall("x", 10.6, -13.5, 10.8, 0.0, 7.2, "brick", "cement", 0.9)
	fence_span(Vector3(-10.5, 0.0, -13.2), Vector3(10.5, 0.0, -13.2), 2.8, true)
	wall("z", 10.6, -10.6, -2.0, 0.0, 4.2, "brick", "cement", 0.8)
	wall("z", 10.6, 2.0, 10.6, 0.0, 4.2, "brick", "cement", 0.8)
	# Upper story dark windows along east brick block
	for z_w in [-10.0, -6.5, -3.0, 1.5, 5.5]:
		box(Vector3(10.45, 5.1, z_w), Vector3(0.14, 1.35, 1.15), "coal")
		box(Vector3(10.36, 5.1, z_w), Vector3(0.05, 1.12, 0.92), "window" if z_w == -6.5 else "glass")
	# Sodium streetlights & sagging cross-street cables
	for z_l in [-8.5, -1.5, 5.5]:
		tube(Vector3(9.8, 0.0, z_l), Vector3(9.8, 5.2, z_l), 0.08, 0.06, "rust_iron")
		rod(Vector3(9.8, 5.15, z_l), Vector3(8.2, 5.05, z_l), 0.07, "rust_iron")
		box(Vector3(8.1, 4.95, z_l), Vector3(0.48, 0.14, 0.28), "neon_amber")
		spot_light(Vector3(8.1, 4.80, z_l), Vector3(4.5, 0.0, z_l), Color("ffb566"), 3.8, 10.5, 54.0, z_l == -1.5)
	for z_c in [-6.0, 2.8]:
		var a := Vector3(-10.4, 6.2, z_c)
		var b := Vector3(10.4, 6.0, z_c - 0.9)
		var mid := (a + b) * 0.5 - Vector3.UP * 0.85
		rod(a, mid, 0.024, "coal")
		rod(mid, b, 0.024, "coal")
	# Frozen town street clock on east corner
	PropsKit.wall_clock(self, Vector3(10.42, 3.6, 3.2), -PI * 0.5)
	# Distant Rust-Belt mine washery & smokestacks beyond north fence
	PropsKit.industrial_skyline(self, -34.0, -24.0, 7, 8.2)
	PropsKit.power_pole_line(self, [Vector3(-12.2, 0.0, -22.0), Vector3(-12.2, 0.0, -6.0), Vector3(-12.2, 0.0, 10.0)])

func _build_west_darkroom() -> void:
	# Photo Studio & Crimson Darkroom (x: -10.5..-4.5, z: 0.5..7.5)
	floor_slab(-10.5, -4.5, 0.5, 7.5, 0.02, "terrazzo")
	floor_slab(-10.6, -4.4, 0.4, 7.6, 3.45, "cement")
	wall("z", 0.5, -10.5, -4.5, 0.0, 3.45, "darkroom_paint", "trim", 0.9)
	wall("z", 7.5, -10.5, -4.5, 0.0, 3.45, "darkroom_paint", "trim", 0.9)
	# Facade with doorway (z: 1.5..3.1) and crimson-lit storefront window (z: 3.7..6.5)
	wall("x", -4.5, 0.5, 1.5, 0.0, 3.45, "brick", "cement", 0.8)
	wall("x", -4.5, 1.5, 3.1, 2.45, 3.45, "brick")
	wall("x", -4.5, 3.1, 7.5, 0.0, 1.05, "brick", "cement", 0.8)
	wall("x", -4.5, 3.1, 7.5, 2.55, 3.45, "brick")
	box(Vector3(-4.5, 1.80, 5.2), Vector3(0.06, 1.48, 3.2), "glass")
	# Blood-red darkroom safelights spilling onto wet asphalt!
	box(Vector3(-7.4, 3.22, 4.2), Vector3(0.55, 0.16, 0.25), "neon_red")
	light(Vector3(-7.4, 2.75, 4.2), Color("ff3b30"), 2.4, 8.2)
	light(Vector3(-3.8, 1.85, 5.0), Color("e6392e"), 1.25, 5.2)

	# Developing sink & trays with Black Amber emulsion residue
	box(Vector3(-9.6, 0.48, 4.4), Vector3(1.15, 0.96, 4.2), "steel", true)
	for z_t in [3.0, 4.4, 5.8]:
		box(Vector3(-9.5, 1.00, z_t), Vector3(0.76, 0.10, 0.95), "coal")
		box(Vector3(-9.5, 1.04, z_t), Vector3(0.68, 0.04, 0.86), "black_amber" if z_t == 4.4 else "glass")
	# Hanging film strips overhead
	rod(Vector3(-8.4, 2.65, 2.0), Vector3(-6.0, 2.65, 6.2), 0.025, "steel")
	for i in 5:
		var t := (i + 0.5) / 5.0
		var fp := Vector3(lerpf(-8.4, -6.0, t), 2.30, lerpf(2.0, 6.2, t))
		box(fp, Vector3(0.03, 0.62, 0.22), "paper")

	# Document: Darkroom retouching memo
	var memo := DocumentProp.new()
	memo.uid = "doc_darkroom_memo"
	memo.doc_id = "darkroom_memo"
	memo.doc_title = "照相馆修片与裁切指令"
	memo.doc_meta = "第2章 · 锈铁老街照相暗房"
	memo.doc_body = "【视觉归档组内部便笺】\n\n庆功夜合影底片全部重洗：把后排哭泣的家属与矿井坍塌纪念碑全部裁掉，用黑琥珀乳剂补绘笑脸。镇民在镜框里看见的必须是「毫无遗憾的 1988 年秋」。\n\n注：剪断储油井铁链用的矿区液压钳放在暗房工作台上，用完记得归还。"
	memo.prompt_text = "查看《照相馆修片与裁切指令》"
	memo.position = Vector3(-9.3, 1.08, 3.0)
	add_child(memo)
	box(Vector3.ZERO, Vector3(0.30, 0.02, 0.40), "paper", false, memo)
	memo.bind_to(self)

	# Backtracking Tool #1: Bolt Cutters (opens Chapter 1 Gas Station Oil Pit!)
	box(Vector3(-6.8, 0.44, 6.6), Vector3(1.8, 0.88, 0.85), "timber", true)
	var cutters := PickupItem.new()
	cutters.uid = "pickup_bolt_cutters"
	cutters.item_id = "bolt_cutters"
	cutters.toast_override = "已取得：矿区液压钳（可返回苍白松加油站剪开地下储油井铁链）"
	cutters.position = Vector3(-6.8, 0.94, 6.6)
	add_child(cutters)
	rod(Vector3(-0.32, 0.0, -0.08), Vector3(0.24, 0.0, 0.06), 0.045, "red", cutters)
	rod(Vector3(-0.32, 0.0, 0.08), Vector3(0.24, 0.0, -0.06), 0.045, "red", cutters)
	box(Vector3(0.28, 0.0, 0.0), Vector3(0.18, 0.05, 0.14), "steel", false, cutters)
	cutters.sync_state(game)
	cutters.bind_to(self)

func _build_west_tram_depot() -> void:
	# Platform & Heavy Iron Mine-Rail Tram Car (x: -9.8..-4.2, z: -9.5..-2.0)
	box(Vector3(-5.0, 0.20, -5.8), Vector3(2.4, 0.40, 7.6), "cement", true)
	PropsKit.mine_tram_car(self, Vector3(-7.4, 0.0, -5.8), 0.0)
	light(Vector3(-4.8, 3.2, -5.8), Color("ffba6b"), 1.65, 7.2)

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

func _build_east_substation_and_yard() -> void:
	# Substation brick partition & heavy transformer cabinets (x: 4.5..10.5, z: -10.5..-1.0)
	wall("z", -1.2, 5.2, 10.5, 0.0, 3.4, "brick", "cement", 0.9)
	wall("z", -10.5, 5.2, 10.5, 0.0, 3.4, "brick", "cement", 0.9)
	box(Vector3(9.4, 1.2, -8.8), Vector3(1.6, 2.4, 2.0), "steel", true)
	PropsKit.amber_cluster(self, Vector3(9.5, 1.1, -2.1), Vector3(1.0, 1.4, 1.0), null, true)

	# Mechanism: Substation Breaker powering Mine-Rail Tram!
	box(Vector3(10.05, 1.40, -5.2), Vector3(0.45, 1.80, 1.40), "steel", true)
	var ind := box(Vector3(9.80, 1.92, -5.2), Vector3(0.08, 0.22, 0.36), "neon_red")
	var breaker := Mechanism.new()
	breaker.uid = "mech_town_tram_breaker"
	breaker.flag_key = "tram_powered"
	breaker.active_prompt = "合上老街变电所总闸（恢复矿轨电车供电）"
	breaker.done_prompt = "全镇矿轨供电已恢复"
	breaker.activate_toast = "变电所总闸合上——全镇矿轨电车已通电，可随时折返苍白松汽车旅馆！"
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

	# Backtracking Tool #2: Industrial Amber Solvent (melts Chapter 1 Room 204 Black Amber Seal!)
	box(Vector3(7.4, 0.46, -9.4), Vector3(1.6, 0.92, 1.0), "timber", true)
	var solvent := PickupItem.new()
	solvent.uid = "pickup_amber_solvent"
	solvent.item_id = "amber_solvent"
	solvent.toast_override = "已取得：工业热融溶剂（可折返苍白松 2F 融开 204 室黑琥珀封门）"
	solvent.position = Vector3(7.4, 1.08, -9.4)
	add_child(solvent)
	cylinder(Vector3.ZERO, 0.14, 0.34, "oxide", solvent, 12)
	cylinder(Vector3(0.0, 0.20, 0.0), 0.05, 0.08, "brass", solvent, 10)
	box(Vector3(0.0, 0.02, 0.14), Vector3(0.14, 0.12, 0.02), "neon_amber", false, solvent)
	solvent.sync_state(game)
	solvent.bind_to(self)

	# Document: Mining Bureau Notice on east wall
	var notice := DocumentProp.new()
	notice.uid = "doc_mining_notice"
	notice.doc_id = "mining_notice"
	notice.doc_title = "黑珀镇矿务局紧急通告"
	notice.doc_meta = "第2章 · 锈铁老街变电所外"
	notice.doc_body = "【致全体留守镇民与维护班组】\n\n外界矿价崩盘与大裁员已不可逆转，但黑珀镇不会死去。\n凡自愿签署《秋祭永驻协议》者，均由三号洗煤厂统一注浆封存。\n若发现任何试图拆解封层、散发悲观言论之次品，维护员有权立即以铁器镇压并送回深井。"
	notice.prompt_text = "阅读《黑珀镇矿务局紧急通告》"
	notice.position = Vector3(10.35, 1.55, 0.5)
	add_child(notice)
	box(Vector3.ZERO, Vector3(0.04, 0.56, 0.42), "paper", false, notice)
	notice.bind_to(self)

func _build_south_return_gate() -> void:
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

func _spawn_stalker() -> void:
	stalker = SpecimenStalker.new()
	add_child(stalker)
	stalker.global_position = Vector3(4.2, 0.05, -7.4)
	stalker.setup(game, palette, [
		Vector3(3.2, 0.05, -7.8),
		Vector3(7.2, 0.05, -6.5),
		Vector3(5.6, 0.05, -3.2),
	])

func get_audio_profile() -> Dictionary:
	return {
		"rain_db": -12.0,
		"shelter_db": -25.0,
		"air_db": -27.0,
		"emitters": [
			{"id": "substation_hum", "clip": "motor", "pos": Vector3(9.6, 1.4, -5.2), "reach": 8.5, "unit": 2.2, "db": -14.5},
			{"id": "darkroom_static", "clip": "static", "pos": Vector3(-7.5, 1.6, 4.2), "reach": 6.0, "unit": 1.5, "db": -19.0},
		],
	}

func zone_at(p: Vector3) -> String:
	if p.x < -4.5 and p.z > 0.4 and p.z < 7.6:
		return "锈铁老街 · 照相馆暗房"
	if p.x < -3.5 and p.z < -1.5:
		return "锈铁老街 · 矿轨电车站"
	if p.x > 4.8 and p.z < -1.0:
		return "锈铁老街 · 变电所后院"
	return "锈铁老街 · 红砖雾街"

func update_atmosphere(cam_pos: Vector3, delta: float) -> void:
	var in_darkroom := cam_pos.x < -4.5 and cam_pos.z > 0.5 and cam_pos.z < 7.5
	var target := 0.06 if in_darkroom else 0.96
	outdoor_mix = lerpf(outdoor_mix, target, 1.0 - exp(-delta * 4.0))
	air.fog_density = lerpf(0.14, 0.84, outdoor_mix)
	air.ambient_light_energy = lerpf(0.18, 0.33, outdoor_mix)

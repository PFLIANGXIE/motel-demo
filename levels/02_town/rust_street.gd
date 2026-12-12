extends BaseLevel
## Chapter 2: Rust-Belt Fog Alley + Crimson Darkroom + Haunched Pitch-Black Red-Beacon B1 Underground Tunnel.
## Note: Enemies disabled per current Demo scope (SPAWN_THREATS := false).

const Scenery := preload("res://world_kit/scenery_kit.gd")

var stalker = null
var red_beacon: OmniLight3D = null
var beacon_clock := 0.0

func construct() -> void:
	setup_sky("15191d", "495252", "3f4748", 0.24)
	air.ambient_light_color = Color("7b807d")
	air.ambient_light_energy = 0.06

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
	Scenery.build_town_surroundings(self)

	# Rain strictly outside in the south fog alley
	var rain := add_rain(Vector3(2.48, 8.2, 6.5), Vector3(6.32, 0.1, 3.8), 180)
	rain.direction = Vector3.DOWN
	rain.spread = 0.0
	rain.gravity = Vector3.DOWN * rain.gravity.length()
	add_mist_plane(Vector3(0.0, 1.6, 13.8), Vector2(22.0, 4.4), 0.34, 2.2)

func _build_south_fog_alley_and_darkroom() -> void:
	floor_slab(-10.8, 10.8, 2.2, 10.8, 0.0, "wet_asphalt")
	wall("x", -10.6, 2.2, 10.8, 0.0, 6.8, "brick", "cement", 0.9)
	wall("x", 10.6, 2.2, 10.8, 0.0, 6.8, "brick", "cement", 0.9)
	wall("z", 10.6, -10.6, -2.0, 0.0, 4.2, "brick", "cement", 0.8)
	wall("z", 10.6, 2.0, 10.6, 0.0, 4.2, "brick", "cement", 0.8)
	facade_dressing("x", 10.6, 2.2, 10.6, 0.0, 6.8, -1.0, "cement", "cement", true)
	facade_window("x", 10.6, 4.8, 4.2, 1.25, 1.45, -1.0, false, "cement")
	facade_window("x", 10.6, 8.0, 4.2, 1.25, 1.45, -1.0, true, "cement")
	PropsKit.wall_clock(self, Vector3(10.42, 3.3, 6.4), -PI * 0.5)

	# Static decorative shipping crates tucked neatly against east Fog Alley wall (isolated from interactables & perimeter gate)
	PropsKit.scene_crate(self, Vector3(9.45, 0.0, 3.65), 0.08, Vector3(0.86, 0.74, 0.86))
	PropsKit.scene_crate(self, Vector3(9.40, 0.0, 4.65), -0.14, Vector3(0.76, 0.64, 0.76))
	PropsKit.scene_crate(self, Vector3(9.48, 0.74, 3.68), 0.28, Vector3(0.66, 0.56, 0.66))

	# Sodium streetlamp on east wall
	tube(Vector3(9.8, 0.0, 6.4), Vector3(9.8, 4.8, 6.4), 0.08, 0.06, "rust_iron")
	rod(Vector3(9.8, 4.75, 6.4), Vector3(8.2, 4.65, 6.4), 0.07, "rust_iron")
	box(Vector3(8.1, 4.55, 6.4), Vector3(0.46, 0.14, 0.28), "neon_amber")
	spot_light(Vector3(8.1, 4.40, 6.4), Vector3(4.5, 0.0, 6.4), Color("ffb05c"), 3.6, 9.5, 52.0, true)

	# South return checkpoint gate to Motel — clear roadblock & jump-proof map boundary!
	for x in [-2.0, 2.0]:
		box(Vector3(x, 0.22, 10.62), Vector3(0.56, 0.44, 0.56), "cement", true)
		tube(Vector3(x, 0.22, 10.62), Vector3(x, 3.45, 10.62), 0.12, 0.11, "rust_iron")
	rod(Vector3(-2.0, 3.35, 10.62), Vector3(2.0, 3.35, 10.62), 0.12, "rust_iron")
	PropsKit.plate(self, Vector3(0.0, 3.35, 10.48), PI, "47 号公路  /  镇口卡口", 2.65)
	# Striped steel checkpoint arm & vertical anti-crawl bars + painted pavement boundary line
	box(Vector3(0.0, 1.08, 10.62), Vector3(3.85, 0.20, 0.11), "bone")
	for bi in 7:
		var stripe := box(Vector3(0.52 * (bi - 3), 1.08, 10.55), Vector3(0.20, 0.21, 0.02), "red")
		stripe.rotation.z = -0.32
	for si in 12:
		var sx := -1.65 + float(si) * 0.30
		tube(Vector3(sx, 0.18, 10.62), Vector3(sx, 1.00, 10.62), 0.013, 0.013, "steel", null, 6)
	rod(Vector3(-1.72, 0.22, 10.62), Vector3(1.72, 0.22, 10.62), 0.024, "rust_iron")
	box(Vector3(0.0, 0.015, 10.22), Vector3(3.9, 0.03, 0.16), "road_stripe")
	# Flanking Jersey concrete roadblocks outside gate posts & tall barbed-wire parapet coping on south walls
	Scenery.concrete_barrier(self, self, Vector3(-3.35, 0.0, 10.25), 0.08, 1.80, true)
	Scenery.concrete_barrier(self, self, Vector3(3.35, 0.0, 10.25), -0.08, 1.80, true)
	for wall_span: Vector2 in [Vector2(-10.6, -2.0), Vector2(2.0, 10.6)]:
		var wm := (wall_span.x + wall_span.y) * 0.5
		var wl := wall_span.y - wall_span.x
		box(Vector3(wm, 4.26, 10.6), Vector3(wl + 0.1, 0.16, 0.42), "cement")
		rod(Vector3(wall_span.x, 4.55, 10.6), Vector3(wall_span.y, 4.55, 10.6), 0.02, "steel")
	# Solid jump-proof map boundary collider across the south return gate (player interacts at z <= 10.2)
	collision(Vector3(0.0, 2.4, 10.66), Vector3(4.3, 4.8, 0.32))
	var foot_back := LevelPortal.new()
	foot_back.uid = "portal_town_to_motel"
	foot_back.prompt_text = "沿雾中公路往回走"
	foot_back.target_level = "01_motel"
	foot_back.target_spawn = "from_town"
	foot_back.travel_toast = "沿着雾路回到了苍白松。"
	foot_back.position = Vector3(0.0, 1.25, 10.2)
	add_child(foot_back)
	foot_back.bind_to(self)

	# === CRIMSON DARKROOM: BEAMED CEILING + 45° CHAMFERED CORNERS + SLOPED CORRUGATED ROOF ===
	var dr_st := {
		"skin": "red_wallpaper",
		"floor": "dark_tile",
		"ceiling": "dark_concrete",
		"beam": "mahogany",
		"wainscot": "trim",
		"wainscot_h": 0.90,
		"panels": false,
		"base": "coal",
		"rail": "mahogany",
		"crown": "mahogany",
		"casing": "mahogany",
	}
	var dr_ops := {
		"e": [
			{"a": 3.55, "b": 5.05, "top": 2.40, "kind": "door"},
			{"a": 5.55, "b": 8.65, "sill": 1.05, "top": 2.48, "kind": "window", "glass": "glass"},
		],
	}
	room_shell(-10.5, -4.5, 2.5, 9.2, 0.0, 3.3, dr_st, dr_ops, {
		"ceiling": "beams",
		"chamfer": 0.42,
		"ext": {"e": "brick"},
		"ext_casing": "cement",
	})
	var dr_pos := Vector3(-4.5, 0.0, 4.30)
	var dr_leaf := hinged_door(dr_pos - Vector3.BACK * 0.71 + Vector3.UP * 0.02, 1.42, 2.34, Vector3.BACK, "steel", "steel", "brass")
	var dr_door := LockedDoor.new()
	dr_door.uid = "door_town_darkroom"
	dr_door.keep_leaf_solid = true
	dr_door.transit_door = true
	dr_door.doorway_floor_pos = dr_pos
	dr_door.door_normal = Vector3.RIGHT
	dr_door.transit_offset = 1.00
	dr_door.prompt_text = "推门进入暗房"
	dr_door.position = dr_pos + Vector3.UP * 1.26
	dr_door.configure_body(dr_leaf)
	add_child(dr_door)
	dr_door.bind_to(self)
	dr_door.sync_state(game)
	shed_roof(-10.7, -4.3, 2.4, 9.3, 3.35, 4.25, "w", "corrugated", 0.35, "rust_iron", true)

	# Blood-red darkroom safelights
	box(Vector3(-7.4, 2.98, 6.0), Vector3(0.55, 0.16, 0.24), "neon_red")
	light(Vector3(-7.4, 2.55, 6.0), Color("ff241a"), 2.8, 8.2)
	PropsKit.desk_lamp(self,Vector3(-7.82,0.915,8.27),Color("f0563a"),1.28)
	light(Vector3(-3.6, 1.75, 7.0), Color("e0241a"), 1.35, 5.0)

	# Developing sink, chemical trays, vintage enlarger & drying film line
	box(Vector3(-9.6, 0.46, 6.2), Vector3(1.12, 0.92, 4.2), "steel", true)
	box(Vector3(-9.6, 0.94, 6.2), Vector3(1.18, 0.05, 4.28), "chrome")
	for z_t in [4.8, 6.2, 7.6]:
		box(Vector3(-9.5, 0.99, z_t), Vector3(0.76, 0.09, 0.95), "coal")
		box(Vector3(-9.5, 1.03, z_t), Vector3(0.68, 0.04, 0.86), "black_amber" if z_t == 6.2 else "glass")
	PropsKit.darkroom_enlarger(self, Vector3(-6.2, 0.90, 8.3), PI)
	rod(Vector3(-8.4, 2.45, 3.6), Vector3(-6.0, 2.45, 8.0), 0.022, "steel")
	for i in 5:
		var t := (i + 0.5) / 5.0
		box(Vector3(lerpf(-8.4, -6.0, t), 2.12, lerpf(3.6, 8.0, t)), Vector3(0.025, 0.58, 0.20), "paper")

	var memo := DocumentProp.new()
	memo.uid = "doc_darkroom_memo"
	memo.doc_id = "darkroom_memo"
	memo.doc_title = "暗房便笺"
	memo.doc_meta = "血红暗房"
	memo.doc_body = "【归档组内部便笺】\n\n秋夜合影底片全部重洗：后排哭泣的家属与坍塌纪念碑一律裁去，用黑琥珀乳剂补绘笑脸。镜框里只能留下毫无遗憾的 1988 年秋。"
	memo.paper_style = "crumpled"
	memo.prompt_text = "看水槽旁的便笺"
	memo.position = Vector3(-9.3, 1.07, 4.8)
	add_child(memo)
	PropsKit.note(self, memo, "crumpled")
	memo.sync_state(game)
	memo.bind_to(self)

	# Supplies: a single dry battery at the end of the chrome sink counter
	var cell := PickupItem.new()
	cell.uid = "pickup_town_battery_darkroom"
	cell.item_id = "dry_battery"
	cell.position = Vector3(-9.55, 0.965, 8.15)
	add_child(cell)
	PropsKit.dry_battery_prop(self, cell, 1)
	cell.sync_state(game)
	cell.bind_to(self)

	# Heavy timber darkroom workbench + detailed Bolt Cutters pickup
	box(Vector3(-7.0, 0.44, 8.3), Vector3(2.2, 0.88, 0.86), "motel_wood", true)
	box(Vector3(-7.0, 0.89, 8.3), Vector3(2.28, 0.05, 0.92), "timber")
	var cutters := PickupItem.new()
	cutters.uid = "pickup_bolt_cutters"
	cutters.item_id = "bolt_cutters"
	cutters.prompt_text = "拿起台上的大铁钳"
	cutters.position = Vector3(-7.2, 0.92, 8.3)
	add_child(cutters)
	PropsKit.bolt_cutters_prop(self, cutters)
	cutters.sync_state(game)
	cutters.bind_to(self)

func _build_b1_underground_red_tunnel() -> void:
	# === HAUNCHED PITCH-BLACK RED-BEACON B1 UNDERGROUND TRANSIT HALL (NO FLAT BOX CEILING!) ===
	var b1_st := {
		"skin": "dark_concrete",
		"floor": "dark_tile",
		"ceiling": "dark_concrete",
		"beam": "steel",
		"wainscot": "trim",
		"wainscot_h": 0.92,
		"panels": false,
		"base": "coal",
		"rail": "coal",
		"crown": "coal",
		"casing": "steel",
		"crown_on": false,
	}
	var b1_ops := {
		"s": [{"a": -2.4, "b": 2.4, "top": 3.15, "spring": 2.05, "kind": "arch"}],
	}
	room_shell(-10.6, 10.6, -13.2, 2.2, 0.0, 3.85, b1_st, b1_ops, {
		"ceiling": "beams",
		"chamfer": 0.72,
		"ext": {"s": "dark_concrete"},
		"ext_casing": "cement",
	})
	# Continuous 45° angled structural ceiling haunches breaking all side wall-to-ceiling 90° joins!
	ceiling_haunch("x", -10.6, -12.6, 1.6, 3.85, 1.0, 0.68, "dark_concrete")
	ceiling_haunch("x", 10.6, -12.6, 1.6, 3.85, -1.0, 0.68, "dark_concrete")
	ceiling_haunch("z", -13.2, -10.0, 10.0, 3.85, 1.0, 0.68, "dark_concrete")

	# Overhead twin copper & iron industrial pipe runs
	for x_pipe in [-3.4, -2.95, 2.95, 3.4]:
		tube(Vector3(x_pipe, 3.36, -13.0), Vector3(x_pipe, 3.36, 2.0), 0.10, 0.10, "steel" if absf(x_pipe) > 3.1 else "copper", null, 8)
	# Heavy structural concrete columns with stepped plinths & flared octagonal capitals!
	for x_col in [-2.7, 2.7]:
		for z_col in [-9.8, -2.2]:
			box(Vector3(x_col, 0.22, z_col), Vector3(0.76, 0.44, 0.76), "cement", true)
			cylinder(Vector3(x_col, 1.92, z_col), 0.34, 3.10, "dark_concrete", null, 8)
			cone(Vector3(x_col, 3.56, z_col), 0.34, 0.56, 0.42, "cement", null, 8)
			collision(Vector3(x_col, 1.90, z_col), Vector3(0.66, 3.80, 0.66))

	# Hanging overhead directional signboard ("B1 NORTH" vibe)
	for x_s in [-1.05, 1.05]:
		tube(Vector3(x_s, 3.82, 0.4), Vector3(x_s, 2.86, 0.4), 0.024, 0.024, "steel", null, 6)
	box(Vector3(0.0, 2.74, 0.4), Vector3(2.85, 0.44, 0.09), "coal")
	box(Vector3(0.0, 2.74, 0.45), Vector3(2.70, 0.34, 0.02), "trim")
	box(Vector3(0.0, 2.74, 0.465), Vector3(2.25, 0.10, 0.02), "porcelain")

	# Caged Blood-Red Emergency Beacons down the center spine
	for z_b in [-3.5, -10.8]:
		cylinder(Vector3(0.0, 3.58, z_b), 0.16, 0.10, "coal", null, 10)
		oval(Vector3(0.0, 3.44, z_b), Vector3(0.24, 0.24, 0.24), "neon_red", null, 10)
		torus(Vector3(0.0, 3.44, z_b), 0.14, 0.16, "steel")
	red_beacon = light(Vector3(0.0, 3.05, -3.5), Color("ff1e14"), 3.2, 11.8)
	light(Vector3(0.0, 3.05, -10.8), Color("ff1e14"), 2.6, 10.8)

	# === WEST B1: DETAILED MINE-RAIL TRAM CAR & PLATFORM ===
	box(Vector3(-4.9, 0.20, -5.8), Vector3(2.4, 0.40, 7.8), "cement", true)
	box(Vector3(-3.72, 0.41, -5.8), Vector3(0.14, 0.03, 7.8), "neon_amber") # safety yellow platform edge
	PropsKit.mine_tram_car(self, Vector3(-7.4, 0.0, -5.8), 0.0)
	light(Vector3(-4.8, 2.95, -5.8), Color("ffb052"), 1.65, 7.0)

	var tram_portal := LevelPortal.new()
	tram_portal.uid = "tram_town_station"
	tram_portal.is_tram_station = true
	tram_portal.station_id = "02_town"
	tram_portal.required_flag = "tram_powered"
	tram_portal.prompt_text = "登上矿轨电车"
	tram_portal.locked_hint = "没有通电。"
	tram_portal.position = Vector3(-5.2, 1.35, -5.8)
	add_child(tram_portal)
	tram_portal.bind_to(self)

	# === EAST B1: TRANSFORMER, BREAKER CABINET & AMBER SOLVENT CANISTER ===
	# Detailed finned substation transformer bank
	box(Vector3(9.3, 1.15, -9.2), Vector3(1.5, 2.3, 1.9), "steel", true)
	for fi in 6:
		box(Vector3(8.52, 1.15, -9.95 + fi * 0.30), Vector3(0.14, 1.9, 0.07), "coal")
	for iz in [-9.6, -8.8]:
		cone(Vector3(9.3, 2.48, iz), 0.14, 0.08, 0.36, "porcelain", null, 10)
		tube(Vector3(9.3, 2.66, iz), Vector3(9.3, 3.55, iz), 0.03, 0.03, "copper", null, 6)

	var ind := PropsKit.breaker_cabinet(self, Vector3(10.38, 1.40, -5.2), -PI * 0.5)
	light(Vector3(9.28,2.36,-5.32),Color("8ca7ad"),1.4,4.8)
	var breaker := Mechanism.new()
	breaker.uid = "mech_town_tram_breaker"
	breaker.flag_key = "tram_powered"
	breaker.active_prompt = "合上墙上大闸"
	breaker.done_prompt = "总闸已合上"
	breaker.activate_toast = "一阵低沉的电流声顺着矿轨传了出去。"
	breaker.indicator_mesh = ind
	breaker.active_material = palette["neon_amber"]
	breaker.inactive_material = palette["neon_red"]
	breaker.position = Vector3(9.85, 1.40, -5.2)
	add_child(breaker)
	breaker.activated.connect(func(g):
		g.state.unlock_station("01_motel")
		g.state.unlock_station("02_town")
	)
	breaker.sync_state(game)
	breaker.bind_to(self)

	# Clean industrial steel-frame workbench holding the Amber Solvent canister (distinct from interactive lockboxes)
	PropsKit.steel_bench(self, Vector3(7.4, 0.0, -10.4), 0.0, 1.48, 0.96, 0.945)
	light(Vector3(7.4, 2.3, -10.4), Color("ffaa42"), 1.35, 5.0)
	var solvent := PickupItem.new()
	solvent.uid = "pickup_amber_solvent"
	solvent.item_id = "amber_solvent"
	solvent.prompt_text = "拿起箱上的蓝灰铁罐"
	solvent.position = Vector3(7.4, 0.945, -10.4)
	add_child(solvent)
	PropsKit.solvent_canister_prop(self, solvent)
	solvent.sync_state(game)
	solvent.bind_to(self)

	var notice := DocumentProp.new()
	notice.uid = "doc_mining_notice"
	notice.doc_id = "mining_notice"
	notice.doc_title = "墙上通告"
	notice.doc_meta = "地下通道"
	notice.doc_body = "【致全体留守镇民与维护班组】\n\n外界矿价崩盘与大裁员已不可逆转，但黑珀镇不会死去。\n凡自愿签署《秋祭永驻协议》者，均由三号洗煤厂统一注浆封存。\n若发现任何试图拆解封层、散发悲观言论之次品，维护员有权立即以铁器镇压并送回深井。"
	notice.paper_style = "stained"
	notice.prompt_text = "撕下墙上的通告"
	notice.fixed_fixture = false
	notice.position = Vector3(10.35, 1.55, 0.2)
	add_child(notice)
	var page := PropsKit.mount(notice,Vector3.ZERO)
	page.rotation.z = PI/2
	page.scale = Vector3(1.75,1,1.05)
	PropsKit.note(self, page)
	notice.sync_state(game)
	notice.bind_to(self)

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

func viewmodel_light(p: Vector3) -> Color:
	if p.z <= 2.2:
		return Color("ff584a")
	if p.x < -4.5:
		return Color("ff4438")
	return Color("ffbe78")

func update_atmosphere(cam_pos: Vector3, delta: float) -> void:
	beacon_clock += delta
	if is_instance_valid(red_beacon):
		red_beacon.light_energy = 2.6 + 0.9 * sin(beacon_clock * 3.8)
	var is_outdoor := cam_pos.z > 2.3 and cam_pos.x > -4.4
	outdoor_mix = lerpf(outdoor_mix, 0.96 if is_outdoor else 0.02, 1.0 - exp(-delta * 4.5))
	air.fog_light_color = Color("12090a").lerp(Color("424b4c"), outdoor_mix)
	air.fog_density = lerpf(0.32, 0.68, outdoor_mix)
	air.fog_depth_begin = lerpf(2.5, 3.4, outdoor_mix)
	air.fog_depth_end = lerpf(18.0, 48.0, outdoor_mix)
	air.ambient_light_energy = lerpf(0.036, 0.24, outdoor_mix)

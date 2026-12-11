extends BaseLevel
## Chapter 1: Pale Pine Motel — Detailed architectural indoor start -> Outdoor foggy Rust-Belt courtyard & 2F Amber Atrium.

var neon_light: OmniLight3D = null
var courtyard_exit_door: LockedDoor = null
var flicker_clock := 0.0
var amber_atrium_mix := 0.0

func construct() -> void:
	setup_sky("15191d", "495252", "3f4748", 0.20)
	air.ambient_light_color = Color("7b807d")
	air.ambient_light_energy = 0.06

	var wet_mat := palette["wet_asphalt"] as ShaderMaterial
	wet_mat.set_shader_parameter("lamp_a", Vector3(4.5, 5.6, 5.5))
	wet_mat.set_shader_parameter("lamp_a_color", Vector3(0.76, 0.14, 0.10))
	wet_mat.set_shader_parameter("lamp_b", Vector3(9.0, 4.8, -1.5))
	wet_mat.set_shader_parameter("lamp_b_color", Vector3(0.70, 0.36, 0.08))
	wet_mat.set_shader_parameter("lamp_c", Vector3(6.0, 3.6, -11.0))
	wet_mat.set_shader_parameter("lamp_c_color", Vector3(0.30, 0.38, 0.38))

	# Spawns: Indoor Duty Reception (Bloodborne/Clinic-style opening)
	add_spawn("default", Vector3(-8.0, 0.05, 5.8), 0.0, 0.0)
	add_spawn("from_town", Vector3(6.2, 0.05, -9.2), PI, 0.0)
	add_spawn("tram_arrival", Vector3(4.2, 0.05, 7.2), 0.0, 0.0)

	_build_indoor_duty_reception()
	_build_indoor_green_sconce_corridor()
	_build_indoor_room101_spotlight()
	_build_indoor_ritual_brick_hallway()
	_build_outdoor_courtyard_and_oil_pit()
	_build_amber_fog_stairs_and_2f_room204()
	_build_north_gate_tram_and_horizon()

	# Rain strictly confined to open outdoor courtyard
	add_rain(Vector3(5.8, 8.2, -1.5), Vector3(3.1, 0.1, 9.8), 240)
	add_mist_plane(Vector3(6.2, 1.8, -13.2), Vector2(22.0, 5.0), 0.44, 1.3)
	add_mist_plane(Vector3(6.5, 1.3, 10.8), Vector2(16.0, 3.8), 0.36, 4.1)

func _build_indoor_duty_reception() -> void:
	# === STARTING ROOM: MOULDED COFFERED-CEILING RECEPTION WITH 45° CHAMFERED CORNERS ===
	var st := {
		"skin": "green_wallpaper",
		"floor": "dark_carpet",
		"ceiling": "mahogany",
		"beam": "mahogany",
		"wainscot": "mahogany",
		"wainscot_h": 1.08,
		"panels": true,
		"base": "mahogany",
		"rail": "mahogany",
		"crown": "mahogany",
		"casing": "mahogany",
	}
	var ops := {
		"n": [{"a": -9.15, "b": -6.85, "top": 2.85, "spring": 1.95, "kind": "arch"}],
		"s": [{"a": -9.4, "b": -6.6, "sill": 1.05, "top": 2.45, "kind": "window", "glass": "glass"}],
	}
	room_shell(-11.4, -4.6, 1.8, 7.8, 0.0, 3.45, st, ops, {"ceiling": "coffered", "chamfer": 0.48})
	# Exterior pitched slate roof over West Reception & Corridor massing (no interior downspouts)
	gable_roof(-11.6, -4.4, -7.4, 8.0, 4.90, 1.85, "z", "slate_roof", 0.38, "brick", "mahogany", 0.0, false, false)

	# Audited multi-part reception furniture & desk props
	PropsKit.reception_counter(self, Vector3(-10.1, 0.0, 4.8), 0.0, 3.6)
	PropsKit.desk_lamp(self, Vector3(-10.0, 1.135, 6.02), Color("ffbe6b"), 1.85)
	PropsKit.wall_clock(self, Vector3(-11.24, 2.34, 4.8), PI * 0.5)
	PropsKit.key_pigeonhole_rack(self, Vector3(-11.24, 1.66, 3.35), PI * 0.5)
	PropsKit.ceiling_pendant_cone(self, Vector3(-8.0, 2.82, 4.8), Color("f2d7a4"), 2.15, 7.4, true, 3.42, "enamel_green")
	# Waiting armchair & side table in south-east chamfered corner
	PropsKit.vintage_wood_chair(self, Vector3(-5.6, 0.0, 6.2), -PI * 0.72)

	# Document 1: Open Ledger Book on counter
	var ledger := DocumentProp.new()
	ledger.uid = "doc_motel_ledger"
	ledger.doc_id = "motel_ledger"
	ledger.doc_title = "苍白松旅馆登记簿（1988年10月）"
	ledger.doc_meta = "第1章 · 苍白松值班接待室"
	ledger.doc_body = "【1988 年 10 月 17 日 · 秋祭封镇前夜】\n\n101 室 · 玛莎·韦尔 —— 已自愿签字 / 品相：极佳 / 留存。\n204 室 · 异议者 #07 —— 拒绝签字，企图炸毁公路道闸。\n\n页脚批注（字迹与你完全相同）：\n「已用深矿黑琥珀封死二楼 204 室。通往室外前院的洗消走廊门磁锁已启用，合上走廊尽头电闸即可出门；道闸钥匙 GATE-01 落在 101 室。」"
	ledger.prompt_text = "翻阅《苍白松旅馆登记簿》"
	ledger.position = Vector3(-9.82, 1.135, 4.88)
	add_child(ledger)
	PropsKit.ledger_book(self, ledger)
	ledger.bind_to(self)

	# Pickup 1: Detailed Industrial Crowbar leaning near arch
	var bar := PickupItem.new()
	bar.uid = "pickup_motel_crowbar"
	bar.item_id = "crowbar"
	bar.auto_equip = true
	bar.toast_override = "已取得：工业撬棍（左键挥击）"
	bar.position = Vector3(-9.2, 0.50, 2.45)
	add_child(bar)
	PropsKit.crowbar_world_prop(self, bar)
	bar.sync_state(game)
	bar.bind_to(self)

	# Pickup 2: Room 101 Brass Key with vintage diamond motel fob
	var key101 := PickupItem.new()
	key101.uid = "pickup_room_101_key"
	key101.item_id = "room_101_key"
	key101.toast_override = "已取得：101 室黄铜房卡钥匙"
	key101.position = Vector3(-9.82, 1.135, 3.85)
	add_child(key101)
	PropsKit.brass_key_prop(self, key101, "enamel_green")
	key101.sync_state(game)
	key101.bind_to(self)

	# Pickup: spare dry batteries beside the desk lamp (Supplies tab)
	var cells := PickupItem.new()
	cells.uid = "pickup_motel_battery_desk"
	cells.item_id = "dry_battery"
	cells.amount = 2
	cells.position = Vector3(-9.86, 1.135, 5.48)
	add_child(cells)
	PropsKit.dry_battery_prop(self, cells, 2)
	cells.sync_state(game)
	cells.bind_to(self)

func _build_indoor_green_sconce_corridor() -> void:
	# === BARREL-VAULTED GREEN WALLPAPER CORRIDOR WITH OCTAGONAL BAY NICHE AT NORTH END ===
	var st := {
		"skin": "green_wallpaper",
		"floor": "dark_carpet",
		"ceiling": "mahogany",
		"beam": "mahogany",
		"wainscot": "mahogany",
		"wainscot_h": 1.06,
		"panels": true,
		"base": "mahogany",
		"rail": "mahogany",
		"crown": "mahogany",
		"casing": "mahogany",
	}
	var ops := {
		"s": [{"a": -9.15, "b": -6.85, "top": 2.85, "spring": 1.95, "kind": "arch"}],
		"w": [{"a": -3.20, "b": -1.70, "top": 2.38, "kind": "door"}],
		"e": [{"a": -6.00, "b": -3.60, "top": 2.75, "spring": 1.85, "kind": "arch"}],
	}
	room_shell(-9.8, -6.2, -7.2, 1.8, 0.0, 2.95, st, ops, {
		"ceiling": "barrel",
		"chamfer": 0.0,
		"trim_only": ["s"],
		"vault_ends": [-1.0, 1.0],
	})
	# Non-90° diagonal 45° angled bay walls tapering the north end into a dramatic octagonal shrine alcove (clear of East arch!)
	angled_wall(Vector2(-9.7, -6.15), Vector2(-8.85, -7.1), 0.0, 2.95, st, -1.0, true)
	angled_wall(Vector2(-7.15, -7.1), Vector2(-6.3, -6.15), 0.0, 2.95, st, -1.0, true)
	# Ornate framed diorama shrine centered in the octagonal north niche
	box(Vector3(-8.0, 1.88, -7.04), Vector3(1.48, 1.62, 0.14), "mahogany")
	box(Vector3(-8.0, 1.88, -6.99), Vector3(1.34, 1.48, 0.08), "gilded")
	box(Vector3(-8.0, 1.88, -6.95), Vector3(1.22, 1.36, 0.06), "coal")
	PropsKit.amber_cluster(self, Vector3(-8.0, 1.72, -6.86), Vector3(0.45, 0.56, 0.22), null, false)
	light(Vector3(-8.0, 1.95, -6.42), Color("ff9e4a"), 0.95, 3.6)

	# Symmetrical sculpted swan-neck brass & frosted globe sconces
	for z_s in [-0.2, -4.6]:
		PropsKit.wall_globe_sconce(self, Vector3(-9.68, 2.18, z_s), Vector3.RIGHT, Color("fff0d4"), 1.35, 5.8)
		PropsKit.wall_globe_sconce(self, Vector3(-6.32, 2.18, z_s), Vector3.LEFT, Color("fff0d4"), 1.35, 5.8)
	door_plaque(Vector3(-9.67, 1.72, -1.42), PI * 0.5, false)

func _build_indoor_room101_spotlight() -> void:
	# === ROOM 101: EXPOSED GABLE RAFTERS + 45° CHAMFERED CORNERS + MULLIONED WINDOWS ===
	var st := {
		"skin": "red_wallpaper",
		"floor": "mahogany",
		"ceiling": "slats",
		"beam": "mahogany",
		"wainscot": "mahogany",
		"wainscot_h": 0.94,
		"panels": true,
		"base": "mahogany",
		"rail": "mahogany",
		"crown": "mahogany",
		"casing": "mahogany",
	}
	var ops := {
		"e": [{"a": -3.20, "b": -1.70, "top": 2.38, "kind": "door"}],
		"w": [
			{"a": -4.3, "b": -3.0, "sill": 0.95, "top": 2.25, "kind": "window", "glass": "glass"},
			{"a": -2.0, "b": -0.7, "sill": 0.95, "top": 2.25, "kind": "window", "glass": "glass"},
		],
	}
	room_shell(-15.6, -9.8, -5.4, 0.4, 0.0, 2.85, st, ops, {
		"ceiling": "gable",
		"rise": 0.95,
		"chamfer": 0.46,
		"trim_only": ["e"],
	})
	# Keep Room 101 pitched roof strictly west of corridor wall (no gutter clipping into Green Corridor!)
	gable_roof(-15.8, -10.0, -5.6, 0.6, 3.85, 1.35, "z", "slate_roof", 0.12, "brick", "mahogany", 0.0, false, false)

	# Real 4-panel hinged mahogany door into Room 101 (requires room_101_key)
	var d101_body := hinged_door(Vector3(-9.8, 0.0, -3.18), 1.46, 2.36, Vector3(0, 0, 1), "panel", "mahogany", "brass")
	var door101 := LockedDoor.new()
	door101.uid = "door_motel_101"
	door101.required_item = "room_101_key"
	door101.prompt_text = "尝试打开 101 室房门"
	door101.locked_hint = "101 室锁着。去接待室柜台找标号「101」的黄铜房卡钥匙。"
	door101.unlock_toast = "黄铜钥匙转动——101 室门开了。"
	door101.open_offset = Vector3.ZERO
	door101.open_rotation_y = PI * 0.56
	door101.position = Vector3(-9.50, 1.2, -2.45)
	add_child(door101)
	door101.configure_body(d101_body)
	door101.sync_state(game)
	door101.bind_to(self)

	# Detailed pedestal table, 4 wooden chairs, mug/ashtray & overhead enameled pendant hanging from gable peak
	PropsKit.dining_table_set(self, Vector3(-12.7, 0.0, -2.5))
	PropsKit.ceiling_pendant_cone(self, Vector3(-12.7, 2.52, -2.5), Color("ffdcab"), 2.95, 6.6, true, 3.75, "coal")
	# Subtle warm bounce fill at the bulb so the exposed gable timber rafters & windows gleam softly in the shadows
	light(Vector3(-12.7, 2.66, -2.5), Color("ffbf75"), 0.55, 6.2)

	# Pickup 3: Highway Gate Key GATE-01 on center round table
	var gate_key := PickupItem.new()
	gate_key.uid = "pickup_motel_gate_key"
	gate_key.item_id = "motel_gate_key"
	gate_key.toast_override = "已取得：苍白松道闸钥匙 GATE-01（可开启室外北侧公路道闸）"
	gate_key.position = Vector3(-12.95, 0.752, -2.45)
	add_child(gate_key)
	PropsKit.brass_key_prop(self, gate_key, "red")
	gate_key.sync_state(game)
	gate_key.bind_to(self)

	# Document 2: Martha's voluntary consent letter
	var letter := DocumentProp.new()
	letter.uid = "doc_room101_letter"
	letter.doc_id = "room101_letter"
	letter.doc_title = "101 室未寄出的遗书"
	letter.doc_meta = "第1章 · 苍白松 101 室"
	letter.doc_body = "亲爱的妹妹：\n\n别再劝我离开黑珀镇了。外面的新闻里全是矿场倒闭、房贷违约和漫长的冬天。我受够了每天看着镜子里的自己变老、看着整条街一户户搬空。\n\n昨晚镇议会分发了黑琥珀样品——它摸起来是暖的，像 1979 年秋祭那天晚上篝火的余温。我自愿签字。如果有一天有人闯进来想砸碎这一切，请替我求求他……别叫醒我们。"
	letter.prompt_text = "阅读圆桌上的《未寄出的遗书》"
	letter.position = Vector3(-12.48, 0.752, -2.72)
	add_child(letter)
	box(Vector3.ZERO, Vector3(0.28, 0.012, 0.36), "paper", false, letter)
	box(Vector3(0.03, 0.010, 0.04), Vector3(0.18, 0.008, 0.02), "coal", false, letter)
	letter.bind_to(self)

	# Puzzle item: torn festival photo (left half) - combine with the right half found in the ritual hallway
	var photo_l := PickupItem.new()
	photo_l.uid = "pickup_photo_left"
	photo_l.item_id = "photo_left"
	photo_l.position = Vector3(-12.60, 0.752, -2.18)
	photo_l.rotation.y = 0.35
	add_child(photo_l)
	PropsKit.torn_photo_prop(self, photo_l, 1.0)
	photo_l.sync_state(game)
	photo_l.bind_to(self)

func _build_indoor_ritual_brick_hallway() -> void:
	# === BARREL-VAULTED BRICK RITUAL HALLWAY WITH 45° SPLAYED VESTIBULE ===
	var st := {
		"skin": "dirty_brick",
		"floor": "dark_tile",
		"ceiling": "dirty_brick",
		"beam": "rust_iron",
		"wainscot": "trim",
		"wainscot_h": 0.74,
		"panels": false,
		"base": "coal",
		"rail": "coal",
		"crown": "coal",
		"casing": "steel",
		"crown_on": false,
	}
	var ops := {
		"w": [{"a": -6.00, "b": -3.60, "top": 2.75, "spring": 1.85, "kind": "arch"}],
		"e": [{"a": -5.55, "b": -4.05, "top": 2.40, "kind": "door"}],
	}
	room_shell(-6.2, 2.2, -6.8, -2.8, 0.0, 2.85, st, ops, {
		"ceiling": "barrel",
		"chamfer": 0.0,
		"trim_only": ["w"],
		"vault_ends": [-1.0, 1.0],
		"ext": {"e": "brick"},
		"ext_casing": "cement",
	})
	# Non-90° diagonal 45° splay walls funneling east toward the ritual steel exit door!
	angled_wall(Vector2(1.45, -6.7), Vector2(2.1, -5.75), 0.0, 2.85, st, -1.0, true)
	angled_wall(Vector2(2.1, -3.85), Vector2(1.45, -2.9), 0.0, 2.85, st, -1.0, true)
	# Overhead exposed industrial pipe pair along north vault springing
	for yp in [2.52, 2.70]:
		tube(Vector3(-6.0, yp, -6.58), Vector3(1.6, yp, -6.58), 0.042, 0.042, "copper", null, 8)
	# Harsh industrial pendant bulb casting pool onto glossy black tiles
	PropsKit.ceiling_pendant_cone(self, Vector3(-2.0, 3.05, -4.8), Color("ebe2c4"), 3.2, 9.2, true, 4.82, "coal")

	# Audited tubular folding chairs & detailed vintage front-loading washers (middle one leaking Black Amber!)
	for i in 5:
		PropsKit.folding_chair(self, Vector3(-5.0 + i * 1.15, 0.0, -3.28), PI, "blue")
	for i in 3:
		PropsKit.washer_unit(self, Vector3(-4.8 + i * 1.45, 0.0, -6.22), 0.0, i == 1)

	# Glowing crimson occult ritual seals on floor & steel exit door
	PropsKit.ritual_seal_decal(self, Vector3(0.4, 0.02, -4.8), 1.9, false)
	PropsKit.ritual_seal_decal(self, Vector3(2.02, 1.25, -4.8), 1.65, true, -PI * 0.5)
	light(Vector3(1.1, 1.15, -4.8), Color("ff2e24"), 1.35, 4.4)
	PropsKit.folding_chair(self, Vector3(1.38, 0.0, -3.65), -PI * 0.65, "red")
	PropsKit.folding_chair(self, Vector3(1.38, 0.0, -5.95), -PI * 0.35, "red")

	# Small sturdy work stool holding Laundry Work Order
	var stool_p := Vector3(-0.6, 0.0, -6.25)
	box(stool_p + Vector3(0, 0.70, 0), Vector3(0.84, 0.06, 0.62), "timber", true)
	for lx in [-0.36, 0.36]:
		for lz in [-0.24, 0.24]:
			tube(stool_p + Vector3(lx, 0.0, lz), stool_p + Vector3(lx, 0.68, lz), 0.026, 0.026, "steel", null, 6)
	var wash_doc := DocumentProp.new()
	wash_doc.uid = "doc_laundry_order"
	wash_doc.doc_id = "laundry_order"
	wash_doc.doc_title = "洗消长廊清洗与门禁规程"
	wash_doc.doc_meta = "第1章 · 洗消仪式长廊"
	wash_doc.doc_body = "【维护班组内部备忘】\n\n所有新登记住客的随身衣物均在此处脱色清洗，彻底抹去 1988 年之后的一切现代标签与票据。\n东端通往室外前院的铁门已接入磁力锁：拉下北墙总闸即可释放门锁，并同时点亮二层琥珀阶梯的照明。"
	wash_doc.prompt_text = "查看《洗消长廊清洗与门禁规程》"
	wash_doc.position = Vector3(-0.6, 0.74, -6.25)
	add_child(wash_doc)
	box(Vector3.ZERO, Vector3(0.32, 0.015, 0.42), "paper", false, wash_doc)
	wash_doc.bind_to(self)

	# Puzzle item: torn festival photo (right half) on the work stool
	var photo_r := PickupItem.new()
	photo_r.uid = "pickup_photo_right"
	photo_r.item_id = "photo_right"
	photo_r.position = Vector3(-0.90, 0.735, -6.40)
	photo_r.rotation.y = -0.4
	add_child(photo_r)
	PropsKit.torn_photo_prop(self, photo_r, -1.0)
	photo_r.sync_state(game)
	photo_r.bind_to(self)

	# Detailed Industrial Breaker Cabinet on north wall (with copper conduits, twin dials & red lever!)
	var b_lamp := PropsKit.breaker_cabinet(self, Vector3(0.55, 1.45, -6.68), 0.0)
	var east_breaker := Mechanism.new()
	east_breaker.uid = "mech_motel_east_power"
	east_breaker.flag_key = "motel_east_power"
	east_breaker.active_prompt = "拉下洗消长廊门禁与供电总闸"
	east_breaker.done_prompt = "门禁已释放 · 室外通电"
	east_breaker.activate_toast = "磁力锁咔哒弹开——通往室外雨夜前院的大门已经解锁！"
	east_breaker.indicator_mesh = b_lamp
	east_breaker.active_material = palette["neon_amber"]
	east_breaker.inactive_material = palette["neon_red"]
	east_breaker.position = Vector3(0.55, 1.45, -6.32)
	add_child(east_breaker)
	east_breaker.sync_state(game)
	east_breaker.bind_to(self)

	# Real Hinged Industrial Steel Exit Door with chrome panic push bar!
	var exit_body := hinged_door(Vector3(2.2, 0.0, -5.53), 1.46, 2.38, Vector3(0, 0, 1), "steel", "steel", "brass")
	courtyard_exit_door = LockedDoor.new()
	courtyard_exit_door.uid = "door_motel_courtyard_exit"
	courtyard_exit_door.required_flag = "motel_east_power"
	courtyard_exit_door.prompt_text = "推开铁门，走向室外雨夜前院"
	courtyard_exit_door.locked_hint = "铁门被门禁磁锁死死吸住，先拉下北墙总闸释放门禁。"
	courtyard_exit_door.unlock_toast = "沉重的铁门推开——潮湿冰冷的雨雾瞬间灌了进来。"
	courtyard_exit_door.open_offset = Vector3.ZERO
	courtyard_exit_door.open_rotation_y = -PI * 0.56
	courtyard_exit_door.position = Vector3(1.88, 1.25, -4.8)
	add_child(courtyard_exit_door)
	courtyard_exit_door.configure_body(exit_body)
	courtyard_exit_door.sync_state(game)
	courtyard_exit_door.bind_to(self)

func _build_outdoor_courtyard_and_oil_pit() -> void:
	# === OUTDOOR RAINY NEON COURTYARD (x: 2.2..13.0, z: -12.0..9.5) ===
	floor_slab(2.2, 13.0, -12.0, 9.5, 0.0, "wet_asphalt")
	box(Vector3(7.0, -0.14, -22.0), Vector3(32.0, 0.24, 20.0), "asphalt")
	fence_span(Vector3(2.2, 0.0, 9.5), Vector3(12.8, 0.0, 9.5), 2.5, true)
	fence_span(Vector3(2.2, 0.0, -11.5), Vector3(4.5, 0.0, -11.5), 2.6, true)
	fence_span(Vector3(8.0, 0.0, -11.5), Vector3(12.8, 0.0, -11.5), 2.6, true)
	wall("x", 12.8, -11.5, 9.5, 0.0, 7.2, "brick", "cement", 0.7)
	# Dressed West exterior motel facade facing courtyard (with plinth, cornice, quoins & windows!)
	wall("x", 2.2, -2.8, 9.5, 0.0, 3.6, "brick", "cement", 0.75)
	wall("x", 2.2, -11.5, -6.8, 0.0, 3.6, "brick", "cement", 0.75)
	facade_dressing("x", 2.2, -11.4, 9.4, 0.0, 3.6, 1.0, "cement", "cement", false)
	facade_window("x", 2.2, 1.4, 1.25, 1.35, 1.45, 1.0, true, "cement")
	facade_window("x", 2.2, 5.2, 1.25, 1.35, 1.45, 1.0, false, "cement")
	quoins(2.2, 9.5, 0.0, 3.6, -1.0, -1.0, "cement")
	# Corrugated canopy over the Ritual Corridor exit door
	shed_roof(2.2, 4.0, -6.2, -3.4, 2.75, 3.25, "w", "corrugated", 0.22, "rust_iron", true)

	# Detailed Roadside Truss Neon Pylon Sign
	neon_light = PropsKit.neon_motel_pylon(self, Vector3(3.6, 0.0, 5.5))

	# === GAS STATION SHED WITH SLOPED CORRUGATED ROOF, RETRO PUMP & RECESSED CHAINED OIL PIT ===
	floor_slab(8.6, 12.8, 2.2, 8.0, 0.02, "dark_concrete")
	wall("z", 8.0, 8.6, 12.8, 0.0, 3.3, "dirty_brick", "cement", 0.8)
	wall("z", 2.2, 8.6, 12.8, 0.0, 3.3, "dirty_brick", "cement", 0.8)
	# Sloped ribbed corrugated metal shed roof with gutter (NO flat slab!)
	shed_roof(8.4, 12.9, 2.1, 8.1, 3.25, 4.15, "e", "corrugated", 0.42, "rust_iron", true)
	for zp in [2.3, 7.9]:
		tube(Vector3(8.55, 0.0, zp), Vector3(8.55, 3.25, zp), 0.075, 0.075, "rust_iron", null, 8)
	PropsKit.ceiling_pendant_cone(self, Vector3(10.6, 3.05, 5.1), Color("bfd9d2"), 2.4, 7.2, false, 3.7, "coal")
	PropsKit.gas_pump(self, Vector3(7.4, 0.0, 5.1), 0.0)

	# Recessed steel curb frame for Oil Pit
	box(Vector3(10.6, 0.04, 5.1), Vector3(2.05, 0.08, 1.65), "coal")
	var pit_body := StaticBody3D.new()
	pit_body.collision_layer = 1
	pit_body.position = Vector3(10.6, 0.08, 5.1)
	add_child(pit_body)
	# Detailed ribbed heavy steel grating bars
	box(Vector3.ZERO, Vector3(1.86, 0.06, 0.10), "rust_iron", false, pit_body)
	for gz in [-0.66, 0.66]:
		box(Vector3(0.0, 0.0, gz), Vector3(1.86, 0.08, 0.12), "rust_iron", false, pit_body)
	for gx in [-0.88, 0.88]:
		box(Vector3(gx, 0.0, 0.0), Vector3(0.12, 0.08, 1.44), "rust_iron", false, pit_body)
	for i in 9:
		var bx := -0.72 + i * 0.18
		box(Vector3(bx, 0.0, 0.0), Vector3(0.05, 0.06, 1.32), "steel", false, pit_body)
	collision(Vector3.ZERO, Vector3(1.86, 0.14, 1.45), Vector3.ZERO, pit_body)

	var chain_seal := Node3D.new()
	chain_seal.position = Vector3(10.6, 0.14, 5.1)
	add_child(chain_seal)
	rod(Vector3(-0.82, 0.02, -0.62), Vector3(0.82, 0.02, 0.62), 0.055, "steel", chain_seal)
	rod(Vector3(-0.82, 0.02, 0.62), Vector3(0.82, 0.02, -0.62), 0.055, "steel", chain_seal)
	# Heavy brass padlock shackle & body
	torus(Vector3(0.0, 0.16, 0.0), 0.05, 0.07, "chrome", chain_seal, Vector3(PI * 0.5, 0, 0))
	box(Vector3(0.0, 0.08, 0.0), Vector3(0.18, 0.16, 0.10), "gilded", false, chain_seal)

	var pit_lock := LockedDoor.new()
	pit_lock.uid = "door_motel_oil_pit"
	pit_lock.required_item = "bolt_cutters"
	pit_lock.prompt_text = "检查铁链锁死的地下储油井盖"
	pit_lock.locked_hint = "地下储油井盖缠着重型矿用铁链，撬棍撬不开。（需第 2 章带回：矿区液压钳）"
	pit_lock.unlock_toast = "液压钳剪断锈链——储油井暗格打开，露出藏在井口下的防水档案袋！"
	pit_lock.unlock_flag = "motel_oil_pit_opened"
	pit_lock.open_offset = Vector3(0.0, 0.0, 1.55)
	pit_lock.position = Vector3(10.6, 0.35, 5.1)
	add_child(pit_lock)
	pit_lock.configure_body(pit_body, chain_seal)
	pit_lock.sync_state(game)
	pit_lock.bind_to(self)

	var pit_doc := DocumentProp.new()
	pit_doc.uid = "doc_oil_pit_escape"
	pit_doc.doc_id = "oil_pit_escape"
	pit_doc.doc_title = "《逃离黑珀镇失败记录》"
	pit_doc.doc_meta = "支线回溯 · 加油站地下储油井"
	pit_doc.doc_body = "【加油站老吉姆藏下的防水笔记】\n\n十月十八日凌晨，我们三辆卡车冲过 47 号公路雾墙，但开了四十分钟却从南口又绕回了苍白松的霓虹灯下。\n雾不是天气——只要深井里的黑琥珀核心还在运转，所有签过名或参与维护的人都离不开半岛。想真正打破循环，必须找回被镇子抹掉的三件原始异议证物。"
	pit_doc.prompt_text = "取出井口下的防水档案袋"
	pit_doc.position = Vector3(10.6, 0.18, 5.1)
	add_child(pit_doc)
	box(Vector3.ZERO, Vector3(0.34, 0.04, 0.26), "oxide", false, pit_doc)
	box(Vector3(0.0, 0.025, 0.0), Vector3(0.30, 0.012, 0.05), "brass", false, pit_doc)
	pit_doc.bind_to(self)

func _build_amber_fog_stairs_and_2f_room204() -> void:
	# === AMBER-FOG GRAND STAIRWAY WITH BALUSTERS & PITCHED-ROOF 2F ROOM 204 ===
	stairs(Vector3(7.8, 0.0, -3.5), Vector3(7.8, 3.4, -8.5), 2.1, "amber_plaster", true, "brass", "mahogany")
	for i in 3:
		var t := float(i) / 2.0
		var sp := Vector3(9.02, 0.72 + t * 3.0, -4.2 - t * 4.0)
		box(sp, Vector3(0.28, 0.52, 0.28), "amber_plaster")
		box(sp + Vector3(0, 0.28, 0), Vector3(0.34, 0.06, 0.34), "brass")
		cone(sp + Vector3(0, 0.36, 0), 0.08, 0.06, 0.10, "gilded", null, 10)
		oval(sp + Vector3(0, 0.45, 0), Vector3(0.11, 0.16, 0.11), "neon_amber", null, 10)
		light(sp + Vector3(-0.22, 0.56, 0), Color("ff9e2c"), 1.65, 6.2)

	# 2F Balcony & Gabled Timber Roof Overhang (NO flat slab!)
	floor_slab(6.6, 9.2, -9.0, 2.4, 3.4, "mahogany")
	# Detailed balustrade with turned posts, newel finials & handrail
	for z_p in [-8.8, -6.4, -4.0, -1.6, 0.8, 2.2]:
		box(Vector3(6.72, 3.92, z_p), Vector3(0.11, 1.04, 0.11), "mahogany")
		oval(Vector3(6.72, 4.49, z_p), Vector3(0.10, 0.12, 0.10), "gilded", null, 10)
	for i in 22:
		var zb := -8.6 + i * 0.50
		tube(Vector3(6.72, 3.40, zb), Vector3(6.72, 4.38, zb), 0.018, 0.018, "brass", null, 6)
	rod(Vector3(6.72, 4.38, -8.8), Vector3(6.72, 4.38, 2.3), 0.075, "mahogany")
	collision(Vector3(6.68, 3.95, -3.3), Vector3(0.12, 1.1, 11.4))

	# === 2F ROOM 204: GABLE-CEILING ROOM WITH 45° CHAMFERED CORNERS & PITCHED SLATE ROOF ===
	var st204 := {
		"skin": "amber_plaster",
		"floor": "timber",
		"ceiling": "slats",
		"beam": "mahogany",
		"wainscot": "mahogany",
		"wainscot_h": 1.02,
		"panels": true,
		"base": "mahogany",
		"rail": "mahogany",
		"crown": "mahogany",
		"casing": "mahogany",
	}
	var ops204 := {
		"w": [{"a": -2.0, "b": -0.4, "top": 2.40, "kind": "door"}],
	}
	room_shell(9.2, 12.8, -4.2, 2.2, 3.4, 3.3, st204, ops204, {
		"ceiling": "gable",
		"rise": 0.90,
		"chamfer": 0.42,
		"ext": {"w": "amber_plaster"},
		"ext_casing": "mahogany",
	})
	# Full pitched slate roof crowning the entire 2F East Wing & Balcony!
	gable_roof(6.4, 13.0, -9.2, 2.6, 6.85, 1.95, "z", "slate_roof", 0.45, "amber_plaster", "mahogany", 3.4)
	# Balcony timber support columns up to the roof eaves
	for z_col in [-8.8, -4.0, 2.2]:
		tube(Vector3(6.72, 4.45, z_col), Vector3(6.72, 6.85, z_col), 0.07, 0.06, "mahogany", null, 8)
	light(Vector3(11.0, 6.1, -1.0), Color("ff9e32"), 1.85, 6.4)
	door_plaque(Vector3(9.06, 5.12, -2.28), -PI * 0.5, true)

	# Hinged 4-Panel Mahogany Door for Room 204 sealed behind deep Crimson Portal + Crystalline Black Amber!
	var d204_body := hinged_door(Vector3(9.2, 3.4, -1.98), 1.56, 2.38, Vector3(0, 0, 1), "panel", "mahogany", "brass")
	var amber_seal := Node3D.new()
	amber_seal.position = Vector3(9.02, 4.60, -1.2)
	add_child(amber_seal)
	box(Vector3(0.04, 0.0, 0.0), Vector3(0.06, 2.24, 1.48), "crimson_portal", false, amber_seal)
	PropsKit.amber_cluster(self, Vector3(-0.10, -0.45, 0.54), Vector3(0.82, 1.10, 0.80), amber_seal, false)
	PropsKit.amber_cluster(self, Vector3(-0.10, 0.48, -0.52), Vector3(0.80, 1.15, 0.80), amber_seal, false)
	light(Vector3(8.1, 4.75, -1.2), Color("ff3222"), 2.1, 6.4)

	var door204 := LockedDoor.new()
	door204.uid = "door_motel_204_amber"
	door204.required_item = "amber_solvent"
	door204.prompt_text = "检查 204 室猩红黑琥珀封门"
	door204.locked_hint = "门框被滚烫的猩红黑琥珀膜封死，散发着压迫的低鸣。（需后期带回：工业热融溶剂）"
	door204.unlock_toast = "热融溶剂嘶嘶冒烟，黑琥珀与猩红封膜崩裂——204 室打开了。"
	door204.unlock_flag = "motel_204_melted"
	door204.open_offset = Vector3.ZERO
	door204.open_rotation_y = -PI * 0.55
	door204.position = Vector3(8.72, 4.65, -1.2)
	add_child(door204)
	door204.configure_body(d204_body, amber_seal)
	door204.sync_state(game)
	door204.bind_to(self)

	# Room 204 Interior: Desk, detailed Cassette Recorder (Truth Evidence #1) & crystal formations
	box(Vector3(11.6, 3.82, -1.2), Vector3(1.06, 0.80, 1.75), "mahogany", true)
	box(Vector3(11.6, 4.24, -1.2), Vector3(1.14, 0.06, 1.84), "timber")
	PropsKit.amber_cluster(self, Vector3(12.2, 4.8, -2.9), Vector3(1.1, 1.5, 1.0), null, true)
	var tape := PickupItem.new()
	tape.uid = "pickup_oath_tape"
	tape.item_id = "oath_tape"
	tape.set_flag_on_pickup = "truth_evidence_oath"
	tape.toast_override = "回收关键证物：《维护员誓词与异议录音》（1/3）"
	tape.position = Vector3(11.38, 4.27, -1.2)
	add_child(tape)
	PropsKit.cassette_recorder_prop(self, tape)
	tape.sync_state(game)
	tape.bind_to(self)

func _build_north_gate_tram_and_horizon() -> void:
	# North Highway Gate with steel overhead gantry truss
	for x in [4.5, 8.0]:
		tube(Vector3(x, 0.0, -11.5), Vector3(x, 3.7, -11.5), 0.12, 0.12, "rust_iron")
	rod(Vector3(4.5, 3.65, -11.5), Vector3(8.0, 3.65, -11.5), 0.14, "rust_iron")
	rod(Vector3(4.5, 3.25, -11.5), Vector3(8.0, 3.25, -11.5), 0.08, "rust_iron")
	rod(Vector3(4.5, 1.25, -11.5), Vector3(8.0, 1.25, -11.5), 0.09, "oxide")
	box(Vector3(6.25, 3.62, -11.40), Vector3(1.25, 0.22, 0.12), "ice")
	spot_light(Vector3(6.25, 3.45, -11.2), Vector3(6.25, 0.0, -8.8), Color("cfe0dd"), 3.6, 9.5, 52.0, true)

	var gate_portal := LevelPortal.new()
	gate_portal.uid = "portal_motel_highway_gate"
	gate_portal.required_item = "motel_gate_key"
	gate_portal.prompt_text = "开启公路道闸 GATE-01，前往锈铁老街"
	gate_portal.locked_hint = "公路道闸挂着重锁「GATE-01」。钥匙在室内 101 室的圆桌上。"
	gate_portal.target_level = "02_town"
	gate_portal.target_spawn = "from_motel"
	gate_portal.travel_toast = "穿过雾区公路道闸，抵达第 2 章：锈铁老街与地下矿轨。"
	gate_portal.position = Vector3(6.25, 1.25, -11.1)
	add_child(gate_portal)
	gate_portal.bind_to(self)

	# South-West Courtyard Mine-Rail Tram Stop with corrugated shelter canopy!
	box(Vector3(4.2, 0.20, 8.6), Vector3(3.6, 0.40, 1.6), "cement", true)
	for xp in [2.6, 5.8]:
		tube(Vector3(xp, 0.40, 9.25), Vector3(xp, 2.95, 9.25), 0.06, 0.06, "rust_iron", null, 8)
	shed_roof(2.5, 5.9, 7.8, 9.4, 2.75, 3.15, "s", "corrugated", 0.22, "rust_iron", true)
	box(Vector3(4.2, 1.35, 9.15), Vector3(0.86, 1.48, 0.28), "steel")
	box(Vector3(4.2, 1.75, 8.99), Vector3(0.58, 0.22, 0.05), "neon_amber")
	light(Vector3(4.2, 2.6, 8.4), Color("ffaa47"), 1.35, 5.2)

	var tram_stop := LevelPortal.new()
	tram_stop.uid = "tram_motel_stop"
	tram_stop.is_tram_station = true
	tram_stop.station_id = "01_motel"
	tram_stop.required_flag = "tram_powered"
	tram_stop.prompt_text = "呼叫矿轨电车（跨图往返）"
	tram_stop.locked_hint = "矿轨电车站台尚未通电，需要到第 2 章地下变电所合闸。"
	tram_stop.position = Vector3(4.2, 1.35, 8.6)
	add_child(tram_stop)
	tram_stop.bind_to(self)

	PropsKit.industrial_skyline(self, -34.0, -18.0, 7, 8.2)
	PropsKit.power_pole_line(self, [Vector3(14.0, 0.0, -18.0), Vector3(14.0, 0.0, -4.0), Vector3(14.0, 0.0, 10.0)])

func get_title_camera_transform() -> Dictionary:
	return {"pos": Vector3(-8.0, 1.60, 1.45), "look_at": Vector3(-8.0, 1.75, -6.9), "fov": 68.0}

func get_audio_profile() -> Dictionary:
	return {
		"rain_db": -12.0,
		"shelter_db": -22.0,
		"air_db": -23.0,
		"emitters": [
			{"id": "amber_204_hum", "clip": "motor", "pos": Vector3(9.0, 4.6, -1.2), "reach": 8.0, "unit": 2.0, "db": -15.0},
			{"id": "ritual_static", "clip": "static", "pos": Vector3(1.2, 1.3, -4.8), "reach": 6.5, "unit": 1.6, "db": -19.0},
		],
	}

func zone_at(p: Vector3) -> String:
	if p.x < -9.8:
		return "苍白松旅馆 · 101 室"
	if p.x < -4.6 and p.z >= 1.8:
		return "苍白松旅馆 · 值班接待室"
	if p.x < -6.2 and p.z < 1.8:
		return "苍白松旅馆 · 拱顶墨绿长廊"
	if p.x < 2.2:
		return "苍白松旅馆 · 洗消仪式走廊"
	if p.y > 2.6:
		if p.x > 9.1:
			return "苍白松旅馆 · 204 室"
		return "苍白松旅馆 · 琥珀雾阶梯廊"
	if p.x > 8.5 and p.z > 2.1:
		return "加油站 · 地下储油井"
	return "雾中雨夜 · 苍白松外院"

func viewmodel_light(p: Vector3) -> Color:
	if p.x < 2.2 and p.x > -6.2 and p.z < -2.8:
		return Color("ff8070")
	if p.y > 2.4:
		return Color("ffb052")
	return Color("ffcf96")

func update_atmosphere(cam_pos: Vector3, delta: float) -> void:
	flicker_clock += delta
	if is_instance_valid(neon_light):
		var pulse := 1.0 if sin(flicker_clock * 11.0) + sin(flicker_clock * 27.0) > -1.45 else 0.42
		neon_light.light_energy = 2.4 * pulse
	var is_outdoor := cam_pos.x > 2.3 and cam_pos.y < 2.8 and not (cam_pos.x > 8.5 and cam_pos.z > 2.2)
	var is_amber_stairs := cam_pos.x > 6.4 and cam_pos.y >= 1.4 and cam_pos.z < 2.6
	outdoor_mix = lerpf(outdoor_mix, 0.96 if is_outdoor else 0.04, 1.0 - exp(-delta * 4.5))
	amber_atrium_mix = lerpf(amber_atrium_mix, 1.0 if is_amber_stairs else 0.0, 1.0 - exp(-delta * 4.0))

	var base_fog_col := Color("16181a").lerp(Color("424b4c"), outdoor_mix)
	var final_fog_col := base_fog_col.lerp(Color("8a5418"), amber_atrium_mix)
	var base_fog_dens := lerpf(0.18, 0.78, outdoor_mix)
	air.fog_light_color = final_fog_col
	air.fog_density = lerpf(base_fog_dens, 0.88, amber_atrium_mix)
	air.fog_depth_begin = lerpf(2.8, 1.6, amber_atrium_mix)
	air.fog_depth_end = lerpf(24.0, 14.5, amber_atrium_mix)
	air.ambient_light_energy = lerpf(0.06, 0.24, outdoor_mix)

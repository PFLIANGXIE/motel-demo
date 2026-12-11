extends BaseLevel
## Chapter 1: Pale Pine Motel — Indoor-first Bloodborne/Dreamcore horror opening -> Outdoor foggy Rust-Belt reveal

var neon_light: OmniLight3D = null
var courtyard_exit_door: LockedDoor = null
var flicker_clock := 0.0
var amber_atrium_mix := 0.0

func construct() -> void:
	setup_sky("15191d", "495252", "3f4748", 0.20)
	air.ambient_light_color = Color("7b807d")
	air.ambient_light_energy = 0.06

	# Configure wet asphalt reflections for the outdoor courtyard wing
	var wet_mat := palette["wet_asphalt"] as ShaderMaterial
	wet_mat.set_shader_parameter("lamp_a", Vector3(4.5, 5.6, 5.5))
	wet_mat.set_shader_parameter("lamp_a_color", Vector3(0.76, 0.14, 0.10))
	wet_mat.set_shader_parameter("lamp_b", Vector3(9.0, 4.8, -1.5))
	wet_mat.set_shader_parameter("lamp_b_color", Vector3(0.70, 0.36, 0.08))
	wet_mat.set_shader_parameter("lamp_c", Vector3(6.0, 3.6, -11.0))
	wet_mat.set_shader_parameter("lamp_c_color", Vector3(0.30, 0.38, 0.38))

	# Spawns: Default is INDOORS (Iosefka's Clinic style dark motel duty room!)
	add_spawn("default", Vector3(-8.0, 0.05, 5.8), 0.0, 0.0)
	add_spawn("from_town", Vector3(6.2, 0.05, -9.2), PI, 0.0)
	add_spawn("tram_arrival", Vector3(3.8, 0.05, 7.6), 0.0, 0.0)

	_build_indoor_duty_reception()
	_build_indoor_green_sconce_corridor()
	_build_indoor_room101_spotlight()
	_build_indoor_ritual_brick_hallway()
	_build_outdoor_courtyard_and_oil_pit()
	_build_amber_fog_stairs_and_2f_room204()
	_build_north_gate_tram_and_horizon()

	# Rain strictly confined to open outdoor courtyard (x: 2.6..9.4)
	add_rain(Vector3(6.0, 8.2, -1.5), Vector3(3.4, 0.1, 10.0), 260)
	add_mist_plane(Vector3(6.2, 1.8, -13.2), Vector2(22.0, 5.0), 0.44, 1.3)
	add_mist_plane(Vector3(6.5, 1.3, 10.8), Vector2(16.0, 3.8), 0.36, 4.1)

func _build_indoor_duty_reception() -> void:
	# === STARTING ROOM: ENCLOSED MOTEL RECEPTION (x: -11.4..-4.6, z: 1.8..7.8, y: 0..3.4) ===
	floor_slab(-11.4, -4.6, 1.8, 7.8, 0.0, "dark_carpet")
	floor_slab(-11.5, -4.5, 1.7, 7.9, 3.4, "mahogany")
	wall("z", 7.8, -11.4, -4.6, 0.0, 3.4, "green_wallpaper", "mahogany", 1.05)
	wall("x", -11.4, 1.8, 7.8, 0.0, 3.4, "green_wallpaper", "mahogany", 1.05)
	wall("x", -4.6, 1.8, 7.8, 0.0, 3.4, "green_wallpaper", "mahogany", 1.05)
	# North wall with central archway (x: -9.1..-6.9) leading into the Green Sconce Corridor
	wall("z", 1.8, -11.4, -9.1, 0.0, 3.4, "green_wallpaper", "mahogany", 1.05)
	wall("z", 1.8, -6.9, -4.6, 0.0, 3.4, "green_wallpaper", "mahogany", 1.05)
	wall("z", 1.8, -9.1, -6.9, 2.55, 3.4, "mahogany")
	# Ornate mahogany door frame trim
	for x_tr in [-9.1, -6.9]:
		box(Vector3(x_tr, 1.28, 1.8), Vector3(0.18, 2.56, 0.28), "mahogany")
	box(Vector3(-8.0, 2.58, 1.8), Vector3(2.4, 0.18, 0.30), "mahogany")

	# Dark walnut counter on west side, frozen clock, brass desk lamp casting tight warm pool
	box(Vector3(-10.1, 0.54, 4.8), Vector3(0.95, 1.08, 3.6), "mahogany", true)
	box(Vector3(-10.1, 1.10, 4.8), Vector3(1.08, 0.08, 3.72), "cream")
	PropsKit.desk_lamp(self, Vector3(-10.0, 1.14, 6.0), Color("ffbe6b"), 1.85)
	PropsKit.wall_clock(self, Vector3(-11.24, 2.28, 4.8), PI * 0.5)
	# Brass key board behind counter
	box(Vector3(-11.26, 1.60, 3.4), Vector3(0.08, 0.90, 1.25), "mahogany")
	for row in 2:
		for col in 4:
			box(Vector3(-11.20, 1.80 - row * 0.32, 2.98 + col * 0.28), Vector3(0.04, 0.08, 0.04), "brass")
	# Single dim overhead ceiling cone right above starting room
	PropsKit.ceiling_pendant_cone(self, Vector3(-8.0, 2.92, 4.8), Color("f2d7a4"), 2.1, 7.2, true)

	# Document 1: Motel Ledger on desk
	var ledger := DocumentProp.new()
	ledger.uid = "doc_motel_ledger"
	ledger.doc_id = "motel_ledger"
	ledger.doc_title = "苍白松旅馆登记簿（1988年10月）"
	ledger.doc_meta = "第1章 · 苍白松值班接待室"
	ledger.doc_body = "【1988 年 10 月 17 日 · 秋祭封镇前夜】\n\n101 室 · 玛莎·韦尔 —— 已自愿签字 / 品相：极佳 / 留存。\n204 室 · 异议者 #07 —— 拒绝签字，企图炸毁公路道闸。\n\n页脚批注（字迹与你完全相同）：\n「已用深矿黑琥珀封死二楼 204 室。通往室外前院的洗消走廊门磁锁已启用，合上走廊尽头电闸即可出门；道闸钥匙 GATE-01 落在 101 室。」"
	ledger.prompt_text = "翻阅《苍白松旅馆登记簿》"
	ledger.position = Vector3(-9.82, 1.18, 4.9)
	add_child(ledger)
	box(Vector3.ZERO, Vector3(0.42, 0.05, 0.58), "oxide", false, ledger)
	box(Vector3(0.0, 0.03, 0.0), Vector3(0.36, 0.02, 0.50), "paper", false, ledger)
	ledger.bind_to(self)

	# Pickup 1: Industrial Crowbar resting near doorway
	var bar := PickupItem.new()
	bar.uid = "pickup_motel_crowbar"
	bar.item_id = "crowbar"
	bar.auto_equip = true
	bar.toast_override = "已取得：工业撬棍（按 1 装备，左键挥击）"
	bar.position = Vector3(-9.2, 0.55, 2.55)
	add_child(bar)
	tube(Vector3(0.0, -0.46, 0.0), Vector3(0.08, 0.46, 0.0), 0.028, 0.028, "rust_iron", bar, 6)
	tube(Vector3(0.08, 0.46, 0.0), Vector3(0.18, 0.37, 0.0), 0.026, 0.015, "black_amber", bar, 6)
	bar.sync_state(game)
	bar.bind_to(self)

	# Pickup 2: Room 101 Brass Key on counter
	var key101 := PickupItem.new()
	key101.uid = "pickup_room_101_key"
	key101.item_id = "room_101_key"
	key101.toast_override = "已取得：101 室黄铜房卡钥匙"
	key101.position = Vector3(-9.82, 1.18, 3.85)
	add_child(key101)
	box(Vector3.ZERO, Vector3(0.18, 0.035, 0.09), "brass", false, key101)
	key101.sync_state(game)
	key101.bind_to(self)

func _build_indoor_green_sconce_corridor() -> void:
	# === ICONIC DREAMCORE GREEN WALLPAPER & MAHOGANY SCONCE CORRIDOR (x: -9.8..-6.2, z: -6.8..1.8) ===
	floor_slab(-9.8, -6.2, -6.8, 1.8, 0.0, "dark_carpet")
	# Stepped mahogany coffered ceiling!
	floor_slab(-9.9, -6.1, -6.9, 1.9, 3.35, "mahogany")
	for x_step in [-9.45, -6.55]:
		box(Vector3(x_step, 3.12, -2.5), Vector3(0.55, 0.36, 8.6), "mahogany")
	box(Vector3(-8.0, 3.24, -2.5), Vector3(2.3, 0.14, 8.6), "mahogany")

	# West wall with Room 101 doorway (z: -3.2..-1.7)
	wall("x", -9.8, -6.8, -3.2, 0.0, 3.35, "green_wallpaper", "mahogany", 1.05)
	wall("x", -9.8, -1.7, 1.8, 0.0, 3.35, "green_wallpaper", "mahogany", 1.05)
	wall("x", -9.8, -3.2, -1.7, 2.38, 3.35, "green_wallpaper")
	# East wall with archway into Ritual Brick Hallway (z: -6.0..-3.6)
	wall("x", -6.2, -6.8, -6.0, 0.0, 3.35, "green_wallpaper", "mahogany", 1.05)
	wall("x", -6.2, -3.6, 1.8, 0.0, 3.35, "green_wallpaper", "mahogany", 1.05)
	wall("x", -6.2, -6.0, -3.6, 2.55, 3.35, "green_wallpaper")
	# North dead-end focal wall with ominous framed diorama/painting!
	wall("z", -6.8, -9.8, -6.2, 0.0, 3.35, "green_wallpaper", "mahogany", 1.05)
	box(Vector3(-8.0, 1.88, -6.68), Vector3(1.55, 1.65, 0.14), "mahogany")
	box(Vector3(-8.0, 1.88, -6.62), Vector3(1.32, 1.42, 0.06), "coal")
	# Eerie miniature crimson-lit shrine glimpse inside the frame
	PropsKit.amber_cluster(self, Vector3(-8.0, 1.72, -6.54), Vector3(0.42, 0.55, 0.20), null, false)
	light(Vector3(-8.0, 1.95, -6.25), Color("ff9e4a"), 0.85, 3.2)

	# Symmetrical Brass + Frosted White Globe Sconces (signature look!)
	for z_s in [-0.2, -4.6]:
		PropsKit.wall_globe_sconce(self, Vector3(-9.68, 2.28, z_s), Vector3.RIGHT, Color("fff0d4"), 1.35, 5.6)
		PropsKit.wall_globe_sconce(self, Vector3(-6.32, 2.28, z_s), Vector3.LEFT, Color("fff0d4"), 1.35, 5.6)

func _build_indoor_room101_spotlight() -> void:
	# === ROOM 101: LOW-CEILING RED-WALLPAPER SPOTLIGHT ROOM (x: -15.6..-9.8, z: -5.4..0.4) ===
	floor_slab(-15.6, -9.8, -5.4, 0.4, 0.0, "mahogany")
	floor_slab(-15.7, -9.7, -5.5, 0.5, 3.05, "dark_concrete")
	wall("x", -15.6, -5.4, 0.4, 0.0, 3.05, "red_wallpaper", "mahogany", 0.92)
	wall("z", -5.4, -15.6, -9.8, 0.0, 3.05, "red_wallpaper", "mahogany", 0.92)
	wall("z", 0.4, -15.6, -9.8, 0.0, 3.05, "red_wallpaper", "mahogany", 0.92)

	# Locked Door to Room 101 (requires room_101_key)
	var d101_body := StaticBody3D.new()
	d101_body.collision_layer = 1
	d101_body.position = Vector3(-9.8, 0.0, -2.45)
	add_child(d101_body)
	box(Vector3(0.0, 1.18, 0.0), Vector3(0.14, 2.36, 1.48), "mahogany", false, d101_body)
	box(Vector3(0.09, 1.06, 0.46), Vector3(0.06, 0.06, 0.06), "brass", false, d101_body)
	collision(Vector3(0.0, 1.18, 0.0), Vector3(0.24, 2.36, 1.50), Vector3.ZERO, d101_body)

	var door101 := LockedDoor.new()
	door101.uid = "door_motel_101"
	door101.required_item = "room_101_key"
	door101.prompt_text = "尝试打开 101 室房门"
	door101.locked_hint = "101 室锁着。去接待室柜台找标号「101」的黄铜房卡钥匙。"
	door101.unlock_toast = "黄铜钥匙转动——101 室门开了。"
	door101.open_offset = Vector3(-0.65, 0.0, -1.08)
	door101.open_rotation_y = PI * 0.45
	door101.position = Vector3(-9.52, 1.2, -2.45)
	add_child(door101)
	door101.configure_body(d101_body)
	door101.sync_state(game)
	door101.bind_to(self)

	# Central round table & 4 chairs lit by a single harsh overhead bulb (corners stay pitch dark!)
	PropsKit.dining_table_set(self, Vector3(-12.7, 0.0, -2.5))
	PropsKit.ceiling_pendant_cone(self, Vector3(-12.7, 2.65, -2.5), Color("ffdcab"), 2.9, 6.2, true)
	# Eerie porcelain mug + Black Amber smudge in center of table
	cylinder(Vector3(-12.55, 0.84, -2.35), 0.06, 0.13, "bone", null, 10)
	# Blocked dusty windows on far west wall
	for z_w in [-3.6, -1.4]:
		box(Vector3(-15.48, 1.68, z_w), Vector3(0.08, 1.10, 1.15), "coal")
		box(Vector3(-15.44, 1.68, z_w), Vector3(0.04, 0.92, 0.96), "glass")

	# Pickup 3: Highway Gate Key GATE-01 on center round table
	var gate_key := PickupItem.new()
	gate_key.uid = "pickup_motel_gate_key"
	gate_key.item_id = "motel_gate_key"
	gate_key.toast_override = "已取得：苍白松道闸钥匙 GATE-01（可开启室外北侧公路道闸）"
	gate_key.position = Vector3(-12.95, 0.80, -2.45)
	add_child(gate_key)
	box(Vector3.ZERO, Vector3(0.20, 0.035, 0.10), "brass", false, gate_key)
	cylinder(Vector3(-0.08, 0.02, 0.0), 0.045, 0.025, "brass", gate_key, 10)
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
	letter.position = Vector3(-12.48, 0.78, -2.72)
	add_child(letter)
	box(Vector3.ZERO, Vector3(0.28, 0.02, 0.38), "paper", false, letter)
	letter.bind_to(self)

func _build_indoor_ritual_brick_hallway() -> void:
	# === BRICK RITUAL / LAUNDRY WAITING HALLWAY (x: -6.2..2.2, z: -6.8..-2.8) ===
	# Directly inspired by retro brick waiting room with glossy dark tiles, single cone bulb, chairs & crimson ritual seal!
	floor_slab(-6.2, 2.2, -6.8, -2.8, 0.0, "dark_tile")
	floor_slab(-6.3, 2.3, -6.9, -2.7, 3.4, "dirty_brick")
	wall("z", -6.8, -6.2, 2.2, 0.0, 3.4, "dirty_brick", "trim", 0.72)
	wall("z", -2.8, -6.2, 2.2, 0.0, 3.4, "dirty_brick", "trim", 0.72)
	# East exterior exit wall with central doorway (z: -5.55..-4.05) stepping out to Courtyard!
	wall("x", 2.2, -6.8, -5.55, 0.0, 3.4, "dirty_brick", "trim", 0.72)
	wall("x", 2.2, -4.05, -2.8, 0.0, 3.4, "dirty_brick", "trim", 0.72)
	wall("x", 2.2, -5.55, -4.05, 2.40, 3.4, "dirty_brick")

	# Harsh single ceiling bulb casting a crisp pool onto dark reflective tiles
	PropsKit.ceiling_pendant_cone(self, Vector3(-1.8, 2.95, -4.8), Color("ebe2c4"), 3.2, 9.0, true)

	# Dark blue folding chairs on south wall + vintage washers (one leaking Black Amber) on north wall
	for i in 5:
		PropsKit.folding_chair(self, Vector3(-5.0 + i * 1.15, 0.0, -3.25), PI, "blue")
	for i in 3:
		PropsKit.washer_unit(self, Vector3(-4.8 + i * 1.45, 0.0, -6.25), 0.0, i == 1)

	# Glowing crimson occult ritual seals on floor & exit door!
	PropsKit.ritual_seal_decal(self, Vector3(0.4, 0.02, -4.8), 1.9, false)
	PropsKit.ritual_seal_decal(self, Vector3(2.04, 1.25, -4.8), 1.7, true, -PI * 0.5)
	light(Vector3(1.2, 1.15, -4.8), Color("ff2e24"), 1.35, 4.4)
	# Iconic red chairs flanking the ritual door
	PropsKit.folding_chair(self, Vector3(1.65, 0.0, -3.55), -PI * 0.5, "red")
	PropsKit.folding_chair(self, Vector3(1.65, 0.0, -6.05), -PI * 0.5, "red")

	# Document 3: Laundry / Cleansing Work Order on small stool
	box(Vector3(-0.6, 0.36, -6.25), Vector3(0.85, 0.72, 0.65), "timber", true)
	var wash_doc := DocumentProp.new()
	wash_doc.uid = "doc_laundry_order"
	wash_doc.doc_id = "laundry_order"
	wash_doc.doc_title = "洗消长廊清洗与门禁规程"
	wash_doc.doc_meta = "第1章 · 洗消仪式长廊"
	wash_doc.doc_body = "【维护班组内部备忘】\n\n所有新登记住客的随身衣物均在此处脱色清洗，彻底抹去 1988 年之后的一切现代标签与票据。\n东端通往室外前院的铁门已接入磁力锁：拉下北墙总闸即可释放门锁，并同时点亮二层琥珀阶梯的照明。"
	wash_doc.prompt_text = "查看《洗消长廊清洗与门禁规程》"
	wash_doc.position = Vector3(-0.6, 0.76, -6.25)
	add_child(wash_doc)
	box(Vector3.ZERO, Vector3(0.32, 0.02, 0.42), "paper", false, wash_doc)
	wash_doc.bind_to(self)

	# Mechanism: Corridor Power Breaker -> unlocks Exterior Courtyard Exit Door!
	box(Vector3(0.85, 1.45, -6.62), Vector3(0.90, 1.20, 0.24), "steel", true)
	var b_lamp := box(Vector3(0.85, 1.85, -6.46), Vector3(0.26, 0.14, 0.06), "neon_red")
	var east_breaker := Mechanism.new()
	east_breaker.uid = "mech_motel_east_power"
	east_breaker.flag_key = "motel_east_power"
	east_breaker.active_prompt = "拉下洗消长廊门禁与供电总闸"
	east_breaker.done_prompt = "门禁已释放 · 室外通电"
	east_breaker.activate_toast = "磁力锁咔哒弹开——通往室外雨夜前院的大门已经解锁！"
	east_breaker.indicator_mesh = b_lamp
	east_breaker.active_material = palette["neon_amber"]
	east_breaker.inactive_material = palette["neon_red"]
	east_breaker.position = Vector3(0.85, 1.45, -6.40)
	add_child(east_breaker)
	east_breaker.sync_state(game)
	east_breaker.bind_to(self)

	# Courtyard Exit Door (unlocked by motel_east_power flag!)
	var exit_body := StaticBody3D.new()
	exit_body.collision_layer = 1
	exit_body.position = Vector3(2.2, 0.0, -4.8)
	add_child(exit_body)
	box(Vector3(0.0, 1.20, 0.0), Vector3(0.16, 2.40, 1.50), "steel", false, exit_body)
	collision(Vector3(0.0, 1.20, 0.0), Vector3(0.24, 2.40, 1.52), Vector3.ZERO, exit_body)

	courtyard_exit_door = LockedDoor.new()
	courtyard_exit_door.uid = "door_motel_courtyard_exit"
	courtyard_exit_door.required_flag = "motel_east_power"
	courtyard_exit_door.prompt_text = "推开铁门，走向室外雨夜前院"
	courtyard_exit_door.locked_hint = "铁门被门禁磁锁死死吸住，先拉下北墙总闸释放门禁。"
	courtyard_exit_door.unlock_toast = "沉重的铁门推开——潮湿冰冷的雨雾瞬间灌了进来。"
	courtyard_exit_door.open_offset = Vector3(0.65, 0.0, 1.15)
	courtyard_exit_door.open_rotation_y = PI * 0.45
	courtyard_exit_door.position = Vector3(1.90, 1.25, -4.8)
	add_child(courtyard_exit_door)
	courtyard_exit_door.configure_body(exit_body)
	courtyard_exit_door.sync_state(game)
	courtyard_exit_door.bind_to(self)

func _build_outdoor_courtyard_and_oil_pit() -> void:
	# === OUTDOOR RAINY NEON COURTYARD (x: 2.2..13.0, z: -12.0..9.5) ===
	floor_slab(2.2, 13.0, -12.0, 9.5, 0.0, "wet_asphalt")
	box(Vector3(7.0, -0.14, -22.0), Vector3(32.0, 0.24, 20.0), "asphalt")
	# Perimeter walls & chain-link fences
	fence_span(Vector3(2.2, 0.0, 9.5), Vector3(12.8, 0.0, 9.5), 2.5, true)
	fence_span(Vector3(2.2, 0.0, -11.5), Vector3(4.5, 0.0, -11.5), 2.6, true)
	fence_span(Vector3(8.0, 0.0, -11.5), Vector3(12.8, 0.0, -11.5), 2.6, true)
	wall("x", 12.8, -11.5, 9.5, 0.0, 7.2, "brick", "cement", 0.7)
	# West exterior skin closing off indoor reception/corridor outside view
	wall("x", 2.2, -2.8, 9.5, 0.0, 3.6, "brick", "cement", 0.8)
	wall("x", 2.2, -11.5, -6.8, 0.0, 3.6, "brick", "cement", 0.8)

	# Iconic Roadside Neon Pylon Sign in courtyard
	neon_light = PropsKit.neon_motel_pylon(self, Vector3(3.6, 0.0, 5.5))

	# === GAS STATION SHED & CHAINED OIL PIT (x: 8.6..12.8, z: 2.2..8.0) ===
	floor_slab(8.6, 12.8, 2.2, 8.0, 0.02, "dark_concrete")
	floor_slab(8.5, 12.9, 2.1, 8.1, 3.4, "slats")
	wall("z", 8.0, 8.6, 12.8, 0.0, 3.4, "dirty_brick", "cement", 0.8)
	wall("z", 2.2, 8.6, 12.8, 0.0, 3.4, "dirty_brick", "cement", 0.8)
	PropsKit.ceiling_pendant_cone(self, Vector3(10.6, 2.95, 5.1), Color("bfd9d2"), 2.4, 7.2, false)
	# Vintage red fuel pump outside bay
	box(Vector3(7.6, 0.82, 5.1), Vector3(0.68, 1.64, 0.56), "red", true)
	box(Vector3(7.6, 1.25, 4.80), Vector3(0.46, 0.34, 0.05), "bone")

	# Backtracking Hook #1: Chained Steel Oil Pit Grate (requires bolt_cutters from Chapter 2!)
	var pit_body := StaticBody3D.new()
	pit_body.collision_layer = 1
	pit_body.position = Vector3(10.6, 0.04, 5.1)
	add_child(pit_body)
	box(Vector3.ZERO, Vector3(1.85, 0.12, 1.45), "rust_iron", false, pit_body)
	collision(Vector3.ZERO, Vector3(1.85, 0.14, 1.45), Vector3.ZERO, pit_body)
	var chain_seal := Node3D.new()
	chain_seal.position = Vector3(10.6, 0.14, 5.1)
	add_child(chain_seal)
	rod(Vector3(-0.85, 0.02, -0.65), Vector3(0.85, 0.02, 0.65), 0.06, "steel", chain_seal)
	rod(Vector3(-0.85, 0.02, 0.65), Vector3(0.85, 0.02, -0.65), 0.06, "steel", chain_seal)
	box(Vector3(0.0, 0.08, 0.0), Vector3(0.22, 0.24, 0.14), "brass", false, chain_seal)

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
	box(Vector3.ZERO, Vector3(0.34, 0.05, 0.26), "oxide", false, pit_doc)
	pit_doc.bind_to(self)

func _build_amber_fog_stairs_and_2f_room204() -> void:
	# === AMBER-FOG GRAND STAIRWAY & 2F CRIMSON-SEALED ROOM 204 ===
	# Inspired by golden-amber mist staircase + vivid crimson doorway!
	stairs(Vector3(7.8, 0.0, -3.5), Vector3(7.8, 3.4, -8.5), 2.1, "amber_plaster", true, "brass")
	# Warm candle/amber sconce pillars climbing the stairs
	for i in 3:
		var t := float(i) / 2.0
		var sp := Vector3(9.0, 0.8 + t * 3.0, -4.2 - t * 4.0)
		box(sp, Vector3(0.24, 0.52, 0.24), "amber_plaster")
		oval(sp + Vector3(0, 0.34, 0), Vector3(0.14, 0.20, 0.14), "neon_amber")
		light(sp + Vector3(-0.2, 0.5, 0), Color("ff9e2c"), 1.65, 6.2)

	# 2F Balcony & enclosed Amber Atrium roof overhang (x: 6.6..9.2, z: -9.0..2.4, y: 3.4)
	floor_slab(6.6, 9.2, -9.0, 2.4, 3.4, "mahogany")
	floor_slab(6.5, 13.0, -9.2, 2.6, 7.0, "amber_plaster")
	# Balcony railing overlooking courtyard
	for z_p in [-8.8, -6.4, -4.0, -1.6, 0.8, 2.2]:
		tube(Vector3(6.72, 3.4, z_p), Vector3(6.72, 4.42, z_p), 0.04, 0.04, "brass")
	rod(Vector3(6.72, 4.38, -8.8), Vector3(6.72, 4.38, 2.3), 0.065, "brass")
	collision(Vector3(6.68, 3.95, -3.3), Vector3(0.12, 1.1, 11.4))

	# === 2F ROOM 204 (x: 9.2..12.8, z: -4.2..2.2, y: 3.4..7.0) ===
	floor_slab(9.2, 12.8, -4.2, 2.2, 3.42, "timber")
	wall("z", -4.2, 9.2, 12.8, 3.4, 7.0, "amber_plaster", "mahogany", 1.0)
	wall("z", 2.2, 9.2, 12.8, 3.4, 7.0, "amber_plaster", "mahogany", 1.0)
	wall("x", 9.2, -9.0, -2.0, 3.4, 7.0, "amber_plaster", "mahogany", 1.0)
	wall("x", 9.2, -0.4, 2.2, 3.4, 7.0, "amber_plaster", "mahogany", 1.0)
	wall("x", 9.2, -2.0, -0.4, 5.80, 7.0, "amber_plaster")
	light(Vector3(11.0, 6.0, -1.0), Color("ff9e32"), 1.8, 6.2)

	# Backtracking Hook #2: Vivid Crimson + Black Amber Ritual Portal over Room 204!
	var d204_body := StaticBody3D.new()
	d204_body.collision_layer = 1
	d204_body.position = Vector3(9.2, 3.4, -1.2)
	add_child(d204_body)
	box(Vector3(0.0, 1.20, 0.0), Vector3(0.14, 2.40, 1.56), "mahogany", false, d204_body)
	collision(Vector3(0.0, 1.20, 0.0), Vector3(0.24, 2.40, 1.58), Vector3.ZERO, d204_body)

	var amber_seal := Node3D.new()
	amber_seal.position = Vector3(9.02, 4.60, -1.2)
	add_child(amber_seal)
	# Vivid glowing crimson membrane framed by pulsing Black Amber clusters!
	box(Vector3(0.04, 0.0, 0.0), Vector3(0.08, 2.24, 1.48), "crimson_portal", false, amber_seal)
	PropsKit.amber_cluster(self, Vector3(-0.10, -0.45, 0.56), Vector3(0.82, 1.15, 0.80), amber_seal, false)
	PropsKit.amber_cluster(self, Vector3(-0.10, 0.45, -0.54), Vector3(0.80, 1.15, 0.80), amber_seal, false)
	light(Vector3(8.1, 4.75, -1.2), Color("ff3222"), 2.1, 6.4)

	var door204 := LockedDoor.new()
	door204.uid = "door_motel_204_amber"
	door204.required_item = "amber_solvent"
	door204.prompt_text = "检查 204 室猩红黑琥珀封门"
	door204.locked_hint = "门框被滚烫的猩红黑琥珀膜封死，散发着压迫的低鸣。（需后期带回：工业热融溶剂）"
	door204.unlock_toast = "热融溶剂嘶嘶冒烟，黑琥珀与猩红封膜崩裂——204 室打开了。"
	door204.unlock_flag = "motel_204_melted"
	door204.open_offset = Vector3(0.65, 0.0, 1.10)
	door204.open_rotation_y = PI * 0.45
	door204.position = Vector3(8.72, 4.65, -1.2)
	add_child(door204)
	door204.configure_body(d204_body, amber_seal)
	door204.sync_state(game)
	door204.bind_to(self)

	# Inside Room 204: Truth Evidence #1 (oath_tape)
	box(Vector3(11.6, 3.84, -1.2), Vector3(1.1, 0.84, 1.8), "mahogany", true)
	PropsKit.amber_cluster(self, Vector3(12.5, 4.9, -2.8), Vector3(1.1, 1.5, 1.0), null, true)
	var tape := PickupItem.new()
	tape.uid = "pickup_oath_tape"
	tape.item_id = "oath_tape"
	tape.set_flag_on_pickup = "truth_evidence_oath"
	tape.toast_override = "回收关键证物：《维护员誓词与异议录音》（1/3）"
	tape.position = Vector3(11.35, 4.32, -1.2)
	add_child(tape)
	box(Vector3.ZERO, Vector3(0.36, 0.10, 0.24), "coal", false, tape)
	box(Vector3(0.0, 0.06, 0.0), Vector3(0.24, 0.02, 0.14), "neon_amber", false, tape)
	tape.sync_state(game)
	tape.bind_to(self)

func _build_north_gate_tram_and_horizon() -> void:
	# North Highway Gate (x: 6.2, z: -11.4)
	for x in [4.5, 8.0]:
		tube(Vector3(x, 0.0, -11.5), Vector3(x, 3.6, -11.5), 0.12, 0.12, "rust_iron")
	rod(Vector3(4.5, 3.55, -11.5), Vector3(8.0, 3.55, -11.5), 0.14, "rust_iron")
	rod(Vector3(4.5, 1.25, -11.5), Vector3(8.0, 1.25, -11.5), 0.09, "oxide")
	box(Vector3(6.25, 3.62, -11.42), Vector3(1.25, 0.22, 0.12), "ice")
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

	# South-West Courtyard Mine-Rail Tram Stop (x: 3.8, z: 8.6)
	box(Vector3(4.2, 0.20, 8.6), Vector3(3.6, 0.40, 1.6), "cement", true)
	box(Vector3(4.2, 1.35, 9.15), Vector3(0.9, 1.5, 0.30), "steel")
	box(Vector3(4.2, 1.75, 8.98), Vector3(0.62, 0.22, 0.05), "neon_amber")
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

	# Distant industrial horizon silhouettes
	PropsKit.industrial_skyline(self, -34.0, -18.0, 7, 8.2)
	PropsKit.power_pole_line(self, [Vector3(14.0, 0.0, -18.0), Vector3(14.0, 0.0, -4.0), Vector3(14.0, 0.0, 10.0)])

func get_title_camera_transform() -> Dictionary:
	# Iconic symmetrical Dreamcore Green-Wallpaper Mahogany Sconce Corridor as Title backdrop!
	return {"pos": Vector3(-8.0, 1.62, 1.5), "look_at": Vector3(-8.0, 1.72, -6.5), "fov": 68.0}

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
		return "苍白松旅馆 · 墨绿长廊"
	if p.x < 2.2:
		return "苍白松旅馆 · 洗消仪式走廊"
	if p.y > 2.6:
		if p.x > 9.1:
			return "苍白松旅馆 · 204 室"
		return "苍白松旅馆 · 琥珀雾阶梯廊"
	if p.x > 8.5 and p.z > 2.1:
		return "加油站 · 地下储油井"
	return "雾中雨夜 · 苍白松外院"

func update_atmosphere(cam_pos: Vector3, delta: float) -> void:
	flicker_clock += delta
	if is_instance_valid(neon_light):
		var pulse := 1.0 if sin(flicker_clock * 11.0) + sin(flicker_clock * 27.0) > -1.45 else 0.42
		neon_light.light_energy = 2.4 * pulse
	var is_outdoor := cam_pos.x > 2.3 and cam_pos.y < 2.8 and not (cam_pos.x > 8.5 and cam_pos.z > 2.2)
	var is_amber_stairs := cam_pos.x > 6.4 and cam_pos.y >= 1.4 and cam_pos.z < 2.6
	outdoor_mix = lerpf(outdoor_mix, 0.96 if is_outdoor else 0.04, 1.0 - exp(-delta * 4.5))
	amber_atrium_mix = lerpf(amber_atrium_mix, 1.0 if is_amber_stairs else 0.0, 1.0 - exp(-delta * 4.0))

	# Dramatic dark indoor ambient vs foggy grey courtyard vs golden-amber misty 2F atrium!
	var base_fog_col := Color("16181a").lerp(Color("424b4c"), outdoor_mix)
	var final_fog_col := base_fog_col.lerp(Color("8a5418"), amber_atrium_mix)
	var base_fog_dens := lerpf(0.18, 0.78, outdoor_mix)
	air.fog_light_color = final_fog_col
	air.fog_density = lerpf(base_fog_dens, 0.88, amber_atrium_mix)
	air.fog_depth_begin = lerpf(2.8, 1.6, amber_atrium_mix)
	air.fog_depth_end = lerpf(24.0, 14.5, amber_atrium_mix)
	air.ambient_light_energy = lerpf(0.055, 0.24, outdoor_mix)

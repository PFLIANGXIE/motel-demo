extends BaseLevel
## Chapter 1 Vertical Slice: Pale Pine Motel & Foggy Highway (U-shaped 2-story Rust-Belt box-garden)

var neon_light: OmniLight3D = null
var east_power_lights: Array[OmniLight3D] = []
var flicker_clock := 0.0

func construct() -> void:
	setup_sky("1c2226", "57605f", "495252", 0.36)
	palette["office_paint"] = SurfacePalette.make_room_paint(palette, "867b6d", 0.0, 3.4, Vector4(-11.2, -4.8, -0.5, 6.8), 0.25)
	palette["room101_paint"] = SurfacePalette.make_room_paint(palette, "7d847c", 0.0, 3.4, Vector4(4.8, 11.2, -4.8, 1.2), 0.23)
	palette["room204_paint"] = SurfacePalette.make_room_paint(palette, "6e655c", 3.4, 6.8, Vector4(4.8, 11.2, -3.8, 2.2), 0.28)

	# Configure wet asphalt shader reflections to match neon pylon, 204 amber glow & north gate floodlight
	var wet_mat := palette["wet_asphalt"] as ShaderMaterial
	wet_mat.set_shader_parameter("lamp_a", Vector3(-6.75, 5.8, 7.6))
	wet_mat.set_shader_parameter("lamp_a_color", Vector3(0.75, 0.16, 0.10))
	wet_mat.set_shader_parameter("lamp_b", Vector3(4.5, 4.6, -0.8))
	wet_mat.set_shader_parameter("lamp_b_color", Vector3(0.62, 0.34, 0.09))
	wet_mat.set_shader_parameter("lamp_c", Vector3(1.5, 3.8, -11.0))
	wet_mat.set_shader_parameter("lamp_c_color", Vector3(0.32, 0.40, 0.38))

	# Spawns
	add_spawn("default", Vector3(0.0, 0.05, 9.8), 0.0, 0.03)
	add_spawn("from_town", Vector3(1.5, 0.05, -9.2), PI, 0.0)
	add_spawn("tram_arrival", Vector3(-7.6, 0.05, -9.0), -PI * 0.65, 0.0)

	_build_forecourt_and_perimeter()
	_build_west_wing_office_and_laundry()
	_build_east_wing_1f_room101_and_gas()
	_build_east_wing_2f_balcony_and_room204()
	_build_north_gate_and_tram()
	_build_distant_rustbelt_horizon()

	# Weather & Mist layers (rain confined to open courtyard so interiors stay dry)
	add_rain(Vector3(-1.2, 8.2, 0.0), Vector3(3.3, 0.1, 11.2), 260)
	add_mist_plane(Vector3(0.0, 1.8, -13.5), Vector2(26.0, 5.0), 0.40, 1.3)
	add_mist_plane(Vector3(0.0, 1.2, -4.5), Vector2(12.0, 2.8), 0.20, 3.7)
	add_mist_plane(Vector3(0.0, 1.4, 14.5), Vector2(24.0, 4.2), 0.36, 5.1)

	_refresh_east_power(bool(game.state.get_flag("motel_east_power", false)))

func _build_forecourt_and_perimeter() -> void:
	floor_slab(-12.0, 12.0, -12.0, 12.0, 0.0, "wet_asphalt")
	# Outer highway asphalt extending into fog
	box(Vector3(0.0, -0.14, -22.0), Vector3(36.0, 0.24, 20.0), "asphalt")
	box(Vector3(0.0, -0.14, 21.0), Vector3(36.0, 0.24, 18.0), "asphalt")

	# Perimeter fences & side walls
	fence_span(Vector3(-11.5, 0.0, 11.8), Vector3(11.5, 0.0, 11.8), 2.5, true)
	fence_span(Vector3(-11.5, 0.0, -11.5), Vector3(-0.3, 0.0, -11.5), 2.6, true)
	fence_span(Vector3(3.3, 0.0, -11.5), Vector3(11.5, 0.0, -11.5), 2.6, true)
	wall("x", -11.4, -11.5, 11.8, 0.0, 4.0, "brick", "cement", 0.7)
	wall("x", 11.4, -11.5, 11.8, 0.0, 7.2, "brick", "cement", 0.7)

	# Roadside Pale Pine Neon Pylon Sign (iconic visual anchor!)
	neon_light = PropsKit.neon_motel_pylon(self, Vector3(-7.6, 0.0, 7.6))
	# Parking lot wheel stops & weathered concrete curb
	for z in [-3.0, 0.5, 4.0]:
		box(Vector3(-2.6, 0.08, z), Vector3(1.6, 0.16, 0.22), "cement", true)
	# Overhead sagging cables crossing courtyard
	for z_wire in [-4.5, 3.2]:
		var a := Vector3(-4.8, 3.55, z_wire)
		var b := Vector3(4.8, 6.65, z_wire - 0.8)
		var mid := (a + b) * 0.5 - Vector3.UP * 0.75
		rod(a, mid, 0.024, "coal")
		rod(mid, b, 0.024, "coal")

func _build_west_wing_office_and_laundry() -> void:
	# === FRONT DESK OFFICE (x: -11.2..-4.8, z: -0.5..6.8) ===
	floor_slab(-11.2, -4.8, -0.5, 6.8, 0.02, "motel_carpet")
	floor_slab(-11.4, -4.5, -7.8, 7.0, 3.45, "slats")
	wall("z", 6.8, -11.2, -4.8, 0.0, 3.45, "office_paint", "motel_wood", 1.1)
	wall("z", -0.5, -11.2, -4.8, 0.0, 3.45, "office_paint", "motel_wood", 1.1)
	# Courtyard facade with doorway (z: 2.0..3.6) and glowing reception window (z: 4.1..6.1)
	wall("x", -4.8, -0.5, 2.0, 0.0, 3.45, "cladding", "motel_wood", 1.0)
	wall("x", -4.8, 2.0, 3.6, 2.45, 3.45, "cladding")
	wall("x", -4.8, 3.6, 6.8, 0.0, 1.05, "cladding", "cement", 0.6)
	wall("x", -4.8, 3.6, 6.8, 2.55, 3.45, "cladding")
	box(Vector3(-4.8, 1.80, 5.2), Vector3(0.06, 1.50, 3.0), "glass")
	# Awning + red OFFICE neon bar
	box(Vector3(-4.2, 2.65, 3.0), Vector3(1.4, 0.14, 7.6), "rust_iron")
	box(Vector3(-3.65, 3.15, 2.8), Vector3(0.14, 0.44, 2.6), "coal")
	box(Vector3(-3.56, 3.15, 2.8), Vector3(0.05, 0.24, 2.2), "neon_red")
	light(Vector3(-3.1, 2.85, 2.8), Color("ff5c42"), 1.65, 6.5)

	# Reception counter, clock frozen at 10:42, desk lamp, key rack
	box(Vector3(-8.4, 0.55, 2.8), Vector3(0.95, 1.10, 4.2), "motel_wood", true)
	box(Vector3(-8.4, 1.12, 2.8), Vector3(1.12, 0.08, 4.35), "cream")
	PropsKit.desk_lamp(self, Vector3(-8.2, 1.16, 4.15), Color("ffc97a"), 1.35)
	PropsKit.wall_clock(self, Vector3(-11.12, 2.35, 2.8), PI * 0.5)
	# Brass key board mounted on back wall
	box(Vector3(-11.12, 1.65, 1.1), Vector3(0.08, 0.95, 1.4), "timber")
	for row in 2:
		for col in 4:
			box(Vector3(-11.06, 1.85 - row * 0.34, 0.62 + col * 0.32), Vector3(0.04, 0.09, 0.05), "brass")
	strip(Vector3(-7.6, 3.28, 3.0), Color("ffd194"), 7.5, false)

	# Document 1: Pale Pine Ledger
	var ledger := DocumentProp.new()
	ledger.uid = "doc_motel_ledger"
	ledger.doc_id = "motel_ledger"
	ledger.doc_title = "苍白松旅馆登记簿（1988年10月）"
	ledger.doc_meta = "第1章 · 苍白松旅馆前台"
	ledger.doc_body = "【1988 年 10 月 17 日 · 秋祭封镇前夜】\n\n101 室 · 玛莎·韦尔 —— 已自愿签字 / 品相：极佳 / 留存。\n102 室 · 汉森夫妇 —— 品相：良 / 移交三号洗煤厂注浆。\n204 室 · 异议者 #07 —— 拒绝签字，企图炸毁公路道闸。\n\n页脚批注（字迹与你完全相同）：\n「已将 204 室门缝以深矿黑琥珀封死，待后期取工业热融溶剂复查。夜班员把道闸钥匙 GATE-01 落在 101 室，东翼电闸在洗衣房北墙。」"
	ledger.prompt_text = "翻阅《苍白松旅馆登记簿》"
	ledger.position = Vector3(-8.12, 1.18, 2.6)
	add_child(ledger)
	box(Vector3.ZERO, Vector3(0.42, 0.05, 0.58), "oxide", false, ledger)
	box(Vector3(0.0, 0.03, 0.0), Vector3(0.36, 0.02, 0.50), "paper", false, ledger)
	ledger.bind_to(self)

	# Pickup 1: Industrial Crowbar leaning beside counter
	var bar := PickupItem.new()
	bar.uid = "pickup_motel_crowbar"
	bar.item_id = "crowbar"
	bar.auto_equip = true
	bar.toast_override = "已取得：工业撬棍（按 1 装备，左键挥击）"
	bar.position = Vector3(-7.5, 0.55, 0.4)
	add_child(bar)
	tube(Vector3(0.0, -0.46, 0.0), Vector3(0.08, 0.46, 0.0), 0.028, 0.028, "rust_iron", bar, 6)
	tube(Vector3(0.08, 0.46, 0.0), Vector3(0.18, 0.37, 0.0), 0.026, 0.015, "black_amber", bar, 6)
	bar.sync_state(game)
	bar.bind_to(self)

	# Pickup 2: Room 101 Key on counter
	var key101 := PickupItem.new()
	key101.uid = "pickup_room_101_key"
	key101.item_id = "room_101_key"
	key101.toast_override = "已取得：101 室黄铜房卡钥匙"
	key101.position = Vector3(-8.12, 1.18, 1.55)
	add_child(key101)
	box(Vector3.ZERO, Vector3(0.16, 0.03, 0.09), "brass", false, key101)
	key101.sync_state(game)
	key101.bind_to(self)

	# === LAUNDROMAT (x: -11.2..-4.8, z: -7.5..-0.7) ===
	floor_slab(-11.2, -4.8, -7.5, -0.7, 0.02, "terrazzo")
	wall("z", -7.5, -11.2, -4.8, 0.0, 3.45, "ceramic", "trim", 0.8)
	wall("x", -4.8, -7.5, -5.1, 0.0, 3.45, "brick", "cement", 0.8)
	wall("x", -4.8, -3.5, -0.7, 0.0, 3.45, "brick", "cement", 0.8)
	wall("x", -4.8, -5.1, -3.5, 2.45, 3.45, "brick")
	strip(Vector3(-8.0, 3.28, -4.1), Color("c4ded4"), 8.0, false)
	# Overhead rusted water pipes
	for x_p in [-10.4, -9.8]:
		tube(Vector3(x_p, 2.85, -7.3), Vector3(x_p, 2.85, -0.9), 0.08, 0.08, "oxide")
	# Row of 4 vintage washers — #3 leaking Black Amber!
	for i in 4:
		PropsKit.washer_unit(self, Vector3(-10.55, 0.02, -6.2 + i * 1.45), PI * 0.5, i == 2)
	# Laundry sorting table & work order document
	box(Vector3(-7.4, 0.44, -2.0), Vector3(1.6, 0.88, 0.78), "timber", true)
	var wash_doc := DocumentProp.new()
	wash_doc.uid = "doc_laundry_order"
	wash_doc.doc_id = "laundry_order"
	wash_doc.doc_title = "自助洗衣房清洗规程"
	wash_doc.doc_meta = "第1章 · 苍白松洗衣房"
	wash_doc.doc_body = "【维护班组内部备忘】\n\n所有新登记住客的随身衣物必须经 3 号滚筒高热脱色，彻底洗去 1988 年之后的一切现代标签、票据与气味。\n注：3 号机排水口最近频繁渗出黑琥珀，说明地下矿脉压力正在上升。拉下北墙总闸可恢复东翼供电。"
	wash_doc.prompt_text = "查看《自助洗衣房清洗规程》"
	wash_doc.position = Vector3(-7.4, 0.92, -2.0)
	add_child(wash_doc)
	box(Vector3.ZERO, Vector3(0.32, 0.02, 0.42), "paper", false, wash_doc)
	wash_doc.bind_to(self)

	# Mechanism: East Wing Power Breaker on North wall of Laundromat
	box(Vector3(-7.8, 1.45, -7.32), Vector3(0.95, 1.25, 0.24), "steel", true)
	var b_lamp := box(Vector3(-7.8, 1.85, -7.17), Vector3(0.24, 0.14, 0.06), "neon_red")
	var east_breaker := Mechanism.new()
	east_breaker.uid = "mech_motel_east_power"
	east_breaker.flag_key = "motel_east_power"
	east_breaker.active_prompt = "拉下东翼客房配电总闸"
	east_breaker.done_prompt = "东翼供电已恢复"
	east_breaker.activate_toast = "配电箱发出低沉嗡鸣——东翼 101 室与二层连廊的灯亮起来了。"
	east_breaker.indicator_mesh = b_lamp
	east_breaker.active_material = palette["neon_amber"]
	east_breaker.inactive_material = palette["neon_red"]
	east_breaker.position = Vector3(-7.8, 1.45, -7.12)
	add_child(east_breaker)
	east_breaker.activated.connect(func(_g): _refresh_east_power(true))
	east_breaker.sync_state(game)
	east_breaker.bind_to(self)

func _build_east_wing_1f_room101_and_gas() -> void:
	# === EAST WING 1F: ROOM 101 (x: 4.8..11.2, z: -4.8..1.2) ===
	floor_slab(4.8, 11.2, -4.8, 1.2, 0.02, "timber")
	wall("z", -4.8, 4.8, 11.2, 0.0, 3.4, "room101_paint", "motel_wood", 1.0)
	wall("z", 1.2, 4.8, 11.2, 0.0, 3.4, "room101_paint", "motel_wood", 1.0)
	wall("x", 4.8, -4.8, -2.55, 0.0, 3.4, "brick", "cement", 0.7)
	wall("x", 4.8, -1.05, 1.2, 0.0, 3.4, "brick", "cement", 0.7)
	wall("x", 4.8, -2.55, -1.05, 2.38, 3.4, "brick")

	# Locked Door for Room 101 (uses room_101_key)
	var d101_body := StaticBody3D.new()
	d101_body.collision_layer = 1
	d101_body.position = Vector3(4.8, 0.0, -1.8)
	add_child(d101_body)
	box(Vector3(0.0, 1.18, 0.0), Vector3(0.14, 2.36, 1.48), "motel_wood", false, d101_body)
	box(Vector3(-0.09, 1.05, 0.45), Vector3(0.06, 0.06, 0.06), "brass", false, d101_body)
	collision(Vector3(0.0, 1.18, 0.0), Vector3(0.24, 2.36, 1.50), Vector3.ZERO, d101_body)

	var door101 := LockedDoor.new()
	door101.uid = "door_motel_101"
	door101.required_item = "room_101_key"
	door101.prompt_text = "尝试打开 101 室房门"
	door101.locked_hint = "101 室锁着。去西侧前台找找标号「101」的房卡钥匙。"
	door101.unlock_toast = "黄铜钥匙转动——101 室门开了。"
	door101.open_offset = Vector3(0.65, 0.0, -1.10)
	door101.open_rotation_y = -PI * 0.45
	door101.position = Vector3(4.55, 1.2, -1.8)
	add_child(door101)
	door101.configure_body(d101_body)
	door101.sync_state(game)
	door101.bind_to(self)

	# Room 101 Interior: Motel bed, desk, lamp, unsent letter & Highway Gate Key
	PropsKit.motel_bed(self, Vector3(9.4, 0.02, -3.2), -PI * 0.5)
	box(Vector3(8.5, 0.42, 0.45), Vector3(1.8, 0.84, 0.85), "motel_wood", true)
	var r101_lamp := PropsKit.desk_lamp(self, Vector3(9.1, 0.84, 0.45), Color("ffcf87"), 1.6)
	east_power_lights.append(r101_lamp)
	# Crooked framed picture on wall
	var frame := box(Vector3(11.12, 1.85, -1.2), Vector3(0.06, 0.72, 1.05), "brass")
	frame.rotation.x = 0.09
	box(Vector3(11.08, 1.85, -1.2), Vector3(0.03, 0.58, 0.90), "amber_crust")

	# Pickup 3: Highway Gate Key GATE-01 on Room 101 desk
	var gate_key := PickupItem.new()
	gate_key.uid = "pickup_motel_gate_key"
	gate_key.item_id = "motel_gate_key"
	gate_key.toast_override = "已取得：苍白松道闸钥匙 GATE-01（可开启北侧公路道闸）"
	gate_key.position = Vector3(8.15, 0.89, 0.45)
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
	letter.prompt_text = "阅读桌上的《未寄出的遗书》"
	letter.position = Vector3(8.62, 0.88, 0.42)
	add_child(letter)
	box(Vector3.ZERO, Vector3(0.28, 0.02, 0.38), "paper", false, letter)
	letter.bind_to(self)

	# === EAST WING 1F SOUTH: GAS STATION BAY & CHAINED OIL PIT (x: 4.8..11.2, z: 1.5..6.8) ===
	floor_slab(4.8, 11.2, 1.5, 6.8, 0.02, "cement")
	wall("z", 6.8, 4.8, 11.2, 0.0, 3.4, "brick", "cement", 0.9)
	wall("x", 4.8, 1.5, 2.8, 0.0, 3.4, "brick", "cement", 0.8)
	wall("x", 4.8, 5.4, 6.8, 0.0, 3.4, "brick", "cement", 0.8)
	wall("x", 4.8, 2.8, 5.4, 2.6, 3.4, "brick")
	strip(Vector3(8.0, 3.24, 4.1), Color("d4e2dc"), 7.2, false)
	# Vintage gas pump outside bay
	box(Vector3(3.6, 0.82, 4.2), Vector3(0.68, 1.64, 0.56), "red", true)
	box(Vector3(3.6, 1.25, 3.90), Vector3(0.46, 0.34, 0.05), "bone")

	# Backtracking Hook #1: Chained Steel Oil Pit Grate (requires bolt_cutters from Chapter 2!)
	var pit_body := StaticBody3D.new()
	pit_body.collision_layer = 1
	pit_body.position = Vector3(8.4, 0.04, 4.2)
	add_child(pit_body)
	box(Vector3.ZERO, Vector3(1.85, 0.12, 1.45), "rust_iron", false, pit_body)
	collision(Vector3.ZERO, Vector3(1.85, 0.14, 1.45), Vector3.ZERO, pit_body)
	var chain_seal := Node3D.new()
	chain_seal.position = Vector3(8.4, 0.14, 4.2)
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
	pit_lock.position = Vector3(8.4, 0.35, 4.2)
	add_child(pit_lock)
	pit_lock.configure_body(pit_body, chain_seal)
	pit_lock.sync_state(game)
	pit_lock.bind_to(self)

	# Hidden reward inside oil pit (accessible once grate slides aside)
	var pit_doc := DocumentProp.new()
	pit_doc.uid = "doc_oil_pit_escape"
	pit_doc.doc_id = "oil_pit_escape"
	pit_doc.doc_title = "《逃离黑珀镇失败记录》"
	pit_doc.doc_meta = "支线回溯 · 加油站地下储油井"
	pit_doc.doc_body = "【加油站老吉姆藏下的防水笔记】\n\n十月十八日凌晨，我们三辆卡车冲过 47 号公路雾墙，但开了四十分钟却从南口又绕回了苍白松的霓虹灯下。\n雾不是天气——只要深井里的黑琥珀核心还在运转，所有签过名或参与维护的人都离不开半岛。想真正打破循环，必须找回被镇子抹掉的三件原始异议证物。"
	pit_doc.prompt_text = "取出井口下的防水档案袋"
	pit_doc.position = Vector3(8.4, 0.18, 4.2)
	add_child(pit_doc)
	box(Vector3.ZERO, Vector3(0.34, 0.05, 0.26), "oxide", false, pit_doc)
	pit_doc.bind_to(self)

func _build_east_wing_2f_balcony_and_room204() -> void:
	# Exterior iron staircase from 1F forecourt up to 2F balcony
	stairs(Vector3(3.4, 0.0, -5.2), Vector3(3.4, 3.4, -9.8), 1.9, "steel", true, "rust_iron")

	# 2F Timber Balcony overlooking the entire courtyard!
	floor_slab(2.3, 4.9, -10.2, 6.8, 3.4, "motel_wood")
	# Balcony railing overlooking courtyard (west edge x = 2.38)
	for z_post in [-10.0, -7.5, -5.0, -2.5, 0.0, 2.5, 5.0, 6.6]:
		tube(Vector3(2.38, 3.4, z_post), Vector3(2.38, 4.45, z_post), 0.038, 0.038, "rust_iron")
	rod(Vector3(2.38, 4.40, -10.0), Vector3(2.38, 4.40, 6.7), 0.065, "rust_iron")
	rod(Vector3(2.38, 3.92, -10.0), Vector3(2.38, 3.92, 6.7), 0.04, "coal")
	collision(Vector3(2.34, 3.95, -1.6), Vector3(0.12, 1.1, 16.8))
	# Balcony roof overhang & ceiling lamps
	floor_slab(2.2, 11.4, -10.3, 7.0, 6.85, "slats")
	for z_l in [-6.5, 1.5]:
		box(Vector3(3.5, 6.68, z_l), Vector3(0.32, 0.12, 0.32), "warm")
		east_power_lights.append(light(Vector3(3.5, 6.3, z_l), Color("ffcf91"), 1.45, 7.2))

	# === 2F ROOM 204 (x: 4.8..11.2, z: -3.8..2.2, y: 3.4..6.8) ===
	floor_slab(4.8, 11.2, -3.8, 2.2, 3.42, "timber")
	wall("z", -3.8, 4.8, 11.2, 3.4, 6.85, "room204_paint", "motel_wood", 1.0)
	wall("z", 2.2, 4.8, 11.2, 3.4, 6.85, "room204_paint", "motel_wood", 1.0)
	wall("x", 4.8, -3.8, -1.55, 3.4, 6.85, "brick", "cement", 0.7)
	wall("x", 4.8, -0.05, 2.2, 3.4, 6.85, "brick", "cement", 0.7)
	wall("x", 4.8, -1.55, -0.05, 5.75, 6.85, "brick")
	# Decorative sealed adjacent 2F facade walls
	wall("x", 4.8, -10.2, -3.8, 3.4, 6.85, "brick", "cement", 0.7)
	wall("x", 4.8, 2.2, 6.8, 3.4, 6.85, "brick", "cement", 0.7)
	light(Vector3(7.8, 5.9, -0.8), Color("ff9d3b"), 1.6, 6.5)

	# Backtracking Hook #2: Room 204 Pulsing Black Amber Seal!
	var d204_body := StaticBody3D.new()
	d204_body.collision_layer = 1
	d204_body.position = Vector3(4.8, 3.4, -0.8)
	add_child(d204_body)
	box(Vector3(0.0, 1.18, 0.0), Vector3(0.14, 2.36, 1.48), "motel_wood", false, d204_body)
	collision(Vector3(0.0, 1.18, 0.0), Vector3(0.24, 2.36, 1.50), Vector3.ZERO, d204_body)

	var amber_seal := Node3D.new()
	amber_seal.position = Vector3(4.62, 4.55, -0.8)
	add_child(amber_seal)
	box(Vector3.ZERO, Vector3(0.24, 2.20, 1.58), "black_amber", false, amber_seal)
	PropsKit.amber_cluster(self, Vector3(-0.12, -0.35, 0.45), Vector3(0.9, 1.1, 0.9), amber_seal, false)
	PropsKit.amber_cluster(self, Vector3(-0.10, 0.42, -0.42), Vector3(0.85, 1.15, 0.85), amber_seal, false)
	light(Vector3(3.9, 4.7, -0.8), Color("f5952e"), 1.55, 5.4)

	var door204 := LockedDoor.new()
	door204.uid = "door_motel_204_amber"
	door204.required_item = "amber_solvent"
	door204.prompt_text = "检查 204 室黑琥珀封层"
	door204.locked_hint = "门缝被深矿黑琥珀厚厚封死，散发着温热的脉动。（需后期带回：工业热融溶剂）"
	door204.unlock_toast = "热融溶剂嘶嘶冒烟，黑琥珀结晶崩裂溶解——204 室打开了。"
	door204.unlock_flag = "motel_204_melted"
	door204.open_offset = Vector3(0.65, 0.0, 1.10)
	door204.open_rotation_y = PI * 0.45
	door204.position = Vector3(4.35, 4.65, -0.8)
	add_child(door204)
	door204.configure_body(d204_body, amber_seal)
	door204.sync_state(game)
	door204.bind_to(self)

	# Room 204 Interior: Dissident's struggle + Truth Evidence #1 (oath_tape)
	box(Vector3(8.8, 3.84, -0.8), Vector3(1.2, 0.84, 1.9), "motel_wood", true)
	# Overturned chair & amber seeping down back wall
	var chair := box(Vector3(7.1, 3.72, -2.1), Vector3(0.55, 0.85, 0.55), "timber")
	chair.rotation = Vector3(1.15, 0.4, 0.25)
	PropsKit.amber_cluster(self, Vector3(10.8, 4.8, -2.4), Vector3(1.2, 1.6, 1.1), null, true)

	var tape := PickupItem.new()
	tape.uid = "pickup_oath_tape"
	tape.item_id = "oath_tape"
	tape.set_flag_on_pickup = "truth_evidence_oath"
	tape.toast_override = "回收关键证物：《维护员誓词与异议录音》（1/3）"
	tape.position = Vector3(8.55, 4.32, -0.8)
	add_child(tape)
	box(Vector3.ZERO, Vector3(0.36, 0.10, 0.24), "coal", false, tape)
	box(Vector3(0.0, 0.06, 0.0), Vector3(0.24, 0.02, 0.14), "neon_amber", false, tape)
	tape.sync_state(game)
	tape.bind_to(self)

func _build_north_gate_and_tram() -> void:
	# North Highway Gate (x: 1.5, z: -11.4)
	for x in [-0.25, 3.25]:
		tube(Vector3(x, 0.0, -11.5), Vector3(x, 3.6, -11.5), 0.12, 0.12, "rust_iron")
	rod(Vector3(-0.25, 3.55, -11.5), Vector3(3.25, 3.55, -11.5), 0.14, "rust_iron")
	rod(Vector3(-0.25, 1.25, -11.5), Vector3(3.25, 1.25, -11.5), 0.09, "oxide")
	box(Vector3(1.5, 3.62, -11.42), Vector3(1.25, 0.22, 0.12), "ice")
	spot_light(Vector3(1.5, 3.45, -11.2), Vector3(1.5, 0.0, -8.8), Color("cfe0dd"), 3.6, 9.5, 52.0, true)

	var gate_portal := LevelPortal.new()
	gate_portal.uid = "portal_motel_highway_gate"
	gate_portal.required_item = "motel_gate_key"
	gate_portal.prompt_text = "开启公路道闸 GATE-01，前往锈铁老街"
	gate_portal.locked_hint = "公路道闸挂着重锁「GATE-01」。前台登记簿提到钥匙落在东翼 101 室。"
	gate_portal.target_level = "02_town"
	gate_portal.target_spawn = "from_motel"
	gate_portal.travel_toast = "穿过雾区公路道闸，抵达第 2 章：锈铁老街。"
	gate_portal.position = Vector3(1.5, 1.25, -11.1)
	add_child(gate_portal)
	gate_portal.bind_to(self)

	# North-West Mine-Rail Tram Stop (x: -7.8, z: -10.4)
	box(Vector3(-7.8, 0.20, -10.4), Vector3(5.2, 0.40, 2.2), "cement", true)
	for x_p in [-10.0, -5.6]:
		tube(Vector3(x_p, 0.40, -11.2), Vector3(x_p, 3.1, -11.2), 0.08, 0.08, "rust_iron")
	box(Vector3(-7.8, 3.15, -10.5), Vector3(5.4, 0.16, 2.4), "rust_iron")
	box(Vector3(-7.8, 1.35, -11.0), Vector3(0.9, 1.5, 0.32), "steel")
	box(Vector3(-7.8, 1.75, -10.82), Vector3(0.62, 0.24, 0.05), "neon_amber")
	light(Vector3(-7.8, 2.85, -10.4), Color("ffba6b"), 1.35, 5.8)

	var tram_stop := LevelPortal.new()
	tram_stop.uid = "tram_motel_stop"
	tram_stop.is_tram_station = true
	tram_stop.station_id = "01_motel"
	tram_stop.required_flag = "tram_powered"
	tram_stop.prompt_text = "呼叫矿轨电车（跨图往返）"
	tram_stop.locked_hint = "矿轨电车站台尚未通电，需要到锈铁老街变电所合闸。"
	tram_stop.position = Vector3(-7.8, 1.35, -10.65)
	add_child(tram_stop)
	tram_stop.bind_to(self)

func _build_distant_rustbelt_horizon() -> void:
	PropsKit.industrial_skyline(self, -34.0, -24.0, 7, 8.2)
	PropsKit.industrial_skyline(self, 30.0, -20.0, 5, 10.0)
	PropsKit.power_pole_line(self, [Vector3(-12.5, 0.0, -18.0), Vector3(-12.5, 0.0, -4.0), Vector3(-12.5, 0.0, 12.0)])
	PropsKit.power_pole_line(self, [Vector3(12.8, 0.0, -18.0), Vector3(12.8, 0.0, -4.0), Vector3(12.8, 0.0, 12.0)])

func _refresh_east_power(powered: bool) -> void:
	for lamp in east_power_lights:
		if is_instance_valid(lamp):
			lamp.light_energy = 1.45 if powered else 0.15

func get_title_camera_transform() -> Dictionary:
	return {"pos": Vector3(-0.8, 2.35, 10.6), "look_at": Vector3(-1.2, 2.85, -2.8), "fov": 72.0}

func get_audio_profile() -> Dictionary:
	return {
		"rain_db": -12.5,
		"shelter_db": -22.0,
		"air_db": -24.0,
		"emitters": [
			{"id": "amber_204_hum", "clip": "motor", "pos": Vector3(4.6, 4.6, -0.8), "reach": 7.5, "unit": 1.8, "db": -15.5},
			{"id": "laundry_fan", "clip": "fan", "pos": Vector3(-8.0, 2.7, -4.1), "reach": 7.0, "unit": 1.7, "db": -17.0},
		],
	}

func zone_at(p: Vector3) -> String:
	if p.y > 2.6:
		if p.x > 4.7 and p.z > -3.9 and p.z < 2.3:
			return "苍白松旅馆 · 204 室"
		return "苍白松旅馆 · 二层连廊"
	if p.x < -4.7 and p.z > -0.6 and p.z < 6.9:
		return "苍白松旅馆 · 前台"
	if p.x < -4.7 and p.z < -0.6 and p.z > -7.6:
		return "苍白松旅馆 · 自助洗衣房"
	if p.x > 4.7 and p.z > -4.9 and p.z < 1.3:
		return "苍白松旅馆 · 101 室"
	if p.x > 4.7 and p.z >= 1.3 and p.z < 6.9:
		return "加油站小店 · 地下储油井"
	if p.x < -4.5 and p.z < -8.5:
		return "矿轨电车站台"
	return "雾中公路 · 苍白松汽车旅馆"

func update_atmosphere(cam_pos: Vector3, delta: float) -> void:
	flicker_clock += delta
	if is_instance_valid(neon_light):
		var pulse := 1.0 if sin(flicker_clock * 11.0) + sin(flicker_clock * 27.0) > -1.45 else 0.42
		neon_light.light_energy = 2.4 * pulse
	var in_office := cam_pos.x < -4.8 and cam_pos.z > -0.5 and cam_pos.z < 6.8 and cam_pos.y < 3.2
	var in_laundry := cam_pos.x < -4.8 and cam_pos.z < -0.7 and cam_pos.z > -7.5 and cam_pos.y < 3.2
	var in_east_1f := cam_pos.x > 4.8 and cam_pos.z > -4.8 and cam_pos.z < 6.8 and cam_pos.y < 3.2
	var in_204 := cam_pos.x > 4.8 and cam_pos.z > -3.8 and cam_pos.z < 2.2 and cam_pos.y >= 3.2
	var target := 0.05 if (in_office or in_laundry or in_east_1f or in_204) else 0.96
	outdoor_mix = lerpf(outdoor_mix, target, 1.0 - exp(-delta * 4.0))
	air.fog_density = lerpf(0.15, 0.82, outdoor_mix)
	air.ambient_light_energy = lerpf(0.20, 0.34, outdoor_mix)

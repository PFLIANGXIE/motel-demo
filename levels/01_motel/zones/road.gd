extends MotelZone

const Scenery := preload("res://world_kit/scenery_kit.gd")

var neon: OmniLight3D
var gate_lamp: MeshInstance3D
var gate_light: SpotLight3D

func build() -> void:
	_yard()
	_highway()
	_shop()
	_trench()
	_tram()

func _yard() -> void:
	w.floor_slab(2.2, 14, -15.5, 12, 0, "wet_asphalt")
	w.fence_span(Vector3(2.2, 0, 7.8), Vector3(2.2, 0, 12))
	w.fence_span(Vector3(14, 0, 9), Vector3(14, 0, 12))
	w.fence_span(Vector3(14, 0, -15.5), Vector3(14, 0, -11))
	w.fence_span(Vector3(2.2, 0, 12), Vector3(14, 0, 12), 2.45)
	# Painted yellow/black safety curb along the south mine-rail platform boundary
	w.box(Vector3(8.1, 0.015, 11.72), Vector3(11.4, 0.03, 0.16), "road_stripe")
	# Isolated drab decorative cargo crates tucked safely against the 3.46m west brick wall
	PropsKit.scene_crate(w, Vector3(2.82, 0, -12.75), 0.06, Vector3(0.84, 0.72, 0.84))
	PropsKit.scene_crate(w, Vector3(2.85, 0, -13.68), -0.10, Vector3(0.76, 0.64, 0.76))
	w.facade_dressing("x", 2.2, -15.4, -11.76, 0, 3.46, 1)
	w.facade_window("x", 2.2, -13.47, 1.15, 1.9, 1.5, 1, true)
	neon = PropsKit.neon_motel_pylon(w, Vector3(3.4, 0, 4.85))
	PropsKit.lettering(w, Vector3(4.25, 5.85, 4.637), "PALE PINE", 0.041, Color("231510")).rotation.y = PI
	PropsKit.lettering(w, Vector3(4.25, 4.50, 4.676), "M O T E L", 0.028, Color("160e09")).rotation.y = PI
	PropsKit.pump_canopy(w, Vector3(9.38, 0, -0.14))
	Scenery.build_motel_surroundings(w)
	w.add_mist_plane(Vector3(9.57, 1.7, -23.8), Vector2(26, 6.4), 0.44, 1.3)
	w.add_mist_plane(Vector3(7.8, 1.4, 15.6), Vector2(24.0, 4.8), 0.40, 4.1)
	# Vertical rain has no lateral drift. Open rectangles exclude canopies and eaves.
	for rect: Rect2 in [Rect2(2.84, -14.94, 8.18, 8.43), Rect2(4.35, -6.51, 6.67, 3.02),
			Rect2(2.82, -3.12, 4.34, 10.02), Rect2(7.16, 3.23, 3.88, 3.67),
			Rect2(2.87, 6.90, 8.15, 2.29), Rect2(7.69, -30.1, 5.62, 14.8)]:
		var center := rect.get_center()
		var drops := w.add_rain(Vector3(center.x, 9.2, center.y), Vector3(rect.size.x/2, 0.05, rect.size.y/2), ceili(rect.get_area()*2.65))
		drops.direction = Vector3.DOWN
		drops.spread = 0
		drops.name = "ExteriorRain%d" % w.get_tree().get_nodes_in_group("motel_rain").size()
		drops.add_to_group("motel_rain")

func _highway() -> void:
	w.fence_span(Vector3(7.2, 0, -15.5), Vector3(8.0, 0, -15.5))
	w.fence_span(Vector3(11.5, 0, -15.5), Vector3(14, 0, -15.5))
	# Concrete curb line flanking checkpoint road approach
	w.box(Vector3(9.75, 0.015, -14.85), Vector3(3.4, 0.03, 0.16), "road_stripe")
	gate_lamp = PropsKit.crossing(w, Vector3(9.75, 0, -15.5))
	gate_light = w.spot_light(Vector3(9.75, 3.12, -15.12), Vector3(9.75, 0, -12.6), Color("cfe0dd"), 3.1, 8.6, 54.0, true)
	var portal := LevelPortal.new()
	portal.required_item = "motel_gate_key"
	portal.required_flag = "highway_power"
	portal.barrier = gate_lamp.get_meta("arm")
	portal.prompt_text = "检查道闸机箱"
	portal.locked_hint = "没有通电。"
	portal.item_locked_hint = "锁上了。"
	portal.target_level = "02_town"
	portal.target_spawn = "from_motel"
	portal.travel_toast = "穿过了雾中的公路道闸。"
	bind(portal, "portal_motel_highway_gate", Vector3(9.75, 1.25, -15.06))

func _shop() -> void:
	var st := decor("hall_plaster", "terrazzo", true)
	w.room_shell(14, 21, -6, 1.8, 0, 3.5, st, {"w": [opening(-3.87), window(-0.6, 2.8)], "n": [opening(17.3)]},
		{"ceiling": "beams", "chamfer": 0.36, "ext": {"w": "brick"}})
	PropsKit.plate(w, Vector3(13.82, 2.94, -3.87), -PI/2, "便利店  /  24 H", 2.35)
	w.facade_dressing("x", 14, -2.95, 1.74, 0, 3.47, -1)
	door("store", Vector3(14, 0, -3.87), Vector3.BACK, 1, "推开木门")
	for x: float in [15.78, 18.04]:
		PropsKit.shelf(w, Vector3(x, 0, 1.27), PI, "market")
	PropsKit.shelf(w, Vector3(20.44, 0, -3.94), -PI/2, "market")
	PropsKit.reception_counter(w, Vector3(17.0, 0, -0.94), -PI/2, 2.74)
	w.strip(Vector3(17.65, 3.03, -3.05), Color("b2dee1"), 7.7)
	PropsKit.desk_lamp(w, Vector3(16.1, 1.135, -1.07), Color("fbb769"))
	doc("dispatch", Vector3(17.0, 1.135, -1.14), "柜台收货单", "便利店",
		"10 月 17 日　道闸备用瓷管熔断器一箱，先搁在货架旁。值班亭墙上的旧芯昨夜被人拆走了。\n\n那人临走时念叨，说看见自己的车从雾里开回来，驾驶座却是空的。", "paper", "看台上的收货单")
	PropsKit.plate(w, Vector3(17.3, 2.84, -5.84), 0, "值班亭  /  电源", 1.88)
	var lid := PropsKit.crate(w, Vector3(19.73, 0, -1.16))
	PropsKit.plate(w, Vector3(20.84, 1.36, -1.16), -PI/2, "GATE-01")
	w.light(Vector3(19.33, 1.82, -1.48), Color("ffb055"), 1.18, 4.65)
	var pry := mechanism("pry_store", Vector3(19.73, 0.7, -1.16), "store_open", "撬开钉死的木箱", "钉板松脱了。")
	pry.required_item = "crowbar"
	pry.locked_hint = "钉死了。"
	strike_target(pry, Vector3(1.26, 0.2, 0.86))
	var fuse := pickup("pickup_main_fuse", "main_fuse", Vector3(19.62, 0.517, -1.26))
	var cells := pickup("pickup_store_battery", "dry_battery", Vector3(19.75, 0.517, -0.93), 2)
	reveal(pry, [fuse, cells], lid)

	w.room_shell(14, 21, -11, -6, 0, 3.5, decor("green_wallpaper", "dark_tile", true),
		{"w": [window(-8.6, 2.5)], "s": [opening(17.3)], "n": [window(15.86, 2.02)]},
		{"ceiling": "coffered", "trim_only": ["s"], "ext": {"w": "brick", "n": "brick"}})
	w.facade_dressing("x", 14, -10.9, -6.09, 0, 3.52, -1)
	door("booth", Vector3(17.3, 0, -6), Vector3.RIGHT, 1, "推开铁门", true)
	PropsKit.desk(w, Vector3(15.11, 0, -8.72), PI/2, "steel")
	PropsKit.desk_lamp(w, Vector3(15.24, 0.82, -8.22))
	PropsKit.rotary_phone(w, Vector3(15.25, 0.82, -9.22), PI/2)
	PropsKit.vintage_wood_chair(w, Vector3(16.19, 0, -8.76), -PI/2)
	PropsKit.plate(w, Vector3(19.93, 1.76, -10.84), 0, "47  /  主回路", 1.25)
	var lamp := PropsKit.breaker_cabinet(w, Vector3(18.65, 1.41, -10.86))
	var power := mechanism("highway_breaker", Vector3(18.65, 1.42, -10.47), "highway_power", "检查墙上闸盒", "卡上瓷管后，窗外道闸的黄灯亮了起来。", lamp)
	consume(power, "main_fuse", "缺了保险丝。")
	var mounted := PropsKit.mount(w, Vector3(18.65, 1.22, -10.54))
	mounted.set_meta("dynamic", true)
	PropsKit.fuse(w, mounted)
	mounted.visible = state.get_flag("highway_power")
	power.activated.connect(func(_game):
		mounted.show()
		var end := mounted.position
		mounted.position += Vector3(0.12, -0.16, 0.73)
		InteractionMotion.motion(mounted).tween_property(mounted, "position", end, 0.33)
	)
	power.activated.connect(_power_lights)
	_power_lights()
	w.light(Vector3(18.58, 2.44, -9.71), Color("b7dfdc"), 1.31, 5.2)

func _power_lights(_game = null) -> void:
	var powered := bool(state.get_flag("highway_power"))
	gate_lamp.material_override = w.palette["neon_amber" if powered else "neon_red"]
	gate_light.light_energy = 4.2 if powered else 0.74

func _trench() -> void:
	var st := decor("dirty_brick", "dark_concrete", true)
	w.room_shell(14, 21, 1.8, 9, 0, 3.5, st, {"w": [arch(5.4, 3.68)]},
		{"ceiling": "beams", "floor": false, "trim_only": ["n"], "skip": ["e"], "ext": {"w": "brick", "s": "brick"}})
	# The garage slab is split around a real open maintenance trench.
	for span: Vector2 in [Vector2(1.8, 4.41), Vector2(6.39, 9)]:
		w.floor_slab(14, 21, span.x, span.y, 0, "dark_concrete")
		var z := span.y if span.x < 4.0 else span.x
		w.wall("z", z, 15.75, 21, -1.45, 0, "cement")
		w.balustrade(Vector3(15.78, 0, z), Vector3(20.87, 0, z), true)
	w.floor_slab(14, 15.75, 4.41, 6.39, 0, "dark_concrete")
	w.floor_slab(15.75, 21, 4.41, 6.39, -1.45, "steel")
	w.stairs(Vector3(18.45, -1.45, 5.4), Vector3(15.75, 0, 5.4), 1.93, "steel", false)
	w.wall_run("x", 21, 1.8, 9, -1.45, 4.95, st, [opening(5.4)], [-1.0])
	PropsKit.plate(w, Vector3(13.83, 3.12, 5.4), -PI/2, "SERVICE  /  检修", 2.56)
	PropsKit.plate(w, Vector3(20.84, 1.67, 5.4), -PI/2, "OIL   /   B1", 1.76)
	PropsKit.vessel(w, Vector3(18.72, 0, 3.03), 0.52, 1.66)
	PropsKit.vessel(w, Vector3(19.95, 0, 3.13), 0.45, 1.39, "blue")
	PropsKit.shelf(w, Vector3(17.85, 0, 8.39), PI, "supply")
	# Isolated decorative cargo stack in far south-east repair bay corner (far from any interactive crate)
	PropsKit.scene_crate(w, Vector3(19.95, 0.0, 7.95), 0.14, Vector3(0.84, 0.72, 0.84))
	PropsKit.scene_crate(w, Vector3(19.90, 0.72, 7.98), -0.22, Vector3(0.68, 0.58, 0.68))
	w.strip(Vector3(16.31, 3.08, 5.4), Color("94bdd1"), 7.1)
	w.light(Vector3(19.76, 0.51, 5.44), Color("ff8b44"), 1.58, 4.18)
	var gate := PropsKit.chain_gate(w, Vector3(20.9, -1.45, 5.4))
	var d := LockedDoor.new()
	d.required_item = "bolt_cutters"
	d.prompt_text = "检查铁链锁住的铁栅"
	d.locked_hint = "铁链锁着。"
	d.unlock_toast = "锈链应声断在地沟里。"
	d.unlock_flag = "motel_oil_pit_opened"
	var block := StaticBody3D.new()
	w.add_child(block)
	w.collision(Vector3(20.9, -0.25, 5.4), Vector3(0.16, 2.37, 1.49), Vector3.ZERO, block)
	d.configure_body(block, gate)
	bind(d, "door_motel_oil_pit", Vector3(20.78, -0.29, 5.4))
	w.room_shell(21, 26.7, 2.75, 8.05, -1.45, 3.45, st, {"w": [opening(5.4)]}, {"ceiling": "beams", "trim_only": ["w"], "chamfer": 0.46})
	w.shed_roof(21.11, 26.88, 2.6, 8.21, 2.26, 2.98, "w", "corrugated", 0.09, "steel")
	for z: float in [2.75, 8.05]:
		w.ceiling_haunch("z", z, 21, 26.7, 2, 1 if z < 4 else -1)
	PropsKit.vessel(w, Vector3(24.9, -1.45, 4.11), 0.96, 2.67)
	PropsKit.desk(w, Vector3(24.68, -1.45, 7.25), PI, "steel")
	PropsKit.desk_lamp(w, Vector3(25.38, -0.63, 7.09), Color("efaf58"))
	w.light(Vector3(23.08, 0.79, 5.22), Color("77b2ba"), 1.65, 6.5)
	doc("oil_pit_escape", Vector3(24.66, -0.625, 7.12), "油井下的手记", "地下储油井",
		"十月十八日凌晨，三辆车冲过 47 号公路的浓雾。四十分钟后，我们还是从南口绕回了苍白松。\n\n我放干油箱，拿粉笔在胎壁画了一道白杠。天亮时油箱又满了，白杠还在。\n\n老司机说，除非找齐那三件他们不肯登记的东西——磁带、退信，还有一只表。", "crumpled", "翻看沾油的纸页", "crumpled")
	pickup("pickup_oil_cells", "dry_battery", Vector3(24.05, -0.625, 7.15), 2)

func _tram() -> void:
	w.shed_roof(3.1, 10.8, 9.62, 11.76, 2.91, 3.42, "s", "corrugated", 0.14, "rust_iron", true)
	for x: float in [3.26, 10.67]:
		w.tube(Vector3(x, 0, 11.46), Vector3(x, 3.38, 11.46), 0.078, 0.078, "rust_iron")
		w.collision(Vector3(x, 1.65, 11.46), Vector3(0.18, 3.3, 0.18))
	w.rod(Vector3(3.26, 2.65, 11.46), Vector3(10.67, 2.65, 11.46), 0.08, "rust_iron")
	PropsKit.plate(w, Vector3(6.9, 2.65, 11.39), PI, "矿轨支线  /  ST-01", 2.88)
	PropsKit.mine_tram_car(w, Vector3(7.67, 0, 13.64), PI/2)
	PropsKit.terminal(w, Vector3(6.9, 0, 11.42), state.get_flag("tram_powered"))
	w.light(Vector3(6.9, 2.58, 10.8), Color("ffb261"), 1.75, 5.7)
	var tram := LevelPortal.new()
	tram.is_tram_station = true
	tram.station_id = "01_motel"
	tram.required_flag = "tram_powered"
	tram.prompt_text = "检查站台操作台"
	tram.locked_hint = "没有通电。"
	bind(tram, "tram_motel_stop", Vector3(6.9, 1.36, 11.04))

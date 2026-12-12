extends MotelZone

const FLOOR := 3.8
const VENT := {"kind": "vent", "a": 18.35, "b": 19.45, "sill": 1.22, "top": 1.87}

func build() -> void:
	_veranda()
	_skylight()
	_baggage()
	_observation()
	_sealed()

func _veranda() -> void:
	w.floor_slab(11.55, 14, -11, 9, FLOOR, "mahogany")
	w.shed_roof(11.45, 13.93, -11.12, 9.12, 6.67, 7.03, "e", "corrugated", 0.12, "mahogany", true)
	w.balustrade(Vector3(11.67, FLOOR, -8.96), Vector3(11.67, FLOOR, 6.96))
	for z: float in [-10.92, 8.92]:
		w.balustrade(Vector3(11.65, FLOOR, z), Vector3(13.92, FLOOR, z))
	for z: float in [-10.9, -8.96, -6, -3.5, -1, 1.5, 4, 6.96, 8.9]:
		w.tube(Vector3(11.68, 0, z), Vector3(11.68, 6.72, z), 0.086, 0.072, "mahogany")
		w.rod(Vector3(11.68, 5.98, z), Vector3(12.36, 6.77, z), 0.09, "mahogany")
		w.collision(Vector3(11.68, 1.87, z), Vector3(0.18, 3.74, 0.18))
	for z: float in [-10.0, 8.0]:
		w.stairs(Vector3(5.24, 0, z), Vector3(11.55, FLOOR, z), 1.84, "amber_plaster", true, "brass", "mahogany", true)
		w.light(Vector3(8.43, 3.35, z), Color("ffad46"), 1.85, 6.8)
		if z < 0:
			PropsKit.plate(w, Vector3(13.83, 6.32, z), -PI/2, "201 – 204", 1.06)
	for i in 4:
		var z := -8.5+5.0*i
		PropsKit.plate(w, Vector3(13.84, 5.46, z+1.12), -PI/2, str(201+i), 0.64)
		PropsKit.wall_globe_sconce(w, Vector3(13.86, 5.97, z+1.12), Vector3.LEFT, Color("ffc367") if i < 3 else Color("ff4231"), 1.34)
		if i < 3:
			door("door_motel_"+str(201+i), Vector3(14, FLOOR, z), Vector3.FORWARD if i == 1 else Vector3.BACK,
				-1 if i == 1 else 1, "推开 "+str(201+i)+" 室")
		w.facade_dressing("x", 14, z-2.41, z-0.95, FLOOR, 3.18, -1, "mahogany", "mahogany", false)
		w.facade_dressing("x", 14, z+0.95, z+2.41, FLOOR, 3.18, -1, "mahogany", "mahogany", false)

func _skylight() -> void:
	var st := decor("hall_plaster", "timber")
	st["ceiling"] = "slate_roof"
	var frame := Node3D.new()
	w.room_shell(14, 21, -11, -6, FLOOR, 3.21, st, {"w": [opening(-8.5)], "e": [window(-8.5, 1.84)]},
		{"ceiling": "gable", "rise": 1.25, "skylight": frame, "chamfer": 0.48, "trim_only": ["s"], "ext": {"w": "brick", "n": "brick"}})
	PropsKit.broken_skylight(w, frame)
	w.spot_light(Vector3(17.54, 7.51, -9.53), Vector3(17.3, 3.8, -8.6), Color("a7d9ff"), 4.6, 7.8, 39)
	w.light(Vector3(17.42, 5.82, -9.66), Color("9fc2d1"), 1.68, 5.6)
	PropsKit.cot(w, Vector3(19.69, FLOOR, -9.46), 0, "blue")
	PropsKit.suitcase(w, Vector3(19.94, FLOOR, -7.27), -1.25, "oxide")
	PropsKit.desk(w, Vector3(17.44, FLOOR, -10.38))
	PropsKit.desk_lamp(w, Vector3(16.77, 4.62, -10.28), Color("ffca89"), 1.1)
	PropsKit.wall_clock(w, Vector3(17.44, 5.82, -10.85), 0, "hour")
	var clock := doc("hour_hand", Vector3(17.44, 5.82, -10.7), "短针校时记录", "201 · 破损天窗",
		"玻璃从里面碎开了。短针卡在十与十一之间，最后一个走完的整点是十。\n\n校时员在边框里塞了一行字。『长针拆给了 204。别敲门，从 203 的通风口看。经理把时间抄在合影背面，前后写反了。』", "fixture")
	clock.prompt_text = "检查只有短针的停钟"

func _baggage() -> void:
	# Double-height room with a cut-out loft, reached behind the luggage stacks.
	w.room_shell(14, 21, -6, -1, FLOOR, 5.38, decor("amber_plaster", "timber"), {"w": [opening(-3.5)]},
		{"ceiling": "gable", "rise": 1.24, "chamfer": 0.28, "ext": {"w": "brick"}})
	w.gable_roof(13.92, 21.08, -6.06, -0.94, 9.37, 1.34, "x", "slate_roof", 0.14, "", "mahogany", FLOOR, false, false)
	w.stairs(Vector3(15.58, FLOOR, -4.88), Vector3(19.36, 6.35, -4.88), 1.52, "timber", true, "mahogany", "brass", true)
	w.floor_slab(19.36, 21, -6, -3.73, 6.35, "timber")
	w.floor_slab(15.64, 21, -3.73, -1, 6.35, "timber")
	w.floor_slab(14, 15.64, -2.61, -1, 6.35, "timber")
	for x: float in [16.3, 18.2, 20.1]:
		w.rod(Vector3(x, 6.04, -3.72), Vector3(x, 6.04, -1.08), 0.15, "mahogany")
	w.balustrade(Vector3(14.12, 6.35, -2.55), Vector3(15.69, 6.35, -2.55))
	w.balustrade(Vector3(15.69, 6.35, -2.55), Vector3(15.69, 6.35, -3.69))
	w.balustrade(Vector3(15.69, 6.35, -3.69), Vector3(19.31, 6.35, -3.69))
	w.balustrade(Vector3(19.31, 6.35, -3.69), Vector3(19.31, 6.35, -4.11))
	for i in 5:
		for j in (2+i%3):
			PropsKit.suitcase(w, Vector3(15.73+i*1.03, FLOOR+0.326*j, -1.65), PI+0.08*sin(i+j), "motel_wood" if j%2 else "leather_dark")
	w.light(Vector3(17.81, 5.45, -3.11), Color("eab276"), 1.78, 6.5)
	PropsKit.wall_globe_sconce(w, Vector3(20.86, 7.88, -4.62), Vector3.LEFT, Color("ed964c"), 1.2)
	PropsKit.wall_globe_sconce(w, Vector3(14.12, 7.94, -2.35), Vector3.RIGHT, Color("ffab5a"), 1.4)
	w.light(Vector3(16.15, 7.66, -2.27), Color("f6bc83"), 2.25, 2.91)
	PropsKit.ceiling_pendant_cone(w, Vector3(16.15, 8.63, -2.27), Color("ffb263"), 1.6, 3.75, false, 9.79, "coal")
	PropsKit.suitcase(w, Vector3(20.19, 6.35, -1.91), PI)
	PropsKit.suitcase(w, Vector3(20.09, 6.68, -1.94), PI+0.08, "oxide")
	var lid := PropsKit.crate(w, Vector3(15.04, 6.35, -1.89), true)
	var note := doc("attic_tags", Vector3(15.06, 6.865, -1.87), "无人认领的行李", "阁楼夹层",
		"箱里的车票全是明早七点一刻。目的地不一样，检票员的签名却相同。\n\n站台工人把无人认领的箱子搬上楼，一共搬了七十三趟。最后一趟，他把自己家的也搬了上来。\n\n封条上的经手人是我。", "folder")
	cache("door_attic_cache", Vector3(15.04, 7.14, -1.89), "检查阁楼铁锁", lid, [note])
	doc("baggage", Vector3(17.77, 5.108, -1.63), "行李员的垫单", "202 · 行李房",
		"客人不肯去冷库。07 叫我先把箱子搬上来，跟他们说，旅馆会替他们看好。\n\n阁楼铁锁用的是和加油站井门一样的矿链。钥匙掉进了暗房的水池，老街那边有钳子。")

func _observation() -> void:
	w.room_shell(14, 21, -1, 4, FLOOR, 3.21, decor("green_wallpaper", "dark_carpet"),
		{"w": [opening(1.5), window(3.07, 0.81)], "s": [VENT]}, {"ceiling": "coffered", "trim_only": ["n"], "ext": {"w": "brick"}})
	w.gable_roof(14, 21.12, -0.88, 9.08, 7.31, 1.53, "z", "slate_roof", 0.08, "brick", "mahogany", FLOOR, false, false)
	PropsKit.desk(w, Vector3(16.52, FLOOR, 3.35), PI)
	PropsKit.rotary_phone(w, Vector3(15.91, 4.62, 3.29), PI)
	PropsKit.vintage_wood_chair(w, Vector3(16.32, FLOOR, 2.4), PI)
	PropsKit.desk_lamp(w, Vector3(17.21, 4.62, 3.23), Color("ff9242"))
	PropsKit.cot(w, Vector3(19.52, FLOOR, 0.38), PI/2, "motel_carpet")
	PropsKit.wall_globe_sconce(w, Vector3(20.88, 5.84, 2.7), Vector3.LEFT, Color("b3ebc6"), 1.38)
	doc("watch_shift", Vector3(16.62, 4.62, 3.26), "夜班监听表", "203 · 观察席",
		"隔壁静下来就报分。报完分，再抄 201 的整点数。\n\n她拍玻璃的间隔很准。我把通风口钉牢，还是能听到。第七班结束时，我发现敲击声是从我的手指底下传出来的。")
	var cover := PropsKit.louvre(w, Vector3(18.9, 5.345, 3.82))
	var vent := mechanism("pry_vent", Vector3(18.9, 5.34, 3.72), "vent_open", "撬下观察口百叶", "隔间还有一只钟。只剩长针。")
	vent.required_item = "crowbar"
	strike_target(vent, Vector3(1.12, 0.69, 0.13))
	vent.locked_hint = "螺丝已经滑牙。得用接待处的撬棍。"
	var observation := doc("minute_hand", Vector3(18.9, 5.35, 3.85), "最后一次报分", "203 · 观察口",
		"透过格栅，能看到 204 对面的钟。红色长针越过八，又走了两小格。\n\n从十二起，每一大格是五分钟。短针被拆下来送到 201。桌上那台录音机的两个线轴还在转。", "fixture")
	observation.prompt_text = "透过观察口辨认长针刻度"
	reveal(vent, [observation], cover)

func _sealed() -> void:
	w.room_shell(14, 21, 4, 9, FLOOR, 3.21, decor("amber_plaster", "red_carpet"),
		{"w": [opening(6.5)], "n": [VENT]}, {"ceiling": "beams", "trim_only": ["n"], "ext": {"w": "brick", "s": "brick"}, "chamfer": 0.48})
	var crust := PropsKit.amber_seal(w, Vector3(13.85, 5.0, 6.5))
	var d := door("door_motel_204_amber", Vector3(14, FLOOR, 6.5), Vector3.BACK, 1, "检查 204 黑珀封门", false,
		"amber_solvent", "", "黑琥珀封死了门缝。得找工业热融溶剂。", Vector3.ZERO, crust)
	d.unlock_flag = "motel_204_melted"
	crust.visibility_changed.connect(_stop_hum)
	d.unlock_toast = "封层沿着门缝融开了。里面有人按下过录音键。"
	PropsKit.wall_clock(w, Vector3(18.9, 5.35, 8.83), PI, "minute")
	PropsKit.desk(w, Vector3(18.82, FLOOR, 7.96), PI)
	PropsKit.desk_lamp(w, Vector3(19.49, 4.62, 7.88), Color("ffb564"), 1.32)
	PropsKit.cot(w, Vector3(15.92, FLOOR, 8.04), -PI/2, "motel_carpet")
	PropsKit.suitcase(w, Vector3(20.15, FLOOR, 5.03), -PI/2)
	PropsKit.wall_globe_sconce(w, Vector3(20.85, 5.92, 5.03), Vector3.LEFT, Color("ffb166"), 1.13)
	w.light(Vector3(16.78, 5.82, 7.48), Color("ed8d41"), 0.9, 4.65)
	PropsKit.vintage_wood_chair(w, Vector3(17.3, FLOOR, 6.41), -0.6)
	w.light(Vector3(18.0, 6.05, 6.55), Color("ffad49"), 1.16, 6.2)
	pickup("pickup_oath_tape", "oath_tape", Vector3(18.74, 4.625, 7.75)).rotation.y = PI

func _stop_hum() -> void:
	var hum: AudioStreamPlayer3D = w.game.audio.dynamic_emitters.get("amber_204_hum")
	if hum:
		hum.stop()

extends MotelZone

func build() -> void:
	_reception()
	_gallery()
	_guests()
	_office()
	_cleaning()

func _reception() -> void:
	var st := decor()
	st["ceiling"] = "mahogany"
	var ops := {"n": [arch(-8.0, 2.3)], "s": [window(-8.0, 2.8)], "e": [opening(4.85)]}
	w.room_shell(-11.4, -4.6, 1.8, 7.8, 0, 3.45, st, ops, {"ceiling": "coffered", "chamfer": 0.48})
	w.gable_roof(-11.55, -4.6, 1.8, 7.95, 3.7, 1.24, "x", "slate_roof", 0.14, "brick", "mahogany", 0, false, false)
	PropsKit.reception_counter(w, Vector3(-10.1, 0, 4.8))
	PropsKit.desk_lamp(w, Vector3(-10.0, 1.135, 6.02), Color("ffbe6b"), 1.85)
	PropsKit.wall_clock(w, Vector3(-11.24, 2.34, 4.8), PI/2, "none")
	PropsKit.key_pigeonhole_rack(w, Vector3(-11.24, 1.75, 3.35), PI/2)
	PropsKit.plate(w, Vector3(-11.26, 2.57, 3.35), PI/2, "101  /  IN")
	PropsKit.ceiling_pendant_cone(w, Vector3(-8, 2.82, 4.8), Color("f2d7a4"), 2.15, 7.4, true, 3.42)
	PropsKit.vintage_wood_chair(w, Vector3(-5.6, 0, 6.65), -PI*0.72)
	PropsKit.plate(w, Vector3(-4.76, 2.77, 4.85), -PI/2, "经理室")
	PropsKit.wall_globe_sconce(w, Vector3(-4.72, 2.15, 3.14), Vector3.LEFT, Color("efb266"), 0.95)
	doc("motel_ledger", Vector3(-9.82, 1.135, 4.88), "苍白松旅馆登记簿", "值班接待室",
		"1988 年 10 月 17 日　　庆功夜\n20:03　103　无签名，拒绝交出手表。\n20:56　102　井下夜班，行李已送上楼。\n21:17　101　玛莎·韦尔，自愿留存。\n\n取件锁用空钩房号对应的四位入住时间。\n最后一枚洗衣币交给了玛莎。\n页脚是我的笔迹。『洗净他们带来的明天。』", "ledger")
	var bar := pickup("pickup_motel_crowbar", "crowbar", Vector3(-9.45, 0.45, 2.12))
	bar.rotation.x = -0.19
	bar.toast_override = "工业撬棍 · 对准钉板按 E"
	pickup("pickup_motel_battery_desk", "dry_battery", Vector3(-9.84, 1.135, 5.53), 2)
	var dispenser := PropsKit.mount(w, Vector3(-9.77, 1.19, 3.52), PI/2)
	PropsKit.dial_face(w, dispenser, Vector3(0, 0.12, 0), 0.9)
	var rack := lock("motel_rack", Vector3(-9.63, 1.32, 3.52), "钥匙墙取件锁", "空钩 101   /   登记簿入住时间", "2117", "锁芯倒转，101 的钥匙滑到了柜台上。")
	var key := pickup("pickup_room_101_key", "room_101_key", Vector3(-9.8, 1.135, 3.92))
	reveal(rack, [key])
	rack.activated.connect(func(_game):
		var dial := dispenser.get_node("Dial")
		InteractionMotion.motion(dial).tween_property(dial, "rotation:z", TAU, 0.45)
		var end := key.position
		key.position += Vector3(-0.25, 0.16, -0.12)
		InteractionMotion.motion(key).tween_property(key, "position", end, 0.39).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	)

func _gallery() -> void:
	var st := decor()
	st["ceiling"] = "mahogany"
	var ops := {"s": [arch(-8, 2.3)], "w": [opening(-2.45), opening(-8.1), opening(-13.5)],
		"e": [arch(-4.8, 2.4), opening(-0.48)]}
	w.room_shell(-9.8, -6.2, -16.2, 1.8, 0, 2.95, st, ops, {"ceiling": "barrel", "chamfer": 0, "trim_only": ["s"]})
	w.gable_roof(-9.9, -6.1, -16.3, 1.7, 4.85, 0.96, "z", "slate_roof", 0.08, "brick", "mahogany", 0, false, false)
	w.angled_wall(Vector2(-9.7, -15.15), Vector2(-8.85, -16.1), 0, 2.95, st)
	w.angled_wall(Vector2(-7.15, -16.1), Vector2(-6.3, -15.15), 0, 2.95, st)
	PropsKit.memorial(w, Vector3(-8, 1.85, -16.03))
	for z: float in [0.5, -5.75, -10.65, -14.85]:
		PropsKit.wall_globe_sconce(w, Vector3(-9.68, 2.18, z), Vector3.RIGHT, Color("ffddad"), 1.55, 6.1)
	for z: float in [0.81, -2.63, -7.5, -12.75]:
		PropsKit.wall_globe_sconce(w, Vector3(-6.32, 2.18, z), Vector3.LEFT, Color("cfebc0"), 1.40, 6.0)
	PropsKit.plate(w, Vector3(-6.365, 2.09, -6.77), -PI/2, "洗消  /  出口", 1.45)
	PropsKit.plate(w, Vector3(-6.365, 2.72, -0.48), -PI/2, "清洁")
	for i in 3:
		var z: float = [-2.45, -8.1, -13.5][i]
		PropsKit.plate(w, Vector3(-9.65, 1.64, z+1.23), PI/2, str(101+i), 0.68)

func _guests() -> void:
	for i in 3:
		var lo: float = [-5.4, -10.8, -16.2][i]
		var hi: float = [0.4, -5.4, -10.8][i]
		var z: float = [-2.45, -8.1, -13.5][i]
		var wall_mat: String = ["red_wallpaper", "hall_plaster", "amber_plaster"][i]
		var style: String = ["gable", "beams", "coffered"][i]
		var ops := {"e": [opening(z)], "w": [window(z-1.22), window(z+1.22)]}
		w.room_shell(-15.6, -9.8, lo, hi, 0, 3.05, decor(wall_mat, "mahogany"), ops,
			{"ceiling": style, "rise": 0.82, "chamfer": 0.4, "trim_only": ["e"] if i == 0 else ["e", "s"]})
		var door_id := "door_motel_" + str(101+i)
		door(door_id, Vector3(-9.8, 0, z), Vector3.BACK, -1, "推开 "+str(101+i)+" 室",
			false, "room_101_key" if i == 0 else "", "", "先用登记簿上的入住时间打开接待处的取件锁。")
	w.gable_roof(-15.75, -9.96, -16.35, 0.55, 4.04, 1.16, "z", "slate_roof", 0.10, "brick", "mahogany", 0, false, false)
	PropsKit.dining_table_set(w, Vector3(-12.7, 0, -2.5))
	PropsKit.ceiling_pendant_cone(w, Vector3(-12.7, 2.52, -2.5), Color("ffdcab"), 2.95, 6.6, true, 3.83, "coal")
	w.light(Vector3(-12.7, 2.66, -2.5), Color("ffbf75"), 0.62, 6.2)
	doc("room101_letter", Vector3(-12.48, 0.752, -2.76), "未寄出的遗书", "101 室",
		"亲爱的妹妹，\n\n别再劝我了。明早矿务局就要把停工通知钉到门口。可今晚，乔还穿着刚领的工服，拿第一笔工资给我买了双鞋。\n\n我签了字。每次唱到第二段，他就会再把鞋盒递给我一次。\n\n投币洗衣间的三号机吞了我的表。拿桌上这枚币去找他们要，别把我叫醒。")
	pickup("pickup_laundry_token", "laundry_token", Vector3(-12.38, 0.755, -2.13))
	PropsKit.cot(w, Vector3(-13.95, 0, -9.37), 0, "shirt")
	PropsKit.suitcase(w, Vector3(-14.45, 0, -6.86), 0.25)
	PropsKit.desk(w, Vector3(-12.08, 0, -6.04), PI)
	PropsKit.desk_lamp(w, Vector3(-11.40, 0.82, -6.0))
	PropsKit.wall_globe_sconce(w, Vector3(-15.47, 2.16, -8.1), Vector3.RIGHT, Color("8bbcc1"), 1.8)
	doc("miner_note", Vector3(-12.4, 0.82, -6.15), "第七张工资条", "102 室",
		"他们给了我七张一模一样的工资条，连折痕都在同一处。第八次我没伸手，门外的人就叫了维护班。\n\n我把那张能对上经理柜锁孔的照片撕成两半。一半钉在床尾的箱子里，另一半塞进了 103 的门缝。")
	var lid := PropsKit.crate(w, Vector3(-13.58, 0, -7.51))
	var pry := mechanism("pry_miner", Vector3(-13.58, 0.72, -7.51), "miner_open", "撬开矿工箱暗格", "夹板下压着半张合影。")
	pry.required_item = "crowbar"
	strike_target(pry, Vector3(1.26, 0.18, 0.83))
	pry.locked_hint = "要用撬棍。接待处拱门旁靠着一根。"
	reveal(pry, [pickup("pickup_photo_left", "photo_left", Vector3(-13.6, 0.516, -7.51))], lid)
	PropsKit.cot(w, Vector3(-14.2, 0, -12.2), PI, "red_carpet")
	PropsKit.tallies(w, Vector3(-13, 1.84, -16.065))
	PropsKit.desk(w, Vector3(-12.9, 0, -15.55))
	PropsKit.rotary_phone(w, Vector3(-13.55, 0.82, -15.56))
	PropsKit.vintage_wood_chair(w, Vector3(-12.0, 0, -14.45), 2.4)
	PropsKit.ceiling_pendant_cone(w, Vector3(-12.9, 2.48, -14.1), Color("ffac83"), 2.8, 6.0, false, 3.05, "red")
	w.light(Vector3(-12.8, 1.82, -14.9), Color("ff583a"), 1.1, 4.8)
	pickup("pickup_photo_right", "photo_right", Vector3(-12.85, 0.829, -15.36))
	doc("countdown", Vector3(-12.29, 0.82, -15.5), "每晚少一划", "103 室",
		"第一晚，我在墙上刻了四十二道。第二晚，四十一道。今夜我数到最后，少的是我的名字。\n\n隔壁塞来半张照片。把两张放在携行箱的解谜栏里组合，再翻到背面。顺序刻在撕口上。")

func _office() -> void:
	var ops := {"w": [opening(4.85)], "e": [window(4.85, 2.2)], "n": [opening(0.45)]}
	w.room_shell(-4.6, 2.2, 1.8, 7.8, 0, 3.45, decor("red_wallpaper", "motel_carpet"), ops,
		{"ceiling": "beams", "chamfer": 0.5, "trim_only": ["w"], "ext": {"e": "brick", "s": "brick"}})
	w.gable_roof(-4.5, 2.32, 1.85, 7.9, 3.7, 1.2, "x", "slate_roof", 0.12, "brick", "mahogany", 0, false, false)
	w.facade_dressing("x", 2.2, 1.8, 7.8, 0, 3.48, 1)
	door("office", Vector3(-4.6, 0, 4.85), Vector3.BACK, 1, "推开经理办公室")
	PropsKit.desk(w, Vector3(-1.35, 0, 6.83), PI)
	PropsKit.vintage_wood_chair(w, Vector3(-2.05, 0, 5.99), PI)
	PropsKit.desk_lamp(w, Vector3(-0.61, 0.82, 6.68))
	PropsKit.rotary_phone(w, Vector3(-2.02, 0.82, 6.66), PI)
	doc("gate_procedure", Vector3(-1.28, 0.82, 6.7), "47 号公路交班单", "经理办公室",
		"GATE-01 留在绿柜。先把打孔的合影反扣在锁面，才拨得动四轮。底片被矿工撕了，去长廊深处的 102 和 103 找。\n\n熔断器锁在对面便利店的木箱。值班亭缺芯，合闸后才能用钥匙放行。\n\n别再信前台那只钟了。两根针被分送到了二楼。")
	var face := PropsKit.safe(w, Vector3(-2.6, 0, 2.48))
	var m := lock("manager_safe", Vector3(-2.62, 0.96, 3.14), "经理保险柜", "打孔相纸已覆好   /   读孔序", "4210", "绿柜弹开。铜牌上打着 GATE-01。")
	m.mask_item = "festival_photo"
	m.locked_hint = "锁面缺一张打孔合影。找齐 102 和 103 的碎片，组合后翻面。"
	var key := pickup("pickup_motel_gate_key", "motel_gate_key", Vector3(-2.49, 0.885, 2.76))
	key.visible = state.get_flag("manager_safe") and key.enabled
	face.rotation.y = -PI/2 if state.get_flag("manager_safe") else 0.0
	m.activated.connect(func(_game):
		var swing := InteractionMotion.motion(face)
		swing.tween_property(face.get_node("Dial"), "rotation:z", TAU, 0.26)
		swing.tween_property(face, "rotation:y", -PI/2, 0.54)
		swing.tween_callback(key.show)
	)
	PropsKit.wall_globe_sconce(w, Vector3(-2.6, 2.19, 1.92), Vector3.BACK, Color("ffdc9f"), 1.7)
	PropsKit.plate(w, Vector3(0.45, 2.78, 1.96), 0, "清洁间")
	w.light(Vector3(-2.28, 1.65, 3.92), Color("f5c981"), 0.76, 3.8)

func _cleaning() -> void:
	var st := decor("ceramic", "terrazzo", true)
	w.room_shell(-6.2, 2.2, -2.8, 1.8, 0, 3.45, st, {"w": [opening(-0.48)], "e": [opening(-0.55)], "s": [opening(0.45)]},
		{"ceiling": "beams", "chamfer": 0.32, "trim_only": ["w", "s"], "ext": {"e": "brick"}})
	w.shed_roof(-6.04, 2.3, -2.71, 1.7, 3.70, 4.2, "w", "corrugated", 0.08, "steel")
	door("door_cleaning", Vector3(-6.2, 0, -0.48), Vector3.BACK, 1, "进入清洁间", true)
	door("service_office", Vector3(0.45, 0, 1.8), Vector3.RIGHT, 1, "经理室与清洁间连门")
	door("shortcut_cleaning", Vector3(2.2, 0, -0.55), Vector3.BACK, -1, "拔开清洁间外插销", true, "", "", "", Vector3.RIGHT)
	PropsKit.plate(w, Vector3(2.35, 2.8, -0.55), PI/2, "清洁  /  经理室", 1.52)
	PropsKit.plate(w, Vector3(2.05, 2.8, -0.55), -PI/2, "后院")
	PropsKit.shelf(w, Vector3(-3.50, 0, -2.29), 0, "supply")
	PropsKit.washer_unit(w, Vector3(-1.35, 0, -2.12))
	PropsKit.desk(w, Vector3(-3.2, 0, 1.15), PI, "steel")
	doc("janitor", Vector3(-3.14, 0.82, 1.1), "插销的方向", "清洁间",
		"把清洁间的插销安在外面，把冷库的安在里面。这样，没洗过的人出不去，洗干净的人也回不来。\n\n走廊红灯下的门归洗消班管。先到砖拱北面的投币房，再下锅炉房关两只阀。\n\n签收　维护班 07")
	w.strip(Vector3(-2, 2.93, -0.42), Color("accacc"), 6.2)

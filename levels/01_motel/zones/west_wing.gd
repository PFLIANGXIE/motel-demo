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
	doc("motel_ledger", Vector3(-9.82, 1.135, 4.88), "旅馆登记簿", "前台柜面",
		"1988 年 10 月 17 日　　秋夜\n20:03　103　未签字，拒绝交出手表。\n20:56　102　井下夜班，行李已搬上二楼。\n21:17　101　玛莎·韦尔，已签字。\n21:40　204　拒签，已移交处理。\n\n夹页便签：B1 锅炉房的铁钥匙忘在工服兜里，卷进三号洗衣机了。洗衣币刚才落在了 101 室桌上。", "ledger", "翻开台上的硬皮本")
	var bar := pickup("pickup_motel_crowbar", "crowbar", Vector3(-9.45, 0.45, 2.12))
	bar.rotation.x = -0.19
	bar.prompt_text = "拿起靠墙的铁撬棍"
	pickup("pickup_motel_battery_desk", "dry_battery", Vector3(-9.84, 1.135, 5.53), 2)
	var key := pickup("pickup_room_101_key", "room_101_key", Vector3(-9.8, 1.135, 3.92))
	key.prompt_text = "拾起绿牌铜钥匙"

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
		PropsKit.wall_globe_sconce(w, Vector3(-9.68, 2.18, z), Vector3.RIGHT, Color("ffddad"), 1.60, 4.1)
	for z: float in [0.81, -2.63, -7.5, -12.75]:
		PropsKit.wall_globe_sconce(w, Vector3(-6.32, 2.18, z), Vector3.LEFT, Color("cfebc0"), 1.48, 4.1)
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
		door(door_id, Vector3(-9.8, 0, z), Vector3.BACK, -1, "推开木门",
			false, "room_101_key" if i == 0 else "", "", "锁上了。")
	w.gable_roof(-15.75, -9.96, -16.35, 0.55, 4.04, 1.16, "z", "slate_roof", 0.10, "brick", "mahogany", 0, false, false)
	PropsKit.dining_table_set(w, Vector3(-12.7, 0, -2.5))
	PropsKit.ceiling_pendant_cone(w, Vector3(-12.7, 2.52, -2.5), Color("ffdcab"), 2.95, 6.6, true, 3.83, "coal")
	w.light(Vector3(-12.7, 2.66, -2.5), Color("ffbf75"), 0.62, 6.2)
	doc("room101_letter", Vector3(-12.48, 0.752, -2.76), "桌上的折信", "101 室",
		"亲爱的妹妹：\n\n别再劝我走了。明早矿务局就会把停工通知钉到门口。可今晚，乔还穿着刚领的工服，拿第一笔工资给我买了双新鞋。\n\n我签了字。只要留在这晚，他就会一遍遍把鞋盒递给我。\n\n刚才收衣服的人走得急，把一枚黄铜洗衣币落在了圆桌上。如果你后来找来这里……请别叫醒我们。", "paper", "看桌上的折信", "neat")
	var tok := pickup("pickup_laundry_token", "laundry_token", Vector3(-12.38, 0.755, -2.13))
	tok.prompt_text = "拾起桌上的黄铜圆片"
	PropsKit.cot(w, Vector3(-13.95, 0, -9.37), 0, "shirt")
	PropsKit.suitcase(w, Vector3(-14.45, 0, -6.86), 0.25)
	PropsKit.desk(w, Vector3(-12.08, 0, -6.04), PI)
	PropsKit.desk_lamp(w, Vector3(-11.40, 0.82, -6.0))
	PropsKit.wall_globe_sconce(w, Vector3(-15.47, 2.16, -8.1), Vector3.RIGHT, Color("8bbcc1"), 1.8)
	doc("miner_note", Vector3(-12.4, 0.82, -6.15), "揉皱的工资单", "102 室",
		"连续七天，他们发给我一模一样的工资条，连折痕都在同一道印子上。第八次我没伸手，门外就来了穿深灰外套的人。\n\n我把那张合影扯成了两半。一半塞在床尾钉死的木箱里，另一半从门缝塞给了隔壁。", "crumpled", "看揉皱的纸片", "crumpled")
	var lid := PropsKit.crate(w, Vector3(-13.58, 0, -7.51))
	var pry := mechanism("pry_miner", Vector3(-13.58, 0.72, -7.51), "miner_open", "撬开钉死的木箱", "木板撬开了。")
	pry.required_item = "crowbar"
	strike_target(pry, Vector3(1.26, 0.18, 0.83))
	pry.locked_hint = "钉死了。"
	reveal(pry, [pickup("pickup_photo_left", "photo_left", Vector3(-13.6, 0.516, -7.51))], lid)
	PropsKit.cot(w, Vector3(-14.2, 0, -12.2), PI, "red_carpet")
	PropsKit.tallies(w, Vector3(-13, 1.84, -16.065))
	PropsKit.desk(w, Vector3(-12.9, 0, -15.55))
	PropsKit.rotary_phone(w, Vector3(-13.55, 0.82, -15.56))
	PropsKit.vintage_wood_chair(w, Vector3(-12.0, 0, -14.45), 2.4)
	PropsKit.ceiling_pendant_cone(w, Vector3(-12.9, 2.48, -14.1), Color("ffac83"), 2.8, 6.0, false, 3.05, "red")
	w.light(Vector3(-12.8, 1.82, -14.9), Color("ff583a"), 1.1, 4.8)
	pickup("pickup_photo_right", "photo_right", Vector3(-12.85, 0.829, -15.36))
	doc("countdown", Vector3(-12.29, 0.82, -15.5), "桌上的草纸", "103 室",
		"第一晚，我在墙上刻了四十二道。第二晚，四十一道。今晚数到最后，少掉的是我自己的名字。\n\n门缝底下被塞进来半张撕断的老照片，像是在院子霓虹灯下拍的。", "crumpled", "看桌上的草纸", "crumpled")

func _office() -> void:
	var ops := {"w": [opening(4.85)], "e": [window(4.85, 2.2)], "n": [opening(0.45)]}
	w.room_shell(-4.6, 2.2, 1.8, 7.8, 0, 3.45, decor("red_wallpaper", "motel_carpet"), ops,
		{"ceiling": "beams", "chamfer": 0.5, "trim_only": ["w"], "ext": {"e": "brick", "s": "brick"}})
	w.gable_roof(-4.5, 2.32, 1.85, 7.9, 3.7, 1.2, "x", "slate_roof", 0.12, "brick", "mahogany", 0, false, false)
	w.facade_dressing("x", 2.2, 1.8, 7.8, 0, 3.48, 1)
	door("office", Vector3(-4.6, 0, 4.85), Vector3.BACK, 1, "推开木门")
	PropsKit.desk(w, Vector3(-1.35, 0, 6.83), PI)
	PropsKit.vintage_wood_chair(w, Vector3(-2.05, 0, 5.99), PI)
	PropsKit.desk_lamp(w, Vector3(-0.61, 0.82, 6.68))
	PropsKit.rotary_phone(w, Vector3(-2.02, 0.82, 6.66), PI)
	doc("gate_procedure", Vector3(-1.28, 0.82, 6.7), "值班交接单", "经理室",
		"北面道闸的钥匙锁在墙角绿铁柜里。密码没改，还是前台挂钟停摆的那一刻——时针拆在二楼最北间，分针隔着百叶口还能望见。\n\n道闸备件箱暂放在对面便利店，北边值班亭的熔断座还空着。", "paper", "看桌上的交接单")
	var face := PropsKit.safe(w, Vector3(-2.6, 0, 2.48))
	var m := lock("manager_safe", Vector3(-2.62, 0.96, 3.14), "绿铁保险柜", "四轮机械密码锁", "1042", "铁柜门弹开了。")
	var key := pickup("pickup_motel_gate_key", "motel_gate_key", Vector3(-2.49, 0.885, 2.76))
	key.prompt_text = "拿起柜里的红牌铜钥匙"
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
	door("door_cleaning", Vector3(-6.2, 0, -0.48), Vector3.BACK, 1, "推开铁门", true)
	door("service_office", Vector3(0.45, 0, 1.8), Vector3.RIGHT, 1, "推开连门")
	door("shortcut_cleaning", Vector3(2.2, 0, -0.55), Vector3.BACK, -1, "拔开外侧插销", true, "", "", "", Vector3.RIGHT)
	PropsKit.plate(w, Vector3(2.35, 2.8, -0.55), PI/2, "清洁  /  经理室", 1.52)
	PropsKit.plate(w, Vector3(2.05, 2.8, -0.55), -PI/2, "后院")
	PropsKit.shelf(w, Vector3(-3.50, 0, -2.29), 0, "supply")
	PropsKit.washer_unit(w, Vector3(-1.35, 0, -2.12))
	PropsKit.desk(w, Vector3(-3.2, 0, 1.15), PI, "steel")
	doc("janitor", Vector3(-3.14, 0.82, 1.1), "工作台便签", "清洁间",
		"清洁间和砖拱长廊的东门插销都安在院子外面，免得里面的人半夜溜出去。\n\n洗衣间的电源总闸接在砖拱长廊北墙上，拉上去三号机才通电；要出门只能从地下锅炉房穿过冷库，再从外面拔插销。\n\n签收　07", "paper", "看工作台上的便签")
	w.strip(Vector3(-2, 2.93, -0.42), Color("accacc"), 6.2)

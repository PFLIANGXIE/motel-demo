extends MotelZone

var steam: CPUParticles3D
var heat: StaticBody3D
var wheels: Dictionary = {}
var drum: Node3D
var laundry_lamp: OmniLight3D
var washer_light: OmniLight3D

func build() -> void:
	_wash_hall()
	_laundromat()
	_boiler()
	_cold_store()

func _wash_hall() -> void:
	var st := decor("dirty_brick", "dark_tile", true)
	st["ceiling"] = "dirty_brick"
	w.room_shell(-6.2, 2.2, -6.8, -2.8, 0, 2.85, st, {"w": [arch(-4.8, 2.4)], "e": [opening(-4.8)], "n": [arch(-4.4)]},
		{"ceiling": "barrel", "chamfer": 0, "trim_only": ["w", "s"], "ext": {"e": "brick"}})
	w.gable_roof(-6.08, 2.28, -6.91, -2.72, 3.12, 2.43, "x", "slate_roof", 0.08, "", "rust_iron", 0, false, false)
	w.angled_wall(Vector2(1.38, -6.7), Vector2(2.1, -5.76), 0, 2.85, st)
	w.angled_wall(Vector2(2.1, -3.84), Vector2(1.38, -2.9), 0, 2.85, st)
	for h: float in [2.54, 2.72]:
		w.tube(Vector3(-3.06, h, -6.55), Vector3(1.33, h, -6.55), 0.043, 0.043, "copper")
	PropsKit.ceiling_pendant_cone(w, Vector3(-2, 3.05, -4.8), Color("ebe2c4"), 3.2, 9.2, true, 4.72, "coal")
	for i in 5:
		PropsKit.folding_chair(w, Vector3(-5.38+i*1.12, 0, -3.28), PI, "red" if i == 4 else "blue")
	PropsKit.plate(w, Vector3(2.04, 2.68, -4.8), -PI/2, "前院  /  EXIT", 1.51)
	w.light(Vector3(1.07, 1.25, -4.8), Color("ff3228"), 1.74, 4.4)
	PropsKit.desk(w, Vector3(-1.8, 0, -6.1), 0, "steel")
	doc("laundry_order", Vector3(-1.92, 0.82, -5.95), "洗消班规程", "砖拱长廊",
		"凡标有 1988 年之后日期的票据、衣标和药瓶，一律送入三号机漂洗干净。\n\n北墙铁闸控制洗衣间回路，收工后务必拉断。下层锅炉间若再漏汽，须同时拧紧楼梯口进汽阀与北墙回水阀，再穿拱门去冷库检修。", "paper", "看工作台上的纸页")
	PropsKit.plate(w, Vector3(-4.4, 2.99, -6.63), 0, "投币洗衣", 1.55)
	var lamp := PropsKit.breaker_cabinet(w, Vector3(0.48, 1.37, -6.67))
	var power := mechanism("mech_motel_east_power", Vector3(0.48, 1.42, -6.29), "motel_east_power", "拉下墙上电闸", "北边洗衣间传来一阵电流嗡鸣。", lamp)
	var d := door("door_motel_courtyard_exit", Vector3(2.2, 0, -4.8), Vector3.BACK, -1, "拔开外侧插销", true, "", "", "", Vector3.RIGHT)
	d.unlock_toast = "外侧插销滑开了。"
	var pilot := w.light(Vector3(1.86, 2.41, -4.8), Color("ff4823"), 0.64, 3.2)
	if state.get_flag("motel_east_power"):
		pilot.light_color = Color("9cc98a")
	power.activated.connect(func(_game):
		pilot.light_color = Color("9cc98a")
		if is_instance_valid(laundry_lamp):
			laundry_lamp.light_energy = 2.6
		if is_instance_valid(washer_light):
			washer_light.light_energy = 1.25
	)
	w.shed_roof(2.33, 3.84, -6.05, -3.55, 2.85, 3.22, "w", "corrugated", 0.09, "rust_iron", true)

func _laundromat() -> void:
	var st := decor("ceramic", "terrazzo", true)
	w.room_shell(-6.2, 2.2, -11.6, -6.8, 0, 3.24, st, {"s": [arch(-4.4)], "n": [opening(-4.52)], "e": [window(-9.18, 2.4)]},
		{"ceiling": "beams", "trim_only": ["w", "s"], "ext": {"e": "brick"}})
	w.gable_roof(-6.1, 2.32, -11.53, -6.93, 3.48, 1.13, "x", "corrugated", 0.06, "brick", "steel", 0, false, false)
	w.facade_dressing("x", 2.2, -11.59, -6.82, 0, 3.36, 1)
	for i in 3:
		var x := -2.55+i*1.49
		var rotor := PropsKit.washer_unit(w, Vector3(x, 0, -10.9), 0, i == 2)
		if i == 2:
			drum = rotor
		PropsKit.plate(w, Vector3(x, 1.83, -11.43), 0, "0"+str(i+1), 0.6)
	PropsKit.plate(w, Vector3(-4.52, 2.77, -11.45), 0, "锅炉  /  B1")
	PropsKit.shelf(w, Vector3(0.0, 0, -7.32), PI, "supply")
	var powered := bool(state.get_flag("motel_east_power"))
	w.strip(Vector3(-1.4, 2.8, -9.4), Color("a6e0dc"), 7.4)
	laundry_lamp = w.light(Vector3(-1.4, 2.55, -9.4), Color("a6e0dc"), 2.6 if powered else 0.35, 7.6)
	washer_light = w.light(Vector3(0.45, 1.51, -9.96), Color("ed9847"), 1.25 if powered else 0.15, 3.54)
	var coin := mechanism("wash_coin", Vector3(0.2, 1.2, -10.65), "wash_complete", "检查三号洗衣机", "滚筒转完停下，机门弹开，滚出一把潮湿的铁钥匙。")
	coin.required_flag = "motel_east_power"
	coin.flag_locked_hint = "机箱里安静得很，像是断着电。"
	consume(coin, "laundry_token", "玻璃门锁死了，滚筒里压着一把旧铁钥匙。投币口亮着微弱的黄灯。")
	var boiler_key := pickup("pickup_boiler_key", "boiler_key", Vector3(0.43, 0.06, -10.05))
	boiler_key.prompt_text = "拾起潮湿的铁钥匙"
	reveal(coin, [boiler_key])
	coin.activated.connect(_start_wash.bind(boiler_key))
	var bdoor := door("door_boiler", Vector3(-4.52, 0, -11.6), Vector3.LEFT, -1, "推开厚钢门", true, "boiler_key", "", "厚钢门锁死了，黄铜锁芯拧不动。")
	bdoor.unlock_toast = "铁钥匙拧开了门锁。"

func _start_wash(_game, dropped_key: PickupItem) -> void:
	var token := PropsKit.mount(w, Vector3(0.19, 1.14, -10.19))
	PropsKit.token(w, token)
	token.rotation.x = PI/2
	var t := InteractionMotion.motion(token)
	t.tween_property(token, "position", Vector3(0.19, 1.21, -11.14), 0.27)
	t.tween_callback(token.queue_free)
	var spin := InteractionMotion.motion(drum)
	spin.tween_interval(0.22)
	spin.tween_property(drum, "rotation:z", TAU*2, 1.42)
	var end := dropped_key.position
	dropped_key.position = Vector3(0.43, 0.56, -10.48)
	var drop := InteractionMotion.motion(dropped_key)
	drop.tween_interval(0.95)
	drop.tween_property(dropped_key, "position", end, 0.42).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

func _boiler() -> void:
	# Two landings at grade. Separate stair flights meet on the steam floor at -1.70.
	var st := decor("dirty_brick", "dark_concrete", true)
	w.room_shell(-6.2, 2.2, -21, -11.6, -1.7, 5.16, st, {}, {"ceiling": "beams", "skip": ["s", "e"], "chamfer": 0.27})
	w.wall_run("z", -11.6, -6.2, 2.2, 0, 3.46, st, [opening(-4.52)], [-1.0], false)
	w.wall_run("x", 2.2, -21, -11.6, 0, 3.46, st, [opening(-18.5)], [-1.0])
	w.wall("z", -11.6, -6.2, 2.2, -1.7, 0, "cement")
	w.wall("x", 2.2, -21, -11.6, -1.7, 0, "cement")
	w.ceiling_haunch("x", -6.2, -21, -11.6, 3.46, 1, 0.62)
	w.ceiling_haunch("x", 2.2, -21, -11.6, 3.46, -1, 0.62)
	w.gable_roof(-6.3, 2.21, -21.1, -11.67, 3.69, 1.42, "z", "corrugated", 0.06, "brick", "rust_iron", 0, true, false)
	w.floor_slab(-6.2, -2.5, -13.47, -11.6, 0, "steel")
	w.balustrade(Vector3(-6.05, 0, -13.46), Vector3(-5.45, 0, -13.46), true)
	w.balustrade(Vector3(-3.55, 0, -13.46), Vector3(-2.54, 0, -13.46), true)
	w.stairs(Vector3(-4.5, -1.7, -16.36), Vector3(-4.5, 0, -13.47), 1.92, "steel", true, "rust_iron", "brass", true)
	w.wall_run("x", -2.5, -21, -11.6, -1.7, 5.16, st, [arch(-18.5, 2.18)])
	w.stairs(Vector3(-2.14, -1.7, -18.5), Vector3(0.8, 0, -18.5), 1.98, "steel", true, "rust_iron", "brass", true)
	w.floor_slab(0.8, 2.2, -21, -11.6, 0, "dark_concrete")
	for span: Vector2 in [Vector2(-21, -19.5), Vector2(-17.5, -11.6)]:
		w.balustrade(Vector3(0.82, 0, span.x), Vector3(0.82, 0, span.y), true)
		w.wall("z", span.y if span.x == -21 else span.x, -2.5, 0.8, -1.7, 0, "dark_concrete")
	PropsKit.vessel(w, Vector3(-0.84, -1.7, -14.49), 1.1, 4.36)
	for h: float in [2.55, 2.82]:
		w.tube(Vector3(-5.85, h, -20.72), Vector3(-5.85, h, -11.77), 0.083, 0.083, "copper")
		w.tube(Vector3(-5.85, h, -14.5), Vector3(-0.82, h, -14.5), 0.08, 0.08, "copper")
	PropsKit.ceiling_pendant_cone(w, Vector3(-4.32, 2.31, -14.36), Color("ff9944"), 3.0, 8.1, false, 3.46, "coal")
	w.light(Vector3(-4.35, 1.09, -18.89), Color("f56438"), 2.1, 6.45)
	w.light(Vector3(0, 1.69, -18.34), Color("97ced7"), 1.55, 5.5)
	steam = PropsKit.steam_jet(w, Vector3(-2.56, -1.7, -18.5))
	heat = StaticBody3D.new()
	heat.name = "ScaldingSteam"
	w.add_child(heat)
	w.collision(Vector3(-2.56, -0.4, -18.5), Vector3(0.41, 2.6, 2.18), Vector3.ZERO, heat)
	_valve("inlet", Vector3(-6.03, 1.11, -12.48), PI/2, "A  进汽")
	_valve("return", Vector3(-4.56, -0.49, -20.83), 0, "B  回水")
	_refresh_pressure()

func _valve(id: String, p: Vector3, yaw: float, stamp: String) -> void:
	var wheel := PropsKit.valve(w, p, yaw, stamp)
	var m := mechanism("valve_"+id, wheel.global_position, "valve_"+id, "拧紧红漆手轮", "")
	wheels[m.flag_key] = wheel
	m.activated.connect(_refresh_pressure.bind(m.flag_key))

func _refresh_pressure(game = null, changed := "") -> void:
	var remaining := 2
	for id: String in wheels:
		if state.get_flag(id):
			var wheel: Node3D = wheels[id]
			var needle: Node3D = wheel.get_meta("needle")
			if id == changed:
				InteractionMotion.motion(wheel).tween_property(wheel, "rotation:z", PI*2.74, 0.67)
				InteractionMotion.motion(needle).tween_property(needle, "rotation:z", 2.07, 0.49).set_delay(0.24)
			elif game == null:
				needle.rotation.z = 2.07
				wheel.rotation.z = PI*0.74
			remaining -= 1
	var clear := remaining == 0
	if game == null:
		steam.visible = not clear
		steam.emitting = not clear
		heat.collision_layer = 0 if clear else 1
	if remaining == 1:
		steam.initial_velocity_min = 1.1
		steam.initial_velocity_max = 1.75
	if game and clear:
		var vent := InteractionMotion.motion(steam)
		vent.tween_interval(0.32)
		vent.tween_callback(steam.set_emitting.bind(false))
		vent.tween_interval(0.58)
		vent.tween_callback(steam.hide)
		vent.tween_callback(heat.set_collision_layer.bind(0))
	if game:
		state.set_flag("boiler_cool", clear)
		if clear:
			var hiss: AudioStreamPlayer3D = game.audio.dynamic_emitters.get("steam")
			if hiss:
				hiss.stop()
			game.hud.toast("滚烫的白汽散尽了。", 3.0)
		else:
			game.hud.toast("管道闷响了一声，白汽弱了一半。", 2.8)

func _cold_store() -> void:
	w.room_shell(2.2, 7.2, -21, -15.5, 0, 3.46, decor("ceramic", "dark_tile", true),
		{"w": [opening(-18.5)], "s": [opening(4.7)]}, {"ceiling": "coffered", "trim_only": ["w"], "ext": {"s": "brick", "e": "brick"}})
	w.gable_roof(2.33, 7.32, -21.10, -15.39, 3.68, 1.06, "z", "slate_roof", 0.05, "brick", "steel", 0, false, false)
	PropsKit.shelf(w, Vector3(4.4, 0, -20.44), 0, "samples")
	PropsKit.shelf(w, Vector3(6.64, 0, -17.41), -PI/2, "samples")
	PropsKit.desk(w, Vector3(2.95, 0, -16.94), PI/2, "steel")
	doc("sample", Vector3(3.1, 0.824, -16.91), "冷库出入单", "冷库",
		"101　自愿　留存物：一双新皮鞋。\n204　异议　留存物：一盘磁带。\n\n值班维护员拒绝在第二行签字，说磁带里是自己的声音。\n\n批注：磁带放回 204 室桌面，封死门缝。", "folder", "翻看台上的出入单")
	w.strip(Vector3(4.6, 2.91, -18.45), Color("93deff"), 6.85)
	door("cold_store", Vector3(2.2, 0, -18.5), Vector3.BACK, 1, "推开厚铁门", true)
	var out_bolt := door("shortcut_cold", Vector3(4.7, 0, -15.5), Vector3.RIGHT, -1, "拔开内侧插销", true, "", "", "", Vector3.FORWARD)
	out_bolt.unlock_toast = "冷风夹着雨点灌了进来。"
	PropsKit.plate(w, Vector3(4.7, 2.76, -15.34), 0, "冷库  /  B1", 1.58)
	PropsKit.plate(w, Vector3(4.7, 2.76, -15.67), PI, "外梯  /  2F", 1.58)

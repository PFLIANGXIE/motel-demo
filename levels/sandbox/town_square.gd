extends BaseLevel

func construct() -> void:
	setup_sky("1e2226", "596060", "4c5454", 0.42)
	add_spawn("default", Vector3(0.0, 0.05, 6.0), 0.0, 0.0)
	add_spawn("from_motel", Vector3(0.0, 0.05, 6.2), 0.0, 0.0)
	add_spawn("tram_arrival", Vector3(-4.2, 0.05, -2.5), -PI * 0.5, 0.0)

	# Rust-Belt Red Brick Street
	floor_slab(-8.0, 8.0, -9.0, 8.0, 0.0, "wet_asphalt")
	wall("x", -8.0, -9.0, 8.0, 0.0, 6.2, "brick", "cement", 0.9)
	wall("x", 8.0, -9.0, 8.0, 0.0, 6.2, "brick", "cement", 0.9)
	wall("z", -9.0, -8.0, 8.0, 0.0, 5.8, "brick", "cement", 0.9)
	wall("z", 8.0, -8.0, 8.0, 0.0, 4.0, "brick", "cement", 0.8)

	# Street sodium lamps & industrial conduits
	for z in [-5.5, 1.5]:
		tube(Vector3(7.4, 0.0, z), Vector3(7.4, 4.6, z), 0.08, 0.06, "rust_iron")
		rod(Vector3(7.4, 4.55, z), Vector3(6.3, 4.45, z), 0.07, "rust_iron")
		box(Vector3(6.2, 4.35, z), Vector3(0.45, 0.14, 0.28), "neon_amber")
		spot_light(Vector3(6.2, 4.2, z), Vector3(3.5, 0.0, z), Color("ffb96b"), 3.8, 9.5, 52.0, z < 0.0)

	# Substation Breaker Panel (East wall: x 7.6, z -3.5) -> Powers Mine-Rail Tram!
	box(Vector3(7.55, 1.35, -3.5), Vector3(0.42, 1.75, 1.35), "steel", true)
	var lamp_mesh := box(Vector3(7.32, 1.85, -3.5), Vector3(0.08, 0.22, 0.34), "neon_red")

	var breaker := Mechanism.new()
	breaker.uid = "mech_town_tram_breaker"
	breaker.flag_key = "tram_powered"
	breaker.active_prompt = "合上老街变电所总闸（恢复矿轨供电）"
	breaker.done_prompt = "矿轨供电已恢复"
	breaker.activate_toast = "变电所总闸合上——全镇矿轨电车已通电，可随时折返前期区域。"
	breaker.indicator_mesh = lamp_mesh
	breaker.active_material = palette["neon_amber"]
	breaker.inactive_material = palette["neon_red"]
	breaker.position = Vector3(7.20, 1.35, -3.5)
	add_child(breaker)
	breaker.activated.connect(func(g):
		g.state.unlock_station("sandbox_motel")
		g.state.unlock_station("sandbox_town")
	)
	breaker.sync_state(game)
	breaker.bind_to(self)

	# Industrial Supply Crate holding Black Amber Solvent (North-East: x 4.4, z -6.8)
	box(Vector3(4.4, 0.48, -6.8), Vector3(1.5, 0.96, 1.0), "timber", true)
	var solvent := PickupItem.new()
	solvent.uid = "pickup_amber_solvent"
	solvent.item_id = "amber_solvent"
	solvent.toast_override = "已取得：工业热融溶剂（可返回苍白松旅馆融开 204 室黑琥珀）"
	solvent.position = Vector3(4.4, 1.10, -6.8)
	add_child(solvent)
	cylinder(Vector3.ZERO, 0.14, 0.34, "oxide", solvent, 12)
	cylinder(Vector3(0.0, 0.20, 0.0), 0.05, 0.08, "brass", solvent, 10)
	box(Vector3(0.0, 0.02, 0.14), Vector3(0.14, 0.12, 0.02), "neon_amber", false, solvent)
	solvent.sync_state(game)
	solvent.bind_to(self)

	# Document: Mining Bureau Notice pasted on brick pillar
	var notice := DocumentProp.new()
	notice.uid = "doc_mining_notice"
	notice.doc_id = "mining_notice"
	notice.doc_title = "黑珀镇矿务局紧急通告"
	notice.doc_meta = "锈铁老街 · 变电所外墙"
	notice.doc_body = "【致全体留守镇民与维护班组】\n\n外界矿价崩盘与大裁员已不可逆转，但黑珀镇不会死去。\n凡自愿签署《秋祭永驻协议》者，均由三号洗煤厂统一注浆封存。\n若发现任何试图拆解封层、散发悲观言论之次品，维护员有权立即镇压并送入深井冷却槽。"
	notice.prompt_text = "阅读《黑珀镇矿务局紧急通告》"
	notice.position = Vector3(7.80, 1.55, -1.2)
	add_child(notice)
	box(Vector3.ZERO, Vector3(0.04, 0.56, 0.42), "paper", false, notice)
	notice.bind_to(self)

	# Mine-Rail Tram Platform & Car (West side: x -6.2, z -2.5)
	box(Vector3(-6.2, 0.22, -2.5), Vector3(2.8, 0.44, 6.2), "cement", true)
	box(Vector3(-6.5, 1.65, -2.5), Vector3(1.8, 2.4, 4.4), "rust_iron", true)
	box(Vector3(-5.58, 1.85, -2.5), Vector3(0.08, 0.9, 2.6), "window")
	light(Vector3(-5.0, 2.4, -2.5), Color("ffc270"), 1.6, 6.5)

	var tram_portal := LevelPortal.new()
	tram_portal.uid = "tram_town_station"
	tram_portal.is_tram_station = true
	tram_portal.station_id = "sandbox_town"
	tram_portal.required_flag = "tram_powered"
	tram_portal.prompt_text = "登上矿轨电车（跨图往返）"
	tram_portal.locked_hint = "矿轨电车尚未通电，请先到东侧变电所合上总闸。"
	tram_portal.position = Vector3(-5.2, 1.35, -2.5)
	add_child(tram_portal)
	tram_portal.bind_to(self)

	# Return gate on foot to Motel Highway (South: x 0.0, z 7.6)
	var foot_back := LevelPortal.new()
	foot_back.uid = "portal_town_to_motel"
	foot_back.prompt_text = "沿雾中公路返回苍白松旅馆"
	foot_back.target_level = "sandbox_motel"
	foot_back.target_spawn = "from_town"
	foot_back.travel_toast = "已沿雾中公路返回苍白松汽车旅馆。"
	foot_back.position = Vector3(0.0, 1.25, 7.65)
	add_child(foot_back)
	foot_back.bind_to(self)

	add_rain(Vector3(0.0, 7.8, -0.5), Vector3(7.0, 0.1, 8.0), 280)
	add_mist_plane(Vector3(0.0, 1.6, -7.4), Vector2(15.0, 4.2), 0.36, 2.3)

func get_audio_profile() -> Dictionary:
	return {
		"rain_db": -12.0,
		"shelter_db": -26.0,
		"air_db": -28.0,
		"emitters": [
			{"id": "substation_hum", "clip": "motor", "pos": Vector3(7.5, 1.4, -3.5), "reach": 8.0, "unit": 2.0, "db": -15.0},
		],
	}

func zone_at(p: Vector3) -> String:
	if p.x < -3.5:
		return "锈铁老街 · 矿轨电车站"
	if p.x > 4.5 and p.z < -1.0:
		return "锈铁老街 · 变电所外"
	return "锈铁老街 · 红砖雾街"

func update_atmosphere(_cam_pos: Vector3, delta: float) -> void:
	outdoor_mix = lerpf(outdoor_mix, 0.96, 1.0 - exp(-delta * 4.0))
	air.fog_density = lerpf(air.fog_density, 0.80, 1.0 - exp(-delta * 3.0))

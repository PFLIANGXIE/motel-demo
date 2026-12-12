extends Node

var g
var count := 0
var failures := 0
var report := PackedStringArray()
var out_dir := ""

func start(game, verify_dir: String, frames_dir: String) -> void:
	g = game
	await _frames(6)
	if frames_dir != "":
		# Do not consume the tester's mouse movement or keyboard while rendering.
		g.set_process_input(false)
		await _capture_frames(frames_dir)
		return
	out_dir = verify_dir

	_check(g.mode == "title", "launch opens title screen")
	_check(g.levels.current_level_id == "01_motel", "initial level is 01_motel")
	var film_mat := g.film_rect.material as ShaderMaterial
	_check(film_mat != null and film_mat.get_shader_parameter("pixel_resolution") == Vector2(560.0, 315.0), "default retro pixel resolution is 560x315")

	# 1. Start New Game -> indoors inside coffered Reception with flashlight
	g.start_new_game()
	await _frames(4)
	_check(g.mode == "play" and g.levels.current_level_id == "01_motel", "new game spawns in indoor reception")
	_check(g.levels.current_level.zone_at(g.player.global_position) == "苍白松旅馆 · 值班接待室", "spawn is indoors inside duty room")
	_check(g.find_children("*", "CharacterBody3D", true, false).size() == 1, "no enemies spawned in Chapter 1")
	_check(g.state.inventory.has_item("flashlight") and g.state.inventory.items_in_tab("tools").has("flashlight"), "starts with flashlight in tools tab")

	# 2. Indoor Reception: read ledger, pick up crowbar, Room 101 key & dry batteries (supplies stack)
	await _focus_and_use(_find_interactable("doc_motel_ledger"), Vector3(-8.5, 0.05, 4.88))
	_check(g.mode == "document" and g.state.documents.has("motel_ledger"), "motel ledger recorded")
	g.set_mode("play")
	await _frames(2)

	await _focus_and_use(_find_interactable("pickup_motel_crowbar"), Vector3(-8.2, 0.05, 2.45))
	_check(g.state.inventory.has_item("crowbar") and g.player.status == "crowbar", "crowbar picked & auto-equipped")
	_check(g.state.inventory.hotbar[0] == "crowbar", "crowbar auto-bound to hotbar slot 1")
	g.player.equip_time = 0.0
	g.player.action()
	await _frames(16)
	_check(g.player.attack_time > 0.0 and not g.player.sweep_pending, "3-phase crowbar swing executes and triggers impact frame")

	await _focus_and_use(_find_interactable("pickup_motel_battery_desk"), Vector3(-8.5, 0.05, 5.48))
	_check(g.state.inventory.count_of("dry_battery") == 2 and g.state.inventory.items_in_tab("supplies").has("dry_battery"), "2x dry batteries stacked in supplies tab")
	_check(g.state.inventory.hotbar[1] == "dry_battery", "dry_battery auto-bound to hotbar slot 2")

	# Verify flashlight drain + hotbar quick-use battery recharge
	g.state.torch_charge = 40.0
	g.hotbar_select(1)
	_check(g.state.torch_charge >= 99.9 and g.state.inventory.count_of("dry_battery") == 1, "hotbar quick-use battery recharges flashlight and decrements stack")

	# The desk lock accepts keyboard digits, keypad keys, correction and clicks.
	Engine.time_scale = 3.0
	g.toggle_torch()
	await _frames(6)
	_check(g.player.torch.visible and is_equal_approx(g.player.torch.spot_angle, 33.0), "flashlight aperture opens")
	g.toggle_torch()
	await _frames(4)
	_check(not g.player.torch.visible, "flashlight aperture closes")
	_check(not _find_interactable("pickup_room_101_key").visible, "rack key hidden before the correct ledger time")
	await _use("door_motel_101", Vector3(-8.2, 0.05, -2.45))
	_check(not g.state.is_door_unlocked("door_motel_101"), "101 locked before claiming its key")
	await _use("motel_rack", Vector3(-8.5, 0.05, 3.52))
	_check(g.mode == "lock", "rack opens modal panel")
	if g.mode == "lock":
		_key(KEY_0)
		_key(KEY_ESCAPE)
		_check(g.mode == "play" and not g.state.get_flag("motel_rack"), "cancel does not open rack")
	await _use("motel_rack", Vector3(-8.5, 0.05, 3.52))
	if g.mode == "lock":
		_key(KEY_2)
		_key(KEY_0)
		_key(KEY_BACKSPACE)
		_key(KEY_KP_1)
		_key(KEY_ENTER)
		_check(g.mode == "lock" and g.hud.lock_view.digits == "21", "short input rejected and backspace works")
		g.hud.lock_view.keys["1"].pressed.emit()
		g.hud.lock_view.keys["7"].pressed.emit()
		await _frames(5)
		_check_wheels()
		g.hud.lock_view.keys["开锁"].pressed.emit()
		await _frames(10)
	_check(g.mode == "play" and g.state.get_flag("motel_rack"), "rack accepts mixed keyboard and button input")
	await _use("pickup_room_101_key", Vector3(-8.5, 0.05, 3.92))
	var inv: InventorySystem = g.state.inventory
	_check(inv.items_in_tab("keys").has("room_101_key"), "brass key stored in keys tab")
	await _use("door_motel_101", Vector3(-8.2, 0.05, -2.45))
	_check(g.state.is_door_unlocked("door_motel_101") and inv.is_used("room_101_key"), "101 key archived")
	await _test_hinge()
	await _read_at("room101_letter", Vector3(-11.4, 0.05, -2.72))
	await _use("pickup_laundry_token", Vector3(-11.39, 0.05, -2.1))
	_check(inv.items_in_tab("puzzle").has("laundry_token"), "coin on Martha's table")
	for id: String in ["main_fuse", "laundry_token"]:
		var def := inv.get_def(id)
		var icon: Array = PixelIcons.ART.get(def.icon, [])
		var valid := icon.size() == 16
		for row: String in icon:
			valid = valid and row.length() == 16
		_check(valid and def.tab == "puzzle" and def.has("back") and def.has("source"), id+" has 16x16 icon, tab, source and reverse")
	await _use("door_motel_102", Vector3(-8, 0.05, -8.1))
	await _read_at("miner_note", Vector3(-12.4, 0.05, -7.28))
	await _use("pry_miner", Vector3(-12.35, 0.05, -7.63))
	await _use("pickup_photo_left", Vector3(-12.35, 0.05, -7.63))
	await _use("door_motel_103", Vector3(-8, 0.05, -13.5))
	await _read_at("countdown", Vector3(-12.36, 0.05, -14.21))
	await _use("pickup_photo_right", Vector3(-12.85, 0.05, -14.24))
	_check(inv.has_item("photo_left") and inv.has_item("photo_right"), "both torn halves recovered")
	_check(not g.combine_items("photo_left", "laundry_token") and inv.has_item("laundry_token"), "invalid recipe preserves ingredients")
	await _use("office", Vector3(-5.94, 0.05, 4.85))
	await _read_at("gate_procedure", Vector3(-1.19, 0.05, 5.62))
	await _use("manager_safe", Vector3(-2.43, 0.05, 4.56))
	_check(g.mode == "play" and not _find_interactable("pickup_motel_gate_key").visible, "cannot use safe before fitting the photo")
	g.set_mode("inventory")
	_key(KEY_E)
	_join_picture()
	var merged: TextureRect = g.hud.backpack_view.detailed_icon
	_check(g.hud.backpack_view.selected_id == "festival_photo" and merged.modulate.a == 0.0, "combination assembles the two icons before revealing the print")
	await _frames(10)
	_check(merged.modulate.a == 1.0 and inv.has_item("festival_photo") and not inv.has_item("photo_right") and not inv.has_item("photo_left"), "reverse recipe combines both halves once")
	_key(KEY_ESCAPE)
	await _use("manager_safe", Vector3(-2.5, 0.05, 4.56))
	_check(g.mode == "play", "safe still needs reverse inspection")
	g.set_mode("inventory")
	await _frames(2)
	_check(g.mode == "inventory" and is_instance_valid(g.hud.backpack_view), "categorized backpack opens")
	_key(KEY_E)
	_bag_click("item_festival_photo")
	_key(KEY_F)
	await _frames(7)
	_check(g.hud.backpack_view.detailed_icon.flip_h and is_equal_approx(g.hud.backpack_view.detailed_icon.scale.x, 1.0), "inspection finishes on the reverse at full width")
	_key(KEY_5)
	_check(g.hud.backpack_view.showing_back and g.state.documents.has("festival_photo_back") and inv.examined.get("festival_photo", false), "F flips the picture and archives its hole order")
	_check(inv.hotbar[4] == "festival_photo", "bind picture to slot 5 in inventory")
	_key(KEY_ESCAPE)
	await _use("door_cleaning", Vector3(-7.67, 0.05, -0.48))
	await _read_at("janitor", Vector3(-3.12, 0.05, -0.15))
	await _use("service_office", Vector3(0.45, 0.05, 3.1))
	await _use("shortcut_cleaning", Vector3(0.58, 0.05, -0.55))
	_check(not g.state.is_door_unlocked("shortcut_cleaning"), "cleaning room bolt rejects approach from inside")

	await _use("door_motel_courtyard_exit", Vector3(0.58, 0.05, -4.8))
	await _use("mech_motel_east_power", Vector3(0.48, 0.05, -5.0))
	_check(not g.state.get_flag("motel_east_power") and not g.state.is_door_unlocked("door_motel_courtyard_exit"), "pressure interlock holds both switch and gate")
	await _read_at("laundry_order", Vector3(-1.92, 0.05, -4.88))
	await _use("door_boiler", Vector3(-4.52, 0.05, -10.1))
	_check(not g.state.is_door_unlocked("door_boiler"), "boiler interlocked before laundry")
	await _use("wash_coin", Vector3(0.2, 0.05, -9.48))
	_check(g.state.get_flag("wash_complete") and not inv.has_item("laundry_token"), "coin accepted and consumed")
	_check(absf(g.levels.current_level.service.drum.rotation.z) > 0.01, "washing drum spins after accepting token")
	await _use("door_boiler", Vector3(-4.52, 0.05, -10.1))
	_check(g.state.is_door_unlocked("door_boiler"), "laundry releases boiler door")
	await _use("valve_inlet", Vector3(-4.48, 0.05, -12.53))
	_pressure(false)
	g.leave_to_title()
	await _frames(2)
	g.resume_game()
	await _frames(5)
	_check(g.state.get_flag("valve_inlet") and not g.state.get_flag("valve_return") and not inv.has_item("laundry_token"), "one valve and spent coin persist")
	_pressure(false)
	await _use("valve_return", Vector3(-4.56, -1.65, -19.4))
	_pressure(true)
	await _use("cold_store", Vector3(1.22, 0.05, -18.5))
	await _read_at("sample", Vector3(4.36, 0.05, -16.9))
	await _use("shortcut_cold", Vector3(4.7, 0.05, -14.13))
	_check(not g.state.is_door_unlocked("shortcut_cold"), "cold store bolt rejects yard approach")
	await _use("shortcut_cold", Vector3(4.7, 0.05, -16.94))
	await _use("shortcut_cleaning", Vector3(3.58, 0.05, -0.55))
	_check(g.state.is_door_unlocked("shortcut_cold") and g.state.is_door_unlocked("shortcut_cleaning"), "both shortcuts release from bolt side")
	await _use("mech_motel_east_power", Vector3(0.48, 0.05, -5.0))
	await _use("door_motel_courtyard_exit", Vector3(0.5, 0.05, -4.8))
	_check(g.state.get_flag("motel_east_power") and g.state.is_door_unlocked("door_motel_courtyard_exit"), "courtyard door opens after switch")
	await _use("tram_motel_stop", Vector3(6.9, 0.05, 9.98))
	_check(g.mode == "play" and not g.state.get_flag("tram_powered"), "unpowered tram unavailable")

	await _use("door_motel_201", Vector3(12.55, 3.85, -8.5))
	await _read_at("hour_hand", Vector3(17.43, 3.85, -9.17))
	await _use("door_motel_202", Vector3(12.47, 3.85, -3.5))
	await _read_at("baggage", Vector3(17.78, 3.85, -2.89))
	await _use("door_attic_cache", Vector3(16.62, 6.4, -2.25))
	await _use("door_motel_203", Vector3(12.47, 3.85, 1.5))
	await _read_at("watch_shift", Vector3(16.73, 3.85, 2.25))
	_check(not _find_interactable("doc_minute_hand").visible, "closed vent conceals the minute clue")
	await _use("pry_vent", Vector3(18.9, 3.85, 2.43))
	await _read_at("minute_hand", Vector3(18.9, 3.85, 2.43))
	await _use("door_motel_204_amber", Vector3(12.51, 3.85, 6.5))
	await _use("door_motel_oil_pit", Vector3(19.35, -1.4, 5.4))
	_check(not g.state.is_door_unlocked("door_attic_cache") and not g.state.is_door_unlocked("door_motel_oil_pit") and not g.state.is_door_unlocked("door_motel_204_amber"), "all three return visits blocked on first pass")
	_check(not _find_interactable("doc_attic_tags").visible, "attic record cannot be looted through lid")
	await _use("manager_safe", Vector3(-2.56, 0.05, 4.6))
	_check(g.mode == "lock", "safe accepts fitted and inspected picture")
	if g.mode == "lock":
		for k: Key in [KEY_1, KEY_0, KEY_4, KEY_2, KEY_ENTER]:
			_key(k)
		_check(g.mode == "lock" and g.hud.lock_view.digits == "" and not g.state.get_flag("manager_safe"), "normal clock order rejected and tumblers reset")
		for k: Key in [KEY_4, KEY_2, KEY_1, KEY_0, KEY_ENTER]:
			_key(k)
	_check(g.mode == "play" and g.state.get_flag("manager_safe"), "reversed minute/hour order opens safe")
	_check(not _find_interactable("pickup_motel_gate_key").visible, "key unreachable while safe is turning")
	await _frames(18)
	await _use("pickup_motel_gate_key", Vector3(-2.52, 0.05, 4.36))
	_check(inv.has_item("motel_gate_key"), "GATE-01 retrieved from safe")
	await _use("portal_motel_highway_gate", Vector3(9.75, 0.05, -13.87))
	_check(g.levels.current_level_id == "01_motel" and not inv.is_used("motel_gate_key"), "key alone cannot bypass power requirement")
	await _use("store", Vector3(12.56, 0.05, -3.87))
	await _read_at("dispatch", Vector3(17, 0.05, -2.25))
	await _use("booth", Vector3(17.3, 0.05, -4.55))
	await _use("highway_breaker", Vector3(18.65, 0.05, -9.26))
	_check(not g.state.get_flag("highway_power") and not _find_interactable("pickup_main_fuse").visible, "no power before breaking crate")
	var before: int = inv.count_of("dry_battery")
	await _aim(_find_interactable("pry_store"), Vector3(18.63, 0.05, -1.52))
	g.player.action()
	await _frames(24)
	_check(g.state.get_flag("store_open"), "physical crowbar swing opens the store crate")
	await _use("pickup_main_fuse", Vector3(18.63, 0.05, -1.52))
	await _use("pickup_store_battery", Vector3(18.63, 0.05, -1.32))
	_check(inv.has_item("main_fuse") and inv.count_of("dry_battery") == before+2, "fuse and supplies separately collected")
	inv.bind_hotbar(2, "main_fuse")
	g.hotbar_select(2)
	await _use("highway_breaker", Vector3(18.65, 0.05, -9.26))
	_check(g.state.get_flag("highway_power") and not inv.has_item("main_fuse") and inv.hotbar[2] == "" and g.held_item == "", "fuse installed and removed from inventory and quickbar")
	_rain()
	await _use("portal_motel_highway_gate", Vector3(9.75, 0.05, -13.87))
	await _frames(4)
	_check(g.levels.current_level_id == "02_town", "highway gate transitions to 02_town")
	_check(g.state.inventory.is_used("motel_gate_key"), "GATE-01 key marked used after highway gate")
	_check(g.find_children("*", "CharacterBody3D", true, false).size() == 1, "no enemies spawned in Chapter 2")

	# 7. Chapter 2 Darkroom: read retouch memo, pick up dry battery & Bolt Cutters
	await _focus_and_use(_find_interactable("doc_darkroom_memo"), Vector3(-8.1, 0.05, 4.8))
	g.set_mode("play")
	await _frames(2)
	await _focus_and_use(_find_interactable("pickup_town_battery_darkroom"), Vector3(-8.2, 0.05, 8.15))
	_check(g.state.inventory.count_of("dry_battery") == 4, "darkroom battery stacks onto supplies")
	await _focus_and_use(_find_interactable("pickup_bolt_cutters"), Vector3(-7.2, 0.05, 6.9))
	_check(g.state.inventory.has_item("bolt_cutters") and g.state.inventory.hotbar[2] == "bolt_cutters", "bolt_cutters collected & auto-bound to hotbar slot 3")

	# 8. Chapter 2 Haunched B1 Tunnel: power tram & collect amber_solvent
	await _focus_and_use(_find_interactable("mech_town_tram_breaker"), Vector3(8.5, 0.05, -5.2))
	_check(bool(g.state.get_flag("tram_powered", false)), "B1 substation breaker powers tram network")
	await _focus_and_use(_find_interactable("pickup_amber_solvent"), Vector3(7.4, 0.05, -9.1))
	_check(g.state.inventory.has_item("amber_solvent") and g.state.inventory.hotbar[3] == "amber_solvent", "amber_solvent collected & auto-bound to hotbar slot 4")

	# 9. Board Mine-Rail Tram -> Backtrack to Chapter 1!
	await _focus_and_use(_find_interactable("tram_town_station"), Vector3(-3.8, 0.05, -5.8))
	_check(g.mode == "tram" and is_instance_valid(g.hud.tram_view), "tram opens schematic network UI")
	_check(g.hud.tram_view._anomalies_left("01_motel") == 3, "map reports three remaining return sites")
	g.hud.tram_view.first_focus.pressed.emit()
	await _arrived()
	await _frames(4)
	_check(g.levels.current_level_id == "01_motel", "tram backtracks to 01_motel")

	_check(g.player.position.distance_to(Vector3(4.18, 0, 10.59)) < 0.15, "tram arrival clear of structures")
	await _use("tram_motel_stop", Vector3(6.9, 0.05, 9.98))
	_check(g.mode == "tram", "return platform available after substation")
	g.set_mode("play")
	await _use("door_motel_oil_pit", Vector3(19.35, -1.4, 5.4))
	_check(g.state.is_door_unlocked("door_motel_oil_pit") and g.state.get_flag("motel_oil_pit_opened"), "bolt cutters release the oil grate")
	await _read_at("oil_pit_escape", Vector3(24.61, -1.4, 6.08))
	await _use("pickup_oil_cells", Vector3(24.06, -1.4, 6.08))
	_anomalies(2)
	await _use("door_attic_cache", Vector3(16.62, 6.4, -2.25))
	await _read_at("attic_tags", Vector3(16.62, 6.4, -2.25))
	_anomalies(1)
	await _use("door_motel_204_amber", Vector3(12.51, 3.85, 6.5))
	_check(g.state.get_flag("motel_204_melted"), "solvent removes the door seal")
	var d204 := _find_interactable("door_motel_204_amber") as LockedDoor
	_check(not d204.seal_visual.visible and d204.enabled and d204.is_open, "melt completes before the 204 hinge is reusable")
	_anomalies(0)
	await _use("pickup_oath_tape", Vector3(18.73, 3.85, 6.73))
	g.examine_item("oath_tape")
	_check(inv.count_truth_evidence() == 1 and inv.items_in_tab("evidence").has("oath_tape") and g.state.get_flag("truth_evidence_oath") and g.state.documents.has("oath_transcript"), "truth evidence one and its testimony")

	# 11. Save v3 -> Title -> Resume verification (hotbar, stacks, examined, used keys, torch charge)
	var saved_pos: Vector3 = g.player.global_position
	g.state.torch_charge = 73.5
	g.leave_to_title()
	await _frames(3)
	g.resume_game()
	await _frames(4)
	_check(g.mode == "play" and g.levels.current_level_id == "01_motel", "resume restores level")
	_check(g.player.global_position.distance_to(saved_pos) < 0.15, "resume restores exact 2F position")
	_check(g.state.inventory.hotbar[0] == "crowbar" and g.state.inventory.hotbar[4] == "festival_photo", "resume restores custom hotbar bindings")
	_check(g.state.inventory.count_of("dry_battery") == 6 and absf(g.state.torch_charge - 73.5) < 0.2, "resume restores stacks and torch charge")
	_check(g.state.inventory.is_used("room_101_key") and bool(g.state.inventory.examined.get("festival_photo", false)), "resume restores used-key & examined flags")
	_check(g.state.is_door_unlocked("door_motel_204_amber") and g.state.is_door_unlocked("door_motel_oil_pit"), "resume restores both backtracking unlocks")
	var resumed := _find_interactable("door_motel_204_amber") as LockedDoor
	_check(not resumed.seal_visual.visible and resumed.is_open and resumed.enabled, "204 resumes in its final pose")

	_pressure(true)
	_anomalies(0)
	for id: String in ["manager_safe", "highway_power", "wash_complete", "store_open", "vent_open", "valve_inlet", "valve_return"]:
		_check(g.state.get_flag(id), "resume flag "+id)
	for id: String in ["pickup_motel_gate_key", "pickup_main_fuse", "pickup_laundry_token", "pickup_store_battery", "pickup_oath_tape"]:
		_check(not _find_interactable(id).visible and not _find_interactable(id).enabled, "no respawn "+id)
	_check(g.state.documents.has("attic_tags") and g.state.documents.has("oil_pit_escape") and inv.has_item("oath_tape"), "all three rewards persist")
	_check(g.find_children("*", "CharacterBody3D", true, false).size() == 1 and get_tree().get_nodes_in_group("threat_anchors").size() == 3, "anchors without live threats on return")
	await _walk_links()
	await _use("portal_motel_highway_gate", Vector3(9.75, 0.05, -13.87))
	await _use("portal_town_to_motel", Vector3(0, 0.05, 9.18))
	_check(g.levels.current_level_id == "01_motel" and g.player.position.distance_to(Vector3(9.75, 0, -13.45)) < 0.15, "walk back through highway gate to updated spawn")
	await _test_hand()
	_legacy()
	var summary := "CHECKS %d  FAILURES %d" % [count, failures]
	report.append(summary)
	print(summary)
	var f := FileAccess.open(out_dir.path_join("result.txt"), FileAccess.WRITE)
	if f:
		f.store_string("\n".join(report))
		f.close()
	g.quit_game(0 if failures == 0 else 2)

func _use(id: String, p: Vector3) -> void:
	await _focus_and_use(_find_interactable(id), p)

func _read_at(id: String, p: Vector3) -> void:
	await _use("doc_"+id, p)
	_check(g.mode == "document" and g.state.documents.has(id), "archive "+id)
	g.set_mode("play")

func _key(k: Key) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.pressed = true
	g._input(e)

func _bag_click(id: String) -> void:
	var button := g.hud.backpack_view.find_child(id, true, false) as Button
	_check(button != null, "inventory button " + id)
	if button:
		button.pressed.emit()

func _check_wheels() -> void:
	for wheel: Label in g.hud.lock_view.slots:
		var window := wheel.get_parent() as Control
		_check(window.get_global_rect().encloses(wheel.get_global_rect()) and wheel.size.y>=wheel.get_minimum_size().y, "digits fit lock window after roll " + wheel.text)

func _join_picture() -> void:
	_bag_click("item_photo_right")
	_bag_click("combine")
	_bag_click("item_photo_left")

func _test_hand() -> void:
	var inv: InventorySystem = g.state.inventory
	var saved := inv.hotbar.duplicate()
	Engine.time_scale = 3.0
	for id: String in ["oath_tape", "festival_photo", "bolt_cutters", "amber_solvent", "room_101_key", "motel_gate_key"]:
		inv.bind_hotbar(4, id)
		g.hotbar_select(4)
		await _frames(9)
		var model: Node3D = g.player.carried
		_check(g.player.carried_id == id and is_instance_valid(model) and model.get_child_count() >= 2 and g.player.view_layer.visible, "3D quickbar model "+id)
		g.hotbar_select(4)
		await _frames(8)
		_check(g.held_item == "" and not g.player.view_layer.visible, "holster "+id)
	inv.hotbar.assign(saved)
	Engine.time_scale = 1.0

func _test_hinge() -> void:
	var d := _find_interactable("door_motel_101") as LockedDoor
	await _aim(d, Vector3(-10.28, 0.05, -2.45))
	g.use_focused()
	_check(d.is_open and d.enabled, "no closing into player in swept area")
	await _aim(d, Vector3(-8.43, 0.05, -2.45))
	g.use_focused()
	await _frames(4)
	_check(not d.enabled and not d.is_open, "door moving closed")
	d.interact(g)
	_check(not d.is_open, "interrupted hinge ignores rapid second use")
	g.leave_to_title()
	g.resume_game()
	await _frames(5)
	d = _find_interactable("door_motel_101") as LockedDoor
	_check(d.enabled and not d.is_open and d.latch_released and is_equal_approx(d.door_body.rotation.y, d.closed_rot_y), "mid-swing reload restores shut but unlocked leaf")
	await _use("door_motel_101", Vector3(-8.43, 0.05, -2.45))
	_check(d.is_open and d.enabled, "reopen without reusing key")

func _anomalies(expected: int) -> void:
	g.open_tram_menu()
	_check(g.hud.tram_view._anomalies_left("01_motel") == expected, "motel anomaly count %d"%expected)
	g.set_mode("play")

func _pressure(clear: bool) -> void:
	var zone = g.levels.current_level.service
	var query := PhysicsRayQueryParameters3D.create(Vector3(-3.48, -0.4, -18.5), Vector3(-2.18, -0.4, -18.5), 1)
	var hit := g.get_world_3d().direct_space_state.intersect_ray(query) as Dictionary
	_check(g.state.get_flag("boiler_cool") == clear and hit.is_empty() == clear and zone.steam.emitting != clear and zone.steam.visible != clear, "steam, collision and pressure interlock agree, clear="+str(clear))

func _rain() -> void:
	var roofs: Array[Rect2] = [Rect2(-16, -21.18, 18.5, 29.2), Rect2(2.2, -21.2, 5.2, 5.88), Rect2(11.32, -11.25, 15.8, 20.5),
		Rect2(7.49, -3.21, 3.83, 6.14), Rect2(2.96, 9.48, 7.98, 2.45), Rect2(2.2, -6.14, 1.87, 2.68)]
	var drops_list := get_tree().get_nodes_in_group("motel_rain")
	_check(drops_list.size() >= 5, "separate exterior rain emitters")
	for drops: CPUParticles3D in drops_list:
		var e := drops.emission_box_extents
		var p := drops.global_position
		var area := Rect2(p.x-e.x, p.z-e.z, e.x*2, e.z*2).grow(0.02)
		for roof: Rect2 in roofs:
			_check(not area.intersects(roof) and drops.direction == Vector3.DOWN and drops.spread == 0.0 and drops.gravity.x == 0.0 and drops.gravity.z == 0.0, "vertical rain clear of roofs "+drops.name+" / "+str(roof.position))

func _legacy() -> void:
	var old := WorldState.new()
	old.apply_save_dict({"version": 2, "level_id": "02_town", "inventory": ["crowbar", "motel_gate_key", "festival_photo"],
		"unlocked_doors": {"portal_motel_highway_gate": true}})
	_check(old.inventory.has_item("flashlight") and old.inventory.hotbar[0] == "crowbar" and old.get_flag("highway_power") and old.is_picked("pickup_photo_left"), "v2 migrates completed journey without duplicate items")
	old.apply_save_dict({"version": 3, "level_id": "01_motel", "inventory": {"items": ["room_101_key"]}})
	_check(old.get_flag("motel_rack") and not old.get_flag("highway_power"), "old v3 preserves partial progress")

# Drive the actual CharacterBody through doorways, stair heads and landings.
# Each route has a single setup position. There are no teleports between waypoints.
func _walk_links() -> void:
	Engine.time_scale = 3.0
	await _route("west gallery", [Vector3(-8, 0, 5.8), Vector3(-8, 0, -2.45), Vector3(-11, 0, -2.45), Vector3(-8, 0, -2.45), Vector3(-8, 0, -8.1), Vector3(-11.6, 0, -8.1), Vector3(-8, 0, -8.1), Vector3(-8, 0, -13.5), Vector3(-11.68, 0, -13.5)])
	await _route("office to cleaning shortcut", [Vector3(-7.9, 0, 4.85), Vector3(0.45, 0, 4.85), Vector3(0.45, 0, -0.55), Vector3(3.75, 0, -0.55), Vector3(-8, 0, -0.55)])
	await _route("decontamination to yard", [Vector3(-8, 0, -4.8), Vector3(5.1, 0, -4.8)])
	await _route("laundry boiler cold store", [Vector3(-4.5, 0, -4.8), Vector3(-4.5, 0, -12.43), Vector3(-4.5, -1.7, -18.5), Vector3(4.7, 0, -18.5), Vector3(4.7, 0, -13.9), Vector3(4.7, 0, -18.5), Vector3(-4.5, -1.7, -18.5), Vector3(-4.5, 0, -10.7)])
	await _route("north stairs and skylight", [Vector3(4.7, 0, -13.8), Vector3(4.7, 0, -10), Vector3(12.83, 3.8, -10), Vector3(12.83, 3.8, -8.5), Vector3(17.44, 3.8, -8.5)])
	await _route("attic both ways", [Vector3(12.78, 3.8, -8.5), Vector3(12.78, 3.8, -3.5), Vector3(15.03, 3.8, -3.5), Vector3(15.03, 3.8, -4.88), Vector3(20, 6.35, -4.88), Vector3(20, 6.35, -2.86), Vector3(16.71, 6.35, -2.86), Vector3(20, 6.35, -2.86), Vector3(20, 6.35, -4.88), Vector3(15.03, 3.8, -4.88)])
	await _route("surveillance and 204", [Vector3(12.76, 3.8, -3.5), Vector3(12.76, 3.8, 1.5), Vector3(18.9, 3.8, 1.5), Vector3(12.76, 3.8, 1.5), Vector3(12.76, 3.8, 6.5), Vector3(18.82, 3.8, 6.5)])
	await _route("south stairs to tram", [Vector3(12.76, 3.8, 6.5), Vector3(12.76, 3.8, 8), Vector3(4.66, 0, 8), Vector3(4.66, 0, 10.08), Vector3(6.9, 0, 10.08)])
	await _route("pump canopy store and booth", [Vector3(6.1, 0, -0.12), Vector3(11.97, 0, -0.12), Vector3(11.97, 0, -3.87), Vector3(17.3, 0, -3.87), Vector3(17.3, 0, -8.49), Vector3(18.64, 0, -9.36)])
	await _route("repair trench and reservoir", [Vector3(8.1, 0, 5.4), Vector3(15.45, 0, 5.4), Vector3(19.4, -1.45, 5.4), Vector3(23.68, -1.45, 5.4), Vector3(15.1, 0, 5.4)])
	await _route("yard to checkpoint", [Vector3(4.35, 0, -4.8), Vector3(4.35, 0, -13.77), Vector3(9.75, 0, -13.77)])
	Engine.time_scale = 1.0

func _route(label: String, points: Array) -> void:
	g.player.place(points[0]+Vector3.UP*0.04)
	await _frames(3)
	for i in range(1, points.size()):
		var target: Vector3 = points[i]
		var dist: float = target.distance_to(g.player.position)
		for step in range(ceili(dist*9)+19):
			var d: Vector3 = target-g.player.position
			if Vector2(d.x, d.z).length() < 0.14:
				break
			g.player.rotation.y = atan2(-d.x, -d.z)
			Input.action_press("walk_forward")
			await get_tree().physics_frame
		Input.action_release("walk_forward")
		await _frames(4)
		var actual: Vector3 = g.player.position
		var ok: bool = actual.distance_to(target) < 0.34 and g.player.is_on_floor()
		_check(ok, label+" to "+str(target)+" reached "+str(actual))
		if not ok:
			return

func _capture_frames(dir: String) -> void:
	await _snap(dir, "title")
	g.start_new_game()
	await _frames(6)
	g.hud.toast_time = 0.0
	await _scene(dir, "reception", Vector3(-6, 0.04, 6.8), Vector3(-10.1, 1.55, 4.56))
	await _scene(dir, "hud_reticle_prompt", Vector3(-8.45, 0.04, 4.88), Vector3(-9.82, 1.135, 4.88))
	g.use_focused()
	await _frames(3)
	await _snap(dir, "ui_archive_paper")
	g.set_mode("play")
	g.state.inventory.add_item("crowbar")
	g.state.inventory.add_item("dry_battery", 2)
	g.state.inventory.add_item("room_101_key")
	g.state.inventory.mark_used("room_101_key")
	g.state.inventory.add_item("main_fuse")
	g.state.inventory.add_item("photo_left")
	g.state.inventory.add_item("photo_right")
	g.state.torch_charge = 82.0
	g.equip_hand("crowbar", false)
	g.hud.flash_hotbar(0)
	await _scene(dir, "hud_corridor_hotbar", Vector3(-8, 0.04, 1.33), Vector3(-8, 1.69, -15.9))
	g.set_mode("inventory")
	await _frames(4)
	await _snap(dir, "ui_backpack_tools")
	_key(KEY_E)
	_join_picture()
	await _snap(dir, "ui_backpack_merge", 4)
	await _frames(21)
	_key(KEY_F)
	await _frames(5)
	await _snap(dir, "ui_backpack_examine")
	g.state.set_flag("tram_powered")
	g.state.unlock_station("02_town")
	g.open_tram_menu()
	await _frames(4)
	await _snap(dir, "ui_tram_map")
	g.set_mode("settings")
	await _frames(4)
	await _snap(dir, "ui_settings")
	g.set_mode("play")
	g.equip_hand("empty", false)
	g.hud.play_hud.caption_time = 0.0
	await _aim(_find_interactable("door_motel_101"), Vector3(-8.2, 0.05, -2.45))
	g.use_focused()
	await _snap(dir, "anim_hinge", 11)
	await _frames(24)
	await _scene(dir, "manager", Vector3(-2.1, 0.04, 5.12), Vector3(-2.6, 1.01, 3.14))
	_find_interactable("manager_safe").interact(g)
	g.hud.lock_view.press("4")
	g.hud.lock_view.press("2")
	await _frames(4)
	await _snap(dir, "ui_lock")
	_check_wheels()
	g.hud.lock_view.press("1")
	g.hud.lock_view.press("0")
	g.hud.lock_view.press("开锁")
	await _snap(dir, "anim_safe", 28)
	await _frames(36)
	await _scene(dir, "safe_open", Vector3(-1.86, 0.04, 4.24), Vector3(-2.51, 0.89, 2.79))
	var views := [
		["101", Vector3(-10.38, 0.04, -1.46), Vector3(-12.88, 1.27, -2.55)],
		["102", Vector3(-10.54, 0.04, -8.18), Vector3(-14.63, 0.95, -8.23)],
		["103", Vector3(-11.22, 0.04, -12.05), Vector3(-13.12, 1.35, -15.69)],
		["cleaning", Vector3(0.98, 0.04, 0.51), Vector3(-3.4, 1.19, -0.74)],
		["wash_hall", Vector3(-5.55, 0.04, -4.77), Vector3(1.98, 1.54, -4.8)],
		["laundry", Vector3(-3.46, 0.04, -7.58), Vector3(-1.16, 1.23, -10.7)],
		["boiler_entry", Vector3(-4.5, 0.04, -12.9), Vector3(-4.53, -0.25, -18.1)],
		["steam", Vector3(-5.36, -1.66, -17.41), Vector3(-2.53, -0.52, -18.55)],
		["cold", Vector3(4.07, 0.04, -16.12), Vector3(5.17, 1.12, -19.7)],
		["north", Vector3(3.62, 0.04, -13.76), Vector3(10.97, 3.86, -7.29)],
		["yard", Vector3(5.62, 0.04, -6.34), Vector3(7.0, 2.27, 3.92)],
		["outdoor_560", Vector3(12.9, 3.84, -10.32), Vector3(11.24, 5.33, 3.7)],
		["veranda", Vector3(12.51, 3.84, 1.45), Vector3(5.61, 2.67, 3.81)],
		["201", Vector3(15.5, 3.84, -6.74), Vector3(17.57, 6.14, -10.18)],
		["202", Vector3(14.83, 3.84, -3.35), Vector3(18.75, 5.71, -3.37)],
		["attic", Vector3(19.88, 6.39, -3.05), Vector3(15.34, 7.28, -2.43)],
		["203", Vector3(18.1, 3.84, 0.01), Vector3(17.75, 5.12, 3.92)],
		["seal", Vector3(12.23, 3.84, 5.62), Vector3(13.86, 5.08, 6.5)],
		["shop", Vector3(15.14, 0.04, -3.94), Vector3(18.55, 1.27, -1.07)],
		["booth", Vector3(16.83, 0.04, -6.76), Vector3(17.51, 1.49, -10.25)],
		["trench", Vector3(14.96, 0.04, 5.41), Vector3(20.75, -0.17, 5.4)],
		["grate", Vector3(18.76, -1.41, 5.4), Vector3(20.84, -0.23, 5.4)],
		["gate", Vector3(9.69, 0.04, -11.84), Vector3(9.75, 1.74, -15.4)],
		["tram", Vector3(3.48, 0.04, 9.5), Vector3(7.46, 1.55, 11.9)]
	]
	for view: Array in views:
		await _scene(dir, view[0], view[1], view[2])
	for id: String in ["bolt_cutters", "amber_solvent"]:
		g.state.inventory.add_item(id)
	g.state.inventory.add_item("laundry_token")
	g.state.inventory.add_item("oath_tape")
	for id: String in ["bolt_cutters", "amber_solvent", "festival_photo", "oath_tape", "main_fuse", "laundry_token", "room_101_key"]:
		g.state.inventory.bind_hotbar(4, id)
		g.hotbar_select(4)
		g.hud.toast_time = 0
		await _snap(dir, "grip_"+id, 19)
		g.hotbar_select(4)
		await _frames(11)
	g.hud.play_hud.caption_time = 0.0
	for view: Array in [
		["wash_coin", Vector3(0.2, 0.05, -9.48), 7],
		["valve_inlet", Vector3(-4.48, 0.05, -12.53), 14],
		["valve_return", Vector3(-4.56, -1.65, -19.4), 13],
		["door_motel_oil_pit", Vector3(19.35, -1.4, 5.4), 21],
		["door_motel_204_amber", Vector3(12.51, 3.85, 6.5), 16],
		["pry_store", Vector3(18.63, 0.05, -1.52), 16],
		["highway_breaker", Vector3(18.65, 0.05, -9.26), 9],
	]:
		await _aim(_find_interactable(view[0]), view[1])
		g.hud.toast_time = 0.0
		g.use_focused()
		await _snap(dir, "anim_"+view[0], view[2])
		await _frames(20)
	for id: String in ["pry_vent", "mech_motel_east_power", "door_motel_courtyard_exit"]:
		_find_interactable(id).interact(g)
	await _frames(80)
	await _scene(dir, "cool", Vector3(-5.36, -1.66, -17.41), Vector3(-2.53, -0.52, -18.55))
	await _scene(dir, "vent", Vector3(18.90, 3.84, 3.28), Vector3(18.9, 5.35, 8.73))
	await _scene(dir, "204", Vector3(15.39, 3.84, 5.44), Vector3(18.74, 5.16, 7.68))
	await _scene(dir, "oil", Vector3(22.07, -1.41, 5.12), Vector3(25.13, -0.16, 5.83))
	await _scene(dir, "crate", Vector3(18.65, 0.04, -1.5), Vector3(19.73, 0.55, -1.16))
	await _scene(dir, "threshold", Vector3(0.45, 0.04, -4.8), Vector3(10.37, 1.68, -4.82))
	g.player.place(Vector3(3.84, 0.05, -4.8), -PI*0.5)
	g.levels.current_level.update_atmosphere(Vector3(3.84, 1.6, -4.8), 2.0)
	await _snap(dir, "step_out")
	await _aim(_find_interactable("pickup_motel_gate_key"), Vector3(-2.52, 0.05, 4.36))
	g.use_focused()
	await _snap(dir, "anim_pickup", 7)
	await _frames(17)
	await _aim(_find_interactable("portal_motel_highway_gate"), Vector3(9.75, 0.05, -13.87))
	g.use_focused()
	await _snap(dir, "anim_gate", 16)
	await _arrived()
	await _scene(dir, "town_darkroom", Vector3(-5.33, 0.05, 4.45), Vector3(-7.65, 1.39, 7.88))
	await _scene(dir, "town_tram", Vector3(0.18, 0.05, 0.88), Vector3(-3.98, 1.52, -6.27))
	await _scene(dir, "town_substation", Vector3(4.24, 0.05, -4.89), Vector3(8.68, 1.74, -8.2))
	await _aim(_find_interactable("tram_town_station"), Vector3(-3.8, 0.05, -5.8))
	g.use_focused()
	if g.mode == "tram":
		g.hud.tram_view.first_focus.pressed.emit()
		await _snap(dir, "anim_tram", 25)
		await _arrived()
	_check(g.levels.current_level_id == "01_motel", "frame tour returns by tram")
	g.quit_game(0 if failures == 0 else 2)

func _scene(dir: String, id: String, at: Vector3, target: Vector3) -> void:
	var d := (target-at-Vector3.UP*1.55).normalized()
	g.player.place(at, atan2(-d.x, -d.z), asin(d.y))
	g.levels.current_level.update_atmosphere(at+Vector3.UP*1.55, 2.0)
	g.hud.toast_time = 0.0
	await _frames(5)
	await _snap(dir, id)

func _snap(dir: String, id: String, settle := 13) -> void:
	await _frames(settle)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var err := img.save_png(dir.path_join(id + ".png"))
	if err != OK:
		push_error("Could not save " + id)
		g.quit_game(2)
	var preview := img.duplicate() as Image
	preview.resize(640, 360, Image.INTERPOLATE_LANCZOS)
	DirAccess.make_dir_recursive_absolute(dir.path_join("review"))
	preview.save_png(dir.path_join("review/"+id+".png"))
	print("FRAME ", id, " ", img.get_size(), " ", err)

func _find_interactable(uid: String) -> Node:
	if g.levels.current_level == null:
		return null
	for n in g.levels.current_level.interactables:
		if is_instance_valid(n) and "uid" in n and n.uid == uid:
			return n
	return null

func _focus_and_use(node: Node, stand_at: Vector3) -> void:
	await _aim(node, stand_at)
	if node != null and g.focused_node == node:
		g.use_focused()
		if g.mode == "travel":
			_check(g.mode == "travel" and g.focused_node == null, "interactions locked on departure")
			await _arrived()
		elif node is LockedDoor and node.is_open:
			if node.keep_leaf_solid and not node.seal_visual:
				await _frames(7)
				var delta_y := absf(angle_difference(node.closed_rot_y, node.door_body.rotation.y))
				_check(delta_y > 0.001 and delta_y < 1.57 and not node.enabled, "moving hinge "+node.uid)
			await _frames(28 if node.seal_visual else 9)
		elif node is PickupItem:
			var owned: int = g.state.inventory.count_of(node.item_id)
			node.interact(g)
			_check(owned == g.state.inventory.count_of(node.item_id), "double press rejected "+node.uid)
			await _frames(3)
			_check(not node.enabled and node.visible and node.position.y > stand_at.y, "lifting and disabled "+node.uid)
			await _frames(20 if Engine.time_scale == 1.0 else 6)
			_check(not node.visible, "lift completed "+node.uid)
		elif node is Mechanism and not node.enabled:
			if node.uid.begins_with("valve"):
				await _frames(6)
				var service = g.levels.current_level.service
				var wheel: Node3D = service.wheels[node.uid]
				_check(absf(wheel.rotation.z) > 0.01 and service.heat.collision_layer == 1, "valve turns while steam still blocks passage")
				await _frames(15)
			else:
				await _frames(11)
	await _frames(4)

func _arrived() -> void:
	for i in 80:
		if g.mode != "travel":
			break
		await get_tree().physics_frame
	_check(g.mode == "play", "transition completed")
	await _frames(8)

func _aim(node: Node, stand_at: Vector3) -> void:
	if node == null:
		_check(false, "missing interactable node")
		return
	g.player.place(stand_at)
	var target_pos: Vector3 = node.get_focus_point() if node.has_method("get_focus_point") else (node as Node3D).global_position
	var d: Vector3 = (target_pos - g.player.camera.global_position).normalized()
	g.player.rotation.y = atan2(-d.x, -d.z)
	g.player.head.rotation.x = asin(clampf(d.y, -0.98, 0.98))
	await _frames(3)
	_check(g.focused_node == node, "raycast focuses " + str(node.uid))

func _check(ok: bool, caption: String) -> void:
	count += 1
	if not ok:
		failures += 1
	var line := ("PASS " if ok else "FAIL ") + caption
	print(line)
	report.append(line)

func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame

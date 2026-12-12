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

	# 1. Start New Game -> Player Mode by default, indoors inside coffered Reception with flashlight
	g.start_new_game()
	await _frames(4)
	_check(g.mode == "play" and g.levels.current_level_id == "01_motel", "new game spawns in indoor reception")
	var motel_meshes: int = g.levels.current_level.find_children("*", "MeshInstance3D", true, false).size()
	_check(motel_meshes < 2600, "static chunk batching keeps 01_motel meshes compact (%d < 2600)" % motel_meshes)
	var lc: Dictionary = g.levels.current_level.active_light_counts()
	_check(int(lc.get("omnis", 0)) >= 14 and int(lc.get("omnis", 99)) <= BaseLevel.MAX_ACTIVE_OMNIS and int(lc.get("spots", 99)) <= BaseLevel.MAX_ACTIVE_SPOTS, "active light budget keeps all zone lights lit (%d omnis) within GLES3 limits" % int(lc.get("omnis", 0)))
	_test_zero_walk_light_flips()
	_test_crate_separation("01_motel")
	await _test_crouch_and_jump()
	await _test_motel_boundaries()
	g.player.place(Vector3(-8.0, 0.05, 5.8), 0.24, 0.0)
	await _frames(3)
	_check(not g.is_dev_mode() and not g.hud.play_hud.corner_box.visible and not g.hud.play_hud.prompt_box.visible, "starts in clean Player Mode with minimal HUD")
	_key(KEY_F9)
	await _frames(2)
	_check(g.is_dev_mode() and g.hud.play_hud.corner_box.visible, "F9 toggles into Developer Mode with full HUD")
	_key(KEY_F9)
	await _frames(2)
	_check(not g.is_dev_mode() and not g.hud.play_hud.corner_box.visible, "F9 toggles cleanly back into Player Mode")
	_check(g.levels.current_level.zone_at(g.player.global_position) == "苍白松旅馆 · 值班接待室", "spawn is indoors inside duty room")
	_check(g.find_children("*", "CharacterBody3D", true, false).size() == 1, "no enemies spawned in Chapter 1")
	_check(g.state.inventory.has_item("flashlight") and g.state.inventory.items_in_tab("tools").has("flashlight"), "starts with flashlight in tools tab")

	# Verify forgiving interaction cone (~18 deg off-center upward still focuses desk ledger!)
	var ledger_node := _find_interactable("doc_motel_ledger")
	await _aim(ledger_node, Vector3(-8.5, 0.05, 4.88))
	g.player.head.rotation.x += deg_to_rad(18.0)
	await _frames(2)
	_check(g.focused_node == ledger_node, "forgiving 18-deg off-center gaze still focuses desk ledger")

	# 2. Indoor Reception: read ledger, pick up crowbar, Room 101 key & dry batteries (supplies stack)
	await _focus_and_use(ledger_node, Vector3(-8.5, 0.05, 4.88))
	_check(g.mode == "document" and g.doc_sheet_only and g.state.documents.has("motel_ledger"), "motel ledger opens as tactile single sheet")
	_check(not ledger_node.visible and not ledger_node.enabled, "motel ledger vanishes from reception desk after pickup")
	_check(g.state.inventory.items_in_tab("notes").has("note_motel_ledger") and str(g.state.get_document("motel_ledger").get("paper_style", "")) == "ledger", "motel ledger stored as ledger paper item in notes tab")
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

	Engine.time_scale = 3.0
	g.toggle_torch()
	await _frames(6)
	_check(g.player.torch.visible and is_equal_approx(g.player.torch.spot_angle, 33.0), "flashlight aperture opens")
	g.toggle_torch()
	await _frames(4)
	_check(not g.player.torch.visible, "flashlight aperture closes")

	# Grounded Room 101 key sits directly by reception key rack (no nonsensical key-rack combo safe)
	await _use("door_motel_101", Vector3(-8.2, 0.05, -2.45))
	_check(not g.state.is_door_unlocked("door_motel_101") and g.hud.play_hud.toast_lbl.text == "锁上了。", "101 locked shows concise Player message")
	await _use("pickup_room_101_key", Vector3(-8.5, 0.05, 3.92))
	var inv: InventorySystem = g.state.inventory
	_check(inv.items_in_tab("keys").has("room_101_key"), "brass key stored in keys tab")
	await _use("door_motel_101", Vector3(-8.2, 0.05, -2.45))
	_check(g.state.is_door_unlocked("door_motel_101") and inv.is_used("room_101_key"), "101 key archived")
	await _test_door_transit()
	await _read_at("room101_letter", Vector3(-11.4, 0.05, -2.72))
	await _use("pickup_laundry_token", Vector3(-11.39, 0.05, -2.1))
	_check(inv.items_in_tab("puzzle").has("laundry_token"), "coin on 101 table")

	# Verify all catalog items + 4 paper styles produce crisp 32x32 pixel-art icons
	var all_icons_32 := true
	for cid: String in InventorySystem.CATALOG:
		var cdef: Dictionary = InventorySystem.CATALOG[cid]
		var tex := PixelIcons.get_icon(str(cdef.get("icon", "unknown")))
		if tex == null or tex.get_size() != Vector2(32, 32):
			all_icons_32 = false
	for picon: String in ["note_crumpled", "note_stained", "note_neat", "note_ledger"]:
		var ptex := PixelIcons.get_icon(picon)
		if ptex == null or ptex.get_size() != Vector2(32, 32):
			all_icons_32 = false
	_check(all_icons_32, "every catalog item and paper style renders a crisp 32x32 pixel-art icon")

	await _use("door_motel_102", Vector3(-8, 0.05, -8.1))
	await _read_at("miner_note", Vector3(-12.4, 0.05, -7.28))
	_check(str(g.state.get_document("miner_note").get("paper_style", "")) == "crumpled" and str(g.state.get_document("room101_letter").get("paper_style", "")) == "neat", "distinct crumpled and neat paper styles assigned")
	await _test_desk_lamp_stability(Vector3(-12.2, 0.05, -7.2), Vector3(-11.4, 1.11, -6.0))
	await _use("pry_miner", Vector3(-12.35, 0.05, -7.63))
	await _use("pickup_photo_left", Vector3(-12.35, 0.05, -7.63))
	await _use("door_motel_103", Vector3(-8, 0.05, -13.5))
	await _read_at("countdown", Vector3(-12.36, 0.05, -14.21))
	await _use("pickup_photo_right", Vector3(-12.85, 0.05, -14.24))
	_check(inv.has_item("photo_left") and inv.has_item("photo_right"), "both torn halves recovered")
	_check(not g.combine_items("photo_left", "laundry_token") and inv.has_item("laundry_token"), "invalid recipe preserves ingredients")
	await _use("office", Vector3(-5.94, 0.05, 4.85))
	await _read_at("gate_procedure", Vector3(-1.19, 0.05, 5.62))

	# Simplified 2-page backpack: unified auto-sort, drag-to-hotbar, drag-to-combine & 2nd-page documents!
	g.open_inventory_at("items")
	await _test_backpack_dnd_and_notes()
	_check(g.hud.backpack_view.active_page == "items", "backpack returns cleanly to unified items page")
	_bag_click("item_photo_right")
	_bag_click("combine")
	_check(g.hud.backpack_view.combine_source == "photo_right", "combine button arms source item")
	_check(g.hud.backpack_view.cancel_submode() and g.hud.backpack_view.combine_source == "", "cancel_submode disarms combine cleanly")
	var p_left := g.hud.backpack_view.find_child("item_photo_left", true, false) as BackpackSlot
	var p_right := g.hud.backpack_view.find_child("item_photo_right", true, false) as BackpackSlot
	_check(p_left != null and p_right != null, "both torn halves visible together on unified items page")
	if p_left and p_right:
		var pl_pay: Variant = p_left._get_drag_data(Vector2.ZERO)
		_check(p_right._can_drop_data(Vector2.ZERO, pl_pay), "dragging torn half onto matching half is accepted")
		p_right._drop_data(Vector2.ZERO, pl_pay)
	var merged: TextureRect = g.hud.backpack_view.detailed_icon
	_check(g.hud.backpack_view.selected_id == "festival_photo" and merged.modulate.a == 0.0, "drag combination assembles the two icons before revealing the print")
	await _frames(10)
	_check(merged.modulate.a == 1.0 and inv.has_item("festival_photo") and not inv.has_item("photo_right") and not inv.has_item("photo_left"), "recipe combines both halves once")
	_bag_click("item_festival_photo")
	_key(KEY_F)
	await _frames(7)
	_check(g.hud.backpack_view.detailed_icon.flip_h and is_equal_approx(g.hud.backpack_view.detailed_icon.scale.x, 1.0), "inspection finishes on the reverse at full width")
	_key(KEY_5)
	_check(g.hud.backpack_view.showing_back and g.state.documents.has("festival_photo_back") and inv.examined.get("festival_photo", false), "F flips the picture and archives its back handwriting")
	_check(inv.hotbar[4] == "festival_photo", "bind picture to slot 5 in inventory")
	_key(KEY_ESCAPE)

	await _use("door_cleaning", Vector3(-7.67, 0.05, -0.48))
	await _read_at("janitor", Vector3(-3.12, 0.05, -0.15))
	await _use("service_office", Vector3(0.45, 0.05, 3.1))
	await _use("shortcut_cleaning", Vector3(0.58, 0.05, -0.55))
	_check(not g.state.is_door_unlocked("shortcut_cleaning") and g.hud.play_hud.toast_lbl.text == "无法从这一侧打开。", "cleaning room bolt rejects approach from inside with concise message")

	# Grounded Wash Hall & Laundromat causality:
	# 1) Wash Hall East exit is bolted from outside (courtyard side)
	await _use("door_motel_courtyard_exit", Vector3(0.58, 0.05, -4.8))
	_check(not g.state.is_door_unlocked("door_motel_courtyard_exit"), "wash hall exit bolt rejects approach from inside")
	await _read_at("laundry_order", Vector3(-1.92, 0.05, -4.88))
	# 2) Washer #3 cannot run before Wash Hall electrical breaker is flipped ON
	await _use("wash_coin", Vector3(0.2, 0.05, -9.48))
	_check(not g.state.get_flag("wash_complete") and inv.has_item("laundry_token"), "unpowered washer refuses coin")
	await _use("mech_motel_east_power", Vector3(0.48, 0.05, -5.0))
	_check(g.state.get_flag("motel_east_power"), "wash hall breaker powers laundromat circuit")
	# 3) Powered Washer #3 accepts coin, spins drum, and drops boiler_key (does NOT magically unlock steel door)
	await _use("door_boiler", Vector3(-4.52, 0.05, -10.1))
	_check(not g.state.is_door_unlocked("door_boiler"), "boiler door stays locked without its iron key")
	await _use("wash_coin", Vector3(0.2, 0.05, -9.48))
	_check(g.state.get_flag("wash_complete") and not inv.has_item("laundry_token"), "powered washer accepts coin and spins")
	_check(absf(g.levels.current_level.service.drum.rotation.z) > 0.01, "washing drum spins after accepting token")
	await _frames(20)
	await _use("pickup_boiler_key", Vector3(0.43, 0.05, -9.15))
	_check(inv.items_in_tab("keys").has("boiler_key"), "wet iron boiler key retrieved from washer drum")
	await _use("door_boiler", Vector3(-4.52, 0.05, -10.1))
	_check(g.state.is_door_unlocked("door_boiler") and inv.is_used("boiler_key"), "iron key physically unlocks boiler steel door")

	# 4) Both boiler valves physically clear scalding steam blocking Cold Store arch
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
	# 5) Once out in Courtyard, slide open BOTH exterior shortcuts (Cleaning Room + Wash Hall)!
	await _use("shortcut_cleaning", Vector3(3.58, 0.05, -0.55))
	await _use("door_motel_courtyard_exit", Vector3(3.58, 0.05, -4.8))
	_check(g.state.is_door_unlocked("shortcut_cold") and g.state.is_door_unlocked("shortcut_cleaning") and g.state.is_door_unlocked("door_motel_courtyard_exit"), "all three one-way bolts release from their bolt side")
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

	# Manager's Safe opens directly with the frozen clock time 1042 (201 hour=10, 204 minute=42)
	await _use("manager_safe", Vector3(-2.56, 0.05, 4.6))
	_check(g.mode == "lock", "safe opens mechanical dial directly without artificial photo mask")
	if g.mode == "lock":
		for k: Key in [KEY_4, KEY_2, KEY_1, KEY_0, KEY_ENTER]:
			_key(k)
		_check(g.mode == "lock" and g.hud.lock_view.digits == "" and not g.state.get_flag("manager_safe"), "wrong code rejected and tumblers reset")
		_key(KEY_1)
		_key(KEY_9)
		_key(KEY_BACKSPACE)
		_key(KEY_KP_0)
		g.hud.lock_view.keys["4"].pressed.emit()
		g.hud.lock_view.keys["2"].pressed.emit()
		await _frames(5)
		_check_wheels()
		g.hud.lock_view.keys["开锁"].pressed.emit()
	_check(g.mode == "play" and g.state.get_flag("manager_safe"), "frozen clock time 1042 opens manager safe")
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
	_test_crate_separation("02_town")
	await _test_town_boundaries()

	# 7. Chapter 2 Darkroom: enter through closed door via iris transit, read retouch memo, pick up battery & Bolt Cutters
	await _use("door_town_darkroom", Vector3(-3.3, 0.05, 4.30))
	_check(g.player.global_position.x < -5.0, "Chapter 2 Darkroom door transitions cleanly inside while staying closed")
	var darkroom_memo := _find_interactable("doc_darkroom_memo")
	await _focus_and_use(darkroom_memo, Vector3(-8.1, 0.05, 4.8))
	_check(not darkroom_memo.visible and not darkroom_memo.enabled, "Chapter 2 darkroom memo vanishes from sink after pickup")
	g.set_mode("play")
	await _frames(2)
	await _focus_and_use(_find_interactable("pickup_town_battery_darkroom"), Vector3(-8.2, 0.05, 8.15))
	_check(g.state.inventory.count_of("dry_battery") == 4, "darkroom battery stacks onto supplies")
	await _focus_and_use(_find_interactable("pickup_bolt_cutters"), Vector3(-7.2, 0.05, 6.9))
	_check(g.state.inventory.has_item("bolt_cutters") and g.state.inventory.hotbar[2] == "bolt_cutters", "bolt_cutters collected & auto-bound to hotbar slot 3")

	# 8. Chapter 2 Haunched B1 Tunnel: tear wall notice, power tram & collect amber_solvent
	var wall_notice := _find_interactable("doc_mining_notice")
	await _focus_and_use(wall_notice, Vector3(9.1, 0.05, 0.2))
	_check(g.state.documents.has("mining_notice") and not wall_notice.visible and not wall_notice.enabled, "Chapter 2 tunnel wall notice vanishes from wall after pickup")
	g.set_mode("play")
	await _frames(2)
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
	await _frames(26)
	_check(g.state.get_flag("motel_204_melted"), "solvent removes the door seal")
	var d204 := _find_interactable("door_motel_204_amber") as LockedDoor
	_check(not d204.seal_visual.visible and d204.enabled and d204.latch_released and not d204.is_open and is_equal_approx(d204.door_body.rotation.y, d204.closed_rot_y), "melt clears seal while 204 door stays closed and ready for transit")
	await _use("door_motel_204_amber", Vector3(12.51, 3.85, 6.5))
	_check(g.player.global_position.x > 14.5, "interacting with unsealed 204 door transitions player into Room 204")
	_anomalies(0)
	await _use("pickup_oath_tape", Vector3(18.73, 3.85, 6.73))
	_check(inv.display_name("oath_tape") == "发沉的卡式磁带", "oath_tape shows sensory appearance name before examination")
	g.examine_item("oath_tape")
	_check(inv.display_name("oath_tape") == "204 室的录音带", "oath_tape reveals true label after examination")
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
	_check(not resumed.seal_visual.visible and resumed.latch_released and not resumed.is_open and resumed.enabled and is_equal_approx(resumed.door_body.rotation.y, resumed.closed_rot_y), "204 resumes unlocked with closed solid leaf")

	_pressure(true)
	_anomalies(0)
	for id: String in ["manager_safe", "highway_power", "wash_complete", "store_open", "vent_open", "valve_inlet", "valve_return"]:
		_check(g.state.get_flag(id), "resume flag "+id)
	for id: String in ["pickup_motel_gate_key", "pickup_main_fuse", "pickup_laundry_token", "pickup_store_battery", "pickup_oath_tape"]:
		_check(not _find_interactable(id).visible and not _find_interactable(id).enabled, "no respawn "+id)
	for doc_uid: String in ["doc_motel_ledger", "doc_room101_letter", "doc_miner_note", "doc_countdown", "doc_gate_procedure", "doc_janitor", "doc_laundry_order", "doc_sample", "doc_baggage", "doc_watch_shift", "doc_dispatch", "doc_oil_pit_escape", "doc_attic_tags"]:
		var dnode := _find_interactable(doc_uid)
		_check(dnode != null and not dnode.visible and not dnode.enabled, "collected world document stays gone after reload: " + doc_uid)
	for fix_uid: String in ["doc_hour_hand", "doc_minute_hand"]:
		var fnode := _find_interactable(fix_uid)
		_check(fnode != null and fnode.visible and fnode.enabled, "architectural fixture stays inspectable after reload: " + fix_uid)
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
	var node := _find_interactable("doc_" + id) as DocumentProp
	await _use("doc_"+id, p)
	_check(g.mode == "document" and g.state.documents.has(id), "archive "+id)
	if node != null:
		if node.fixed_fixture:
			_check(node.visible and node.enabled, "fixture remains in world: " + id)
		else:
			_check(not node.visible and not node.enabled, "picked document disappears from map: " + id)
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

func _test_crate_separation(level_id: String) -> void:
	var lvl: BaseLevel = g.levels.current_level
	var icrates: Array = lvl.get_meta("interactive_crates", [])
	var scrates: Array = lvl.get_meta("scene_crates", [])
	var overlap := false
	for ic in icrates:
		var ip: Vector3 = ic["pos"]
		var ih: Vector3 = ic["half"]
		for sc in scrates:
			var sp: Vector3 = sc["pos"]
			var sh: Vector3 = sc["half"]
			if absf(ip.y - sp.y) < 1.5 and absf(ip.x - sp.x) < (ih.x + sh.x + 0.5) and absf(ip.z - sp.z) < (ih.z + sh.z + 0.5):
				overlap = true
	_check(not overlap, level_id + " interactive crates strictly separated from decorative scene crates")
	if level_id == "01_motel":
		_check(lvl.find_child("SceneryNearMotel", true, false) != null and lvl.find_child("SceneryFarMotel", true, false) != null, "01_motel near and far outdoor scenery built")
	elif level_id == "02_town":
		_check(lvl.find_child("SceneryNearTown", true, false) != null and lvl.find_child("SceneryFarTown", true, false) != null, "02_town near and far outdoor scenery built")

func _test_crouch_and_jump() -> void:
	g.player.place(Vector3(-7.6, 0.05, 5.2), 0.0, 0.0)
	await _frames(4)
	# 1. Hold crouch lowers capsule height & camera eye smoothly
	Input.action_press("crouch")
	await _frames(14)
	_check(g.player.crouching and g.player.capsule.height < 1.10 and g.player.head.position.y < 1.05, "hold crouch lowers capsule and camera cleanly")
	# 2. Ceiling overhang prevents standing until overhead clearance is free
	var ceiling_blocker := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(1.4, 0.14, 1.4)
	cs.shape = b
	ceiling_blocker.add_child(cs)
	ceiling_blocker.position = Vector3(-7.6, 1.38, 5.2)
	g.levels.current_level.add_child(ceiling_blocker)
	await _frames(2)
	Input.action_release("crouch")
	await _frames(8)
	_check(g.player.crouching and not g.player.can_stand_up(), "overhead obstacle prevents standing up from crouch")
	ceiling_blocker.free()
	await _frames(24)
	_check(not g.player.crouching and g.player.capsule.height > 1.65 and g.player.head.position.y > 1.48, "player smoothly stands back up once headroom clears")
	# 3. Toggle crouch (C) works both on and off
	Input.action_press("crouch_toggle")
	await _frames(2)
	Input.action_release("crouch_toggle")
	await _frames(6)
	_check(g.player.crouching, "C key toggles crouch on")
	Input.action_press("crouch_toggle")
	await _frames(2)
	Input.action_release("crouch_toggle")
	await _frames(8)
	_check(not g.player.crouching, "C key toggles crouch back off")
	# 4. Jump reaches grounded human apex (~0.55..0.95m) and lands safely
	var peak_y: float = g.player.global_position.y
	Input.action_press("jump")
	await _frames(2)
	Input.action_release("jump")
	for _i in 45:
		await get_tree().physics_frame
		peak_y = maxf(peak_y, g.player.global_position.y)
		if _i > 8 and g.player.is_on_floor():
			break
	_check(peak_y >= 0.55 and peak_y <= 0.95 and g.player.is_on_floor(), "jump reaches grounded apex (%.2fm) and lands cleanly" % peak_y)

func _test_motel_boundaries() -> void:
	# 1. Cannot jump over South Tram safety fence (z = 12.0)
	g.player.place(Vector3(5.6, 0.05, 11.2), PI, 0.0)
	await _frames(3)
	Input.action_press("walk_forward")
	for i in 40:
		if i % 16 == 2:
			Input.action_press("jump")
		elif i % 16 == 4:
			Input.action_release("jump")
		await get_tree().physics_frame
	Input.action_release("walk_forward")
	Input.action_release("jump")
	_check(g.player.global_position.z < 11.95, "south tram perimeter fence blocks jumping out of bounds (z=%.2f)" % g.player.global_position.z)

	# 2. Cannot jump over North Highway Gate 47 (z = -15.5)
	g.player.place(Vector3(9.75, 0.05, -14.7), 0.0, 0.0)
	await _frames(3)
	Input.action_press("walk_forward")
	for i in 40:
		if i % 16 == 2:
			Input.action_press("jump")
		elif i % 16 == 4:
			Input.action_release("jump")
		await get_tree().physics_frame
	Input.action_release("walk_forward")
	Input.action_release("jump")
	_check(g.player.global_position.z > -15.45, "highway gate 47 blocks jumping out of bounds (z=%.2f)" % g.player.global_position.z)

	# 3. Cannot jump over 2F Veranda railing onto Gas Pump canopy roof (x = 11.67)
	g.player.place(Vector3(12.25, 3.85, -1.5), PI * 0.5, 0.0)
	await _frames(3)
	Input.action_press("walk_forward")
	for i in 40:
		if i % 16 == 2:
			Input.action_press("jump")
		elif i % 16 == 4:
			Input.action_release("jump")
		await get_tree().physics_frame
	Input.action_release("walk_forward")
	Input.action_release("jump")
	_check(g.player.global_position.x > 11.72 and g.player.global_position.y > 3.6, "2F veranda guard blocks vaulting onto pump roof (x=%.2f)" % g.player.global_position.x)

func _test_town_boundaries() -> void:
	g.player.place(Vector3(0.0, 0.05, 9.7), PI, 0.0)
	await _frames(3)
	Input.action_press("walk_forward")
	for i in 40:
		if i % 16 == 2:
			Input.action_press("jump")
		elif i % 16 == 4:
			Input.action_release("jump")
		await get_tree().physics_frame
	Input.action_release("walk_forward")
	Input.action_release("jump")
	await _frames(22)
	_check(g.player.global_position.z < 10.55 and g.player.is_on_floor(), "Chapter 2 south return checkpoint blocks walking or jumping into void (z=%.2f)" % g.player.global_position.z)

func _test_zero_walk_light_flips() -> void:
	var lvl: BaseLevel = g.levels.current_level
	var saved_zone := lvl._active_light_zone
	for path_info in [
		["west_hall", [Vector3(-8.0, 1.55, 6.0), Vector3(-8.0, 1.55, 1.0), Vector3(-8.0, 1.55, -6.5), Vector3(-8.0, 1.55, -15.0), Vector3(-4.4, 1.55, -9.2)]],
		["courtyard", [Vector3(5.0, 1.55, 8.0), Vector3(5.0, 1.55, 0.0), Vector3(9.5, 1.55, -13.5), Vector3(12.8, 5.35, -8.5), Vector3(12.8, 5.35, 6.5), Vector3(23.5, 0.1, 5.4)]],
	]:
		var zname: String = path_info[0]
		var pts: Array = path_info[1]
		var flips := 0
		var prev: Array[bool] = []
		for p: Vector3 in pts:
			lvl.update_active_lights(p)
			var cur: Array[bool] = []
			for l: OmniLight3D in lvl._level_omnis:
				cur.append(l.visible)
			if not prev.is_empty():
				for i in cur.size():
					if cur[i] != prev[i]:
						flips += 1
			prev = cur
		_check(flips == 0, "zero light flips while walking across entire " + zname)
	lvl.update_active_lights(g.player.camera.global_position, 0.0, true)
	if saved_zone != "":
		pass

func _test_desk_lamp_stability(stand_at: Vector3, lamp_pos: Vector3) -> void:
	var lvl: BaseLevel = g.levels.current_level
	var nearest: OmniLight3D = null
	var best_d := 999.0
	for l: OmniLight3D in lvl._level_omnis:
		if is_instance_valid(l):
			var d := l.global_position.distance_to(lamp_pos)
			if d < best_d:
				best_d = d
				nearest = l
	_check(nearest != null and best_d < 0.8, "located Room 102 desk lamp light")
	if nearest == null:
		return
	var steady := true
	for i in 8:
		g.player.place(stand_at, float(i) * PI * 0.25, 0.0)
		await _frames(1)
		if not nearest.visible:
			steady = false
	_check(steady, "Room 102 desk lamp stays steadily lit across full 360-deg camera rotation")

func _test_backpack_dnd_and_notes() -> void:
	var inv: InventorySystem = g.state.inventory
	var bag: BackpackMenu = g.hud.backpack_view
	# 1. Unified Page 1 ("items") auto-sorts: tools -> active keys -> puzzle -> supplies -> evidence -> used keys
	var sorted := inv.sorted_gear_items()
	var idx_torch := sorted.find("flashlight")
	var idx_crow := sorted.find("crowbar")
	var idx_tok := sorted.find("laundry_token")
	var idx_bat := sorted.find("dry_battery")
	var idx_used_key := sorted.find("room_101_key")
	_check(bag.active_page == "items" and idx_torch >= 0 and idx_torch < idx_crow and idx_crow < idx_tok and idx_tok < idx_bat and idx_bat < idx_used_key, "unified items page auto-sorts tools -> puzzle -> supplies -> used keys")
	var all_gear_slots := true
	for gid: String in sorted:
		if bag.find_child("item_" + gid, true, false) == null:
			all_gear_slots = false
	_check(all_gear_slots, "every physical item appears together on unified items page")

	# 2. Switch to Page 2 ("docs") via E key & drag crumpled miner_note onto Hotbar slot 3 (index 2)
	_key(KEY_E)
	_check(bag.active_page == "docs", "E key flips cleanly from items page to docs page")
	var note_slot := bag.find_child("item_note_miner_note", true, false) as BackpackSlot
	var hb2 := bag.find_child("hotbar_slot_2", true, false) as BackpackSlot
	var hb3 := bag.find_child("hotbar_slot_3", true, false) as BackpackSlot
	_check(note_slot != null and hb2 != null and hb3 != null, "docs page paper item and hotbar drop slots ready")
	if note_slot and hb2:
		var npay: Variant = note_slot._get_drag_data(Vector2.ZERO)
		_check(hb2._can_drop_data(Vector2.ZERO, npay), "hotbar slot accepts dragged paper note from docs page")
		hb2._drop_data(Vector2.ZERO, npay)
		_check(inv.hotbar[2] == "note_miner_note", "paper note bound to hotbar slot 3 via drag-and-drop")

	# 3. Swap Hotbar slot 3 -> Hotbar slot 4 via drag-and-drop
	hb2 = bag.find_child("hotbar_slot_2", true, false) as BackpackSlot
	hb3 = bag.find_child("hotbar_slot_3", true, false) as BackpackSlot
	if hb2 and hb3:
		var hpay: Variant = hb2._get_drag_data(Vector2.ZERO)
		_check(hb3._can_drop_data(Vector2.ZERO, hpay), "hotbar slot accepts swap from another hotbar slot")
		hb3._drop_data(Vector2.ZERO, hpay)
		_check(inv.hotbar[3] == "note_miner_note" and inv.hotbar[2] == "", "dragging between hotbar slots swaps bindings")

	# 4. Open note directly from Hotbar slot 4 during play mode, then press J to jump into docs page!
	g.set_mode("play")
	g.hotbar_select(3)
	_check(g.mode == "document" and g.doc_sheet_only and g.active_doc_id == "miner_note", "pressing hotbar note opens tactile single-sheet paper")
	_key(KEY_4)
	_check(g.mode == "play", "pressing same hotbar key puts paper note back down")
	g.hotbar_select(3)
	_key(KEY_J)
	bag = g.hud.backpack_view
	_check(g.mode == "inventory" and bag.active_page == "docs" and bag.selected_doc_id == "miner_note", "pressing J from single paper opens Backpack directly on docs page")

	# 5. Drag Hotbar slot 4 back onto doc list slot to unbind cleanly, then press I to switch to items page
	hb3 = bag.find_child("hotbar_slot_3", true, false) as BackpackSlot
	note_slot = bag.find_child("item_note_miner_note", true, false) as BackpackSlot
	if hb3 and note_slot:
		var upay: Variant = hb3._get_drag_data(Vector2.ZERO)
		_check(note_slot._can_drop_data(Vector2.ZERO, upay), "doc list accepts dragged hotbar item to unbind")
		note_slot._drop_data(Vector2.ZERO, upay)
		_check(inv.hotbar[3] == "", "dragging hotbar item back to doc list unbinds it")
	_key(KEY_I)
	_check(g.mode == "inventory" and bag.active_page == "items", "pressing I on docs page switches to items page")
	_key(KEY_I)
	_check(g.mode == "play", "pressing I again on items page closes backpack")
	g.open_inventory_at("items")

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

func _test_door_transit() -> void:
	var d := _find_interactable("door_motel_101") as LockedDoor
	_check(d.transit_door and d.latch_released and not d.is_open and d.door_body.collision_layer == 1 and is_equal_approx(d.door_body.rotation.y, d.closed_rot_y), "unlocked 101 door leaf stays closed and solid")
	_check(g.player.global_position.x < -10.2, "unlocking 101 transitions player into Room 101")
	# Exit Room 101 back to Gallery through the closed door
	await _use("door_motel_101", Vector3(-10.85, 0.05, -2.45))
	_check(g.player.global_position.x > -9.2 and not d.is_open and is_equal_approx(d.door_body.rotation.y, d.closed_rot_y), "exiting Room 101 returns to Gallery while door stays closed")
	# Save -> Reload keeps door unlocked & closed, and allows re-entry without reusing key
	g.leave_to_title()
	g.resume_game()
	await _frames(5)
	d = _find_interactable("door_motel_101") as LockedDoor
	_check(d.enabled and not d.is_open and d.latch_released and is_equal_approx(d.door_body.rotation.y, d.closed_rot_y), "reload restores unlocked closed door leaf")
	await _use("door_motel_101", Vector3(-8.65, 0.05, -2.45))
	_check(g.player.global_position.x < -10.2 and not d.is_open, "re-entering 101 transitions cleanly without reusing key")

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

# Drive the actual CharacterBody across open corridors, arches, stairs, landings and yards,
# and verify bidirectional closed-door radial-blackout transit across all 17 motel room doors.
func _walk_links() -> void:
	Engine.time_scale = 3.0
	await _route("west gallery", [Vector3(-8, 0, 5.8), Vector3(-8, 0, -2.45), Vector3(-8, 0, -8.1), Vector3(-8, 0, -13.5)])
	await _route("gallery to wash hall and laundromat arches", [Vector3(-8, 0, -4.8), Vector3(-4.4, 0, -4.8), Vector3(-4.4, 0, -10.4)])
	await _route("boiler stairs both ways", [Vector3(-4.5, 0, -12.6), Vector3(-4.5, -1.7, -18.5), Vector3(1.15, 0, -18.5), Vector3(-4.5, -1.7, -18.5), Vector3(-4.5, 0, -12.6)])
	await _route("north stairs and veranda", [Vector3(4.7, 0, -13.8), Vector3(4.7, 0, -10), Vector3(12.83, 3.8, -10), Vector3(12.83, 3.8, -8.5), Vector3(12.83, 3.8, 6.5)])
	await _route("attic both ways", [Vector3(15.03, 3.8, -3.5), Vector3(15.03, 3.8, -4.88), Vector3(20, 6.35, -4.88), Vector3(20, 6.35, -2.86), Vector3(16.71, 6.35, -2.86), Vector3(20, 6.35, -2.86), Vector3(20, 6.35, -4.88), Vector3(15.03, 3.8, -4.88)])
	await _route("south stairs to tram", [Vector3(12.76, 3.8, 6.5), Vector3(12.76, 3.8, 8), Vector3(4.66, 0, 8), Vector3(4.66, 0, 10.08), Vector3(6.9, 0, 10.08)])
	await _route("courtyard and pump canopy", [Vector3(6.1, 0, -0.12), Vector3(12.4, 0, -0.12), Vector3(12.4, 0, -3.87)])
	await _route("repair trench and reservoir", [Vector3(8.1, 0, 5.4), Vector3(15.45, 0, 5.4), Vector3(19.4, -1.45, 5.4), Vector3(23.68, -1.45, 5.4), Vector3(15.1, 0, 5.4)])
	await _route("yard to checkpoint", [Vector3(4.35, 0, -4.8), Vector3(4.35, 0, -13.77), Vector3(9.75, 0, -13.77)])
	for uid: String in ["door_motel_101", "door_motel_102", "door_motel_103", "office", "door_cleaning", "service_office", "shortcut_cleaning", "door_motel_courtyard_exit", "door_boiler", "cold_store", "shortcut_cold", "door_motel_201", "door_motel_202", "door_motel_203", "door_motel_204_amber", "store", "booth"]:
		await _check_door_both_ways(uid)
	Engine.time_scale = 1.0

func _check_door_both_ways(uid: String) -> void:
	var d := _find_interactable(uid) as LockedDoor
	_check(d != null and d.transit_door and not d.is_open and is_equal_approx(d.door_body.rotation.y, d.closed_rot_y), "closed transit door " + uid)
	if d == null:
		return
	var base := d.doorway_floor_pos
	var n := d.door_normal.normalized()
	var side_a := Vector3(base.x, base.y + 0.05, base.z) + n * 1.02
	var side_b := Vector3(base.x, base.y + 0.05, base.z) - n * 1.02
	await _use(uid, side_a)
	var p1: Vector3 = g.player.global_position
	_check(p1.distance_to(side_b) < 0.45 and g.player.is_on_floor() and not d.is_open, uid + " side A -> B transit lands grounded with closed door")
	await _use(uid, side_b)
	var p2: Vector3 = g.player.global_position
	_check(p2.distance_to(side_a) < 0.45 and g.player.is_on_floor() and not d.is_open, uid + " side B -> A transit lands grounded with closed door")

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
	# 1. Title screen (Player Mode default)
	await _snap(dir, "title")
	g.start_new_game()
	await _frames(6)
	g.hud.toast_time = 0.0

	# 2. Player Mode (ultra-minimal immersive HUD looking at reception desk ledger)
	g.state.settings["dev_mode"] = false
	g.hud.refresh_play_style()
	g.hud.play_hud.hotbar_activity = 0.0
	await _scene(dir, "hud_player_mode", Vector3(-8.45, 0.04, 4.88), Vector3(-9.82, 1.135, 4.88))

	# 2b. Pick up the reception desk ledger -> visually verify it disappears from the desk!
	var ledger_prop := _find_interactable("doc_motel_ledger")
	if ledger_prop != null:
		ledger_prop.interact(g)
	g.set_mode("play")
	g.hud.toast_time = 0.0
	await _scene(dir, "desk_after_ledger_pickup", Vector3(-8.45, 0.04, 4.88), Vector3(-9.82, 1.135, 4.88))

	# 3. Developer Mode (exact same spot -> shows zone plaque, live coords/UID, [I]/[J], [E] prompt, hotbar!)
	g.state.settings["dev_mode"] = true
	g.hud.refresh_play_style()
	g.state.inventory.add_item("crowbar")
	g.state.inventory.add_item("dry_battery", 2)
	g.state.inventory.add_item("bolt_cutters")
	g.state.inventory.add_item("amber_solvent")
	g.state.inventory.add_item("room_101_key")
	g.state.inventory.mark_used("room_101_key")
	g.state.inventory.add_item("boiler_key")
	g.state.inventory.add_item("motel_gate_key")
	g.state.inventory.add_item("laundry_token")
	g.state.inventory.add_item("main_fuse")
	g.state.inventory.add_item("photo_left")
	g.state.inventory.add_item("photo_right")
	g.state.inventory.add_item("oath_tape")
	g.state.torch_charge = 82.0
	g.equip_hand("crowbar", false)
	g.hud.flash_hotbar(0)
	await _scene(dir, "hud_dev_mode", Vector3(-8.45, 0.04, 4.88), Vector3(-9.82, 1.135, 4.88))

	# 4. Simplified 2-Page Backpack — Page 1 ("物品": all gear unified & auto-sorted + note bound on Hotbar 5!)
	g.state.collect_document("room101_letter", "桌上的折信", "101 室", "亲爱的妹妹：\n\n别再劝我走了。明早矿务局就会把停工通知钉到门口。可今晚，乔还穿着刚领的工服，拿第一笔工资给我买了双新鞋。\n\n如果你后来找来这里……请别叫醒我们。", "neat")
	g.state.collect_document("miner_note", "揉皱的工资单", "102 室", "连续七天，他们发给我一模一样的工资条，连折痕都在同一道印子上。第八次我没伸手，门外就来了穿深灰外套的人。\n\n我把那张合影扯成了两半。", "crumpled")
	g.state.collect_document("gate_procedure", "值班交接单", "经理室", "北面道闸的钥匙锁在墙角绿铁柜里。密码没改，还是前台挂钟停摆的那一刻。", "stained")
	g.state.inventory.bind_hotbar(4, "note_miner_note")
	g.state.settings["dev_mode"] = false
	g.hud.refresh_play_style()
	g.open_inventory_at("items", "crowbar")
	await _frames(4)
	await _snap(dir, "ui_backpack_items")

	# 5. Simplified 2-Page Backpack — Page 2 ("档案资料": left paper list + right weathered paper sheet + Hotbar!)
	g.open_inventory_at("docs", "note_miner_note")
	await _frames(4)
	await _snap(dir, "ui_backpack_docs")

	# 6. Tactile single-sheet CRUMPLED stained paper (opened via Hotbar slot 5!)
	g.set_mode("play")
	g.hotbar_select(4)
	await _frames(5)
	await _snap(dir, "paper_crumpled_sheet")

	# 7. Tactile single-sheet NEAT ruled letter
	g.open_document("room101_letter", true)
	await _frames(5)
	await _snap(dir, "paper_neat_sheet")

	# 8. Tactile single-sheet LEDGER page
	g.open_document("motel_ledger", true)
	await _frames(5)
	await _snap(dir, "paper_ledger_sheet")

	# 10. Desk lamp angle stability test in Room 102 (looking straight at lamp vs looking obliquely away)
	g.set_mode("play")
	await _scene(dir, "desk_lamp_angle_a", Vector3(-12.6, 0.04, -7.8), Vector3(-11.4, 1.05, -6.0))
	await _scene(dir, "desk_lamp_angle_b", Vector3(-12.6, 0.04, -7.8), Vector3(-14.2, 1.20, -6.5))

	# 11. Courtyard wide shot looking across batched motel & service buildings
	await _scene(dir, "courtyard_wide_batched", Vector3(5.8, 0.04, 5.2), Vector3(12.2, 2.3, -8.5))

	# 12. Visual audit: Interactive lockbox (Room 102) vs drab static scene crates (Repair Bay)
	await _scene(dir, "crate_room102_interactive", Vector3(-11.8, 0.04, -7.45), Vector3(-13.58, 0.48, -7.51))
	await _scene(dir, "crate_scene_drab", Vector3(17.4, 0.04, 7.6), Vector3(19.92, 0.65, 7.95))

	# 13. Visual audit: Crouched POV inside Reception
	g.player.place(Vector3(-7.6, 0.04, 5.1), 1.35, -0.05)
	g.player._apply_crouch_state(true)
	g.player.crouch_blend = 1.0
	g.player.head.position.y = g.player.CROUCH_EYE
	await _frames(5)
	await _snap(dir, "crouch_pov_reception")
	g.player._apply_crouch_state(false)
	g.player.crouch_blend = 0.0
	g.player.head.position.y = g.player.STAND_EYE

	# 14. Visual audit: Outdoor Near + Far Vistas (Motel North Highway, South Tram, 2F Veranda)
	await _scene(dir, "vista_motel_north_highway", Vector3(9.6, 0.04, -12.0), Vector3(9.8, 3.8, -42.0))
	await _scene(dir, "vista_motel_south_tram", Vector3(6.8, 0.04, 8.2), Vector3(9.5, 2.2, 24.0))
	await _scene(dir, "vista_motel_2f_veranda", Vector3(12.3, 3.84, 3.2), Vector3(4.0, 4.4, -28.0))

	# 15. Radial edge-blackout door transition mid-fade in front of closed Room 101 door
	g.hud.set_door_iris(0.56)
	await _scene(dir, "door_iris_transition", Vector3(-8.1, 0.04, -2.45), Vector3(-9.8, 1.35, -2.45))
	g.hud.set_door_iris(0.0)

	# 16. Visual audit: Chapter 2 Rust Street Fog Alley south checkpoint + cohesive near/far skyline
	g.levels.load_level("02_town", "from_motel")
	await _frames(6)
	await _scene(dir, "vista_town_south_gate", Vector3(0.0, 0.04, 5.2), Vector3(0.0, 2.8, 28.0))
	await _scene(dir, "vista_town_alley_up", Vector3(-1.5, 0.04, 9.2), Vector3(4.5, 5.8, -14.0))

	g.quit_game(0 if failures == 0 else 2)

func _scene(dir: String, id: String, at: Vector3, target: Vector3) -> void:
	var d := (target-at-Vector3.UP*1.55).normalized()
	g.player.place(at, atan2(-d.x, -d.z), asin(d.y))
	if g.levels.current_level.has_method("update_active_lights"):
		g.levels.current_level.update_active_lights(at + Vector3.UP * 1.55, 0.0, true)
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

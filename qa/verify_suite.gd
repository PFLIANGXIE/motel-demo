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

	await _focus_and_use(_find_interactable("pickup_room_101_key"), Vector3(-8.5, 0.05, 3.85))
	_check(g.state.inventory.has_item("room_101_key") and g.state.inventory.items_in_tab("keys").has("room_101_key"), "room_101_key categorized in keys tab")

	# 3. Unlock Room 101 -> key marked used, collect letter, GATE-01 key & torn photo (left)
	await _focus_and_use(_find_interactable("door_motel_101"), Vector3(-8.2, 0.05, -2.45))
	_check(g.state.is_door_unlocked("door_motel_101") and g.state.inventory.is_used("room_101_key"), "Room 101 door unlocks and marks key used")
	await _focus_and_use(_find_interactable("doc_room101_letter"), Vector3(-11.4, 0.05, -2.72))
	g.set_mode("play")
	await _frames(2)
	await _focus_and_use(_find_interactable("pickup_motel_gate_key"), Vector3(-11.6, 0.05, -2.45))
	_check(g.state.inventory.has_item("motel_gate_key"), "GATE-01 highway key collected in Room 101")
	await _focus_and_use(_find_interactable("pickup_photo_left"), Vector3(-11.4, 0.05, -2.18))
	_check(g.state.inventory.items_in_tab("puzzle").has("photo_left"), "photo_left collected in puzzle tab")

	# 4. Ritual Brick Vault Hallway: collect photo_right, combine photos, examine back -> unlock new archive doc!
	await _focus_and_use(_find_interactable("door_motel_courtyard_exit"), Vector3(0.5, 0.05, -4.8))
	_check(not g.state.is_door_unlocked("door_motel_courtyard_exit"), "courtyard exit stays locked before breaker")
	await _focus_and_use(_find_interactable("doc_laundry_order"), Vector3(-0.6, 0.05, -5.0))
	g.set_mode("play")
	await _frames(2)
	await _focus_and_use(_find_interactable("pickup_photo_right"), Vector3(-0.9, 0.05, -5.2))
	_check(g.state.inventory.has_item("photo_right"), "photo_right collected in ritual hallway")
	_check(g.combine_items("photo_left", "photo_right") and g.state.inventory.has_item("festival_photo"), "combining torn photo halves produces festival_photo")
	g.examine_item("festival_photo")
	_check(g.state.documents.has("festival_photo_back"), "examining festival_photo back unlocks archive clue")

	# Verify backpack UI opens and tab navigation + hotbar rebind work cleanly
	g.set_mode("inventory")
	await _frames(3)
	_check(g.mode == "inventory" and is_instance_valid(g.hud.backpack_view), "categorized backpack menu opens")
	g.state.inventory.bind_hotbar(4, "festival_photo")
	_check(g.state.inventory.hotbar[4] == "festival_photo", "custom hotbar slot 5 binding works")
	g.set_mode("play")
	await _frames(2)

	await _focus_and_use(_find_interactable("mech_motel_east_power"), Vector3(0.55, 0.05, -5.0))
	_check(bool(g.state.get_flag("motel_east_power", false)), "breaker cabinet releases exterior mag-lock")
	await _focus_and_use(_find_interactable("door_motel_courtyard_exit"), Vector3(0.5, 0.05, -4.8))
	_check(g.state.is_door_unlocked("door_motel_courtyard_exit"), "hinged steel courtyard exit opens")

	# 5. Verify both backtracking hooks remain sealed initially
	await _focus_and_use(_find_interactable("door_motel_oil_pit"), Vector3(9.2, 0.05, 5.1))
	_check(not g.state.is_door_unlocked("door_motel_oil_pit"), "oil pit stays chained without bolt_cutters")
	await _focus_and_use(_find_interactable("door_motel_204_amber"), Vector3(7.5, 3.45, -1.2))
	_check(not g.state.is_door_unlocked("door_motel_204_amber"), "2F Room 204 stays sealed without amber_solvent")

	# 6. Unlock North Highway Gate -> Chapter 2
	await _focus_and_use(_find_interactable("portal_motel_highway_gate"), Vector3(6.25, 0.05, -9.6))
	await _frames(4)
	_check(g.levels.current_level_id == "02_town", "highway gate transitions to 02_town")
	_check(g.state.inventory.is_used("motel_gate_key"), "GATE-01 key marked used after highway gate")
	_check(g.find_children("*", "CharacterBody3D", true, false).size() == 1, "no enemies spawned in Chapter 2")

	# 7. Chapter 2 Darkroom: read retouch memo, pick up dry battery & Bolt Cutters
	await _focus_and_use(_find_interactable("doc_darkroom_memo"), Vector3(-8.1, 0.05, 4.8))
	g.set_mode("play")
	await _frames(2)
	await _focus_and_use(_find_interactable("pickup_town_battery_darkroom"), Vector3(-8.2, 0.05, 8.15))
	_check(g.state.inventory.count_of("dry_battery") == 2, "darkroom battery stacks onto supplies")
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
	g.travel_to_level("01_motel", "tram_arrival")
	await _frames(4)
	_check(g.levels.current_level_id == "01_motel", "tram backtracks to 01_motel")

	# 10. Execute BOTH Backtracking Payoffs in Chapter 1
	await _focus_and_use(_find_interactable("door_motel_oil_pit"), Vector3(9.2, 0.05, 5.1))
	_check(g.state.is_door_unlocked("door_motel_oil_pit"), "bolt_cutters cut oil pit chains")
	await _focus_and_use(_find_interactable("doc_oil_pit_escape"), Vector3(9.2, 0.05, 5.1))
	_check(g.state.documents.has("oil_pit_escape"), "oil pit escape dossier collected")
	g.set_mode("play")
	await _frames(2)

	await _focus_and_use(_find_interactable("door_motel_204_amber"), Vector3(7.5, 3.45, -1.2))
	_check(g.state.is_door_unlocked("door_motel_204_amber"), "amber_solvent melts 2F Room 204 seal")
	await _focus_and_use(_find_interactable("pickup_oath_tape"), Vector3(10.2, 3.45, -1.2))
	_check(g.state.inventory.count_truth_evidence() == 1 and g.state.inventory.items_in_tab("evidence").has("oath_tape"), "Truth Evidence 1/3 categorized in evidence tab")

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
	_check(g.state.inventory.count_of("dry_battery") == 2 and absf(g.state.torch_charge - 73.5) < 0.2, "resume restores stacks and torch charge")
	_check(g.state.inventory.is_used("room_101_key") and bool(g.state.inventory.examined.get("festival_photo", false)), "resume restores used-key & examined flags")
	_check(g.state.is_door_unlocked("door_motel_204_amber") and g.state.is_door_unlocked("door_motel_oil_pit"), "resume restores both backtracking unlocks")

	var summary := "CHECKS %d  FAILURES %d" % [count, failures]
	report.append(summary)
	print(summary)
	var f := FileAccess.open(out_dir.path_join("result.txt"), FileAccess.WRITE)
	if f:
		f.store_string("\n".join(report))
		f.close()
	g.quit_game(0 if failures == 0 else 2)

func _capture_frames(dir: String) -> void:
	# 1. Redesigned Bayer-dithered Retro Pixel Title Screen
	await _snap(dir, "title")

	g.start_new_game()
	await _frames(10)
	g.hud.toast_time = 0.0

	# Populate representative items across all 5 categories for rich HUD & UI audit
	g.state.inventory.add_item("crowbar")
	g.state.inventory.add_item("dry_battery", 2)
	g.state.inventory.add_item("bolt_cutters")
	g.state.inventory.add_item("amber_solvent")
	g.state.inventory.add_item("room_101_key")
	g.state.inventory.mark_used("room_101_key")
	g.state.inventory.add_item("motel_gate_key")
	g.state.inventory.add_item("photo_left")
	g.state.inventory.add_item("photo_right")
	g.state.inventory.add_item("oath_tape")
	g.state.collect_document("motel_ledger", "苍白松旅馆登记簿（1988年10月）", "第1章 · 苍白松值班接待室",
		"【1988 年 10 月 17 日 · 秋祭封镇前夜】\n\n101 室 · 玛莎·韦尔 —— 已自愿签字 / 品相：极佳 / 留存。\n204 室 · 异议者 #07 —— 拒绝签字，企图炸毁公路道闸。\n\n页脚批注（字迹与你完全相同）：\n「已用深矿黑琥珀封死二楼 204 室。通往室外前院的洗消走廊门磁锁已启用，合上走廊尽头电闸即可出门；道闸钥匙 GATE-01 落在 101 室。」")
	g.state.collect_document("room101_letter", "101 室未寄出的遗书", "第1章 · 苍白松 101 室",
		"亲爱的妹妹：\n\n别再劝我离开黑珀镇了。外面的新闻里全是矿场倒闭、房贷违约和漫长的冬天。\n昨晚镇议会分发了黑琥珀样品——它摸起来是暖的，像 1979 年秋祭那天晚上篝火的余温。我自愿签字。")
	g.state.torch_charge = 82.0
	g.state.set_flag("tram_powered", true)
	g.state.unlock_station("01_motel")
	g.state.unlock_station("02_town")

	# 2. In-game Exploration HUD (560x315) with Crowbar, 5-Slot Hotbar, Flashlight Gauge & Corner Badges
	g.equip_hand("crowbar", false)
	g.player.place(Vector3(-8.0, 0.05, 1.3), 0.0, 0.02)
	g.hud.flash_hotbar(0)
	await _frames(8)
	await _snap(dir, "hud_corridor_hotbar")

	# 3. Contextual [E] Reticle & Prompt looking at Reception Ledger
	g.player.place(Vector3(-8.5, 0.05, 4.88), PI * 0.5, -0.25)
	await _frames(6)
	await _snap(dir, "hud_reticle_prompt")

	# 4. Categorized Backpack UI (Tools Tab + 5-Slot Preview)
	g.set_mode("inventory")
	await _frames(5)
	await _snap(dir, "ui_backpack_tools")

	# 5. Categorized Backpack UI (Puzzle Tab -> Combine Photos -> Examine Back Inscription!)
	g.combine_items("photo_left", "photo_right")
	g.hud.backpack_view.active_tab = "puzzle"
	g.hud.backpack_view.selected_id = "festival_photo"
	g.hud.backpack_view.showing_back = true
	g.examine_item("festival_photo")
	g.hud.backpack_view._render()
	await _frames(5)
	await _snap(dir, "ui_backpack_examine")

	# 6. Aged Typewriter Paper Archive Reader
	g.open_document("motel_ledger")
	await _frames(5)
	await _snap(dir, "ui_archive_paper")

	# 7. Mine-Rail Tram Schematic Network Terminal
	g.open_tram_menu()
	await _frames(5)
	await _snap(dir, "ui_tram_map")

	# 8. Retro Pixel Settings Screen (showing 560x315 preset & pixel sliders)
	g.set_mode("settings")
	await _frames(5)
	await _snap(dir, "ui_settings")

	# 9. Outdoor Rainy Courtyard & 2F Amber Stairs at new 560x315 resolution
	g.set_mode("play")
	g.hud.toast_time = 0.0
	g.player.place(Vector3(7.6, 3.45, -6.2), PI * 0.92, -0.04)
	await _frames(12)
	await _snap(dir, "outdoor_560")

	g.quit_game(0)

func _snap(dir: String, id: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var err := img.save_png(dir.path_join(id + ".png"))
	print("FRAME ", id, " ", img.get_size(), " ", err)

func _find_interactable(uid: String) -> Node:
	if g.levels.current_level == null:
		return null
	for n in g.levels.current_level.interactables:
		if is_instance_valid(n) and "uid" in n and n.uid == uid:
			return n
	return null

func _focus_and_use(node: Node, stand_at: Vector3) -> void:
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
	g.use_focused()
	await _frames(3)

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

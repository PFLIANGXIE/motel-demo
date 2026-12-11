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
	_check(g.levels.current_level_id == "sandbox_motel", "initial background level is sandbox_motel")

	# 1. Start New Game
	g.start_new_game()
	await _frames(4)
	_check(g.mode == "play", "new game enters play mode")
	_check(g.state.tram_stations.has("sandbox_motel"), "motel tram station registered on new game")

	# 2. Read Motel Ledger document
	var ledger := _find_interactable("doc_motel_ledger")
	_check(ledger != null, "motel ledger prop exists")
	await _focus_and_use(ledger, Vector3(-4.3, 0.05, 0.85))
	_check(g.mode == "document" and g.state.documents.has("motel_ledger"), "document reader opens and stores motel_ledger")
	g.set_mode("play")
	await _frames(2)

	# 3. Pick up Crowbar & verify equip + swing
	var bar := _find_interactable("pickup_motel_crowbar")
	await _focus_and_use(bar, Vector3(-4.1, 0.05, -1.55))
	_check(g.state.inventory.has_item("crowbar") and g.player.status == "crowbar", "crowbar picked up and auto-equipped")
	g.player.action()
	await _frames(4)
	_check(g.player.attack_time > 0.0, "crowbar swing triggers")

	# 4. Attempt Room 204 Black Amber seal BEFORE obtaining solvent
	var door204 := _find_interactable("door_motel_204_amber")
	await _focus_and_use(door204, Vector3(1.6, 0.05, 0.0))
	_check(not g.state.is_door_unlocked("door_motel_204_amber"), "Room 204 remains sealed without amber_solvent")

	# 5. Pick up Highway Gate Key & travel to Map 2 (sandbox_town)
	var key_pick := _find_interactable("pickup_motel_gate_key")
	await _focus_and_use(key_pick, Vector3(-4.3, 0.05, -0.55))
	_check(g.state.inventory.has_item("motel_gate_key"), "motel_gate_key collected")

	var gate := _find_interactable("portal_motel_highway_gate")
	await _focus_and_use(gate, Vector3(4.6, 0.05, -6.4))
	await _frames(4)
	_check(g.levels.current_level_id == "sandbox_town", "highway gate transitions to sandbox_town")

	# 6. In Map 2: power tram substation, collect amber_solvent, read notice
	var breaker := _find_interactable("mech_town_tram_breaker")
	await _focus_and_use(breaker, Vector3(5.8, 0.05, -3.5))
	_check(bool(g.state.get_flag("tram_powered", false)), "substation breaker sets tram_powered flag")
	_check(g.state.tram_stations.has("sandbox_town"), "tram station sandbox_town unlocked")

	var solvent := _find_interactable("pickup_amber_solvent")
	await _focus_and_use(solvent, Vector3(4.4, 0.05, -5.4))
	_check(g.state.inventory.has_item("amber_solvent"), "amber_solvent collected in town")

	var notice := _find_interactable("doc_mining_notice")
	await _focus_and_use(notice, Vector3(6.4, 0.05, -1.2))
	_check(g.state.documents.size() == 2, "second document recorded across maps")
	g.set_mode("play")
	await _frames(2)

	# 7. Use Mine-Rail Tram UI to backtrack to Map 1
	var tram := _find_interactable("tram_town_station")
	await _focus_and_use(tram, Vector3(-3.8, 0.05, -2.5))
	_check(g.mode == "tram", "tram station opens fast-travel panel")
	g.travel_to_level("sandbox_motel", "tram_arrival")
	await _frames(4)
	_check(g.levels.current_level_id == "sandbox_motel", "tram backtracks to sandbox_motel")

	# 8. Verify previously collected items do NOT respawn
	var bar_again := _find_interactable("pickup_motel_crowbar")
	_check(bar_again != null and not bar_again.enabled and not bar_again.visible, "crowbar does not respawn on return visit")

	# 9. Melt Room 204 Black Amber seal with late-game solvent & collect Truth Evidence #1
	var door204_back := _find_interactable("door_motel_204_amber")
	await _focus_and_use(door204_back, Vector3(1.6, 0.05, 0.0))
	_check(g.state.is_door_unlocked("door_motel_204_amber") and bool(g.state.get_flag("motel_204_melted", false)), "amber_solvent melts Room 204 Black Amber seal")

	var tape := _find_interactable("pickup_oath_tape")
	await _focus_and_use(tape, Vector3(5.0, 0.05, 0.4))
	_check(g.state.inventory.count_truth_evidence() == 1, "truth evidence 1/3 collected inside Room 204")

	# 10. Save -> Leave to Title -> Resume -> verify full cross-map persistence
	var saved_pos: Vector3 = g.player.global_position
	g.leave_to_title()
	await _frames(3)
	_check(g.mode == "title" and g.has_save, "leave_to_title saves progress")
	g.resume_game()
	await _frames(4)
	_check(g.mode == "play" and g.levels.current_level_id == "sandbox_motel", "resume restores level")
	_check(g.player.global_position.distance_to(saved_pos) < 0.15, "resume restores player position")
	_check(g.state.inventory.has_item("oath_tape") and g.state.inventory.has_item("amber_solvent"), "resume restores inventory")
	_check(g.state.is_door_unlocked("door_motel_204_amber") and bool(g.state.get_flag("tram_powered", false)), "resume restores cross-map doors & flags")

	var summary := "CHECKS %d  FAILURES %d" % [count, failures]
	report.append(summary)
	print(summary)
	var f := FileAccess.open(out_dir.path_join("result.txt"), FileAccess.WRITE)
	if f:
		f.store_string("\n".join(report))
		f.close()
	g.quit_game(0 if failures == 0 else 2)

func _capture_frames(dir: String) -> void:
	await _snap(dir, "title")
	g.start_new_game()
	await _frames(15)
	g.player.place(Vector3(-0.2, 0.05, 5.2), 0.15, 0.04)
	await _frames(10)
	await _snap(dir, "motel_forecourt")
	g.player.place(Vector3(0.4, 0.05, 0.2), -PI * 0.5, 0.0)
	await _frames(8)
	await _snap(dir, "room204_black_amber")
	g.travel_to_level("sandbox_town", "from_motel")
	await _frames(15)
	g.player.place(Vector3(0.2, 0.05, 5.6), 0.1, 0.03)
	await _frames(10)
	await _snap(dir, "town_street")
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

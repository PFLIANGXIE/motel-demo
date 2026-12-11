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

	# 1. Start New Game
	g.start_new_game()
	await _frames(4)
	_check(g.mode == "play" and g.levels.current_level_id == "01_motel", "new game spawns in Pale Pine Motel")

	# 2. Front Desk: read ledger, pick up crowbar & Room 101 key
	await _focus_and_use(_find_interactable("doc_motel_ledger"), Vector3(-6.9, 0.05, 2.6))
	_check(g.mode == "document" and g.state.documents.has("motel_ledger"), "motel ledger recorded")
	g.set_mode("play")
	await _frames(2)

	await _focus_and_use(_find_interactable("pickup_motel_crowbar"), Vector3(-6.4, 0.05, 0.4))
	_check(g.state.inventory.has_item("crowbar") and g.player.status == "crowbar", "crowbar picked & auto-equipped")

	await _focus_and_use(_find_interactable("pickup_room_101_key"), Vector3(-6.9, 0.05, 1.55))
	_check(g.state.inventory.has_item("room_101_key"), "room_101_key collected")

	# 3. Laundromat: read work order & restore East Wing power
	await _focus_and_use(_find_interactable("doc_laundry_order"), Vector3(-6.4, 0.05, -2.0))
	g.set_mode("play")
	await _frames(2)
	await _focus_and_use(_find_interactable("mech_motel_east_power"), Vector3(-7.8, 0.05, -5.8))
	_check(bool(g.state.get_flag("motel_east_power", false)), "laundromat breaker restores east wing power")

	# 4. East Wing 1F: unlock Room 101, read Martha's letter, collect Highway Gate Key
	await _focus_and_use(_find_interactable("door_motel_101"), Vector3(3.4, 0.05, -1.8))
	_check(g.state.is_door_unlocked("door_motel_101"), "Room 101 unlocks with brass key")
	await _focus_and_use(_find_interactable("doc_room101_letter"), Vector3(7.4, 0.05, 0.42))
	g.set_mode("play")
	await _frames(2)
	await _focus_and_use(_find_interactable("pickup_motel_gate_key"), Vector3(7.1, 0.05, 0.45))
	_check(g.state.inventory.has_item("motel_gate_key"), "GATE-01 highway key collected in Room 101")

	# 5. Verify both backtracking hooks remain sealed before Chapter 2 tools
	await _focus_and_use(_find_interactable("door_motel_oil_pit"), Vector3(7.0, 0.05, 4.2))
	_check(not g.state.is_door_unlocked("door_motel_oil_pit"), "oil pit stays chained without bolt_cutters")
	await _focus_and_use(_find_interactable("door_motel_204_amber"), Vector3(3.3, 3.45, -0.8))
	_check(not g.state.is_door_unlocked("door_motel_204_amber"), "2F Room 204 stays sealed without amber_solvent")

	# 6. Unlock North Highway Gate -> Chapter 2 Rust Street
	await _focus_and_use(_find_interactable("portal_motel_highway_gate"), Vector3(1.5, 0.05, -9.6))
	await _frames(4)
	_check(g.levels.current_level_id == "02_town", "highway gate transitions to 02_town")

	# 7. Chapter 2 Darkroom: read retouch memo & pick up Bolt Cutters
	await _focus_and_use(_find_interactable("doc_darkroom_memo"), Vector3(-8.1, 0.05, 3.0))
	g.set_mode("play")
	await _frames(2)
	await _focus_and_use(_find_interactable("pickup_bolt_cutters"), Vector3(-6.8, 0.05, 5.4))
	_check(g.state.inventory.has_item("bolt_cutters"), "bolt_cutters collected in darkroom")

	# 8. Chapter 2 Substation: power tram, collect amber_solvent, test SpecimenStalker combat/stagger
	await _focus_and_use(_find_interactable("mech_town_tram_breaker"), Vector3(8.3, 0.05, -5.2))
	_check(bool(g.state.get_flag("tram_powered", false)), "substation powers tram network")
	await _focus_and_use(_find_interactable("pickup_amber_solvent"), Vector3(7.4, 0.05, -8.1))
	_check(g.state.inventory.has_item("amber_solvent"), "amber_solvent collected in town")

	var stalker_node = g.levels.current_level.stalker
	_check(stalker_node != null, "SpecimenStalker spawned in Chapter 2 yard")
	if stalker_node != null:
		stalker_node.on_crowbar_strike(g)
		_check(stalker_node.stagger_timer > 0.0, "crowbar strike staggers SpecimenStalker")
		stalker_node.on_crowbar_strike(g)
		stalker_node.on_crowbar_strike(g)
		_check(stalker_node.dormant_timer > 0.0, "3 crowbar strikes temporarily subdue SpecimenStalker")

	# 9. Board Mine-Rail Tram -> Backtrack to Chapter 1!
	await _focus_and_use(_find_interactable("tram_town_station"), Vector3(-3.8, 0.05, -5.8))
	_check(g.mode == "tram", "tram opens cross-map fast-travel UI")
	g.travel_to_level("01_motel", "tram_arrival")
	await _frames(4)
	_check(g.levels.current_level_id == "01_motel", "tram backtracks to 01_motel")

	# 10. Execute BOTH Backtracking Payoffs in Chapter 1!
	await _focus_and_use(_find_interactable("door_motel_oil_pit"), Vector3(7.0, 0.05, 4.2))
	_check(g.state.is_door_unlocked("door_motel_oil_pit"), "bolt_cutters cut oil pit chains on return visit")
	await _focus_and_use(_find_interactable("doc_oil_pit_escape"), Vector3(7.2, 0.05, 4.2))
	_check(g.state.documents.has("oil_pit_escape"), "side backtracking document recovered from oil pit")
	g.set_mode("play")
	await _frames(2)

	await _focus_and_use(_find_interactable("door_motel_204_amber"), Vector3(3.3, 3.45, -0.8))
	_check(g.state.is_door_unlocked("door_motel_204_amber"), "amber_solvent melts 2F Room 204 Black Amber seal")
	await _focus_and_use(_find_interactable("pickup_oath_tape"), Vector3(7.3, 3.45, -0.8))
	_check(g.state.inventory.count_truth_evidence() == 1, "Truth Evidence 1/3 recovered inside 2F Room 204")

	# 11. Save -> Title -> Resume full state verification
	var saved_pos: Vector3 = g.player.global_position
	g.leave_to_title()
	await _frames(3)
	g.resume_game()
	await _frames(4)
	_check(g.mode == "play" and g.levels.current_level_id == "01_motel", "resume restores level")
	_check(g.player.global_position.distance_to(saved_pos) < 0.15, "resume restores exact 2F position")
	_check(g.state.inventory.has_item("oath_tape") and g.state.inventory.has_item("bolt_cutters"), "resume restores full inventory")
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
	await _snap(dir, "title")
	g.start_new_game()
	await _frames(18)
	# Shot 1: Motel wet forecourt + neon pylon + U-shaped 2F motel silhouette
	g.player.place(Vector3(-0.4, 0.05, 10.0), 0.12, 0.06)
	await _frames(12)
	await _snap(dir, "motel_courtyard")
	# Shot 2: Inside warm Front Desk Office with frozen clock & crowbar equipped
	g.state.inventory.add_item("crowbar")
	g.player.equip("crowbar", false)
	g.player.place(Vector3(-5.6, 0.05, 2.8), PI * 0.5, -0.04)
	await _frames(10)
	await _snap(dir, "motel_office")
	# Shot 3: 2F Balcony overlooking courtyard + glowing Room 204 Black Amber seal
	g.player.equip("empty", false)
	g.player.place(Vector3(3.3, 3.45, -4.6), PI * 0.92, -0.05)
	await _frames(10)
	await _snap(dir, "motel_2f_amber204")
	# Shot 4: Chapter 2 Rust Street with crimson darkroom window & Mine-Rail Tram
	g.travel_to_level("02_town", "from_motel")
	await _frames(16)
	g.player.place(Vector3(1.2, 0.05, 7.6), 0.25, 0.04)
	await _frames(12)
	await _snap(dir, "town_street_darkroom")
	# Shot 5: SpecimenStalker silhouette in misty substation yard with crowbar ready
	g.player.equip("crowbar", false)
	g.player.lamp_on = true
	g.player.torch.visible = true
	g.player.place(Vector3(1.6, 0.05, -5.0), 0.0, 0.0)
	if g.levels.current_level.stalker != null:
		var sp: Vector3 = g.levels.current_level.stalker.global_position + Vector3.UP * 1.15
		var look_d: Vector3 = (sp - g.player.camera.global_position).normalized()
		g.player.rotation.y = atan2(-look_d.x, -look_d.z)
		g.player.head.rotation.x = asin(clampf(look_d.y, -0.5, 0.5))
	await _frames(8)
	await _snap(dir, "town_stalker")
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

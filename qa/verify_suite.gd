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
	_check(film_mat != null and film_mat.get_shader_parameter("pixel_resolution") == Vector2(640.0, 360.0), "default retro pixel resolution is raised to 640x360")

	# 1. Start New Game -> indoors inside coffered Reception
	g.start_new_game()
	await _frames(4)
	_check(g.mode == "play" and g.levels.current_level_id == "01_motel", "new game spawns in indoor reception")
	_check(g.levels.current_level.zone_at(g.player.global_position) == "苍白松旅馆 · 值班接待室", "spawn is indoors inside duty room")
	_check(g.find_children("*", "CharacterBody3D", true, false).size() == 1, "no enemies spawned in Chapter 1")

	# 2. Indoor Reception: read ledger, pick up crowbar & Room 101 key, test 3-phase crowbar cleave
	await _focus_and_use(_find_interactable("doc_motel_ledger"), Vector3(-8.5, 0.05, 4.88))
	_check(g.mode == "document" and g.state.documents.has("motel_ledger"), "motel ledger recorded")
	g.set_mode("play")
	await _frames(2)

	await _focus_and_use(_find_interactable("pickup_motel_crowbar"), Vector3(-8.2, 0.05, 2.45))
	_check(g.state.inventory.has_item("crowbar") and g.player.status == "crowbar", "crowbar picked & auto-equipped")
	g.player.equip_time = 0.0
	g.player.action()
	await _frames(16)
	_check(g.player.attack_time > 0.0 and not g.player.sweep_pending, "3-phase crowbar swing executes and triggers impact frame")

	await _focus_and_use(_find_interactable("pickup_room_101_key"), Vector3(-8.5, 0.05, 3.85))
	_check(g.state.inventory.has_item("room_101_key"), "room_101_key collected")

	# 3. Unlock Room 101 -> collect letter & Highway Gate Key
	await _focus_and_use(_find_interactable("door_motel_101"), Vector3(-8.2, 0.05, -2.45))
	_check(g.state.is_door_unlocked("door_motel_101"), "Room 101 hinged door unlocks with brass key")
	await _focus_and_use(_find_interactable("doc_room101_letter"), Vector3(-11.4, 0.05, -2.72))
	g.set_mode("play")
	await _frames(2)
	await _focus_and_use(_find_interactable("pickup_motel_gate_key"), Vector3(-11.6, 0.05, -2.45))
	_check(g.state.inventory.has_item("motel_gate_key"), "GATE-01 highway key collected in Room 101")

	# 4. Ritual Brick Vault Hallway: exit stays locked -> pull breaker -> unlock steel exit door
	await _focus_and_use(_find_interactable("door_motel_courtyard_exit"), Vector3(0.5, 0.05, -4.8))
	_check(not g.state.is_door_unlocked("door_motel_courtyard_exit"), "courtyard exit stays locked before breaker")
	await _focus_and_use(_find_interactable("doc_laundry_order"), Vector3(-0.6, 0.05, -5.0))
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
	_check(g.find_children("*", "CharacterBody3D", true, false).size() == 1, "no enemies spawned in Chapter 2")

	# 7. Chapter 2 Darkroom: read retouch memo & pick up Bolt Cutters
	await _focus_and_use(_find_interactable("doc_darkroom_memo"), Vector3(-8.1, 0.05, 4.8))
	g.set_mode("play")
	await _frames(2)
	await _focus_and_use(_find_interactable("pickup_bolt_cutters"), Vector3(-7.2, 0.05, 6.9))
	_check(g.state.inventory.has_item("bolt_cutters"), "bolt_cutters collected in darkroom")

	# 8. Chapter 2 Haunched B1 Tunnel: power tram & collect amber_solvent
	await _focus_and_use(_find_interactable("mech_town_tram_breaker"), Vector3(8.5, 0.05, -5.2))
	_check(bool(g.state.get_flag("tram_powered", false)), "B1 substation breaker powers tram network")
	await _focus_and_use(_find_interactable("pickup_amber_solvent"), Vector3(7.4, 0.05, -9.1))
	_check(g.state.inventory.has_item("amber_solvent"), "amber_solvent collected in B1 tunnel")

	# 9. Board Mine-Rail Tram -> Backtrack to Chapter 1!
	await _focus_and_use(_find_interactable("tram_town_station"), Vector3(-3.8, 0.05, -5.8))
	_check(g.mode == "tram", "tram opens cross-map fast-travel UI")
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
	_check(g.state.inventory.count_truth_evidence() == 1, "Truth Evidence 1/3 recovered inside 2F Room 204")

	# 11. Save -> Title -> Resume verification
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
	await _frames(12)
	g.hud.toast_time = 0.0

	# Shot 1: Starting Reception (coffered ceiling, chamfered corners, counter, clock, pigeonhole rack, arched doorway)
	g.player.place(Vector3(-5.7, 0.05, 6.4), 0.72, -0.02)
	await _frames(8)
	await _snap(dir, "reception_coffered")

	# Shot 2: Barrel-Vaulted Green Corridor + Octagonal Shrine Niche + New Gloved Hand & Forged Crowbar
	g.state.inventory.add_item("crowbar")
	g.player.equip("crowbar", false)
	g.player.place(Vector3(-8.0, 0.05, 1.3), 0.0, 0.02)
	await _frames(8)
	await _snap(dir, "corridor_hand_crowbar")

	# Shot 3: Mid-swing frame of the 3-phase diagonal cleave!
	g.player.action()
	await _frames(15)
	await _snap(dir, "corridor_mid_swing")
	await _frames(30)

	# Shot 4: Barrel-Vaulted Brick Ritual Hallway (45° splayed walls, detailed washers, breaker cabinet, crimson seal)
	g.player.place(Vector3(-5.2, 0.05, -4.8), -PI * 0.5, -0.02)
	await _frames(8)
	await _snap(dir, "ritual_brick_vault")

	# Shot 5: Room 101 (exposed gable timber rafters, mullioned windows, pedestal dining set)
	g.player.equip("empty", false)
	g.player.place(Vector3(-10.5, 0.05, -2.5), PI * 0.5, -0.04)
	await _frames(8)
	await _snap(dir, "room101_gable")

	# Shot 6: Outdoor Courtyard + Pitched Roofs + 2F Amber Stairs & Crystalline Crimson 204 Portal
	g.player.place(Vector3(7.6, 3.45, -6.2), PI * 0.92, -0.04)
	await _frames(14)
	await _snap(dir, "outdoor_pitched_amber")

	# Shot 7: Chapter 2 Haunched Pitch-Black Red-Beacon B1 Tunnel + Detailed Mine-Rail Tram (no enemies!)
	g.travel_to_level("02_town", "from_motel")
	await _frames(14)
	g.hud.toast_time = 0.0
	g.player.equip("crowbar", false)
	g.player.place(Vector3(0.4, 0.05, 0.8), 0.14, -0.02)
	await _frames(10)
	await _snap(dir, "b1_haunched_tunnel")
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

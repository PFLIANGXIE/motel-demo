extends CharacterBody3D

const ATTACK_DURATION := 0.62
const STRIKE_TRIGGER_T := 0.23
const EQUIP_DURATION := 0.28
const STAND_HEIGHT := 1.72
const CROUCH_HEIGHT := 1.04
const STAND_EYE := 1.55
const CROUCH_EYE := 0.92
const JUMP_VELOCITY := 4.65
const GRAVITY := 15.5

var game
var head := Node3D.new()
var camera := Camera3D.new()
var torch := SpotLight3D.new()
var collider := CollisionShape3D.new()
var capsule := CapsuleShape3D.new()
var view_layer := CanvasLayer.new()
var view := SubViewport.new()
var hand := Node3D.new()
var crowbar := Node3D.new()
var hand_key: DirectionalLight3D
var hand_fill: DirectionalLight3D

var status := "empty"
var attack_time := 0.0
var equip_time := 0.0
var sweep_pending := false
var step_phase := 0.0
var step_meters := 0.0
var breath_phase := 0.0
var lean := Vector2.ZERO
var cam_kick := Vector2.ZERO # (pitch_kick, roll_kick)
var yaw_sensitivity := 0.00225
var walking := false
var lamp_on := false
var lamp_motion: Tween
var reach_time := 0.0
var reaching := Node3D.new()
var reach_item := ""
var carried: Node3D
var carried_id := ""
var carry_weight := 0.0
var lower_bar := 0.0
var crouching := false
var crouch_toggled := false
var crouch_blend := 0.0
var coyote_time := 0.0
var jump_buffer := 0.0
var jump_grace := 0.0
var was_on_floor := true
var peak_fall_speed := 0.0
var land_dip := 0.0

func setup(owner_game) -> void:
	game = owner_game
	collision_layer = 2
	collision_mask = 1 | 4
	floor_snap_length = 0.42
	floor_max_angle = deg_to_rad(51.0)
	floor_constant_speed = true
	safe_margin = 0.012

	capsule.radius = 0.29
	capsule.height = STAND_HEIGHT
	collider.shape = capsule
	collider.position.y = STAND_HEIGHT * 0.5 + 0.005
	add_child(collider)

	add_child(head)
	head.position.y = STAND_EYE
	head.add_child(camera)
	camera.fov = 74.0
	camera.near = 0.05
	camera.far = 180.0

	camera.add_child(torch)
	torch.position = Vector3(0.11, -0.09, 0.02)
	torch.spot_range = 14.0
	torch.spot_angle = 33.0
	torch.spot_attenuation = 1.25
	torch.light_energy = 2.35
	torch.light_color = Color("f2e3c2")
	torch.shadow_enabled = true
	torch.shadow_bias = 0.40
	torch.shadow_normal_bias = 3.0
	torch.visible = false

	_build_viewmodel()

func _build_viewmodel() -> void:
	view_layer.layer = 2
	add_child(view_layer)
	view_layer.add_child(view)
	view.own_world_3d = true
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS

	var vc := Camera3D.new()
	view.add_child(vc)
	vc.fov = 58.0
	vc.near = 0.02
	vc.current = true

	var env_node := WorldEnvironment.new()
	env_node.environment = Environment.new()
	env_node.environment.background_mode = Environment.BG_COLOR
	env_node.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env_node.environment.ambient_light_color = Color("8b928f")
	env_node.environment.ambient_light_energy = 0.34
	view.add_child(env_node)

	hand_key = DirectionalLight3D.new()
	hand_key.rotation_degrees = Vector3(-40.0, -34.0, 0.0)
	hand_key.light_color = Color("ffcb94")
	hand_key.light_energy = 1.45
	view.add_child(hand_key)

	hand_fill = DirectionalLight3D.new()
	hand_fill.rotation_degrees = Vector3(-16.0, 125.0, 0.0)
	hand_fill.light_color = Color("89b2be")
	hand_fill.light_energy = 0.42
	view.add_child(hand_fill)

	view.add_child(hand)
	hand.add_child(crowbar)

	var pal := SurfacePalette.create()
	_build_sculpted_hand_and_crowbar(pal)

	# Keep textures locked to local object space on moving hand/tool
	var local_mats: Dictionary = {}
	for piece: MeshInstance3D in hand.find_children("*", "MeshInstance3D", true, false):
		var surface = piece.material_override
		if surface is StandardMaterial3D:
			if not local_mats.has(surface):
				var dup := (surface as StandardMaterial3D).duplicate() as StandardMaterial3D
				dup.uv1_world_triplanar = false
				local_mats[surface] = dup
			piece.material_override = local_mats[surface]

	var display := TextureRect.new()
	view_layer.add_child(display)
	display.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	display.texture = view.get_texture()
	display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	get_viewport().size_changed.connect(_resize_view)
	_resize_view()
	equip("empty", false)

func _build_sculpted_hand_and_crowbar(pal: Dictionary) -> void:
	# === FOREARM & WORK-JACKET SLEEVE ===
	var sleeve_start := Vector3(0.18, -0.22, 0.44)
	var cuff_pos := Vector3(0.068, -0.088, 0.138)
	var wrist_pos := Vector3(0.036, -0.044, 0.058)
	_vm_tube(sleeve_start, cuff_pos, 0.082, 0.058, pal["fabric_cuff"], crowbar, 10)
	# Folded jacket cuff band + brass cuff button
	_vm_tube(cuff_pos.lerp(sleeve_start, 0.12), cuff_pos.lerp(wrist_pos, 0.25), 0.063, 0.060, pal["uniform"], crowbar, 10)
	_vm_oval(cuff_pos + Vector3(0.052, -0.012, 0.01), Vector3(0.016, 0.016, 0.016), pal["brass"], crowbar)
	# Leather glove gauntlet cuff & wrist taper
	_vm_tube(cuff_pos.lerp(wrist_pos, 0.10), wrist_pos, 0.048, 0.044, pal["leather_dark"], crowbar, 10)

	# === SCULPTED LEATHER GLOVED HAND ===
	# Smooth sculpted organic leather palm & back (no blocky cubes!)
	var palm := _vm_oval(Vector3(0.014, -0.014, 0.008), Vector3(0.082, 0.098, 0.096), pal["leather_dark"], crowbar)
	palm.rotation = Vector3(-0.18, -0.14, 0.12)
	var back_hand := _vm_oval(Vector3(0.032, -0.008, 0.016), Vector3(0.064, 0.086, 0.082), pal["rubber"], crowbar)
	back_hand.rotation = Vector3(-0.16, -0.18, 0.14)
	# Knuckle ridge line
	_vm_capsule(Vector3(0.002, -0.052, -0.022), Vector3(0.006, 0.036, -0.026), 0.016, pal["leather_dark"], crowbar)

	# 4 articulated wrapped fingers curling cleanly around the crowbar shaft
	var finger_y := [-0.044, -0.018, 0.008, 0.033]
	var finger_len := [0.054, 0.062, 0.064, 0.058]
	for i in 4:
		var fy: float = finger_y[i]
		var fl: float = finger_len[i]
		var kn := Vector3(0.014, fy, -0.032)
		var mid := Vector3(-0.026, fy + 0.004, -0.038)
		var tip := Vector3(-0.022, fy + 0.002, -0.004)
		_vm_capsule(kn, mid, 0.0125, pal["leather_dark"], crowbar)
		_vm_capsule(mid, tip, 0.0115, pal["rubber"], crowbar)
		# Subtle stitched knuckle pad
		_vm_oval(kn.lerp(mid, 0.25), Vector3(0.022, 0.018, 0.022), pal["uniform"], crowbar)

	# Articulated opposing thumb braced over upper grip
	var t_base := Vector3(-0.012, 0.022, 0.028)
	var t_mid := Vector3(-0.032, 0.042, 0.002)
	var t_tip := Vector3(-0.024, 0.046, -0.028)
	_vm_capsule(t_base, t_mid, 0.0145, pal["leather_dark"], crowbar)
	_vm_capsule(t_mid, t_tip, 0.013, pal["rubber"], crowbar)

	# A second glove with open fingers for short interactions on the same 3D layer.
	hand.add_child(reaching)
	_vm_tube(Vector3(0.18, -0.23, 0.44), wrist_pos, 0.084, 0.05, pal["fabric_cuff"], reaching)
	_vm_tube(wrist_pos*1.65, wrist_pos, 0.058, 0.054, pal["uniform"], reaching)
	_vm_oval(Vector3(0.01, 0, 0.008), Vector3(0.064, 0.096, 0.124), pal["leather_dark"], reaching)
	for i in 4:
		var knuckle := Vector3(-0.004, float(finger_y[i]), -0.032)
		var joint := knuckle+Vector3(-0.018, 0.002, -float(finger_len[i])*0.77)
		var tip := joint+Vector3(-0.024, 0, -0.023)
		_vm_capsule(knuckle, joint, 0.012, pal["leather_dark"], reaching)
		_vm_capsule(joint, tip, 0.011, pal["rubber"], reaching)
	_vm_capsule(t_base, t_mid, 0.015, pal["leather_dark"], reaching)
	_vm_capsule(t_mid, Vector3(-0.061, 0.043, -0.035), 0.013, pal["rubber"], reaching)
	reaching.hide()

	# === FORGED OCTAGONAL INDUSTRIAL CROWBAR (CRISP, AUTHENTIC PROPORTIONS) ===
	var tail_end := Vector3(0.018, -0.185, 0.088)
	var shaft_top := Vector3(-0.028, 0.345, -0.220)
	var dir := (shaft_top - tail_end).normalized()

	# Lower flattened chisel pry-tip
	_vm_tube(tail_end - dir * 0.045, tail_end, 0.006, 0.014, pal["steel"], crowbar, 6)
	# Main forged hexagonal steel shaft
	_vm_tube(tail_end, shaft_top, 0.0145, 0.0145, pal["steel"], crowbar, 6)
	# Rust-weathered mid sleeve + coiled black grip tape bands where hand grips
	_vm_tube(tail_end.lerp(shaft_top, 0.42), tail_end.lerp(shaft_top, 0.88), 0.0152, 0.0150, pal["rust_iron"], crowbar, 6)
	_vm_tube(tail_end.lerp(shaft_top, 0.15), tail_end.lerp(shaft_top, 0.42), 0.0175, 0.0175, pal["rubber"], crowbar, 8)
	for k in 5:
		var bt := 0.17 + float(k) * 0.052
		var p_band := tail_end.lerp(shaft_top, bt)
		_vm_tube(p_band, p_band + dir * 0.014, 0.0190, 0.0190, pal["leather_dark"], crowbar, 8)

	# Tight, authentic forged J-curve gooseneck claw
	var c0 := shaft_top
	var c1 := c0 + Vector3(-0.018, 0.044, -0.042)
	var c2 := c1 + Vector3(-0.026, 0.020, -0.044)
	var c3 := c2 + Vector3(-0.024, -0.022, -0.026)
	_vm_tube(c0, c1, 0.0145, 0.014, pal["steel"], crowbar, 6)
	_vm_tube(c1, c2, 0.014, 0.0135, pal["steel"], crowbar, 6)
	_vm_tube(c2, c3, 0.0135, 0.012, pal["chrome"], crowbar, 6)

	# Flattened split twin-prong nail-puller fork coated with dried Black Amber
	var fork_dir := Vector3(-0.32, -0.88, -0.35).normalized()
	var fork_side := Vector3(-0.28, 0.0, 0.96).normalized()
	for sgn: float in [-1.0, 1.0]:
		var p_root: Vector3 = c3 + fork_side * (sgn * 0.009)
		var p_tip: Vector3 = p_root + fork_dir * 0.052 + fork_side * (sgn * 0.004)
		_vm_tube(p_root, p_tip, 0.0075, 0.0028, pal["chrome"], crowbar, 5)
	_vm_oval(c2.lerp(c3, 0.55) + Vector3(-0.005, 0.006, 0.0), Vector3(0.020, 0.018, 0.024), pal["black_amber"], crowbar)

func _vm_box(pos: Vector3, sz: Vector3, mat: Material, parent: Node3D) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = sz
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = mat
	parent.add_child(n)
	n.position = pos
	return n

func _vm_tube(a: Vector3, b: Vector3, r0: float, r1: float, mat: Material, parent: Node3D, sides := 8) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = sides
	mesh.rings = 0
	mesh.bottom_radius = r0
	mesh.top_radius = r1
	mesh.height = a.distance_to(b)
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = mat
	parent.add_child(n)
	n.position = (a + b) * 0.5
	var d := (b - a).normalized()
	if d.dot(Vector3.UP) < -0.9999:
		n.rotation.x = PI
	elif d.dot(Vector3.UP) < 0.9999:
		n.quaternion = Quaternion(Vector3.UP, d)
	return n

func _vm_capsule(a: Vector3, b: Vector3, r: float, mat: Material, parent: Node3D) -> MeshInstance3D:
	var m := CapsuleMesh.new()
	m.radius = r
	m.height = a.distance_to(b) + 2.0 * r
	m.radial_segments = 8
	m.rings = 3
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = mat
	parent.add_child(n)
	n.position = (a + b) * 0.5
	var d := (b - a).normalized()
	if d.dot(Vector3.UP) < -0.9999:
		n.rotation.x = PI
	elif d.dot(Vector3.UP) < 0.9999:
		n.quaternion = Quaternion(Vector3.UP, d)
	return n

func _vm_oval(pos: Vector3, sz: Vector3, mat: Material, parent: Node3D) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 10
	mesh.rings = 5
	mesh.radius = 0.5
	mesh.height = 1.0
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = mat
	parent.add_child(n)
	n.position = pos
	n.scale = sz
	return n

func _resize_view() -> void:
	var visible_size := get_viewport().get_visible_rect().size
	view.size = Vector2i(maxi(320, roundi(visible_size.x * 0.85)), maxi(180, roundi(visible_size.y * 0.85)))

func look(relative: Vector2) -> void:
	rotation.y -= relative.x * yaw_sensitivity
	head.rotation.x = clampf(head.rotation.x - relative.y * yaw_sensitivity, -1.40, 1.40)
	lean = (lean + relative * 0.00052).clamp(Vector2(-0.042, -0.032), Vector2(0.042, 0.032))

func place(at: Vector3, yaw := 0.0, pitch := 0.0) -> void:
	reach_time = 0.0
	reach_item = ""
	lower_bar = 0.0
	carry_weight = 0.0
	_grip("")
	global_position = at
	rotation = Vector3(0.0, yaw, 0.0)
	head.rotation.x = pitch
	velocity = Vector3.ZERO
	step_meters = 0.0
	attack_time = 0.0
	equip_time = 0.0
	sweep_pending = false
	cam_kick = Vector2.ZERO
	camera.rotation = Vector3.ZERO
	crouching = false
	crouch_toggled = false
	crouch_blend = 0.0
	coyote_time = 0.0
	jump_buffer = 0.0
	jump_grace = 0.0
	was_on_floor = true
	peak_fall_speed = 0.0
	land_dip = 0.0
	capsule.height = STAND_HEIGHT
	collider.position.y = STAND_HEIGHT * 0.5 + 0.005
	head.position.y = STAND_EYE
	floor_snap_length = 0.42
	reset_physics_interpolation()

func equip(id: String, audible := true) -> void:
	var changed := status != id
	lower_bar = 0.22 if status == "crowbar" and changed and audible else 0.0
	status = id
	crowbar.visible = status == "crowbar"
	attack_time = 0.0
	sweep_pending = false
	if status == "crowbar" and changed and audible:
		equip_time = EQUIP_DURATION
	else:
		equip_time = 0.0
	if audible:
		game.audio.sound("equip", -16.0)

func reach_for_target(item := "") -> void:
	if attack_time <= 0.0:
		reach_time = 0.47
		# The coin and fuse are separately animated into the machine.
		reach_item = "" if item in ["laundry_token", "main_fuse"] else item

func _grip(item: String) -> void:
	if carried_id == item:
		return
	if is_instance_valid(carried):
		carried.hide()
		carried.queue_free()
		carried = null
	carried_id = item
	if item == "":
		return
	var level := game.levels.current_level as BaseLevel
	# Resolve after level construction. The player is preloaded before the room scripts.
	var kit: GDScript = load("res://world_kit/props_kit.gd")
	carried = kit.carried_item(level, reaching, item)
	for part: MeshInstance3D in carried.find_children("*", "MeshInstance3D", true, false):
		if part.material_override is StandardMaterial3D:
			var key: Variant = level.palette.find_key(part.material_override)
			if key != null:
				part.material_override = level.palette[level.obj_mat(str(key))]

func switch_lamp() -> void:
	if lamp_motion and lamp_motion.is_valid():
		lamp_motion.kill()
	lamp_motion = InteractionMotion.motion(torch)
	torch.visible = true
	if lamp_on:
		torch.spot_angle = 9.0
		lamp_motion.tween_property(torch, "spot_angle", 33.0, 0.16)
	else:
		lamp_motion.tween_property(torch, "spot_angle", 7.0, 0.09)
		lamp_motion.tween_callback(torch.hide)
		lamp_motion.tween_callback(torch.set.bind("spot_angle", 33.0))

func action() -> void:
	if status != "crowbar" or attack_time > 0.0 or equip_time > 0.06:
		return
	attack_time = ATTACK_DURATION
	reach_time = 0.0
	sweep_pending = true
	game.audio.sound("swing", -9.0, randf_range(0.92, 1.06))

func can_stand_up() -> bool:
	if not crouching:
		return true
	var delta_h := STAND_HEIGHT - CROUCH_HEIGHT
	var start_xf := global_transform.translated(Vector3.UP * 0.02)
	return not test_move(start_xf, Vector3.UP * maxf(0.05, delta_h - 0.015))

func _apply_crouch_state(want_crouch: bool) -> void:
	if want_crouch:
		if not crouching:
			crouching = true
			capsule.height = CROUCH_HEIGHT
			collider.position.y = CROUCH_HEIGHT * 0.5 + 0.005
	elif crouching and can_stand_up():
		crouching = false
		capsule.height = STAND_HEIGHT
		collider.position.y = STAND_HEIGHT * 0.5 + 0.005

func _physics_process(delta: float) -> void:
	if game == null or game.mode != "play":
		return
	if Input.is_action_just_pressed("crouch_toggle"):
		crouch_toggled = not crouch_toggled
	if Input.is_action_just_pressed("jump"):
		jump_buffer = 0.11
	else:
		jump_buffer = maxf(0.0, jump_buffer - delta)

	var hold_crouch := Input.is_action_pressed("crouch")
	if Input.is_action_pressed("hurry") and crouch_toggled and not hold_crouch and can_stand_up():
		crouch_toggled = false
	var want_crouch := hold_crouch or crouch_toggled
	# Pressing jump while toggled-crouched smoothly stands up if headroom is clear
	if jump_buffer > 0.0 and want_crouch and not hold_crouch and can_stand_up():
		crouch_toggled = false
		want_crouch = false
	_apply_crouch_state(want_crouch)

	var on_ground := is_on_floor()
	if on_ground:
		coyote_time = 0.11
	else:
		coyote_time = maxf(0.0, coyote_time - delta)
	jump_grace = maxf(0.0, jump_grace - delta)

	var motion := Input.get_vector("walk_left", "walk_right", "walk_forward", "walk_back")
	var desired: Vector3 = transform.basis * Vector3(motion.x, 0.0, motion.y)
	var speed := 1.78 if crouching else (4.55 if Input.is_action_pressed("hurry") else 3.10)
	var accel := 24.0 if on_ground else 9.0
	velocity.x = move_toward(velocity.x, desired.x * speed, delta * accel)
	velocity.z = move_toward(velocity.z, desired.z * speed, delta * accel)

	if jump_buffer > 0.0 and coyote_time > 0.0 and (not crouching or can_stand_up()):
		if crouching:
			crouch_toggled = false
			_apply_crouch_state(false)
		velocity.y = JUMP_VELOCITY
		jump_buffer = 0.0
		coyote_time = 0.0
		jump_grace = 0.14
		floor_snap_length = 0.0
		if game.levels.current_level:
			game.audio.footstep(game.levels.current_level.zone_at(global_position), false, -3.5, 1.12)
	elif on_ground and jump_grace <= 0.0:
		velocity.y = -0.7
		floor_snap_length = 0.42
	else:
		velocity.y = maxf(-19.0, velocity.y - GRAVITY * delta)
		if velocity.y < 0.0:
			peak_fall_speed = maxf(peak_fall_speed, -velocity.y)
		if jump_grace <= 0.0:
			floor_snap_length = 0.42

	if on_ground and velocity.y <= 0.1:
		_step_over(Vector3(velocity.x, 0.0, velocity.z) * delta)
	var before := global_position
	move_and_slide()
	var landed := (not was_on_floor) and is_on_floor()
	was_on_floor = is_on_floor()
	if landed:
		if peak_fall_speed > 2.0:
			land_dip = minf(0.11, peak_fall_speed * 0.015)
			if game.levels.current_level:
				game.audio.footstep(game.levels.current_level.zone_at(global_position), peak_fall_speed > 5.0, 1.5, 0.86)
		peak_fall_speed = 0.0

	var moved := Vector2(position.x - before.x, position.z - before.z).length()
	walking = moved > delta * 0.35 and is_on_floor()
	if walking:
		step_phase += moved * (2.6 if crouching else 3.2)
		step_meters += moved
		var stride := 1.18 if crouching else 1.47
		if step_meters > stride:
			step_meters = 0.0
			if game.levels.current_level:
				game.audio.footstep(
					game.levels.current_level.zone_at(global_position),
					speed > 4.0,
					-5.5 if crouching else 0.0,
					0.92 if crouching else 1.0
				)
	crouch_blend = lerpf(crouch_blend, 1.0 if crouching else 0.0, minf(1.0, delta * 11.5))
	land_dip = lerpf(land_dip, 0.0, minf(1.0, delta * 12.0))
	var bob_amp := 0.008 if crouching else 0.015
	var target_eye := lerpf(STAND_EYE, CROUCH_EYE, crouch_blend) - land_dip + (sin(step_phase * 2.0) * bob_amp if walking else 0.0)
	head.position.y = lerpf(head.position.y, target_eye, minf(1.0, delta * 16.0))
	if global_position.y < -12.0 and game.levels.current_level:
		var sp: Dictionary = game.levels.current_level.get_spawn("default")
		place(sp["pos"], float(sp.get("yaw", 0.0)), float(sp.get("pitch", 0.0)))
	if equip_time > 0.0:
		equip_time = maxf(0.0, equip_time - delta)
	if attack_time > 0.0:
		var elapsed := ATTACK_DURATION - attack_time
		attack_time = maxf(0.0, attack_time - delta)
		if sweep_pending and elapsed >= STRIKE_TRIGGER_T:
			sweep_pending = false
			cam_kick = Vector2(-0.042, 0.036)
			game.strike()

func _step_over(horizontal: Vector3) -> void:
	if not is_on_floor() or horizontal.length_squared() < 0.00001:
		return
	var wall_hit := KinematicCollision3D.new()
	if not test_move(global_transform, horizontal, wall_hit) or wall_hit.get_normal().y > 0.62:
		return
	var lift := Vector3.UP * 0.23
	var raised := global_transform.translated(lift)
	if test_move(global_transform, lift) or test_move(raised, horizontal):
		return
	var support := KinematicCollision3D.new()
	if test_move(raised.translated(horizontal), Vector3.DOWN * 0.28, support) and support.get_normal().y > 0.66:
		global_position.y += maxf(0.0, 0.232 + support.get_travel().y)

func _smooth(t: float) -> float:
	var c := clampf(t, 0.0, 1.0)
	return c * c * (3.0 - 2.0 * c)

func _process(delta: float) -> void:
	if game == null:
		return
	# Decay camera melee micro-kick cleanly
	cam_kick = cam_kick.lerp(Vector2.ZERO, minf(1.0, delta * 10.0))
	camera.rotation.x = cam_kick.x
	camera.rotation.z = cam_kick.y

	reach_time = maxf(0, reach_time-delta)
	lower_bar = maxf(0, lower_bar-delta)
	if reach_time > 0.0:
		_grip(reach_item if reach_item != "crowbar" else "")
		carry_weight = 0.0
	else:
		if carried_id != game.held_item and carry_weight > 0.0:
			carry_weight = move_toward(carry_weight, 0.0, delta*7.0)
		else:
			_grip(game.held_item)
			carry_weight = move_toward(carry_weight, 1.0 if carried_id != "" else 0.0, delta*4.3)
	reaching.visible = (reach_time > 0.0 and reach_item != "crowbar") or carry_weight > 0.0
	crowbar.visible = not reaching.visible and (status == "crowbar" or lower_bar > 0.0 or (reach_time > 0.0 and reach_item == "crowbar"))
	view_layer.visible = game.mode == "play" and (crowbar.visible or reaching.visible)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if view_layer.visible else SubViewport.UPDATE_DISABLED
	if not view_layer.visible:
		return

	var outdoor: float = game.levels.current_level.get_outdoor_mix() if game.levels.current_level else 0.0
	var mood_col: Color = game.levels.current_level.viewmodel_light(global_position) if (game.levels.current_level and game.levels.current_level.has_method("viewmodel_light")) else Color("ffcb94")
	hand_key.light_color = hand_key.light_color.lerp(mood_col, minf(1.0, delta * 5.0))
	var target_energy := lerpf(0.92, 1.18, outdoor) + (0.42 if lamp_on else 0.0)
	hand_key.light_energy = lerpf(hand_key.light_energy, target_energy, minf(1.0, delta * 4.0))
	hand_fill.light_energy = 0.26 + outdoor * 0.14

	lean = lean.lerp(Vector2.ZERO, minf(1.0, delta * 7.5))
	breath_phase += delta * 1.65
	var idle_y := sin(breath_phase) * 0.004
	var idle_x := cos(breath_phase * 0.5) * 0.003
	var bob_scale := 1.0 - 0.45 * crouch_blend
	var bob_x := (sin(step_phase) * 0.013 if walking else 0.0) * bob_scale
	var bob_y := (-absf(cos(step_phase)) * 0.011 if walking else 0.0) * bob_scale
	var air_y := clampf(-velocity.y * 0.0045, -0.024, 0.022) if not is_on_floor() else 0.0

	# Base natural lowered-right ready grip (leaves sightline wide open, sleek diagonal stance)
	var pos := Vector3(0.32 + bob_x + idle_x - lean.x, -0.275 - 0.024 * crouch_blend - land_dip * 0.25 + air_y + bob_y + idle_y + lean.y, -0.50)
	var rot := Vector3(-0.06, 0.12, 0.12)
	if reach_time > 0.0:
		var extension := sin(PI*reach_time/0.47)
		if reach_item == "crowbar":
			hand.position = pos.lerp(Vector3(0.14, -0.22, -0.49), extension)
			hand.rotation = rot.lerp(Vector3(-0.54, 0.13, 0.34), extension)
			hand.scale = Vector3.ONE*0.84
			return
		hand.position = Vector3(0.25, -0.32, -0.34).lerp(Vector3(0.095, -0.097, -0.61), extension)
		hand.rotation = Vector3(0.14, 0.1, 0.47*extension)
		if reach_item == "amber_solvent":
			hand.rotation.z += 0.95*extension
		hand.scale = Vector3.ONE*0.96
		return
	if carry_weight > 0.0:
		var raised := _smooth(carry_weight)
		hand.position = Vector3(0.29 + bob_x + idle_x, -0.54 + 0.35*raised + bob_y + idle_y, -0.49)
		hand.rotation = Vector3(-0.25*(1.0-raised), 0.06, 0.17*raised)
		hand.scale = Vector3.ONE*0.91
		return
	if lower_bar > 0.0:
		var lowered := 1.0-_smooth(lower_bar/0.22)
		pos.y -= lowered*0.52
		rot.x -= lowered*0.6

	# Equip raise curve
	if equip_time > 0.0:
		var e := _smooth(equip_time / EQUIP_DURATION)
		pos += Vector3(0.05 * e, -0.22 * e, 0.06 * e)
		rot += Vector3(-0.34 * e, 0.14 * e, -0.18 * e)

	# 3-phase weighty melee cleave anchored cleanly to right shoulder (sleeve never flips into camera!)
	if attack_time > 0.0:
		var t := (ATTACK_DURATION - attack_time) / ATTACK_DURATION
		var p_off := Vector3.ZERO
		var r_off := Vector3.ZERO
		if t < 0.26:
			# Phase 1: Wind-up cock back up-right
			var u := _smooth(t / 0.26)
			p_off = Vector3(0.09, 0.11, 0.04) * u
			r_off = Vector3(0.30, -0.16, -0.26) * u
		elif t < 0.46:
			# Phase 2: Fast diagonal cleave down-left cleanly across crosshair
			var u := (t - 0.26) / 0.20
			var snap_u := 1.0 - pow(1.0 - clampf(u, 0.0, 1.0), 3.0)
			var p_wind := Vector3(0.09, 0.11, 0.04)
			var r_wind := Vector3(0.30, -0.16, -0.26)
			var p_hit := Vector3(-0.24, -0.09, -0.12)
			var r_hit := Vector3(-0.28, 0.48, 0.56)
			p_off = p_wind.lerp(p_hit, snap_u)
			r_off = r_wind.lerp(r_hit, snap_u)
		else:
			# Phase 3: Heavy settle & smooth return to ready stance
			var u := _smooth((t - 0.46) / 0.54)
			var p_hit := Vector3(-0.24, -0.09, -0.12)
			var r_hit := Vector3(-0.28, 0.48, 0.56)
			p_off = p_hit.lerp(Vector3.ZERO, u)
			r_off = r_hit.lerp(Vector3.ZERO, u)
		pos += p_off
		rot += r_off

	hand.scale = Vector3.ONE * 0.84
	hand.position = pos
	hand.rotation = rot

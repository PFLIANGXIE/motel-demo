extends CharacterBody3D

var game
var head := Node3D.new()
var camera := Camera3D.new()
var torch := SpotLight3D.new()
var view_layer := CanvasLayer.new()
var view := SubViewport.new()
var hand := Node3D.new()
var crowbar := Node3D.new()
var hand_key: DirectionalLight3D
var hand_fill: DirectionalLight3D

var status := "empty"
var attack_time := 0.0
var sweep_pending := false
var step_phase := 0.0
var step_meters := 0.0
var lean := Vector2.ZERO
var yaw_sensitivity := 0.00225
var walking := false
var lamp_on := false

func setup(owner_game) -> void:
	game = owner_game
	collision_layer = 2
	collision_mask = 1 | 4
	floor_snap_length = 0.42
	floor_max_angle = deg_to_rad(51.0)
	floor_constant_speed = true
	safe_margin = 0.012

	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.29
	capsule.height = 1.72
	collider.shape = capsule
	collider.position.y = 0.865
	add_child(collider)

	add_child(head)
	head.position.y = 1.55
	head.add_child(camera)
	camera.fov = 74.0
	camera.near = 0.06
	camera.far = 95.0

	camera.add_child(torch)
	torch.position = Vector3(0.12, -0.10, 0.02)
	torch.spot_range = 13.5
	torch.spot_angle = 34.0
	torch.spot_attenuation = 1.25
	torch.light_energy = 2.25
	torch.light_color = Color("f0e2c4")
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
	vc.fov = 61.0
	vc.near = 0.025
	vc.current = true

	var env_node := WorldEnvironment.new()
	env_node.environment = Environment.new()
	env_node.environment.background_mode = Environment.BG_COLOR
	env_node.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env_node.environment.ambient_light_color = Color("99a19c")
	env_node.environment.ambient_light_energy = 0.44
	view.add_child(env_node)

	hand_key = DirectionalLight3D.new()
	hand_key.rotation_degrees = Vector3(-42.0, -32.0, 0.0)
	hand_key.light_color = Color("ffcb94")
	hand_key.light_energy = 1.35
	view.add_child(hand_key)

	hand_fill = DirectionalLight3D.new()
	hand_fill.rotation_degrees = Vector3(-12.0, 115.0, 0.0)
	hand_fill.light_color = Color("9dc6cf")
	hand_fill.light_energy = 0.48
	view.add_child(hand_fill)

	view.add_child(hand)
	hand.add_child(crowbar)

	var pal := SurfacePalette.create()
	_vm_tube(Vector3(0.14, -0.19, 0.38), Vector3(0.034, -0.042, 0.077), 0.132, 0.074, pal["shirt"], crowbar, 9)
	_vm_tube(Vector3(0.045, -0.063, 0.120), Vector3(0.031, -0.037, 0.069), 0.082, 0.077, pal["uniform"], crowbar, 10)
	_vm_oval(Vector3(0.014, -0.015, 0.007), Vector3(0.148, 0.142, 0.173), pal["rubber"], crowbar)
	for f in 3:
		var finger := _vm_oval(Vector3(-0.040, -0.051 + f * 0.034, -0.056), Vector3(0.109, 0.045, 0.072), pal["uniform"], crowbar)
		finger.rotation.y = -0.19
	var thumb := _vm_oval(Vector3(-0.051, 0.021, 0.006), Vector3(0.06, 0.061, 0.109), pal["rubber"], crowbar)
	thumb.rotation.z = 0.45

	# Hexagonal rusted industrial crowbar with curved claw and black-amber stain at the tip
	var base := Vector3(0.015, -0.12, 0.018)
	var tip := Vector3(0.135, 0.44, -0.40)
	_vm_tube(base, tip, 0.029, 0.029, pal["rust_iron"], crowbar, 6)
	_vm_tube(base.lerp(tip, 0.10), base.lerp(tip, 0.33), 0.036, 0.035, pal["rubber"], crowbar, 8)
	var hook_mid := tip + Vector3(-0.055, 0.048, -0.035)
	var hook_end := hook_mid + Vector3(-0.068, -0.038, -0.020)
	_vm_tube(tip, hook_mid, 0.028, 0.024, pal["steel"], crowbar, 6)
	_vm_tube(hook_mid, hook_end, 0.024, 0.014, pal["black_amber"], crowbar, 6)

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
	n.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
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
	view.size = Vector2i(maxi(320, roundi(visible_size.x * 0.75)), maxi(180, roundi(visible_size.y * 0.75)))

func look(relative: Vector2) -> void:
	rotation.y -= relative.x * yaw_sensitivity
	head.rotation.x = clampf(head.rotation.x - relative.y * yaw_sensitivity, -1.40, 1.40)
	lean = (lean + relative * 0.00048).clamp(Vector2(-0.035, -0.028), Vector2(0.035, 0.028))

func place(at: Vector3, yaw := 0.0, pitch := 0.0) -> void:
	global_position = at
	rotation = Vector3(0.0, yaw, 0.0)
	head.rotation.x = pitch
	velocity = Vector3.ZERO
	step_meters = 0.0
	attack_time = 0.0
	sweep_pending = false
	reset_physics_interpolation()

func equip(id: String, audible := true) -> void:
	status = id
	crowbar.visible = status == "crowbar"
	attack_time = 0.0
	sweep_pending = false
	if audible:
		game.audio.sound("equip", -16.0)

func action() -> void:
	if status != "crowbar" or attack_time > 0.0:
		return
	attack_time = 0.48
	sweep_pending = true
	game.audio.sound("swing", -9.0)

func _physics_process(delta: float) -> void:
	if game == null or game.mode != "play":
		return
	var motion := Input.get_vector("walk_left", "walk_right", "walk_forward", "walk_back")
	var desired: Vector3 = transform.basis * Vector3(motion.x, 0.0, motion.y)
	var speed := 4.55 if Input.is_action_pressed("hurry") else 3.10
	velocity.x = move_toward(velocity.x, desired.x * speed, delta * 24.0)
	velocity.z = move_toward(velocity.z, desired.z * speed, delta * 24.0)
	velocity.y = -0.7 if is_on_floor() else maxf(-19.0, velocity.y - 17.0 * delta)
	_step_over(Vector3(velocity.x, 0.0, velocity.z) * delta)
	var before := global_position
	move_and_slide()
	var moved := Vector2(position.x - before.x, position.z - before.z).length()
	walking = moved > delta * 0.45 and is_on_floor()
	if walking:
		step_phase += moved * 3.2
		step_meters += moved
		if step_meters > 1.47:
			step_meters = 0.0
			if game.levels.current_level:
				game.audio.footstep(game.levels.current_level.zone_at(global_position), speed > 4.0)
	head.position.y = lerpf(head.position.y, 1.55 + (sin(step_phase * 2.0) * 0.016 if walking else 0.0), minf(1.0, delta * 12.0))
	if global_position.y < -12.0 and game.levels.current_level:
		var sp: Dictionary = game.levels.current_level.get_spawn("default")
		place(sp["pos"], float(sp.get("yaw", 0.0)), float(sp.get("pitch", 0.0)))
	if attack_time > 0.0:
		attack_time = maxf(0.0, attack_time - delta)
		if sweep_pending and attack_time <= 0.30:
			sweep_pending = false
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

func _process(delta: float) -> void:
	if game == null:
		return
	view_layer.visible = game.mode == "play" and status != "empty"
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if view_layer.visible else SubViewport.UPDATE_DISABLED
	if not view_layer.visible:
		return
	var outdoor: float = game.levels.current_level.get_outdoor_mix() if game.levels.current_level else 0.0
	var target_energy := lerpf(0.82, 1.05, outdoor) + (0.35 if lamp_on else 0.0)
	hand_key.light_energy = lerpf(hand_key.light_energy, target_energy, minf(1.0, delta * 4.0))
	hand_fill.light_energy = 0.30 + outdoor * 0.12
	lean = lean.lerp(Vector2.ZERO, minf(1.0, delta * 7.0))
	var bob := sin(step_phase) * 0.011 if walking else 0.0
	var swing := sin((1.0 - attack_time / 0.48) * PI) if attack_time > 0.0 else 0.0
	hand.scale = Vector3.ONE * 0.77
	hand.position = Vector3(0.30 + bob - lean.x - swing * 0.16, -0.28 - absf(bob) + lean.y, -0.63)
	hand.rotation = Vector3(0.05 - swing * 0.33, -0.12 + swing * 0.72, 0.04 + swing * 0.94)

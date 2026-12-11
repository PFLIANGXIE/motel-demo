extends CharacterBody3D
class_name SpecimenStalker
## Lightweight, non-jumpscare occult-industrial threat: a half-solidified Black Amber specimen.

var game
var patrol_points: Array[Vector3] = []
var patrol_index := 0
var detect_range := 8.0
var patrol_speed := 1.05
var stalk_speed := 2.05

var hp := 3
var max_hp := 3
var stagger_timer := 0.0
var dormant_timer := 0.0
var click_timer := 1.2
var contact_cooldown := 0.0
var sway_phase := 0.0
var alerted := false
var first_subdue_noted := false

var body_root := Node3D.new()
var head_node := Node3D.new()
var right_arm := Node3D.new()
var core_light: OmniLight3D

func setup(owner_game, palette: Dictionary, waypoints: Array[Vector3]) -> void:
	game = owner_game
	patrol_points = waypoints
	collision_layer = 4
	collision_mask = 1 | 2
	floor_max_angle = deg_to_rad(48.0)

	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.34
	cap.height = 1.82
	col.shape = cap
	col.position.y = 0.91
	add_child(col)

	add_child(body_root)
	_build_mesh(palette)

func _build_mesh(pal: Dictionary) -> void:
	# Legs (asymmetrical stiff miner coveralls)
	_part_cyl(Vector3(-0.14, 0.44, 0.0), 0.11, 0.88, pal["uniform"], body_root)
	_part_cyl(Vector3(0.15, 0.44, 0.04), 0.12, 0.88, pal["uniform"], body_root)
	# Hunched torso + glowing Black Amber resin mass bursting through chest & shoulder
	var torso := _part_box(Vector3(0.0, 1.18, 0.02), Vector3(0.56, 0.72, 0.34), pal["uniform"], body_root)
	torso.rotation.x = 0.14
	_part_oval(Vector3(0.14, 1.26, -0.10), Vector3(0.38, 0.48, 0.34), pal["black_amber"], body_root)
	_part_oval(Vector3(-0.18, 1.44, 0.05), Vector3(0.28, 0.32, 0.28), pal["black_amber"], body_root)
	# Exposed brass clockwork wheel on back
	var gear := _part_cyl(Vector3(0.0, 1.26, 0.21), 0.18, 0.05, pal["brass"], body_root)
	gear.rotation.x = PI * 0.5
	# Tilted blank porcelain mask head
	head_node.position = Vector3(0.0, 1.66, -0.06)
	body_root.add_child(head_node)
	var skull := _part_oval(Vector3.ZERO, Vector3(0.26, 0.33, 0.28), pal["bone"], head_node)
	skull.rotation.z = 0.22
	_part_box(Vector3(-0.05, 0.03, -0.13), Vector3(0.05, 0.03, 0.02), pal["coal"], head_node)
	_part_box(Vector3(0.05, 0.02, -0.13), Vector3(0.05, 0.03, 0.02), pal["coal"], head_node)
	# Left resin-encrusted limp arm
	var l_arm := _part_cyl(Vector3(-0.36, 1.05, -0.08), 0.08, 0.76, pal["oxide"], body_root)
	l_arm.rotation.x = 0.28
	# Right elongated amber-crust arm
	right_arm.position = Vector3(0.36, 1.42, -0.04)
	body_root.add_child(right_arm)
	var r_limb := _part_cyl(Vector3(0.0, -0.40, -0.08), 0.085, 0.84, pal["black_amber"], right_arm)
	r_limb.rotation.x = 0.35

	core_light = OmniLight3D.new()
	core_light.light_color = Color("f28b29")
	core_light.light_energy = 0.75
	core_light.omni_range = 3.8
	core_light.position = Vector3(0.0, 1.32, -0.18)
	body_root.add_child(core_light)

func _part_box(pos: Vector3, sz: Vector3, mat: Material, parent: Node3D) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = sz
	n.mesh = m
	n.material_override = mat
	parent.add_child(n)
	n.position = pos
	return n

func _part_cyl(pos: Vector3, r: float, h: float, mat: Material, parent: Node3D) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.radial_segments = 10
	m.top_radius = r
	m.bottom_radius = r
	m.height = h
	n.mesh = m
	n.material_override = mat
	parent.add_child(n)
	n.position = pos
	return n

func _part_oval(pos: Vector3, sz: Vector3, mat: Material, parent: Node3D) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radial_segments = 10
	m.rings = 5
	m.radius = 0.5
	m.height = 1.0
	n.mesh = m
	n.material_override = mat
	parent.add_child(n)
	n.position = pos
	n.scale = sz
	return n

func on_crowbar_strike(owner_game) -> void:
	if dormant_timer > 0.0:
		owner_game.hud.toast("半固化次品的发条已经卡死，暂时无法动弹。", 2.2)
		return
	hp -= 1
	stagger_timer = 2.4
	alerted = true
	var push_dir: Vector3 = global_position - owner_game.player.global_position
	push_dir.y = 0.0
	if push_dir.length_squared() > 0.001:
		velocity = push_dir.normalized() * 5.2
	if hp <= 0:
		dormant_timer = 20.0
		hp = max_hp
		body_root.rotation.x = 1.18
		body_root.position.y = -0.55
		core_light.light_energy = 0.18
		owner_game.audio.sound("impact", -8.0, 0.65)
		if not first_subdue_noted:
			first_subdue_noted = true
			owner_game.hud.toast("半固化次品暂时瘫痪——你挥动撬棍压制它的手法熟练得令人不安。", 4.2)
		else:
			owner_game.hud.toast("发条卡死，次品暂时倒地。", 2.4)
	else:
		owner_game.hud.toast("黑琥珀外壳裂开一道缝，次品被击退了。", 2.0)

func _can_see_player() -> bool:
	if game == null or game.player == null:
		return false
	var origin := global_position + Vector3.UP * 1.45
	var target: Vector3 = game.player.global_position + Vector3.UP * 1.35
	var dist := origin.distance_to(target)
	if dist > detect_range:
		return false
	var q := PhysicsRayQueryParameters3D.create(origin, target, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return hit.is_empty()

func _physics_process(delta: float) -> void:
	if game == null or game.mode != "play":
		return
	contact_cooldown = maxf(0.0, contact_cooldown - delta)

	if dormant_timer > 0.0:
		dormant_timer = maxf(0.0, dormant_timer - delta)
		if dormant_timer == 0.0:
			body_root.rotation.x = 0.0
			body_root.position.y = 0.0
			core_light.light_energy = 0.75
		return

	if stagger_timer > 0.0:
		stagger_timer = maxf(0.0, stagger_timer - delta)
		velocity.x = move_toward(velocity.x, 0.0, delta * 9.0)
		velocity.z = move_toward(velocity.z, 0.0, delta * 9.0)
		velocity.y = -0.5 if is_on_floor() else velocity.y - 16.0 * delta
		body_root.rotation.x = lerpf(body_root.rotation.x, -0.22, delta * 6.0)
		move_and_slide()
		return

	body_root.rotation.x = lerpf(body_root.rotation.x, 0.0, delta * 5.0)
	var sees := _can_see_player()
	if sees:
		alerted = true
	elif game.player and global_position.distance_to(game.player.global_position) > detect_range * 1.55:
		alerted = false

	var dest := global_position
	var speed := patrol_speed
	if alerted and game.player:
		dest = game.player.global_position
		speed = stalk_speed
	elif not patrol_points.is_empty():
		dest = patrol_points[patrol_index]
		if Vector2(dest.x - global_position.x, dest.z - global_position.z).length() < 0.45:
			patrol_index = (patrol_index + 1) % patrol_points.size()
			dest = patrol_points[patrol_index]

	var flat := Vector3(dest.x - global_position.x, 0.0, dest.z - global_position.z)
	if flat.length() > 0.15:
		var dir := flat.normalized()
		velocity.x = move_toward(velocity.x, dir.x * speed, delta * 8.0)
		velocity.z = move_toward(velocity.z, dir.z * speed, delta * 8.0)
		var target_yaw := atan2(-dir.x, -dir.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, minf(1.0, delta * 5.0))
		sway_phase += delta * (4.6 if alerted else 2.6)
		body_root.rotation.z = sin(sway_phase) * 0.075
		head_node.rotation.z = 0.18 + sin(sway_phase * 1.7) * 0.09
		right_arm.rotation.x = sin(sway_phase) * 0.24
	else:
		velocity.x = move_toward(velocity.x, 0.0, delta * 8.0)
		velocity.z = move_toward(velocity.z, 0.0, delta * 8.0)

	velocity.y = -0.6 if is_on_floor() else velocity.y - 16.0 * delta
	move_and_slide()

	# Eerie clockwork clicking warning when near player
	click_timer -= delta
	if click_timer <= 0.0 and game.player:
		var pdist: float = global_position.distance_to(game.player.global_position)
		if pdist < 11.5:
			var db := lerpf(-11.0, -28.0, clampf(pdist / 11.5, 0.0, 1.0))
			game.audio.sound("switch", db, randf_range(0.48, 0.62))
		click_timer = randf_range(0.95, 1.55) if alerted else randf_range(1.9, 2.8)

	# Soft non-lethal shove & disorientation if it catches the player
	if alerted and contact_cooldown <= 0.0 and game.player:
		var pdist2: float = global_position.distance_to(game.player.global_position)
		if pdist2 < 1.18:
			contact_cooldown = 2.6
			stagger_timer = 1.0
			var shove: Vector3 = game.player.global_position - global_position
			shove.y = 0.0
			if shove.length_squared() > 0.001:
				game.player.velocity += shove.normalized() * 6.5
			game.audio.sound("impact", -9.0, 0.72)
			game.hud.toast("冰冷僵硬的树脂手臂擦过肩头——用撬棍 [1] 击退或绕开它！", 3.2)

extends Node3D
class_name BaseLevel

var game
var palette: Dictionary = {}
var architecture := StaticBody3D.new()
var air := Environment.new()
var outdoor_mix := 0.0
var spawns: Dictionary = {}
var interactables: Array[Node] = []

func build(owner_game) -> void:
	game = owner_game
	prepare()
	construct()

func prepare() -> void:
	architecture.name = "Structure"
	architecture.collision_layer = 1
	add_child(architecture)
	palette = SurfacePalette.create()

func construct() -> void:
	pass

func add_spawn(id: String, pos: Vector3, yaw := 0.0, pitch := 0.0) -> void:
	spawns[id] = {"pos": pos, "yaw": yaw, "pitch": pitch}

func get_spawn(id: String) -> Dictionary:
	if spawns.has(id):
		return spawns[id]
	if spawns.has("default"):
		return spawns["default"]
	return {"pos": Vector3(0.0, 0.05, 0.0), "yaw": 0.0, "pitch": 0.0}

func get_title_camera_transform() -> Dictionary:
	return {"pos": Vector3(0.0, 2.2, 6.0), "look_at": Vector3(0.0, 1.5, -4.0), "fov": 70.0}

func get_audio_profile() -> Dictionary:
	return {"rain_db": -16.0, "shelter_db": -24.0, "air_db": -26.0, "emitters": []}

func zone_at(_pos: Vector3) -> String:
	return "黑珀镇"

func get_outdoor_mix() -> float:
	return outdoor_mix

func update_atmosphere(_cam_pos: Vector3, _delta: float) -> void:
	pass

func register_interactable(node: Node) -> void:
	if not interactables.has(node):
		interactables.append(node)

func unregister_interactable(node: Node) -> void:
	interactables.erase(node)

func pick_interactable(origin: Vector3, direction: Vector3) -> Node:
	var best: Node = null
	var best_score := -1.0
	for node in interactables:
		if not is_instance_valid(node):
			continue
		if node.has_method("is_interactable") and not node.is_interactable(game):
			continue
		var target_pos: Vector3 = node.get_focus_point() if node.has_method("get_focus_point") else (node as Node3D).global_position
		var reach: float = float(node.reach) if "reach" in node else 2.7
		var diff := target_pos - origin
		var dist := diff.length()
		if dist > reach or dist < 0.04:
			continue
		var alignment := direction.dot(diff / dist)
		if alignment < (0.80 if dist < 1.1 else 0.935):
			continue
		var query := PhysicsRayQueryParameters3D.create(origin, target_pos, 1)
		var obstruction := get_world_3d().direct_space_state.intersect_ray(query)
		if not obstruction.is_empty() and Vector3(obstruction.position).distance_to(target_pos) > 0.28:
			continue
		var score := alignment - dist * 0.018
		if score > best_score:
			best_score = score
			best = node
	return best

func setup_sky(top_hex := "2b3235", horizon_hex := "6a706c", fog_hex := "5c6361", fog_density := 0.25) -> void:
	var world := WorldEnvironment.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(top_hex)
	sky_mat.sky_horizon_color = Color(horizon_hex)
	sky_mat.sky_curve = 0.38
	sky_mat.ground_horizon_color = sky_mat.sky_horizon_color
	sky_mat.ground_bottom_color = Color("343938")
	air.sky = Sky.new()
	air.sky.sky_material = sky_mat
	air.background_mode = Environment.BG_SKY
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color("9da3a0")
	air.ambient_light_energy = 0.25
	air.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	air.fog_enabled = true
	air.fog_mode = Environment.FOG_MODE_DEPTH
	air.fog_depth_begin = 3.4
	air.fog_depth_end = 34.0
	air.fog_depth_curve = 1.35
	air.fog_density = fog_density
	air.fog_light_color = Color(fog_hex)
	air.fog_light_energy = 0.78
	air.fog_sky_affect = 0.62
	world.environment = air
	add_child(world)

func add_rain(pos: Vector3, extents: Vector3, amount := 260) -> CPUParticles3D:
	var drops := CPUParticles3D.new()
	drops.amount = amount
	drops.lifetime = 1.15
	drops.preprocess = 1.15
	drops.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	drops.emission_box_extents = extents
	drops.direction = Vector3(0.08, -1.0, 0.0)
	drops.spread = 2.0
	drops.initial_velocity_min = 9.0
	drops.initial_velocity_max = 12.0
	var quad := QuadMesh.new()
	quad.size = Vector2(0.024, 0.15)
	var rain_mat := ShaderMaterial.new()
	rain_mat.shader = preload("res://shaders/rain.gdshader")
	quad.material = rain_mat
	drops.mesh = quad
	drops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(drops)
	drops.position = pos
	return drops

func add_mist_plane(pos: Vector3, size: Vector2, alpha := 0.34, seed_val := 1.0) -> MeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = size
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/mist.gdshader")
	mat.set_shader_parameter("seed", seed_val)
	mat.set_shader_parameter("color", Color(0.49, 0.52, 0.51, alpha))
	var plane := MeshInstance3D.new()
	plane.mesh = quad
	plane.material_override = mat
	plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plane.position = pos
	add_child(plane)
	return plane

func box(p: Vector3, size: Vector3, material: String, solid := false, parent: Node3D = null) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.material_override = palette[material]
	(parent if parent else self).add_child(node)
	node.position = p
	if solid:
		collision(p, size)
	return node

func collision(p: Vector3, size: Vector3, spin := Vector3.ZERO, body: StaticBody3D = null) -> CollisionShape3D:
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	(body if body else architecture).add_child(col)
	col.position = p
	col.rotation = spin
	return col

func cylinder(p: Vector3, radius: float, height: float, material: String, parent: Node3D = null, sides := 12) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = sides
	mesh.rings = 0
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = palette[material]
	(parent if parent else self).add_child(m)
	m.position = p
	return m

func rod(a: Vector3, b: Vector3, width: float, material: String, parent: Node3D = null) -> MeshInstance3D:
	var node := box((a + b) * 0.5, Vector3(width, width, a.distance_to(b)), material, false, parent)
	var direction := (b - a).normalized()
	node.basis = Basis.looking_at(direction, Vector3.RIGHT if absf(direction.y) > 0.98 else Vector3.UP)
	return node

func tube(a: Vector3, b: Vector3, r0: float, r1: float, material: String, parent: Node3D = null, sides := 10) -> MeshInstance3D:
	var n := cylinder((a + b) * 0.5, r0, a.distance_to(b), material, parent, sides)
	var m := n.mesh as CylinderMesh
	m.top_radius = r1
	n.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
	return n

func oval(p: Vector3, size: Vector3, material: String, parent: Node3D = null, segments := 12) -> MeshInstance3D:
	var sphere := SphereMesh.new()
	sphere.radial_segments = segments
	sphere.rings = 5
	sphere.radius = 0.5
	sphere.height = 1.0
	var n := MeshInstance3D.new()
	n.mesh = sphere
	n.material_override = palette[material]
	(parent if parent else self).add_child(n)
	n.position = p
	n.scale = size
	return n

func floor_slab(x1: float, x2: float, z1: float, z2: float, y: float, material: String) -> void:
	box(Vector3((x1 + x2) * 0.5, y - 0.12, (z1 + z2) * 0.5), Vector3(x2 - x1, 0.24, z2 - z1), material, true)

func wall(axis: String, at: float, a: float, b: float, bottom: float, top: float, mat_upper: String, mat_lower := "", lower_h := 1.05) -> void:
	if b - a < 0.02:
		return
	var c := Vector3(at, (bottom + top) * 0.5, (a + b) * 0.5) if axis == "x" else Vector3((a + b) * 0.5, (bottom + top) * 0.5, at)
	var s := Vector3(0.18, top - bottom, b - a) if axis == "x" else Vector3(b - a, top - bottom, 0.18)
	box(c, s, mat_upper, true)
	if mat_lower == "" or top - bottom < 1.3:
		return
	var thick := Vector3(0.036, 0.0, 0.0) if axis == "x" else Vector3(0.0, 0.0, 0.036)
	s += thick
	c.y = bottom + lower_h * 0.5
	s.y = lower_h
	box(c, s, mat_lower)
	c.y = bottom + lower_h
	s.y = 0.065
	box(c, s + thick, "trim")

func light(p: Vector3, color: Color, energy: float, reach: float, shadows := false) -> OmniLight3D:
	var lamp := OmniLight3D.new()
	lamp.light_color = color
	lamp.light_energy = energy * 0.85
	lamp.omni_range = reach * 0.94
	lamp.omni_attenuation = 1.4
	lamp.shadow_enabled = shadows
	add_child(lamp)
	lamp.position = p
	return lamp

func spot_light(p: Vector3, target: Vector3, color: Color, energy: float, reach: float, angle: float, shadows := false) -> SpotLight3D:
	var lamp := SpotLight3D.new()
	add_child(lamp)
	lamp.position = p
	lamp.look_at(target, Vector3.FORWARD if absf((target - p).normalized().y) > 0.96 else Vector3.UP)
	lamp.light_color = color
	lamp.light_energy = energy * 0.85
	lamp.spot_range = reach
	lamp.spot_angle = angle
	lamp.spot_attenuation = 0.85
	lamp.shadow_enabled = shadows
	if shadows:
		lamp.shadow_bias = 0.40
		lamp.shadow_normal_bias = 3.0
	return lamp

func strip(p: Vector3, color: Color, reach: float, along_x := true) -> void:
	var size := Vector3(1.28, 0.09, 0.26) if along_x else Vector3(0.26, 0.09, 1.28)
	box(p, size + Vector3(0.1, 0.10, 0.1), "coal")
	box(p - Vector3(0.0, 0.09, 0.0), size, "warm" if color.r > color.b else "ice")
	light(p - Vector3(0.0, 0.25, 0.0), color, 1.45, reach)

func stairs(a: Vector3, b: Vector3, width: float, material: String, railing := true, rail_mat := "rust_iron") -> void:
	var flat_dir := Vector3(b.x - a.x, 0.0, b.z - a.z).normalized()
	var run := Vector2(b.x - a.x, b.z - a.z).length()
	var side := flat_dir.cross(Vector3.UP).normalized()
	var rise := b.y - a.y
	var count := maxi(2, ceili(absf(rise) / 0.19))
	for i in range(count):
		var fraction := (i + 0.5) / count
		var center := a.lerp(b, fraction)
		var top := a.y + (i + 1.0) * rise / count
		var thickness := maxf(0.14, top - a.y + 0.08)
		center.y = top - thickness * 0.5
		var step_size := Vector3(run / count + 0.02, thickness, width) if absf(flat_dir.x) > 0.5 else Vector3(width, thickness, run / count + 0.02)
		box(center, step_size, material)
		if i % 2 == 0:
			var rim := center - flat_dir * (run / count) * 0.42 + Vector3.UP * (thickness * 0.5 + 0.005)
			var sz := Vector3(0.035, 0.014, width - 0.06) if absf(flat_dir.x) > 0.5 else Vector3(width - 0.06, 0.014, 0.035)
			box(rim, sz, "coal")
	var wedge := ConvexPolygonShape3D.new()
	var vertices := PackedVector3Array()
	for signum in [-1.0, 1.0]:
		var offset: Vector3 = side * width * 0.5 * signum
		var low := a - flat_dir * 0.12 + offset
		var high := b + flat_dir * 0.10 + offset
		vertices.append(low - Vector3.UP * 0.04)
		vertices.append(Vector3(low.x, a.y - 0.25, low.z))
		vertices.append(b - flat_dir * 0.36 + offset)
		vertices.append(high)
		vertices.append(Vector3(high.x, a.y - 0.25, high.z))
	wedge.points = vertices
	var ramp := CollisionShape3D.new()
	ramp.shape = wedge
	architecture.add_child(ramp)
	if railing:
		for signum in [-1.0, 1.0]:
			var offset: Vector3 = side * (width * 0.5 - 0.055) * signum
			rod(a + offset + Vector3.UP * 0.96, b + offset + Vector3.UP * 0.96, 0.065, rail_mat)
			for i in range(0, count + 1, 3):
				var pt := a.lerp(b, float(i) / count) + offset
				box(pt + Vector3.UP * 0.46, Vector3(0.05, 0.92, 0.05), "coal")

func fence_span(a: Vector3, b: Vector3, height := 2.6, solid := true) -> void:
	var length := a.distance_to(b)
	var dir := (b - a).normalized()
	var mid := (a + b) * 0.5
	var yaw := atan2(-dir.x, -dir.z)
	if solid:
		collision(mid + Vector3.UP * (height * 0.5), Vector3(0.14, height, length), Vector3(0.0, yaw, 0.0))
	var posts := maxi(2, int(round(length / 2.4)) + 1)
	for i in range(posts):
		var p := a.lerp(b, float(i) / float(posts - 1))
		tube(p, p + Vector3.UP * height, 0.045, 0.045, "rust_iron")
	for h in [0.14, height * 0.5, height - 0.12]:
		rod(a + Vector3.UP * h, b + Vector3.UP * h, 0.042, "steel")
	var slats := maxi(6, int(round(length / 0.35)))
	for i in range(slats):
		var p := a.lerp(b, (i + 0.5) / float(slats))
		tube(p + Vector3.UP * 0.14, p + Vector3.UP * (height - 0.12), 0.012, 0.012, "coal", null, 5)


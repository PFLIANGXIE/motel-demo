extends Node3D
class_name BaseLevel
## Shared level base: environment, interaction picking and a detailed retro architecture kit
## (moulded walls with openings, chamfered corners, arches, vaults, coffered ceilings, roofs, hinged doors).

const SPAWN_THREATS := false

const WALL_DEFAULTS := {
	"thick": 0.2,
	"core": "cement",
	"skin": "hall_plaster",
	"floor": "terrazzo",
	"ceiling": "cream",
	"beam": "mahogany",
	"wainscot": "",
	"wainscot_h": 1.0,
	"panels": true,
	"base": "trim",
	"rail": "trim",
	"crown": "trim",
	"casing": "trim",
	"crown_on": true,
	"base_on": true,
}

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

# ---------------------------------------------------------------- level API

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

## Colour of the key light that illuminates the first-person hand at this position.
func viewmodel_light(_pos: Vector3) -> Color:
	return Color("ffcf9a")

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

# ---------------------------------------------------------------- atmosphere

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
	quad.size = Vector2(0.022, 0.16)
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

# ---------------------------------------------------------------- primitives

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

## Box with an arbitrary orientation (columns of basis_in are the box's local axes).
func obox(center: Vector3, basis_in: Basis, size: Vector3, material: String, parent: Node3D = null) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.material_override = palette[material]
	(parent if parent else self).add_child(node)
	node.position = center
	node.basis = basis_in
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

func cone(p: Vector3, r_bottom: float, r_top: float, height: float, material: String, parent: Node3D = null, sides := 14, caps := true) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = sides
	mesh.rings = 0
	mesh.bottom_radius = r_bottom
	mesh.top_radius = r_top
	mesh.height = height
	mesh.cap_top = caps
	mesh.cap_bottom = caps
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = palette[material]
	(parent if parent else self).add_child(m)
	m.position = p
	return m

func _align_up(node: Node3D, d: Vector3) -> void:
	if d.length_squared() < 0.000001:
		return
	d = d.normalized()
	if d.dot(Vector3.UP) > 0.9999:
		return
	if d.dot(Vector3.UP) < -0.9999:
		node.rotation.x = PI
		return
	node.quaternion = Quaternion(Vector3.UP, d)

func rod(a: Vector3, b: Vector3, width: float, material: String, parent: Node3D = null) -> MeshInstance3D:
	var node := box((a + b) * 0.5, Vector3(width, width, a.distance_to(b)), material, false, parent)
	var direction := (b - a).normalized()
	node.basis = Basis.looking_at(direction, Vector3.RIGHT if absf(direction.y) > 0.98 else Vector3.UP)
	return node

func tube(a: Vector3, b: Vector3, r0: float, r1: float, material: String, parent: Node3D = null, sides := 10) -> MeshInstance3D:
	var n := cylinder((a + b) * 0.5, r0, a.distance_to(b), material, parent, sides)
	var m := n.mesh as CylinderMesh
	m.bottom_radius = r0
	m.top_radius = r1
	_align_up(n, b - a)
	return n

func capsule(a: Vector3, b: Vector3, r: float, material: String, parent: Node3D = null) -> MeshInstance3D:
	var m := CapsuleMesh.new()
	m.radius = r
	m.height = a.distance_to(b) + 2.0 * r
	m.radial_segments = 10
	m.rings = 3
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = palette[material]
	(parent if parent else self).add_child(n)
	n.position = (a + b) * 0.5
	_align_up(n, b - a)
	return n

func oval(p: Vector3, size: Vector3, material: String, parent: Node3D = null, segments := 12) -> MeshInstance3D:
	var sphere := SphereMesh.new()
	sphere.radial_segments = segments
	sphere.rings = maxi(4, segments / 2)
	sphere.radius = 0.5
	sphere.height = 1.0
	var n := MeshInstance3D.new()
	n.mesh = sphere
	n.material_override = palette[material]
	(parent if parent else self).add_child(n)
	n.position = p
	n.scale = size
	return n

func torus(p: Vector3, inner_r: float, outer_r: float, material: String, parent: Node3D = null, rot := Vector3.ZERO) -> MeshInstance3D:
	var t := TorusMesh.new()
	t.inner_radius = inner_r
	t.outer_radius = outer_r
	t.rings = 18
	t.ring_segments = 6
	var n := MeshInstance3D.new()
	n.mesh = t
	n.material_override = palette[material]
	(parent if parent else self).add_child(n)
	n.position = p
	n.rotation = rot
	return n

func prism(p: Vector3, size: Vector3, material: String, rot_y := 0.0, parent: Node3D = null) -> MeshInstance3D:
	var m := PrismMesh.new()
	m.size = size
	m.left_to_right = 0.5
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = palette[material]
	(parent if parent else self).add_child(n)
	n.position = p
	n.rotation.y = rot_y
	return n

## Material variant with object-space triplanar mapping (for moving parts such as doors).
func obj_mat(key: String) -> String:
	var k := key + "@obj"
	if not palette.has(k):
		var src = palette[key]
		if src is StandardMaterial3D:
			var dup := (src as StandardMaterial3D).duplicate() as StandardMaterial3D
			dup.uv1_world_triplanar = false
			palette[k] = dup
		else:
			palette[k] = src
	return k

func _rh_basis(x: Vector3, y: Vector3, z: Vector3) -> Basis:
	if x.cross(y).dot(z) < 0.0:
		z = -z
	return Basis(x, y, z)

func floor_slab(x1: float, x2: float, z1: float, z2: float, y: float, material: String) -> void:
	box(Vector3((x1 + x2) * 0.5, y - 0.12, (z1 + z2) * 0.5), Vector3(x2 - x1, 0.24, z2 - z1), material, true)

## Legacy simple wall (kept for the floorplan importer).
func wall(axis: String, at: float, a: float, b: float, bottom: float, top: float, mat_upper: String, mat_lower := "", lower_h := 1.05) -> void:
	if b - a < 0.02:
		return
	var st := {"skin": mat_upper, "wainscot": mat_lower, "wainscot_h": lower_h, "panels": false}
	wall_run(axis, at, a, b, bottom, top - bottom, st, [], [1.0, -1.0])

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

# ---------------------------------------------------------------- walls with openings

func sv(st: Dictionary, key: String) -> Variant:
	return st.get(key, WALL_DEFAULTS.get(key))

func _wp(axis: String, at: float, u: float, y: float, n: float) -> Vector3:
	return Vector3(at + n, y, u) if axis == "x" else Vector3(u, y, at + n)

func _wsz(axis: String, lu: float, hy: float, tn: float) -> Vector3:
	return Vector3(tn, hy, lu) if axis == "x" else Vector3(lu, hy, tn)

func _u_vec(axis: String) -> Vector3:
	return Vector3(0, 0, 1) if axis == "x" else Vector3(1, 0, 0)

func _n_vec(axis: String) -> Vector3:
	return Vector3(1, 0, 0) if axis == "x" else Vector3(0, 0, 1)

func _wbox(axis: String, at: float, u0: float, u1: float, y_lo: float, y_hi: float, n: float, tn: float, mat: String, solid := false) -> MeshInstance3D:
	if u1 - u0 < 0.004 or y_hi - y_lo < 0.004:
		return null
	return box(_wp(axis, at, (u0 + u1) * 0.5, (y_lo + y_hi) * 0.5, n), _wsz(axis, u1 - u0, y_hi - y_lo, tn), mat, solid)

## A straight wall run along `axis` ("x": plane x=at spanning z∈[a,b]; "z": plane z=at spanning x∈[a,b]).
## openings: [{a, b, top, kind:"door"|"arch"|"window", spring?, sill?}] in run coordinates.
## sides: which faces receive skins/trims (+1 = +normal side, -1 = -normal side).
func wall_run(axis: String, at: float, a: float, b: float, y0: float, h: float, st: Dictionary, openings: Array = [], sides: Array = [1.0, -1.0], core := true, inset_a := 0.0, inset_b := 0.0) -> void:
	var t: float = float(sv(st, "thick"))
	var ops: Array = openings.duplicate()
	ops.sort_custom(func(p, q): return float(p["a"]) < float(q["a"]))
	var solid: Array = []
	var cursor: float = a
	for o in ops:
		var oa: float = float(o["a"])
		if oa > cursor:
			solid.append(Vector2(cursor, oa))
		cursor = maxf(cursor, float(o["b"]))
	if cursor < b:
		solid.append(Vector2(cursor, b))
	if core:
		var cm: String = str(sv(st, "core"))
		for s in solid:
			var seg: Vector2 = s
			_wbox(axis, at, seg.x, seg.y, y0, y0 + h, 0.0, t, cm, true)
		for o in ops:
			_opening_core(axis, at, o, y0, h, t, st)
	for side in sides:
		_wall_side(axis, at, a, b, y0, h, st, ops, solid, float(side), t, inset_a, inset_b)

func _arch_geom(o: Dictionary, y0: float) -> Dictionary:
	var oa: float = float(o["a"])
	var ob: float = float(o["b"])
	var top: float = y0 + float(o.get("top", 2.6))
	var r: float = (ob - oa) * 0.5
	var spring: float = y0 + float(o["spring"]) if o.has("spring") else top - r
	return {"uc": (oa + ob) * 0.5, "r": r, "rv": maxf(0.05, top - spring), "spring": spring, "top": top}

func _arch_pt(g: Dictionary, ang: float, off: float) -> Vector2:
	var r: float = g["r"]
	var rv: float = g["rv"]
	var p := Vector2(float(g["uc"]) + r * cos(ang), float(g["spring"]) + rv * sin(ang))
	var nrm := Vector2(cos(ang) / r, sin(ang) / rv).normalized()
	return p + nrm * off

## Curved band following an arch (for casings, soffits and spandrel skins).
func _arch_band(axis: String, at: float, g: Dictionary, off_in: float, off_out: float, n: float, tn: float, mat: String, segs := 16) -> void:
	var U := _u_vec(axis)
	var N := _n_vec(axis)
	for k in segs:
		var a0 := PI - PI * float(k) / segs
		var a1 := PI - PI * float(k + 1) / segs
		var mid_off := (off_in + off_out) * 0.5
		var p0 := _arch_pt(g, a0, mid_off)
		var p1 := _arch_pt(g, a1, mid_off)
		var chord := p1 - p0
		var am := (a0 + a1) * 0.5
		var rad := Vector2(cos(am) / float(g["r"]), sin(am) / float(g["rv"])).normalized()
		var cw := (U * chord.x + Vector3.UP * chord.y).normalized()
		var rw := (U * rad.x + Vector3.UP * rad.y).normalized()
		var mid := (p0 + p1) * 0.5
		var center := U * mid.x + Vector3.UP * mid.y + N * (at + n)
		if axis == "x":
			center = Vector3(at + n, mid.y, mid.x)
		else:
			center = Vector3(mid.x, mid.y, at + n)
		obox(center, _rh_basis(cw, rw, N), Vector3(chord.length() + 0.012, off_out - off_in, tn), mat)

func _arch_slices(g: Dictionary, oa: float, ob: float, n: int) -> Array:
	var out: Array = []
	var w := ob - oa
	var uc: float = g["uc"]
	var r: float = g["r"]
	for i in n:
		var u0 := oa + w * float(i) / n
		var u1 := oa + w * float(i + 1) / n
		var x := 0.0
		if not (u0 <= uc and u1 >= uc):
			x = minf(absf(u0 - uc), absf(u1 - uc))
		var arc: float = float(g["spring"]) + float(g["rv"]) * sqrt(maxf(0.0, 1.0 - (x / r) * (x / r)))
		out.append(Vector4(u0, u1, arc, float(g["top"])))
	return out

func _opening_core(axis: String, at: float, o: Dictionary, y0: float, h: float, t: float, st: Dictionary) -> void:
	var oa: float = float(o["a"])
	var ob: float = float(o["b"])
	var top: float = y0 + float(o.get("top", 2.3))
	var kind: String = str(o.get("kind", "door"))
	var cm: String = str(sv(st, "core"))
	var cas: String = str(sv(st, "casing"))
	if top < y0 + h - 0.004:
		_wbox(axis, at, oa, ob, top, y0 + h, 0.0, t, cm, true)
	match kind:
		"window":
			var sill: float = y0 + float(o.get("sill", 0.9))
			_wbox(axis, at, oa, ob, y0, sill, 0.0, t, cm, true)
			_window_fill(axis, at, oa, ob, sill, top, t, cas, o)
		"arch":
			var g := _arch_geom(o, y0)
			for sl in _arch_slices(g, oa, ob, 18):
				var q: Vector4 = sl
				_wbox(axis, at, q.x, q.y, q.z, q.w, 0.0, t * 0.9, cm)
			_arch_band(axis, at, g, -0.005, 0.035, 0.0, t + 0.03, cas, 18)
			_wbox(axis, at, oa, oa + 0.035, y0, float(g["spring"]), 0.0, t + 0.03, cas)
			_wbox(axis, at, ob - 0.035, ob, y0, float(g["spring"]), 0.0, t + 0.03, cas)
			_wbox(axis, at, oa, ob, y0, y0 + 0.018, 0.0, t + 0.05, str(o.get("threshold", "brass")))
		"blind":
			_wbox(axis, at, oa, ob, y0, top, 0.0, t, cm, true)
		_:
			_wbox(axis, at, oa, oa + 0.035, y0, top, 0.0, t + 0.03, cas)
			_wbox(axis, at, ob - 0.035, ob, y0, top, 0.0, t + 0.03, cas)
			_wbox(axis, at, oa, ob, top - 0.035, top, 0.0, t + 0.03, cas)
			_wbox(axis, at, oa, ob, y0, y0 + 0.018, 0.0, t + 0.05, str(o.get("threshold", "brass")))

func _window_fill(axis: String, at: float, oa: float, ob: float, sill: float, top: float, t: float, cas: String, o: Dictionary) -> void:
	var fw := 0.06
	_wbox(axis, at, oa, oa + fw, sill, top, 0.0, 0.1, cas)
	_wbox(axis, at, ob - fw, ob, sill, top, 0.0, 0.1, cas)
	_wbox(axis, at, oa, ob, top - fw, top, 0.0, 0.1, cas)
	_wbox(axis, at, oa, ob, sill, sill + fw, 0.0, 0.1, cas)
	var um := (oa + ob) * 0.5
	_wbox(axis, at, um - 0.022, um + 0.022, sill, top, 0.0, 0.07, cas)
	var tr := sill + (top - sill) * 0.64
	_wbox(axis, at, oa, ob, tr - 0.022, tr + 0.022, 0.0, 0.07, cas)
	_wbox(axis, at, oa + fw, ob - fw, sill + fw, top - fw, 0.0, 0.012, str(o.get("glass", "glass")), true)
	_wbox(axis, at, oa, oa + 0.03, sill, top, 0.0, t + 0.03, cas)
	_wbox(axis, at, ob - 0.03, ob, sill, top, 0.0, t + 0.03, cas)
	_wbox(axis, at, oa, ob, top - 0.03, top, 0.0, t + 0.03, cas)

func _wall_side(axis: String, at: float, a: float, b: float, y0: float, h: float, st: Dictionary, ops: Array, solid: Array, s: float, t: float, ia: float, ib: float) -> void:
	var face := t * 0.5
	var skin: String = str(sv(st, "skin"))
	var nk := s * (face + 0.006)
	var low: Array = []
	for sg in solid:
		var g: Vector2 = sg
		_wbox(axis, at, g.x, g.y, y0, y0 + h, nk, 0.012, skin)
		low.append(Vector3(g.x, g.y, -1.0))
	for o in ops:
		var oa: float = float(o["a"])
		var ob: float = float(o["b"])
		var top: float = y0 + float(o.get("top", 2.3))
		var kind: String = str(o.get("kind", "door"))
		if top < y0 + h - 0.004:
			_wbox(axis, at, oa, ob, top, y0 + h, nk, 0.012, skin)
		if kind == "arch":
			var g2 := _arch_geom(o, y0)
			for sl in _arch_slices(g2, oa, ob, 18):
				var q: Vector4 = sl
				_wbox(axis, at, q.x, q.y, q.z, q.w, nk + s * 0.0015, 0.012, skin)
			_arch_band(axis, at, g2, 0.0, 0.32, nk + s * 0.001, 0.012, skin, 18)
		elif kind == "window":
			var sill: float = y0 + float(o.get("sill", 0.9))
			_wbox(axis, at, oa, ob, y0, sill, nk, 0.012, skin)
			low.append(Vector3(oa, ob, sill))
		elif kind == "blind":
			_wbox(axis, at, oa, ob, y0, top, nk, 0.012, skin)
			low.append(Vector3(oa, ob, -1.0))
	var lo := a + ia
	var hi := b - ib
	var n0 := face + 0.012
	var wmat: String = str(sv(st, "wainscot"))
	var wh: float = float(sv(st, "wainscot_h"))
	var rail: String = str(sv(st, "rail"))
	var base_mat: String = str(sv(st, "base"))
	for r in low:
		var rg: Vector3 = r
		var r0 := maxf(rg.x, lo)
		var r1 := minf(rg.y, hi)
		if r1 - r0 < 0.02:
			continue
		var window_sill: float = rg.z
		if wmat != "" and (window_sill < 0.0 or window_sill >= y0 + wh - 0.01):
			_wbox(axis, at, r0, r1, y0, y0 + wh, s * (n0 + 0.012), 0.024, wmat)
			if bool(sv(st, "panels")):
				_wainscot_panels(axis, at, r0, r1, y0, wh, s * (n0 + 0.03), wmat)
			_wbox(axis, at, r0, r1, y0 + wh - 0.015, y0 + wh + 0.045, s * (n0 + 0.04), 0.056, rail)
			_wbox(axis, at, r0, r1, y0 + wh - 0.05, y0 + wh - 0.015, s * (n0 + 0.03), 0.034, rail)
		if bool(sv(st, "base_on")):
			var bn := n0 + (0.024 if wmat != "" else 0.0)
			_wbox(axis, at, r0, r1, y0, y0 + 0.16, s * (bn + 0.016), 0.032, base_mat)
			_wbox(axis, at, r0, r1, y0 + 0.16, y0 + 0.19, s * (bn + 0.012), 0.024, base_mat)
	if bool(sv(st, "crown_on")):
		var cr: String = str(sv(st, "crown"))
		_wbox(axis, at, lo, hi, y0 + h - 0.11, y0 + h, s * (n0 + 0.022), 0.044, cr)
		_wbox(axis, at, lo, hi, y0 + h - 0.045, y0 + h, s * (n0 + 0.068), 0.044, cr)
		_cove(axis, at, lo, hi, y0 + h - 0.07, s * (n0 + 0.07), s, cr)
		_wbox(axis, at, lo, hi, y0 + h - 0.165, y0 + h - 0.135, s * (n0 + 0.012), 0.024, cr)
	for o in ops:
		_opening_casing(axis, at, o, y0, s, n0, st)

func _cove(axis: String, at: float, u0: float, u1: float, yc: float, n: float, s: float, mat: String) -> void:
	if u1 - u0 < 0.02:
		return
	var node := box(_wp(axis, at, (u0 + u1) * 0.5, yc, n), _wsz(axis, u1 - u0, 0.15, 0.022), mat)
	if axis == "x":
		node.rotation.z = -s * PI * 0.25
	else:
		node.rotation.x = s * PI * 0.25

func _wainscot_panels(axis: String, at: float, r0: float, r1: float, y0: float, wh: float, n: float, mat: String) -> void:
	var length := r1 - r0
	var count := maxi(1, int(round(length / 0.85)))
	var step := length / count
	_wbox(axis, at, r0, r1, y0 + 0.19, y0 + 0.27, n, 0.016, mat)
	_wbox(axis, at, r0, r1, y0 + wh - 0.14, y0 + wh - 0.06, n, 0.016, mat)
	for i in range(count + 1):
		var u := r0 + step * i
		_wbox(axis, at, clampf(u - 0.035, r0, r1), clampf(u + 0.035, r0, r1), y0 + 0.19, y0 + wh - 0.06, n, 0.016, mat)
	# raised fields
	for i in range(count):
		var u_a := r0 + step * i + 0.09
		var u_b := r0 + step * (i + 1) - 0.09
		if u_b - u_a > 0.08:
			_wbox(axis, at, u_a, u_b, y0 + 0.34, y0 + wh - 0.21, n - signf(n) * 0.004, 0.012, mat)

func _opening_casing(axis: String, at: float, o: Dictionary, y0: float, s: float, n0: float, st: Dictionary) -> void:
	var oa: float = float(o["a"])
	var ob: float = float(o["b"])
	var top: float = y0 + float(o.get("top", 2.3))
	var kind: String = str(o.get("kind", "door"))
	if kind == "blind" or bool(o.get("no_casing", false)):
		return
	var cm: String = str(sv(st, "casing"))
	var cw := 0.1
	var nc := s * (n0 + 0.02)
	match kind:
		"arch":
			var g := _arch_geom(o, y0)
			var spring: float = g["spring"]
			_wbox(axis, at, oa - cw, oa, y0, spring, nc, 0.04, cm)
			_wbox(axis, at, ob, ob + cw, y0, spring, nc, 0.04, cm)
			_wbox(axis, at, oa - cw - 0.03, oa + 0.02, spring - 0.05, spring + 0.03, s * (n0 + 0.036), 0.072, cm)
			_wbox(axis, at, ob - 0.02, ob + cw + 0.03, spring - 0.05, spring + 0.03, s * (n0 + 0.036), 0.072, cm)
			_wbox(axis, at, oa - cw - 0.02, oa + 0.01, y0, y0 + 0.24, s * (n0 + 0.03), 0.06, cm)
			_wbox(axis, at, ob - 0.01, ob + cw + 0.02, y0, y0 + 0.24, s * (n0 + 0.03), 0.06, cm)
			_arch_band(axis, at, g, -0.01, cw, nc, 0.04, cm, 18)
			var uc: float = g["uc"]
			_wbox(axis, at, uc - 0.08, uc + 0.08, top - 0.05, top + cw + 0.07, s * (n0 + 0.036), 0.072, cm)
		"window":
			var sill: float = y0 + float(o.get("sill", 0.9))
			_wbox(axis, at, oa - cw, oa, sill - 0.02, top + cw, nc, 0.04, cm)
			_wbox(axis, at, ob, ob + cw, sill - 0.02, top + cw, nc, 0.04, cm)
			_wbox(axis, at, oa - cw - 0.02, ob + cw + 0.02, top, top + cw, nc, 0.04, cm)
			_wbox(axis, at, oa - cw - 0.05, ob + cw + 0.05, top + cw, top + cw + 0.045, s * (n0 + 0.032), 0.064, cm)
			_wbox(axis, at, oa - cw - 0.05, ob + cw + 0.05, sill - 0.035, sill + 0.01, s * (n0 + 0.06), 0.12, cm)
			_wbox(axis, at, oa - cw, ob + cw, sill - 0.16, sill - 0.035, nc, 0.03, cm)
		_:
			_wbox(axis, at, oa - cw, oa, y0, top + cw, nc, 0.04, cm)
			_wbox(axis, at, ob, ob + cw, y0, top + cw, nc, 0.04, cm)
			_wbox(axis, at, oa - cw - 0.02, ob + cw + 0.02, top, top + cw, nc, 0.04, cm)
			_wbox(axis, at, oa - cw - 0.05, ob + cw + 0.05, top + cw, top + cw + 0.05, s * (n0 + 0.034), 0.068, cm)
			_wbox(axis, at, oa - cw - 0.04, ob + cw + 0.04, top + cw + 0.05, top + cw + 0.075, s * (n0 + 0.04), 0.08, cm)
			_wbox(axis, at, oa - cw - 0.015, oa + 0.005, y0, y0 + 0.24, s * (n0 + 0.03), 0.06, cm)
			_wbox(axis, at, ob - 0.005, ob + cw + 0.015, y0, y0 + 0.24, s * (n0 + 0.03), 0.06, cm)

## Diagonal 45° chamfer filling an inside room corner (with matching base, wainscot and crown pieces).
func corner_chamfer(cx: float, cz: float, sx: float, sz: float, y0: float, h: float, st: Dictionary, c := 0.3) -> void:
	var p1 := Vector3(cx + sx * c, 0.0, cz)
	var p2 := Vector3(cx, 0.0, cz + sz * c)
	var mid := (p1 + p2) * 0.5
	var dir := (p2 - p1).normalized()
	var nrm := Vector3(sx, 0.0, sz).normalized()
	var bas := _rh_basis(dir, Vector3.UP, nrm)
	var length := c * 1.4142 + 0.02
	var tb := 0.32
	obox(mid - nrm * (tb * 0.5) + Vector3(0, y0 + h * 0.5, 0), bas, Vector3(length, h, tb), str(sv(st, "skin")))
	var wmat: String = str(sv(st, "wainscot"))
	var wh: float = float(sv(st, "wainscot_h"))
	var extra := 0.0
	if wmat != "":
		obox(mid + nrm * 0.012 + Vector3(0, y0 + wh * 0.5, 0), bas, Vector3(length, wh, 0.024), wmat)
		obox(mid + nrm * 0.04 + Vector3(0, y0 + wh + 0.015, 0), bas, Vector3(length + 0.04, 0.06, 0.056), str(sv(st, "rail")))
		extra = 0.024
	if bool(sv(st, "base_on")):
		obox(mid + nrm * (extra + 0.016) + Vector3(0, y0 + 0.08, 0), bas, Vector3(length + 0.03, 0.16, 0.032), str(sv(st, "base")))
	if bool(sv(st, "crown_on")):
		var cr: String = str(sv(st, "crown"))
		obox(mid + nrm * 0.022 + Vector3(0, y0 + h - 0.055, 0), bas, Vector3(length + 0.04, 0.11, 0.044), cr)
		obox(mid + nrm * 0.068 + Vector3(0, y0 + h - 0.022, 0), bas, Vector3(length + 0.12, 0.044, 0.044), cr)

## Arbitrary-angle moulded wall segment from 2D point a to b (for octagonal bays, diagonal thresholds, non-90° joins).
func angled_wall(a: Vector2, b: Vector2, y0: float, h: float, st: Dictionary, trim_side := 1.0, solid := true) -> void:
	var seg := b - a
	var length := seg.length()
	if length < 0.04:
		return
	var dir := Vector3(seg.x, 0.0, seg.y).normalized()
	var nrm := Vector3(-dir.z, 0.0, dir.x) * trim_side
	var bas := _rh_basis(dir, Vector3.UP, nrm)
	var mid := Vector3((a.x + b.x) * 0.5, 0.0, (a.y + b.y) * 0.5)
	var t: float = float(sv(st, "thick"))
	var half_t := t * 0.5
	obox(mid + Vector3(0, y0 + h * 0.5, 0), bas, Vector3(length + 0.04, h, t), str(sv(st, "skin")))
	if solid:
		var yaw := atan2(-dir.z, dir.x)
		collision(mid + Vector3(0, y0 + h * 0.5, 0), Vector3(length + 0.04, h, t), Vector3(0.0, yaw, 0.0))
	var wmat: String = str(sv(st, "wainscot"))
	var wh: float = float(sv(st, "wainscot_h"))
	var extra := 0.0
	if wmat != "":
		obox(mid + nrm * (half_t + 0.012) + Vector3(0, y0 + wh * 0.5, 0), bas, Vector3(length + 0.02, wh, 0.024), wmat)
		obox(mid + nrm * (half_t + 0.04) + Vector3(0, y0 + wh + 0.015, 0), bas, Vector3(length + 0.04, 0.06, 0.056), str(sv(st, "rail")))
		extra = 0.024
	if bool(sv(st, "base_on")):
		obox(mid + nrm * (half_t + extra + 0.016) + Vector3(0, y0 + 0.08, 0), bas, Vector3(length + 0.03, 0.16, 0.032), str(sv(st, "base")))
	if bool(sv(st, "crown_on")):
		var cr: String = str(sv(st, "crown"))
		obox(mid + nrm * (half_t + 0.022) + Vector3(0, y0 + h - 0.055, 0), bas, Vector3(length + 0.04, 0.11, 0.044), cr)
		obox(mid + nrm * (half_t + 0.068) + Vector3(0, y0 + h - 0.022, 0), bas, Vector3(length + 0.10, 0.044, 0.044), cr)

## Continuous 45° angled ceiling haunch running along a wall (breaks flat box tunnel / room ceilings).
func ceiling_haunch(axis: String, at: float, a: float, b: float, y_top: float, side: float, drop := 0.52, mat := "dark_concrete") -> void:
	var length := b - a
	if length < 0.05:
		return
	var diag := drop * 1.4142 + 0.06
	var center := _wp(axis, at, (a + b) * 0.5, y_top - drop * 0.5, side * (0.1 + drop * 0.5))
	var node := box(center, _wsz(axis, length, diag, 0.14), mat)
	if axis == "x":
		node.rotation.z = side * PI * 0.25
	else:
		node.rotation.x = -side * PI * 0.25

## Complete room: four moulded walls (with openings), chamfered corners, floor and a ceiling style.
## ops keys: "n" (z=z1), "s" (z=z2), "w" (x=x1), "e" (x=x2).
## opts: chamfer, skip[], trim_only[], ceiling ("flat"|"coffered"|"beams"|"tray"|"barrel"|"gable"), rise,
##       floor(bool), ext{side: material}, vault_ends[]
func room_shell(x1: float, x2: float, z1: float, z2: float, y0: float, h: float, st: Dictionary, ops := {}, opts := {}) -> void:
	var t: float = float(sv(st, "thick"))
	var face := t * 0.5
	var c: float = float(opts.get("chamfer", 0.3))
	var skip: Array = opts.get("skip", [])
	var trim_only: Array = opts.get("trim_only", [])
	var ins := face + c if c > 0.0 else face
	var sides := {
		"n": ["z", z1, x1, x2, 1.0],
		"s": ["z", z2, x1, x2, -1.0],
		"w": ["x", x1, z1, z2, 1.0],
		"e": ["x", x2, z1, z2, -1.0],
	}
	var ext: Dictionary = opts.get("ext", {})
	for k in sides:
		if k in skip:
			continue
		var d: Array = sides[k]
		var side_ops: Array = ops.get(k, [])
		wall_run(str(d[0]), float(d[1]), float(d[2]), float(d[3]), y0, h, st, side_ops, [float(d[4])], not (k in trim_only), ins, ins)
		if ext.has(k):
			var est := {"skin": str(ext[k]), "base_on": false, "crown_on": false, "casing": str(opts.get("ext_casing", "cement")), "thick": t}
			wall_run(str(d[0]), float(d[1]), float(d[2]) - face, float(d[3]) + face, y0, h + float(opts.get("ext_extra_h", 0.0)), est, side_ops, [-float(d[4])], false)
	if c > 0.0:
		corner_chamfer(x1 + face, z1 + face, 1.0, 1.0, y0, h, st, c)
		corner_chamfer(x2 - face, z1 + face, -1.0, 1.0, y0, h, st, c)
		corner_chamfer(x1 + face, z2 - face, 1.0, -1.0, y0, h, st, c)
		corner_chamfer(x2 - face, z2 - face, -1.0, -1.0, y0, h, st, c)
	if bool(opts.get("floor", true)):
		floor_slab(x1, x2, z1, z2, y0, str(sv(st, "floor")))
	_ceiling(x1 + face, x2 - face, z1 + face, z2 - face, y0 + h, st, opts)

func _ceiling(ix1: float, ix2: float, iz1: float, iz2: float, ytop: float, st: Dictionary, opts: Dictionary) -> void:
	var kind: String = str(opts.get("ceiling", "flat"))
	var cmat: String = str(sv(st, "ceiling"))
	var bmat: String = str(sv(st, "beam"))
	var w := ix2 - ix1
	var d := iz2 - iz1
	var cx := (ix1 + ix2) * 0.5
	var cz := (iz1 + iz2) * 0.5
	match kind:
		"none":
			pass
		"coffered":
			box(Vector3(cx, ytop + 0.1, cz), Vector3(w + 0.3, 0.2, d + 0.3), cmat)
			var nx := maxi(2, int(round(w / 1.25)))
			var nz := maxi(2, int(round(d / 1.25)))
			for i in range(1, nx):
				var x := ix1 + w * float(i) / nx
				box(Vector3(x, ytop - 0.11, cz), Vector3(0.15, 0.22, d), bmat)
				box(Vector3(x, ytop - 0.215, cz), Vector3(0.21, 0.03, d), bmat)
			for j in range(1, nz):
				var z := iz1 + d * float(j) / nz
				box(Vector3(cx, ytop - 0.11, z), Vector3(w, 0.22, 0.15), bmat)
				box(Vector3(cx, ytop - 0.215, z), Vector3(w, 0.03, 0.21), bmat)
			for i in range(nx):
				for j in range(nz):
					var px := ix1 + w * (float(i) + 0.5) / nx
					var pz := iz1 + d * (float(j) + 0.5) / nz
					box(Vector3(px, ytop - 0.02, pz), Vector3(w / nx - 0.42, 0.03, d / nz - 0.42), bmat)
			for i in range(1, nx):
				for j in range(1, nz):
					cylinder(Vector3(ix1 + w * float(i) / nx, ytop - 0.235, iz1 + d * float(j) / nz), 0.07, 0.03, "gilded", null, 10)
		"beams":
			box(Vector3(cx, ytop + 0.1, cz), Vector3(w + 0.3, 0.2, d + 0.3), cmat)
			var along_x := w <= d
			var span := w if along_x else d
			var length := d if along_x else w
			var count := maxi(2, int(round(length / 1.15)))
			for i in range(count + 1):
				var l := -length * 0.5 + length * float(i) / count
				l = clampf(l, -length * 0.5 + 0.1, length * 0.5 - 0.1)
				if along_x:
					box(Vector3(cx, ytop - 0.13, cz + l), Vector3(span, 0.26, 0.16), bmat)
					for sx in [-1.0, 1.0]:
						box(Vector3(cx + sx * (span * 0.5 - 0.1), ytop - 0.34, cz + l), Vector3(0.2, 0.18, 0.2), bmat)
				else:
					box(Vector3(cx + l, ytop - 0.13, cz), Vector3(0.16, 0.26, span), bmat)
					for sz in [-1.0, 1.0]:
						box(Vector3(cx + l, ytop - 0.34, cz + sz * (span * 0.5 - 0.1)), Vector3(0.2, 0.18, 0.2), bmat)
		"tray":
			var bw := minf(0.62, minf(w, d) * 0.2)
			var drop := 0.24
			var raise := 0.28
			for zz in [iz1 + bw * 0.5, iz2 - bw * 0.5]:
				box(Vector3(cx, ytop + (raise - drop) * 0.5, zz), Vector3(w + 0.2, drop + raise, bw), cmat)
			for xx in [ix1 + bw * 0.5, ix2 - bw * 0.5]:
				box(Vector3(xx, ytop + (raise - drop) * 0.5, cz), Vector3(bw, drop + raise, d - 2.0 * bw + 0.02), cmat)
			box(Vector3(cx, ytop + raise + 0.1, cz), Vector3(w - 2.0 * bw + 0.1, 0.2, d - 2.0 * bw + 0.1), cmat)
			var tr: String = str(sv(st, "crown"))
			for zz in [iz1 + bw, iz2 - bw]:
				box(Vector3(cx, ytop - drop - 0.015, zz), Vector3(w - 2.0 * bw + 0.06, 0.03, 0.06), tr)
				box(Vector3(cx, ytop + raise - 0.04, zz + (0.03 if zz < cz else -0.03)), Vector3(w - 2.0 * bw, 0.08, 0.05), tr)
			for xx in [ix1 + bw, ix2 - bw]:
				box(Vector3(xx, ytop - drop - 0.015, cz), Vector3(0.06, 0.03, d - 2.0 * bw + 0.06), tr)
				box(Vector3(xx + (0.03 if xx < cx else -0.03), ytop + raise - 0.04, cz), Vector3(0.05, 0.08, d - 2.0 * bw), tr)
			if opts.has("tray_glow"):
				for zz in [iz1 + bw + 0.06, iz2 - bw - 0.06]:
					box(Vector3(cx, ytop + raise - 0.1, zz), Vector3(w - 2.0 * bw - 0.1, 0.02, 0.03), str(opts["tray_glow"]))
		"barrel":
			_barrel_vault(ix1, ix2, iz1, iz2, ytop, cmat, bmat, opts, str(sv(st, "skin")))
		"gable":
			_gable_ceiling(ix1, ix2, iz1, iz2, ytop, float(opts.get("rise", 1.0)), cmat, bmat, str(sv(st, "skin")))
		_:
			box(Vector3(cx, ytop + 0.1, cz), Vector3(w + 0.3, 0.2, d + 0.3), cmat)

func _barrel_vault(ix1: float, ix2: float, iz1: float, iz2: float, ytop: float, cmat: String, bmat: String, opts: Dictionary, skin: String) -> void:
	var along_z := (iz2 - iz1) >= (ix2 - ix1)
	var span := (ix2 - ix1) if along_z else (iz2 - iz1)
	var length := (iz2 - iz1) if along_z else (ix2 - ix1)
	var r := span * 0.5
	var cx := (ix1 + ix2) * 0.5
	var cz := (iz1 + iz2) * 0.5
	var segs := 16
	var axis_v := Vector3(0, 0, 1) if along_z else Vector3(1, 0, 0)
	var cross_v := Vector3(1, 0, 0) if along_z else Vector3(0, 0, 1)
	for k in segs:
		var a0 := PI * float(k) / segs
		var a1 := PI * float(k + 1) / segs
		var p0 := Vector2(r * cos(a0), r * sin(a0))
		var p1 := Vector2(r * cos(a1), r * sin(a1))
		var am := (a0 + a1) * 0.5
		var radial := Vector2(cos(am), sin(am))
		var chord := p1 - p0
		var mid := (p0 + p1) * 0.5 + radial * 0.06
		var cw := (cross_v * chord.x + Vector3.UP * chord.y).normalized()
		var rw := (cross_v * radial.x + Vector3.UP * radial.y).normalized()
		var center := Vector3(cx, ytop, cz) + cross_v * mid.x + Vector3.UP * mid.y
		obox(center, _rh_basis(cw, rw, axis_v), Vector3(chord.length() + 0.015, 0.12, length + 0.3), cmat)
	var rib_count := maxi(2, int(round(length / 1.7)))
	var rib_list: Array = opts.get("vault_ribs", [])
	if rib_list.is_empty():
		for i in range(rib_count + 1):
			rib_list.append(-length * 0.5 + 0.12 + (length - 0.24) * float(i) / rib_count)
	for l in rib_list:
		var lf: float = float(l)
		for k in segs:
			var a0 := PI * float(k) / segs
			var a1 := PI * float(k + 1) / segs
			var rr := r - 0.05
			var p0 := Vector2(rr * cos(a0), rr * sin(a0))
			var p1 := Vector2(rr * cos(a1), rr * sin(a1))
			var am := (a0 + a1) * 0.5
			var radial := Vector2(cos(am), sin(am))
			var chord := p1 - p0
			var mid := (p0 + p1) * 0.5
			var cw := (cross_v * chord.x + Vector3.UP * chord.y).normalized()
			var rw := (cross_v * radial.x + Vector3.UP * radial.y).normalized()
			var center := Vector3(cx, ytop, cz) + cross_v * mid.x + Vector3.UP * mid.y + axis_v * lf
			obox(center, _rh_basis(cw, rw, axis_v), Vector3(chord.length() + 0.02, 0.11, 0.14), bmat)
	# springing ledges along both long walls
	for sgn in [-1.0, 1.0]:
		box(Vector3(cx, ytop + 0.02, cz) + cross_v * (sgn * (r - 0.03)), Vector3(0.07, 0.06, length) if along_z else Vector3(length, 0.06, 0.07), bmat)
	var ends: Array = opts.get("vault_ends", [-1.0, 1.0])
	for e in ends:
		var ef: float = float(e)
		var plane := axis_v * (ef * (length * 0.5 + 0.1))
		var n := 16
		for i in n:
			var x0 := -r + span * float(i) / n
			var x1 := -r + span * float(i + 1) / n
			var xi := 0.0 if (x0 <= 0.0 and x1 >= 0.0) else minf(absf(x0), absf(x1))
			var hh := sqrt(maxf(0.0, r * r - xi * xi)) + 0.05
			var center := Vector3(cx, ytop + hh * 0.5, cz) + cross_v * ((x0 + x1) * 0.5) + plane
			var size := Vector3(x1 - x0 + 0.01, hh, 0.2) if along_z else Vector3(0.2, hh, x1 - x0 + 0.01)
			box(center, size, skin)

func _gable_ceiling(ix1: float, ix2: float, iz1: float, iz2: float, ytop: float, rise: float, cmat: String, bmat: String, skin: String) -> void:
	var along_z := (iz2 - iz1) >= (ix2 - ix1)
	var span := (ix2 - ix1) if along_z else (iz2 - iz1)
	var length := (iz2 - iz1) if along_z else (ix2 - ix1)
	var hs := span * 0.5
	var ang := atan2(rise, hs)
	var slope := sqrt(hs * hs + rise * rise)
	var cx := (ix1 + ix2) * 0.5
	var cz := (iz1 + iz2) * 0.5
	for sgn in [-1.0, 1.0]:
		var off := Vector2(-sgn * sin(ang), cos(ang)) * 0.06
		var c2 := Vector2(sgn * hs * 0.5, rise * 0.5) + off
		if along_z:
			var n := box(Vector3(cx + c2.x, ytop + c2.y, cz), Vector3(slope + 0.12, 0.12, length + 0.3), cmat)
			n.rotation.z = -sgn * ang
		else:
			var n2 := box(Vector3(cx, ytop + c2.y, cz + c2.x), Vector3(length + 0.3, 0.12, slope + 0.12), cmat)
			n2.rotation.x = sgn * ang
	var rafters := maxi(2, int(round(length / 0.9)))
	for i in range(rafters + 1):
		var l := -length * 0.5 + 0.08 + (length - 0.16) * float(i) / rafters
		for sgn in [-1.0, 1.0]:
			var a3: Vector3
			var b3: Vector3
			if along_z:
				a3 = Vector3(cx + sgn * hs, ytop - 0.04, cz + l)
				b3 = Vector3(cx, ytop + rise - 0.04, cz + l)
			else:
				a3 = Vector3(cx, ytop - 0.04, cz + sgn * hs + 0.0)
				a3 = Vector3(cx + l, ytop - 0.04, cz + sgn * hs)
				b3 = Vector3(cx + l, ytop + rise - 0.04, cz)
			rod(a3, b3, 0.1, bmat)
		var tie_y := ytop + rise * 0.45
		var tie_half := hs * 0.55
		if along_z:
			rod(Vector3(cx - tie_half, tie_y, cz + l), Vector3(cx + tie_half, tie_y, cz + l), 0.09, bmat)
		else:
			rod(Vector3(cx + l, tie_y, cz - tie_half), Vector3(cx + l, tie_y, cz + tie_half), 0.09, bmat)
	if along_z:
		box(Vector3(cx, ytop + rise - 0.02, cz), Vector3(0.16, 0.2, length), bmat)
		for zz in [iz1 - 0.1, iz2 + 0.1]:
			prism(Vector3(cx, ytop + rise * 0.5 + 0.06, zz), Vector3(span + 0.2, rise + 0.12, 0.2), skin)
	else:
		box(Vector3(cx, ytop + rise - 0.02, cz), Vector3(length, 0.2, 0.16), bmat)
		for xx in [ix1 - 0.1, ix2 + 0.1]:
			prism(Vector3(xx, ytop + rise * 0.5 + 0.06, cz), Vector3(span + 0.2, rise + 0.12, 0.2), skin, PI * 0.5)

# ---------------------------------------------------------------- exterior

## Pitched roof with overhang, fascia, gutters, ridge cap and filled gable ends.
func gable_roof(x1: float, x2: float, z1: float, z2: float, y_eave: float, rise: float, ridge_axis: String, mat: String, ov := 0.45, gable_mat := "", trim := "trim", ground := 0.0, ribs := false, downspouts := true) -> void:
	var along_z := ridge_axis == "z"
	var span := (x2 - x1) if along_z else (z2 - z1)
	var length := (z2 - z1) if along_z else (x2 - x1)
	var hs := span * 0.5
	var ang := atan2(rise, hs)
	var cx := (x1 + x2) * 0.5
	var cz := (z1 + z2) * 0.5
	var slope_len := (hs + ov) / cos(ang)
	var tilt := tan(ang)
	for sgn: float in [-1.0, 1.0]:
		var eave := Vector2(sgn * (hs + ov), y_eave - ov * tilt)
		var ridge := Vector2(0.0, y_eave + rise)
		var mid := (eave + ridge) * 0.5 + Vector2(-sgn * sin(ang), cos(ang)) * 0.07
		var node: MeshInstance3D
		if along_z:
			node = box(Vector3(cx + mid.x, mid.y, cz), Vector3(slope_len + 0.06, 0.14, length + ov * 2.0), mat)
			node.rotation.z = -sgn * ang
			box(Vector3(cx + eave.x + sgn * 0.02, eave.y - 0.08, cz), Vector3(0.05, 0.24, length + ov * 2.0), trim)
			if downspouts:
				tube(Vector3(cx + eave.x + sgn * 0.08, eave.y - 0.06, cz - length * 0.5 - ov), Vector3(cx + eave.x + sgn * 0.08, eave.y - 0.06, cz + length * 0.5 + ov), 0.06, 0.06, "steel", null, 8)
				for zz in [z1 - 0.05, z2 + 0.05]:
					tube(Vector3(cx + eave.x + sgn * 0.08, eave.y - 0.06, zz), Vector3(cx + eave.x + sgn * 0.08, ground, zz), 0.045, 0.045, "steel", null, 8)
			if ribs:
				var nr := int(length / 0.32)
				for i in range(nr + 1):
					var zr := cz - length * 0.5 - ov + (length + 2.0 * ov) * float(i) / nr
					var rn := box(Vector3(cx + mid.x, mid.y + 0.08 * cos(ang), zr), Vector3(slope_len, 0.03, 0.035), mat)
					rn.rotation.z = -sgn * ang
		else:
			node = box(Vector3(cx, mid.y, cz + mid.x), Vector3(length + ov * 2.0, 0.14, slope_len + 0.06), mat)
			node.rotation.x = sgn * ang
			box(Vector3(cx, eave.y - 0.08, cz + eave.x + sgn * 0.02), Vector3(length + ov * 2.0, 0.24, 0.05), trim)
			if downspouts:
				tube(Vector3(cx - length * 0.5 - ov, eave.y - 0.06, cz + eave.x + sgn * 0.08), Vector3(cx + length * 0.5 + ov, eave.y - 0.06, cz + eave.x + sgn * 0.08), 0.06, 0.06, "steel", null, 8)
				for xx in [x1 - 0.05, x2 + 0.05]:
					tube(Vector3(xx, eave.y - 0.06, cz + eave.x + sgn * 0.08), Vector3(xx, ground, cz + eave.x + sgn * 0.08), 0.045, 0.045, "steel", null, 8)
			if ribs:
				var nr2 := int(length / 0.32)
				for i in range(nr2 + 1):
					var xr := cx - length * 0.5 - ov + (length + 2.0 * ov) * float(i) / nr2
					var rn2 := box(Vector3(xr, mid.y + 0.08 * cos(ang), cz + mid.x), Vector3(0.035, 0.03, slope_len), mat)
					rn2.rotation.x = sgn * ang
	# ridge cap
	if along_z:
		box(Vector3(cx, y_eave + rise + 0.12, cz), Vector3(0.3, 0.09, length + ov * 2.0), "coal")
	else:
		box(Vector3(cx, y_eave + rise + 0.12, cz), Vector3(length + ov * 2.0, 0.09, 0.3), "coal")
	# gable ends & barge boards
	for e: float in [-1.0, 1.0]:
		var end_pos: float = (cz + e * length * 0.5) if along_z else (cx + e * length * 0.5)
		if gable_mat != "":
			if along_z:
				prism(Vector3(cx, y_eave + rise * 0.5, end_pos - e * 0.1), Vector3(span, rise, 0.2), gable_mat)
			else:
				prism(Vector3(end_pos - e * 0.1, y_eave + rise * 0.5, cz), Vector3(span, rise, 0.2), gable_mat, PI * 0.5)
		var barge: float = end_pos + e * ov
		for sgn: float in [-1.0, 1.0]:
			var a3: Vector3
			var b3: Vector3
			if along_z:
				a3 = Vector3(cx + sgn * (hs + ov), y_eave - ov * tilt - 0.06, barge)
				b3 = Vector3(cx, y_eave + rise - 0.06, barge)
			else:
				a3 = Vector3(barge, y_eave - ov * tilt - 0.06, cz + sgn * (hs + ov))
				b3 = Vector3(barge, y_eave + rise - 0.06, cz)
			rod(a3, b3, 0.1, trim)

## Single-pitch roof: high edge on the `high_side` ("w","e","n","s").
func shed_roof(x1: float, x2: float, z1: float, z2: float, y_low: float, y_high: float, high_side: String, mat: String, ov := 0.35, trim := "trim", ribs := false) -> void:
	var along_z := high_side in ["w", "e"]
	var span := (x2 - x1) if along_z else (z2 - z1)
	var length := (z2 - z1) if along_z else (x2 - x1)
	var ang := atan2(y_high - y_low, span)
	var slope_len := (span + 2.0 * ov) / cos(ang)
	var cx := (x1 + x2) * 0.5
	var cz := (z1 + z2) * 0.5
	var ym := (y_low + y_high) * 0.5 + 0.07
	var dir := 1.0 if high_side in ["w", "n"] else -1.0
	var node: MeshInstance3D
	if along_z:
		node = box(Vector3(cx, ym, cz), Vector3(slope_len, 0.12, length + 2.0 * ov), mat)
		node.rotation.z = -ang if high_side == "w" else ang
		var low_x := x2 + ov if high_side == "w" else x1 - ov
		var y_l := y_low - ov * tan(ang)
		box(Vector3(low_x, y_l - 0.1, cz), Vector3(0.05, 0.24, length + 2.0 * ov), trim)
		tube(Vector3(low_x + (0.07 if high_side == "w" else -0.07), y_l - 0.08, cz - length * 0.5 - ov), Vector3(low_x + (0.07 if high_side == "w" else -0.07), y_l - 0.08, cz + length * 0.5 + ov), 0.06, 0.06, "steel", null, 8)
		if ribs:
			var nr := int((length + 2.0 * ov) / 0.3)
			for i in range(nr + 1):
				var rz := cz - length * 0.5 - ov + (length + 2.0 * ov) * float(i) / nr
				var rb := box(Vector3(cx, ym + 0.07, rz), Vector3(slope_len, 0.03, 0.035), mat)
				rb.rotation.z = node.rotation.z
	else:
		node = box(Vector3(cx, ym, cz), Vector3(length + 2.0 * ov, 0.12, slope_len), mat)
		node.rotation.x = ang if high_side == "n" else -ang
		var low_z := z2 + ov if high_side == "n" else z1 - ov
		var y_l2 := y_low - ov * tan(ang)
		box(Vector3(cx, y_l2 - 0.1, low_z), Vector3(length + 2.0 * ov, 0.24, 0.05), trim)
		tube(Vector3(cx - length * 0.5 - ov, y_l2 - 0.08, low_z + (0.07 if high_side == "n" else -0.07)), Vector3(cx + length * 0.5 + ov, y_l2 - 0.08, low_z + (0.07 if high_side == "n" else -0.07)), 0.06, 0.06, "steel", null, 8)
		if ribs:
			var nr2 := int((length + 2.0 * ov) / 0.3)
			for i in range(nr2 + 1):
				var rx := cx - length * 0.5 - ov + (length + 2.0 * ov) * float(i) / nr2
				var rb2 := box(Vector3(rx, ym + 0.07, cz), Vector3(0.035, 0.03, slope_len), mat)
				rb2.rotation.x = node.rotation.x

## Horizontal band on an exterior face (plinths, string courses, cornices).
func facade_band(axis: String, at: float, a: float, b: float, y_lo: float, y_hi: float, side: float, proud: float, mat: String) -> void:
	_wbox(axis, at, a, b, y_lo, y_hi, side * (0.1 + proud * 0.5), proud, mat)

## Plinth, cornice and string course on one exterior face.
func facade_dressing(axis: String, at: float, a: float, b: float, y0: float, h: float, side: float, plinth := "cement", cornice := "cement", string_course := true) -> void:
	facade_band(axis, at, a - 0.06, b + 0.06, y0, y0 + 0.5, side, 0.07, plinth)
	facade_band(axis, at, a - 0.07, b + 0.07, y0 + 0.5, y0 + 0.56, side, 0.09, plinth)
	facade_band(axis, at, a - 0.08, b + 0.08, y0 + h - 0.26, y0 + h - 0.12, side, 0.09, cornice)
	facade_band(axis, at, a - 0.12, b + 0.12, y0 + h - 0.12, y0 + h, side, 0.18, cornice)
	if string_course and h > 3.0:
		facade_band(axis, at, a - 0.05, b + 0.05, y0 + 2.9, y0 + 2.98, side, 0.06, cornice)

## Alternating corner stones on an external corner.
func quoins(x: float, z: float, y0: float, h: float, sx: float, sz: float, mat := "cement") -> void:
	var count := int(h / 0.34)
	for i in count:
		var y := y0 + 0.17 + i * 0.34
		var long_x := i % 2 == 0
		var lx := 0.46 if long_x else 0.28
		var lz := 0.28 if long_x else 0.46
		box(Vector3(x + sx * (lx * 0.5 - 0.02), y, z + sz * 0.13), Vector3(lx, 0.3, 0.05), mat)
		box(Vector3(x + sx * 0.13, y, z + sz * (lz * 0.5 - 0.02)), Vector3(0.05, 0.3, lz), mat)

## Decorative window applied to an exterior face (frame, sill, lintel, glass and optional lit backing).
func facade_window(axis: String, at: float, u: float, y: float, width: float, height: float, side: float, lit := false, frame := "cement") -> void:
	var n := side * 0.112
	var a := u - width * 0.5
	var b := u + width * 0.5
	_wbox(axis, at, a, b, y, y + height, n + side * 0.004, 0.008, "window" if lit else "glass")
	_wbox(axis, at, a - 0.07, a, y - 0.02, y + height + 0.02, n + side * 0.03, 0.06, frame)
	_wbox(axis, at, b, b + 0.07, y - 0.02, y + height + 0.02, n + side * 0.03, 0.06, frame)
	_wbox(axis, at, a - 0.12, b + 0.12, y + height, y + height + 0.14, n + side * 0.04, 0.08, frame)
	_wbox(axis, at, a - 0.1, b + 0.1, y - 0.09, y - 0.02, n + side * 0.07, 0.14, frame)
	_wbox(axis, at, u - 0.02, u + 0.02, y, y + height, n + side * 0.015, 0.03, "coal")
	_wbox(axis, at, a, b, y + height * 0.62 - 0.02, y + height * 0.62 + 0.02, n + side * 0.015, 0.03, "coal")

# ---------------------------------------------------------------- doors

## Door leaf hinged at `hinge`; local +X runs from the hinge towards the latch along `along`.
## style: "panel" (four raised panels), "steel" (industrial with push bar), "plank" (boarded).
func hinged_door(hinge: Vector3, width: float, height: float, along: Vector3, style := "panel", mat := "mahogany", hardware := "brass") -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	add_child(body)
	body.position = hinge
	body.rotation.y = atan2(-along.z, along.x)
	var m := obj_mat(mat)
	var hw := obj_mat(hardware)
	var th := 0.05
	collision(Vector3(width * 0.5, height * 0.5, 0.0), Vector3(width, height, 0.1), Vector3.ZERO, body)
	match style:
		"steel":
			box(Vector3(width * 0.5, height * 0.5, 0.0), Vector3(width, height, th), m, false, body)
			for sgn: float in [-1.0, 1.0]:
				var z: float = sgn * (th * 0.5 + 0.006)
				box(Vector3(0.05, height * 0.5, z), Vector3(0.06, height, 0.012), m, false, body)
				box(Vector3(width - 0.05, height * 0.5, z), Vector3(0.06, height, 0.012), m, false, body)
				box(Vector3(width * 0.5, height - 0.05, z), Vector3(width, 0.06, 0.012), m, false, body)
				box(Vector3(width * 0.5, 0.16, z), Vector3(width - 0.12, 0.26, 0.01), hw, false, body)
				box(Vector3(width * 0.5, 1.62, z), Vector3(0.3, 0.68, 0.014), obj_mat("coal"), false, body)
			box(Vector3(width * 0.5, 1.62, 0.0), Vector3(0.22, 0.58, th + 0.02), "glass", false, body)
			for sgn2: float in [-1.0, 1.0]:
				var zz: float = sgn2 * 0.075
				rod(Vector3(0.14, 1.02, zz), Vector3(width - 0.14, 1.02, zz), 0.035, obj_mat("chrome"), body)
				box(Vector3(0.14, 1.02, sgn2 * 0.05), Vector3(0.05, 0.1, 0.05), obj_mat("chrome"), false, body)
				box(Vector3(width - 0.14, 1.02, sgn2 * 0.05), Vector3(0.05, 0.1, 0.05), obj_mat("chrome"), false, body)
			for y in [0.3, height * 0.5, height - 0.3]:
				cylinder(Vector3(0.0, y, 0.0), 0.02, 0.16, hw, body, 8)
		"plank":
			var count := int(width / 0.16)
			for i in count:
				var x := (float(i) + 0.5) * width / count
				box(Vector3(x, height * 0.5, 0.0), Vector3(width / count - 0.01, height, th), m, false, body)
			for y in [0.35, height - 0.35]:
				box(Vector3(width * 0.5, y, -th * 0.5 - 0.015), Vector3(width - 0.04, 0.12, 0.03), m, false, body)
			for y in [0.4, height - 0.4]:
				box(Vector3(width * 0.32, y, th * 0.5 + 0.005), Vector3(width * 0.6, 0.04, 0.012), hw, false, body)
		_:
			box(Vector3(width * 0.5, height * 0.5, 0.0), Vector3(width, height, th * 0.7), m, false, body)
			for sgn: float in [-1.0, 1.0]:
				var z: float = sgn * th * 0.42
				box(Vector3(0.055, height * 0.5, z), Vector3(0.11, height, 0.02), m, false, body)
				box(Vector3(width - 0.055, height * 0.5, z), Vector3(0.11, height, 0.02), m, false, body)
				box(Vector3(width * 0.5, height - 0.06, z), Vector3(width, 0.12, 0.02), m, false, body)
				box(Vector3(width * 0.5, 1.0, z), Vector3(width, 0.14, 0.02), m, false, body)
				box(Vector3(width * 0.5, 0.11, z), Vector3(width, 0.22, 0.02), m, false, body)
				box(Vector3(width * 0.5, (height - 0.12 + 1.07) * 0.5, z), Vector3(0.09, height - 1.19, 0.02), m, false, body)
				box(Vector3(width * 0.5, (0.22 + 0.93) * 0.5, z), Vector3(0.09, 0.71, 0.02), m, false, body)
				var pw := (width - 0.31) * 0.5
				for px in [0.11 + pw * 0.5, width - 0.11 - pw * 0.5]:
					box(Vector3(px, (height - 0.12 + 1.07) * 0.5, z + sgn * 0.004), Vector3(pw - 0.07, height - 1.33, 0.016), m, false, body)
					box(Vector3(px, (0.22 + 0.93) * 0.5, z + sgn * 0.004), Vector3(pw - 0.07, 0.57, 0.016), m, false, body)
				oval(Vector3(width - 0.08, 1.0, sgn * 0.065), Vector3(0.055, 0.055, 0.045), hw, body, 10)
				var rose := cylinder(Vector3(width - 0.08, 1.0, sgn * 0.036), 0.032, 0.012, hw, body, 10)
				rose.rotation.x = PI * 0.5
				box(Vector3(width - 0.08, 0.9, sgn * 0.033), Vector3(0.03, 0.07, 0.006), hw, false, body)
			for y in [0.25, 1.05, height - 0.25]:
				cylinder(Vector3(0.0, y, 0.0), 0.016, 0.12, hw, body, 8)
	return body

## Small number plaque next to/above a door.
func door_plaque(p: Vector3, rot_y: float, lit := false) -> void:
	var r := Node3D.new()
	add_child(r)
	r.position = p
	r.rotation.y = rot_y
	box(Vector3.ZERO, Vector3(0.16, 0.09, 0.012), "gilded", false, r)
	box(Vector3(0, 0, 0.007), Vector3(0.12, 0.05, 0.004), "neon_amber" if lit else "coal", false, r)

# ---------------------------------------------------------------- stairs & fences

func stairs(a: Vector3, b: Vector3, width: float, material: String, railing := true, rail_mat := "rust_iron", nosing := "coal") -> void:
	var flat_dir := Vector3(b.x - a.x, 0.0, b.z - a.z).normalized()
	var run := Vector2(b.x - a.x, b.z - a.z).length()
	var side := flat_dir.cross(Vector3.UP).normalized()
	var rise := b.y - a.y
	var count := maxi(2, ceili(absf(rise) / 0.19))
	var step_run := run / count
	var along_x := absf(flat_dir.x) > 0.5
	for i in range(count):
		var fraction := (i + 0.5) / count
		var center := a.lerp(b, fraction)
		var top := a.y + (i + 1.0) * rise / count
		var riser_h := rise / count
		box(Vector3(center.x, top - 0.03, center.z), Vector3(step_run + 0.03, 0.06, width) if along_x else Vector3(width, 0.06, step_run + 0.03), material)
		var rc := Vector3(center.x, top - riser_h * 0.5, center.z) - flat_dir * (step_run * 0.5 - 0.02)
		box(rc, Vector3(0.025, riser_h, width - 0.03) if along_x else Vector3(width - 0.03, riser_h, 0.025), material)
		var nc := Vector3(center.x, top - 0.016, center.z) - flat_dir * (step_run * 0.5 + 0.008)
		box(nc, Vector3(0.045, 0.032, width) if along_x else Vector3(width, 0.032, 0.045), nosing)
	var slope := (b - a)
	var slope_len := slope.length()
	var s_dir := slope.normalized()
	var up_perp := (Vector3.UP - s_dir * s_dir.dot(Vector3.UP)).normalized()
	var bas := _rh_basis(s_dir, up_perp, side)
	var mid := (a + b) * 0.5
	for sgn in [-1.0, 1.0]:
		obox(mid + side * (sgn * (width * 0.5 + 0.03)) - up_perp * 0.02, bas, Vector3(slope_len + 0.34, 0.34, 0.05), material)
	obox(mid - up_perp * 0.17, bas, Vector3(slope_len, 0.04, width), material)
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
			var offset: Vector3 = side * (width * 0.5 - 0.05) * signum
			rod(a + offset + Vector3.UP * 0.94, b + offset + Vector3.UP * 0.94, 0.06, rail_mat)
			rod(a + offset + Vector3.UP * 0.98, b + offset + Vector3.UP * 0.98, 0.035, rail_mat)
			for i in range(count):
				var f := (i + 0.5) / count
				var top := a.y + (i + 1.0) * rise / count
				var p := a.lerp(b, f) + offset
				tube(Vector3(p.x, top, p.z), Vector3(p.x, p.y + 0.94, p.z), 0.014, 0.014, rail_mat, null, 6)
			for end in [a, b]:
				var ep: Vector3 = end + offset
				box(ep + Vector3.UP * 0.55, Vector3(0.11, 1.1, 0.11), rail_mat)
				box(ep + Vector3.UP * 1.12, Vector3(0.15, 0.05, 0.15), rail_mat)
				oval(ep + Vector3.UP * 1.19, Vector3(0.09, 0.1, 0.09), "brass")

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
		oval(p + Vector3.UP * (height + 0.03), Vector3(0.1, 0.06, 0.1), "rust_iron")
		box(p + Vector3.UP * 0.05, Vector3(0.22, 0.1, 0.22), "cement")
	for h in [0.14, height * 0.5, height - 0.12]:
		rod(a + Vector3.UP * h, b + Vector3.UP * h, 0.042, "steel")
	var slats := maxi(6, int(round(length / 0.22)))
	for i in range(slats):
		var p := a.lerp(b, (i + 0.5) / float(slats))
		var q := a.lerp(b, minf(1.0, (i + 1.5) / float(slats)))
		rod(p + Vector3.UP * 0.14, q + Vector3.UP * (height - 0.12), 0.01, "coal")
		rod(q + Vector3.UP * 0.14, p + Vector3.UP * (height - 0.12), 0.01, "coal")
	# barbed wire coil on top
	var coils := maxi(4, int(length / 0.35))
	for i in range(coils):
		var p := a.lerp(b, (i + 0.5) / float(coils)) + Vector3.UP * (height + 0.14)
		var t := torus(p, 0.1, 0.115, "steel")
		t.rotation = Vector3(PI * 0.5, yaw, 0.0)

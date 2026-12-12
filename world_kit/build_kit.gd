extends "res://world_kit/structure_kit.gd"
class_name BaseLevel
## Shared level base: environment, interaction picking and a detailed retro architecture kit
## (moulded walls with openings, chamfered corners, arches, vaults, coffered ceilings, roofs, hinged doors).

const SPAWN_THREATS := false

var game
var air := Environment.new()
var outdoor_mix := 0.0
var spawns: Dictionary = {}
var interactables: Array[Node] = []
var _level_omnis: Array[OmniLight3D] = []
var _level_spots: Array[SpotLight3D] = []
var _omni_mesh_links: Array = [] # Array[PackedInt32Array]: mesh indices overlapping each omni light
var _omni_base_energy: PackedFloat32Array = PackedFloat32Array()
var _omni_fade: PackedFloat32Array = PackedFloat32Array()
var _omni_target: PackedByteArray = PackedByteArray()
var _omni_last_written: PackedFloat32Array = PackedFloat32Array()
var _tracked_mesh_count := 0
var _last_light_pos := Vector3(9999.0, 9999.0, 9999.0)
var static_batch_stats: Dictionary = {}

const MAX_ACTIVE_OMNIS := 22
const MAX_OMNIS_PER_MESH := 7
const MAX_ACTIVE_SPOTS := 7

func build(owner_game) -> void:
	game = owner_game
	prepare()
	construct()
	optimize_static_geometry()
	_collect_level_lights()
	var def_spawn := get_spawn("default")
	update_active_lights(Vector3(def_spawn.get("pos", Vector3.ZERO)) + Vector3.UP * 1.5, 0.0, true)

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
	var space := get_world_3d().direct_space_state
	for node in interactables:
		if not is_instance_valid(node):
			continue
		if node.has_method("is_interactable") and not node.is_interactable(game):
			continue
		var target_pos: Vector3 = node.get_focus_point() if node.has_method("get_focus_point") else (node as Node3D).global_position
		var reach: float = (float(node.reach) if "reach" in node else 2.85) + 0.35
		var diff := target_pos - origin
		var dist := diff.length()
		if dist > reach or dist < 0.04:
			continue
		var alignment := direction.dot(diff / dist)
		var min_dot := 0.62 if dist < 1.05 else (0.78 if dist < 1.95 else 0.86)
		if alignment < min_dot:
			continue
		# Check direct LOS to target AND a slight +0.16m lift so desk edges never block tabletop pickups.
		var clear := false
		for probe: Vector3 in [target_pos, target_pos + Vector3(0.0, 0.16, 0.0)]:
			var query := PhysicsRayQueryParameters3D.create(origin, probe, 1)
			var hit := space.intersect_ray(query)
			if hit.is_empty() or Vector3(hit.position).distance_to(target_pos) <= 0.42:
				clear = true
				break
		if not clear:
			continue
		# Strongly prefer what is closest to the screen center while staying effortless on nearby props.
		var score := alignment * 1.45 - dist * 0.055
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

func _ceiling_slab(ix1: float, ix2: float, iz1: float, iz2: float, y: float, mat: String) -> void:
	var nx := maxi(1, ceili((ix2 - ix1) / 4.4))
	var nz := maxi(1, ceili((iz2 - iz1) / 4.4))
	var sx := (ix2 - ix1) / float(nx)
	var sz := (iz2 - iz1) / float(nz)
	for ix in nx:
		for iz in nz:
			box(Vector3(ix1 + (float(ix) + 0.5) * sx, y, iz1 + (float(iz) + 0.5) * sz), Vector3(sx, 0.2, sz), mat)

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
			_ceiling_slab(ix1 - 0.15, ix2 + 0.15, iz1 - 0.15, iz2 + 0.15, ytop + 0.1, cmat)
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
			_ceiling_slab(ix1 - 0.15, ix2 + 0.15, iz1 - 0.15, iz2 + 0.15, ytop + 0.1, cmat)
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
			_ceiling_slab(ix1 + bw - 0.05, ix2 - bw + 0.05, iz1 + bw - 0.05, iz2 - bw + 0.05, ytop + raise + 0.1, cmat)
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
			_gable_ceiling(ix1, ix2, iz1, iz2, ytop, float(opts.get("rise", 1.0)), cmat, bmat, str(sv(st, "skin")), opts.get("skylight"))
		_:
			_ceiling_slab(ix1 - 0.15, ix2 + 0.15, iz1 - 0.15, iz2 + 0.15, ytop + 0.1, cmat)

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
	var lsegs := maxi(1, ceili((length + 0.3) / 4.4))
	var lstep := (length + 0.3) / float(lsegs)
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
		var base_c := Vector3(cx, ytop, cz) + cross_v * mid.x + Vector3.UP * mid.y
		var bas := _rh_basis(cw, rw, axis_v)
		for ls in lsegs:
			var loff := -(length + 0.3) * 0.5 + (float(ls) + 0.5) * lstep
			obox(base_c + axis_v * loff, bas, Vector3(chord.length() + 0.015, 0.12, lstep), cmat)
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
	var ledge_segs := maxi(1, ceili(length / 4.4))
	var ledge_step := length / float(ledge_segs)
	for sgn in [-1.0, 1.0]:
		for ls in ledge_segs:
			var loff := -length * 0.5 + (float(ls) + 0.5) * ledge_step
			box(Vector3(cx, ytop + 0.02, cz) + cross_v * (sgn * (r - 0.03)) + axis_v * loff, Vector3(0.07, 0.06, ledge_step) if along_z else Vector3(ledge_step, 0.06, 0.07), bmat)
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

func _gable_ceiling(ix1: float, ix2: float, iz1: float, iz2: float, ytop: float, rise: float, cmat: String, bmat: String, skin: String, skylight: Node3D = null) -> void:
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
		elif skylight and sgn < 0.0:
			# Frame a 2.0 by 1.4 opening in the north pitch, leaving rafters exposed.
			var frame := skylight
			add_child(frame)
			frame.position = Vector3(cx, ytop + c2.y, cz + c2.x)
			frame.rotation.x = -ang
			var dx := (length + 0.3 - 2.0) * 0.5
			var dz := (slope + 0.12 - 1.4) * 0.5
			for edge: float in [-1.0, 1.0]:
				box(Vector3(edge * (1.0 + dx * 0.5), 0, 0), Vector3(dx, 0.12, slope + 0.12), cmat, false, frame)
				box(Vector3(0, 0, edge * (0.7 + dz * 0.5)), Vector3(2, 0.12, dz), cmat, false, frame)
				box(Vector3(edge, 0, 0), Vector3(0.12, 0.3, 1.62), bmat, false, frame)
				box(Vector3(0, 0, 0.7 * edge), Vector3(2.0, 0.3, 0.12), bmat, false, frame)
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

func _seg_box(center: Vector3, size: Vector3, along_z: bool, mat: String, rot := Vector3.ZERO) -> void:
	var span := size.z if along_z else size.x
	var segs := maxi(1, ceili(span / 4.5))
	var step := span / float(segs)
	for i in segs:
		var off := -span * 0.5 + (float(i) + 0.5) * step
		var p := center + (Vector3(0.0, 0.0, off) if along_z else Vector3(off, 0.0, 0.0))
		var sz := Vector3(size.x, size.y, step) if along_z else Vector3(step, size.y, size.z)
		var n := box(p, sz, mat)
		n.rotation = rot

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
		if along_z:
			_seg_box(Vector3(cx + mid.x, mid.y, cz), Vector3(slope_len + 0.06, 0.14, length + ov * 2.0), true, mat, Vector3(0.0, 0.0, -sgn * ang))
			_seg_box(Vector3(cx + eave.x + sgn * 0.02, eave.y - 0.08, cz), Vector3(0.05, 0.24, length + ov * 2.0), true, trim)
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
			_seg_box(Vector3(cx, mid.y, cz + mid.x), Vector3(length + ov * 2.0, 0.14, slope_len + 0.06), false, mat, Vector3(sgn * ang, 0.0, 0.0))
			_seg_box(Vector3(cx, eave.y - 0.08, cz + eave.x + sgn * 0.02), Vector3(length + ov * 2.0, 0.24, 0.05), false, trim)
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
		_seg_box(Vector3(cx, y_eave + rise + 0.12, cz), Vector3(0.3, 0.09, length + ov * 2.0), true, "coal")
	else:
		_seg_box(Vector3(cx, y_eave + rise + 0.12, cz), Vector3(length + ov * 2.0, 0.09, 0.3), false, "coal")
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
		var rot_z := -ang if high_side == "w" else ang
		_seg_box(Vector3(cx, ym, cz), Vector3(slope_len, 0.12, length + 2.0 * ov), true, mat, Vector3(0.0, 0.0, rot_z))
		var low_x := x2 + ov if high_side == "w" else x1 - ov
		var y_l := y_low - ov * tan(ang)
		_seg_box(Vector3(low_x, y_l - 0.1, cz), Vector3(0.05, 0.24, length + 2.0 * ov), true, trim)
		var gsegs := maxi(1, ceili((length + 2.0 * ov) / 4.5))
		var gstep := (length + 2.0 * ov) / float(gsegs)
		for gi in gsegs:
			var gz0 := cz - length * 0.5 - ov + float(gi) * gstep
			tube(Vector3(low_x + (0.07 if high_side == "w" else -0.07), y_l - 0.08, gz0), Vector3(low_x + (0.07 if high_side == "w" else -0.07), y_l - 0.08, gz0 + gstep), 0.06, 0.06, "steel", null, 8)
		if ribs:
			var nr := int((length + 2.0 * ov) / 0.3)
			for i in range(nr + 1):
				var rz := cz - length * 0.5 - ov + (length + 2.0 * ov) * float(i) / nr
				var rb := box(Vector3(cx, ym + 0.07, rz), Vector3(slope_len, 0.03, 0.035), mat)
				rb.rotation.z = rot_z
	else:
		var rot_x := ang if high_side == "n" else -ang
		_seg_box(Vector3(cx, ym, cz), Vector3(length + 2.0 * ov, 0.12, slope_len), false, mat, Vector3(rot_x, 0.0, 0.0))
		var low_z := z2 + ov if high_side == "n" else z1 - ov
		var y_l2 := y_low - ov * tan(ang)
		_seg_box(Vector3(cx, y_l2 - 0.1, low_z), Vector3(length + 2.0 * ov, 0.24, 0.05), false, trim)
		var gsegs2 := maxi(1, ceili((length + 2.0 * ov) / 4.5))
		var gstep2 := (length + 2.0 * ov) / float(gsegs2)
		for gi2 in gsegs2:
			var gx0 := cx - length * 0.5 - ov + float(gi2) * gstep2
			tube(Vector3(gx0, y_l2 - 0.08, low_z + (0.07 if high_side == "n" else -0.07)), Vector3(gx0 + gstep2, y_l2 - 0.08, low_z + (0.07 if high_side == "n" else -0.07)), 0.06, 0.06, "steel", null, 8)
		if ribs:
			var nr2 := int((length + 2.0 * ov) / 0.3)
			for i in range(nr2 + 1):
				var rx := cx - length * 0.5 - ov + (length + 2.0 * ov) * float(i) / nr2
				var rb2 := box(Vector3(rx, ym + 0.07, cz), Vector3(0.035, 0.03, slope_len), mat)
				rb2.rotation.x = rot_x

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
	_batch_rigid_children(body)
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

func stairs(a: Vector3, b: Vector3, width: float, material: String, railing := true, rail_mat := "rust_iron", nosing := "coal", solid_sides := false) -> void:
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
			if solid_sides:
				var edge := offset + Vector3.UP * 0.50
				collision(mid + edge, Vector3(slope_len, 0.91, 0.07), bas.get_euler())
				# Face the solid ramp along the edges under the treads.
				for j in count:
					var ht := (j + 1.0) * rise / count
					var c := a.lerp(b, (j + 0.5) / count) + offset
					c.y = a.y + ht * 0.5
					box(c, Vector3(step_run, ht, 0.06) if along_x else Vector3(0.06, ht, step_run), material)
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

## Turned rail for landings and open wells. Leave a real gap at each stair head.
func balustrade(a: Vector3, b: Vector3, metal := false) -> void:
	var mat := "rust_iron" if metal else "mahogany"
	var n := maxi(1, ceili(a.distance_to(b) / 0.23))
	for i in range(n + 1):
		var p := a.lerp(b, float(i) / n)
		if i % 8 == 0 or i == n:
			box(p + Vector3.UP * 0.54, Vector3(0.105, 1.08, 0.105), mat)
			oval(p + Vector3.UP * 1.13, Vector3(0.12, 0.135, 0.12), "brass")
		else:
			tube(p, p + Vector3.UP, 0.019, 0.014, "steel" if metal else "brass", null, 6)
	for h: float in [0.12, 0.96, 1.02]:
		rod(a + Vector3.UP * h, b + Vector3.UP * h, 0.065, mat)
	collision((a + b) * 0.5 + Vector3.UP * 0.55, Vector3(0.11, 1.1, a.distance_to(b)), Basis.looking_at(b - a).get_euler())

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
	rod(a + Vector3.UP * (height + 0.07), b + Vector3.UP * (height + 0.07), 0.018, "steel")
	var coils := maxi(4, int(length / 0.35))
	for i in range(coils):
		var p := a.lerp(b, (i + 0.5) / float(coils)) + Vector3.UP * (height + 0.14)
		var t := torus(p, 0.1, 0.115, "steel")
		t.rotation = Vector3(PI * 0.5, yaw, 0.0)

# ---------------------------------------------------------------- static chunk batching & GL light budget

func _batch_rigid_children(root_node: Node3D) -> void:
	var buckets: Dictionary = {}
	var mats: Dictionary = {}
	for child in root_node.get_children():
		if not (child is MeshInstance3D):
			continue
		if child.get_meta("dynamic", false):
			continue
		var m := child as MeshInstance3D
		if m.mesh == null or m.mesh.get_surface_count() != 1 or not (m.material_override is StandardMaterial3D):
			continue
		var mat := m.material_override as StandardMaterial3D
		var key := "%d:%d" % [mat.get_instance_id(), int(m.cast_shadow)]
		if not buckets.has(key):
			buckets[key] = []
			mats[key] = [mat, m.cast_shadow]
		(buckets[key] as Array).append(m)
	for key: String in buckets:
		var items: Array = buckets[key]
		if items.size() < 2:
			continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for m: MeshInstance3D in items:
			st.append_from(m.mesh, 0, m.transform)
			m.free()
		var inst := MeshInstance3D.new()
		inst.mesh = st.commit()
		inst.material_override = mats[key][0]
		inst.cast_shadow = mats[key][1]
		root_node.add_child(inst)

func _rel_xform(node: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var cur: Node = node
	while cur != null and cur != self:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf

func _collect_static_meshes(node: Node, out: Array[MeshInstance3D]) -> void:
	for child in node.get_children():
		if child is Interactable or child is CPUParticles3D or child is Label3D or child is Camera3D:
			continue
		if child is StaticBody3D and child != architecture:
			continue
		if child.get_meta("dynamic", false) or child.has_meta("motion"):
			continue
		if child is MeshInstance3D:
			var m := child as MeshInstance3D
			if m.visible and m.mesh != null and m.mesh.get_surface_count() == 1 and m.material_override is StandardMaterial3D:
				out.append(m)
		if child.get_child_count() > 0:
			_collect_static_meshes(child, out)

func optimize_static_geometry() -> void:
	var t0 := Time.get_ticks_msec()
	var meshes: Array[MeshInstance3D] = []
	_collect_static_meshes(self, meshes)
	var buckets: Dictionary = {}
	var mats: Dictionary = {}
	var shadows: Dictionary = {}
	for m in meshes:
		var xf := _rel_xform(m)
		var aabb := xf * m.get_aabb()
		var center := aabb.get_center()
		var mat := m.material_override as StandardMaterial3D
		var mat_id := mat.get_instance_id()
		# Keep huge standalone roofs/skyline slabs (>10m) unmerged so they never create a mega-AABB overlapping dozens of rooms.
		if aabb.size.length() > 10.5:
			continue
		var key := "S:%d:%d:%d:%d:%d" % [floori(center.x / 5.2), floori((center.y + 0.2) / 3.8), floori(center.z / 5.2), mat_id, int(m.cast_shadow)]
		if not buckets.has(key):
			buckets[key] = []
			mats[key] = mat
			shadows[key] = m.cast_shadow
		(buckets[key] as Array).append([m, xf])

	var batch_root := Node3D.new()
	batch_root.name = "StaticBatches"
	add_child(batch_root)
	var merged_in := 0
	var batches_created := 0
	var parents_to_prune: Array[Node] = []

	for key: String in buckets:
		var items: Array = buckets[key]
		if items.size() < 2:
			continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for entry in items:
			var m: MeshInstance3D = entry[0]
			var xf: Transform3D = entry[1]
			st.append_from(m.mesh, 0, xf)
			var p := m.get_parent()
			if p != null and p != self and not parents_to_prune.has(p):
				parents_to_prune.append(p)
			m.free()
			merged_in += 1
		var combined := st.commit()
		var inst := MeshInstance3D.new()
		inst.mesh = combined
		inst.material_override = mats[key]
		inst.cast_shadow = shadows[key]
		batch_root.add_child(inst)
		batches_created += 1

	# Clean up now-empty static prop container Node3Ds
	for p in parents_to_prune:
		if is_instance_valid(p) and p.get_child_count() == 0 and p.get_class() == "Node3D" and not p.get_meta("dynamic", false):
			p.free()

	static_batch_stats = {
		"candidates": meshes.size(),
		"merged_in": merged_in,
		"batches": batches_created,
		"elapsed_ms": Time.get_ticks_msec() - t0,
	}

func _collect_level_lights() -> void:
	_level_omnis.clear()
	_level_spots.clear()
	_omni_mesh_links.clear()
	_scan_lights(self)
	# Precompute mesh-light overlap links once so runtime budgeting guarantees <= 7 steady
	# OmniLights on EVERY mesh while keeping up to 22 distant corridor/courtyard lights lit!
	var all_meshes := find_children("*", "MeshInstance3D", true, false)
	var mesh_aabbs: Array[AABB] = []
	for node in all_meshes:
		var m := node as MeshInstance3D
		if m != null and m.mesh != null:
			mesh_aabbs.append(_rel_xform(m) * m.get_aabb())
	_tracked_mesh_count = mesh_aabbs.size()

	var n := _level_omnis.size()
	_omni_base_energy.resize(n)
	_omni_fade.resize(n)
	_omni_target.resize(n)
	_omni_last_written.resize(n)
	for i in n:
		var l: OmniLight3D = _level_omnis[i]
		var lp := _rel_xform(l).origin
		var r := l.omni_range
		var links := PackedInt32Array()
		for mi in _tracked_mesh_count:
			if mesh_aabbs[mi].grow(r).has_point(lp):
				links.append(mi)
		_omni_mesh_links.append(links)
		_omni_base_energy[i] = l.light_energy
		_omni_fade[i] = 1.0
		_omni_target[i] = 1
		_omni_last_written[i] = l.light_energy

func _scan_lights(node: Node) -> void:
	for child in node.get_children():
		if child is OmniLight3D:
			_level_omnis.append(child as OmniLight3D)
		elif child is SpotLight3D:
			_level_spots.append(child as SpotLight3D)
		if child.get_child_count() > 0:
			_scan_lights(child)

## Position-only proximity + exact per-mesh overlap budget for Godot GL Compatibility:
## - Keeps up to 22 OmniLights active so distant corridors, courtyard landmarks & rooms stay brightly lit!
## - Guarantees <= 7 steady OmniLights (<= 8 during brief smooth fades) overlap any single mesh so desk lamps NEVER pop!
## - Smoothly fades distant light energy instead of abrupt on/off snapping.
func update_active_lights(cam_pos: Vector3, delta := 0.0, force := false) -> void:
	var recompute := force or cam_pos.distance_squared_to(_last_light_pos) >= 0.06
	if recompute:
		_last_light_pos = cam_pos
		var n := _level_omnis.size()
		if n > 0:
			var scored: Array = []
			for i in n:
				var l: OmniLight3D = _level_omnis[i]
				if not is_instance_valid(l):
					continue
				var lp := l.global_position
				var d := cam_pos.distance_to(lp)
				var dy := absf(lp.y - cam_pos.y)
				var r := l.omni_range
				var same_floor := dy <= 2.65
				var stick := -0.65 if _omni_target[i] == 1 else 0.0
				var in_room := -32.0 if (same_floor and d <= r + 1.6) else (-14.0 if d <= r * 0.8 else 0.0)
				var floor_pen := 0.0 if same_floor else (dy * 4.2)
				# Large courtyard / corridor landmarks get distance priority so far vistas stay richly lit.
				var landmark_bonus := -r * 1.35
				var score := d + landmark_bonus + in_room + floor_pen + stick
				scored.append([score, d, r, i])
			scored.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))

			var mesh_counts := PackedByteArray()
			mesh_counts.resize(_tracked_mesh_count)
			mesh_counts.fill(0)
			for i in n:
				_omni_target[i] = 0

			var chosen := 0
			for entry in scored:
				if chosen >= MAX_ACTIVE_OMNIS:
					break
				var d: float = entry[1]
				var r: float = entry[2]
				var idx: int = entry[3]
				if d > r + 26.0 and not (_omni_target[idx] == 1 and d <= r + 28.0):
					continue
				var links: PackedInt32Array = _omni_mesh_links[idx]
				var fits := true
				for mi in links:
					if mesh_counts[mi] >= MAX_OMNIS_PER_MESH:
						fits = false
						break
				if not fits:
					continue
				_omni_target[idx] = 1
				chosen += 1
				for mi in links:
					mesh_counts[mi] += 1

		if not _level_spots.is_empty():
			var sscored: Array = []
			for s in _level_spots:
				if not is_instance_valid(s):
					continue
				var sp := s.global_position
				var d := cam_pos.distance_to(sp)
				var dy := absf(sp.y - cam_pos.y)
				var r := s.spot_range
				var stick := -0.65 if s.visible else 0.0
				var floor_pen := 0.0 if dy <= 3.8 else (dy * 3.0)
				sscored.append([d - r * 1.1 + floor_pen + stick, d, r, s])
			sscored.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
			for i in sscored.size():
				var item: Array = sscored[i]
				var d: float = item[1]
				var r: float = item[2]
				var s: SpotLight3D = item[3]
				var keep := i < MAX_ACTIVE_SPOTS and (d <= r + 24.0 or (s.visible and d <= r + 26.0))
				if s.visible != keep:
					s.visible = keep

	# Step smooth energy crossfade on OmniLights (while honoring animated energies like neon / laundry!)
	var n_omni := _level_omnis.size()
	for i in n_omni:
		var l: OmniLight3D = _level_omnis[i]
		if not is_instance_valid(l):
			continue
		if absf(l.light_energy - _omni_last_written[i]) > 0.002:
			_omni_base_energy[i] = l.light_energy
		var tgt := 1.0 if _omni_target[i] == 1 else 0.0
		var cur := _omni_fade[i]
		if force or delta <= 0.0:
			cur = tgt
		elif not is_equal_approx(cur, tgt):
			var rate := 4.0 if tgt > cur else 6.5
			cur = move_toward(cur, tgt, minf(1.0, delta * rate))
		_omni_fade[i] = cur
		var vis := cur > 0.01
		if l.visible != vis:
			l.visible = vis
		var out_e := _omni_base_energy[i] * cur
		if vis and absf(l.light_energy - out_e) > 0.001:
			l.light_energy = out_e
		_omni_last_written[i] = l.light_energy

func active_light_counts() -> Dictionary:
	var omnis := 0
	var spots := 0
	for l in _level_omnis:
		if is_instance_valid(l) and l.visible:
			omnis += 1
	for s in _level_spots:
		if is_instance_valid(s) and s.visible:
			spots += 1
	return {"omnis": omnis, "spots": spots, "total_omnis": _level_omnis.size(), "total_spots": _level_spots.size()}

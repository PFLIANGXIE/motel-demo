extends Node3D
## Shared mesh, collision, light and wall primitives used by BaseLevel.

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

var palette: Dictionary = {}
var architecture := StaticBody3D.new()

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
	collision(Vector3((x1 + x2) * 0.5, y - 0.12, (z1 + z2) * 0.5), Vector3(x2 - x1, 0.24, z2 - z1))
	var nx := maxi(1, ceili((x2 - x1) / 4.4))
	var nz := maxi(1, ceili((z2 - z1) / 4.4))
	var sx := (x2 - x1) / float(nx)
	var sz := (z2 - z1) / float(nz)
	for ix in nx:
		for iz in nz:
			box(Vector3(x1 + (float(ix) + 0.5) * sx, y - 0.12, z1 + (float(iz) + 0.5) * sz), Vector3(sx, 0.24, sz), material, false)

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

func strip(p: Vector3, color: Color, reach: float, along_x := true) -> OmniLight3D:
	var size := Vector3(1.28, 0.09, 0.26) if along_x else Vector3(0.26, 0.09, 1.28)
	box(p, size + Vector3(0.1, 0.10, 0.1), "coal")
	box(p - Vector3(0.0, 0.09, 0.0), size, "warm" if color.r > color.b else "ice")
	return light(p - Vector3(0.0, 0.25, 0.0), color, 1.45, minf(reach, 5.8))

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
	var span := u1 - u0
	if span < 0.004 or y_hi - y_lo < 0.004:
		return null
	if span <= 4.8:
		return box(_wp(axis, at, (u0 + u1) * 0.5, (y_lo + y_hi) * 0.5, n), _wsz(axis, span, y_hi - y_lo, tn), mat, solid)
	if solid:
		collision(_wp(axis, at, (u0 + u1) * 0.5, (y_lo + y_hi) * 0.5, n), _wsz(axis, span, y_hi - y_lo, tn))
	var segs := ceili(span / 4.4)
	var step := span / float(segs)
	var first: MeshInstance3D = null
	for i in segs:
		var sa := u0 + step * float(i)
		var sb := sa + step
		var m := box(_wp(axis, at, (sa + sb) * 0.5, (y_lo + y_hi) * 0.5, n), _wsz(axis, step, y_hi - y_lo, tn), mat, false)
		if first == null:
			first = m
	return first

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
		"window", "vent":
			var sill: float = y0 + float(o.get("sill", 0.9))
			_wbox(axis, at, oa, ob, y0, sill, 0.0, t, cm, true)
			if kind == "window":
				_window_fill(axis, at, oa, ob, sill, top, t, cas, o)
			else:
				collision(_wp(axis, at, (oa + ob) * 0.5, (sill + top) * 0.5, 0.0), _wsz(axis, ob - oa, top - sill, t))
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
		elif kind in ["window", "vent"]:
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
	var span := u1 - u0
	if span < 0.02:
		return
	var segs := maxi(1, ceili(span / 4.4))
	var step := span / float(segs)
	for i in segs:
		var sa := u0 + step * float(i)
		var node := box(_wp(axis, at, sa + step * 0.5, yc, n), _wsz(axis, step, 0.15, 0.022), mat)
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
		"window", "vent":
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

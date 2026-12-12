extends RefCounted
class_name SceneryKit
## Unified near-ground and far-ground outdoor vista builder for Amberfall.
## All distant scenery uses emissive beacons/windows (zero real-time OmniLights)
## and flattens into compact per-material ArrayMeshes to keep draw calls low.

static func begin_layer(w: BaseLevel, layer_name: String) -> Node3D:
	var root := Node3D.new()
	root.name = layer_name
	root.set_meta("dynamic", true)
	w.add_child(root)
	return root

## Flattens every MeshInstance3D under `root` into one static batched MeshInstance3D
## per (material, cast_shadow), keeping Label3D plaques intact and avoiding extra draw calls.
static func finish_layer(root: Node3D, cast_shadows := false) -> void:
	var meshes: Array[MeshInstance3D] = []
	_gather_meshes(root, meshes)
	var buckets: Dictionary = {}
	var mats: Dictionary = {}
	for m: MeshInstance3D in meshes:
		if m.mesh == null or m.mesh.get_surface_count() != 1 or not (m.material_override is StandardMaterial3D):
			continue
		var xf := _rel_to(m, root)
		var mat := m.material_override as StandardMaterial3D
		var key := str(mat.get_instance_id())
		if not buckets.has(key):
			buckets[key] = []
			mats[key] = mat
		(buckets[key] as Array).append([m, xf])

	var empty_parents: Array[Node] = []
	for key: String in buckets:
		var items: Array = buckets[key]
		if items.is_empty():
			continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for entry in items:
			var m: MeshInstance3D = entry[0]
			var xf: Transform3D = entry[1]
			st.append_from(m.mesh, 0, xf)
			var p := m.get_parent()
			if p != null and p != root and not empty_parents.has(p):
				empty_parents.append(p)
			m.free()
		var inst := MeshInstance3D.new()
		inst.mesh = st.commit()
		inst.material_override = mats[key]
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		inst.set_meta("dynamic", true)
		root.add_child(inst)

	for p: Node in empty_parents:
		if is_instance_valid(p) and p.get_child_count() == 0 and p.get_class() == "Node3D":
			p.free()

static func _gather_meshes(node: Node, out: Array[MeshInstance3D]) -> void:
	for child in node.get_children():
		if child is MeshInstance3D:
			out.append(child as MeshInstance3D)
		if child.get_child_count() > 0:
			_gather_meshes(child, out)

static func _rel_to(node: Node3D, ancestor: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var cur: Node = node
	while cur != null and cur != ancestor:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf

# ---------------------------------------------------------------- primitives & props

static func ground_apron(w: BaseLevel, root: Node3D, x0: float, x1: float, z0: float, z1: float, y := -0.06, mat := "wet_earth") -> void:
	var m := w.box(Vector3((x0 + x1) * 0.5, y - 0.14, (z0 + z1) * 0.5), Vector3(x1 - x0, 0.28, z1 - z0), mat, false, root)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## Multi-tiered misty conifer ("苍白松 / Pale Pine") with slight natural wind lean.
static func pine_tree(w: BaseLevel, root: Node3D, pos: Vector3, height := 8.5, seed_val := 0.0) -> void:
	var t := Node3D.new()
	t.position = pos
	t.rotation = Vector3(sin(seed_val * 3.1) * 0.045, seed_val * 2.3, cos(seed_val * 2.7) * 0.045)
	root.add_child(t)
	var r_trunk := clampf(height * 0.028, 0.14, 0.34)
	w.tube(Vector3.ZERO, Vector3(0.0, height * 0.84, 0.0), r_trunk, r_trunk * 0.32, "pine_bark", t, 6)
	var tiers := 5
	for i in tiers:
		var f := float(i) / float(tiers - 1)
		var base_y := lerpf(height * 0.20, height * 0.76, f)
		var tier_h := lerpf(height * 0.30, height * 0.24, f)
		var rad := lerpf(height * 0.23, height * 0.075, f)
		var ox := sin(seed_val * 5.0 + float(i) * 1.9) * 0.13
		var oz := cos(seed_val * 4.1 + float(i) * 2.3) * 0.13
		var c := w.cone(Vector3(ox, base_y + tier_h * 0.45, oz), rad, 0.03, tier_h, "pine_foliage", t, 7)
		c.rotation.y = seed_val + float(i) * 0.85

## Corrugated steel highway W-beam guardrail with reflector tabs.
static func highway_guardrail(w: BaseLevel, root: Node3D, a: Vector3, b: Vector3) -> void:
	var length := a.distance_to(b)
	var dir := (b - a).normalized()
	var mid := (a + b) * 0.5
	var yaw := atan2(-dir.x, -dir.z)
	var rail := w.box(mid + Vector3.UP * 0.68, Vector3(0.11, 0.24, length), "steel", false, root)
	rail.rotation.y = yaw
	var rib := w.box(mid + Vector3.UP * 0.68, Vector3(0.14, 0.07, length), "corrugated", false, root)
	rib.rotation.y = yaw
	var posts := maxi(2, int(round(length / 2.6)) + 1)
	for i in posts:
		var p := a.lerp(b, float(i) / float(posts - 1))
		w.box(p + Vector3.UP * 0.42, Vector3(0.10, 0.84, 0.10), "rust_iron", false, root)
		if i % 2 == 0:
			w.box(p + Vector3.UP * 0.82, Vector3(0.08, 0.06, 0.08), "road_stripe", false, root)

## Heavy concrete Jersey barrier roadblock (optional solid collision for playable map boundaries).
static func concrete_barrier(w: BaseLevel, root: Node3D, pos: Vector3, yaw := 0.0, length := 1.85, solid := false) -> void:
	var r := Node3D.new()
	r.position = pos
	r.rotation.y = yaw
	root.add_child(r)
	w.box(Vector3(0.0, 0.16, 0.0), Vector3(length, 0.32, 0.62), "cement", false, r)
	w.box(Vector3(0.0, 0.56, 0.0), Vector3(length - 0.04, 0.50, 0.36), "cement", false, r)
	w.box(Vector3(0.0, 0.86, 0.0), Vector3(length - 0.08, 0.12, 0.24), "dark_concrete", false, r)
	for i in 4:
		var sx := -length * 0.34 + float(i) * (length * 0.225)
		w.box(Vector3(sx, 0.66, 0.185), Vector3(0.16, 0.16, 0.015), "road_stripe" if i % 2 == 0 else "red", false, r)
		w.box(Vector3(sx, 0.66, -0.185), Vector3(0.16, 0.16, 0.015), "road_stripe" if i % 2 == 0 else "red", false, r)
	if solid:
		w.collision(pos + Vector3.UP * 0.48, Vector3(length, 0.96, 0.64), Vector3(0.0, yaw, 0.0))

## Rusted late-1980s boxy sedan silhouette parked along the misty highway shoulder.
static func rusted_sedan(w: BaseLevel, root: Node3D, pos: Vector3, yaw := 0.0, body_mat := "rust_car") -> void:
	var r := Node3D.new()
	r.position = pos
	r.rotation.y = yaw
	root.add_child(r)
	# 4 rubber wheels with rusted steel hubs
	for sx: float in [-0.82, 0.82]:
		for sz: float in [-1.32, 1.32]:
			var wh := w.cylinder(Vector3(sx, 0.34, sz), 0.34, 0.24, "rubber", r, 10)
			wh.rotation.z = PI * 0.5
			var hub := w.cylinder(Vector3(sx + signf(sx) * 0.04, 0.34, sz), 0.17, 0.20, "steel", r, 8)
			hub.rotation.z = PI * 0.5
	# Chassis, hood, trunk, and bumpers
	w.box(Vector3(0.0, 0.58, 0.0), Vector3(1.78, 0.52, 4.35), body_mat, false, r)
	w.box(Vector3(0.0, 0.85, -1.42), Vector3(1.68, 0.14, 1.32), body_mat, false, r)
	w.box(Vector3(0.0, 0.83, 1.48), Vector3(1.68, 0.12, 1.15), body_mat, false, r)
	for bz: float in [-2.22, 2.22]:
		w.box(Vector3(0.0, 0.44, bz), Vector3(1.86, 0.18, 0.14), "coal", false, r)
	# Cabin greenhouse & roof
	w.box(Vector3(0.0, 1.12, 0.10), Vector3(1.54, 0.56, 2.02), "glass", false, r)
	w.box(Vector3(0.0, 1.41, 0.12), Vector3(1.58, 0.09, 1.92), body_mat, false, r)
	for px: float in [-0.75, 0.75]:
		for pz: float in [-0.84, 0.12, 1.06]:
			w.box(Vector3(px, 1.13, pz), Vector3(0.08, 0.54, 0.10), body_mat, false, r)
	# Dim oxidized headlights & faint amber tail marker
	for lx: float in [-0.62, 0.62]:
		w.box(Vector3(lx, 0.64, -2.19), Vector3(0.32, 0.16, 0.04), "porcelain", false, r)
		w.box(Vector3(lx, 0.64, 2.19), Vector3(0.34, 0.14, 0.04), "red", false, r)

## Weathered twin-post metal highway direction sign.
static func road_sign(w: BaseLevel, root: Node3D, pos: Vector3, yaw: float, title: String, subtitle := "") -> void:
	var r := Node3D.new()
	r.position = pos
	r.rotation.y = yaw
	root.add_child(r)
	for sx: float in [-0.75, 0.75]:
		w.tube(Vector3(sx, 0.0, 0.0), Vector3(sx, 3.35, 0.0), 0.055, 0.05, "rust_iron", r, 6)
	w.box(Vector3(0.0, 2.86, 0.04), Vector3(2.22, 0.98, 0.07), "enamel_green", false, r)
	w.box(Vector3(0.0, 2.86, 0.0), Vector3(2.30, 1.06, 0.05), "rust_iron", false, r)
	PropsKit.lettering(r, Vector3(0.0, 3.01 if subtitle != "" else 2.86, 0.09), title, 0.019, Color("e6dfcb"))
	if subtitle != "":
		PropsKit.lettering(r, Vector3(0.0, 2.66, 0.09), subtitle, 0.012, Color("d4ba85"))

## Receding foggy highway streetlight (emissive fixture only — zero OmniLight cost!).
static func far_streetlamp(w: BaseLevel, root: Node3D, pos: Vector3, yaw := 0.0, mat := "neon_amber") -> void:
	var r := Node3D.new()
	r.position = pos
	r.rotation.y = yaw
	root.add_child(r)
	w.tube(Vector3.ZERO, Vector3(0.0, 5.4, 0.0), 0.10, 0.065, "rust_iron", r, 6)
	w.rod(Vector3(0.0, 5.3, 0.0), Vector3(0.0, 5.15, 1.55), 0.055, "rust_iron", r)
	w.box(Vector3(0.0, 5.08, 1.60), Vector3(0.32, 0.12, 0.48), "coal", false, r)
	w.box(Vector3(0.0, 5.00, 1.60), Vector3(0.24, 0.08, 0.36), mat, false, r)

## Continuing mine-rail track bed, sleepers, twin steel rails & overhead catenary poles.
static func mine_rail_track(w: BaseLevel, root: Node3D, a: Vector3, b: Vector3, catenary := true) -> void:
	var length := a.distance_to(b)
	var dir := (b - a).normalized()
	var mid := (a + b) * 0.5
	var yaw := atan2(-dir.x, -dir.z)
	var right := dir.cross(Vector3.UP).normalized()
	var bed := w.box(mid + Vector3.UP * 0.03, Vector3(2.6, 0.08, length), "dark_concrete", false, root)
	bed.rotation.y = yaw
	for sx: float in [-0.66, 0.66]:
		var rail := w.box(mid + right * sx + Vector3.UP * 0.12, Vector3(0.08, 0.09, length), "steel", false, root)
		rail.rotation.y = yaw
	var ties := maxi(4, int(round(length / 0.95)))
	for i in ties:
		var p := a.lerp(b, (float(i) + 0.5) / float(ties))
		var tie := w.box(p + Vector3.UP * 0.06, Vector3(2.05, 0.06, 0.19), "motel_wood", false, root)
		tie.rotation.y = yaw
	if catenary:
		var poles := maxi(2, int(round(length / 9.5)) + 1)
		for i in poles:
			var p := a.lerp(b, float(i) / float(poles - 1)) + right * 1.65
			w.tube(p, p + Vector3.UP * 4.6, 0.09, 0.07, "rust_iron", root, 6)
			w.rod(p + Vector3.UP * 4.25, p - right * 1.85 + Vector3.UP * 4.25, 0.05, "steel", root)
			if i + 1 < poles:
				var q := a.lerp(b, float(i + 1) / float(poles - 1)) + right * 1.65
				w.rod(p - right * 1.65 + Vector3.UP * 4.20, q - right * 1.65 + Vector3.UP * 4.20, 0.022, "coal", root)

## Concrete hillside rail tunnel mouth.
static func rail_tunnel_portal(w: BaseLevel, root: Node3D, pos: Vector3, yaw := 0.0) -> void:
	var r := Node3D.new()
	r.position = pos
	r.rotation.y = yaw
	root.add_child(r)
	for sx: float in [-2.25, 2.25]:
		w.box(Vector3(sx, 2.2, 0.0), Vector3(1.4, 4.4, 1.3), "cement", false, r)
	w.box(Vector3(0.0, 4.15, 0.0), Vector3(5.9, 1.25, 1.4), "cement", false, r)
	w.box(Vector3(0.0, 4.82, 0.0), Vector3(6.2, 0.24, 1.55), "dark_concrete", false, r)
	w.box(Vector3(0.0, 1.85, -1.35), Vector3(3.4, 3.7, 2.2), "coal", false, r)
	# Emissive red tunnel signal lamp beside portal
	w.box(Vector3(-1.72, 2.85, 0.70), Vector3(0.22, 0.44, 0.16), "coal", false, r)
	w.oval(Vector3(-1.72, 2.94, 0.80), Vector3(0.14, 0.14, 0.08), "neon_red", r, 8)
	# Earth embankment mound enveloping the tunnel mouth
	w.cone(Vector3(0.0, 4.2, -3.4), 7.6, 2.8, 8.6, "wet_earth", r, 8)

## Iconic towering Amberfall Mine Shaft Headframe ("矿井井架") with crimson warning beacons.
static func coal_headframe(w: BaseLevel, root: Node3D, pos: Vector3, yaw := 0.0, height := 26.0) -> void:
	var r := Node3D.new()
	r.position = pos
	r.rotation.y = yaw
	root.add_child(r)
	var base_w := height * 0.24
	var top_w := height * 0.095
	# 4 battered lattice main legs
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var b := Vector3(sx * base_w, 0.0, sz * base_w)
			var t := Vector3(sx * top_w, height, sz * top_w)
			w.tube(b, t, 0.34, 0.22, "rust_iron", r, 6)
	# Horizontal & diagonal cross-bracing bays
	var bays := 4
	for bi in bays:
		var f0 := float(bi) / float(bays)
		var f1 := float(bi + 1) / float(bays)
		var y0 := f0 * height * 0.92
		var y1 := f1 * height * 0.92
		var w0 := lerpf(base_w, top_w, f0)
		var w1 := lerpf(base_w, top_w, f1)
		for sz: float in [-1.0, 1.0]:
			w.rod(Vector3(-w0, y0, sz * w0), Vector3(w1, y1, sz * w1), 0.10, "steel", r)
			w.rod(Vector3(w0, y0, sz * w0), Vector3(-w1, y1, sz * w1), 0.10, "steel", r)
		for sx: float in [-1.0, 1.0]:
			w.rod(Vector3(sx * w0, y0, -w0), Vector3(sx * w1, y1, w1), 0.10, "steel", r)
	# Top sheave-wheel deck & twin giant winding wheels
	w.box(Vector3(0.0, height, 0.0), Vector3(top_w * 2.6, 0.55, top_w * 2.6), "coal", false, r)
	for sx: float in [-top_w * 0.52, top_w * 0.52]:
		var wheel := w.torus(Vector3(sx, height + 2.1, 0.0), 1.65, 1.95, "steel", r, Vector3(0.0, 0.0, PI * 0.5))
		wheel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for sp in 4:
			var a := float(sp) * PI * 0.25
			w.rod(Vector3(sx, height + 2.1 - cos(a) * 1.7, -sin(a) * 1.7), Vector3(sx, height + 2.1 + cos(a) * 1.7, sin(a) * 1.7), 0.08, "coal", r)
	# Slanted backstays down to corrugated hoist house
	for sx: float in [-1.0, 1.0]:
		w.tube(Vector3(sx * top_w, height * 0.94, top_w), Vector3(sx * base_w * 0.85, 0.0, base_w * 2.55), 0.26, 0.22, "rust_iron", r, 6)
	w.box(Vector3(0.0, 3.2, base_w * 2.6), Vector3(base_w * 2.3, 6.4, 5.4), "corrugated", false, r)
	w.prism(Vector3(0.0, 7.3, base_w * 2.6), Vector3(base_w * 2.4, 1.9, 5.6), "slate_roof", 0.0, r)
	w.box(Vector3(0.0, 3.8, base_w * 2.6 - 2.75), Vector3(1.8, 1.2, 0.1), "distant_window", false, r)
	# Twin glowing crimson aviation beacons at peak
	for sx: float in [-top_w * 1.1, top_w * 1.1]:
		w.oval(Vector3(sx, height + 4.2, 0.0), Vector3(0.55, 0.55, 0.55), "neon_red", r, 8)

## Iconic No. 3 Coal Washery Plant ("三号洗煤厂"): stepped towers, conveyor bridge, silos & smokestacks.
static func washery_plant(w: BaseLevel, root: Node3D, pos: Vector3, yaw := 0.0) -> void:
	var r := Node3D.new()
	r.position = pos
	r.rotation.y = yaw
	root.add_child(r)
	# Main stepped washery hall + upper screening tower
	w.box(Vector3(0.0, 6.5, 0.0), Vector3(13.5, 13.0, 8.2), "dirty_brick", false, r)
	w.prism(Vector3(0.0, 14.4, 0.0), Vector3(14.0, 2.8, 8.6), "slate_roof", 0.0, r)
	w.box(Vector3(-3.2, 13.5, -0.4), Vector3(6.2, 7.6, 5.6), "corrugated", false, r)
	w.box(Vector3(-3.2, 17.5, -0.4), Vector3(6.5, 0.45, 5.9), "coal", false, r)
	# Scattered warm glowing mullioned washery windows
	for wx: float in [-4.8, -1.8, 1.8, 4.8]:
		for wy: float in [5.5, 9.2]:
			if (int(absf(wx) + wy) % 3) != 0:
				w.box(Vector3(wx, wy, 4.16), Vector3(1.15, 1.35, 0.10), "distant_window", false, r)
				w.box(Vector3(wx, wy, 4.22), Vector3(0.12, 1.38, 0.05), "coal", false, r)
				w.box(Vector3(wx, wy, 4.22), Vector3(1.18, 0.12, 0.05), "coal", false, r)
	w.box(Vector3(-3.2, 15.2, 2.46), Vector3(2.4, 1.1, 0.10), "distant_window", false, r)
	for mx: float in [-3.9, -3.2, -2.5]:
		w.box(Vector3(mx, 15.2, 2.52), Vector3(0.11, 1.14, 0.05), "coal", false, r)
	w.box(Vector3(-3.2, 15.2, 2.52), Vector3(2.44, 0.11, 0.05), "coal", false, r)
	# Elevated diagonal raw-coal conveyor gallery
	var conv := w.box(Vector3(10.8, 10.6, 0.2), Vector3(13.8, 2.3, 2.5), "corrugated", false, r)
	conv.rotation.z = -0.26
	for tx: float in [8.5, 13.2, 17.0]:
		w.tube(Vector3(tx, 0.0, 0.2), Vector3(tx, 10.2 - (tx - 8.5) * 0.25, 0.2), 0.24, 0.20, "rust_iron", r, 6)
	# Twin concrete coal silos
	for sx: float in [-9.6, -13.2]:
		w.cylinder(Vector3(sx, 7.2, -0.5), 1.95, 14.4, "cement", r, 10)
		w.cone(Vector3(sx, 15.1, -0.5), 2.1, 0.35, 1.5, "slate_roof", r, 10)
	# Twin tall smokestacks with red warning beacons
	for sx: float in [4.2, 7.0]:
		var sh := 25.5 if sx < 5.5 else 21.0
		w.tube(Vector3(sx, 0.0, -3.4), Vector3(sx, sh, -3.4), 1.15, 0.56, "dirty_brick", r, 10)
		w.oval(Vector3(sx, sh + 0.45, -3.4), Vector3(0.50, 0.50, 0.50), "neon_red", r, 8)

## Distant mining-town worker dormitory / gable-roofed hillside block.
static func hillside_block(w: BaseLevel, root: Node3D, pos: Vector3, yaw := 0.0, bw := 8.5, bh := 9.2, bd := 5.6, wall_mat := "brick", seed_val := 0) -> void:
	var r := Node3D.new()
	r.position = pos
	r.rotation.y = yaw
	root.add_child(r)
	w.box(Vector3(0.0, bh * 0.5, 0.0), Vector3(bw, bh, bd), wall_mat, false, r)
	w.prism(Vector3(0.0, bh + 1.35, 0.0), Vector3(bw + 0.45, 2.7, bd + 0.45), "slate_roof", 0.0, r)
	w.box(Vector3(bw * 0.28, bh + 2.3, -bd * 0.15), Vector3(0.75, 2.2, 0.75), "dirty_brick", false, r)
	var cols := maxi(2, int(bw / 2.6))
	var rows := maxi(2, int(bh / 3.2))
	for row in rows:
		for col in cols:
			var wx := lerpf(-bw * 0.34, bw * 0.34, float(col) / float(maxi(1, cols - 1)))
			var wy := bh - 1.8 - float(row) * 2.6
			if wy < 1.8:
				continue
			var lit := ((seed_val + row * 3 + col * 5) % 4) == 0
			w.box(Vector3(wx, wy, bd * 0.5 + 0.06), Vector3(0.86, 1.12, 0.08), "distant_window" if lit else "glass", false, r)
			if lit:
				w.box(Vector3(wx, wy, bd * 0.5 + 0.11), Vector3(0.10, 1.14, 0.04), "coal", false, r)
				w.box(Vector3(wx, wy, bd * 0.5 + 0.11), Vector3(0.88, 0.10, 0.04), "coal", false, r)

## Layered misty coal-slag hill or valley mountain ridge silhouette.
static func slag_ridge(w: BaseLevel, root: Node3D, pos: Vector3, rx: float, height: float, rz: float, yaw := 0.0, mat := "slate_ridge") -> void:
	var c := w.cone(pos + Vector3.UP * (height * 0.46), 1.0, 0.24, height, mat, root, 7)
	c.scale = Vector3(rx, 1.0, rz)
	c.rotation.y = yaw
	c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# ---------------------------------------------------------------- full cohesive chapter vistas

## Builds full 360-deg near + far cohesive autumn-mist valley around Chapter 1 (Pale Pine Motel).
static func build_motel_surroundings(w: BaseLevel) -> void:
	var near := begin_layer(w, "SceneryNearMotel")
	var far := begin_layer(w, "SceneryFarMotel")

	# 1. Ground aprons outside playable building & basement footprint (strictly clear of B1 boiler/oil pit!)
	ground_apron(w, near, -88.0, 92.0, -96.0, -21.2, -0.05)   # North beyond cold store & highway gate
	ground_apron(w, near, -88.0, 92.0, 12.05, 84.0, -0.05)    # South beyond tram platform
	ground_apron(w, near, -88.0, -15.8, -21.2, 12.05, -0.05)  # West beyond 101-103 guest wing
	ground_apron(w, near, 26.8, 92.0, -21.2, 12.05, -0.05)    # East beyond oil pit & 201-204
	ground_apron(w, near, 21.1, 26.8, -21.2, 2.7, -0.05)      # East north of oil pit
	ground_apron(w, near, 21.1, 26.8, 8.1, 12.05, -0.05)      # East south of oil pit
	ground_apron(w, near, -15.8, 2.15, 7.9, 12.05, -0.05)     # South-west corner outside reception/office
	ground_apron(w, near, -15.8, -6.25, -21.2, -16.25, -0.05) # North-west corner behind Room 103
	ground_apron(w, near, 14.05, 21.1, -21.2, -11.05, -0.05)  # North-east corner beside booth & highway

	# 2. North Highway 47 corridor extending deep into the fog (z = -15.5 .. -75.5)
	w.box(Vector3(10.2, -0.048, -45.5), Vector3(8.6, 0.08, 60.0), "asphalt", false, near)
	for i in 22:
		w.box(Vector3(10.0, 0.002, -17.4 - float(i) * 2.55), Vector3(0.14, 0.014, 1.25), "road_stripe", false, near)
	for sx: float in [6.15, 14.25]:
		w.box(Vector3(sx, 0.0, -45.5), Vector3(0.12, 0.012, 58.0), "bone", false, near)
	highway_guardrail(w, near, Vector3(5.85, 0.0, -16.0), Vector3(5.85, 0.0, -56.0))
	highway_guardrail(w, near, Vector3(14.55, 0.0, -16.0), Vector3(14.55, 0.0, -56.0))
	# Roadside abandoned 1980s sedan, weathered sign & receding foggy streetlamps
	rusted_sedan(w, near, Vector3(7.45, 0.0, -24.2), 0.16, "rust_car")
	road_sign(w, near, Vector3(15.35, 0.0, -19.2), -0.18, "47 号公路", "黑珀镇 3 KM · 三号洗煤厂")
	for lz: float in [-21.5, -33.5, -46.5]:
		far_streetlamp(w, near, Vector3(14.85, 0.0, lz), -PI * 0.5, "neon_amber")
	# Overhead highway utility poles continuing north along east shoulder
	var pole_pts := [Vector3(16.2, 0.0, -16.0), Vector3(16.2, 0.0, -29.0), Vector3(16.2, 0.0, -43.0), Vector3(16.2, 0.0, -57.0)]
	for pi in pole_pts.size():
		var pp: Vector3 = pole_pts[pi]
		w.tube(pp, pp + Vector3.UP * 6.8, 0.14, 0.09, "motel_wood", near, 6)
		w.box(pp + Vector3(0.0, 6.2, 0.0), Vector3(2.0, 0.12, 0.12), "motel_wood", false, near)
		if pi + 1 < pole_pts.size():
			var np: Vector3 = pole_pts[pi + 1]
			for sgn: float in [-0.75, 0.75]:
				var pa := pp + Vector3(sgn, 6.3, 0.0)
				var pb := np + Vector3(sgn, 6.3, 0.0)
				var pm := (pa + pb) * 0.5 - Vector3.UP * 0.65
				w.rod(pa, pm, 0.024, "coal", near)
				w.rod(pm, pb, 0.024, "coal", near)

	# 3. South Mine-Rail Tram line continuing both directions + hillside rail tunnel
	mine_rail_track(w, near, Vector3(-34.0, 0.0, 13.64), Vector3(31.5, 0.0, 13.64), true)
	rail_tunnel_portal(w, near, Vector3(31.2, 0.0, 13.64), -PI * 0.5)
	# Stone retaining bank & rusted warning post along south track edge
	w.box(Vector3(6.0, 0.65, 16.9), Vector3(54.0, 1.30, 1.4), "cement", false, near)
	w.box(Vector3(6.0, 1.35, 16.9), Vector3(54.4, 0.14, 1.6), "dark_concrete", false, near)
	road_sign(w, near, Vector3(1.2, 0.0, 15.6), PI - 0.12, "ST-01 支线", "三号洗煤厂方向")
	far_streetlamp(w, near, Vector3(14.5, 0.0, 15.4), PI, "neon_amber")
	far_streetlamp(w, near, Vector3(-4.5, 0.0, 15.4), PI, "neon_amber")

	# 4. Near-ground "苍白松" Pale Pine groves framing all 4 sides outside the perimeter
	var near_pines: Array = [
		# North-west of highway
		[Vector3(3.4, 0, -23.5), 9.4], [Vector3(-1.2, 0, -25.0), 11.2], [Vector3(4.2, 0, -29.8), 10.5],
		[Vector3(-4.6, 0, -28.5), 9.0], [Vector3(-9.5, 0, -26.2), 11.8], [Vector3(2.8, 0, -37.2), 10.8],
		[Vector3(-6.2, 0, -35.5), 12.2], [Vector3(-14.5, 0, -29.0), 10.4],
		# North-east of highway
		[Vector3(17.8, 0, -16.8), 9.6], [Vector3(21.4, 0, -19.5), 11.5], [Vector3(18.6, 0, -24.8), 10.2],
		[Vector3(24.5, 0, -26.5), 12.0], [Vector3(17.4, 0, -32.2), 9.8], [Vector3(26.2, 0, -34.0), 11.4],
		[Vector3(22.0, 0, -39.5), 10.8],
		# South behind tram embankment
		[Vector3(-12.0, 1.1, 19.2), 10.6], [Vector3(-5.5, 1.1, 18.8), 9.2], [Vector3(0.8, 1.1, 20.4), 11.5],
		[Vector3(7.4, 1.1, 19.6), 9.8], [Vector3(13.8, 1.1, 19.2), 11.8], [Vector3(20.2, 1.1, 18.8), 10.4],
		[Vector3(26.0, 1.1, 19.8), 12.2], [Vector3(4.2, 1.4, 25.5), 12.8], [Vector3(16.8, 1.4, 25.2), 11.6],
		[Vector3(-8.5, 1.4, 25.0), 12.0],
		# West outside guest rooms & reception
		[Vector3(-18.8, 0, 5.2), 10.2], [Vector3(-20.2, 0, -1.5), 11.8], [Vector3(-19.0, 0, -8.8), 9.6],
		[Vector3(-21.5, 0, -15.6), 11.4], [Vector3(-14.5, 0, 11.8), 10.4], [Vector3(-6.2, 0, 11.6), 9.2],
		# East outside rooms 201-204 & oil pit
		[Vector3(24.2, 0, -8.5), 10.8], [Vector3(28.5, 0, -3.2), 12.2], [Vector3(29.8, 0, 4.8), 10.5],
		[Vector3(25.0, 0, 10.8), 11.2], [Vector3(29.2, 0, -13.0), 11.6],
	]
	for idx in near_pines.size():
		var item: Array = near_pines[idx]
		pine_tree(w, near, item[0], float(item[1]), float(idx) * 1.37 + 0.5)

	# 5. Far-ground valley skyline: No. 3 Coal Washery, Mine Headframe, Hillside Dorms & Mountain Ridges!
	washery_plant(w, far, Vector3(-12.0, 0.0, -56.0), 0.22)
	coal_headframe(w, far, Vector3(24.0, 0.0, -58.0), -0.35, 27.0)
	hillside_block(w, far, Vector3(2.0, 1.0, -52.0), 0.08, 9.2, 10.6, 5.8, "brick", 1)
	hillside_block(w, far, Vector3(36.0, 2.0, -48.0), -0.28, 10.4, 11.2, 6.0, "cladding", 2)
	hillside_block(w, far, Vector3(-30.0, 1.5, -48.0), 0.30, 9.6, 9.8, 5.6, "dirty_brick", 3)
	hillside_block(w, far, Vector3(12.0, 3.5, 42.0), PI - 0.14, 9.0, 8.8, 5.4, "brick", 4)
	hillside_block(w, far, Vector3(-16.0, 4.0, 44.0), PI + 0.22, 8.6, 8.2, 5.2, "cladding", 5)

	# Encircling layered mountain & coal-slag ridges (full 360-deg horizon containment!)
	var ridges: Array = [
		[Vector3(-42, 0, -76), 28.0, 26.0, 18.0, 0.3],
		[Vector3(4, 0, -82), 34.0, 31.0, 20.0, -0.2],
		[Vector3(48, 0, -72), 30.0, 28.0, 19.0, 0.5],
		[Vector3(68, 0, -24), 24.0, 25.0, 34.0, 0.1],
		[Vector3(64, 0, 28), 26.0, 23.0, 30.0, -0.4],
		[Vector3(24, 0, 62), 32.0, 24.0, 22.0, 0.2],
		[Vector3(-24, 0, 60), 30.0, 22.0, 22.0, -0.3],
		[Vector3(-62, 0, 18), 24.0, 24.0, 32.0, 0.4],
		[Vector3(-60, 0, -30), 26.0, 27.0, 30.0, -0.2],
	]
	for ri in ridges.size():
		var rd: Array = ridges[ri]
		slag_ridge(w, far, rd[0], float(rd[1]), float(rd[2]), float(rd[3]), float(rd[4]), "slate_ridge" if ri % 2 == 0 else "wet_earth")

	# Distant pine silhouettes crowning the mid-far hills
	var far_pines: Array = [
		Vector3(-24, 2.5, -38), Vector3(-16, 2.0, -40), Vector3(32, 2.5, -38), Vector3(40, 3.0, -32),
		Vector3(38, 2.0, -14), Vector3(42, 2.5, 4), Vector3(36, 2.5, 22), Vector3(14, 3.5, 34),
		Vector3(-6, 3.5, 35), Vector3(-26, 3.0, 30), Vector3(-34, 2.5, 10), Vector3(-36, 2.5, -14),
	]
	for fi in far_pines.size():
		pine_tree(w, far, far_pines[fi], 14.0 + float(fi % 3) * 2.5, float(fi) * 2.13)

	finish_layer(near, false)
	finish_layer(far, false)

## Builds unified near + far Rust-Belt town & valley vista around Chapter 2 (Rust Street Fog Alley).
static func build_town_surroundings(w: BaseLevel) -> void:
	var near := begin_layer(w, "SceneryNearTown")
	var far := begin_layer(w, "SceneryFarTown")

	# 1. Ground apron surrounding Fog Alley & South Highway (clear of B1 underground tunnel z <= 2.2)
	ground_apron(w, near, -75.0, 75.0, 10.85, 76.0, -0.05)
	ground_apron(w, near, -75.0, -10.85, -35.0, 10.85, -0.05)
	ground_apron(w, near, 10.85, 75.0, -35.0, 10.85, -0.05)

	# 2. South highway extending cleanly out of the return gate into the misty valley
	w.box(Vector3(0.0, -0.048, 34.0), Vector3(8.4, 0.08, 46.5), "asphalt", false, near)
	for i in 16:
		w.box(Vector3(0.0, 0.002, 12.6 + float(i) * 2.55), Vector3(0.14, 0.014, 1.25), "road_stripe", false, near)
	for sx: float in [-3.9, 3.9]:
		w.box(Vector3(sx, 0.0, 34.0), Vector3(0.12, 0.012, 45.0), "bone", false, near)
	highway_guardrail(w, near, Vector3(-4.2, 0.0, 11.4), Vector3(-4.2, 0.0, 48.0))
	highway_guardrail(w, near, Vector3(4.2, 0.0, 11.4), Vector3(4.2, 0.0, 48.0))
	rusted_sedan(w, near, Vector3(-2.35, 0.0, 20.5), PI - 0.18, "rust_car")
	road_sign(w, near, Vector3(4.95, 0.0, 15.6), PI + 0.16, "47 号公路 · 南", "苍白松旅馆 3 KM")
	for lz: float in [16.5, 29.0, 42.0]:
		far_streetlamp(w, near, Vector3(4.65, 0.0, lz), PI * 0.5, "neon_amber")

	# Overhead power cables spanning high across the Fog Alley between east & west rooftops
	for cz: float in [4.2, 7.6, 10.2]:
		var pa := Vector3(-10.6, 6.7, cz)
		var pb := Vector3(10.6, 6.7, cz + 0.4)
		var pm := (pa + pb) * 0.5 - Vector3.UP * 0.72
		w.rod(pa, pm, 0.024, "coal", near)
		w.rod(pm, pb, 0.024, "coal", near)

	# Near-ground Pale Pines flanking the south road & town alley perimeter
	var near_pines: Array = [
		[Vector3(-6.8, 0, 13.8), 9.8], [Vector3(-11.4, 0, 16.5), 11.5], [Vector3(-6.5, 0, 22.8), 10.4],
		[Vector3(-12.2, 0, 27.5), 12.0], [Vector3(-7.4, 0, 33.5), 10.8],
		[Vector3(6.8, 0, 13.5), 10.2], [Vector3(11.8, 0, 17.8), 11.8], [Vector3(7.2, 0, 24.4), 9.6],
		[Vector3(12.6, 0, 29.5), 11.2], [Vector3(7.6, 0, 36.2), 11.0],
	]
	for idx in near_pines.size():
		var item: Array = near_pines[idx]
		pine_tree(w, near, item[0], float(item[1]), float(idx) * 1.49 + 1.1)

	# 3. Towering Rust-Belt industrial & tenement skyline rising directly over the Fog Alley walls!
	washery_plant(w, far, Vector3(24.0, 0.0, -8.0), -0.42)
	coal_headframe(w, far, Vector3(-23.0, 0.0, -10.0), 0.35, 28.0)
	hillside_block(w, far, Vector3(-17.5, 0.0, 6.0), PI * 0.5, 11.2, 12.4, 6.2, "brick", 6)
	hillside_block(w, far, Vector3(18.0, 0.0, 7.5), -PI * 0.5, 11.8, 13.2, 6.2, "dirty_brick", 7)
	hillside_block(w, far, Vector3(0.0, 0.0, -19.5), 0.0, 18.0, 14.0, 7.2, "cladding", 8)
	hillside_block(w, far, Vector3(-15.0, 1.2, 34.0), PI + 0.18, 9.6, 10.2, 5.6, "brick", 9)
	hillside_block(w, far, Vector3(16.0, 1.2, 36.0), PI - 0.22, 10.2, 10.8, 5.8, "dirty_brick", 10)

	# Horizon mountain & slag-heap ring matching Chapter 1 valley style
	var ridges: Array = [
		[Vector3(-34, 0, 56), 28.0, 24.0, 18.0, 0.2],
		[Vector3(4, 0, 62), 34.0, 28.0, 20.0, -0.25],
		[Vector3(38, 0, 54), 28.0, 25.0, 18.0, 0.4],
		[Vector3(-48, 0, 14), 24.0, 26.0, 32.0, -0.2],
		[Vector3(48, 0, 14), 24.0, 26.0, 32.0, 0.3],
		[Vector3(0, 0, -48), 42.0, 30.0, 22.0, 0.0],
	]
	for ri in ridges.size():
		var rd: Array = ridges[ri]
		slag_ridge(w, far, rd[0], float(rd[1]), float(rd[2]), float(rd[3]), float(rd[4]), "slate_ridge" if ri % 2 == 0 else "wet_earth")

	finish_layer(near, false)
	finish_layer(far, false)

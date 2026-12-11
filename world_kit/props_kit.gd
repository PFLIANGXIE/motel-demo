extends RefCounted
class_name PropsKit
## Reusable retro 3D Rust-Belt & Black Amber architectural props and environmental storytelling fixtures.

static func motel_bed(w: BaseLevel, pos: Vector3, yaw := 0.0) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	w.add_child(root)
	w.box(Vector3(0.0, 0.24, 0.0), Vector3(1.48, 0.32, 2.08), "motel_wood", false, root)
	w.box(Vector3(0.0, 0.48, 0.02), Vector3(1.42, 0.24, 1.98), "motel_carpet", false, root)
	w.box(Vector3(0.0, 0.64, -0.74), Vector3(1.18, 0.16, 0.38), "bone", false, root)
	w.box(Vector3(0.0, 0.68, -1.03), Vector3(1.52, 0.96, 0.09), "timber", false, root)
	w.collision(pos + Vector3.UP * 0.36, Vector3(1.52, 0.72, 2.12), Vector3(0.0, yaw, 0.0))

static func desk_lamp(w: BaseLevel, pos: Vector3, light_col := Color("ffc87a"), energy := 1.15) -> OmniLight3D:
	w.cylinder(pos + Vector3(0, 0.03, 0), 0.11, 0.05, "brass", null, 12)
	w.tube(pos + Vector3(0, 0.05, 0), pos + Vector3(0, 0.42, 0), 0.022, 0.022, "brass", null, 8)
	w.tube(pos + Vector3(0, 0.34, 0), pos + Vector3(0, 0.56, 0), 0.17, 0.10, "warm", null, 14)
	return w.light(pos + Vector3(0, 0.44, 0), light_col, energy, 4.4)

static func washer_unit(w: BaseLevel, pos: Vector3, yaw := 0.0, amber_leak := false) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	w.add_child(root)
	w.box(Vector3(0.0, 0.58, 0.0), Vector3(0.92, 1.16, 0.88), "bone", false, root)
	w.box(Vector3(0.0, 1.00, 0.44), Vector3(0.84, 0.22, 0.05), "steel", false, root)
	var rim := w.cylinder(Vector3(0.0, 0.52, 0.45), 0.32, 0.09, "coal", root, 18)
	rim.rotation.x = PI * 0.5
	var glass := w.cylinder(Vector3(0.0, 0.52, 0.49), 0.24, 0.05, "black_amber" if amber_leak else "glass", root, 16)
	glass.rotation.x = PI * 0.5
	if amber_leak:
		w.oval(Vector3(0.05, 0.04, 0.62), Vector3(0.65, 0.06, 0.52), "black_amber", root)
	w.collision(pos + Vector3.UP * 0.58, Vector3(0.96, 1.16, 0.92), Vector3(0.0, yaw, 0.0))

static func amber_cluster(w: BaseLevel, pos: Vector3, scale_v := Vector3.ONE, parent: Node3D = null, emit_light := false) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.scale = scale_v
	(parent if parent else w).add_child(root)
	w.oval(Vector3(0.0, 0.0, 0.0), Vector3(0.55, 0.95, 0.45), "black_amber", root, 12)
	w.oval(Vector3(-0.22, -0.25, 0.14), Vector3(0.42, 0.58, 0.36), "black_amber", root, 10)
	w.oval(Vector3(0.24, 0.28, -0.10), Vector3(0.36, 0.68, 0.32), "black_amber", root, 10)
	w.tube(Vector3(-0.14, -0.45, 0.08), Vector3(-0.26, 0.52, 0.16), 0.09, 0.03, "black_amber", root, 7)
	w.tube(Vector3(0.16, -0.38, -0.04), Vector3(0.32, 0.46, 0.12), 0.08, 0.025, "black_amber", root, 7)
	if emit_light:
		w.light(pos + Vector3(0.0, 0.2, 0.0), Color("f08e29"), 1.35, 5.2)
	return root

static func wall_clock(w: BaseLevel, pos: Vector3, rot_y := 0.0) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rot_y
	w.add_child(root)
	var rim := w.cylinder(Vector3.ZERO, 0.38, 0.09, "brass", root, 24)
	rim.rotation.x = PI * 0.5
	var face := w.cylinder(Vector3(0, 0, 0.045), 0.33, 0.03, "bone", root, 24)
	face.rotation.x = PI * 0.5
	for i in 12:
		var a := i * TAU / 12.0
		var t := w.box(Vector3(sin(a) * 0.27, cos(a) * 0.27, 0.068), Vector3(0.022, 0.055, 0.015), "coal", false, root)
		t.rotation.z = -a
	# Hands frozen at 10:42 — the moment the autumn ritual froze the town
	w.rod(Vector3(0, 0, 0.075), Vector3(-0.14, 0.12, 0.075), 0.028, "coal", root)
	w.rod(Vector3(0, 0, 0.082), Vector3(-0.18, -0.14, 0.082), 0.020, "red", root)

static func industrial_skyline(w: BaseLevel, center_z: float, x_start: float, count: int, spacing: float) -> void:
	for i in range(count):
		var x := x_start + i * spacing
		var h := 11.5 + float((i * 5) % 4) * 2.8
		var bw := 6.2 + float(i % 2) * 2.1
		w.box(Vector3(x, h * 0.5, center_z), Vector3(bw, h, 4.4), "brick" if i % 2 == 0 else "cladding")
		for row in 3:
			for col in 3:
				var wx := x - bw * 0.30 + col * (bw * 0.30)
				var wy := h - 1.5 - row * 2.1
				var lit := (i + row * 2 + col) % 5 == 0
				w.box(Vector3(wx, wy, center_z + (2.25 if center_z < 0.0 else -2.25)), Vector3(0.85, 1.05, 0.08), "neon_amber" if lit else "glass")
		if i % 2 == 0:
			# Rust-belt factory smokestack + aviation red beacon
			var sx := x + bw * 0.28
			w.tube(Vector3(sx, h, center_z), Vector3(sx, h + 7.5, center_z), 0.72, 0.44, "cement", null, 10)
			w.oval(Vector3(sx, h + 7.8, center_z), Vector3(0.32, 0.32, 0.32), "neon_red")

static func power_pole_line(w: BaseLevel, points: Array) -> void:
	for i in range(points.size()):
		var p: Vector3 = points[i]
		w.tube(p, p + Vector3.UP * 6.4, 0.13, 0.09, "motel_wood", null, 8)
		w.box(p + Vector3(0.0, 5.9, 0.0), Vector3(1.8, 0.12, 0.12), "motel_wood")
		if i + 1 < points.size():
			var next_p: Vector3 = points[i + 1]
			for side in [-0.72, 0.72]:
				var a := p + Vector3(side, 5.9, 0.0)
				var b := next_p + Vector3(side, 5.9, 0.0)
				var mid := (a + b) * 0.5 - Vector3.UP * 0.65
				w.rod(a, mid, 0.026, "coal")
				w.rod(mid, b, 0.026, "coal")

static func neon_motel_pylon(w: BaseLevel, pos: Vector3) -> OmniLight3D:
	# Iconic roadside Rust-Belt motel pylon sign
	w.tube(pos, pos + Vector3.UP * 7.2, 0.14, 0.12, "rust_iron", null, 8)
	w.tube(pos + Vector3(1.7, 0.0, 0.0), pos + Vector3(1.7, 7.2, 0.0), 0.14, 0.12, "rust_iron", null, 8)
	w.box(pos + Vector3(0.85, 5.8, 0.0), Vector3(2.9, 1.55, 0.32), "coal")
	w.box(pos + Vector3(0.85, 5.8, 0.18), Vector3(2.65, 1.25, 0.06), "neon_red")
	w.box(pos + Vector3(0.85, 5.8, -0.18), Vector3(2.65, 1.25, 0.06), "neon_red")
	w.box(pos + Vector3(0.85, 4.55, 0.0), Vector3(2.3, 0.52, 0.24), "coal")
	w.box(pos + Vector3(0.85, 4.55, 0.14), Vector3(2.05, 0.30, 0.05), "neon_amber")
	w.box(pos + Vector3(0.85, 4.55, -0.14), Vector3(2.05, 0.30, 0.05), "neon_amber")
	# Decorative horizontal bars creating retro motel signage silhouette
	for y_off in [-0.35, 0.35]:
		w.box(pos + Vector3(0.85, 5.8 + y_off, 0.22), Vector3(2.4, 0.09, 0.04), "coal")
	w.light(pos + Vector3(0.85, 4.6, 0.6), Color("ffa447"), 1.6, 7.5)
	return w.light(pos + Vector3(0.85, 5.8, 0.8), Color("ff4d3b"), 2.4, 11.5)

static func mine_tram_car(w: BaseLevel, pos: Vector3, yaw := 0.0) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	w.add_child(root)
	# Tracks underneath
	for x in [-0.65, 0.65]:
		w.box(Vector3(x, 0.05, 0.0), Vector3(0.08, 0.10, 9.5), "steel", false, root)
	for i in 12:
		w.box(Vector3(0.0, 0.02, -4.4 + i * 0.8), Vector3(1.9, 0.05, 0.18), "motel_wood", false, root)
	# Heavy iron body + amber windows + roof pantograph
	w.box(Vector3(0.0, 1.48, 0.0), Vector3(2.15, 2.35, 5.4), "rust_iron", false, root)
	w.box(Vector3(0.0, 2.74, 0.0), Vector3(2.28, 0.22, 5.55), "coal", false, root)
	for z in [-1.5, 0.0, 1.5]:
		for side in [-1.09, 1.09]:
			w.box(Vector3(side, 1.78, z), Vector3(0.06, 0.78, 1.05), "window", false, root)
	# Front & rear amber headlights
	for z_end in [-2.72, 2.72]:
		var lamp := w.cylinder(Vector3(0.0, 1.08, z_end), 0.18, 0.08, "neon_amber", root, 14)
		lamp.rotation.x = PI * 0.5
	w.collision(pos + Vector3.UP * 1.45, Vector3(2.25, 2.8, 5.5), Vector3(0.0, yaw, 0.0))

static func wall_globe_sconce(w: BaseLevel, pos: Vector3, normal_dir: Vector3, color := Color("fff0d4"), energy := 1.45, reach := 6.0) -> OmniLight3D:
	# Iconic brass backplate + frosted white globe sconce (like classic retro horror corridors)
	var base := w.cylinder(pos, 0.14, 0.05, "brass", null, 12)
	if absf(normal_dir.x) > 0.5:
		base.rotation.z = PI * 0.5
	else:
		base.rotation.x = PI * 0.5
	w.tube(pos, pos + normal_dir * 0.14, 0.025, 0.025, "coal", null, 8)
	w.oval(pos + normal_dir * 0.21, Vector3(0.24, 0.24, 0.24), "warm", null, 12)
	return w.light(pos + normal_dir * 0.34, color, energy, reach)

static func ceiling_pendant_cone(w: BaseLevel, pos: Vector3, light_col := Color("f0e2c0"), energy := 2.6, reach := 8.5, shadows := true) -> SpotLight3D:
	# Single harsh overhead bulb casting a circular pool on dark tiled floors
	w.tube(pos + Vector3(0, 0.55, 0), pos + Vector3(0, 0.12, 0), 0.025, 0.025, "coal", null, 6)
	w.cylinder(pos + Vector3(0, 0.12, 0), 0.24, 0.06, "coal", null, 12)
	w.oval(pos + Vector3(0, 0.03, 0), Vector3(0.14, 0.14, 0.14), "warm", null, 10)
	return w.spot_light(pos, pos + Vector3.DOWN * 3.2, light_col, energy, reach, 58.0, shadows)

static func folding_chair(w: BaseLevel, pos: Vector3, yaw := 0.0, mat := "blue") -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	w.add_child(root)
	w.box(Vector3(0.0, 0.44, 0.0), Vector3(0.46, 0.05, 0.44), mat, false, root)
	w.box(Vector3(0.0, 0.74, -0.20), Vector3(0.46, 0.42, 0.05), mat, false, root)
	for x in [-0.20, 0.20]:
		w.tube(Vector3(x, 0.0, 0.18), Vector3(x, 0.44, 0.18), 0.018, 0.018, "coal", root, 6)
		w.tube(Vector3(x, 0.0, -0.18), Vector3(x, 0.90, -0.20), 0.018, 0.018, "coal", root, 6)

static func ritual_seal_decal(w: BaseLevel, pos: Vector3, size := 2.0, vertical := false, rot_y := 0.0) -> MeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = Vector2(size, size)
	var m := MeshInstance3D.new()
	m.mesh = quad
	m.material_override = w.palette["ritual_circle"]
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(m)
	m.position = pos
	if vertical:
		m.rotation.y = rot_y
	else:
		m.rotation.x = -PI * 0.5
		m.rotation.y = rot_y
	return m

static func dining_table_set(w: BaseLevel, pos: Vector3) -> void:
	w.cylinder(pos + Vector3(0, 0.72, 0), 0.78, 0.07, "mahogany", null, 14)
	w.cylinder(pos + Vector3(0, 0.36, 0), 0.10, 0.72, "mahogany", null, 10)
	w.cylinder(pos + Vector3(0, 0.04, 0), 0.42, 0.06, "mahogany", null, 12)
	w.collision(pos + Vector3(0, 0.40, 0), Vector3(1.5, 0.80, 1.5))
	for i in 4:
		var a := i * PI * 0.5 + 0.35
		var cp := pos + Vector3(cos(a) * 1.08, 0.0, sin(a) * 1.08)
		folding_chair(w, cp, atan2(-cos(a), -sin(a)), "motel_wood")


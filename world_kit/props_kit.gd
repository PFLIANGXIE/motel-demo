extends RefCounted
class_name PropsKit
## Audited, multi-part retro 3D props for Amberfall (every fixture grounded, beveled and layered).

# ---------------------------------------------------------------- lighting fixtures

static func wall_globe_sconce(w: BaseLevel, pos: Vector3, normal_dir: Vector3, color := Color("fff0d4"), energy := 1.45, reach := 6.0) -> OmniLight3D:
	var n := normal_dir.normalized()
	var root := Node3D.new()
	root.position = pos
	root.basis = Basis.looking_at(n, Vector3.UP)
	w.add_child(root)
	# Local -Z points along `n` (outward from the wall)
	var plate := w.cylinder(Vector3(0, 0, -0.022), 0.135, 0.036, "gilded", root, 16)
	plate.rotation.x = PI * 0.5
	var ring := w.torus(Vector3(0, 0, -0.036), 0.095, 0.125, "brass", root, Vector3(PI * 0.5, 0, 0))
	ring.scale = Vector3(1.0, 1.0, 0.7)
	# Curved swan-neck brass arm extending out and slightly up
	w.tube(Vector3(0, 0, -0.035), Vector3(0, -0.04, -0.14), 0.020, 0.018, "brass", root, 8)
	w.tube(Vector3(0, -0.04, -0.14), Vector3(0, 0.05, -0.21), 0.018, 0.024, "brass", root, 8)
	# Fluted brass cup + frosted glass globe
	w.cone(Vector3(0, 0.08, -0.21), 0.032, 0.068, 0.065, "gilded", root, 12)
	w.oval(Vector3(0, 0.19, -0.21), Vector3(0.22, 0.23, 0.22), "warm", root, 14)
	return w.light(pos + n * 0.34 + Vector3.UP * 0.16, color, energy, reach)

static func ceiling_pendant_cone(w: BaseLevel, pos: Vector3, light_col := Color("f0e2c0"), energy := 2.6, reach := 8.5, shadows := true, ceiling_y := -999.0, shade_mat := "enamel_green") -> SpotLight3D:
	var top_y := ceiling_y if ceiling_y > -500.0 else pos.y + 0.52
	var stem_h := maxf(0.18, top_y - pos.y - 0.14)
	# Ceiling canopy & conduit stem
	w.cone(Vector3(pos.x, top_y - 0.03, pos.z), 0.04, 0.12, 0.06, "coal", null, 12)
	w.tube(Vector3(pos.x, top_y - 0.05, pos.z), Vector3(pos.x, pos.y + 0.16, pos.z), 0.016, 0.016, "coal", null, 8)
	# Vented socket housing + brass ring
	w.cylinder(Vector3(pos.x, pos.y + 0.14, pos.z), 0.052, 0.09, "brass", null, 10)
	# Wide flared industrial enamel shade
	w.cone(Vector3(pos.x, pos.y + 0.06, pos.z), 0.26, 0.075, 0.13, shade_mat, null, 16)
	w.torus(Vector3(pos.x, pos.y, pos.z), 0.245, 0.265, "coal")
	# Warm glowing Edison bulb tucked under shade
	w.oval(Vector3(pos.x, pos.y - 0.01, pos.z), Vector3(0.10, 0.13, 0.10), "warm", null, 12)
	return w.spot_light(Vector3(pos.x, pos.y - 0.04, pos.z), Vector3(pos.x, pos.y - 3.4, pos.z), light_col, energy, reach, 58.0, shadows)

static func desk_lamp(w: BaseLevel, pos: Vector3, light_col := Color("ffc87a"), energy := 1.45) -> OmniLight3D:
	# Weighted stepped brass base
	w.cylinder(pos + Vector3(0, 0.016, 0), 0.115, 0.032, "brass", null, 14)
	w.cone(pos + Vector3(0, 0.042, 0), 0.095, 0.042, 0.030, "gilded", null, 14)
	w.box(pos + Vector3(0.055, 0.042, 0.04), Vector3(0.025, 0.024, 0.025), "coal") # toggle button
	# Curved arched neck
	w.tube(pos + Vector3(0, 0.05, 0), pos + Vector3(-0.02, 0.30, 0), 0.016, 0.014, "brass", null, 8)
	w.tube(pos + Vector3(-0.02, 0.30, 0), pos + Vector3(0.03, 0.44, 0), 0.014, 0.014, "brass", null, 8)
	w.oval(pos + Vector3(0.03, 0.44, 0), Vector3(0.045, 0.045, 0.045), "gilded", null, 8)
	# Vintage flared shade + glowing bulb underneath
	w.cone(pos + Vector3(0.03, 0.39, 0), 0.165, 0.072, 0.13, "enamel_green", null, 16)
	w.torus(pos + Vector3(0.03, 0.325, 0), 0.155, 0.17, "gilded")
	w.oval(pos + Vector3(0.03, 0.33, 0), Vector3(0.075, 0.085, 0.075), "warm", null, 10)
	return w.light(pos + Vector3(0.04, 0.31, 0), light_col, energy, 4.6)

# ---------------------------------------------------------------- reception & room furniture

static func reception_counter(w: BaseLevel, pos: Vector3, yaw := 0.0, length := 3.6) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	w.add_child(root)
	var depth := 0.88
	var h := 1.06
	# Plinth kickplate
	w.box(Vector3(0.0, 0.07, 0.0), Vector3(depth - 0.08, 0.14, length - 0.06), "coal", false, root)
	# Core cabinet
	w.box(Vector3(0.0, h * 0.5, 0.0), Vector3(depth, h, length), "mahogany", false, root)
	# Recessed decorative front panels on +X guest face
	var panels := maxi(2, int(round(length / 0.85)))
	var step := (length - 0.24) / panels
	for i in panels:
		var zc := -length * 0.5 + 0.12 + step * (i + 0.5)
		w.box(Vector3(depth * 0.5 + 0.015, 0.56, zc), Vector3(0.03, 0.66, step - 0.14), "motel_wood", false, root)
		w.box(Vector3(depth * 0.5 + 0.028, 0.56, zc), Vector3(0.016, 0.52, step - 0.28), "mahogany", false, root)
	# Pilaster strips between panels
	for i in range(panels + 1):
		var zp := -length * 0.5 + 0.12 + step * i
		w.box(Vector3(depth * 0.5 + 0.025, 0.56, zp), Vector3(0.05, 0.86, 0.08), "mahogany", false, root)
	# Brass guest footrail + floor brackets
	var rail_x := depth * 0.5 + 0.16
	w.tube(Vector3(rail_x, 0.16, -length * 0.45), Vector3(rail_x, 0.16, length * 0.45), 0.022, 0.022, "brass", root, 10)
	for zb in [-length * 0.4, 0.0, length * 0.4]:
		w.tube(Vector3(rail_x, 0.0, zb), Vector3(rail_x, 0.16, zb), 0.016, 0.016, "brass", root, 8)
		w.tube(Vector3(depth * 0.5, 0.16, zb), Vector3(rail_x, 0.16, zb), 0.016, 0.016, "brass", root, 8)
	# Stepped beveled cream stone countertop
	w.box(Vector3(0.03, h + 0.025, 0.0), Vector3(depth + 0.14, 0.05, length + 0.12), "cream", false, root)
	w.box(Vector3(0.04, h + 0.058, 0.0), Vector3(depth + 0.18, 0.032, length + 0.16), "porcelain", false, root)
	# Brass service call bell on guest edge
	w.cylinder(Vector3(0.30, h + 0.082, -0.55), 0.058, 0.018, "coal", root, 12)
	w.oval(Vector3(0.30, h + 0.105, -0.55), Vector3(0.105, 0.065, 0.105), "gilded", root, 12)
	w.cylinder(Vector3(0.30, h + 0.142, -0.55), 0.014, 0.016, "brass", root, 8)
	# Vintage black rotary telephone on counter
	rotary_phone(w, Vector3(-0.08, h + 0.074, 0.72), 0.25, root)
	w.collision(pos + Vector3.UP * (h * 0.55), Vector3(depth + 0.18, h + 0.10, length + 0.12), Vector3(0.0, yaw, 0.0))

static func rotary_phone(w: BaseLevel, pos: Vector3, rot_y := 0.0, parent: Node3D = null) -> void:
	var r := Node3D.new()
	r.position = pos
	r.rotation.y = rot_y
	(parent if parent else w).add_child(r)
	w.box(Vector3(0, 0.045, 0), Vector3(0.18, 0.09, 0.22), "coal", false, r)
	w.box(Vector3(0, 0.095, -0.02), Vector3(0.15, 0.05, 0.14), "coal", false, r)
	# Rotary dial wheel tilted forward
	var dial := w.cylinder(Vector3(0, 0.085, 0.075), 0.056, 0.016, "porcelain", r, 14)
	dial.rotation.x = 0.85
	var center := w.cylinder(Vector3(0, 0.092, 0.082), 0.025, 0.012, "brass", r, 10)
	center.rotation.x = 0.85
	# Cradle prongs & handset
	for sx in [-0.055, 0.055]:
		w.box(Vector3(sx, 0.135, -0.02), Vector3(0.018, 0.045, 0.035), "brass", false, r)
	w.capsule(Vector3(-0.10, 0.16, -0.02), Vector3(0.10, 0.16, -0.02), 0.022, "coal", r)
	for sx in [-0.105, 0.105]:
		var cup := w.cylinder(Vector3(sx, 0.145, -0.02), 0.036, 0.045, "coal", r, 10)
		cup.rotation.z = 0.35 if sx < 0 else -0.35

static func key_pigeonhole_rack(w: BaseLevel, pos: Vector3, rot_y := 0.0) -> void:
	var r := Node3D.new()
	r.position = pos
	r.rotation.y = rot_y
	w.add_child(r)
	# Moulded mahogany cabinet back + stepped cornice
	w.box(Vector3(0, 0, -0.04), Vector3(1.36, 1.06, 0.06), "mahogany", false, r)
	w.box(Vector3(0, 0.55, 0.04), Vector3(1.44, 0.06, 0.20), "mahogany", false, r)
	w.box(Vector3(0, -0.54, 0.04), Vector3(1.42, 0.05, 0.18), "mahogany", false, r)
	# Grid of mail cubbies (5 cols x 3 rows) with hanging brass key tags
	for c in range(6):
		var x := -0.64 + c * 0.256
		w.box(Vector3(x, 0.0, 0.03), Vector3(0.024, 1.04, 0.16), "timber", false, r)
	for row in range(4):
		var y := -0.49 + row * 0.326
		w.box(Vector3(0.0, y, 0.03), Vector3(1.30, 0.024, 0.16), "timber", false, r)
	for row in 3:
		for col in 5:
			var x := -0.51 + col * 0.256
			var y := -0.33 + row * 0.326
			w.box(Vector3(x, y + 0.10, 0.00), Vector3(0.07, 0.03, 0.01), "gilded", false, r)
			if (row + col) % 3 != 0:
				w.box(Vector3(x, y - 0.01, 0.01), Vector3(0.035, 0.08, 0.012), "brass", false, r)
			if (row * 5 + col) in [2, 6, 11]:
				w.box(Vector3(x, y - 0.10, 0.04), Vector3(0.14, 0.025, 0.10), "paper", false, r)

static func wall_clock(w: BaseLevel, pos: Vector3, rot_y := 0.0) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rot_y
	w.add_child(root)
	# Stepped wooden outer case + beveled brass bezel ring
	var outer := w.cylinder(Vector3(0, 0, 0.035), 0.42, 0.07, "mahogany", root, 24)
	outer.rotation.x = PI * 0.5
	w.torus(Vector3(0, 0, 0.075), 0.335, 0.395, "gilded", root, Vector3(PI * 0.5, 0, 0))
	var face := w.cylinder(Vector3(0, 0, 0.062), 0.345, 0.02, "porcelain", root, 24)
	face.rotation.x = PI * 0.5
	for i in 12:
		var a := i * TAU / 12.0
		var major := i % 3 == 0
		var t := w.box(Vector3(sin(a) * 0.275, cos(a) * 0.275, 0.076), Vector3(0.026 if major else 0.015, 0.068 if major else 0.045, 0.01), "coal", false, root)
		t.rotation.z = -a
	# Central brass boss & hands frozen at 10:42
	var pin := w.cylinder(Vector3(0, 0, 0.088), 0.024, 0.022, "brass", root, 10)
	pin.rotation.x = PI * 0.5
	w.rod(Vector3(0, 0, 0.083), Vector3(-0.15, 0.125, 0.083), 0.024, "coal", root)
	w.rod(Vector3(0, 0, 0.090), Vector3(-0.20, -0.155, 0.090), 0.016, "red", root)

static func dining_table_set(w: BaseLevel, pos: Vector3) -> void:
	# Circular beveled mahogany table with turned pedestal & 4 curved splayed feet
	w.cylinder(pos + Vector3(0, 0.725, 0), 0.80, 0.048, "mahogany", null, 20)
	w.torus(pos + Vector3(0, 0.725, 0), 0.775, 0.815, "gilded")
	w.cylinder(pos + Vector3(0, 0.68, 0), 0.68, 0.055, "motel_wood", null, 16)
	# Turned central pedestal column
	w.cylinder(pos + Vector3(0, 0.38, 0), 0.075, 0.56, "mahogany", null, 12)
	w.oval(pos + Vector3(0, 0.42, 0), Vector3(0.20, 0.16, 0.20), "mahogany", null, 12)
	w.oval(pos + Vector3(0, 0.22, 0), Vector3(0.24, 0.12, 0.24), "mahogany", null, 12)
	for i in 4:
		var a := i * PI * 0.5 + PI * 0.25
		var foot_end := pos + Vector3(cos(a) * 0.48, 0.03, sin(a) * 0.48)
		w.tube(pos + Vector3(cos(a) * 0.08, 0.19, sin(a) * 0.08), foot_end, 0.048, 0.030, "mahogany", null, 8)
		w.oval(foot_end + Vector3(0, -0.01, 0), Vector3(0.06, 0.04, 0.06), "brass", null, 8)
	w.collision(pos + Vector3(0, 0.38, 0), Vector3(1.56, 0.76, 1.56))

	# 4 detailed wooden dining chairs with splayed legs & slatted arched backs
	for i in 4:
		var a := i * PI * 0.5 + 0.35
		var cp := pos + Vector3(cos(a) * 1.12, 0.0, sin(a) * 1.12)
		vintage_wood_chair(w, cp, atan2(-cos(a), -sin(a)))

	# Tabletop props: porcelain mug with C-handle + brass ashtray
	var mp := pos + Vector3(0.16, 0.75, 0.16)
	w.cylinder(mp + Vector3(0, 0.055, 0), 0.048, 0.11, "porcelain", null, 12)
	w.cylinder(mp + Vector3(0, 0.106, 0), 0.038, 0.012, "coal", null, 10) # dark coffee residue
	w.torus(mp + Vector3(0.052, 0.056, 0), 0.022, 0.032, "porcelain", null, Vector3(0, 0, PI * 0.5))
	w.cylinder(pos + Vector3(-0.26, 0.762, 0.24), 0.068, 0.024, "brass", null, 12)
	w.cylinder(pos + Vector3(-0.26, 0.772, 0.24), 0.052, 0.010, "coal", null, 10)

static func vintage_wood_chair(w: BaseLevel, pos: Vector3, yaw := 0.0, mat := "mahogany") -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	w.add_child(root)
	# 4 slightly splayed turned legs
	w.tube(Vector3(-0.20, 0.0, 0.20), Vector3(-0.18, 0.44, 0.17), 0.018, 0.024, mat, root, 8)
	w.tube(Vector3(0.20, 0.0, 0.20), Vector3(0.18, 0.44, 0.17), 0.018, 0.024, mat, root, 8)
	w.tube(Vector3(-0.20, 0.0, -0.22), Vector3(-0.18, 0.92, -0.19), 0.018, 0.022, mat, root, 8)
	w.tube(Vector3(0.20, 0.0, -0.22), Vector3(0.18, 0.92, -0.19), 0.018, 0.022, mat, root, 8)
	# H-stretchers
	w.tube(Vector3(-0.19, 0.16, 0.19), Vector3(-0.19, 0.16, -0.20), 0.012, 0.012, mat, root, 6)
	w.tube(Vector3(0.19, 0.16, 0.19), Vector3(0.19, 0.16, -0.20), 0.012, 0.012, mat, root, 6)
	w.tube(Vector3(-0.19, 0.16, 0.0), Vector3(0.19, 0.16, 0.0), 0.012, 0.012, mat, root, 6)
	# Contoured wooden seat + upholstered dark cushion
	w.box(Vector3(0.0, 0.44, -0.01), Vector3(0.44, 0.042, 0.42), mat, false, root)
	w.box(Vector3(0.0, 0.47, -0.01), Vector3(0.38, 0.026, 0.36), "motel_carpet", false, root)
	# Top crest rail & 3 vertical back spindles
	w.box(Vector3(0.0, 0.89, -0.19), Vector3(0.42, 0.085, 0.036), mat, false, root)
	for sx in [-0.10, 0.0, 0.10]:
		w.tube(Vector3(sx, 0.46, -0.18), Vector3(sx, 0.86, -0.19), 0.013, 0.013, mat, root, 6)

static func folding_chair(w: BaseLevel, pos: Vector3, yaw := 0.0, mat := "blue") -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	w.add_child(root)
	# Authentic cross-braced tubular steel folding chair
	for sx in [-0.21, 0.21]:
		w.tube(Vector3(sx, 0.0, 0.20), Vector3(sx, 0.86, -0.20), 0.014, 0.014, "chrome", root, 8)
		w.tube(Vector3(sx, 0.0, -0.21), Vector3(sx, 0.44, 0.14), 0.014, 0.014, "chrome", root, 8)
	# Lower stabilizing bar & hinge pins
	w.tube(Vector3(-0.21, 0.14, -0.14), Vector3(0.21, 0.14, -0.14), 0.011, 0.011, "chrome", root, 6)
	w.tube(Vector3(-0.21, 0.14, 0.14), Vector3(0.21, 0.14, 0.14), 0.011, 0.011, "chrome", root, 6)
	# Slightly reclined metal seat pan & curved backrest
	var seat := w.box(Vector3(0.0, 0.44, 0.01), Vector3(0.42, 0.032, 0.40), mat, false, root)
	seat.rotation.x = -0.05
	var back := w.box(Vector3(0.0, 0.76, -0.16), Vector3(0.42, 0.24, 0.032), mat, false, root)
	back.rotation.x = -0.22

static func washer_unit(w: BaseLevel, pos: Vector3, yaw := 0.0, amber_leak := false) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	w.add_child(root)
	# 4 rubber leveling feet grounded at y=0
	for sx in [-0.38, 0.38]:
		for sz in [-0.34, 0.34]:
			w.cylinder(Vector3(sx, 0.025, sz), 0.04, 0.05, "rubber", root, 8)
	# Main enameled body + beveled top lip
	w.box(Vector3(0.0, 0.56, 0.0), Vector3(0.90, 1.02, 0.84), "bone", false, root)
	w.box(Vector3(0.0, 1.09, 0.0), Vector3(0.92, 0.045, 0.86), "steel", false, root)
	# Sloped rear vintage control console with coin box & chrome rotary dials
	w.box(Vector3(0.0, 1.19, -0.32), Vector3(0.90, 0.18, 0.20), "steel", false, root)
	w.box(Vector3(-0.24, 1.21, -0.21), Vector3(0.24, 0.10, 0.04), "coal", false, root)
	for dx in [0.06, 0.20, 0.34]:
		var knob := w.cylinder(Vector3(dx, 1.20, -0.20), 0.034, 0.032, "chrome", root, 10)
		knob.rotation.x = PI * 0.5
	# Detergent drawer on top-left front
	w.box(Vector3(-0.24, 0.96, 0.43), Vector3(0.32, 0.12, 0.03), "porcelain", false, root)
	w.box(Vector3(-0.24, 0.96, 0.45), Vector3(0.14, 0.025, 0.025), "chrome", false, root)
	# Deep recessed chrome porthole bezel + inner glass drum + latch handle
	w.torus(Vector3(0.0, 0.50, 0.43), 0.255, 0.325, "chrome", root, Vector3(PI * 0.5, 0, 0))
	var drum := w.cylinder(Vector3(0.0, 0.50, 0.405), 0.25, 0.05, "black_amber" if amber_leak else "glass", root, 16)
	drum.rotation.x = PI * 0.5
	w.box(Vector3(0.31, 0.50, 0.455), Vector3(0.045, 0.12, 0.04), "coal", false, root)
	if amber_leak:
		amber_cluster(w, Vector3(0.04, 0.08, 0.56), Vector3(0.72, 0.32, 0.65), root, false)
		w.tube(Vector3(0.06, 0.26, 0.46), Vector3(0.08, 0.06, 0.52), 0.035, 0.018, "black_amber", root, 6)
		w.tube(Vector3(-0.08, 0.24, 0.45), Vector3(-0.10, 0.05, 0.50), 0.025, 0.014, "black_amber", root, 6)
	w.collision(pos + Vector3.UP * 0.60, Vector3(0.94, 1.20, 0.90), Vector3(0.0, yaw, 0.0))

# ---------------------------------------------------------------- Black Amber crystalline formations

static func amber_cluster(w: BaseLevel, pos: Vector3, scale_v := Vector3.ONE, parent: Node3D = null, emit_light := false) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.scale = scale_v
	(parent if parent else w).add_child(root)
	# Faceted hexagonal crystal shards & organic resin veins (no simple round spheres!)
	var shards := [
		[Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.82, 0.04), 0.24, 0.05],
		[Vector3(-0.22, -0.18, 0.12), Vector3(-0.46, 0.42, 0.24), 0.18, 0.04],
		[Vector3(0.22, -0.14, -0.06), Vector3(0.48, 0.48, 0.14), 0.17, 0.035],
		[Vector3(-0.06, 0.10, 0.18), Vector3(-0.16, 0.68, 0.42), 0.15, 0.03],
		[Vector3(0.14, -0.35, 0.14), Vector3(0.24, -0.78, 0.20), 0.13, 0.025],
		[Vector3(-0.18, -0.30, 0.08), Vector3(-0.28, -0.72, 0.16), 0.12, 0.02],
	]
	for sh in shards:
		w.tube(sh[0], sh[1], float(sh[2]), float(sh[3]), "black_amber", root, 6)
	# Dark resin crust collar binding the shards together
	w.cone(Vector3(0.0, -0.18, 0.06), 0.34, 0.16, 0.36, "amber_crust", root, 7)
	if emit_light:
		w.light(pos + Vector3(0.0, 0.22, 0.0), Color("f08e29"), 1.35, 5.2)
	return root

# ---------------------------------------------------------------- industrial, exterior & B1 props

static func gas_pump(w: BaseLevel, pos: Vector3, yaw := 0.0) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	w.add_child(root)
	# Raised concrete curb island
	w.box(Vector3(0, 0.07, 0), Vector3(1.05, 0.14, 0.90), "cement", false, root)
	# Vintage red enameled dispenser cabinet + stainless trim band
	w.box(Vector3(0, 0.84, 0), Vector3(0.68, 1.40, 0.52), "red", false, root)
	w.box(Vector3(0, 0.84, 0), Vector3(0.71, 0.06, 0.55), "chrome", false, root)
	# Stepped rounded crown + vintage lit globe badge on top
	w.box(Vector3(0, 1.59, 0), Vector3(0.60, 0.12, 0.46), "coal", false, root)
	var badge := w.cylinder(Vector3(0, 1.79, 0), 0.20, 0.10, "warm", root, 16)
	badge.rotation.x = PI * 0.5
	w.torus(Vector3(0, 1.79, 0), 0.19, 0.22, "red", root, Vector3(PI * 0.5, 0, 0))
	# Recessed dial window on both front & back
	for sz in [-0.265, 0.265]:
		w.box(Vector3(0, 1.24, sz), Vector3(0.50, 0.34, 0.03), "chrome", false, root)
		w.box(Vector3(0, 1.24, sz + signf(sz) * 0.012), Vector3(0.42, 0.26, 0.02), "porcelain", false, root)
		w.box(Vector3(0, 1.28, sz + signf(sz) * 0.024), Vector3(0.32, 0.06, 0.01), "coal", false, root)
	# Side nozzle holster, curved rubber hose & metal trigger nozzle
	w.box(Vector3(0.36, 1.15, 0.0), Vector3(0.08, 0.22, 0.14), "chrome", false, root)
	w.tube(Vector3(0.36, 1.12, 0.0), Vector3(0.52, 0.65, 0.08), 0.022, 0.022, "rubber", root, 8)
	w.tube(Vector3(0.52, 0.65, 0.08), Vector3(0.48, 0.28, 0.04), 0.022, 0.022, "rubber", root, 8)
	w.tube(Vector3(0.48, 0.28, 0.04), Vector3(0.36, 0.52, -0.04), 0.022, 0.022, "rubber", root, 8)
	w.collision(pos + Vector3.UP * 0.90, Vector3(0.85, 1.80, 0.72), Vector3(0.0, yaw, 0.0))

static func breaker_cabinet(w: BaseLevel, pos: Vector3, rot_y := 0.0) -> MeshInstance3D:
	var r := Node3D.new()
	r.position = pos
	r.rotation.y = rot_y
	w.add_child(r)
	# Heavy steel wall cabinet + beveled door lip
	w.box(Vector3(0, 0, 0.12), Vector3(0.88, 1.18, 0.24), "steel", false, r)
	w.box(Vector3(0, 0, 0.25), Vector3(0.80, 1.08, 0.04), "coal", false, r)
	# Twin vertical copper/steel conduit pipes rising above cabinet + wall clamps
	for cx in [-0.24, 0.24]:
		w.tube(Vector3(cx, 0.58, 0.10), Vector3(cx, 1.65, 0.10), 0.032, 0.032, "copper", r, 8)
		w.box(Vector3(cx, 1.05, 0.06), Vector3(0.11, 0.045, 0.10), "brass", false, r)
		w.cone(Vector3(cx, 0.64, 0.10), 0.052, 0.040, 0.09, "porcelain", r, 10)
	# Twin analog voltmeter dials on upper panel
	for dx in [-0.18, 0.18]:
		var bezel := w.cylinder(Vector3(dx, 0.24, 0.275), 0.11, 0.028, "brass", r, 14)
		bezel.rotation.x = PI * 0.5
		var dial := w.cylinder(Vector3(dx, 0.24, 0.286), 0.09, 0.015, "porcelain", r, 14)
		dial.rotation.x = PI * 0.5
		w.rod(Vector3(dx, 0.22, 0.296), Vector3(dx + 0.055, 0.275, 0.296), 0.012, "red", r)
	# Heavy right-side knife-switch lever handle
	w.tube(Vector3(0.45, -0.05, 0.14), Vector3(0.56, -0.05, 0.14), 0.024, 0.024, "chrome", r, 8)
	w.tube(Vector3(0.56, -0.05, 0.14), Vector3(0.56, 0.24, 0.20), 0.020, 0.020, "chrome", r, 8)
	w.cylinder(Vector3(0.56, 0.27, 0.21), 0.032, 0.12, "red", r, 10)
	# Top warning light housing & lens (returned so Mechanism can swap material!)
	w.box(Vector3(0, 0.44, 0.27), Vector3(0.32, 0.18, 0.06), "coal", false, r)
	return w.box(Vector3(0, 0.44, 0.295), Vector3(0.24, 0.11, 0.04), "neon_red", false, r)

static func darkroom_enlarger(w: BaseLevel, pos: Vector3, yaw := 0.0) -> void:
	var r := Node3D.new()
	r.position = pos
	r.rotation.y = yaw
	w.add_child(r)
	# Laminated baseboard + chrome inclined post
	w.box(Vector3(0, 0.02, 0), Vector3(0.54, 0.04, 0.48), "mahogany", false, r)
	w.box(Vector3(0, 0.045, 0.04), Vector3(0.32, 0.01, 0.24), "paper", false, r)
	w.tube(Vector3(0, 0.04, -0.18), Vector3(0, 0.78, -0.08), 0.022, 0.022, "chrome", r, 10)
	# Lamp housing, tapered bellows cone & lens barrel
	w.cylinder(Vector3(0, 0.68, 0.04), 0.11, 0.18, "coal", r, 12)
	w.cone(Vector3(0, 0.51, 0.04), 0.045, 0.105, 0.17, "rubber", r, 8)
	w.cylinder(Vector3(0, 0.40, 0.04), 0.038, 0.08, "brass", r, 10)
	w.tube(Vector3(0, 0.56, -0.10), Vector3(0, 0.56, 0.04), 0.022, 0.022, "steel", r, 8)

static func mine_tram_car(w: BaseLevel, pos: Vector3, yaw := 0.0) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	w.add_child(root)
	# Gravel ballast bed, timber sleepers & steel I-rails
	w.box(Vector3(0.0, 0.02, 0.0), Vector3(2.4, 0.04, 11.0), "dark_concrete", false, root)
	for i in 15:
		w.box(Vector3(0.0, 0.05, -5.2 + i * 0.74), Vector3(2.0, 0.06, 0.18), "motel_wood", false, root)
	for x in [-0.66, 0.66]:
		w.box(Vector3(x, 0.11, 0.0), Vector3(0.075, 0.09, 11.0), "steel", false, root)
	# Cast-iron wheel bogies & axles
	for z_axle in [-1.9, -1.1, 1.1, 1.9]:
		w.tube(Vector3(-0.74, 0.32, z_axle), Vector3(0.74, 0.32, z_axle), 0.045, 0.045, "coal", root, 8)
		for wx in [-0.66, 0.66]:
			var wh := w.cylinder(Vector3(wx, 0.32, z_axle), 0.24, 0.07, "coal", root, 14)
			wh.rotation.z = PI * 0.5
	# Heavy steel undercarriage frame + cowcatcher bumpers
	w.box(Vector3(0.0, 0.54, 0.0), Vector3(2.10, 0.22, 5.75), "coal", false, root)
	for z_end in [-2.92, 2.92]:
		w.box(Vector3(0.0, 0.44, z_end), Vector3(1.95, 0.24, 0.16), "rust_iron", false, root)
	# Riveted rusted car body with lower trim belt
	w.box(Vector3(0.0, 1.62, 0.0), Vector3(2.14, 1.96, 5.45), "rust_iron", false, root)
	w.box(Vector3(0.0, 1.18, 0.0), Vector3(2.20, 0.10, 5.52), "brass", false, root)
	# Stepped clerestory roof + diamond pantograph reaching overhead cable
	w.box(Vector3(0.0, 2.66, 0.0), Vector3(2.28, 0.16, 5.64), "coal", false, root)
	w.box(Vector3(0.0, 2.84, 0.0), Vector3(1.48, 0.20, 4.70), "steel", false, root)
	w.rod(Vector3(0.0, 2.94, -0.55), Vector3(0.0, 3.24, -0.15), 0.032, "chrome", root)
	w.rod(Vector3(0.0, 2.94, 0.55), Vector3(0.0, 3.24, 0.15), 0.032, "chrome", root)
	w.rod(Vector3(0.0, 3.24, -0.15), Vector3(0.0, 3.52, -0.02), 0.026, "chrome", root)
	w.rod(Vector3(0.0, 3.24, 0.15), Vector3(0.0, 3.52, 0.02), 0.026, "chrome", root)
	w.box(Vector3(0.0, 3.54, 0.0), Vector3(1.05, 0.04, 0.10), "copper", false, root)
	# Recessed passenger windows with frames & mullions + boarding grab handles
	for z in [-1.6, 0.0, 1.6]:
		for side in [-1.08, 1.08]:
			w.box(Vector3(side, 1.84, z), Vector3(0.06, 0.86, 1.16), "coal", false, root)
			w.box(Vector3(side + signf(side) * 0.02, 1.84, z), Vector3(0.03, 0.72, 1.02), "window", false, root)
			w.box(Vector3(side + signf(side) * 0.035, 1.84, z), Vector3(0.025, 0.74, 0.04), "coal", false, root)
	for side in [-1.14, 1.14]:
		for zh in [-2.45, 2.45]:
			w.tube(Vector3(side, 0.95, zh), Vector3(side, 1.85, zh), 0.018, 0.018, "brass", root, 6)
	# Chrome-bezeled amber headlights + red marker lamps
	for z_end in [-2.74, 2.74]:
		var sgn := signf(z_end)
		w.torus(Vector3(0.0, 1.16, z_end + sgn * 0.02), 0.15, 0.21, "chrome", root, Vector3(PI * 0.5, 0, 0))
		var lamp := w.cylinder(Vector3(0.0, 1.16, z_end), 0.16, 0.06, "neon_amber", root, 14)
		lamp.rotation.x = PI * 0.5
		for mx in [-0.72, 0.72]:
			w.oval(Vector3(mx, 2.38, z_end + sgn * 0.02), Vector3(0.11, 0.11, 0.07), "neon_red", root, 8)
	w.collision(pos + Vector3.UP * 1.55, Vector3(2.30, 3.0, 5.75), Vector3(0.0, yaw, 0.0))

static func neon_motel_pylon(w: BaseLevel, pos: Vector3) -> OmniLight3D:
	# Concrete base plinth
	w.box(pos + Vector3(0.85, 0.22, 0.0), Vector3(2.4, 0.44, 0.80), "cement", true)
	# Twin rusted truss posts with diagonal X-bracing
	w.tube(pos + Vector3(0.0, 0.44, 0.0), pos + Vector3(0.0, 7.2, 0.0), 0.12, 0.10, "rust_iron", null, 8)
	w.tube(pos + Vector3(1.7, 0.44, 0.0), pos + Vector3(1.7, 7.2, 0.0), 0.12, 0.10, "rust_iron", null, 8)
	for y_b in [1.2, 2.5, 3.8]:
		w.rod(pos + Vector3(0.0, y_b, 0.0), pos + Vector3(1.7, y_b + 1.1, 0.0), 0.045, "steel")
		w.rod(pos + Vector3(1.7, y_b, 0.0), pos + Vector3(0.0, y_b + 1.1, 0.0), 0.045, "steel")
	# Main motel sign cabinet with stepped bevel trim & recessed red neon panel
	w.box(pos + Vector3(0.85, 5.85, 0.0), Vector3(3.15, 1.65, 0.34), "coal")
	w.box(pos + Vector3(0.85, 5.85, 0.0), Vector3(3.26, 1.76, 0.18), "rust_iron")
	for sz in [-0.18, 0.18]:
		w.box(pos + Vector3(0.85, 5.85, sz), Vector3(2.75, 1.24, 0.04), "neon_red")
		for y_bar in [-0.34, 0.34]:
			w.box(pos + Vector3(0.85, 5.85 + y_bar, sz + signf(sz) * 0.025), Vector3(2.55, 0.09, 0.03), "coal")
	# Lower VACANCY sub-box with amber neon tube
	w.box(pos + Vector3(0.85, 4.50, 0.0), Vector3(2.38, 0.56, 0.26), "coal")
	for sz in [-0.14, 0.14]:
		w.box(pos + Vector3(0.85, 4.50, sz), Vector3(2.06, 0.30, 0.04), "neon_amber")
	w.light(pos + Vector3(0.85, 4.5, 0.65), Color("ff9e36"), 1.6, 7.5)
	return w.light(pos + Vector3(0.85, 5.8, 0.85), Color("ff3d2e"), 2.4, 11.5)

static func industrial_skyline(w: BaseLevel, center_z: float, x_start: float, count: int, spacing: float) -> void:
	for i in range(count):
		var x := x_start + i * spacing
		var h := 11.0 + float((i * 5) % 4) * 2.8
		var bw := 6.4 + float(i % 2) * 2.2
		w.box(Vector3(x, h * 0.5, center_z), Vector3(bw, h, 4.6), "brick" if i % 2 == 0 else "cladding")
		# Stepped brick parapet or pitched industrial factory roof (no flat bare cubes!)
		if i % 2 == 0:
			w.prism(Vector3(x, h + 1.15, center_z), Vector3(bw + 0.4, 2.3, 4.8), "slate_roof")
		else:
			w.box(Vector3(x, h + 0.55, center_z), Vector3(bw * 0.68, 1.1, 3.2), "corrugated")
			w.box(Vector3(x, h + 0.14, center_z), Vector3(bw + 0.35, 0.28, 4.9), "cement")
		for row in 3:
			for col in 3:
				var wx := x - bw * 0.30 + col * (bw * 0.30)
				var wy := h - 1.6 - row * 2.1
				var lit := (i + row * 2 + col) % 5 == 0
				w.box(Vector3(wx, wy, center_z + (2.34 if center_z < 0.0 else -2.34)), Vector3(0.82, 1.04, 0.08), "neon_amber" if lit else "glass")
		if i % 2 == 0:
			# Tapered brick smokestack with steel tension bands & red beacon
			var sx := x + bw * 0.28
			w.tube(Vector3(sx, h, center_z), Vector3(sx, h + 8.2, center_z), 0.78, 0.42, "dirty_brick", null, 10)
			for yb in [2.4, 5.2, 7.6]:
				w.torus(Vector3(sx, h + yb, center_z), 0.46, 0.54, "coal")
			w.oval(Vector3(sx, h + 8.5, center_z), Vector3(0.32, 0.32, 0.32), "neon_red")
		elif i == 3:
			# Classic Rust-Belt timber-legged water tower silhouette!
			var tx := x
			for lx in [-1.1, 1.1]:
				for lz in [-1.1, 1.1]:
					w.tube(Vector3(tx + lx, h + 0.6, center_z + lz), Vector3(tx + lx * 0.7, h + 4.4, center_z + lz * 0.7), 0.12, 0.10, "rust_iron", null, 6)
			w.cylinder(Vector3(tx, h + 5.7, center_z), 1.45, 2.6, "motel_wood", null, 12)
			w.cone(Vector3(tx, h + 7.55, center_z), 1.65, 0.08, 1.2, "slate_roof", null, 12)

static func power_pole_line(w: BaseLevel, points: Array) -> void:
	for i in range(points.size()):
		var p: Vector3 = points[i]
		w.tube(p, p + Vector3.UP * 6.5, 0.14, 0.09, "motel_wood", null, 8)
		w.box(p + Vector3(0.0, 5.95, 0.0), Vector3(1.9, 0.12, 0.12), "motel_wood")
		# Diagonal crossarm braces & porcelain insulators
		for side in [-0.75, 0.75]:
			w.rod(p + Vector3(0.0, 5.35, 0.0), p + Vector3(side * 0.72, 5.95, 0.0), 0.035, "rust_iron")
			w.cylinder(p + Vector3(side, 6.08, 0.0), 0.045, 0.14, "porcelain", null, 8)
		if i + 1 < points.size():
			var next_p: Vector3 = points[i + 1]
			for side in [-0.75, 0.75]:
				var a := p + Vector3(side, 6.12, 0.0)
				var b := next_p + Vector3(side, 6.12, 0.0)
				var mid := (a + b) * 0.5 - Vector3.UP * 0.68
				w.rod(a, mid, 0.024, "coal")
				w.rod(mid, b, 0.024, "coal")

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

# ---------------------------------------------------------------- detailed pickup item models

static func ledger_book(w: BaseLevel, parent: Node3D) -> void:
	# Hardcover ledger lying open with angled left/right pages, spine & red ribbon bookmark
	w.box(Vector3(0.0, 0.015, 0.0), Vector3(0.46, 0.022, 0.34), "oxide", false, parent)
	w.cylinder(Vector3(0.0, 0.020, 0.0), 0.018, 0.34, "mahogany", parent, 8).rotation.x = PI * 0.5
	for side in [-1.0, 1.0]:
		var leaf := w.box(Vector3(side * 0.105, 0.036, 0.0), Vector3(0.20, 0.022, 0.31), "paper", false, parent)
		leaf.rotation.z = -side * 0.075
	w.box(Vector3(0.02, 0.049, 0.08), Vector3(0.024, 0.006, 0.24), "red", false, parent)

static func brass_key_prop(w: BaseLevel, parent: Node3D, tag_mat := "enamel_green") -> void:
	# Detailed retro hotel key with plastic diamond fob + bow + shaft + notched bit
	w.torus(Vector3(-0.08, 0.014, 0.0), 0.020, 0.032, "gilded", parent)
	w.tube(Vector3(-0.05, 0.014, 0.0), Vector3(0.07, 0.014, 0.0), 0.009, 0.009, "gilded", parent, 8)
	w.box(Vector3(0.048, 0.014, 0.016), Vector3(0.016, 0.008, 0.022), "gilded", false, parent)
	w.box(Vector3(0.024, 0.014, 0.014), Vector3(0.012, 0.008, 0.018), "gilded", false, parent)
	# Retro diamond motel key tag attached via split ring
	var fob := w.box(Vector3(-0.155, 0.012, 0.0), Vector3(0.095, 0.012, 0.062), tag_mat, false, parent)
	fob.rotation.y = 0.25

static func dry_battery_prop(w: BaseLevel, parent: Node3D, count := 1) -> void:
	# Retro zinc-carbon D-cells lying on their side: red label band, steel caps, brass nub
	for i in count:
		var zo := (float(i) - (count - 1) * 0.5) * 0.072
		w.tube(Vector3(-0.058, 0.034, zo), Vector3(0.050, 0.034, zo), 0.032, 0.032, "red", parent, 10)
		w.tube(Vector3(-0.062, 0.034, zo), Vector3(-0.050, 0.034, zo), 0.031, 0.031, "chrome", parent, 10)
		w.tube(Vector3(0.046, 0.034, zo), Vector3(0.060, 0.034, zo), 0.031, 0.031, "chrome", parent, 10)
		w.tube(Vector3(0.060, 0.034, zo), Vector3(0.070, 0.034, zo), 0.010, 0.010, "gilded", parent, 8)
		w.tube(Vector3(-0.012, 0.034, zo), Vector3(0.020, 0.034, zo), 0.0335, 0.0335, "paper", parent, 10)

static func torn_photo_prop(w: BaseLevel, parent: Node3D, side := -1.0) -> void:
	# Half of a white-bordered festival photo with a ragged torn edge
	w.box(Vector3(0.0, 0.004, 0.0), Vector3(0.11, 0.004, 0.13), "paper", false, parent)
	w.box(Vector3(-side * 0.004, 0.0068, 0.004), Vector3(0.090, 0.002, 0.100), "coal", false, parent)
	w.box(Vector3(-side * 0.012, 0.0080, -0.012), Vector3(0.050, 0.002, 0.030), "neon_amber", false, parent)
	for k in 4:
		var tooth := w.box(Vector3(side * 0.058, 0.004, -0.048 + k * 0.032), Vector3(0.016, 0.004, 0.018), "paper", false, parent)
		tooth.rotation.y = 0.7 * (1.0 if k % 2 == 0 else -1.0)

static func crowbar_world_prop(w: BaseLevel, parent: Node3D) -> void:
	# Forged octagonal steel bar with leather grip wrap & curved twin-prong claw
	w.tube(Vector3(0.0, -0.44, 0.0), Vector3(0.06, 0.42, 0.0), 0.020, 0.020, "rust_iron", parent, 6)
	w.tube(Vector3(0.01, -0.30, 0.0), Vector3(0.03, -0.05, 0.0), 0.025, 0.025, "leather_dark", parent, 8)
	w.tube(Vector3(0.06, 0.42, 0.0), Vector3(0.11, 0.48, 0.0), 0.020, 0.017, "steel", parent, 6)
	w.tube(Vector3(0.11, 0.48, 0.0), Vector3(0.18, 0.41, 0.0), 0.017, 0.011, "black_amber", parent, 6)

static func bolt_cutters_prop(w: BaseLevel, parent: Node3D) -> void:
	# Dual insulated red grips, steel pivot linkage & angled hardened jaws
	for side in [-1.0, 1.0]:
		w.tube(Vector3(-0.34, 0.018, side * 0.07), Vector3(0.08, 0.018, side * 0.025), 0.018, 0.015, "red", parent, 8)
		w.tube(Vector3(-0.34, 0.018, side * 0.07), Vector3(-0.16, 0.018, side * 0.052), 0.024, 0.023, "rubber", parent, 8)
		w.box(Vector3(0.16, 0.020, side * 0.022), Vector3(0.15, 0.028, 0.032), "steel", false, parent)
	w.cylinder(Vector3(0.10, 0.024, 0.0), 0.030, 0.044, "chrome", parent, 10)
	w.box(Vector3(0.24, 0.020, 0.0), Vector3(0.09, 0.024, 0.055), "coal", false, parent)

static func solvent_canister_prop(w: BaseLevel, parent: Node3D) -> void:
	# Industrial pressurized copper/oxide chemical canister with gauge, carry handle & amber sight glass
	w.cylinder(Vector3(0, 0.16, 0), 0.135, 0.32, "oxide", parent, 14)
	w.torus(Vector3(0, 0.04, 0), 0.132, 0.145, "coal", parent)
	w.torus(Vector3(0, 0.28, 0), 0.132, 0.145, "coal", parent)
	w.cone(Vector3(0, 0.35, 0), 0.13, 0.048, 0.07, "steel", parent, 14)
	w.cylinder(Vector3(0, 0.41, 0), 0.034, 0.06, "brass", parent, 10)
	w.torus(Vector3(0, 0.44, 0), 0.045, 0.058, "red", parent) # top valve wheel
	w.box(Vector3(0, 0.16, 0.132), Vector3(0.07, 0.16, 0.025), "neon_amber", false, parent) # glowing level sight glass

static func cassette_recorder_prop(w: BaseLevel, parent: Node3D) -> void:
	# Vintage portable tape deck with dual reels, speaker grille & transport keys
	w.box(Vector3(0, 0.042, 0), Vector3(0.32, 0.084, 0.22), "coal", false, parent)
	w.box(Vector3(-0.04, 0.086, -0.02), Vector3(0.18, 0.010, 0.11), "steel", false, parent)
	for rx in [-0.085, 0.005]:
		w.cylinder(Vector3(rx, 0.092, -0.02), 0.028, 0.012, "neon_amber", parent, 10)
		w.cylinder(Vector3(rx, 0.096, -0.02), 0.010, 0.014, "coal", parent, 8)
	# 4 transport buttons along front edge
	for i in 4:
		w.box(Vector3(-0.10 + i * 0.045, 0.088, 0.072), Vector3(0.032, 0.016, 0.036), "red" if i == 0 else "chrome", false, parent)
	# Side speaker louver lines
	for j in 4:
		w.box(Vector3(0.105, 0.086, -0.05 + j * 0.032), Vector3(0.068, 0.008, 0.012), "trim", false, parent)

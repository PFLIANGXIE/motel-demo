extends RefCounted
class_name PropsKit
## Audited, multi-part retro 3D props for Amberfall (every fixture grounded, beveled and layered).

# ---------------------------------------------------------------- lighting fixtures

static func wall_globe_sconce(w: BaseLevel, pos: Vector3, normal_dir: Vector3, color := Color("fff0d4"), energy := 1.45, reach := 5.0) -> OmniLight3D:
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

static func desk_lamp(w: BaseLevel, pos: Vector3, light_col := Color("ffc87a"), energy := 1.55) -> OmniLight3D:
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
	return w.light(pos + Vector3(0.04, 0.29, 0), light_col, energy, 4.0)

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

static func wall_clock(w: BaseLevel, pos: Vector3, rot_y := 0.0, hand := "both") -> void:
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
	if hand in ["both", "hour"]:
		w.rod(Vector3(0, 0, 0.083), Vector3(-0.126, 0.155, 0.083), 0.024, "coal", root)
	if hand in ["both", "minute"]:
		w.rod(Vector3(0, 0, 0.090), Vector3(-0.244, -0.079, 0.090), 0.016, "red", root)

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

static func washer_unit(w: BaseLevel, pos: Vector3, yaw := 0.0, amber_leak := false) -> Node3D:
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
		w.oval(Vector3(0.04, 0.014, 0.56), Vector3(0.59, 0.025, 0.39), "black_amber", root)
		w.tube(Vector3(0.06, 0.26, 0.46), Vector3(0.08, 0.06, 0.52), 0.035, 0.018, "black_amber", root, 6)
		w.tube(Vector3(-0.08, 0.24, 0.45), Vector3(-0.10, 0.05, 0.50), 0.025, 0.014, "black_amber", root, 6)
	w.collision(pos + Vector3.UP * 0.60, Vector3(0.94, 1.20, 0.90), Vector3(0.0, yaw, 0.0))
	var rotor := mount(root, Vector3(0, 0.50, 0.442))
	rotor.set_meta("dynamic", true)
	for i in 3:
		var a := i*TAU/3.0
		w.rod(Vector3(cos(a), sin(a), 0)*0.165, Vector3(cos(a+0.15), sin(a+0.15), 0)*0.225, 0.02, "steel", rotor)
	return rotor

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
	var lever := mount(r, Vector3(0.56, -0.05, 0.14))
	lever.set_meta("dynamic", true)
	w.tube(Vector3.ZERO, Vector3(0, 0.29, 0.06), 0.020, 0.020, "chrome", lever, 8)
	w.cylinder(Vector3(0, 0.32, 0.07), 0.032, 0.12, "red", lever, 10)
	# Top warning light housing & lens (returned so Mechanism can swap material!)
	w.box(Vector3(0, 0.44, 0.27), Vector3(0.32, 0.18, 0.06), "coal", false, r)
	var indicator := w.box(Vector3(0, 0.44, 0.295), Vector3(0.24, 0.11, 0.04), "neon_red", false, r)
	indicator.set_meta("dynamic", true)
	indicator.set_meta("lever", lever)
	return indicator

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
	w.light(pos + Vector3(0.85, 4.5, 0.65), Color("ff9e36"), 1.6, 5.6)
	return w.light(pos + Vector3(0.85, 5.8, 0.85), Color("ff3d2e"), 2.4, 9.2)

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
				var front := 1.0 if center_z < 0.0 else -1.0
				var pane := Vector3(wx, wy, center_z+front*2.34)
				w.box(pane, Vector3(0.82, 1.04, 0.08), "window" if lit else "glass")
				if lit:
					w.box(pane+Vector3.BACK*front*0.05, Vector3(0.12, 1.04, 0.05), "coal")
					w.box(pane+Vector3.BACK*front*0.05, Vector3(0.82, 0.14, 0.05), "coal")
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
	# Sepia two-storey facade and the silhouettes along the bottom of the print.
	w.box(Vector3(0, 0.008, -0.013), Vector3(0.086, 0.001, 0.043), "amber_plaster", false, parent)
	for j in 4:
		var x := -0.0315 + j*0.021
		w.box(Vector3(x, 0.009, -0.016), Vector3(0.013, 0.001, 0.018), "window" if j == 1 else "glass", false, parent)
	w.box(Vector3(0, 0.010, -0.002), Vector3(0.088, 0.001, 0.004), "timber", false, parent)
	for j in 3:
		var x := -0.03+j*0.03
		var z := 0.022+0.005*cos(j*2.0+side)
		w.oval(Vector3(x, 0.010, z+0.019), Vector3(0.028, 0.004, 0.025), "uniform", parent)
		w.cylinder(Vector3(x, 0.012, z), 0.008, 0.002, "paper", parent, 8)
		w.box(Vector3(x, 0.014, z-0.006), Vector3(0.017, 0.001, 0.005), "coal", false, parent)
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
	for rx: float in [-0.085, 0.005]:
		var spindle := mount(parent, Vector3(rx, 0.092, -0.02))
		spindle.set_meta("dynamic", true)
		w.cylinder(Vector3.ZERO, 0.028, 0.012, "neon_amber", spindle, 10)
		w.cylinder(Vector3.UP*0.004, 0.010, 0.014, "coal", spindle, 8)
		w.box(Vector3(0.016, 0.007, 0), Vector3(0.018, 0.004, 0.01), "coal", false, spindle)
		if spindle.is_inside_tree():
			spindle.create_tween().set_loops().tween_property(spindle, "rotation:y", TAU, 1.35).from(0.0)
	# 4 transport buttons along front edge
	for i in 4:
		w.box(Vector3(-0.10 + i * 0.045, 0.088, 0.072), Vector3(0.032, 0.016, 0.036), "red" if i == 0 else "chrome", false, parent)
	# Side speaker louver lines
	for j in 4:
		w.box(Vector3(0.105, 0.086, -0.05 + j * 0.032), Vector3(0.068, 0.008, 0.012), "trim", false, parent)

# ---------------------------------------------------------------- Pale Pine fixtures
static func mount(parent: Node3D, p: Vector3, yaw := 0.0) -> Node3D:
	var r := Node3D.new()
	parent.add_child(r)
	r.position = p
	r.rotation.y = yaw
	return r

static func lettering(parent: Node3D, p: Vector3, text: String, scale_px := 0.012, tint := Color("ffda8c")) -> Label3D:
	var l := Label3D.new()
	l.font = PixelTheme.font()
	l.font_size = 12
	l.pixel_size = scale_px
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	l.outline_size = 1
	l.text = text
	l.modulate = tint
	parent.add_child(l)
	l.position = p
	return l

static func plate(w: BaseLevel, pos: Vector3, yaw: float, text: String, width := 1.18) -> void:
	var r := mount(w, pos, yaw)
	w.box(Vector3.ZERO, Vector3(width, 0.34, 0.046), "brass", false, r)
	w.box(Vector3(0, 0, 0.025), Vector3(width-0.045, 0.29, 0.016), "coal", false, r)
	for side: float in [-1.0, 1.0]:
		w.oval(Vector3(side*(width*0.5-0.055), 0, 0.04), Vector3.ONE*0.027, "gilded", r)
	lettering(r, Vector3(0, 0, 0.04), text, minf(0.016, (width-0.16)/PixelTheme.font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x))

static func note(w: BaseLevel, r: Node3D, style_or_folder: Variant = "stained") -> void:
	var pstyle: String = "neat" if (style_or_folder is bool and style_or_folder) else (str(style_or_folder) if style_or_folder is String else "stained")
	var folder: bool = (style_or_folder is bool and style_or_folder)
	if pstyle == "crumpled":
		# Wrinkled multi-facet paper scrap with tilted folds & dark grime stain
		var a := w.box(Vector3(-0.04, 0.011, 0.01), Vector3(0.18, 0.008, 0.25), "paper", false, r)
		a.rotation = Vector3(0.05, 0.14, 0.08)
		var b := w.box(Vector3(0.05, 0.013, -0.01), Vector3(0.17, 0.008, 0.24), "cream", false, r)
		b.rotation = Vector3(-0.04, -0.10, -0.07)
		for i in 4:
			var ln := w.box(Vector3(-0.01, 0.020, -0.07 + 0.036 * i), Vector3(0.14 if i % 2 == 0 else 0.09, 0.002, 0.008), "coal", false, r)
			ln.rotation.y = 0.09 * (1.0 if i % 2 == 0 else -1.0)
		w.cylinder(Vector3(0.05, 0.019, 0.07), 0.042, 0.003, "amber_crust", r, 10)
		return
	w.box(Vector3(0, 0.009, 0), Vector3(0.31, 0.018, 0.385), "oxide" if folder else "cream", false, r)
	w.box(Vector3(0, 0.021, 0), Vector3(0.28, 0.007, 0.35), "porcelain" if pstyle == "neat" and not folder else "paper", false, r)
	for i in 6:
		w.box(Vector3(-0.02, 0.026, -0.10+0.028*i), Vector3(0.17 if i%3 else 0.11, 0.002, 0.008), "trim", false, r)
	if pstyle == "stained":
		w.cylinder(Vector3(-0.06, 0.026, 0.09), 0.046, 0.003, "amber_crust", r, 10)
	w.cylinder(Vector3(0.06, 0.027, 0.10), 0.039, 0.004, "red", r, 10)
	w.torus(Vector3(0.06, 0.03, 0.10), 0.024, 0.028, "cream", r)

static func token(w: BaseLevel, r: Node3D) -> void:
	w.torus(Vector3(0, 0.012, 0), 0.017, 0.072, "gilded", r).scale.y = 0.36
	w.torus(Vector3(0, 0.014, 0), 0.059, 0.067, "brass", r)
	for x: float in [-0.016, 0.0, 0.016]:
		w.box(Vector3(x, 0.022, 0.039), Vector3(0.006, 0.004, 0.024), "coal", false, r)

static func fuse(w: BaseLevel, r: Node3D) -> void:
	w.tube(Vector3(-0.15, 0.05, 0), Vector3(0.15, 0.05, 0), 0.046, 0.046, "porcelain", r, 16)
	w.tube(Vector3(-0.031, 0.05, 0), Vector3(0.031, 0.05, 0), 0.048, 0.048, "red", r)
	for s: float in [-1.0, 1.0]:
		w.tube(Vector3(s*0.12, 0.05, 0), Vector3(s*0.17, 0.05, 0), 0.051, 0.051, "gilded", r)
		w.box(Vector3(s*0.19, 0.05, 0), Vector3(0.04, 0.04, 0.009), "copper", false, r)

## Writing table, top surface at 0.82 m.
static func desk(w: BaseLevel, p: Vector3, yaw := 0.0, material := "timber") -> void:
	var r := mount(w, p, yaw)
	w.box(Vector3(0, 0.78, 0), Vector3(1.94, 0.08, 0.84), material, false, r)
	w.box(Vector3(0, 0.72, 0), Vector3(1.88, 0.04, 0.80), "brass", false, r)
	for x: float in [-0.81, 0.81]:
		for z: float in [-0.30, 0.30]:
			w.tube(Vector3(x, 0, z), Vector3(x, 0.74, z), 0.045, 0.067, material, r)
			w.oval(Vector3(x, 0.09, z), Vector3(0.12, 0.14, 0.12), "brass", r)
		w.box(Vector3(x*0.56, 0.63, 0), Vector3(0.85, 0.16, 0.73), material, false, r)
		w.oval(Vector3(x*0.56, 0.625, 0.38), Vector3(0.12, 0.05, 0.05), "gilded", r)
	w.collision(p+Vector3.UP*0.41, Vector3(1.94, 0.82, 0.84), Vector3(0, yaw, 0))

static func cot(w: BaseLevel, p: Vector3, yaw: float, blanket: String) -> void:
	var r := mount(w, p, yaw)
	for x: float in [-0.64, 0.64]:
		for z: float in [-1.02, 1.02]:
			w.cylinder(Vector3(x, 0.38, z), 0.038, 0.76, "brass", r)
			w.oval(Vector3(x, 0.77, z), Vector3.ONE*0.10, "gilded", r)
		w.rod(Vector3(x, 0.26, -1.02), Vector3(x, 0.26, 1.02), 0.08, "mahogany", r)
	for i in 8:
		var dx := (i-3.5)*0.155
		w.tube(Vector3(dx, 0.35, -1.02), Vector3(dx, 0.92, -1.02), 0.014, 0.014, "brass", r)
	w.rod(Vector3(-0.66, 0.92, -1.02), Vector3(0.66, 0.92, -1.02), 0.055, "brass", r)
	w.box(Vector3(0, 0.36, 0), Vector3(1.26, 0.22, 1.98), "bone", false, r)
	w.oval(Vector3(0, 0.51, -0.67), Vector3(0.98, 0.2, 0.60), "porcelain", r)
	w.box(Vector3(0, 0.48, 0.36), Vector3(1.32, 0.08, 1.33), blanket, false, r)
	w.capsule(Vector3(-0.60, 0.53, -0.32), Vector3(0.60, 0.53, -0.32), 0.064, blanket, r)
	for s: float in [-1.0, 1.0]:
		w.box(Vector3(s*0.645, 0.35, 0.36), Vector3(0.05, 0.32, 1.33), blanket, false, r)
	w.collision(p+Vector3.UP*0.29, Vector3(1.36, 0.58, 2.1), Vector3(0, yaw, 0))

static func suitcase(w: BaseLevel, p: Vector3, yaw: float, mat := "leather_dark") -> void:
	var r := mount(w, p, yaw)
	w.box(Vector3(0, 0.16, 0), Vector3(0.87, 0.31, 0.57), mat, false, r)
	w.box(Vector3(0, 0.21, 0), Vector3(0.89, 0.026, 0.59), "brass", false, r)
	for x: float in [-0.29, 0.29]:
		w.box(Vector3(x, 0.16, 0), Vector3(0.07, 0.32, 0.592), "motel_wood", false, r)
		w.box(Vector3(x, 0.20, 0.30), Vector3(0.10, 0.10, 0.022), "gilded", false, r)
	w.rod(Vector3(-0.11, 0.20, 0.32), Vector3(0.11, 0.20, 0.32), 0.033, "brass", r)
	w.box(Vector3(0.09, 0.32, 0.11), Vector3(0.13, 0.01, 0.22), "paper", false, r).rotation.y = 0.35
	w.collision(p+Vector3.UP*0.16, Vector3(0.88, 0.32, 0.59), Vector3(0, yaw, 0))

static func dial_face(w: BaseLevel, r: Node3D, p: Vector3, scale_factor := 1.0) -> void:
	var hub := mount(r, p)
	hub.name = "Dial"
	hub.scale = Vector3.ONE*scale_factor
	w.cylinder(Vector3.ZERO, 0.18, 0.05, "brass", hub, 24).rotation.x = PI/2
	w.torus(Vector3(0, 0, 0.032), 0.146, 0.17, "gilded", hub, Vector3(PI/2, 0, 0))
	for i in 20:
		var t := TAU*i/20.0
		w.box(Vector3(sin(t)*0.123, cos(t)*0.123, 0.03), Vector3(0.009, 0.037 if i%5 == 0 else 0.018, 0.01), "coal", false, hub).rotation.z = -t
	w.cylinder(Vector3(0, 0, 0.065), 0.08, 0.092, "coal", hub).rotation.x = PI/2
	w.box(Vector3(0, 0.052, 0.115), Vector3(0.014, 0.05, 0.01), "neon_amber", false, hub)

## Safe with an actual recess and a pivoting face. Shelf at y + 0.88.
static func safe(w: BaseLevel, p: Vector3) -> Node3D:
	var r := mount(w, p)
	w.box(Vector3(0, 0.84, -0.36), Vector3(1.24, 1.68, 0.18), "coal", false, r)
	for y: float in [0.10, 1.58]:
		w.box(Vector3(0, y, 0), Vector3(1.34, 0.20, 0.96), "steel", false, r)
	for x: float in [-0.57, 0.57]:
		w.box(Vector3(x, 0.84, 0), Vector3(0.16, 1.32, 0.90), "steel", false, r)
	w.box(Vector3(0, 0.85, 0.06), Vector3(1.04, 0.06, 0.70), "gilded", false, r)
	w.collision(p+Vector3(0, 0.84, -0.11), Vector3(1.28, 1.68, 0.67))
	var leaf := mount(w, p+Vector3(-0.50, 0.84, 0.46))
	leaf.set_meta("dynamic", true)
	w.box(Vector3(0.5, 0, 0), Vector3(1.0, 1.28, 0.12), "coal", false, leaf)
	w.box(Vector3(0.5, 0, 0.07), Vector3(0.92, 1.20, 0.024), "brass", false, leaf)
	w.box(Vector3(0.5, 0, 0.09), Vector3(0.89, 1.17, 0.022), "enamel_green", false, leaf)
	for y: float in [-0.4, 0.4]:
		w.cylinder(Vector3(0, y, 0.02), 0.06, 0.22, "brass", leaf)
	w.rod(Vector3(0.84, -0.22, 0.14), Vector3(0.84, 0.17, 0.14), 0.065, "chrome", leaf)
	dial_face(w, leaf, Vector3(0.46, 0.08, 0.12))
	lettering(leaf, Vector3(0.48, -0.36, 0.105), "GATE   01", 0.009)
	return leaf

## Interactive heavy transit lockbox (visually distinct from plain scene crates).
## Removing the nailed pry-boards or cutting the mining chains exposes the inner storage tray.
static func crate(w: BaseLevel, p: Vector3, chained := false) -> Node3D:
	var list: Array = w.get_meta("interactive_crates", [])
	list.append({"pos": p, "half": Vector3(0.64, 0.38, 0.44)})
	w.set_meta("interactive_crates", list)
	var r := mount(w, p)
	# Heavy iron skid feet lifting the lockbox slightly off the floor
	for sx: float in [-0.46, 0.46]:
		w.box(Vector3(sx, 0.025, 0.0), Vector3(0.14, 0.05, 0.78), "coal", false, r)
	# Reinforced dark-olive enameled hollow lockbox walls (4 walls + floor so interior tray is open when lid lifts!)
	for s: float in [-1.0, 1.0]:
		w.box(Vector3(0.0, 0.34, 0.365 * s), Vector3(1.18, 0.58, 0.05), "crate_case", false, r)
		w.box(Vector3(0.565 * s, 0.34, 0.0), Vector3(0.05, 0.58, 0.78), "crate_case", false, r)
	w.box(Vector3(0.0, 0.08, 0.0), Vector3(1.14, 0.06, 0.74), "crate_case", false, r)
	# Recessed upper & lower iron rim framing + brass corner armor plates
	for y_rim: float in [0.09, 0.60]:
		for s: float in [-1.0, 1.0]:
			w.box(Vector3(0.0, y_rim, 0.39 * s), Vector3(1.23, 0.055, 0.055), "coal", false, r)
			w.box(Vector3(0.59 * s, y_rim, 0.0), Vector3(0.055, 0.055, 0.83), "coal", false, r)
	for x: float in [-0.57, 0.57]:
		for z: float in [-0.39, 0.39]:
			w.box(Vector3(x, 0.345, z), Vector3(0.11, 0.59, 0.08), "brass" if chained else "gilded", false, r)
			for y: float in [0.14, 0.54]:
				w.oval(Vector3(x * 1.03, y, z * 1.08), Vector3.ONE * 0.032, "chrome", r)
	# Twin steel side carry handles & front brass toggle clasps
	for sx: float in [-0.615, 0.615]:
		w.rod(Vector3(sx, 0.36, -0.16), Vector3(sx, 0.36, 0.16), 0.024, "chrome", r)
		for sz: float in [-0.15, 0.15]:
			w.box(Vector3(sx, 0.36, sz), Vector3(0.04, 0.07, 0.04), "coal", false, r)
	for cx: float in [-0.30, 0.30]:
		w.box(Vector3(cx, 0.48, 0.415), Vector3(0.09, 0.18, 0.035), "gilded", false, r)
		w.box(Vector3(cx, 0.56, 0.43), Vector3(0.06, 0.04, 0.03), "coal", false, r)
	# Front identification stencil plate
	w.box(Vector3(0.0, 0.34, 0.405), Vector3(0.36, 0.15, 0.025), "coal", false, r)
	w.box(Vector3(0.0, 0.34, 0.42), Vector3(0.30, 0.09, 0.014), "paper" if chained else "red", false, r)
	# Padded interior tray (exposed once cover lifts; keep collider flush at tray level y=0.51 for clean pickup LOS!)
	w.box(Vector3(0.0, 0.49, 0.0), Vector3(1.12, 0.04, 0.72), "dark_carpet", false, r)
	w.collision(p + Vector3.UP * 0.255, Vector3(1.24, 0.51, 0.84))

	# Dynamic hinged cover: unmistakable nailed pry-boards vs wrapped steel mining chains
	var hinge := mount(r, Vector3(0, 0.655, -0.41))
	hinge.set_meta("dynamic", true)
	hinge.set_meta("motion", "lid")
	var lid := mount(hinge, Vector3.BACK * 0.41)
	w.box(Vector3(0.0, 0.02, 0.0), Vector3(1.25, 0.065, 0.84), "crate_case", false, lid)
	w.box(Vector3(0.0, 0.055, 0.0), Vector3(1.27, 0.025, 0.86), "coal", false, lid)
	if chained:
		# Criss-crossing heavy mining chains + chunky front brass padlock
		for s: float in [-1.0, 1.0]:
			for k in 9:
				var f := float(k) / 8.0
				var lp := Vector3(lerpf(-0.54, 0.54, f), 0.095, lerpf(s * 0.34, -s * 0.34, f))
				var link := w.torus(lp, 0.024, 0.040, "chrome", lid)
				link.rotation.y = s * 0.65
				link.rotation.x = PI * 0.5 if k % 2 == 0 else 0.32
		# Center heavy brass lock body + steel shackle
		w.box(Vector3(0.0, 0.115, 0.0), Vector3(0.24, 0.07, 0.18), "gilded", false, lid)
		w.torus(Vector3(0.0, 0.165, 0.0), 0.055, 0.078, "chrome", lid, Vector3(PI * 0.5, 0, 0))
		w.box(Vector3(0.0, 0.03, 0.44), Vector3(0.16, 0.18, 0.07), "gilded", false, lid)
		w.torus(Vector3(0.0, 0.12, 0.44), 0.045, 0.062, "chrome", lid, Vector3(PI * 0.5, 0, 0))
	else:
		# Bold red seal stripe + two thick diagonal pry-boards nailed down with shiny chrome nail heads
		w.box(Vector3(0.0, 0.072, 0.0), Vector3(0.26, 0.018, 0.87), "red", false, lid)
		for s: float in [-1.0, 1.0]:
			var batten := w.box(Vector3(0.0, 0.098, 0.0), Vector3(1.16, 0.045, 0.15), "timber", false, lid)
			batten.rotation.y = s * 0.50
			for nx: float in [-0.46, 0.46]:
				var np := Vector3(nx * cos(s * 0.50), 0.132, -nx * sin(s * 0.50))
				w.cylinder(np, 0.022, 0.034, "chrome", lid, 8)
		# Subtle pry gap bar along front lip inviting crowbar insertion
		w.box(Vector3(0.0, 0.018, 0.432), Vector3(0.34, 0.028, 0.028), "red", false, lid)
	return hinge

## Plain static decorative cargo/shipping crate — drab slatted wood with no clasps, straps, or lid seam.
## Never stacked on or overlapping any interactive crate.
static func scene_crate(w: BaseLevel, p: Vector3, yaw := 0.0, size := Vector3(0.84, 0.72, 0.84), mat := "slats") -> void:
	var list: Array = w.get_meta("scene_crates", [])
	list.append({"pos": p, "half": size * 0.5})
	w.set_meta("scene_crates", list)
	var r := mount(w, p, yaw)
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	var hz := size.z * 0.5
	# Core recessed rough-wood box
	w.box(Vector3(0, hy, 0), size - Vector3(0.07, 0.06, 0.07), "motel_wood", false, r)
	# Outer corner frame battens (plain drab timber — zero brass, zero red seal, zero hinges)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			w.box(Vector3(sx * (hx - 0.04), hy, sz * (hz - 0.04)), Vector3(0.085, size.y, 0.085), mat, false, r)
	for sy: float in [0.045, size.y - 0.045]:
		for sz: float in [-1.0, 1.0]:
			w.box(Vector3(0, sy, sz * (hz - 0.035)), Vector3(size.x, 0.085, 0.07), mat, false, r)
		for sx: float in [-1.0, 1.0]:
			w.box(Vector3(sx * (hx - 0.035), sy, 0), Vector3(0.07, 0.085, size.z), mat, false, r)
	# Single diagonal bracing slat on front/back faces
	for sz: float in [-1.0, 1.0]:
		w.rod(Vector3(-hx + 0.07, 0.08, sz * (hz - 0.02)), Vector3(hx - 0.07, size.y - 0.08, sz * (hz - 0.02)), 0.055, mat, r)
	w.collision(p + Vector3.UP * hy, size, Vector3(0.0, yaw, 0.0))

## Bolted steel-frame industrial workbench (top surface at y = height).
static func steel_bench(w: BaseLevel, p: Vector3, yaw := 0.0, length := 1.48, depth := 0.96, height := 0.945) -> void:
	var r := mount(w, p, yaw)
	var hx := length * 0.5 - 0.07
	var hz := depth * 0.5 - 0.07
	for sx: float in [-hx, hx]:
		for sz: float in [-hz, hz]:
			w.box(Vector3(sx, height * 0.48, sz), Vector3(0.065, height - 0.05, 0.065), "steel", false, r)
	# Lower industrial shelf & cross-ties
	w.box(Vector3(0, 0.24, 0), Vector3(length - 0.08, 0.04, depth - 0.08), "rust_iron", false, r)
	w.box(Vector3(0, height - 0.055, 0), Vector3(length - 0.04, 0.04, depth - 0.04), "coal", false, r)
	# Thick beveled wooden workbench top
	w.box(Vector3(0, height - 0.025, 0), Vector3(length + 0.04, 0.05, depth + 0.04), "timber", false, r)
	w.collision(p + Vector3.UP * (height * 0.5), Vector3(length + 0.04, height, depth + 0.04), Vector3(0.0, yaw, 0.0))

static func memorial(w: BaseLevel, p: Vector3) -> void:
	w.box(p, Vector3(1.48, 1.62, 0.14), "mahogany")
	w.box(p+Vector3.BACK*0.05, Vector3(1.34, 1.48, 0.08), "gilded")
	w.box(p+Vector3.BACK*0.09, Vector3(1.22, 1.36, 0.06), "coal")
	lettering(w, p+Vector3(0, 0.44, 0.13), "PALE PINE", 0.016)
	lettering(w, p+Vector3(0, 0.02, 0.13), "1988", 0.034)
	lettering(w, p+Vector3(0, -0.38, 0.13), "秋 季 庆 典", 0.013)
	w.light(p+Vector3(0, 0.12, 0.68), Color("ff9e4a"), 1.27, 4.8)

static func tallies(w: BaseLevel, p: Vector3) -> void:
	for i in 8:
		var row := p+Vector3((i%4-1.5)*0.65, 0.62*floori(i/4.0)-0.22, 0)
		for j in 4:
			w.rod(row+Vector3(0.107*j, 0, 0), row+Vector3(0.108*j+0.04, 0.31+0.04*sin(i*j), 0), 0.026, "red")
		w.rod(row+Vector3(-0.04, 0.08, 0.012), row+Vector3(0.41, 0.28, 0.012), 0.027, "red")

static func shelf(w: BaseLevel, p: Vector3, yaw: float, kind: String) -> void:
	var r := mount(w, p, yaw)
	for x: float in [-1.01, 1.01]:
		for z: float in [-0.27, 0.27]:
			w.box(Vector3(x, 1.03, z), Vector3(0.055, 2.06, 0.055), "steel", false, r)
	for i in 4:
		var h := 0.20+0.51*i
		w.box(Vector3(0, h, 0), Vector3(2.08, 0.054, 0.59), "timber" if kind == "market" else "steel", false, r)
		w.rod(Vector3(-1, h+0.09, 0.294), Vector3(1, h+0.09, 0.294), 0.022, "chrome", r)
		for j in 6:
			if (i+j*3)%7 == 0:
				continue
			var c := Vector3(0.30*(j-2.5), h+0.028, 0.036*cos(i+j))
			var tint: String = ["oxide", "blue", "enamel_green", "red"][(i+j)%4]
			if kind == "samples":
				w.cylinder(c+Vector3.UP*0.176, 0.126, 0.352, "glass", r)
				w.cylinder(c+Vector3.UP*0.11, 0.128, 0.205, "black_amber", r)
				w.cylinder(c+Vector3.UP*0.36, 0.137, 0.04, "brass", r)
			else:
				w.cylinder(c+Vector3.UP*0.12, 0.106, 0.24, tint, r)
				w.cone(c+Vector3.UP*0.26, 0.106, 0.044, 0.04, tint, r)
				w.cylinder(c+Vector3.UP*0.31, 0.045, 0.064, "chrome", r)
			w.box(c+Vector3(0, 0.145, 0.13 if kind == "samples" else 0.111), Vector3(0.146, 0.072, 0.015), "paper", false, r)
	w.collision(p+Vector3.UP, Vector3(2.09, 2, 0.61), Vector3(0, yaw, 0))

static func vessel(w: BaseLevel, p: Vector3, radius: float, height: float, mat := "oxide") -> void:
	var r := mount(w, p)
	w.cylinder(Vector3(0, height*0.48, 0), radius, height*0.90, mat, r, 18)
	w.oval(Vector3(0, height*0.91, 0), Vector3(radius*2, height*0.18, radius*2), mat, r, 18)
	for y: float in [0.06, 0.24, 0.76, 0.91]:
		w.torus(Vector3(0, height*y, 0), radius-0.036, radius+0.06, "coal", r)
	for dx: float in [-0.45, 0.45]:
		w.cylinder(Vector3(dx*radius, 0.08, 0), 0.12, 0.16, "rust_iron", r)
	w.cylinder(Vector3(0, height, 0), radius*0.21, 0.16, "brass", r)
	for j in 6:
		w.oval(Vector3(radius*sin(j), height*0.76, radius*cos(j)), Vector3.ONE*0.094, "brass", r)
	w.collision(p+Vector3.UP*height/2, Vector3(1.93*radius, height, 1.93*radius))

static func valve(w: BaseLevel, p: Vector3, yaw: float, stamp: String) -> Node3D:
	var r := mount(w, p, yaw)
	w.cylinder(Vector3(0, 0.4, 0.105), 0.095, 2.92, "copper", r)
	for h: float in [-0.48, 0.47, 1.68]:
		w.cylinder(Vector3(0, h, 0.105), 0.137, 0.10, "brass", r)
	w.tube(Vector3(0, 0, 0.1), Vector3(0, 0, 0.4), 0.094, 0.055, "chrome", r)
	w.cylinder(Vector3(0, 0.65, 0.22), 0.20, 0.095, "coal", r).rotation.x = PI/2
	w.cylinder(Vector3(0, 0.65, 0.275), 0.171, 0.024, "porcelain", r).rotation.x = PI/2
	var wheel := mount(r, Vector3(0, 0, 0.42))
	wheel.set_meta("dynamic", true)
	w.torus(Vector3.ZERO, 0.28, 0.333, "red", wheel, Vector3(PI/2, 0, 0))
	for i in 6:
		var a := i*PI/3
		w.rod(Vector3.ZERO, Vector3(0.3*cos(a), 0.3*sin(a), 0), 0.032, "red", wheel)
	w.cylinder(Vector3(0, 0, 0.015), 0.085, 0.06, "brass", wheel, 8).rotation.x = PI/2
	w.oval(Vector3(0, 0.305, 0.03), Vector3.ONE*0.075, "porcelain", wheel)
	lettering(r, Vector3(0, -0.48, 0.25), stamp, 0.016)
	var needle := mount(r, Vector3(0, 0.65, 0.296))
	needle.set_meta("dynamic", true)
	w.rod(Vector3.ZERO, Vector3(0.12, 0.08, 0), 0.023, "red", needle)
	wheel.set_meta("needle", needle)
	return wheel

static func steam_jet(w: BaseLevel, p: Vector3) -> CPUParticles3D:
	for x: float in [-0.21, 0.21]:
		w.cylinder(p+Vector3(x, 0.05, 0), 0.145, 0.10, "rust_iron")
		w.torus(p+Vector3(x, 0.11, 0), 0.078, 0.128, "chrome")
	var steam := CPUParticles3D.new()
	steam.name = "Steam"
	steam.amount = 82
	steam.lifetime = 0.94
	steam.preprocess = 0.94
	steam.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	steam.emission_box_extents = Vector3(0.16, 0.012, 0.74)
	steam.direction = Vector3.UP
	steam.spread = 12.0
	steam.initial_velocity_min = 1.9
	steam.initial_velocity_max = 2.6
	steam.gravity = Vector3.UP*0.4
	var quad := QuadMesh.new()
	quad.size = Vector2(0.88, 0.94)
	var vapour := ShaderMaterial.new()
	vapour.shader = preload("res://shaders/steam.gdshader")
	quad.material = vapour
	steam.mesh = quad
	steam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(steam)
	steam.position = p + Vector3.UP*0.12
	return steam

static func broken_skylight(w: BaseLevel, frame: Node3D) -> void:
	for x: float in [-0.48, 0.0, 0.48]:
		w.rod(Vector3(x, 0, -0.7), Vector3(x, 0, 0.7), 0.045, "steel", frame)
	for edge: float in [-1, 1]:
		w.box(Vector3(edge*0.72, 0, 0), Vector3(0.45, 0.021, 1.25), "glass", false, frame)
		var margin := -0.63
		for i in 3:
			var span := 0.18+0.33*absf(sin(3.2*edge+1.73*i))
			var length := 0.13+0.22*absf(cos(edge+1.31*i))
			var shard := w.prism(Vector3(edge*(0.47-length*0.5), 0, margin+span*0.5), Vector3(span, length, 0.012), "glass", 0, frame)
			(shard.mesh as PrismMesh).left_to_right = 0.22+0.58*absf(sin(i*1.95+edge))
			shard.basis = Basis(Vector3.UP, PI/2)*Basis(Vector3.RIGHT, -edge*PI/2)
			margin += span

static func louvre(w: BaseLevel, p: Vector3) -> Node3D:
	var r := mount(w, p, PI)
	r.set_meta("dynamic", true)
	w.box(Vector3.ZERO, Vector3(1.14, 0.68, 0.045), "coal", false, r)
	for i in 6:
		w.box(Vector3(0, -0.25+0.1*i, 0.04), Vector3(0.94, 0.044, 0.13), "steel", false, r).rotation.x = 0.48
	for x: float in [-0.52, 0.52]:
		for y: float in [-0.28, 0.28]:
			w.oval(Vector3(x, y, 0.03), Vector3.ONE*0.035, "chrome", r)
	return r

static func amber_seal(w: BaseLevel, p: Vector3) -> Node3D:
	var r := mount(w, p, -PI/2)
	r.set_meta("dynamic", true)
	r.set_meta("motion", "melt")
	# Heavy tar in the frame, with a signed notice spanning the door seam.
	for x: float in [-0.71, 0.71]:
		w.capsule(Vector3(x, -1.07, 0), Vector3(x, 1.12, 0), 0.116, "black_amber", r)
		for i in 8:
			var offset := 0.045*i
			var edge := x-signf(x)*offset
			var depth := 0.78*exp(-offset*6.0)+0.17*absf(sin(19*i+x))
			w.capsule(Vector3(edge, 1.12, 0.015), Vector3(edge, 1.12-depth, 0.015), 0.059, "black_amber", r)
			w.oval(Vector3(edge, -1.097, 0), Vector3(0.18, 0.18+depth*0.27, 0.20), "black_amber", r)
	w.capsule(Vector3(0, -1.10, 0), Vector3(0, 1.1, 0), 0.058, "black_amber", r)
	w.capsule(Vector3(-0.71, 1.11, 0), Vector3(0.71, 1.11, 0), 0.11, "black_amber", r)
	for i in 9:
		var x := -0.55+i*0.14
		w.capsule(Vector3(x, 1.12, -0.072), Vector3(x, 0.97-0.22*absf(sin(i*5.2)), -0.072), 0.046, "black_amber", r)
	w.box(Vector3(0, 0.17, 0.13), Vector3(1.65, 0.33, 0.045), "timber", false, r)
	w.box(Vector3(0, 0.17, 0.159), Vector3(1.19, 0.25, 0.013), "paper", false, r)
	lettering(r, Vector3(0, 0.17, 0.17), "封存   /   07", 0.012, Color("4b1a11"))
	for x: float in [-0.74, 0.74]:
		w.oval(Vector3(x, 0.17, 0.16), Vector3.ONE*0.046, "chrome", r)
	return r

static func chain_gate(w: BaseLevel, p: Vector3) -> Node3D:
	var hinge := mount(w, p-Vector3.BACK*0.69, -PI/2)
	hinge.set_meta("dynamic", true)
	hinge.set_meta("motion", "grate")
	var r := mount(hinge, Vector3.RIGHT*0.69)
	for i in 9:
		var x := (i-4)*0.16
		w.tube(Vector3(x, 0, 0), Vector3(x, 2.31, 0), 0.026, 0.026, "steel", r)
	for h: float in [0.08, 1.1, 2.25]:
		w.box(Vector3(0, h, 0), Vector3(1.47, 0.088, 0.10), "rust_iron", false, r)
	r = mount(hinge, Vector3.RIGHT*0.69)
	r.name = "Links"
	for i in 15:
		var link := w.torus(Vector3(0.088*(i-7), 1.02+0.003*pow(i-7, 2), 0.11), 0.035, 0.055, "chrome", r)
		link.rotation.x = PI/2 if i%2 else 0.31
		link.scale.x = 1.35
	w.box(Vector3(0, 0.97, 0.15), Vector3(0.18, 0.18, 0.07), "gilded", false, r)
	w.torus(Vector3(0, 1.075, 0.15), 0.056, 0.072, "brass", r, Vector3(PI/2, 0, 0))
	w.oval(Vector3(0, 0.98, 0.193), Vector3(0.03, 0.05, 0.018), "coal", r)
	return hinge

static func crossing(w: BaseLevel, p: Vector3) -> MeshInstance3D:
	var r := mount(w, p)
	for x: float in [-1.76, 1.76]:
		w.box(Vector3(x, 0.18, 0), Vector3(0.51, 0.36, 0.58), "cement", false, r)
		w.tube(Vector3(x, 0.18, 0), Vector3(x, 3.72, 0), 0.14, 0.115, "rust_iron", r)
		w.box(Vector3(x, 1.03, 0), Vector3(0.38, 0.46, 0.38), "red", false, r)
	for h: float in [3.2, 3.68]:
		w.rod(Vector3(-1.77, h, 0), Vector3(1.77, h, 0), 0.12, "rust_iron", r)
	for i in 8:
		w.rod(Vector3(-1.76+i*0.44, 3.22, 0), Vector3(-1.32+i*0.44, 3.66, 0), 0.05, "steel", r)
	plate(w, p+Vector3(0, 3.46, 0.14), 0, "47   /   GATE-01", 2.35)
	var arm := mount(r, Vector3(-1.65, 1.05, 0.24))
	arm.set_meta("dynamic", true)
	r = mount(arm, Vector3(1.65, -1.05, 0))
	w.box(Vector3(0, 1.05, 0), Vector3(3.35, 0.20, 0.11), "bone", false, r)
	for i in 7:
		w.box(Vector3(0.46*(i-3), 1.05, 0.064), Vector3(0.19, 0.207, 0.018), "red", false, r).rotation.z = -0.32
	# Hanging steel anti-crawl skirt under barrier arm so crouched/jumping players clearly see a closed gate
	for si in 11:
		var sx := -1.50 + si * 0.30
		w.tube(Vector3(sx, 0.18, 0.0), Vector3(sx, 0.96, 0.0), 0.012, 0.012, "steel", r, 6)
	w.rod(Vector3(-1.55, 0.22, 0.0), Vector3(1.55, 0.22, 0.0), 0.022, "rust_iron", r)
	w.box(Vector3(0, 1.26, 0.06), Vector3(0.54, 0.56, 0.22), "coal", false, r)
	w.cylinder(Vector3(0, 1.18, 0.18), 0.089, 0.04, "brass", r).rotation.x = PI/2
	w.box(Vector3(0, 1.18, 0.21), Vector3(0.022, 0.09, 0.018), "coal", false, r)
	w.collision(p+Vector3.UP*2.4, Vector3(3.60, 4.8, 0.30))
	var signal_lamp := w.box(Vector3(0, 1.42, 0.18), Vector3(0.38, 0.082, 0.04), "neon_red", false, r)
	signal_lamp.set_meta("dynamic", true)
	signal_lamp.set_meta("arm", arm)
	return signal_lamp

static func sliding_bolt(w: BaseLevel, leaf: StaticBody3D, normal: Vector3) -> Node3D:
	var side := signf(leaf.global_basis.z.dot(normal))
	var bar := mount(leaf, Vector3(1.28, 1.34, side*0.081))
	bar.set_meta("dynamic", true)
	w.rod(Vector3(-0.22, 0, 0), Vector3(0.22, 0, 0), 0.041, "chrome", bar)
	w.rod(Vector3(-0.16, 0, 0), Vector3(-0.16, 0.12, 0.055*side), 0.034, "brass", bar)
	for x: float in [1.19, 1.35]:
		w.box(Vector3(x, 1.34, side*0.065), Vector3(0.065, 0.15, 0.086), "rust_iron", false, leaf)
	return bar

static func terminal(w: BaseLevel, p: Vector3, powered: bool) -> void:
	var r := mount(w, p, PI)
	w.box(Vector3(0, 0.73, 0), Vector3(0.46, 1.46, 0.26), "rust_iron", false, r)
	w.box(Vector3(0, 1.36, 0), Vector3(0.88, 0.98, 0.38), "steel", false, r)
	w.box(Vector3(0, 1.42, 0.21), Vector3(0.79, 0.69, 0.07), "coal", false, r)
	w.box(Vector3(0, 1.63, 0.26), Vector3(0.48, 0.072, 0.02), "neon_amber" if powered else "red", false, r)
	for i in 4:
		w.cylinder(Vector3(0.15*i-0.225, 1.23, 0.26), 0.042, 0.045, "brass", r).rotation.x = PI/2
	lettering(r, Vector3(0, 1.42, 0.255), "ST-01", 0.014)
	w.collision(p+Vector3.UP*0.93, Vector3(0.91, 1.86, 0.43))

static func pump_canopy(w: BaseLevel, p: Vector3) -> void:
	for z: float in [-2.41, 2.41]:
		var at := p+Vector3(0, 0, z)
		w.tube(at, at+Vector3.UP*3.27, 0.082, 0.075, "rust_iron")
		w.cylinder(at+Vector3.UP*0.23, 0.165, 0.46, "steel")
		w.collision(at+Vector3.UP*1.6, Vector3(0.25, 3.2, 0.25))
		for s: float in [-1, 1]:
			w.rod(at+Vector3.UP*2.47, at+Vector3(s*1.35, 3.25+s*0.18, 0), 0.071, "rust_iron")
		gas_pump(w, p+Vector3(0, 0, z*0.59), -PI/2)
	w.shed_roof(p.x-1.68, p.x+1.68, p.z-2.86, p.z+2.86, 3.02, 3.48, "e", "corrugated", 0.15, "red", true)
	w.strip(p+Vector3.UP*3.03, Color("cff1ee"), 7.1, false)


## The first-person view and world pickups use the same component models.
## Transform around the glove's pinch point, with the viewing camera facing -Z.
static func carried_item(w: BaseLevel, glove: Node3D, id: String) -> Node3D:
	var item := mount(glove, Vector3(-0.055, 0.036, -0.055))
	match id:
		"bolt_cutters":
			bolt_cutters_prop(w, item)
			item.rotation = Vector3(0.65, 0.85, 0.88)
			item.scale = Vector3.ONE*0.78
			item.position += item.basis.x*0.23
		"amber_solvent":
			solvent_canister_prop(w, item)
			item.scale = Vector3.ONE*0.57
			item.rotation.z = 0.21
			item.position += Vector3(-0.038, -0.064, 0)
		"room_101_key", "motel_gate_key", "boiler_key":
			var tag := "red" if id == "motel_gate_key" else ("steel" if id == "boiler_key" else "enamel_green")
			brass_key_prop(w, item, tag)
			item.rotation = Vector3(1.24, 0.45, 1.13)
			item.position += item.basis.x*0.081
		"laundry_token":
			token(w, item)
			item.rotation.x = 1.30
			item.scale = Vector3.ONE*0.68
		"main_fuse":
			fuse(w, item)
			item.rotation.z = 0.98
			item.scale = Vector3.ONE*0.55
		"photo_left", "photo_right", "festival_photo":
			item.rotation = Vector3(1.2, -0.28, -0.13)
			item.position += Vector3(-0.034, 0.039, -0.016)
			if id == "festival_photo":
				for side: float in [-1.0, 1.0]:
					torn_photo_prop(w, mount(item, Vector3(side*0.057, 0, 0)), -side)
			else:
				torn_photo_prop(w, item, 1.0 if id == "photo_left" else -1.0)
		"oath_tape":
			cassette_recorder_prop(w, item)
			item.rotation = Vector3(1.04, -0.22, 0.16)
			item.position += Vector3(-0.024, 0.035, 0)
			item.scale = Vector3.ONE*0.66
		"dry_battery":
			dry_battery_prop(w, item)
			item.rotation.z = 1.12
	return item

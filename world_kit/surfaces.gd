extends RefCounted
class_name SurfacePalette

const FINISHES := {
	# Retro dreamcore / horror indoor wallpapers & wainscot
	"green_wallpaper": ["painted_plaster_wall", "55735c", 0.95, 0.88],
	"red_wallpaper":   ["painted_plaster_wall", "6e2a26", 0.95, 0.86],
	"hall_plaster":    ["worn_plaster_wall",    "7e7a6b", 0.72, 0.90],
	"amber_plaster":   ["worn_cracked_plaster", "9c7d52", 0.65, 0.88],
	"mahogany":        ["wood_cabinet_worn_long", "47221d", 0.78, 0.56],
	"motel_wood":      ["rough_wood",           "4a3126", 0.72, 0.72],
	"timber":          ["wood_cabinet_worn_long", "5c3e30", 0.68, 0.64],
	"slats":           ["rough_wood",           "443129", 0.78, 0.84],
	"dark_tile":       ["blue_floor_tiles_01",  "33373a", 0.82, 0.26],
	"terrazzo":        ["brown_floor_tiles",    "5e5d58", 0.75, 0.44],
	"ceramic":         ["blue_floor_tiles_01",  "7b887e", 0.75, 0.36],
	"dark_carpet":     ["denim_fabric",         "2e2f36", 1.80, 0.96],
	"red_carpet":      ["denim_fabric",         "6b1d24", 1.75, 0.95],
	"motel_carpet":    ["denim_fabric",         "4a2b29", 1.85, 0.96],
	"cement":          ["dirty_concrete",       "616462", 0.68, 0.88],
	"dark_concrete":   ["dirty_concrete",       "37393b", 0.75, 0.76],
	"brick":           ["red_bricks_02",        "6f574e", 0.68, 0.90],
	"dirty_brick":     ["red_bricks_02",        "5f6258", 0.75, 0.92],
	"asphalt":         ["asphalt_04",           "464a4c", 0.55, 0.38],
	"steel":           ["rusty_metal_02",       "6b7678", 1.05, 0.48],
	"oxide":           ["rusty_metal_shutter",  "7a4633", 0.88, 0.70],
	"rust_iron":       ["rusty_metal_shutter",  "543026", 1.05, 0.72],
	"coal":            ["rusty_metal_02",       "2b2f30", 1.65, 0.58],
	"trim":            ["painted_plaster_wall", "3f433f", 1.25, 0.76],
	"brass":           ["rusty_metal_02",       "b09259", 1.85, 0.40],
	"gilded":          ["rusty_metal_02",       "c8a252", 2.00, 0.34],
	"chrome":          ["rusty_metal_02",       "b4bfc2", 1.90, 0.24],
	"copper":          ["rusty_metal_02",       "9f6242", 1.80, 0.42],
	"slate_roof":      ["brown_floor_tiles",    "2e343a", 0.90, 0.72],
	"corrugated":      ["rusty_metal_shutter",  "545b5e", 1.15, 0.62],
	"enamel_green":    ["painted_plaster_wall", "284d3a", 1.40, 0.30],
	"leather_dark":    ["fabric_leather_02",    "2d2622", 4.60, 0.56],
	"fabric_cuff":     ["denim_fabric",         "485156", 4.20, 0.94],
	"porcelain":       ["painted_plaster_wall", "ded9cc", 1.60, 0.22],
	"bone":            ["painted_plaster_wall", "c2bca4", 1.45, 0.62],
	"red":             ["painted_plaster_wall", "8f2722", 1.25, 0.58],
	"blue":            ["painted_plaster_wall", "3e5261", 1.25, 0.68],
	"shirt":           ["denim_fabric",         "59656a", 3.60, 0.95],
	"uniform":         ["denim_fabric",         "3b4247", 3.80, 0.92],
	"rubber":          ["fabric_leather_02",    "3a3b3a", 4.40, 0.64],
	"paper":           ["worn_cracked_plaster", "cfc4a6", 2.80, 0.92],
	"glass":           ["painted_plaster_wall", "2f4240", 1.15, 0.20],
	"cladding":        ["painted_plaster_wall", "686c69", 0.62, 0.88],
	"amber_crust":     ["worn_cracked_plaster", "6e4016", 1.35, 0.36],
	"crate_case":      ["painted_plaster_wall", "2b3c33", 1.30, 0.62],
	"pine_foliage":    ["denim_fabric",         "192723", 1.15, 0.94],
	"pine_bark":       ["rough_wood",           "2d241e", 0.92, 0.88],
	"wet_earth":       ["dirty_concrete",       "242827", 0.42, 0.88],
	"slate_ridge":     ["dirty_concrete",       "2b3438", 0.24, 0.92],
	"road_stripe":     ["worn_cracked_plaster", "b68f40", 1.15, 0.76],
	"rust_car":        ["rusty_metal_shutter",  "3b4a4e", 0.95, 0.66],
	# Emissive fixtures
	"warm":            ["worn_cracked_plaster", "f2e6c9", 2.00, 0.36],
	"lamp":            ["painted_plaster_wall", "d48d46", 2.00, 0.38],
	"neon_red":        ["painted_plaster_wall", "a81a14", 2.00, 0.32],
	"neon_amber":      ["painted_plaster_wall", "b86416", 2.00, 0.34],
	"ice":             ["worn_cracked_plaster", "bfd8d4", 2.00, 0.36],
	"window":          ["rusty_metal_shutter",  "b8925e", 0.90, 0.44],
	"distant_window":  ["worn_cracked_plaster", "d6a664", 1.20, 0.45],
	"jade":            ["painted_plaster_wall", "55735c", 0.95, 0.88],
	"cream":           ["worn_cracked_plaster", "a39782", 0.65, 0.88],
}

const LAMPS := {
	"warm":           ["fff0cf", 1.10],
	"lamp":           ["eb9a49", 0.90],
	"neon_red":       ["f02418", 1.05],
	"neon_amber":     ["f2891d", 0.95],
	"ice":            ["cde6e2", 0.95],
	"window":         ["cc9e62", 0.55],
	"distant_window": ["cf9c58", 0.52],
}

static func create() -> Dictionary:
	var result: Dictionary = {}
	for key: String in FINISHES:
		var entry: Array = FINISHES[key]
		var base := "res://assets/surfaces/" + str(entry[0])
		var mat := StandardMaterial3D.new()
		mat.resource_name = key
		mat.albedo_texture = load(base + ".jpg")
		mat.albedo_color = Color(entry[1])
		mat.normal_enabled = true
		mat.normal_texture = load(base + "_n.jpg")
		# Punchy retro relief on wallpapers, brick, wood and dark tiles
		if key in ["green_wallpaper", "red_wallpaper", "dirty_brick", "brick", "dark_tile", "amber_plaster"]:
			mat.normal_scale = 0.88
		elif key in ["paper", "glass", "bone", "warm", "ice", "brass"]:
			mat.normal_scale = 0.22
		else:
			mat.normal_scale = 0.56
		mat.roughness_texture = load(base + "_r.jpg")
		mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		mat.roughness = float(entry[3])
		mat.metallic = 0.32 if key in ["steel", "brass", "gilded", "chrome", "copper", "coal", "oxide", "rust_iron", "corrugated", "rust_car"] else (0.10 if key in ["dark_tile", "crate_case"] else 0.0)
		mat.metallic_specular = 0.60 if key in ["dark_tile", "ceramic", "mahogany", "brass", "gilded", "chrome", "copper", "porcelain", "enamel_green"] else 0.34
		mat.uv1_triplanar = true
		mat.uv1_world_triplanar = true
		mat.uv1_scale = Vector3.ONE * float(entry[2])
		# Crisp pixel-art nearest filtering (zero bilinear blur!)
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		if LAMPS.has(key):
			var lamp_cfg: Array = LAMPS[key]
			mat.emission_enabled = true
			mat.emission = Color(lamp_cfg[0])
			mat.emission_texture = mat.albedo_texture
			mat.emission_energy_multiplier = float(lamp_cfg[1])
		result[key] = mat

	var wet := ShaderMaterial.new()
	wet.shader = preload("res://shaders/wet_street.gdshader")
	wet.set_shader_parameter("road", result["asphalt"].albedo_texture)
	wet.set_shader_parameter("relief", result["asphalt"].normal_texture)
	wet.set_shader_parameter("rough_map", result["asphalt"].roughness_texture)
	result["wet_asphalt"] = wet

	var amber := ShaderMaterial.new()
	amber.shader = preload("res://shaders/amber.gdshader")
	amber.set_shader_parameter("surface_scan", result["amber_crust"].albedo_texture)
	amber.set_shader_parameter("relief_scan", result["amber_crust"].normal_texture)
	result["black_amber"] = amber


	return result

static func make_room_paint(palette: Dictionary, hex: String, base_h: float, top_h: float, bounds: Vector4, shading := 0.26) -> ShaderMaterial:
	var painted := ShaderMaterial.new()
	painted.shader = preload("res://shaders/paint.gdshader")
	painted.set_shader_parameter("grain_scan", palette["jade"].albedo_texture)
	painted.set_shader_parameter("plaster_relief", palette["jade"].normal_texture)
	painted.set_shader_parameter("paint", Color(hex))
	painted.set_shader_parameter("base_height", base_h)
	painted.set_shader_parameter("room_top", top_h)
	painted.set_shader_parameter("bounds", bounds)
	painted.set_shader_parameter("shading", shading)
	return painted

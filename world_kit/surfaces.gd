extends RefCounted
class_name SurfacePalette

const FINISHES := {
	"jade": ["painted_plaster_wall", "6e7c74", 0.50, 0.92],
	"plaster_dusk": ["worn_plaster_wall", "8f8779", 0.34, 0.90],
	"cream": ["worn_cracked_plaster", "a79b88", 0.40, 0.90],
	"cement": ["dirty_concrete", "7c7f7b", 0.43, 0.90],
	"brick": ["red_bricks_02", "7e5b52", 0.38, 0.92],
	"ceramic": ["blue_floor_tiles_01", "8f9b90", 0.48, 0.48],
	"terrazzo": ["brown_floor_tiles", "6e6d68", 0.50, 0.65],
	"steel": ["rusty_metal_02", "7b8788", 0.85, 0.56],
	"oxide": ["rusty_metal_shutter", "8c543e", 0.66, 0.72],
	"rust_iron": ["rusty_metal_shutter", "693c2d", 0.82, 0.78],
	"timber": ["wood_cabinet_worn_long", "6a4a3c", 0.58, 0.66],
	"motel_wood": ["rough_wood", "563a2e", 0.62, 0.74],
	"motel_carpet": ["denim_fabric", "5b3732", 1.90, 0.96],
	"asphalt": ["asphalt_04", "6b7271", 0.36, 0.50],
	"coal": ["rusty_metal_02", "3c4140", 1.45, 0.64],
	"trim": ["painted_plaster_wall", "4f544e", 1.15, 0.78],
	"brass": ["rusty_metal_02", "a89166", 1.75, 0.48],
	"bone": ["painted_plaster_wall", "bcb8a2", 1.40, 0.62],
	"red": ["painted_plaster_wall", "8f453d", 1.16, 0.68],
	"blue": ["painted_plaster_wall", "596d74", 1.12, 0.72],
	"shirt": ["denim_fabric", "677478", 3.60, 0.95],
	"uniform": ["denim_fabric", "495156", 3.80, 0.92],
	"rubber": ["fabric_leather_02", "494a48", 4.40, 0.69],
	"paper": ["worn_cracked_plaster", "c9bfa3", 3.00, 0.93],
	"glass": ["painted_plaster_wall", "465a55", 1.10, 0.32],
	"slats": ["rough_wood", "594740", 0.66, 0.86],
	"cladding": ["painted_plaster_wall", "7d827e", 0.40, 0.88],
	"amber_crust": ["worn_cracked_plaster", "6b421c", 1.25, 0.42],
	"warm": ["worn_cracked_plaster", "dfcfa9", 2.20, 0.48],
	"lamp": ["painted_plaster_wall", "c98c54", 2.20, 0.44],
	"neon_red": ["painted_plaster_wall", "8c1c16", 2.00, 0.35],
	"neon_amber": ["painted_plaster_wall", "9e5414", 2.00, 0.36],
	"ice": ["worn_cracked_plaster", "afc2c0", 2.20, 0.42],
	"window": ["rusty_metal_shutter", "b3956e", 0.75, 0.48],
}

const LAMPS := {
	"warm": ["ffedc4", 0.82],
	"lamp": ["e89f54", 0.78],
	"neon_red": ["e6291e", 0.82],
	"neon_amber": ["e8821c", 0.76],
	"ice": ["cde2df", 0.76],
	"window": ["c9a574", 0.40],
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
		mat.normal_scale = 0.18 if key in ["paper", "glass", "bone", "warm", "ice", "brass", "trim"] else 0.46
		mat.roughness_texture = load(base + "_r.jpg")
		mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		mat.roughness = float(entry[3])
		mat.metallic = 0.22 if key in ["steel", "brass", "coal", "oxide", "rust_iron"] else 0.0
		mat.metallic_specular = 0.32
		mat.uv1_triplanar = true
		mat.uv1_world_triplanar = true
		mat.uv1_scale = Vector3.ONE * float(entry[2])
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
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

static func make_room_paint(palette: Dictionary, hex: String, base_h: float, top_h: float, bounds: Vector4, shading := 0.22) -> ShaderMaterial:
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

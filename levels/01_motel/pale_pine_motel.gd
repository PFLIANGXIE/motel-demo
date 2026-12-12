extends BaseLevel
## Pale Pine Motel. One continuous level. The veranda and the store share a footprint.

const WestWing := preload("res://levels/01_motel/zones/west_wing.gd")
const Service := preload("res://levels/01_motel/zones/service.gd")
const Upper := preload("res://levels/01_motel/zones/upper.gd")
const Road := preload("res://levels/01_motel/zones/road.gd")

var west: WestWing
var service: Service
var upper: Upper
var road: Road
var flicker_clock := 0.0
var amber_atrium_mix := 0.0

func construct() -> void:
	setup_sky("15191d", "495252", "3f4748", 0.20)
	air.ambient_light_color = Color("7b807d")
	air.ambient_light_energy = 0.082
	var wet := palette["wet_asphalt"] as ShaderMaterial
	wet.set_shader_parameter("lamp_a", Vector3(4.25, 5.85, 4.85))
	wet.set_shader_parameter("lamp_a_color", Vector3(0.76, 0.14, 0.10))
	wet.set_shader_parameter("lamp_b", Vector3(9.38, 3.02, -0.14))
	wet.set_shader_parameter("lamp_b_color", Vector3(0.59, 0.35, 0.17))
	wet.set_shader_parameter("lamp_c", Vector3(9.75, 3.15, -15.1))
	wet.set_shader_parameter("lamp_c_color", Vector3(0.30, 0.38, 0.38))
	add_spawn("default", Vector3(-8, 0.05, 5.8), 0.24)
	add_spawn("from_town", Vector3(9.75, 0.05, -13.45), PI)
	add_spawn("tram_arrival", Vector3(4.18, 0.05, 10.59), 0.0)
	west = WestWing.new(self)
	service = Service.new(self)
	upper = Upper.new(self)
	road = Road.new(self)
	west.build()
	service.build()
	upper.build()
	road.build()
	for p: Vector3 in [Vector3(-8, 0, -12), Vector3(-4.4, -1.7, -18.4), Vector3(12.7, 3.8, 2.2)]:
		var anchor := Marker3D.new()
		add_child(anchor)
		anchor.position = p
		anchor.add_to_group("threat_anchors")

func get_title_camera_transform() -> Dictionary:
	return {"pos": Vector3(-8, 1.6, 1.45), "look_at": Vector3(-8, 1.74, -14.6), "fov": 68.0}

func get_audio_profile() -> Dictionary:
	return {"rain_db": -12.0, "shelter_db": -22.0, "air_db": -23.0, "emitters": [
		{"id": "amber_204_hum", "clip": "motor", "pos": Vector3(13.95, 5, 6.5), "db": -17.0, "autoplay": not game.state.get_flag("motel_204_melted")},
		{"id": "breaker_static", "clip": "static", "pos": Vector3(1.2, 1.3, -4.8), "reach": 6.5, "db": -21.0},
		{"id": "steam", "clip": "surf", "pos": Vector3(-2.5, -0.42, -18.5), "reach": 7.2, "db": -9.0, "autoplay": not game.state.get_flag("boiler_cool")},
		{"id": "cold", "clip": "fan", "pos": Vector3(5.8, 2.1, -20.4), "reach": 6.0, "db": -18.0}
	]}

func zone_at(p: Vector3) -> String:
	if p.x < -9.8 and p.z < 1.8:
		return "苍白松旅馆 · " + ("101" if p.z > -5.4 else ("102" if p.z > -10.8 else "103")) + " 室"
	if p.x < 2.2:
		if p.z >= 1.8:
			return "苍白松旅馆 · 值班接待室" if p.x < -4.6 else "苍白松旅馆 · 经理办公室"
		if p.x < -6.2:
			return "苍白松旅馆 · 拱顶墨绿长廊"
		if p.z > -2.8:
			return "苍白松旅馆 · 清洁间"
		if p.z > -6.8:
			return "洗消楼 · 砖拱长廊"
		if p.z > -11.6:
			return "洗消楼 · 投币洗衣间"
		return "洗消楼 · 半地下锅炉房"
	if p.z < -15.5:
		return "洗消楼 · 样品冷库"
	if p.x >= 14:
		if p.y >= 6.18:
			return "苍白松旅馆 · 阁楼暗腔"
		if p.y > 3.56:
			if p.z < -6:
				return "苍白松旅馆 · 201 天窗房"
			if p.z < -1:
				return "苍白松旅馆 · 202 行李房"
			return "苍白松旅馆 · 203 监视室" if p.z < 4 else "苍白松旅馆 · 204 室"
		if p.z < -6:
			return "加油站 · 值班亭"
		if p.z < 1.8:
			return "加油站 · 便利店"
		return "加油站 · 地下储油井" if p.x > 21 else "加油站 · 修车地沟"
	if p.y > 0.36:
		return "苍白松旅馆 · 二楼雨廊" if p.x > 11.5 else "苍白松旅馆 · 琥珀外梯"
	if p.z < -11.25:
		return "雾中公路 · 47 号检查站"
	if p.z > 9.33:
		return "旧矿轨 · 支线月台"
	if p.x > 7.58 and p.x < 11.2 and absf(p.z) < 3.0:
		return "加油站 · 加油雨棚"
	return "雾中雨夜 · 苍白松前院"

func light_zone_at(p: Vector3) -> String:
	if p.x < -9.8 and p.z < 1.8:
		return "room_101" if p.z > -5.4 else ("room_102" if p.z > -10.8 else "room_103")
	if p.x < 2.2:
		if p.z >= 1.8:
			return "west_hall" if p.x < -4.6 else "office"
		if p.x < -6.2:
			return "west_hall"
		if p.z > -2.8:
			return "cleaning"
		if p.z > -11.6:
			return "west_hall"
		return "boiler"
	if p.z < -15.5:
		return "cold_store"
	if p.x >= 14.0:
		if p.y > 3.55:
			if p.z < -6.0:
				return "room_201"
			if p.z < -1.0:
				return "room_202"
			return "room_203" if p.z < 4.0 else "room_204"
		if p.z < -6.0:
			return "booth"
		if p.z < 1.8:
			return "store"
		return "courtyard"
	return "courtyard"

func visible_light_zones(zone: String) -> Array[String]:
	match zone:
		"room_203":
			return ["room_203", "room_204"]
		"room_204":
			return ["room_204", "room_203"]
		_:
			return [zone]

func viewmodel_light(p: Vector3) -> Color:
	if p.x < 2.2 and p.x > -6.2 and p.z < -2.8:
		return Color("ff8070")
	if p.y > 2.4:
		return Color("ffb052")
	return Color("ffcf96").lerp(Color("a5c1ca"), outdoor_mix)

func update_atmosphere(cam: Vector3, delta: float) -> void:
	flicker_clock += delta
	if is_instance_valid(road.neon):
		var pulse := 1.0 if sin(flicker_clock*11.0)+sin(flicker_clock*27.0) > -1.45 else 0.78
		road.neon.light_energy = 2.4*pulse
	var outside := cam.x > 2.25 and cam.x < 14.0 and cam.z > -15.5
	var stair := outside and cam.y > 1.95
	outdoor_mix = lerpf(outdoor_mix, 0.96 if outside else 0.04, 1.0-exp(-delta*4.5))
	amber_atrium_mix = lerpf(amber_atrium_mix, 1.0 if stair else 0.0, 1.0-exp(-delta*4.0))
	var fog := Color("16181a").lerp(Color("424b4c"), outdoor_mix)
	air.fog_light_color = fog.lerp(Color("79542b"), amber_atrium_mix)
	air.fog_density = lerpf(lerpf(0.18, 0.78, outdoor_mix), 0.81, amber_atrium_mix)
	air.fog_depth_begin = lerpf(2.8, 1.8, amber_atrium_mix)
	air.fog_depth_end = lerpf(25.0, 18.5, amber_atrium_mix)
	air.ambient_light_energy = lerpf(0.085, 0.25, outdoor_mix)

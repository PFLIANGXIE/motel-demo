extends Node3D
class_name AudioDirector

const LOOP_IDS := ["rain", "shelter", "air", "motor", "fan", "static", "surf"]
const SINGLE_IDS := ["thunder", "drip", "switch", "impact", "swing", "equip"]

var clips: Dictionary = {}
var beds: Dictionary = {}
var dynamic_emitters: Dictionary = {}
var voices: Array[AudioStreamPlayer] = []
var last_variant: Dictionary = {}
var last_step := ""
var zone := "黑珀镇"
var street_mix := 0.0
var serial := 0
var thunder_time := 24.0
var silent := false

var master_db_offset := 0.0
var sfx_db_offset := 0.0
var amb_db_offset := 0.0
var profile := {"rain_db": -14.0, "shelter_db": -22.0, "air_db": -24.0}

func _ready() -> void:
	silent = DisplayServer.get_name() == "headless"
	var names: Array = LOOP_IDS + SINGLE_IDS
	for kind in ["stone", "wood", "wet", "metal"]:
		for i in range(1, 4):
			names.append(kind + str(i))
	for id in names:
		var stream: AudioStreamWAV = load("res://assets/field_audio/%s.wav" % id)
		if stream == null:
			continue
		if id in LOOP_IDS:
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			stream.loop_end = roundi(stream.get_length() * stream.mix_rate)
		clips[id] = stream
	for id in ["rain", "shelter", "air"]:
		var bed := AudioStreamPlayer.new()
		add_child(bed)
		bed.stream = clips.get(id)
		bed.volume_db = -55.0
		beds[id] = bed
		if not silent and bed.stream:
			bed.play()
	for i in 8:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)

func apply_volumes(master_lin: float, sfx_lin: float, amb_lin: float) -> void:
	master_db_offset = linear_to_db(maxf(0.001, master_lin))
	sfx_db_offset = linear_to_db(maxf(0.001, sfx_lin))
	amb_db_offset = linear_to_db(maxf(0.001, amb_lin))

func set_level_profile(new_profile: Dictionary) -> void:
	profile = new_profile
	for key in dynamic_emitters.keys():
		var emitter: AudioStreamPlayer3D = dynamic_emitters[key]
		if is_instance_valid(emitter):
			emitter.stop()
			emitter.queue_free()
	dynamic_emitters.clear()
	for entry in new_profile.get("emitters", []):
		add_emitter(
			str(entry["id"]),
			str(entry["clip"]),
			entry["pos"],
			float(entry.get("reach", 8.0)),
			float(entry.get("unit", 2.0)),
			float(entry.get("db", -16.0)),
			bool(entry.get("autoplay", true))
		)

func add_emitter(id: String, clip_id: String, at: Vector3, reach := 8.0, unit := 2.0, db := -16.0, autoplay := true) -> void:
	if not clips.has(clip_id):
		return
	var p := AudioStreamPlayer3D.new()
	add_child(p)
	p.position = at
	p.max_distance = reach
	p.unit_size = unit
	p.attenuation_filter_cutoff_hz = 5500.0
	p.stream = clips[clip_id]
	p.volume_db = db + master_db_offset + amb_db_offset
	dynamic_emitters[id] = p
	if not silent and autoplay:
		p.play()

func sound(id: String, level := -12.0, pitch := 1.0) -> void:
	if silent or not clips.has(id) or voices.is_empty():
		return
	var voice := voices[serial % voices.size()]
	serial += 1
	voice.stream = clips[id]
	voice.volume_db = level + master_db_offset + sfx_db_offset
	voice.pitch_scale = pitch
	voice.play()

func footstep(area: String, running: bool, db_offset := 0.0, pitch_scale := 1.0) -> void:
	var kind := "stone"
	if "公路" in area or "街" in area or "雨" in area or "场" in area:
		kind = "wet"
	elif "旅馆" in area or "房" in area or "大厅" in area or "邮局" in area:
		kind = "wood"
	elif "电车" in area or "铁" in area or "梯" in area or "井" in area:
		kind = "metal"
	var variant: int = (int(last_variant.get(kind, randi_range(0, 2))) + randi_range(1, 2)) % 3
	last_variant[kind] = variant
	last_step = kind + str(variant + 1)
	sound(last_step, (-12.0 if running else -16.5) + db_offset, randf_range(0.95, 1.05) * pitch_scale)

func _attenuate(p: AudioStreamPlayer, target: float, delta: float) -> void:
	p.volume_db = lerpf(p.volume_db, target, 1.0 - exp(-delta * 2.4))

func _process(delta: float) -> void:
	if beds.is_empty():
		return
	var amb_shift := master_db_offset + amb_db_offset
	var rain_target := lerpf(-54.0, float(profile.get("rain_db", -14.0)), street_mix) + amb_shift
	var shelter_target := lerpf(float(profile.get("shelter_db", -22.0)), -38.0, street_mix) + amb_shift
	var air_target := lerpf(float(profile.get("air_db", -24.0)), -42.0, street_mix) + amb_shift
	_attenuate(beds["rain"], rain_target, delta)
	_attenuate(beds["shelter"], shelter_target, delta)
	_attenuate(beds["air"], air_target, delta)
	thunder_time -= delta
	if thunder_time < 0.0:
		sound("thunder", lerpf(-34.0, -19.0, street_mix), randf_range(0.92, 1.04))
		thunder_time = randf_range(30.0, 50.0)

func silence() -> void:
	set_process(false)
	for p in beds.values() + dynamic_emitters.values() + voices:
		if is_instance_valid(p):
			p.stop()
			p.stream = null

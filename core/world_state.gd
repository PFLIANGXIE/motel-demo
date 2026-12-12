extends RefCounted
class_name WorldState

signal state_changed

const SAVE_VERSION := 3
const COMPATIBLE_VERSIONS := [2, 3]

var current_level_id := "01_motel"
var current_spawn_id := "default"
var flags: Dictionary = {}
var picked_items: Dictionary = {}
var unlocked_doors: Dictionary = {}
var documents: Array[String] = []
var document_records: Dictionary = {}
var tram_stations: Array[String] = []
var read_documents: Dictionary = {}
var torch_charge := 100.0
var inventory := InventorySystem.new()

var settings := {
	"mouse_sens": 1.0,
	"master_vol": 0.9,
	"sfx_vol": 0.9,
	"amb_vol": 0.85,
	"fov": 74.0,
	"pixel_preset": 1, # 0=480x270, 1=560x315 (default), 2=640x360, 3=Off
	"dev_mode": false, # false=游玩者模式（沉浸极简）, true=开发者模式（完整UI与调试提示）
}

func reset_new_game(start_level := "01_motel") -> void:
	current_level_id = start_level
	current_spawn_id = "default"
	flags.clear()
	flags["motel_expanded"] = true
	picked_items.clear()
	unlocked_doors.clear()
	documents.clear()
	document_records.clear()
	tram_stations.clear()
	read_documents.clear()
	torch_charge = 100.0
	inventory.reset()
	inventory.add_item("flashlight")
	state_changed.emit()

func set_flag(key: String, value: Variant = true) -> void:
	flags[key] = value
	state_changed.emit()

func get_flag(key: String, default_value: Variant = false) -> Variant:
	return flags.get(key, default_value)

func mark_picked(uid: String) -> void:
	picked_items[uid] = true
	state_changed.emit()

func is_picked(uid: String) -> bool:
	return bool(picked_items.get(uid, false))

func mark_door_unlocked(uid: String) -> void:
	unlocked_doors[uid] = true
	state_changed.emit()

func is_door_unlocked(uid: String) -> bool:
	return bool(unlocked_doors.get(uid, false))

func unlock_station(station_id: String) -> void:
	if not tram_stations.has(station_id):
		tram_stations.append(station_id)
		state_changed.emit()

const PAPER_APPEARANCE := {
	"crumpled": "揉得发皱、边角毛糙的旧纸条，上面沾着深浅不一的暗褐污渍与潦草字迹。",
	"stained": "折过几道的泛黄旧纸页，边缘晕着潮气与水渍，字迹略显洇散。",
	"neat": "保存得相当整洁的平整纸页，折痕规整，字迹清晰可辨。",
	"ledger": "从硬皮登记簿上抄记下来的厚纸页，红栏工整，墨迹沉实。",
}

func collect_document(doc_id: String, title: String, meta: String, body: String, paper_style := "stained") -> void:
	var prev_style := str(document_records.get(doc_id, {}).get("paper_style", ""))
	var resolved_style := paper_style if paper_style != "" else (prev_style if prev_style != "" else "stained")
	document_records[doc_id] = {
		"id": doc_id,
		"title": title,
		"meta": meta,
		"body": body,
		"paper_style": resolved_style,
	}
	_sync_note_item(doc_id)
	if not documents.has(doc_id):
		documents.append(doc_id)
		state_changed.emit()

func _sync_note_item(doc_id: String) -> void:
	var rec: Dictionary = document_records.get(doc_id, {})
	if rec.is_empty():
		return
	var pstyle := str(rec.get("paper_style", "stained"))
	if not PAPER_APPEARANCE.has(pstyle):
		pstyle = "stained"
	var body_str := str(rec.get("body", "")).strip_edges().replace("\n\n", " ").replace("\n", " ")
	var snippet := body_str.left(34) + ("……" if body_str.length() > 34 else "")
	var nid := InventorySystem.note_item_id(doc_id)
	inventory.register_item(nid, {
		"name": str(rec.get("title", doc_id)),
		"tab": "notes",
		"icon": "note_" + pstyle,
		"doc_id": doc_id,
		"paper_style": pstyle,
		"source": str(rec.get("meta", "")),
		"desc": str(PAPER_APPEARANCE[pstyle]) + "\n\n「" + snippet + "」",
	})
	if not inventory.has_item(nid):
		inventory.add_item(nid)

func get_document(doc_id: String) -> Dictionary:
	return document_records.get(doc_id, {})

func mark_document_read(doc_id: String) -> void:
	if doc_id != "":
		read_documents[doc_id] = true

func is_document_read(doc_id: String) -> bool:
	return bool(read_documents.get(doc_id, false))

func unread_document_count() -> int:
	var n := 0
	for d in documents:
		if not is_document_read(d):
			n += 1
	return n

func build_save_payload(player_pos: Vector3, yaw: float, pitch: float, hand: String, lamp_on: bool) -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"level_id": current_level_id,
		"spawn_id": current_spawn_id,
		"position": [player_pos.x, player_pos.y, player_pos.z],
		"yaw": yaw,
		"pitch": pitch,
		"hand": hand,
		"lamp": lamp_on,
		"flags": flags.duplicate(true),
		"picked_items": picked_items.duplicate(true),
		"unlocked_doors": unlocked_doors.duplicate(true),
		"documents": documents.duplicate(),
		"document_records": document_records.duplicate(true),
		"tram_stations": tram_stations.duplicate(),
		"read_documents": read_documents.duplicate(),
		"torch_charge": torch_charge,
		"inventory": inventory.serialize(),
	}

func write_atomic_json(path: String, payload: Dictionary) -> bool:
	var dest := ProjectSettings.globalize_path(path)
	var dir_path := dest.get_base_dir()
	if dir_path != "":
		DirAccess.make_dir_recursive_absolute(dir_path)
	var tmp := dest + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(payload, "\t"))
	f.flush()
	f.close()
	var bak := dest + ".bak"
	if FileAccess.file_exists(dest):
		if FileAccess.file_exists(bak):
			DirAccess.remove_absolute(bak)
		if DirAccess.rename_absolute(dest, bak) != OK:
			return false
	return DirAccess.rename_absolute(tmp, dest) == OK

func read_save_dict(path: String) -> Dictionary:
	for candidate in [path, path + ".bak"]:
		if not FileAccess.file_exists(candidate):
			continue
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(candidate))
		if not (parsed is Dictionary):
			continue
		if not COMPATIBLE_VERSIONS.has(int(parsed.get("version", 0))):
			continue
		var pos = parsed.get("position", [])
		if not (pos is Array) or pos.size() != 3:
			continue
		return parsed
	return {}

func apply_save_dict(data: Dictionary) -> void:
	current_level_id = str(data.get("level_id", "01_motel"))
	current_spawn_id = str(data.get("spawn_id", "default"))
	flags = data.get("flags", {}).duplicate(true)
	picked_items = data.get("picked_items", {}).duplicate(true)
	unlocked_doors = data.get("unlocked_doors", {}).duplicate(true)
	documents.clear()
	for d in data.get("documents", []):
		if d is String:
			documents.append(d)
	document_records = data.get("document_records", {}).duplicate(true)
	tram_stations.clear()
	for st in data.get("tram_stations", []):
		if st is String:
			tram_stations.append(st)
	read_documents = (data.get("read_documents", {}) as Dictionary).duplicate()
	if int(data.get("version", SAVE_VERSION)) < 3:
		# Legacy saves: treat every collected record as already read.
		for d in documents:
			read_documents[d] = true
	torch_charge = clampf(float(data.get("torch_charge", 100.0)), 0.0, 100.0)
	# Register paper-note definitions BEFORE inventory.deserialize so hotbar/tab_grids keep note items!
	for d in documents:
		var rec: Dictionary = document_records.get(d, {})
		if not rec.is_empty():
			var pstyle := str(rec.get("paper_style", "stained"))
			if not PAPER_APPEARANCE.has(pstyle):
				pstyle = "stained"
			inventory.register_item(InventorySystem.note_item_id(d), {
				"name": str(rec.get("title", d)),
				"tab": "notes",
				"icon": "note_" + pstyle,
				"doc_id": d,
				"paper_style": pstyle,
				"source": str(rec.get("meta", "")),
				"desc": str(PAPER_APPEARANCE[pstyle]) + "\n\n" + str(rec.get("body", "")),
			})
	inventory.deserialize(data.get("inventory", []))
	for d in documents:
		_sync_note_item(d)
	# Retain the original portal and item ids for existing stage A journeys.
	if not flags.get("motel_expanded", false):
		flags["motel_expanded"] = true
		if inventory.has_item("room_101_key") or is_door_unlocked("door_motel_101"):
			flags["motel_rack"] = true
			mark_picked("pickup_room_101_key")
		if inventory.has_item("motel_gate_key") or is_door_unlocked("portal_motel_highway_gate"):
			flags["manager_safe"] = true
			mark_picked("pickup_motel_gate_key")
		if is_door_unlocked("portal_motel_highway_gate") or current_level_id == "02_town":
			flags["highway_power"] = true
			flags["store_open"] = true
			mark_picked("pickup_main_fuse")
		if inventory.has_item("festival_photo"):
			mark_picked("pickup_photo_left")
			mark_picked("pickup_photo_right")
			if document_records.has("festival_photo_back"):
				document_records["festival_photo_back"]["body"] = inventory.get_def("festival_photo")["back"]
	if not inventory.has_item("flashlight"):
		inventory.add_item("flashlight")
	state_changed.emit()

func save_settings(path := "user://settings.json") -> bool:
	return write_atomic_json(path, settings)

func load_settings(path := "user://settings.json") -> void:
	if not FileAccess.file_exists(path):
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		for key in settings:
			if parsed.has(key):
				settings[key] = parsed[key]

extends RefCounted
class_name FloorplanLoader
## Converts an exported *.ambermap.json from tools/floorplan_studio.html directly into BaseLevel 3D geometry & pins.

const FLOOR_INDEX := {"B1": -1, "1F": 0, "2F": 1, "3F": 2}

static func build_from_json(level: BaseLevel, json_path: String) -> bool:
	if not FileAccess.file_exists(json_path):
		push_error("Floorplan JSON not found: " + json_path)
		return false
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(json_path))
	if not (parsed is Dictionary):
		push_error("Invalid floorplan JSON: " + json_path)
		return false

	var floor_h := float(parsed.get("floor_height", 3.4))
	for b in parsed.get("blocks", []):
		if not (b is Dictionary):
			continue
		var f_id := str(b.get("floor", "1F"))
		var base_y := float(FLOOR_INDEX.get(f_id, 0)) * floor_h
		var x := float(b.get("x", 0.0))
		var z := float(b.get("z", 0.0))
		var w := maxf(0.5, float(b.get("w", 2.0)))
		var d := maxf(0.5, float(b.get("d", 2.0)))
		var h := maxf(0.2, float(b.get("h", floor_h)))
		var cx := x + w * 0.5
		var cz := z + d * 0.5
		var btype := str(b.get("type", "room"))
		match btype:
			"exterior":
				level.floor_slab(x, x + w, z, z + d, base_y, "wet_asphalt")
			"room", "corridor":
				level.floor_slab(x, x + w, z, z + d, base_y + 0.02, "timber" if btype == "room" else "terrazzo")
				level.floor_slab(x, x + w, z, z + d, base_y + h, "slats")
				level.light(Vector3(cx, base_y + h - 0.55, cz), Color("ffd399"), 1.2, maxf(w, d) * 1.15)
			"wall":
				level.box(Vector3(cx, base_y + h * 0.5, cz), Vector3(w, h, d), "brick", true)
			"prop":
				level.box(Vector3(cx, base_y + h * 0.5, cz), Vector3(w, h, d), "motel_wood", true)
			"amber_lock":
				level.box(Vector3(cx, base_y + h * 0.5, cz), Vector3(w, h, d), "black_amber", true)
			"lock":
				level.box(Vector3(cx, base_y + h * 0.5, cz), Vector3(w, h, d), "rust_iron", true)
			"stairs":
				if d >= w:
					level.stairs(Vector3(cx, base_y, z + d), Vector3(cx, base_y + floor_h, z), w, "steel")
				else:
					level.stairs(Vector3(x, base_y, cz), Vector3(x + w, base_y + floor_h, cz), d, "steel")

	for p in parsed.get("pins", []):
		if not (p is Dictionary):
			continue
		var f_id := str(p.get("floor", "1F"))
		var base_y := float(FLOOR_INDEX.get(f_id, 0)) * floor_h
		var pos := Vector3(float(p.get("x", 0.0)), base_y + 0.05, float(p.get("z", 0.0)))
		var ptype := str(p.get("type", "note"))
		var tag := str(p.get("tag", ""))
		var label_txt := str(p.get("label", ""))
		var note_txt := str(p.get("note", ""))
		match ptype:
			"spawn":
				level.add_spawn(tag if tag != "" else "default", pos, 0.0, 0.0)
			"light":
				level.light(pos + Vector3.UP * 2.4, Color("ff5c42") if "red" in tag else Color("ffbc6e"), 1.8, 8.0)
			"doc", "note":
				var doc := DocumentProp.new()
				doc.uid = str(p.get("id", "doc_" + label_txt))
				doc.doc_id = tag if tag != "" else doc.uid
				doc.doc_title = label_txt if label_txt != "" else "现场便笺"
				doc.doc_meta = str(parsed.get("map_name", "黑珀镇")) + " · " + f_id
				doc.doc_body = note_txt if note_txt != "" else label_txt
				doc.prompt_text = "查看：" + doc.doc_title
				doc.position = pos + Vector3.UP * 0.9
				level.add_child(doc)
				level.box(Vector3.ZERO, Vector3(0.32, 0.03, 0.42), "paper", false, doc)
				doc.bind_to(level)
			"item":
				var pick := PickupItem.new()
				pick.uid = str(p.get("id", "pick_" + tag))
				pick.item_id = tag if tag != "" else "crowbar"
				pick.position = pos + Vector3.UP * 0.85
				level.add_child(pick)
				level.box(Vector3.ZERO, Vector3(0.24, 0.14, 0.24), "brass", false, pick)
				pick.sync_state(level.game)
				pick.bind_to(level)
	return true

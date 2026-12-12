extends RefCounted
class_name MotelZone
## Shared assembly helpers. All pieces live on the same BaseLevel and physics world.

var w: BaseLevel
var state: WorldState

func _init(level: BaseLevel) -> void:
	w = level
	state = w.game.state

func decor(skin := "green_wallpaper", floor_mat := "dark_carpet", industrial := false) -> Dictionary:
	var trim := "coal" if industrial else "mahogany"
	return {"skin": skin, "floor": floor_mat, "ceiling": "cement" if industrial else "slats",
		"beam": "rust_iron" if industrial else "mahogany", "wainscot": "trim" if industrial else "mahogany",
		"wainscot_h": 0.84 if industrial else 0.96, "panels": true, "base": trim,
		"rail": trim, "crown": trim, "casing": "steel" if industrial else "mahogany"}

func opening(u: float, width := 1.5) -> Dictionary:
	return {"a": u - width * 0.5, "b": u + width * 0.5, "top": 2.4, "kind": "door"}

func arch(u: float, width := 2.2) -> Dictionary:
	return {"a": u - width * 0.5, "b": u + width * 0.5, "top": 2.78, "spring": 1.92, "kind": "arch"}

func window(u: float, width := 1.32, glass := "glass") -> Dictionary:
	return {"a": u - width * 0.5, "b": u + width * 0.5, "top": 2.35, "sill": 1.08, "kind": "window", "glass": glass}

func bind(node: Interactable, id: String, p: Vector3) -> void:
	node.uid = id
	node.position = p
	w.add_child(node)
	node.bind_to(w)
	if node.has_method("sync_state"):
		node.sync_state(w.game)

## Axis is the direction along the wall. Swing into the room, clear of the approach.
func door(id: String, p: Vector3, along: Vector3, swing: float, label: String, steel := false,
		item := "", flag := "", hint := "", bolt := Vector3.ZERO, seal: Node3D = null) -> LockedDoor:
	var leaf := w.hinged_door(p - along * 0.71 + Vector3.UP * 0.02, 1.42, 2.34, along,
		"steel" if steel else "panel", "steel" if steel else "mahogany", "brass")
	var d := LockedDoor.new()
	d.required_item = item
	d.required_flag = flag
	d.bolt_side = bolt
	if bolt != Vector3.ZERO:
		d.bolt = PropsKit.sliding_bolt(w, leaf, bolt)
	d.keep_leaf_solid = true
	d.transit_door = true
	d.doorway_floor_pos = p
	d.door_normal = Vector3(-along.z, 0.0, along.x).normalized()
	d.transit_offset = 1.00
	d.prompt_text = label
	d.locked_hint = hint
	d.unlock_toast = "插销滑开。往后两边都能走了。" if bolt != Vector3.ZERO else "门开了。"
	d.open_rotation_y = PI * 0.5 * swing
	d.configure_body(leaf, seal)
	bind(d, id, p + Vector3.UP * 1.26)
	return d

func doc(id: String, p: Vector3, title: String, place: String, body: String, style := "paper", look_prompt := "", paper_style := "") -> DocumentProp:
	var note := DocumentProp.new()
	note.doc_id = id
	note.fixed_fixture = style == "fixture"
	note.doc_title = title
	note.doc_meta = place
	note.doc_body = body
	var resolved_paper := paper_style
	if resolved_paper == "":
		match style:
			"ledger": resolved_paper = "ledger"
			"folder": resolved_paper = "neat"
			"fixture": resolved_paper = "neat"
			"crumpled": resolved_paper = "crumpled"
			_: resolved_paper = "stained"
	note.paper_style = resolved_paper
	if state.documents.has(id):
		state.collect_document(id, title, note.doc_meta, body, resolved_paper)
	if look_prompt != "":
		note.prompt_text = look_prompt
	else:
		match style:
			"ledger": note.prompt_text = "翻开硬皮本"
			"folder": note.prompt_text = "翻看牛皮纸夹"
			"fixture": note.prompt_text = "凑近细看"
			_: note.prompt_text = "看桌上的纸条"
	bind(note, "doc_" + id, p)
	match style:
		"ledger": PropsKit.ledger_book(w, note)
		"paper": PropsKit.note(w, note, resolved_paper)
		"crumpled": PropsKit.note(w, note, "crumpled")
		"folder": PropsKit.note(w, note, true)
	return note

func pickup(id: String, item: String, p: Vector3, amount := 1) -> PickupItem:
	var node := PickupItem.new()
	node.item_id = item
	node.amount = amount
	bind(node, id, p)
	match item:
		"crowbar":
			PropsKit.crowbar_world_prop(w, node)
			node.auto_equip = true
		"dry_battery": PropsKit.dry_battery_prop(w, node, amount)
		"room_101_key", "motel_gate_key", "boiler_key":
			var tag := "red" if item == "motel_gate_key" else ("steel" if item == "boiler_key" else "enamel_green")
			PropsKit.brass_key_prop(w, node, tag)
		"photo_left", "photo_right": PropsKit.torn_photo_prop(w, node, 1.0 if item == "photo_left" else -1.0)
		"laundry_token": PropsKit.token(w, node)
		"main_fuse": PropsKit.fuse(w, node)
		"oath_tape":
			PropsKit.cassette_recorder_prop(w, node)
			node.set_flag_on_pickup = "truth_evidence_oath"
			node.toast_override = "从录音机里退出了这盘沉甸甸的磁带。"
	return node

func mechanism(id: String, p: Vector3, flag: String, label: String, toast: String, lamp: MeshInstance3D = null) -> Mechanism:
	var m := Mechanism.new()
	m.flag_key = flag
	m.active_prompt = label
	m.activate_toast = toast
	m.indicator_mesh = lamp
	m.active_material = w.palette["neon_amber"]
	m.inactive_material = w.palette["neon_red"]
	bind(m, id, p)
	return m

func lock(id: String, p: Vector3, label: String, clue: String, code: String, result: String) -> MechanicalLock:
	var m := MechanicalLock.new()
	m.flag_key = id
	m.title = label
	m.inscription = clue
	m.combination = code
	m.active_prompt = "拨动" + label
	m.activate_toast = result
	bind(m, id, p)
	return m

## Keep covered pickups out of the ray picker, including after a mid-puzzle load.
func reveal(m: Mechanism, contents: Array, cover: Node3D = null) -> void:
	var opened := bool(state.get_flag(m.flag_key))
	if cover:
		cover.visible = not opened
	for node: Interactable in contents:
		node.visible = opened and node.enabled
	m.activated.connect(func(_game):
		var show_contents := func():
			for node: Interactable in contents:
				node.visible = node.enabled
		if cover:
			InteractionMotion.open_cover(cover, show_contents)
		else:
			show_contents.call()
	)

func consume(m: Mechanism, item: String, hint: String) -> void:
	m.required_item = item
	m.locked_hint = hint
	m.activated.connect(func(game):
		game.state.inventory.remove_item(item)
		if game.held_item == item:
			game.held_item = ""
	)

func strike_target(m: Mechanism, size: Vector3) -> void:
	var target := PryTarget.new()
	w.add_child(target)
	target.mechanism = m
	target.position = m.position
	target.collision_layer = 4 if m.enabled else 0
	w.collision(Vector3.ZERO, size, Vector3.ZERO, target)
	m.activated.connect(func(_game): target.collision_layer = 0)

func cache(id: String, p: Vector3, label: String, lid: Node3D, contents: Array) -> LockedDoor:
	var d := LockedDoor.new()
	d.required_item = "bolt_cutters"
	d.prompt_text = label
	d.locked_hint = "铁链锁着。"
	d.unlock_toast = "锈链应声剪断了。"
	d.configure_body(null, lid)
	bind(d, id, p)
	for node: Interactable in contents:
		node.visible = d.is_open and node.enabled
		lid.visibility_changed.connect(func():
			node.visible = not lid.visible and node.enabled
		)
	return d

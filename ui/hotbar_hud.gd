extends Control
class_name HotbarHud
## Exploration HUD drawn on the 2x-scaled 640x360 pixel UI grid.
## Supports two live modes toggled anytime with [F9]:
## - Player Mode (default): ultra-minimal immersive horror (no corner UI, no giant prompt box,
##   subtle center diamond on interactables, auto-hiding hotbar, borderless subtitles).
## - Developer Mode: full zone plaque, live coords & focus UID debug bar, [I]/[J]/evidence
##   badges, full [E] prompt box, and always-visible hotbar.

var game
var zone_panel: PanelContainer
var zone_code_lbl: Label
var zone_name_lbl: Label
var dev_panel: PanelContainer
var dev_lbl: Label

var corner_box: HBoxContainer
var dev_chip: PanelContainer
var bag_badge_lbl: Label
var doc_badge_lbl: Label
var ev_badge_box: HBoxContainer
var ev_badge_lbl: Label

var reticle_dot: TextureRect
var reticle_glyph: TextureRect
var prompt_box: HBoxContainer
var prompt_lbl: Label

var toast_panel: PanelContainer
var toast_lbl: Label
var active_item_lbl: Label

var bar_holder: HBoxContainer
var slot_panels: Array[PanelContainer] = []
var slot_icons: Array[TextureRect] = []
var slot_nums: Array[Label] = []
var slot_counts: Array[Label] = []
var torch_panel: PanelContainer
var torch_icon: TextureRect
var torch_bars: Array[ColorRect] = []
var torch_pct_lbl: Label

var zone_name := ""
var zone_time := 0.0
var toast_time := 0.0
var hotbar_activity := 0.0
var caption_time := 0.0
var flash_slot := -1
var flash_time := 0.0
var blink_clock := 0.0
var _dirty_hotbar := true
var _last_dev := false

func setup(owner_game) -> void:
	game = owner_game
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build_zone_plaque()
	_build_corner_badges()
	_build_reticle_and_prompt()
	_build_bottom_stack()
	if game.state != null and game.state.inventory != null:
		game.state.inventory.changed.connect(func(): _dirty_hotbar = true)
	_last_dev = not game.is_dev_mode()

func _build_zone_plaque() -> void:
	var stack := VBoxContainer.new()
	stack.position = Vector2(10, 10)
	stack.add_theme_constant_override("separation", 4)
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stack)

	zone_panel = PanelContainer.new()
	zone_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zone_panel.add_theme_stylebox_override("panel", PixelTheme.frame("plate", Vector2(7, 4)))
	stack.add_child(zone_panel)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zone_panel.add_child(row)

	var accent := ColorRect.new()
	accent.color = PixelTheme.AMBER
	accent.custom_minimum_size = Vector2(2, 14)
	accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(accent)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 1)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(col)

	zone_code_lbl = PixelTheme.lbl("LOC // 01", 12, PixelTheme.BRASS)
	zone_name_lbl = PixelTheme.lbl("", 12, PixelTheme.INK)
	col.add_child(zone_code_lbl)
	col.add_child(zone_name_lbl)
	zone_panel.visible = false

	dev_panel = PanelContainer.new()
	dev_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dev_panel.add_theme_stylebox_override("panel", PixelTheme.frame("plate", Vector2(6, 2)))
	dev_lbl = PixelTheme.lbl("", 12, PixelTheme.GREEN_OK)
	dev_panel.add_child(dev_lbl)
	stack.add_child(dev_panel)
	dev_panel.visible = false

func _build_corner_badges() -> void:
	var anchor := HBoxContainer.new()
	anchor.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	anchor.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	anchor.offset_left = -310
	anchor.offset_right = -10
	anchor.offset_top = 10
	anchor.offset_bottom = 32
	anchor.alignment = BoxContainer.ALIGNMENT_END
	anchor.add_theme_constant_override("separation", 6)
	anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(anchor)
	corner_box = anchor

	dev_chip = PanelContainer.new()
	dev_chip.add_theme_stylebox_override("panel", PixelTheme.frame("slot_on", Vector2(5, 2)))
	dev_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dev_chip.add_child(PixelTheme.lbl("DEV [F9]", 12, PixelTheme.AMBER_HI))
	anchor.add_child(dev_chip)

	var ev_panel := PanelContainer.new()
	ev_panel.add_theme_stylebox_override("panel", PixelTheme.frame("slot_evidence", Vector2(5, 2)))
	ev_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ev_badge_box = HBoxContainer.new()
	ev_badge_box.add_theme_constant_override("separation", 4)
	ev_badge_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ev_badge_box.add_child(PixelTheme.icon_rect(PixelIcons.get_icon("evidence_gem"), Vector2(12, 12)))
	ev_badge_lbl = PixelTheme.lbl("0/3", 12, PixelTheme.AMBER_HI)
	ev_badge_box.add_child(ev_badge_lbl)
	ev_panel.add_child(ev_badge_box)
	anchor.add_child(ev_panel)
	ev_panel.name = "EvPanel"

	var chip := PanelContainer.new()
	chip.add_theme_stylebox_override("panel", PixelTheme.frame("plate", Vector2(6, 2)))
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ch_row := HBoxContainer.new()
	ch_row.add_theme_constant_override("separation", 8)
	ch_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bag_badge_lbl = PixelTheme.lbl("[I] 携行箱", 12, PixelTheme.SOFT)
	doc_badge_lbl = PixelTheme.lbl("[J] 档案", 12, PixelTheme.SOFT)
	ch_row.add_child(bag_badge_lbl)
	ch_row.add_child(doc_badge_lbl)
	chip.add_child(ch_row)
	anchor.add_child(chip)

func _build_reticle_and_prompt() -> void:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	reticle_dot = PixelTheme.icon_rect(PixelTheme.dot(PixelTheme.INK, 2), Vector2(2, 2))
	center.add_child(reticle_dot)

	reticle_glyph = PixelTheme.icon_rect(PixelIcons.get_icon("dot_diamond"), Vector2(16, 16))
	reticle_glyph.visible = false
	center.add_child(reticle_glyph)

	# Prompt pill directly below screen center (Developer Mode only)
	var wrap := CenterContainer.new()
	wrap.anchor_left = 0.0
	wrap.anchor_right = 1.0
	wrap.anchor_top = 0.56
	wrap.anchor_bottom = 0.66
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wrap)

	prompt_box = HBoxContainer.new()
	prompt_box.add_theme_constant_override("separation", 4)
	prompt_box.alignment = BoxContainer.ALIGNMENT_CENTER
	prompt_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(prompt_box)

	var key_panel := PanelContainer.new()
	key_panel.add_theme_stylebox_override("panel", PixelTheme.frame("keycap", Vector2(5, 2)))
	key_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	key_panel.add_child(PixelTheme.lbl("E", 12, PixelTheme.AMBER_HI))
	prompt_box.add_child(key_panel)

	var text_panel := PanelContainer.new()
	text_panel.add_theme_stylebox_override("panel", PixelTheme.frame("plate", Vector2(8, 2)))
	text_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_lbl = PixelTheme.lbl("", 12, PixelTheme.INK)
	text_panel.add_child(prompt_lbl)
	prompt_box.add_child(text_panel)
	prompt_box.visible = false

func _build_bottom_stack() -> void:
	var bottom := VBoxContainer.new()
	bottom.anchor_left = 0.0
	bottom.anchor_right = 1.0
	bottom.anchor_top = 1.0
	bottom.anchor_bottom = 1.0
	bottom.offset_top = -114
	bottom.offset_bottom = -8
	bottom.alignment = BoxContainer.ALIGNMENT_END
	bottom.add_theme_constant_override("separation", 4)
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bottom)

	# 1. Monologue / subtitle strip (borderless in Player Mode, plated in Dev Mode)
	var toast_center := CenterContainer.new()
	toast_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_child(toast_center)

	toast_panel = PanelContainer.new()
	toast_panel.add_theme_stylebox_override("panel", PixelTheme.empty_box())
	toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_lbl = PixelTheme.lbl("", 12, PixelTheme.INK)
	toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toast_lbl.custom_minimum_size.x = 120
	toast_panel.add_child(toast_lbl)
	toast_center.add_child(toast_panel)
	toast_panel.visible = false

	# 2. Brief active hotbar item name above slots
	var cap_center := CenterContainer.new()
	cap_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_child(cap_center)
	active_item_lbl = PixelTheme.lbl("", 12, PixelTheme.INK)
	active_item_lbl.visible = false
	cap_center.add_child(active_item_lbl)

	# 3. Centered 5-slot hotbar with crisp 1:1 32x32 pixel-art icons + flashlight gauge
	var bar_center := CenterContainer.new()
	bar_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_child(bar_center)

	bar_holder = HBoxContainer.new()
	bar_holder.add_theme_constant_override("separation", 4)
	bar_holder.alignment = BoxContainer.ALIGNMENT_CENTER
	bar_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_center.add_child(bar_holder)

	for i in InventorySystem.HOTBAR_SIZE:
		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(38, 38)
		slot.add_theme_stylebox_override("panel", PixelTheme.frame("slot", Vector2(2, 2)))
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar_holder.add_child(slot)
		slot_panels.append(slot)

		var inner := Control.new()
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(inner)

		var ic := PixelTheme.icon_rect(PixelIcons.get_icon("unknown"), Vector2(32, 32))
		ic.set_anchors_preset(Control.PRESET_CENTER)
		ic.offset_left = -16
		ic.offset_top = -16
		ic.offset_right = 16
		ic.offset_bottom = 16
		ic.visible = false
		inner.add_child(ic)
		slot_icons.append(ic)

		var num := PixelTheme.lbl(str(i + 1), 12, PixelTheme.DIM)
		num.position = Vector2(1, -2)
		inner.add_child(num)
		slot_nums.append(num)

		var cnt := PixelTheme.lbl("", 12, PixelTheme.AMBER_HI)
		cnt.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		cnt.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		cnt.grow_vertical = Control.GROW_DIRECTION_BEGIN
		cnt.offset_left = -24
		cnt.offset_top = -12
		cnt.offset_right = -1
		cnt.offset_bottom = 1
		cnt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		inner.add_child(cnt)
		slot_counts.append(cnt)

	# Separator between quick slots and flashlight gauge
	var sep := ColorRect.new()
	sep.color = PixelTheme.BRASS_DK
	sep.custom_minimum_size = Vector2(1, 28)
	sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_holder.add_child(sep)

	# Flashlight [F] + 6-bar pixel battery gauge
	torch_panel = PanelContainer.new()
	torch_panel.custom_minimum_size = Vector2(46, 38)
	torch_panel.add_theme_stylebox_override("panel", PixelTheme.frame("slot", Vector2(4, 3)))
	torch_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_holder.add_child(torch_panel)

	var t_col := VBoxContainer.new()
	t_col.add_theme_constant_override("separation", 3)
	t_col.alignment = BoxContainer.ALIGNMENT_CENTER
	t_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	torch_panel.add_child(t_col)

	var t_top := HBoxContainer.new()
	t_top.add_theme_constant_override("separation", 2)
	t_top.alignment = BoxContainer.ALIGNMENT_CENTER
	t_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t_col.add_child(t_top)

	torch_icon = PixelTheme.icon_rect(PixelIcons.get_icon("torch_off"), Vector2(16, 16))
	t_top.add_child(torch_icon)
	torch_pct_lbl = PixelTheme.lbl("F", 12, PixelTheme.SOFT)
	t_top.add_child(torch_pct_lbl)

	var bars_row := HBoxContainer.new()
	bars_row.add_theme_constant_override("separation", 2)
	bars_row.alignment = BoxContainer.ALIGNMENT_CENTER
	bars_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t_col.add_child(bars_row)

	for b_i in 6:
		var seg := ColorRect.new()
		seg.custom_minimum_size = Vector2(4, 4)
		seg.color = PixelTheme.AMBER
		seg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bars_row.add_child(seg)
		torch_bars.append(seg)

func show_toast(value: String, duration := 3.0) -> void:
	toast_lbl.text = value
	var width := toast_lbl.get_theme_font("font").get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	toast_lbl.custom_minimum_size.x = clampf(ceilf(width) + 8.0, 120.0, 440.0)
	toast_time = duration

func wake_hotbar(duration := 2.8) -> void:
	hotbar_activity = maxf(hotbar_activity, duration)

func flash_hotbar(slot: int) -> void:
	if slot >= 0 and slot < slot_panels.size():
		PixelMotion.glint(slot_panels[slot])
	flash_slot = slot
	flash_time = 0.35
	hotbar_activity = 3.0
	_dirty_hotbar = true
	if slot >= 0 and slot < InventorySystem.HOTBAR_SIZE:
		var id: String = game.state.inventory.hotbar[slot]
		if id != "":
			var def: Dictionary = game.state.inventory.get_def(id)
			var extra := "  [左键挥击]" if (game.is_dev_mode() and str(def.get("hand_id", "")) == "crowbar") else ""
			var equipped: bool = game.player.status == "crowbar" if id == "crowbar" else game.held_item == id
			active_item_lbl.text = game.state.inventory.display_name(id) + extra
			caption_time = 2.0 if equipped else 0.0

func notify_item(id: String) -> void:
	var inv: InventorySystem = game.state.inventory
	var info: Dictionary = inv.get_def(id)
	if game.is_dev_mode():
		var icon := PixelTheme.icon_rect(PixelIcons.get_icon(str(info.get("icon", "unknown"))), Vector2(32, 32))
		add_child(icon)
		icon.size = Vector2(32, 32)
		var start := (size / 2.0).floor() + Vector2(-16, 16)
		var end := Vector2(start.x, size.y - 44)
		icon.position = start
		var t := icon.create_tween().set_trans(Tween.TRANS_QUAD)
		t.tween_method(func(f: float): icon.position = start.lerp(end, f).round(), 0.0, 1.0, 0.44)
		t.parallel().tween_property(icon, "modulate:a", 0.0, 0.22).set_delay(0.22)
		t.tween_callback(icon.queue_free)
	_dirty_hotbar = true
	var slot: int = inv.hotbar.find(id)
	if slot >= 0:
		hotbar_activity = 3.0
		PixelMotion.glint(slot_panels[slot])
		flash_slot = slot
		flash_time = 0.45

func mark_dirty() -> void:
	_dirty_hotbar = true
	if game != null:
		_sync_mode_style(game.is_dev_mode())

func _glyph_for(node: Node) -> String:
	if node is DocumentProp:
		return "eye"
	if node is PickupItem:
		return "hand"
	if node is LevelPortal:
		return "door"
	if node is LockedDoor and node.latch_released:
		return "door"
	if node is LockedDoor or node is Mechanism:
		return "lock"
	return "eye"

func _refresh_hotbar() -> void:
	_dirty_hotbar = false
	var inv: InventorySystem = game.state.inventory
	for i in InventorySystem.HOTBAR_SIZE:
		var id: String = inv.hotbar[i]
		var is_active := false
		if id != "":
			var def := inv.get_def(id)
			var hand := str(def.get("hand_id", ""))
			if hand != "" and game.player.status == hand:
				is_active = true
			elif game.held_item == id:
				is_active = true
		var is_flash := (i == flash_slot and flash_time > 0.0)
		var kind := "slot_on_glass" if (is_active or is_flash) else "slot_glass"
		slot_panels[i].add_theme_stylebox_override("panel", PixelTheme.frame(kind, Vector2(2, 2)))
		if id == "":
			slot_icons[i].visible = false
			slot_nums[i].add_theme_color_override("font_color", PixelTheme.DIM)
			slot_counts[i].text = ""
		else:
			var def2 := inv.get_def(id)
			slot_icons[i].texture = PixelIcons.get_icon(str(def2.get("icon", "unknown")))
			slot_icons[i].visible = true
			slot_nums[i].add_theme_color_override("font_color", PixelTheme.AMBER_HI if is_active else PixelTheme.SOFT)
			var cnt := inv.count_of(id)
			slot_counts[i].text = ("×%d" % cnt) if cnt > 1 else ""

func _sync_mode_style(dev: bool) -> void:
	_last_dev = dev
	corner_box.visible = dev
	dev_panel.visible = dev
	if dev:
		toast_panel.add_theme_stylebox_override("panel", PixelTheme.frame("plate", Vector2(10, 4)))
		toast_lbl.add_theme_color_override("font_color", PixelTheme.AMBER_HI)
	else:
		toast_panel.add_theme_stylebox_override("panel", PixelTheme.empty_box())
		toast_lbl.add_theme_color_override("font_color", PixelTheme.INK)

func _debug_info(target: Node) -> String:
	var p: Vector3 = game.player.global_position
	var line := "%s  (%.1f, %.1f, %.1f)" % [game.levels.current_level_id, p.x, p.y, p.z]
	if is_instance_valid(target):
		var u: String = str(target.uid) if "uid" in target else str(target.name)
		line += "  |  " + u
		if "required_item" in target and str(target.required_item) != "":
			line += " [item:%s]" % str(target.required_item)
		if "required_flag" in target and str(target.required_flag) != "":
			line += " [flag:%s]" % str(target.required_flag)
		if target is LockedDoor and target.bolt_side != Vector3.ZERO:
			line += " [bolt]"
	if game.levels.current_level != null and game.levels.current_level.has_method("active_light_counts"):
		var lc: Dictionary = game.levels.current_level.active_light_counts()
		line += "  |  L:%d/%d" % [int(lc.get("omnis", 0)), int(lc.get("total_omnis", 0))]
	return line

func update_hud(delta: float) -> void:
	if game == null or game.levels.current_level == null:
		return
	blink_clock += delta
	var dev: bool = game.is_dev_mode()
	if dev != _last_dev:
		_sync_mode_style(dev)

	# 1. Zone plaque (Developer Mode only) + live Dev debug strip
	var location: String = game.levels.current_level.zone_at(game.player.global_position)
	if location != zone_name:
		zone_name = location
		zone_time = 4.2
		var ch_tag := "01" if game.levels.current_level_id == "01_motel" else "02"
		zone_code_lbl.text = "SECTOR // %s" % ch_tag
		zone_name_lbl.text = location
	zone_time = maxf(0.0, zone_time - delta)
	zone_panel.visible = dev and zone_time > 0.0
	zone_panel.modulate.a = minf(1.0, zone_time * 1.4)

	# 2. Corner badges (Developer Mode only)
	if dev:
		var ev_count: int = game.state.inventory.count_truth_evidence()
		var ev_panel := corner_box.get_node("EvPanel") as PanelContainer
		ev_panel.visible = ev_count > 0
		ev_badge_lbl.text = "证物 %d/3" % ev_count
		var unread: int = game.state.unread_document_count()
		if unread > 0:
			doc_badge_lbl.text = "[J] 档案 ●%d" % unread
			doc_badge_lbl.add_theme_color_override("font_color", PixelTheme.BLOOD_HI if fmod(blink_clock, 1.2) < 0.75 else PixelTheme.AMBER_HI)
		else:
			doc_badge_lbl.text = "[J] 档案"
			doc_badge_lbl.add_theme_color_override("font_color", PixelTheme.SOFT)

	# 3. Reticle & Prompt (Ultra-minimal subtle diamond in Player Mode; full [E] box in Dev Mode)
	var target: Node = game.focused_node
	var has_target := is_instance_valid(target)
	if dev:
		dev_lbl.text = _debug_info(target)
		prompt_box.visible = has_target
		reticle_glyph.visible = has_target and not (target is DocumentProp and target.fixed_fixture)
		reticle_dot.visible = not has_target
		if has_target:
			reticle_glyph.texture = PixelIcons.get_icon(_glyph_for(target))
			reticle_glyph.modulate.a = 1.0
			var txt: String = target.get_prompt(game) if target.has_method("get_prompt") else "检查"
			prompt_lbl.text = txt
		else:
			reticle_dot.modulate.a = 0.80 if game.player.status != "empty" else 0.36
	else:
		prompt_box.visible = false
		reticle_glyph.visible = has_target
		reticle_dot.visible = not has_target and game.player.status != "empty"
		if has_target:
			reticle_glyph.texture = PixelIcons.get_icon("dot_diamond")
			reticle_glyph.modulate.a = 0.72 + 0.16 * sin(blink_clock * 3.8)
		else:
			reticle_dot.modulate.a = 0.28

	# 4. Monologue subtitle & brief item caption
	toast_time = maxf(0.0, toast_time - delta)
	toast_panel.visible = toast_time > 0.0
	toast_panel.modulate.a = minf(1.0, toast_time * 2.2)

	caption_time = maxf(0.0, caption_time - delta)
	active_item_lbl.visible = caption_time > 0.0
	active_item_lbl.modulate.a = minf(1.0, caption_time * 1.8)

	# 5. Hotbar refresh & auto-hide in Player Mode (always visible in Dev Mode)
	if flash_time > 0.0:
		flash_time = maxf(0.0, flash_time - delta)
		if flash_time <= 0.0:
			_dirty_hotbar = true
	if _dirty_hotbar:
		_refresh_hotbar()
	hotbar_activity = maxf(0.0, hotbar_activity - delta)
	if dev:
		bar_holder.visible = true
		bar_holder.modulate.a = lerpf(0.84, 1.0, clampf(hotbar_activity, 0.0, 1.0))
	else:
		var bar_a := clampf(hotbar_activity * 1.5, 0.0, 0.94)
		bar_holder.visible = bar_a > 0.01
		bar_holder.modulate.a = bar_a

	# 6. Flashlight status + 6-bar battery gauge
	var lamp_on: bool = game.player.lamp_on
	var charge: float = game.state.torch_charge
	torch_panel.add_theme_stylebox_override("panel", PixelTheme.frame("slot_on_glass" if lamp_on else "slot_glass", Vector2(4, 3)))
	torch_icon.texture = PixelIcons.get_icon("torch_on" if lamp_on else "torch_off")
	torch_pct_lbl.text = "F"
	torch_pct_lbl.add_theme_color_override("font_color", PixelTheme.AMBER_HI if lamp_on else PixelTheme.SOFT)
	var lit_bars := int(ceil(charge / (100.0 / 6.0)))
	var low := charge <= 20.0
	for b_i in 6:
		if b_i < lit_bars:
			if low:
				torch_bars[b_i].color = PixelTheme.BLOOD_HI if fmod(blink_clock, 0.7) < 0.45 else PixelTheme.BLOOD
			else:
				torch_bars[b_i].color = PixelTheme.AMBER_HI if lamp_on else PixelTheme.BRASS
		else:
			torch_bars[b_i].color = Color("1e1a16")

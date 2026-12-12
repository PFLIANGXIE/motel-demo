extends Control
class_name BackpackMenu
## Semi-transparent smoked-glass 6-tab survival-horror backpack with crisp 32x32
## pixel icon grid, full drag-and-drop rearrangement + hotbar binding, front/back
## inspection, tactile paper-note opening, and item combination.

const PAPER_TAG := {
	"crumpled": "褶皱沾污",
	"stained": "泛黄折痕",
	"neat": "保存整洁",
	"ledger": "硬皮登记",
}

var game
var ui
var active_tab := "tools"
var selected_id := ""
var showing_back := false
var combine_source := ""
var first_focus: Button = null
var detailed_icon: TextureRect
var previous_id := ""
var previous_back := false

func build(owner_game, owner_ui) -> Control:
	game = owner_game
	ui = owner_ui
	first_focus = null
	if game.pending_bag_tab != "" and InventorySystem.TABS.has(game.pending_bag_tab):
		active_tab = game.pending_bag_tab
		game.pending_bag_tab = ""
	if game.pending_bag_item != "":
		selected_id = game.pending_bag_item
		game.pending_bag_item = ""
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_render()
	return self

func _render() -> void:
	for ch in get_children():
		remove_child(ch)
		ch.queue_free()
	first_focus = null

	var inv: InventorySystem = game.state.inventory
	var grid_slots := inv.grid_slots_for(active_tab)
	var tab_items := inv.items_in_tab(active_tab)
	if not tab_items.has(selected_id):
		selected_id = tab_items[0] if not tab_items.is_empty() else ""
		showing_back = false
	if combine_source != "" and not inv.has_item(combine_source):
		combine_source = ""

	# Soft translucent dim so the live 3D room gently shows behind the backpack
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.016, 0.02, 0.30)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(564, 328)
	frame.add_theme_stylebox_override("panel", PixelTheme.frame("panel_glass", Vector2(10, 8)))
	center.add_child(frame)

	var root_col := VBoxContainer.new()
	root_col.add_theme_constant_override("separation", 6)
	frame.add_child(root_col)

	# ---- Top Case Navigation Header ----
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	root_col.add_child(top)

	var dev: bool = game.is_dev_mode()
	var btn_bag := _mk_btn("携行箱 [I]" if dev else "携行箱", func(): pass, "tab_glass", true, Vector2(8, 3))
	top.add_child(btn_bag)
	var unread: int = game.state.unread_document_count()
	var doc_title := ("纸条档案 [J]" if dev else "纸条总览") + ((" (%d新)" % unread) if unread > 0 else "")
	var btn_doc := _mk_btn(doc_title, func():
		ui.play_ui_sfx("click")
		game.doc_sheet_only = false
		game.set_mode("document")
	, "tab_glass", false, Vector2(8, 3))
	top.add_child(btn_doc)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)

	var ev_cnt: int = inv.count_truth_evidence()
	var stat_txt := ("证物 %d/3  |  电量 %d%%" % [ev_cnt, int(round(game.state.torch_charge))]) if dev else ("电量 %d%%" % int(round(game.state.torch_charge)))
	var stat := PixelTheme.lbl(stat_txt, 12, PixelTheme.AMBER)
	top.add_child(stat)

	var btn_close := _mk_btn("返回 [Esc]" if dev else "返回", func():
		ui.play_ui_sfx("click")
		game.set_mode("play")
	, "button_glass", false, Vector2(6, 2))
	top.add_child(btn_close)

	PixelTheme.hrule(root_col, PixelTheme.BRASS_DK, 1)

	# ---- 6 Category Tabs (工具 / 解谜 / 钥匙 / 纸条 / 补给 / 证物) ----
	var tabs_row := HBoxContainer.new()
	tabs_row.add_theme_constant_override("separation", 4)
	root_col.add_child(tabs_row)

	for tab_id in InventorySystem.TABS:
		var list := inv.items_in_tab(tab_id)
		var caption := "%s(%d)" % [InventorySystem.TAB_NAMES[tab_id], list.size()]
		var is_on: bool = (tab_id == active_tab)
		var tb := _mk_btn(caption, func():
			ui.play_ui_sfx("tick")
			active_tab = tab_id
			showing_back = false
			_render()
		, "tab_glass", is_on, Vector2(5, 3))
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tabs_row.add_child(tb)

	# Combine Mode Banner
	if combine_source != "":
		var src_name := inv.display_name(combine_source)
		var banner := PanelContainer.new()
		banner.add_theme_stylebox_override("panel", PixelTheme.frame("slot_on_glass", Vector2(6, 2)))
		var b_row := HBoxContainer.new()
		b_row.add_theme_constant_override("separation", 8)
		banner.add_child(b_row)
		b_row.add_child(PixelTheme.lbl("组合模式：选择要与「%s」拼合的物品（或直接拖拽重叠）" % src_name, 12, PixelTheme.AMBER_HI))
		var b_sp := Control.new()
		b_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b_row.add_child(b_sp)
		b_row.add_child(_mk_btn("取消", func():
			combine_source = ""
			ui.play_ui_sfx("tick")
			_render()
		, "button_glass", false, Vector2(5, 1)))
		root_col.add_child(banner)

	# ---- Main Split: Left Draggable Icon Grid | Right Examine & Actions ----
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 8)
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_col.add_child(split)

	# Left Translucent Moss-Glass Grid Container
	var grid_frame := PanelContainer.new()
	grid_frame.custom_minimum_size = Vector2(214, 178)
	grid_frame.add_theme_stylebox_override("panel", PixelTheme.frame("panel_moss_glass", Vector2(6, 6)))
	split.add_child(grid_frame)

	var grid_scroll := ScrollContainer.new()
	grid_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	PixelTheme.style_scroll(grid_scroll, false)
	grid_frame.add_child(grid_scroll)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	grid_scroll.add_child(grid)

	for idx in grid_slots.size():
		grid.add_child(_build_grid_slot(idx, grid_slots[idx]))

	# Right Translucent Examine & Actions Panel
	var right_frame := PanelContainer.new()
	right_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_frame.add_theme_stylebox_override("panel", PixelTheme.frame("slot_glass", Vector2(8, 6)))
	split.add_child(right_frame)

	var right_col := VBoxContainer.new()
	right_col.add_theme_constant_override("separation", 5)
	right_frame.add_child(right_col)
	_build_examine_pane(right_col)

	PixelTheme.hrule(root_col, PixelTheme.BRASS_DK, 1)

	# ---- Bottom Live 5-Slot Draggable Quickbar (accepts ANY item & paper notes!) ----
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 5)
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	root_col.add_child(foot)

	foot.add_child(PixelTheme.lbl("快捷栏：", 12, PixelTheme.SOFT))
	for s_i in InventorySystem.HOTBAR_SIZE:
		foot.add_child(_build_hotbar_slot(s_i))

	if dev:
		var hint := PixelTheme.lbl("拖拽换位/绑栏 · 右键解绑", 12, PixelTheme.DIM)
		foot.add_child(hint)

	if is_instance_valid(first_focus):
		first_focus.grab_focus()

func _build_grid_slot(idx: int, id: String) -> BackpackSlot:
	var inv: InventorySystem = game.state.inventory
	var btn := BackpackSlot.new()
	btn.slot_kind = "grid"
	btn.tab_id = active_tab
	btn.slot_index = idx
	btn.item_id = id
	btn.on_drop_cb = _handle_slot_drop
	btn.name = ("item_" + id) if id != "" else ("grid_slot_%d" % idx)
	btn.custom_minimum_size = Vector2(46, 40)
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if id != "" else Control.CURSOR_ARROW

	if id == "":
		btn.add_theme_stylebox_override("normal", PixelTheme.frame("slot_empty_glass", Vector2(2, 2)))
		btn.add_theme_stylebox_override("hover", PixelTheme.frame("slot_glass", Vector2(2, 2)))
		btn.add_theme_stylebox_override("pressed", PixelTheme.frame("slot_glass", Vector2(2, 2)))
		btn.add_theme_stylebox_override("focus", PixelTheme.frame("slot_glass", Vector2(2, 2)))
		return btn

	var def := inv.get_def(id)
	var is_sel: bool = (id == selected_id)
	var is_src: bool = (id == combine_source)
	var is_ev: bool = bool(def.get("truth_evidence", false))
	var spent: bool = inv.is_used(id)
	var tex := PixelIcons.get_icon(str(def.get("icon", "unknown")), spent)
	btn.icon_tex = tex

	var base_kind := "slot_on_glass" if (is_sel or is_src) else ("slot_evidence_glass" if is_ev else "slot_glass")
	btn.add_theme_stylebox_override("normal", PixelTheme.frame(base_kind, Vector2(2, 2)))
	btn.add_theme_stylebox_override("hover", PixelTheme.frame("slot_on_glass" if is_src else "slot_hover_glass", Vector2(2, 2)))
	btn.add_theme_stylebox_override("pressed", PixelTheme.frame("slot_on_glass", Vector2(2, 2)))
	btn.add_theme_stylebox_override("focus", PixelTheme.frame("slot_on_glass", Vector2(2, 2)))

	var inner := Control.new()
	inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(inner)

	var ic := PixelTheme.icon_rect(tex, Vector2(32, 32))
	ic.set_anchors_preset(Control.PRESET_CENTER)
	ic.offset_left = -16
	ic.offset_top = -16
	ic.offset_right = 16
	ic.offset_bottom = 16
	inner.add_child(ic)

	var hslot: int = inv.hotbar.find(id)
	if hslot >= 0:
		var hb_tag := PixelTheme.lbl(str(hslot + 1), 12, PixelTheme.AMBER_HI)
		hb_tag.position = Vector2(2, -1)
		inner.add_child(hb_tag)

	var cnt := inv.count_of(id)
	if cnt > 1:
		var c_lbl := PixelTheme.lbl("×%d" % cnt, 12, PixelTheme.AMBER_HI)
		c_lbl.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		c_lbl.offset_left = -24
		c_lbl.offset_top = -13
		c_lbl.offset_right = -2
		c_lbl.offset_bottom = 0
		c_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		inner.add_child(c_lbl)
	elif spent:
		var u_lbl := PixelTheme.lbl("用毕", 12, PixelTheme.DIM)
		u_lbl.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		u_lbl.offset_left = -28
		u_lbl.offset_top = -13
		u_lbl.offset_right = -1
		u_lbl.offset_bottom = 0
		u_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		inner.add_child(u_lbl)

	btn.pressed.connect(func():
		if combine_source != "":
			if combine_source == id:
				combine_source = ""
				ui.play_ui_sfx("tick")
				_render()
				return
			_try_combine_pair(combine_source, id)
		else:
			ui.play_ui_sfx("tick")
			selected_id = id
			showing_back = false
			_render()
	)
	if is_sel and first_focus == null:
		first_focus = btn
	return btn

func _build_hotbar_slot(s_i: int) -> BackpackSlot:
	var inv: InventorySystem = game.state.inventory
	var hid: String = inv.hotbar[s_i]
	var slot_btn := BackpackSlot.new()
	slot_btn.slot_kind = "hotbar"
	slot_btn.slot_index = s_i
	slot_btn.item_id = hid
	slot_btn.name = "hotbar_slot_%d" % s_i
	slot_btn.on_drop_cb = _handle_slot_drop
	slot_btn.on_right_click_cb = _handle_hotbar_right_click
	slot_btn.custom_minimum_size = Vector2(54, 36)
	var is_sel_bound: bool = (selected_id != "" and hid == selected_id)
	PixelTheme.style_button(slot_btn, "button_glass", 12, is_sel_bound, Vector2(3, 1))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot_btn.add_child(row)
	row.add_child(PixelTheme.lbl(str(s_i + 1), 12, PixelTheme.AMBER_HI if is_sel_bound else PixelTheme.DIM))
	if hid != "":
		var hdef := inv.get_def(hid)
		var htex := PixelIcons.get_icon(str(hdef.get("icon", "unknown")), inv.is_used(hid))
		slot_btn.icon_tex = htex
		row.add_child(PixelTheme.icon_rect(htex, Vector2(32, 32)))
	else:
		row.add_child(PixelTheme.lbl("--", 12, PixelTheme.DIM))

	slot_btn.pressed.connect(func():
		if selected_id != "":
			inv.bind_hotbar(s_i, selected_id)
			ui.play_ui_sfx("click")
			game.hud.mark_hotbar_dirty()
			game.persist()
			_render()
	)
	if is_sel_bound:
		PixelMotion.glint(slot_btn)
	return slot_btn

func _handle_slot_drop(data: Dictionary, target: BackpackSlot) -> void:
	var inv: InventorySystem = game.state.inventory
	var src_kind := str(data.get("kind", ""))
	var src_idx := int(data.get("idx", -1))
	var src_id := str(data.get("id", ""))
	if src_id == "":
		return

	if target.slot_kind == "grid":
		if src_kind == "hotbar":
			inv.unbind_hotbar_slot(src_idx)
			ui.play_ui_sfx("tick")
			game.hud.mark_hotbar_dirty()
			game.persist()
			_render()
			return
		if src_kind == "grid" and str(data.get("tab", "")) == target.tab_id:
			var res := inv.move_grid_item(target.tab_id, src_idx, target.slot_index)
			if res == "moved":
				ui.play_ui_sfx("tick")
				selected_id = src_id
				game.persist()
				_render()
			elif res.begins_with("combine:"):
				var dst_id := res.substr(8)
				_try_combine_pair(src_id, dst_id, target.slot_index)
	elif target.slot_kind == "hotbar":
		if src_kind == "grid":
			inv.bind_hotbar(target.slot_index, src_id)
			selected_id = src_id
			ui.play_ui_sfx("click")
			game.hud.mark_hotbar_dirty()
			game.persist()
			_render()
		elif src_kind == "hotbar" and src_idx != target.slot_index:
			inv.swap_hotbar(src_idx, target.slot_index)
			ui.play_ui_sfx("tick")
			game.hud.mark_hotbar_dirty()
			game.persist()
			_render()

func _handle_hotbar_right_click(target: BackpackSlot) -> void:
	var inv: InventorySystem = game.state.inventory
	inv.unbind_hotbar_slot(target.slot_index)
	ui.play_ui_sfx("tick")
	game.hud.mark_hotbar_dirty()
	game.persist()
	_render()

func _try_combine_pair(src: String, dst: String, dest_cell := -1) -> void:
	var inv: InventorySystem = game.state.inventory
	combine_source = ""
	var recipe := inv.find_recipe(src, dst)
	if game.combine_items(src, dst):
		var res_id := str(recipe.result)
		if dest_cell >= 0:
			var tab := inv.tab_of(res_id)
			var slots := inv.grid_slots_for(tab)
			var cur := slots.find(res_id)
			if cur >= 0 and cur != dest_cell and dest_cell < slots.size():
				inv.move_grid_item(tab, cur, dest_cell)
		selected_id = res_id
		showing_back = false
		_render()
		_merge(src, dst)
	else:
		_render()
		PixelMotion.shake(self)

func _build_examine_pane(parent: VBoxContainer) -> void:
	var inv: InventorySystem = game.state.inventory
	if selected_id == "":
		var empty_lbl := PixelTheme.para(parent, "〔%s〕里空着。" % InventorySystem.TAB_NAMES.get(active_tab, ""), 12, PixelTheme.SOFT)
		empty_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		if active_tab == "evidence" and game.is_dev_mode():
			PixelTheme.para(parent, "折返前期区域，用后期工具打开被黑珀与铁链封锁的地点，找回全部 3 件真实异议证物。", 12, PixelTheme.DIM)
		return

	var def := inv.get_def(selected_id)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	parent.add_child(head)

	# Exact 2x crisp pixel magnifier box (64x64 from 32x32 native icon inside 72x72 glass frame!)
	var stage := PanelContainer.new()
	stage.custom_minimum_size = Vector2(72, 72)
	stage.add_theme_stylebox_override("panel", PixelTheme.frame("panel_moss_glass", Vector2(4, 4)))
	var big_ic := PixelTheme.icon_rect(PixelIcons.get_icon(str(def.get("icon", "unknown")), inv.is_used(selected_id)), Vector2(64, 64))
	stage.add_child(big_ic)
	detailed_icon = big_ic
	if selected_id == previous_id and previous_back != showing_back:
		_flip(big_ic)
	else:
		big_ic.flip_h = showing_back
		if previous_id != selected_id:
			PixelMotion.glint(big_ic)
	previous_id = selected_id
	previous_back = showing_back
	head.add_child(stage)

	var meta_col := VBoxContainer.new()
	meta_col.add_theme_constant_override("separation", 2)
	meta_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(meta_col)

	var dev_m: bool = game.is_dev_mode()
	var code_txt := ("%s  //  %s" % [InventorySystem.TAB_CODES.get(active_tab, "ITEM"), str(def.get("source", ""))]) if dev_m else str(def.get("source", ""))
	if code_txt != "":
		meta_col.add_child(PixelTheme.lbl(code_txt, 12, PixelTheme.BRASS))
	meta_col.add_child(PixelTheme.lbl(inv.display_name(selected_id), 12, PixelTheme.AMBER_HI))

	var tags := ""
	var hslot: int = inv.hotbar.find(selected_id)
	if hslot >= 0:
		tags += "[快捷栏 %d] " % (hslot + 1)
	var pstyle := str(def.get("paper_style", ""))
	if pstyle != "" and PAPER_TAG.has(pstyle):
		tags += "[%s] " % str(PAPER_TAG[pstyle])
	if inv.is_used(selected_id):
		tags += "[已用过] "
	if dev_m and bool(def.get("truth_evidence", false)):
		tags += "[关键真相证物] "
	if bool(inv.examined.get(selected_id, false)):
		tags += "[已翻看] "
	if tags != "":
		meta_col.add_child(PixelTheme.lbl(tags.strip_edges(), 12, PixelTheme.GREEN_OK if not (dev_m and bool(def.get("truth_evidence", false))) else PixelTheme.BLOOD_HI))

	PixelTheme.hrule(parent, PixelTheme.BRASS_DK, 1)

	# Description / Back-Inscription Toggle Box
	var body_scroll := ScrollContainer.new()
	body_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	PixelTheme.style_scroll(body_scroll, false)
	parent.add_child(body_scroll)

	var body_box := VBoxContainer.new()
	body_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_box.add_theme_constant_override("separation", 4)
	body_scroll.add_child(body_box)

	var back_txt := str(def.get("back", ""))
	if showing_back and back_txt != "":
		body_box.add_child(PixelTheme.lbl("▸ 背面检视 / 隐藏刻字", 12, PixelTheme.AMBER))
		PixelTheme.para(body_box, back_txt, 12, PixelTheme.PAPER)
	else:
		PixelTheme.para(body_box, str(def.get("desc", "")), 12, PixelTheme.INK)

	# Action buttons row
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 4)
	parent.add_child(actions)

	var doc_id := str(def.get("doc_id", ""))
	var hand_id := str(def.get("hand_id", ""))
	if doc_id != "":
		actions.add_child(_mk_btn("展开纸张", func():
			ui.play_ui_sfx("page")
			game.open_document(doc_id, true)
		, "button_glass", true, Vector2(7, 3)))
	elif hand_id != "":
		var equipped: bool = (game.player.status == hand_id)
		actions.add_child(_mk_btn("收起工具" if equipped else "手持装备", func():
			game.equip_hand("empty" if equipped else hand_id, true)
			game.set_mode("play")
		, "button_glass", not equipped, Vector2(7, 3)))
	elif str(def.get("use", "")) != "" or selected_id == "flashlight":
		actions.add_child(_mk_btn("开关手电" if selected_id == "flashlight" else "使用物品", func():
			game.use_item(selected_id)
			_render()
		, "button_glass", true, Vector2(7, 3)))

	if back_txt != "":
		actions.add_child(_mk_btn("看回正面" if showing_back else "检视背面", func():
			showing_back = not showing_back
			if showing_back:
				game.examine_item(selected_id)
			else:
				ui.play_ui_sfx("tick")
			_render()
		, "button_glass", showing_back, Vector2(7, 3)))

	if active_tab == "puzzle" or _has_recipe(selected_id):
		var combining_this: bool = (combine_source == selected_id)
		actions.add_child(_mk_btn("取消组合" if combining_this else "组合", func():
			combine_source = "" if combining_this else selected_id
			ui.play_ui_sfx("click")
			_render()
		, "button_glass", combining_this, Vector2(7, 3)))

	if hslot >= 0:
		actions.add_child(_mk_btn("移出快捷栏", func():
			inv.unbind_hotbar(selected_id)
			ui.play_ui_sfx("tick")
			game.hud.mark_hotbar_dirty()
			game.persist()
			_render()
		, "button_glass", false, Vector2(6, 3)))

func _has_recipe(id: String) -> bool:
	for r in InventorySystem.RECIPES:
		if r["a"] == id or r["b"] == id:
			return true
	return false

func _mk_btn(caption: String, fn: Callable, kind := "button_glass", active := false, pad := Vector2(6, 3)) -> Button:
	var b := Button.new()
	if caption == "组合":
		b.name = "combine"
	b.text = caption
	PixelTheme.style_button(b, kind, 12, active, pad)
	b.pressed.connect(fn)
	return b

func cancel_submode() -> bool:
	if combine_source != "":
		combine_source = ""
		ui.play_ui_sfx("tick")
		_render()
		return true
	return false

func handle_key(code: Key) -> bool:
	var inv: InventorySystem = game.state.inventory
	match code:
		KEY_Q, KEY_LEFT:
			var idx := posmod(InventorySystem.TABS.find(active_tab) - 1, InventorySystem.TABS.size())
			active_tab = InventorySystem.TABS[idx]
			showing_back = false
			ui.play_ui_sfx("tick")
			_render()
			return true
		KEY_E, KEY_RIGHT:
			var idx := posmod(InventorySystem.TABS.find(active_tab) + 1, InventorySystem.TABS.size())
			active_tab = InventorySystem.TABS[idx]
			showing_back = false
			ui.play_ui_sfx("tick")
			_render()
			return true
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5:
			if selected_id != "":
				inv.bind_hotbar(int(code - KEY_1), selected_id)
				ui.play_ui_sfx("click")
				game.hud.mark_hotbar_dirty()
				game.persist()
				_render()
				return true
		KEY_F:
			if selected_id != "" and str(inv.get_def(selected_id).get("back", "")) != "":
				showing_back = not showing_back
				if showing_back:
					game.examine_item(selected_id)
				_render()
				return true
	return false

func _flip(icon: TextureRect) -> void:
	icon.pivot_offset = Vector2(32, 32)
	icon.flip_h = not showing_back
	var t := icon.create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(icon, "scale:x", 0.04, 0.11)
	t.tween_callback(icon.set.bind("flip_h", showing_back))
	t.tween_property(icon, "scale:x", 1.0, 0.13)
	t.tween_callback(func(): PixelMotion.glint(icon))

func _merge(a: String, b: String) -> void:
	var dest := detailed_icon
	dest.modulate.a = 0.0
	for id: String in [a, b]:
		var def: Dictionary = game.state.inventory.get_def(id)
		var piece := PixelTheme.icon_rect(PixelIcons.get_icon(def.icon), Vector2(56, 56))
		var layer := Control.new()
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dest.get_parent().add_child(layer)
		layer.add_child(piece)
		piece.position.y = 4
		piece.pivot_offset = Vector2(28, 28)
		var dx := -46.0 if id == "photo_left" else 46.0
		var t := piece.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		t.tween_method(func(f: float): piece.position.x = round(4.0 + dx * f), 1.0, 0.0, 0.29)
		t.tween_callback(layer.queue_free)
	var reveal := dest.create_tween()
	reveal.tween_interval(0.28)
	reveal.tween_property(dest, "modulate:a", 1.0, 0.06)
	reveal.tween_callback(func(): PixelMotion.glint(dest))

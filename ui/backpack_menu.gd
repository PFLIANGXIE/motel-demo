extends Control
class_name BackpackMenu
## Streamlined 2-page semi-transparent smoked-glass pixel backpack:
## - Page 1 ("items"): All physical gear together, automatically sorted (tools -> keys -> puzzle -> supplies -> evidence -> used keys),
##   with 1-click actions, drag-to-combine, and drag-to-hotbar.
## - Page 2 ("docs"): All collected paper notes/documents on the left with their physical paper icons,
##   rendered immediately on weathered tactile pixel paper on the right, also draggable onto hotbar [1-5].

const PAPER_LABELS := {
	"crumpled": "褶皱沾污的纸条",
	"stained": "泛黄折痕旧纸",
	"neat": "保存整洁的纸页",
	"ledger": "硬皮登记簿内页",
}

var game
var ui
var active_page := "items" # "items" or "docs"
var selected_id := ""
var selected_doc_id := ""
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
	if game.pending_bag_tab in ["items", "docs"]:
		active_page = game.pending_bag_tab
		game.pending_bag_tab = ""
	elif game.pending_bag_tab == "notes":
		active_page = "docs"
		game.pending_bag_tab = ""
	elif game.pending_bag_tab != "":
		active_page = "items"
		game.pending_bag_tab = ""
	if game.pending_bag_item != "":
		var pid: String = game.pending_bag_item
		game.pending_bag_item = ""
		if pid.begins_with("note_"):
			active_page = "docs"
			selected_doc_id = pid.substr(5)
		else:
			active_page = "items"
			selected_id = pid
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
	var gear_items := inv.sorted_gear_items()
	var docs: Array[String] = game.state.documents

	if not gear_items.has(selected_id):
		selected_id = gear_items[0] if not gear_items.is_empty() else ""
		showing_back = false
	if combine_source != "" and not inv.has_item(combine_source):
		combine_source = ""
	if not docs.is_empty():
		if not docs.has(selected_doc_id):
			selected_doc_id = game.active_doc_id if docs.has(game.active_doc_id) else docs[-1]
		if active_page == "docs":
			game.active_doc_id = selected_doc_id
			game.state.mark_document_read(selected_doc_id)
	else:
		selected_doc_id = ""

	# Soft translucent dim so the live 3D room gently breathes behind the backpack
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.016, 0.02, 0.30)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(564, 326)
	frame.add_theme_stylebox_override("panel", PixelTheme.frame("panel_glass", Vector2(10, 8)))
	center.add_child(frame)

	var root_col := VBoxContainer.new()
	root_col.add_theme_constant_override("separation", 6)
	frame.add_child(root_col)

	# ---- Top Bar: Only 2 Clean Pages (物品 | 档案资料) ----
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	root_col.add_child(top)

	var dev: bool = game.is_dev_mode()
	var items_cap := ("物品(%d) [I]" if dev else "物品(%d)") % gear_items.size()
	var btn_items := _mk_btn(items_cap, func():
		if active_page != "items":
			ui.play_ui_sfx("tick")
			active_page = "items"
			showing_back = false
			_render()
	, "tab_glass", active_page == "items", Vector2(10, 3))
	btn_items.name = "page_items"
	top.add_child(btn_items)

	var unread: int = game.state.unread_document_count()
	var doc_base := ("档案资料(%d) [J]" if dev else "档案资料(%d)") % docs.size()
	var doc_cap := doc_base + ((" · %d新" % unread) if unread > 0 else "")
	var btn_docs := _mk_btn(doc_cap, func():
		if active_page != "docs":
			ui.play_ui_sfx("page")
			active_page = "docs"
			combine_source = ""
			_render()
	, "tab_glass", active_page == "docs", Vector2(10, 3))
	btn_docs.name = "page_docs"
	top.add_child(btn_docs)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)

	var ev_cnt: int = inv.count_truth_evidence()
	var stat_txt := ("证物 %d/3  |  电量 %d%%" % [ev_cnt, int(round(game.state.torch_charge))]) if dev else ("电量 %d%%" % int(round(game.state.torch_charge)))
	top.add_child(PixelTheme.lbl(stat_txt, 12, PixelTheme.AMBER))

	var btn_close := _mk_btn("返回 [Esc]" if dev else "返回", func():
		ui.play_ui_sfx("click")
		game.set_mode("play")
	, "button_glass", false, Vector2(6, 2))
	top.add_child(btn_close)

	PixelTheme.hrule(root_col, PixelTheme.BRASS_DK, 1)

	# Combine Mode Banner (Page 1 only)
	if active_page == "items" and combine_source != "":
		var src_name := inv.display_name(combine_source)
		var banner := PanelContainer.new()
		banner.add_theme_stylebox_override("panel", PixelTheme.frame("slot_on_glass", Vector2(6, 2)))
		var b_row := HBoxContainer.new()
		b_row.add_theme_constant_override("separation", 8)
		banner.add_child(b_row)
		b_row.add_child(PixelTheme.lbl("选择要与「%s」拼合的物品（也可直接拖到一起）" % src_name, 12, PixelTheme.AMBER_HI))
		var b_sp := Control.new()
		b_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b_row.add_child(b_sp)
		b_row.add_child(_mk_btn("取消", func():
			combine_source = ""
			ui.play_ui_sfx("tick")
			_render()
		, "button_glass", false, Vector2(5, 1)))
		root_col.add_child(banner)

	# ---- Page Content ----
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 8)
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_col.add_child(split)

	if active_page == "items":
		_build_items_page(split, gear_items)
	else:
		_build_docs_page(split, docs)

	PixelTheme.hrule(root_col, PixelTheme.BRASS_DK, 1)

	# ---- Bottom Live 5-Slot Draggable Quickbar (accepts both gear & paper notes!) ----
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 5)
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	root_col.add_child(foot)

	foot.add_child(PixelTheme.lbl("快捷栏：", 12, PixelTheme.SOFT))
	for s_i in InventorySystem.HOTBAR_SIZE:
		foot.add_child(_build_hotbar_slot(s_i))

	if dev:
		foot.add_child(PixelTheme.lbl("拖入快捷栏 · 右键解绑 · Q/E 翻页", 12, PixelTheme.DIM))

	if is_instance_valid(first_focus):
		first_focus.grab_focus()

# ---------------------------------------------------------------- Page 1: Unified Auto-Sorted Gear

func _build_items_page(split: HBoxContainer, gear_items: Array[String]) -> void:
	var grid_frame := PanelContainer.new()
	grid_frame.custom_minimum_size = Vector2(214, 198)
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

	var total_cells := maxi(16, ((gear_items.size() + 3) / 4) * 4)
	for idx in total_cells:
		var item_id: String = gear_items[idx] if idx < gear_items.size() else ""
		grid.add_child(_build_gear_slot(idx, item_id))

	var right_frame := PanelContainer.new()
	right_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_frame.add_theme_stylebox_override("panel", PixelTheme.frame("slot_glass", Vector2(8, 6)))
	split.add_child(right_frame)

	var right_col := VBoxContainer.new()
	right_col.add_theme_constant_override("separation", 5)
	right_frame.add_child(right_col)
	_build_examine_pane(right_col)

func _build_gear_slot(idx: int, id: String) -> BackpackSlot:
	var inv: InventorySystem = game.state.inventory
	var btn := BackpackSlot.new()
	btn.slot_kind = "grid"
	btn.tab_id = "items"
	btn.slot_index = idx
	btn.item_id = id
	btn.on_drop_cb = _handle_slot_drop
	btn.name = ("item_" + id) if id != "" else ("grid_slot_%d" % idx)
	btn.custom_minimum_size = Vector2(46, 42)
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

func _build_examine_pane(parent: VBoxContainer) -> void:
	var inv: InventorySystem = game.state.inventory
	if selected_id == "":
		var empty_lbl := PixelTheme.para(parent, "随身包里空着。", 12, PixelTheme.SOFT)
		empty_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		return

	var def := inv.get_def(selected_id)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	parent.add_child(head)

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
	var cat_name := str(InventorySystem.TAB_NAMES.get(inv.tab_of(selected_id), "物品"))
	var src_txt := str(def.get("source", ""))
	var kicker := ("%s · %s" % [cat_name, src_txt]) if src_txt != "" else cat_name
	meta_col.add_child(PixelTheme.lbl(kicker, 12, PixelTheme.BRASS))
	meta_col.add_child(PixelTheme.lbl(inv.display_name(selected_id), 12, PixelTheme.AMBER_HI))

	var tags := ""
	var hslot: int = inv.hotbar.find(selected_id)
	if hslot >= 0:
		tags += "[快捷栏 %d] " % (hslot + 1)
	if inv.is_used(selected_id):
		tags += "[已用过] "
	if dev_m and bool(def.get("truth_evidence", false)):
		tags += "[真相证物] "
	if bool(inv.examined.get(selected_id, false)):
		tags += "[已翻看] "
	if tags != "":
		meta_col.add_child(PixelTheme.lbl(tags.strip_edges(), 12, PixelTheme.GREEN_OK if not (dev_m and bool(def.get("truth_evidence", false))) else PixelTheme.BLOOD_HI))

	PixelTheme.hrule(parent, PixelTheme.BRASS_DK, 1)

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
		body_box.add_child(PixelTheme.lbl("▸ 背面检视", 12, PixelTheme.AMBER))
		PixelTheme.para(body_box, back_txt, 12, PixelTheme.PAPER)
	else:
		PixelTheme.para(body_box, str(def.get("desc", "")), 12, PixelTheme.INK)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 4)
	parent.add_child(actions)

	var hand_id := str(def.get("hand_id", ""))
	if hand_id != "":
		var equipped: bool = (game.player.status == hand_id)
		actions.add_child(_mk_btn("收起" if equipped else "手持装备", func():
			game.equip_hand("empty" if equipped else hand_id, true)
			game.set_mode("play")
		, "button_glass", not equipped, Vector2(7, 3)))
	elif str(def.get("use", "")) != "" or selected_id == "flashlight":
		actions.add_child(_mk_btn("开关手电" if selected_id == "flashlight" else "使用", func():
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

	if _has_recipe(selected_id):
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

# ---------------------------------------------------------------- Page 2: Collected Documents & Paper Sheets

func _build_docs_page(split: HBoxContainer, docs: Array[String]) -> void:
	var inv: InventorySystem = game.state.inventory
	var idx_panel := PanelContainer.new()
	idx_panel.custom_minimum_size = Vector2(188, 198)
	idx_panel.add_theme_stylebox_override("panel", PixelTheme.frame("panel_moss_glass", Vector2(5, 5)))
	split.add_child(idx_panel)

	var idx_scroll := ScrollContainer.new()
	idx_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	idx_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	PixelTheme.style_scroll(idx_scroll, false)
	idx_panel.add_child(idx_scroll)

	var idx_col := VBoxContainer.new()
	idx_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	idx_col.add_theme_constant_override("separation", 4)
	idx_scroll.add_child(idx_col)

	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 4)
	split.add_child(right_col)

	var active_rec: Dictionary = game.state.get_document(selected_doc_id) if selected_doc_id != "" else {}
	var active_style := str(active_rec.get("paper_style", "stained"))

	var paper_panel := PanelContainer.new()
	paper_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	paper_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	paper_panel.add_theme_stylebox_override("panel", PixelTheme.paper_sheet(active_style, Vector2(14, 10)))
	right_col.add_child(paper_panel)

	var paper_scroll := ScrollContainer.new()
	paper_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	paper_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	PixelTheme.style_scroll(paper_scroll, true)
	paper_panel.add_child(paper_scroll)

	var paper_pad := MarginContainer.new()
	paper_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	paper_pad.add_theme_constant_override("margin_right", 6)
	paper_scroll.add_child(paper_pad)
	PixelMotion.enter(paper_scroll, Vector2(4, 0), 0.14)

	var paper_col := VBoxContainer.new()
	paper_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	paper_col.add_theme_constant_override("separation", 5)
	paper_pad.add_child(paper_col)

	if docs.is_empty():
		PixelTheme.para(idx_col, "还没有收存纸条或资料。", 12, PixelTheme.DIM)
		PixelTheme.para(paper_col, "拾取桌上的字条、信件或登记簿后，都会收存到这里；也可以直接拖进下方快捷栏随时翻看。", 12, PixelTheme.PAPER_INK, false)
		return

	for i in docs.size():
		var d_id: String = docs[i]
		var rec: Dictionary = game.state.get_document(d_id)
		var pstyle := str(rec.get("paper_style", "stained"))
		var nid := InventorySystem.note_item_id(d_id)
		var tex := PixelIcons.get_icon("note_" + pstyle)
		var is_cur: bool = (d_id == selected_doc_id)
		var unread: bool = not game.state.is_document_read(d_id)
		var hslot: int = inv.hotbar.find(nid)

		var b := BackpackSlot.new()
		b.slot_kind = "doc"
		b.tab_id = "docs"
		b.slot_index = i
		b.item_id = nid
		b.icon_tex = tex
		b.on_drop_cb = _handle_slot_drop
		b.name = "item_" + nid
		var prefix := "[新]" if unread else (("[%d]" % (hslot + 1)) if hslot >= 0 else "")
		b.text = (prefix + " " if prefix != "" else "") + str(rec.get("title", d_id))
		b.icon = tex
		b.expand_icon = true
		b.custom_minimum_size.y = 26
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		PixelTheme.style_button(b, "button_glass", 12, is_cur, Vector2(5, 3))
		b.pressed.connect(func():
			ui.play_ui_sfx("page")
			selected_doc_id = d_id
			game.active_doc_id = d_id
			_render()
		)
		idx_col.add_child(b)
		if is_cur and first_focus == null:
			first_focus = b

	# Render active document directly on its physical crumpled/stained/neat/ledger paper!
	var title_col := Color("1f140c") if active_style != "crumpled" else Color("2a1a10")
	var t_lbl := PixelTheme.lbl(str(active_rec.get("title", "")), 12, title_col, false)
	t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	paper_col.add_child(t_lbl)
	var rule_col := Color("8c2d25") if active_style == "ledger" else Color("8a7a5c")
	PixelTheme.hrule(paper_col, rule_col, 1)
	var ink_col := Color("2e2116") if active_style == "crumpled" else (Color("241c14") if active_style == "neat" else PixelTheme.PAPER_INK)
	PixelTheme.para(paper_col, str(active_rec.get("body", "")), 12, ink_col, false)

	# Compact bar beneath the paper sheet
	var doc_bar := HBoxContainer.new()
	doc_bar.add_theme_constant_override("separation", 6)
	right_col.add_child(doc_bar)
	var cond_lbl := PixelTheme.lbl(str(PAPER_LABELS.get(active_style, "纸条")), 12, PixelTheme.SOFT)
	cond_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	doc_bar.add_child(cond_lbl)

	var active_nid := InventorySystem.note_item_id(selected_doc_id)
	if inv.hotbar.find(active_nid) >= 0:
		doc_bar.add_child(_mk_btn("移出快捷栏", func():
			inv.unbind_hotbar(active_nid)
			ui.play_ui_sfx("tick")
			game.hud.mark_hotbar_dirty()
			game.persist()
			_render()
		, "button_glass", false, Vector2(6, 2)))
	doc_bar.add_child(_mk_btn("单独举起", func():
		ui.play_ui_sfx("page")
		game.open_document(selected_doc_id, true)
	, "button_glass", false, Vector2(6, 2)))

# ---------------------------------------------------------------- Shared Hotbar & Drag-and-Drop

func _current_bindable_id() -> String:
	if active_page == "items":
		return selected_id
	if selected_doc_id != "":
		return InventorySystem.note_item_id(selected_doc_id)
	return ""

func _build_hotbar_slot(s_i: int) -> BackpackSlot:
	var inv: InventorySystem = game.state.inventory
	var hid: String = inv.hotbar[s_i]
	var cur_id := _current_bindable_id()
	var slot_btn := BackpackSlot.new()
	slot_btn.slot_kind = "hotbar"
	slot_btn.slot_index = s_i
	slot_btn.item_id = hid
	slot_btn.name = "hotbar_slot_%d" % s_i
	slot_btn.on_drop_cb = _handle_slot_drop
	slot_btn.on_right_click_cb = _handle_hotbar_right_click
	slot_btn.custom_minimum_size = Vector2(54, 36)
	var is_sel_bound: bool = (cur_id != "" and hid == cur_id)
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
		var target_id := _current_bindable_id()
		if target_id != "":
			inv.bind_hotbar(s_i, target_id)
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

	if target.slot_kind in ["grid", "doc"]:
		if src_kind == "hotbar":
			inv.unbind_hotbar_slot(src_idx)
			ui.play_ui_sfx("tick")
			game.hud.mark_hotbar_dirty()
			game.persist()
			_render()
			return
		if target.slot_kind == "grid" and src_kind == "grid" and target.item_id != "" and target.item_id != src_id:
			if not inv.find_recipe(src_id, target.item_id).is_empty():
				_try_combine_pair(src_id, target.item_id)
			else:
				ui.play_ui_sfx("tick")
				PixelMotion.shake(self)
	elif target.slot_kind == "hotbar":
		if src_kind in ["grid", "doc"]:
			inv.bind_hotbar(target.slot_index, src_id)
			if src_kind == "grid":
				selected_id = src_id
			elif src_id.begins_with("note_"):
				selected_doc_id = src_id.substr(5)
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

func _try_combine_pair(src: String, dst: String) -> void:
	var inv: InventorySystem = game.state.inventory
	combine_source = ""
	var recipe := inv.find_recipe(src, dst)
	if game.combine_items(src, dst):
		selected_id = str(recipe.result)
		showing_back = false
		_render()
		_merge(src, dst)
	else:
		_render()
		PixelMotion.shake(self)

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
		KEY_Q, KEY_E, KEY_LEFT, KEY_RIGHT:
			active_page = "docs" if active_page == "items" else "items"
			showing_back = false
			combine_source = ""
			ui.play_ui_sfx("page" if active_page == "docs" else "tick")
			_render()
			return true
		KEY_UP, KEY_W:
			if active_page == "docs" and game.state.documents.size() > 1:
				var docs: Array[String] = game.state.documents
				var idx := docs.find(selected_doc_id)
				selected_doc_id = docs[posmod(idx - 1, docs.size())]
				ui.play_ui_sfx("page")
				_render()
				return true
		KEY_DOWN, KEY_S:
			if active_page == "docs" and game.state.documents.size() > 1:
				var docs: Array[String] = game.state.documents
				var idx := docs.find(selected_doc_id)
				selected_doc_id = docs[posmod(idx + 1, docs.size())]
				ui.play_ui_sfx("page")
				_render()
				return true
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5:
			var bid := _current_bindable_id()
			if bid != "":
				inv.bind_hotbar(int(code - KEY_1), bid)
				ui.play_ui_sfx("click")
				game.hud.mark_hotbar_dirty()
				game.persist()
				_render()
				return true
		KEY_F:
			if active_page == "items" and selected_id != "" and str(inv.get_def(selected_id).get("back", "")) != "":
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

extends Control
class_name ArchiveReader
## Tactile pixel-art paper note reader (crumpled / stained / neat / ledger).
## - Single-sheet mode (when picking up a note, clicking "展开纸张" in Backpack,
##   or pressing a note bound on Hotbar 1-5): raises the physical weathered paper
##   sheet cleanly over a light translucent dim of the live 3D room.
## - Archive browser mode (pressing [J]): translucent smoked-glass case with
##   note list on the left and the selected physical paper sheet on the right.

const STYLE_LABELS := {
	"crumpled": "褶皱沾污的纸条",
	"stained": "泛黄折痕旧纸",
	"neat": "保存整洁的纸页",
	"ledger": "硬皮登记簿内页",
}

var game
var ui
var first_focus: Button = null

func build(owner_game, owner_ui) -> Control:
	game = owner_game
	ui = owner_ui
	first_focus = null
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

	var docs: Array[String] = game.state.documents
	if not docs.is_empty():
		if not docs.has(game.active_doc_id):
			game.active_doc_id = docs[-1]
		game.state.mark_document_read(game.active_doc_id)

	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.015, 0.02, 0.34)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	if game.doc_sheet_only and not docs.is_empty():
		_render_single_sheet()
	else:
		_render_archive_browser(docs)

	if is_instance_valid(first_focus):
		first_focus.grab_focus()

func _render_single_sheet() -> void:
	var rec: Dictionary = game.state.get_document(game.active_doc_id)
	var pstyle := str(rec.get("paper_style", "stained"))
	var dev: bool = game.is_dev_mode()

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 6)
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(stack)

	# Tactile paper sheet floating right in front of the player
	var sheet := PanelContainer.new()
	sheet.custom_minimum_size = Vector2(364, 248)
	sheet.add_theme_stylebox_override("panel", PixelTheme.paper_sheet(pstyle, Vector2(18, 14)))
	stack.add_child(sheet)
	PixelMotion.enter(sheet, Vector2(0, 10), 0.16)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	PixelTheme.style_scroll(scroll, true)
	sheet.add_child(scroll)

	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_right", 8)
	scroll.add_child(pad)

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 6)
	pad.add_child(col)

	_fill_paper_contents(col, rec, pstyle, dev)

	# Sleek translucent action bar tucked cleanly beneath the paper
	var bar := HBoxContainer.new()
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", 6)
	stack.add_child(bar)

	var cond_lbl := PixelTheme.lbl(str(STYLE_LABELS.get(pstyle, "纸条")), 12, PixelTheme.SOFT)
	bar.add_child(cond_lbl)

	var btn_bag := Button.new()
	btn_bag.text = "档案资料 [J]" if dev else "查看全部档案"
	PixelTheme.style_button(btn_bag, "button_glass", 12, false, Vector2(7, 2))
	btn_bag.pressed.connect(func():
		ui.play_ui_sfx("click")
		game.open_inventory_at("docs", InventorySystem.note_item_id(game.active_doc_id))
	)
	bar.add_child(btn_bag)

	var btn_close := Button.new()
	btn_close.text = "放下纸张 [E/Esc]" if dev else "放下纸张"
	PixelTheme.style_button(btn_close, "button_glass", 12, true, Vector2(8, 2))
	btn_close.pressed.connect(func():
		ui.play_ui_sfx("page")
		game.set_mode("play")
	)
	bar.add_child(btn_close)
	first_focus = btn_close

func _render_archive_browser(docs: Array[String]) -> void:
	var dev: bool = game.is_dev_mode()

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(560, 326)
	frame.add_theme_stylebox_override("panel", PixelTheme.frame("panel_glass", Vector2(10, 8)))
	center.add_child(frame)

	var root_col := VBoxContainer.new()
	root_col.add_theme_constant_override("separation", 6)
	frame.add_child(root_col)

	# ---- Unified Top Bar ----
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	root_col.add_child(top)

	var btn_bag := Button.new()
	btn_bag.text = "携行箱 [I]" if dev else "携行箱"
	PixelTheme.style_button(btn_bag, "tab_glass", 12, false, Vector2(8, 3))
	btn_bag.pressed.connect(func():
		ui.play_ui_sfx("click")
		if game.active_doc_id != "":
			game.open_inventory_at("notes", InventorySystem.note_item_id(game.active_doc_id))
		else:
			game.set_mode("inventory")
	)
	top.add_child(btn_bag)

	var btn_doc := Button.new()
	btn_doc.text = "纸条档案 [J]" if dev else "纸条总览"
	PixelTheme.style_button(btn_doc, "tab_glass", 12, true, Vector2(8, 3))
	top.add_child(btn_doc)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)

	top.add_child(PixelTheme.lbl("已收存 %d 张" % docs.size(), 12, PixelTheme.BRASS))

	var btn_close := Button.new()
	btn_close.text = "收起 [Esc]" if dev else "收起"
	PixelTheme.style_button(btn_close, "button_glass", 12, false, Vector2(6, 2))
	btn_close.pressed.connect(func():
		ui.play_ui_sfx("click")
		game.set_mode("play")
	)
	top.add_child(btn_close)

	PixelTheme.hrule(root_col, PixelTheme.BRASS_DK, 1)

	# ---- Main Split: Left Paper List | Right Tactile Paper Sheet ----
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 8)
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_col.add_child(split)

	var idx_panel := PanelContainer.new()
	idx_panel.custom_minimum_size = Vector2(182, 240)
	idx_panel.add_theme_stylebox_override("panel", PixelTheme.frame("panel_moss_glass", Vector2(5, 5)))
	split.add_child(idx_panel)

	var idx_scroll := ScrollContainer.new()
	idx_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	PixelTheme.style_scroll(idx_scroll, false)
	idx_panel.add_child(idx_scroll)

	var idx_col := VBoxContainer.new()
	idx_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	idx_col.add_theme_constant_override("separation", 4)
	idx_scroll.add_child(idx_col)

	var active_rec: Dictionary = game.state.get_document(game.active_doc_id) if not docs.is_empty() else {}
	var active_style := str(active_rec.get("paper_style", "stained"))

	var paper_panel := PanelContainer.new()
	paper_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	paper_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	paper_panel.add_theme_stylebox_override("panel", PixelTheme.paper_sheet(active_style, Vector2(14, 11)))
	split.add_child(paper_panel)

	var paper_scroll := ScrollContainer.new()
	paper_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	PixelTheme.style_scroll(paper_scroll, true)
	paper_panel.add_child(paper_scroll)

	var paper_pad := MarginContainer.new()
	paper_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	paper_pad.add_theme_constant_override("margin_right", 8)
	paper_scroll.add_child(paper_pad)
	PixelMotion.enter(paper_scroll, Vector2(5, 0))

	var paper_col := VBoxContainer.new()
	paper_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	paper_col.add_theme_constant_override("separation", 6)
	paper_pad.add_child(paper_col)

	if docs.is_empty():
		PixelTheme.para(idx_col, "还没捡到纸条。", 12, PixelTheme.DIM)
		PixelTheme.para(paper_col, "翻看过桌上的字条、折信或登记簿后，都会收进携行箱的〔纸条〕栏，也可以拖到快捷栏随时展开查看。", 12, PixelTheme.PAPER_INK, false)
	else:
		for i in docs.size():
			var d_id: String = docs[i]
			var rec: Dictionary = game.state.get_document(d_id)
			var unread: bool = not game.state.is_document_read(d_id)
			var prefix := "[新] " if unread else ""
			var b := Button.new()
			b.text = prefix + str(rec.get("title", d_id))
			b.icon = PixelIcons.get_icon("note_" + str(rec.get("paper_style", "stained")))
			b.expand_icon = true
			b.custom_minimum_size.y = 24
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			var is_cur: bool = (d_id == game.active_doc_id)
			PixelTheme.style_button(b, "button_glass", 12, is_cur, Vector2(5, 3))
			b.pressed.connect(func():
				ui.play_ui_sfx("page")
				game.active_doc_id = d_id
				_render()
			)
			idx_col.add_child(b)
			if is_cur and first_focus == null:
				first_focus = b

		_fill_paper_contents(paper_col, active_rec, active_style, dev)

	if dev:
		var foot := PixelTheme.lbl("↑/↓ 翻页  ·  I 切到携行箱·纸条  ·  E / Esc 返回探索", 12, PixelTheme.DIM)
		foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		root_col.add_child(foot)

func _fill_paper_contents(paper_col: VBoxContainer, rec: Dictionary, pstyle: String, dev: bool) -> void:
	var p_head := HBoxContainer.new()
	p_head.add_theme_constant_override("separation", 6)
	paper_col.add_child(p_head)

	var place_txt := str(rec.get("meta", ""))
	var meta_lbl := PixelTheme.lbl(place_txt if dev else "", 12, Color("6c5338"), false)
	meta_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_head.add_child(meta_lbl)

	if dev:
		var stamp := PanelContainer.new()
		stamp.add_theme_stylebox_override("panel", PixelTheme.frame("blood", Vector2(4, 1)))
		stamp.add_child(PixelTheme.lbl("黑珀 // " + pstyle.to_upper(), 12, PixelTheme.BLOOD, false))
		p_head.add_child(stamp)
		PixelMotion.glint(stamp, Color(1.9, 1.15, 1.1))

	var title_col := Color("1f140c") if pstyle != "crumpled" else Color("2a1a10")
	var t_lbl := PixelTheme.lbl(str(rec.get("title", "")), 12, title_col, false)
	t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	paper_col.add_child(t_lbl)

	var rule_col := Color("8c2d25") if pstyle == "ledger" else Color("8a7a5c")
	PixelTheme.hrule(paper_col, rule_col, 1)
	var ink_col := Color("2e2116") if pstyle == "crumpled" else (Color("241c14") if pstyle == "neat" else PixelTheme.PAPER_INK)
	PixelTheme.para(paper_col, str(rec.get("body", "")), 12, ink_col, false)

func handle_key(code: Key) -> bool:
	if game.doc_sheet_only:
		return false
	var docs: Array[String] = game.state.documents
	if docs.size() <= 1:
		return false
	var idx := docs.find(game.active_doc_id)
	if code in [KEY_UP, KEY_W]:
		game.active_doc_id = docs[posmod(idx - 1, docs.size())]
		ui.play_ui_sfx("page")
		_render()
		return true
	if code in [KEY_DOWN, KEY_S]:
		game.active_doc_id = docs[posmod(idx + 1, docs.size())]
		ui.play_ui_sfx("page")
		_render()
		return true
	return false

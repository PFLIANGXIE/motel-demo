extends Control
class_name ArchiveReader
## Diegetic 1988 aged-paper dossier & tape-transcript reader unified with the
## Backpack top terminal bar. Marks dossiers read automatically and supports keyboard browsing.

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
	shade.color = Color(0.02, 0.02, 0.025, 0.68)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(560, 326)
	frame.add_theme_stylebox_override("panel", PixelTheme.frame("panel", Vector2(10, 8)))
	center.add_child(frame)

	var root_col := VBoxContainer.new()
	root_col.add_theme_constant_override("separation", 6)
	frame.add_child(root_col)

	# ---- Unified Top Bar ----
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	root_col.add_child(top)

	var btn_bag := Button.new()
	btn_bag.text = "携行箱 [I]"
	PixelTheme.style_button(btn_bag, "tab", 12, false, Vector2(8, 3))
	btn_bag.pressed.connect(func():
		ui.play_ui_sfx("click")
		game.set_mode("inventory")
	)
	top.add_child(btn_bag)

	var btn_doc := Button.new()
	btn_doc.text = "现场档案 [J]"
	PixelTheme.style_button(btn_doc, "tab", 12, true, Vector2(8, 3))
	top.add_child(btn_doc)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)

	top.add_child(PixelTheme.lbl("已收录 %d 份" % docs.size(), 12, PixelTheme.BRASS))

	var btn_close := Button.new()
	btn_close.text = "收起 [Esc]"
	PixelTheme.style_button(btn_close, "button", 12, false, Vector2(6, 2))
	btn_close.pressed.connect(func():
		ui.play_ui_sfx("click")
		game.set_mode("play")
	)
	top.add_child(btn_close)

	PixelTheme.hrule(root_col, PixelTheme.BRASS_DK, 1)

	# ---- Main Split: Left Index | Right Aged Typewriter Paper ----
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 8)
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_col.add_child(split)

	var idx_panel := PanelContainer.new()
	idx_panel.custom_minimum_size = Vector2(180, 240)
	idx_panel.add_theme_stylebox_override("panel", PixelTheme.frame("slot", Vector2(5, 5)))
	split.add_child(idx_panel)

	var idx_scroll := ScrollContainer.new()
	idx_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	PixelTheme.style_scroll(idx_scroll, false)
	idx_panel.add_child(idx_scroll)

	var idx_col := VBoxContainer.new()
	idx_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	idx_col.add_theme_constant_override("separation", 4)
	idx_scroll.add_child(idx_col)

	var paper_panel := PanelContainer.new()
	paper_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	paper_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	paper_panel.add_theme_stylebox_override("panel", PixelTheme.frame("paper", Vector2(12, 10)))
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
		PixelTheme.para(idx_col, "尚无档案记录。", 12, PixelTheme.DIM)
		PixelTheme.para(paper_col, "调查登记簿、工作单、遗书与磁带抄录后，所有文字线索将自动归档于此。", 12, PixelTheme.PAPER_INK, false)
	else:
		for i in docs.size():
			var d_id: String = docs[i]
			var rec: Dictionary = game.state.get_document(d_id)
			var unread: bool = not game.state.is_document_read(d_id)
			var prefix := "[新] " if unread else ("%02d. " % (i + 1))
			var b := Button.new()
			b.text = prefix + str(rec.get("title", d_id))
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			var is_cur: bool = (d_id == game.active_doc_id)
			PixelTheme.style_button(b, "button", 12, is_cur, Vector2(6, 4))
			b.pressed.connect(func():
				ui.play_ui_sfx("page")
				game.active_doc_id = d_id
				_render()
			)
			idx_col.add_child(b)
			if is_cur and first_focus == null:
				first_focus = b

		var active_rec: Dictionary = game.state.get_document(game.active_doc_id)
		var p_head := HBoxContainer.new()
		p_head.add_theme_constant_override("separation", 6)
		paper_col.add_child(p_head)

		var meta_txt := str(active_rec.get("meta", "")) if game.is_dev_mode() else ""
		var meta_lbl := PixelTheme.lbl(meta_txt, 12, Color("6c5338"), false)
		meta_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p_head.add_child(meta_lbl)

		if game.is_dev_mode():
			var stamp := PanelContainer.new()
			stamp.add_theme_stylebox_override("panel", PixelTheme.frame("blood", Vector2(4, 1)))
			stamp.add_child(PixelTheme.lbl("黑珀归档 // 1988", 12, PixelTheme.BLOOD, false))
			p_head.add_child(stamp)
			PixelMotion.glint(stamp, Color(1.9, 1.15, 1.1))

		var t_lbl := PixelTheme.lbl(str(active_rec.get("title", "")), 12, Color("1a120b"), false)
		t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		paper_col.add_child(t_lbl)

		PixelTheme.hrule(paper_col, Color("8a7a5c"), 1)
		PixelTheme.para(paper_col, str(active_rec.get("body", "")), 12, PixelTheme.PAPER_INK, false)

	if game.is_dev_mode():
		var foot := PixelTheme.lbl("↑/↓ 切换档案  ·  I 切回携行箱  ·  E / Esc 返回探索", 12, PixelTheme.DIM)
		foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		root_col.add_child(foot)

	if is_instance_valid(first_focus):
		first_focus.grab_focus()

func handle_key(code: Key) -> bool:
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

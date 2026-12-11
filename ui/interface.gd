extends CanvasLayer

const INK := Color(0.96, 0.94, 0.90, 0.96)
const SOFT := Color(0.80, 0.77, 0.72, 0.84)
const AMBER := Color(0.90, 0.62, 0.28, 0.98)
const GLASS := Color(0.05, 0.05, 0.06, 0.93)
const HUD_GLASS := Color(0.04, 0.04, 0.05, 0.78)

var game
var root := Control.new()
var hud := Control.new()
var overlays := Control.new()
var popup: Control = null

var title_font := SystemFont.new()
var font := SystemFont.new()
var mono := SystemFont.new()

var area_label: Label
var status_label: Label
var prompt_label: Label
var toast_label: Label
var cross_label: Label

var zone_name := ""
var zone_time := 0.0
var toast_time := 0.0
var first_focus: Button = null
var selected_item_id := ""
var settings_return_mode := "title"

func setup(owner_game) -> void:
	game = owner_game
	layer = 5
	font.font_names = PackedStringArray(["Microsoft YaHei UI", "Microsoft YaHei", "Noto Sans CJK SC", "SimHei"])
	title_font.font_names = PackedStringArray(["SimSun", "Noto Serif CJK SC", "Microsoft YaHei"])
	title_font.font_weight = 700
	mono.font_names = PackedStringArray(["Consolas", "Courier New", "Microsoft YaHei"])
	var cjk_fallbacks: Array[Font] = [preload("res://assets/relay_fallback.ttf")]
	for face in [font, title_font, mono]:
		face.fallbacks = cjk_fallbacks

	add_child(root)
	_full(root)
	root.add_child(hud)
	_full(hud)

	area_label = _hud_label(Vector2.ZERO, Vector2(26, 20), 420, BoxContainer.ALIGNMENT_BEGIN, 17, INK)
	status_label = _hud_label(Vector2.ONE, Vector2(-420, -60), 394, BoxContainer.ALIGNMENT_END, 16, AMBER)
	prompt_label = _hud_label(Vector2(0.5, 0.70), Vector2(-360, 0), 720, BoxContainer.ALIGNMENT_CENTER, 18, INK)
	toast_label = _hud_label(Vector2(0.5, 0.82), Vector2(-460, 0), 920, BoxContainer.ALIGNMENT_CENTER, 17, AMBER)
	prompt_label.hide()
	toast_label.hide()

	cross_label = _label("·", 27, INK)
	hud.add_child(cross_label)
	_set_anchor(cross_label, 0.5, 0.5, Vector2(-15, -16), Vector2(30, 32))
	cross_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	root.add_child(overlays)
	_full(overlays)

func _full(c: Control) -> void:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _set_anchor(c: Control, x: float, y: float, pos: Vector2, sz: Vector2) -> void:
	c.anchor_left = x
	c.anchor_right = x
	c.anchor_top = y
	c.anchor_bottom = y
	c.offset_left = pos.x
	c.offset_top = pos.y
	c.offset_right = pos.x + sz.x
	c.offset_bottom = pos.y + sz.y

func _label(value: String, size_px := 18, color := INK, used_font: Font = null) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_override("font", used_font if used_font else font)
	l.add_theme_font_size_override("font_size", size_px)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("line_spacing", 5)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _hud_label(anchor: Vector2, offset: Vector2, width: float, align: BoxContainer.AlignmentMode, px: int, color := INK) -> Label:
	var row := HBoxContainer.new()
	hud.add_child(row)
	_set_anchor(row, anchor.x, anchor.y, offset, Vector2(width, 28))
	row.alignment = align
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var item := _label("", px, color)
	item.add_theme_stylebox_override("normal", _style(HUD_GLASS, 10, 5, Color(0.75, 0.56, 0.30, 0.35)))
	row.add_child(item)
	return item

func _style(fill: Color, horizontal := 18.0, vertical := 9.0, border_color := Color(0, 0, 0, 0)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.anti_aliasing = false
	s.content_margin_left = horizontal
	s.content_margin_right = horizontal
	s.content_margin_top = vertical
	s.content_margin_bottom = vertical
	if border_color.a > 0.01:
		s.border_color = border_color
		s.border_width_left = 2
		s.border_width_right = 2
		s.border_width_top = 2
		s.border_width_bottom = 2
	return s

func _button(parent: Container, value: String, fn: Callable, primary := false) -> Button:
	var b := Button.new()
	b.text = value
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", 17)
	var txt_col := AMBER if primary else INK
	for st in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(st, txt_col)
	var border := Color(0.86, 0.56, 0.22, 0.55) if primary else Color(1, 1, 1, 0.12)
	b.add_theme_stylebox_override("normal", _style(Color(0.55, 0.38, 0.20, 0.22) if primary else Color(0.75, 0.75, 0.75, 0.08), 16, 8, border))
	b.add_theme_stylebox_override("hover", _style(Color(0.78, 0.52, 0.24, 0.30), 16, 8, Color(0.95, 0.65, 0.30, 0.75)))
	b.add_theme_stylebox_override("pressed", _style(Color(0.65, 0.44, 0.20, 0.16), 16, 8, border))
	b.add_theme_stylebox_override("focus", _style(Color(0.85, 0.62, 0.30, 0.20), 16, 8, Color(0.95, 0.65, 0.30, 0.65)))
	b.custom_minimum_size.y = 42
	b.pressed.connect(fn)
	parent.add_child(b)
	if first_focus == null:
		first_focus = b
	return b

func _stack(parent: Control, gap := 12) -> VBoxContainer:
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", gap)
	parent.add_child(c)
	return c

func _para(parent: Container, value: String, px := 17, col := INK) -> Label:
	var l := _label(value, px, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l

func _popup_root() -> void:
	if is_instance_valid(popup):
		overlays.remove_child(popup)
		popup.queue_free()
	first_focus = null
	popup = Control.new()
	overlays.add_child(popup)
	_full(popup)
	popup.mouse_filter = Control.MOUSE_FILTER_STOP

func _sheet(kicker: String, heading: String, width := 740) -> VBoxContainer:
	var shade := ColorRect.new()
	popup.add_child(shade)
	_full(shade)
	shade.color = Color(0.05, 0.05, 0.06, 0.52)
	var center := CenterContainer.new()
	popup.add_child(center)
	_full(center)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", _style(GLASS, 30, 24, Color(0.85, 0.58, 0.26, 0.28)))
	frame.custom_minimum_size.x = width
	center.add_child(frame)
	var c := _stack(frame, 12)
	c.add_child(_label(kicker, 13, AMBER, mono))
	c.add_child(_label(heading, 32, INK, title_font))
	return c

func _build_title() -> void:
	var veil := ColorRect.new()
	veil.color = Color(0.06, 0.06, 0.07, 0.78)
	popup.add_child(veil)
	_full(veil)
	veil.anchor_right = 0.48
	var c := _stack(popup, 14)
	_set_anchor(c, 0.065, 0.5, Vector2(0, -210), Vector2(440, 420))
	c.add_child(_label("锈带矿业旧区  /  维护员巡检终端", 16, AMBER))
	c.add_child(_label("黑珀镇", 74, INK, title_font))
	c.add_child(_label("A M B E R F A L L", 22, SOFT, mono))
	_para(c, "矿脉枯竭前的最后一个秋夜，全镇选择了永不腐朽。", 17, SOFT)
	if game.has_save:
		_button(c, "继续巡检", game.resume_game, true)
	_button(c, "开始新巡检", func(): game.set_mode("confirm") if game.has_save else game.start_new_game(), not game.has_save)
	_button(c, "系统设置", func():
		settings_return_mode = "title"
		game.set_mode("settings")
	)
	_button(c, "离开雾区", game.quit_game)

func _build_inventory() -> void:
	var c := _sheet("INVENTORY  /  随身携行", "物品栏", 820)
	var evidence_count: int = game.state.inventory.count_truth_evidence()
	c.add_child(_label("已回收真实异议证物：%d / 3    |    按 I / Esc 返回" % evidence_count, 14, SOFT, mono))
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 20)
	split.custom_minimum_size.y = 320
	c.add_child(split)

	var left := _stack(split, 8)
	left.custom_minimum_size.x = 310
	var right_panel := PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.add_theme_stylebox_override("panel", _style(Color(0.12, 0.11, 0.10, 0.72), 20, 18, Color(1, 1, 1, 0.10)))
	split.add_child(right_panel)
	var right := _stack(right_panel, 10)

	var list: Array[String] = game.state.inventory.items
	if list.is_empty():
		_para(left, "当前没有任何随身物品。", 16, SOFT)
		_para(right, "探索场景拾取工具、钥匙与被封存的证物。", 16, SOFT)
	else:
		if not list.has(selected_item_id):
			selected_item_id = list[0]
		for id in list:
			var def: Dictionary = game.state.inventory.get_def(id)
			var tag := "[%s] %s" % [str(def.get("category", "物品")), str(def.get("name", id))]
			_button(left, tag, func():
				selected_item_id = id
				show_mode("inventory")
			, id == selected_item_id)
		var sel_def: Dictionary = game.state.inventory.get_def(selected_item_id)
		right.add_child(_label(str(sel_def.get("category", "物品")), 13, AMBER, mono))
		right.add_child(_label(str(sel_def.get("name", selected_item_id)), 26, INK, title_font))
		_para(right, str(sel_def.get("desc", "")), 16, SOFT)
		if bool(sel_def.get("equippable", false)):
			var hand_id := str(sel_def.get("hand_id", "crowbar"))
			var equipped: bool = game.player.status == hand_id
			_button(right, "收起工具" if equipped else "手持装备", func():
				game.player.equip("empty" if equipped else hand_id, true)
				game.set_mode("play")
			, true)

	_button(c, "返回探索", func(): game.set_mode("play"))

func _build_document() -> void:
	var c := _sheet("ARCHIVE  /  线索与记录", "现场档案", 860)
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 20)
	split.custom_minimum_size.y = 350
	c.add_child(split)

	var left := _stack(split, 8)
	left.custom_minimum_size.x = 270
	var right_panel := PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.add_theme_stylebox_override("panel", _style(Color(0.11, 0.10, 0.09, 0.78), 22, 18, Color(0.86, 0.58, 0.25, 0.22)))
	split.add_child(right_panel)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_panel.add_child(scroll)
	var right := _stack(scroll, 10)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var docs: Array[String] = game.state.documents
	if docs.is_empty():
		_para(left, "尚未收集到任何档案。", 16, SOFT)
		_para(right, "检查登记簿、便笺、工作单与磁带抄录以拼出黑珀镇的真相。", 16, SOFT)
	else:
		if not docs.has(game.active_doc_id):
			game.active_doc_id = docs[-1]
		for doc_id in docs:
			var rec: Dictionary = game.state.get_document(doc_id)
			_button(left, str(rec.get("title", doc_id)), func():
				game.active_doc_id = doc_id
				show_mode("document")
			, doc_id == game.active_doc_id)
		var active_rec: Dictionary = game.state.get_document(game.active_doc_id)
		right.add_child(_label(str(active_rec.get("meta", "")), 13, AMBER, mono))
		right.add_child(_label(str(active_rec.get("title", "")), 25, INK, title_font))
		_para(right, str(active_rec.get("body", "")), 16, INK)

	_button(c, "收起档案 [Esc]", func(): game.set_mode("play"), true)

func _build_tram() -> void:
	var c := _sheet("MINE-RAIL TRAM  /  矿区跨图往返", "选择矿轨电车停靠站", 640)
	_para(c, "矿轨供电已连通。你可以乘电车折返前期区域，使用后期取得的工具打开曾被封死的区域。", 16, SOFT)
	for st_id in game.state.tram_stations:
		var meta: Dictionary = game.levels.get_level_meta(st_id)
		var label_txt := str(meta.get("station_name", st_id))
		var is_here: bool = st_id == game.levels.current_level_id
		if is_here:
			label_txt += "  （当前位置）"
		var btn := _button(c, label_txt, func():
			if not is_here:
				game.travel_to_level(st_id, "tram_arrival", "矿轨电车已抵达：" + str(meta.get("station_name", st_id)))
			else:
				game.set_mode("play")
		, not is_here)
		btn.disabled = is_here
	_button(c, "留在当前区域", func(): game.set_mode("play"))

func _build_settings() -> void:
	var c := _sheet("SETTINGS  /  系统设置", "操作与音画设置", 640)
	_add_slider_row(c, "鼠标灵敏度", "mouse_sens", 0.4, 2.2, 0.05)
	_add_slider_row(c, "视野角度 (FOV)", "fov", 62.0, 92.0, 1.0)
	_add_slider_row(c, "主音量", "master_vol", 0.0, 1.0, 0.05)
	_add_slider_row(c, "音效音量", "sfx_vol", 0.0, 1.0, 0.05)
	_add_slider_row(c, "环境音量", "amb_vol", 0.0, 1.0, 0.05)

	var preset := int(game.state.settings.get("pixel_preset", 1))
	var preset_names := ["强复古 480×270", "精致复古像素 640×360", "细腻像素 854×480", "关闭像素化 (原生)"]
	_button(c, "全局复古像素画质：" + preset_names[clampi(preset, 0, 3)], func():
		game.state.settings["pixel_preset"] = (int(game.state.settings.get("pixel_preset", 1)) + 1) % 4
		game.apply_settings()
		show_mode("settings")
	)
	_button(c, "保存并返回", func():
		game.state.save_settings(game.settings_file)
		game.set_mode(settings_return_mode)
	, true)

func _add_slider_row(parent: Container, caption: String, key: String, min_v: float, max_v: float, step_v: float) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	parent.add_child(row)
	var lbl := _label(caption, 16, INK)
	lbl.custom_minimum_size.x = 170
	row.add_child(lbl)
	var slider := HSlider.new()
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = step_v
	slider.value = float(game.state.settings.get(key, min_v))
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(slider)
	var val_lbl := _label("%.2f" % slider.value, 15, AMBER, mono)
	val_lbl.custom_minimum_size.x = 64
	row.add_child(val_lbl)
	slider.value_changed.connect(func(v: float):
		game.state.settings[key] = v
		val_lbl.text = "%.2f" % v
		game.apply_settings()
	)

func show_mode(which: String) -> void:
	hud.visible = which == "play"
	_popup_root()
	if which == "play":
		popup.visible = false
		return
	match which:
		"title":
			_build_title()
		"confirm":
			var c := _sheet("AMBERFALL", "覆盖当前巡检记录", 540)
			_para(c, "开始新巡检会替换现有进度、物品栏与跨图解封状态。", 16, SOFT)
			_button(c, "保留记录", func(): game.set_mode("title"), true)
			_button(c, "重新开始", game.start_new_game)
		"pause":
			var c := _sheet("AMBERFALL  /  暂停", "巡检暂停", 590)
			_para(c, "WASD 移动 · Shift 快走 · F 手电 · E 交互\nI 物品栏 · J 线索档案 · 1 撬棍 · 左键挥击 · Esc 返回", 16, SOFT)
			_button(c, "继续探索", func(): game.set_mode("play"), true)
			_button(c, "物品栏 [I]", func(): game.set_mode("inventory"))
			_button(c, "线索档案 [J]", func(): game.set_mode("document"))
			_button(c, "系统设置", func():
				settings_return_mode = "pause"
				game.set_mode("settings")
			)
			_button(c, "保存并返回标题", game.leave_to_title)
		"inventory":
			_build_inventory()
		"document":
			_build_document()
		"tram":
			_build_tram()
		"settings":
			_build_settings()
	if is_instance_valid(first_focus):
		first_focus.grab_focus()

func toast(value: String, duration := 3.2) -> void:
	toast_label.text = value
	toast_time = duration

func _process(delta: float) -> void:
	if game == null or game.mode != "play" or game.levels.current_level == null:
		return
	var location: String = game.levels.current_level.zone_at(game.player.global_position)
	if location != zone_name:
		zone_name = location
		zone_time = 3.5
		area_label.text = location
	zone_time = maxf(0.0, zone_time - delta)
	area_label.visible = zone_time > 0.0
	area_label.modulate.a = minf(1.0, zone_time * 1.7)

	toast_time = maxf(0.0, toast_time - delta)
	toast_label.visible = toast_time > 0.0
	toast_label.modulate.a = minf(1.0, toast_time * 2.2)

	var target: Node = game.focused_node
	prompt_label.visible = is_instance_valid(target)
	if prompt_label.visible:
		var txt: String = target.get_prompt(game) if target.has_method("get_prompt") else "检查"
		prompt_label.text = "[ E ]  " + txt

	cross_label.visible = prompt_label.visible or game.player.status != "empty"
	cross_label.text = "◇" if prompt_label.visible else "·"
	cross_label.modulate = AMBER if prompt_label.visible else INK

	var hand_txt := "手持：撬棍" if game.player.status == "crowbar" else ""
	var ev: int = game.state.inventory.count_truth_evidence()
	if ev > 0:
		hand_txt = (hand_txt + "   |   " if hand_txt != "" else "") + ("证物 %d/3" % ev)
	status_label.visible = hand_txt != ""
	status_label.text = hand_txt

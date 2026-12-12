extends Control
class_name TramMapUi
## Retro 1988 Mine-Rail Tram schematic network terminal showing chapter stops,
## power status LEDs, and remaining sealed backtracking anomalies per map.

const LINE := [
	{"id": "01_motel", "code": "ST-01", "name": "苍白松汽车旅馆", "sub": "雾中公路支线"},
	{"id": "02_town", "code": "ST-02", "name": "锈铁老街电车站", "sub": "B1 变电枢纽"},
	{"id": "03_conservatory", "code": "ST-03", "name": "第三号洗煤厂", "sub": "琥珀提炼工坊"},
	{"id": "04_manor_pier", "code": "ST-04", "name": "山崖矿长庄园", "sub": "零号深矿缆车"},
]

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

func _anomalies_left(st_id: String) -> int:
	var s: WorldState = game.state
	match st_id:
		"01_motel":
			var n := 0
			if not s.is_door_unlocked("door_motel_oil_pit"):
				n += 1
			if not s.is_door_unlocked("door_motel_204_amber"):
				n += 1
			if not s.is_door_unlocked("door_attic_cache"):
				n += 1
			return n
		"02_town":
			return 0
		_:
			return -1

func _render() -> void:
	for ch in get_children():
		remove_child(ch)
		ch.queue_free()
	first_focus = null

	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.02, 0.025, 0.72)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(548, 252)
	frame.add_theme_stylebox_override("panel", PixelTheme.frame("panel", Vector2(12, 10)))
	center.add_child(frame)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	frame.add_child(col)

	var hdr := HBoxContainer.new()
	col.add_child(hdr)
	hdr.add_child(PixelTheme.lbl("MINE-RAIL LINE // 1988 矿区跨图调度终端", 12, PixelTheme.AMBER))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(sp)
	hdr.add_child(PixelTheme.lbl("电网：已连通", 12, PixelTheme.GREEN_OK))

	PixelTheme.hrule(col, PixelTheme.BRASS_DK, 1)
	if game.is_dev_mode():
		PixelTheme.para(col, "选择已通电的矿轨站点发车。折返前期区域可使用后期取得的工具解封黑珀与铁链封锁点。", 12, PixelTheme.SOFT)
	else:
		PixelTheme.para(col, "绿灯站点已通电，可发车前往。", 12, PixelTheme.SOFT)

	# Schematic horizontal rail & 4 station cards
	var rail_box := PanelContainer.new()
	rail_box.add_theme_stylebox_override("panel", PixelTheme.frame("panel_moss", Vector2(8, 10)))
	col.add_child(rail_box)

	var rail_col := VBoxContainer.new()
	rail_col.add_theme_constant_override("separation", 8)
	rail_box.add_child(rail_col)

	# Schematic track line visual
	var track_row := HBoxContainer.new()
	track_row.add_theme_constant_override("separation", 0)
	track_row.alignment = BoxContainer.ALIGNMENT_CENTER
	rail_col.add_child(track_row)
	for i in LINE.size():
		var st: Dictionary = LINE[i]
		var st_id: String = st["id"]
		var is_here: bool = (st_id == game.levels.current_level_id)
		var unlocked: bool = game.state.tram_stations.has(st_id) and game.levels.has_level(st_id)
		var led := ColorRect.new()
		led.custom_minimum_size = Vector2(10, 10)
		led.color = PixelTheme.AMBER_HI if is_here else (PixelTheme.GREEN_OK if unlocked else PixelTheme.DIM)
		track_row.add_child(led)
		if i < LINE.size() - 1:
			var next_id: String = LINE[i + 1]["id"]
			var link_on: bool = unlocked and game.state.tram_stations.has(next_id) and game.levels.has_level(next_id)
			var seg := ColorRect.new()
			seg.custom_minimum_size = Vector2(104, 2)
			seg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			seg.color = PixelTheme.AMBER if link_on else Color("2b2722")
			track_row.add_child(seg)

	# 4 Station cards
	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation", 6)
	rail_col.add_child(cards)

	for st in LINE:
		var st_id: String = st["id"]
		var is_here: bool = (st_id == game.levels.current_level_id)
		var unlocked: bool = game.state.tram_stations.has(st_id) and game.levels.has_level(st_id)

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", PixelTheme.frame("slot_on" if is_here else "slot", Vector2(5, 5)))
		cards.add_child(card)

		var cc := VBoxContainer.new()
		cc.add_theme_constant_override("separation", 3)
		card.add_child(cc)

		cc.add_child(PixelTheme.lbl(st["code"], 12, PixelTheme.AMBER if is_here else PixelTheme.BRASS))
		cc.add_child(PixelTheme.lbl(st["name"], 12, PixelTheme.INK if (unlocked or is_here) else PixelTheme.DIM))
		cc.add_child(PixelTheme.lbl(st["sub"], 12, PixelTheme.SOFT if (unlocked or is_here) else PixelTheme.DIM))

		var left := _anomalies_left(st_id)
		if unlocked:
			if game.is_dev_mode():
				if left > 0:
					cc.add_child(PixelTheme.lbl("封存异常 ×%d" % left, 12, PixelTheme.BLOOD_HI))
				elif left == 0:
					cc.add_child(PixelTheme.lbl("巡检完成", 12, PixelTheme.GREEN_OK))
			else:
				cc.add_child(PixelTheme.lbl("通电运行", 12, PixelTheme.GREEN_OK))
		else:
			cc.add_child(PixelTheme.lbl("断电", 12, PixelTheme.DIM))

		var b := Button.new()
		b.text = "当前位置" if is_here else ("发车前往" if unlocked else "未开放")
		b.disabled = is_here or not unlocked
		PixelTheme.style_button(b, "button", 12, unlocked and not is_here, Vector2(4, 3))
		b.pressed.connect(func():
			ui.play_ui_sfx("click")
			game.travel_to_level(st_id, "tram_arrival", "矿轨电车已抵达：" + str(st["name"]))
		)
		cc.add_child(b)
		if not b.disabled and first_focus == null:
			first_focus = b

	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	col.add_child(foot)
	var stay := Button.new()
	stay.text = "留在当前站点 [Esc]"
	PixelTheme.style_button(stay, "button", 12, false, Vector2(8, 4))
	stay.pressed.connect(func():
		ui.play_ui_sfx("click")
		game.set_mode("play")
	)
	foot.add_child(stay)
	if first_focus == null:
		first_focus = stay
	if is_instance_valid(first_focus):
		first_focus.grab_focus()

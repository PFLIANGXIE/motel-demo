extends Control
class_name LockPanel

var game
var digits := ""
var slots: Array[Label] = []
var message: Label
var keys: Dictionary = {}

func build(owner_game) -> void:
	game = owner_game
	var lock: MechanicalLock = game.active_lock
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.018, 0.014, 0.70)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var plate := PanelContainer.new()
	plate.add_theme_stylebox_override("panel", PixelTheme.frame("panel", Vector2(14, 11)))
	center.add_child(plate)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	plate.add_child(col)
	var header := HBoxContainer.new()
	col.add_child(header)
	header.add_child(PixelTheme.lbl(lock.title, 12, PixelTheme.AMBER_HI))
	var serial := PixelTheme.lbl("P.P.   /   04", 12, PixelTheme.BRASS)
	serial.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	serial.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	header.add_child(serial)
	PixelTheme.hrule(col, PixelTheme.BRASS_DK)
	if lock.inscription != "":
		col.add_child(PixelTheme.lbl(lock.inscription, 12, PixelTheme.SOFT))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	col.add_child(row)
	for i in 4:
		var rim := PanelContainer.new()
		rim.add_theme_stylebox_override("panel", PixelTheme.frame("slot", Vector2(4, 3)))
		rim.custom_minimum_size = Vector2(46, 42)
		row.add_child(rim)
		var window := Control.new()
		window.clip_contents = true
		rim.add_child(window)
		var digit := PixelTheme.lbl("", 24, PixelTheme.AMBER_HI)
		digit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		digit.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		window.add_child(digit)
		# The wheel may spin before the first container layout pass.
		digit.size = Vector2(38, 36)
		slots.append(digit)
	message = PixelTheme.lbl("", 12, PixelTheme.SOFT)
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(message)
	var pad := GridContainer.new()
	pad.columns = 3
	pad.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(pad)
	for key: String in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "退格", "0", "开锁"]:
		_button(pad, key, key, key == "开锁")
	PixelTheme.hrule(col, PixelTheme.BRASS_DK)
	_button(col, "退出", "松开转盘   [Esc]", false)
	_refresh()

func _button(parent: Container, key: String, caption: String, primary: bool) -> void:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(68, 23)
	PixelTheme.style_button(button, "button", 12, primary, Vector2(4, 3))
	button.pressed.connect(press.bind(key))
	keys[key] = button
	parent.add_child(button)

func handle_key(key: Key) -> void:
	if key >= KEY_0 and key <= KEY_9:
		press(str(key - KEY_0))
	elif key >= KEY_KP_0 and key <= KEY_KP_9:
		press(str(key - KEY_KP_0))
	elif key == KEY_BACKSPACE:
		press("退格")
	elif key in [KEY_ENTER, KEY_KP_ENTER]:
		press("开锁")
	elif key == KEY_ESCAPE:
		press("退出")

func press(key: String) -> void:
	if game.mode != "lock":
		return
	game.hud.play_ui_sfx("tick")
	PixelMotion.glint(keys[key])
	match key:
		"退出":
			game.set_mode("play")
			return
		"退格":
			digits = digits.left(maxi(0, digits.length() - 1))
		"开锁":
			if digits.length() == 4:
				if game.active_lock.try_code(game, digits):
					return
				digits = ""
				PixelMotion.shake(self)
				game.audio.sound("switch", -12, 0.5)
				_refresh("锁舌没有动。请重新输入。")
				return
			_refresh("还有空位。")
			return
		_:
			if digits.length() < 4:
				digits += key
				var wheel := slots[digits.length()-1]
				_refresh()
				wheel.position = Vector2.ZERO
				PixelMotion.enter(wheel, Vector2(0, -11), 0.12)
				return
	_refresh()

func _refresh(error := "") -> void:
	for i in 4:
		slots[i].text = digits[i] if i < digits.length() else ("_" if i == digits.length() else "·")
		slots[i].modulate.a = 0.4 if i > digits.length() else 1.0
	var idle_hint := "数字键输入   /   回车开锁" if game.is_dev_mode() else ""
	message.text = error if error != "" else idle_hint
	message.add_theme_color_override("font_color", PixelTheme.BLOOD_HI if error != "" else PixelTheme.SOFT)

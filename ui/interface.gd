extends CanvasLayer
## Retro-pixel horror UI coordinator running on an integer 2x pixel canvas (640x360 @ 1280x720).
## Owns the exploration HotbarHud, BackpackMenu, ArchiveReader, TramMapUi, Title, Pause, and Settings.

const UI_SCALE := 2.0

var game
var root := Control.new()
var play_hud: HotbarHud
var overlays := Control.new()
var curtain := ColorRect.new()
var curtain_motion: Tween
var door_veil := ColorRect.new()
var door_veil_mat: ShaderMaterial
var door_veil_motion: Tween
var popup: Control = null
var backpack_view: BackpackMenu = null
var archive_view: ArchiveReader = null
var lock_view: LockPanel = null
var tram_view: TramMapUi = null

var first_focus: Button = null
var settings_return_mode := "title"

var toast_time: float:
	get:
		return play_hud.toast_time if is_instance_valid(play_hud) else 0.0
	set(v):
		if is_instance_valid(play_hud):
			play_hud.toast_time = v

func setup(owner_game) -> void:
	game = owner_game
	layer = 5
	scale = Vector2(UI_SCALE, UI_SCALE)

	root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_sync_canvas_size()

	play_hud = HotbarHud.new()
	root.add_child(play_hud)
	play_hud.setup(game)

	overlays.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlays.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(overlays)
	root.add_child(curtain)
	curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	curtain.hide()

	door_veil_mat = ShaderMaterial.new()
	door_veil_mat.shader = preload("res://shaders/door_iris.gdshader")
	door_veil_mat.set_shader_parameter("progress", 0.0)
	door_veil.material = door_veil_mat
	door_veil.color = Color.WHITE
	door_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	door_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	door_veil.hide()
	root.add_child(door_veil)

func _sync_canvas_size() -> void:
	var vp := get_viewport().get_visible_rect().size
	var logical := Vector2(maxf(320.0, floor(vp.x / UI_SCALE)), maxf(180.0, floor(vp.y / UI_SCALE)))
	if root.size != logical:
		root.position = Vector2.ZERO
		root.size = logical

func play_ui_sfx(kind: String) -> void:
	if game == null or game.audio == null:
		return
	match kind:
		"tick":
			game.audio.sound("switch", -22.0, 1.35)
		"click":
			game.audio.sound("switch", -18.0, 1.02)
		"page":
			game.audio.sound("equip", -21.0, 1.28)
		"open":
			game.audio.sound("equip", -18.0, 0.92)

func _clear_popup() -> void:
	if is_instance_valid(popup):
		overlays.remove_child(popup)
		popup.queue_free()
	popup = null
	backpack_view = null
	archive_view = null
	tram_view = null
	lock_view = null
	first_focus = null

func _new_popup() -> void:
	_clear_popup()
	popup = Control.new()
	popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	popup.mouse_filter = Control.MOUSE_FILTER_STOP
	popup.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	overlays.add_child(popup)

func _add_scanlines(parent: Control, alpha := 0.30) -> void:
	var scan := TextureRect.new()
	scan.texture = PixelTheme.scanlines()
	scan.stretch_mode = TextureRect.STRETCH_TILE
	scan.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scan.modulate.a = alpha
	parent.add_child(scan)

func _menu_btn(parent: Container, caption: String, fn: Callable, primary := false) -> Button:
	var b := Button.new()
	b.text = ("▸ " + caption) if primary else ("  " + caption)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	PixelTheme.style_button(b, "button", 12, primary, Vector2(10, 5))
	b.custom_minimum_size.y = 24
	b.pressed.connect(func():
		play_ui_sfx("click")
		fn.call()
	)
	parent.add_child(b)
	if first_focus == null:
		first_focus = b
	return b

func _build_title() -> void:
	# Bayer-dithered dark veil dissolving smoothly into the live vaulted corridor
	var veil := TextureRect.new()
	veil.texture = PixelTheme.dither_veil(640, 360, 1.0, 0.35, 0.68)
	veil.stretch_mode = TextureRect.STRETCH_SCALE
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup.add_child(veil)
	_add_scanlines(popup, 0.35)

	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 5)
	left.position = Vector2(36, 26)
	left.size = Vector2(226, 290)
	popup.add_child(left)

	left.add_child(PixelTheme.lbl("RUST-BELT ARCHIVE // 1988.10.17", 12, PixelTheme.AMBER))
	PixelTheme.hrule(left, PixelTheme.BRASS, 1)

	var hero := PixelTheme.lbl("黑珀镇", 36, PixelTheme.INK)
	hero.add_theme_color_override("font_shadow_color", Color("3a0c0a"))
	hero.add_theme_constant_override("shadow_offset_x", 2)
	hero.add_theme_constant_override("shadow_offset_y", 2)
	left.add_child(hero)

	left.add_child(PixelTheme.lbl("A M B E R F A L L", 12, PixelTheme.AMBER_HI))
	PixelTheme.para(left, "矿脉枯竭前的最后一个秋夜，全镇选择了永不腐朽。", 12, PixelTheme.SOFT)

	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 4)
	left.add_child(gap)

	if game.has_save:
		_menu_btn(left, "继续巡检", game.resume_game, true)
	_menu_btn(left, "开始新巡检", func():
		if game.has_save:
			game.set_mode("confirm")
		else:
			game.start_new_game()
	, not game.has_save)
	_menu_btn(left, "系统设置", func():
		settings_return_mode = "title"
		game.set_mode("settings")
	)
	_menu_btn(left, "离开雾区", game.quit_game)

	# Bottom-left retro terminal footer
	var mode_tag := "开发者模式" if game.is_dev_mode() else "游玩者模式"
	var stamp := PixelTheme.lbl("AMBERFALL  ·  %s [F9]  ·  [F11] 全屏" % mode_tag, 12, PixelTheme.DIM)
	stamp.anchor_left = 0.0
	stamp.anchor_top = 1.0
	stamp.anchor_bottom = 1.0
	stamp.offset_left = 36
	stamp.offset_top = -22
	stamp.offset_right = 460
	stamp.offset_bottom = -6
	popup.add_child(stamp)

func _build_sheet(kicker: String, heading: String, width := 330) -> VBoxContainer:
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.02, 0.025, 0.68)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	popup.add_child(shade)
	_add_scanlines(popup, 0.25)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	popup.add_child(center)

	var frame := PanelContainer.new()
	frame.custom_minimum_size.x = width
	frame.add_theme_stylebox_override("panel", PixelTheme.frame("panel", Vector2(14, 12)))
	center.add_child(frame)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	frame.add_child(col)
	col.add_child(PixelTheme.lbl(kicker, 12, PixelTheme.BRASS))
	col.add_child(PixelTheme.lbl(heading, 24, PixelTheme.INK))
	PixelTheme.hrule(col, PixelTheme.BRASS_DK, 1)
	return col

func _build_pause() -> void:
	var c := _build_sheet("AMBERFALL // 暂停", "暂停", 324)
	if game.is_dev_mode():
		var keys_panel := PanelContainer.new()
		keys_panel.add_theme_stylebox_override("panel", PixelTheme.frame("panel_moss", Vector2(8, 6)))
		c.add_child(keys_panel)
		PixelTheme.para(keys_panel, "WASD 移动 · Shift 快走 · Space 跳跃 · Ctrl/C 下蹲\nE 交互 · F 手电 · 1-5 快捷栏 · 左键 挥击 · I 背包 · J 档案 · F9 切模式", 12, PixelTheme.SOFT)

	_menu_btn(c, "继续探索 [Esc]", func(): game.set_mode("play"), true)
	var mode_caption := "当前模式：开发者（完整提示）[F9]" if game.is_dev_mode() else "当前模式：游玩者（极简沉浸）[F9]"
	_menu_btn(c, mode_caption, func(): game.toggle_dev_mode())
	_menu_btn(c, "物品栏 [I]", func(): game.open_inventory_at("items"))
	_menu_btn(c, "档案资料 [J]", func(): game.open_inventory_at("docs"))
	_menu_btn(c, "系统设置", func():
		settings_return_mode = "pause"
		game.set_mode("settings")
	)
	_menu_btn(c, "保存并返回标题", game.leave_to_title)

func _build_confirm() -> void:
	var c := _build_sheet("WARNING // 档案覆写确认", "覆盖当前巡检记录", 320)
	PixelTheme.para(c, "开始新巡检会替换现有存档、携行箱物品、快捷栏与跨图解封状态。", 12, PixelTheme.SOFT)
	_menu_btn(c, "保留现有记录", func(): game.set_mode("title"), true)
	_menu_btn(c, "确认重新开始", game.start_new_game)

func _build_settings() -> void:
	var c := _build_sheet("SETTINGS // 终端参数", "系统与像素画质设置", 386)
	_add_slider_row(c, "鼠标灵敏度", "mouse_sens", 0.4, 2.2, 0.05)
	_add_slider_row(c, "视野角度 FOV", "fov", 62.0, 92.0, 1.0)
	_add_slider_row(c, "主音量", "master_vol", 0.0, 1.0, 0.05)
	_add_slider_row(c, "音效音量", "sfx_vol", 0.0, 1.0, 0.05)
	_add_slider_row(c, "环境音量", "amb_vol", 0.0, 1.0, 0.05)

	PixelTheme.hrule(c, PixelTheme.BRASS_DK, 1)
	var mode_name := "开发者模式（完整 UI 与调试提示）" if game.is_dev_mode() else "游玩者模式（极简沉浸，隐藏提示）"
	_menu_btn(c, "体验模式 [F9]：" + mode_name, func():
		game.state.settings["dev_mode"] = not game.is_dev_mode()
		show_mode("settings")
	)
	var idx := clampi(int(game.state.settings.get("pixel_preset", 1)), 0, game.PIXEL_PRESETS.size() - 1)
	var pname: String = game.PIXEL_PRESETS[idx]["name"]
	_menu_btn(c, "全局复古像素画质：" + pname, func():
		game.state.settings["pixel_preset"] = (int(game.state.settings.get("pixel_preset", 1)) + 1) % game.PIXEL_PRESETS.size()
		game.apply_settings()
		show_mode("settings")
	)
	_menu_btn(c, "保存并返回 [Esc]", func():
		game.state.save_settings(game.settings_file)
		game.set_mode(settings_return_mode)
	, true)

func _add_slider_row(parent: Container, caption: String, key: String, min_v: float, max_v: float, step_v: float) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)
	var lbl := PixelTheme.lbl(caption, 12, PixelTheme.INK)
	lbl.custom_minimum_size.x = 104
	row.add_child(lbl)
	var slider := HSlider.new()
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = step_v
	slider.value = float(game.state.settings.get(key, min_v))
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	PixelTheme.style_slider(slider)
	row.add_child(slider)
	var val_lbl := PixelTheme.lbl("%.2f" % slider.value, 12, PixelTheme.AMBER_HI)
	val_lbl.custom_minimum_size.x = 38
	val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(val_lbl)
	slider.value_changed.connect(func(v: float):
		game.state.settings[key] = v
		val_lbl.text = "%.2f" % v
		game.apply_settings()
	)

func show_mode(which: String) -> void:
	_sync_canvas_size()
	play_hud.visible = (which == "play")
	_clear_popup()
	if which == "play":
		play_hud.mark_dirty()
		return
	_new_popup()
	if which in ["pause", "settings", "inventory", "document", "tram", "confirm", "lock"]:
		PixelMotion.enter(popup)
	match which:
		"title":
			_build_title()
		"confirm":
			_build_confirm()
		"pause":
			_build_pause()
		"inventory":
			play_ui_sfx("open")
			backpack_view = BackpackMenu.new()
			popup.add_child(backpack_view)
			backpack_view.build(game, self)
			_add_scanlines(popup, 0.22)
		"document":
			play_ui_sfx("page")
			archive_view = ArchiveReader.new()
			popup.add_child(archive_view)
			archive_view.build(game, self)
			_add_scanlines(popup, 0.20)
		"lock":
			play_ui_sfx("open")
			lock_view = LockPanel.new()
			popup.add_child(lock_view)
			lock_view.build(game)
			_add_scanlines(popup, 0.20)
		"tram":
			play_ui_sfx("open")
			tram_view = TramMapUi.new()
			popup.add_child(tram_view)
			tram_view.build(game, self)
			_add_scanlines(popup, 0.22)
		"settings":
			_build_settings()
	if is_instance_valid(first_focus):
		first_focus.grab_focus()

func toast(value: String, duration := 3.2) -> void:
	if is_instance_valid(play_hud):
		play_hud.show_toast(value, duration)

func notify_item(id: String) -> void:
	if is_instance_valid(play_hud):
		play_hud.notify_item(id)

func flash_hotbar(slot: int) -> void:
	if is_instance_valid(play_hud):
		play_hud.flash_hotbar(slot)

func mark_hotbar_dirty() -> void:
	if is_instance_valid(play_hud):
		play_hud.mark_dirty()

func wake_hotbar() -> void:
	if is_instance_valid(play_hud):
		play_hud.wake_hotbar()

func refresh_play_style() -> void:
	if is_instance_valid(play_hud):
		play_hud.mark_dirty()
	if game.mode != "play":
		show_mode(game.mode)

func inventory_cancel() -> bool:
	if is_instance_valid(backpack_view):
		return backpack_view.cancel_submode()
	return false

func handle_inventory_key(code: Key) -> bool:
	if is_instance_valid(backpack_view):
		return backpack_view.handle_key(code)
	return false

func handle_document_key(code: Key) -> bool:
	if is_instance_valid(archive_view):
		return archive_view.handle_key(code)
	return false

func _process(delta: float) -> void:
	_sync_canvas_size()
	if game == null or game.mode != "play":
		return
	play_hud.update_hud(delta)

func rattle() -> void:
	PixelMotion.shake(play_hud)

func depart(delay: float, destination: String) -> void:
	if curtain_motion and curtain_motion.is_valid():
		curtain_motion.kill()
	curtain.move_to_front()
	curtain.color = Color(0.027, 0.024, 0.02, 1)
	curtain.modulate.a = 0.0
	curtain.show()
	var t := InteractionMotion.motion(curtain)
	if delay > 0:
		t.tween_interval(delay)
	t.tween_property(curtain, "modulate:a", 1.0, 0.25)
	if destination != "":
		var track := ColorRect.new()
		track.color = PixelTheme.BRASS_DK
		track.position = (root.size/2).floor() - Vector2(112, 0)
		track.size = Vector2(224, 2)
		curtain.add_child(track)
		var heading := PixelTheme.lbl("MINE-RAIL   /   1988", 12, PixelTheme.BRASS)
		heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		heading.size.x = track.size.x
		heading.position.y = -56
		track.add_child(heading)
		var station: String = game.levels.get_level_meta(destination)["station_name"]
		var caption := PixelTheme.lbl("开往  " + station, 12, PixelTheme.AMBER_HI)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.size.x = track.size.x
		caption.position.y = 10
		track.add_child(caption)
		var car := PixelTheme.icon_rect(PixelIcons.get_icon("tram"), Vector2(32, 32))
		var returning: bool = destination < game.levels.current_level_id
		car.flip_h = returning
		car.position = Vector2(192 if returning else 0, -30)
		track.add_child(car)
		t.tween_method(func(x: float): car.position.x = roundf(x), car.position.x, 0.0 if returning else 192.0, 0.64)
		t.tween_callback(track.queue_free)
	await t.finished

func arrive() -> void:
	curtain_motion = InteractionMotion.motion(curtain)
	curtain_motion.tween_property(curtain, "modulate:a", 0.0, 0.31)
	curtain_motion.tween_callback(curtain.hide)

## Rapid radial perimeter-to-center blackout ("屏幕快速周围渐黑") for entering/exiting closed doors.
func set_door_iris(progress: float) -> void:
	var p := clampf(progress, 0.0, 1.0)
	if door_veil_mat:
		door_veil_mat.set_shader_parameter("progress", p)
	door_veil.visible = p > 0.001
	if door_veil.visible:
		door_veil.move_to_front()

func door_fade_in(duration := 0.22, hold := 0.08) -> void:
	if door_veil_motion and door_veil_motion.is_valid():
		door_veil_motion.kill()
	door_veil.move_to_front()
	door_veil.show()
	door_veil_motion = InteractionMotion.motion(door_veil)
	door_veil_motion.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	door_veil_motion.tween_method(set_door_iris, 0.0, 1.0, duration)
	if hold > 0.0:
		door_veil_motion.tween_interval(hold)
	await door_veil_motion.finished

func door_fade_out(duration := 0.24) -> void:
	if door_veil_motion and door_veil_motion.is_valid():
		door_veil_motion.kill()
	door_veil_motion = InteractionMotion.motion(door_veil)
	door_veil_motion.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	door_veil_motion.tween_method(set_door_iris, 1.0, 0.0, duration)
	door_veil_motion.tween_callback(door_veil.hide)
	await door_veil_motion.finished

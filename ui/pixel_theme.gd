extends RefCounted
class_name PixelTheme
## Procedural retro-pixel UI kit: pixel font, 9-slice bevel frames, dithered veils.
## All textures are tiny Images drawn texel by texel and rendered with NEAREST filtering,
## and the whole UI CanvasLayer is scaled by an integer factor so every texel is a crisp block.

const FONT_PATH := "res://assets/fonts/fusion-pixel-12px-proportional-sc.woff2"

# ---- 1988 mining-dossier palette ----
const INK := Color("e8dfcc")
const SOFT := Color("a59c8a")
const DIM := Color("6b6458")
const AMBER := Color("e09c44")
const AMBER_HI := Color("ffc56a")
const BRASS := Color("8c6434")
const BRASS_DK := Color("4a331a")
const BLOOD := Color("b2261e")
const BLOOD_HI := Color("e0483a")
const COAL := Color("0c0b0a")
const MOSS := Color("131a16")
const PAPER := Color("d3c6a8")
const PAPER_INK := Color("2a2018")
const GREEN_OK := Color("7fb069")

static var _font: Font = null
static var _cache: Dictionary = {}

static func font() -> Font:
	if _font != null:
		return _font
	var sys := SystemFont.new()
	sys.font_names = PackedStringArray(["Microsoft YaHei UI", "Microsoft YaHei", "SimHei", "Noto Sans CJK SC"])
	sys.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	sys.hinting = TextServer.HINTING_NORMAL
	sys.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	var fallback: Font = load("res://assets/relay_fallback.ttf")
	if fallback:
		sys.fallbacks = [fallback]
	if ResourceLoader.exists(FONT_PATH):
		var f := load(FONT_PATH) as FontFile
		if f:
			f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
			f.hinting = TextServer.HINTING_NONE
			f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
			f.generate_mipmaps = false
			f.multichannel_signed_distance_field = false
			f.fallbacks = [sys]
			_font = f
			return _font
	_font = sys
	return _font

## Returns a cached ImageTexture by key, building it with `builder` the first time.
static func _cached(key: String, builder: Callable) -> Texture2D:
	if not _cache.has(key):
		var img: Image = builder.call()
		_cache[key] = ImageTexture.create_from_image(img)
	return _cache[key]

static func _frame_image(outer: Color, mid: Color, inner: Color, fill: Color, rivet: Color, size := 12) -> Image:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			var d := mini(mini(x, y), mini(size - 1 - x, size - 1 - y))
			var c := fill
			if d == 0:
				c = outer
			elif d == 1:
				c = mid
			elif d == 2:
				c = inner
			# knock out the very corner texel for a chamfered pixel corner
			if (x == 0 or x == size - 1) and (y == 0 or y == size - 1):
				c = Color(0, 0, 0, 0)
			img.set_pixel(x, y, c)
	if rivet.a > 0.0:
		for p in [Vector2i(2, 2), Vector2i(size - 3, 2), Vector2i(2, size - 3), Vector2i(size - 3, size - 3)]:
			img.set_pixelv(p, rivet)
	return img

## 9-slice StyleBoxTexture from a generated bevel frame.
static func frame(kind: String, pad := Vector2(6, 4)) -> StyleBoxTexture:
	var spec: Array
	match kind:
		"panel":
			spec = [Color("030303"), BRASS, Color("1a130c"), Color(0.055, 0.050, 0.045, 0.96), AMBER]
		"panel_glass":
			spec = [Color(0.01, 0.01, 0.01, 0.88), Color(0.58, 0.41, 0.21, 0.92), Color(0.11, 0.08, 0.04, 0.58), Color(0.04, 0.038, 0.034, 0.66), AMBER]
		"panel_moss":
			spec = [Color("030303"), Color("3c4a3a"), Color("0c120e"), Color(0.06, 0.08, 0.07, 0.94), Color("6c8a68")]
		"panel_moss_glass":
			spec = [Color(0.01, 0.01, 0.01, 0.80), Color(0.27, 0.35, 0.26, 0.86), Color(0.05, 0.08, 0.06, 0.48), Color(0.045, 0.065, 0.055, 0.46), Color(0.45, 0.58, 0.43, 0.88)]
		"plate":
			spec = [Color(0, 0, 0, 0.85), Color(0.36, 0.26, 0.14, 0.85), Color(0, 0, 0, 0.5), Color(0.03, 0.03, 0.03, 0.72), Color(0, 0, 0, 0)]
		"slot":
			spec = [Color("030303"), Color("2c241b"), Color("070605"), Color(0.07, 0.065, 0.06, 0.92), Color(0, 0, 0, 0)]
		"slot_glass":
			spec = [Color(0.01, 0.01, 0.01, 0.78), Color(0.24, 0.19, 0.14, 0.82), Color(0.04, 0.035, 0.03, 0.42), Color(0.05, 0.046, 0.042, 0.48), Color(0, 0, 0, 0)]
		"slot_empty_glass":
			spec = [Color(0.01, 0.01, 0.01, 0.52), Color(0.20, 0.16, 0.11, 0.56), Color(0.03, 0.025, 0.02, 0.24), Color(0.035, 0.032, 0.028, 0.26), Color(0, 0, 0, 0)]
		"slot_hover":
			spec = [Color("030303"), Color("6a4c28"), Color("0a0806"), Color(0.11, 0.095, 0.08, 0.95), Color(0, 0, 0, 0)]
		"slot_hover_glass":
			spec = [Color(0.01, 0.01, 0.01, 0.86), Color(0.62, 0.44, 0.21, 0.94), Color(0.08, 0.06, 0.04, 0.55), Color(0.12, 0.095, 0.065, 0.68), Color(0, 0, 0, 0)]
		"slot_on":
			spec = [Color("030303"), AMBER, Color("3a2410"), Color(0.16, 0.11, 0.06, 0.96), Color(0, 0, 0, 0)]
		"slot_on_glass":
			spec = [Color(0.01, 0.01, 0.01, 0.90), AMBER, Color(0.24, 0.15, 0.07, 0.72), Color(0.18, 0.12, 0.06, 0.74), Color(0, 0, 0, 0)]
		"slot_evidence":
			spec = [Color("030303"), BLOOD, Color("1c0806"), Color(0.10, 0.05, 0.04, 0.95), Color(0, 0, 0, 0)]
		"slot_evidence_glass":
			spec = [Color(0.01, 0.01, 0.01, 0.86), BLOOD, Color(0.14, 0.04, 0.03, 0.60), Color(0.12, 0.05, 0.04, 0.62), Color(0, 0, 0, 0)]
		"button":
			spec = [Color("030303"), Color("3e3022"), Color("0a0806"), Color(0.09, 0.08, 0.07, 0.95), Color(0, 0, 0, 0)]
		"button_glass":
			spec = [Color(0.01, 0.01, 0.01, 0.82), Color(0.32, 0.24, 0.16, 0.86), Color(0.06, 0.05, 0.04, 0.46), Color(0.08, 0.07, 0.06, 0.58), Color(0, 0, 0, 0)]
		"button_hover":
			spec = [Color("030303"), AMBER, Color("2a1a0a"), Color(0.17, 0.12, 0.07, 0.97), Color(0, 0, 0, 0)]
		"button_hover_glass":
			spec = [Color(0.01, 0.01, 0.01, 0.88), AMBER, Color(0.20, 0.13, 0.06, 0.66), Color(0.18, 0.13, 0.07, 0.76), Color(0, 0, 0, 0)]
		"button_press":
			spec = [Color("030303"), BRASS, Color("000000"), Color(0.05, 0.04, 0.03, 0.97), Color(0, 0, 0, 0)]
		"button_off":
			spec = [Color("030303"), Color("2a2622"), Color("0a0908"), Color(0.06, 0.06, 0.06, 0.8), Color(0, 0, 0, 0)]
		"tab":
			spec = [Color("030303"), Color("2c241b"), Color("0a0806"), Color(0.06, 0.055, 0.05, 0.95), Color(0, 0, 0, 0)]
		"tab_glass":
			spec = [Color(0.01, 0.01, 0.01, 0.80), Color(0.24, 0.19, 0.14, 0.82), Color(0.05, 0.045, 0.04, 0.44), Color(0.055, 0.05, 0.045, 0.52), Color(0, 0, 0, 0)]
		"tab_on":
			spec = [Color("030303"), AMBER, Color("2a1a0a"), Color(0.20, 0.13, 0.06, 0.98), Color(0, 0, 0, 0)]
		"tab_on_glass":
			spec = [Color(0.01, 0.01, 0.01, 0.90), AMBER, Color(0.22, 0.14, 0.06, 0.70), Color(0.21, 0.14, 0.06, 0.78), Color(0, 0, 0, 0)]
		"paper":
			spec = [Color("1a140e"), Color("8a7a5c"), Color("b8aa8a"), PAPER, Color(0, 0, 0, 0)]
		"keycap":
			spec = [Color("030303"), INK, Color("3a332a"), Color(0.10, 0.09, 0.08, 1.0), Color(0, 0, 0, 0)]
		"blood":
			spec = [Color(0, 0, 0, 0), BLOOD, Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0)]
		_:
			spec = [Color("030303"), BRASS, Color("1a130c"), Color(0.05, 0.05, 0.05, 0.95), Color(0, 0, 0, 0)]
	var tex := _cached("frame_" + kind, func(): return _frame_image(spec[0], spec[1], spec[2], spec[3], spec[4]))
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = 4
	sb.texture_margin_right = 4
	sb.texture_margin_top = 4
	sb.texture_margin_bottom = 4
	sb.content_margin_left = pad.x
	sb.content_margin_right = pad.x
	sb.content_margin_top = pad.y
	sb.content_margin_bottom = pad.y
	return sb

static func empty_box() -> StyleBoxEmpty:
	return StyleBoxEmpty.new()

static func flat(fill: Color, pad := Vector2(4, 2)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.anti_aliasing = false
	s.content_margin_left = pad.x
	s.content_margin_right = pad.x
	s.content_margin_top = pad.y
	s.content_margin_bottom = pad.y
	return s

## Bayer-dithered horizontal veil: solid dark on the left, dissolving via crisp Bayer dither to the right.
static func dither_veil(w := 640, h := 360, from_a := 1.0, start := 0.34, finish := 0.66) -> Texture2D:
	return _cached("veil_%d_%d_%s_%s" % [w, h, start, finish], func():
		var bayer := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
		var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in h:
			for x in w:
				var t := float(x) / float(w)
				var a := from_a * (1.0 - smoothstep(start, finish, t))
				var thr: float = (float(bayer[(y % 4) * 4 + (x % 4)]) + 0.5) / 16.0
				img.set_pixel(x, y, Color(0.02, 0.02, 0.025, 0.88) if a >= thr else Color(0, 0, 0, 0))
		return img
	)

## Full-screen vignette with dithered edges.
static func dither_vignette(w := 320, h := 180) -> Texture2D:
	return _cached("vignette_%d_%d" % [w, h], func():
		var bayer := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
		var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in h:
			for x in w:
				var u := (float(x) / w - 0.5) * 1.15
				var v := (float(y) / h - 0.5) * 1.0
				var a := smoothstep(0.30, 0.78, sqrt(u * u + v * v)) * 0.85
				var thr: float = (float(bayer[(y % 4) * 4 + (x % 4)]) + 0.5) / 16.0
				img.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.9) if a > thr else Color(0, 0, 0, 0))
		return img
	)

## Horizontal CRT scanlines (tile with TextureRect.STRETCH_TILE).
static func scanlines() -> Texture2D:
	return _cached("scan", func():
		var img := Image.create(4, 2, false, Image.FORMAT_RGBA8)
		for x in 4:
			img.set_pixel(x, 0, Color(0, 0, 0, 0))
			img.set_pixel(x, 1, Color(0, 0, 0, 0.16))
		return img
	)

## Small solid pixel square (crosshair dot / diamonds / bars).
static func dot(c: Color, s := 2) -> Texture2D:
	return _cached("dot_%s_%d" % [c.to_html(), s], func():
		var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
		img.fill(c)
		return img
	)

## A pixel grabber for sliders.
static func grabber(hi := false) -> Texture2D:
	return _cached("grab_%s" % hi, func():
		var rows := [
			".kkkk.",
			"kyyyyk",
			"kywyyk",
			"kyyyyk",
			"kybbyk",
			"kyyyyk",
			"kybbyk",
			"kyyyyk",
			"kyyyyk",
			".kkkk.",
		]
		var pal := {"k": Color("050403"), "y": AMBER_HI if hi else AMBER, "w": Color("fff0c8"), "b": BRASS}
		var img := Image.create(6, 10, false, Image.FORMAT_RGBA8)
		for y in rows.size():
			for x in 6:
				var ch: String = rows[y][x]
				img.set_pixel(x, y, pal.get(ch, Color(0, 0, 0, 0)))
		return img
	)

static func lbl(text: String, px := 12, color := INK, shadow := true) -> Label:
	var l := Label.new()
	l.text = text
	l.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	l.add_theme_font_override("font", font())
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", color)
	if shadow:
		l.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
		l.add_theme_constant_override("shadow_offset_x", 1)
		l.add_theme_constant_override("shadow_offset_y", 1)
	l.add_theme_constant_override("line_spacing", 3)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func para(parent: Container, text: String, px := 12, color := SOFT, shadow := true) -> Label:
	var l := lbl(text, px, color, shadow)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l

static func hrule(parent: Container, color := BRASS_DK, height := 1) -> ColorRect:
	var r := ColorRect.new()
	r.color = color
	r.custom_minimum_size = Vector2(0, height)
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r

static func icon_rect(tex: Texture2D, sz := Vector2(16, 16)) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = tex
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.custom_minimum_size = sz
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr

static func style_button(b: Button, kind := "button", px := 12, active := false, pad := Vector2(8, 4)) -> void:
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", font())
	b.add_theme_font_size_override("font_size", px)
	b.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	b.add_theme_constant_override("shadow_offset_x", 1)
	b.add_theme_constant_override("shadow_offset_y", 1)
	var col := AMBER_HI if active else INK
	b.add_theme_color_override("font_color", col)
	b.add_theme_color_override("font_hover_color", AMBER_HI)
	b.add_theme_color_override("font_focus_color", AMBER_HI)
	b.add_theme_color_override("font_pressed_color", AMBER)
	b.add_theme_color_override("font_disabled_color", DIM)
	if kind == "tab":
		b.add_theme_stylebox_override("normal", frame("tab_on" if active else "tab", pad))
		b.add_theme_stylebox_override("hover", frame("tab_on", pad))
		b.add_theme_stylebox_override("pressed", frame("tab_on", pad))
		b.add_theme_stylebox_override("focus", frame("tab_on" if active else "slot_hover", pad))
		b.add_theme_stylebox_override("disabled", frame("button_off", pad))
	elif kind == "tab_glass":
		b.add_theme_stylebox_override("normal", frame("tab_on_glass" if active else "tab_glass", pad))
		b.add_theme_stylebox_override("hover", frame("tab_on_glass", pad))
		b.add_theme_stylebox_override("pressed", frame("tab_on_glass", pad))
		b.add_theme_stylebox_override("focus", frame("tab_on_glass" if active else "slot_hover_glass", pad))
		b.add_theme_stylebox_override("disabled", frame("button_off", pad))
	elif kind == "button_glass":
		b.add_theme_stylebox_override("normal", frame("slot_on_glass" if active else "button_glass", pad))
		b.add_theme_stylebox_override("hover", frame("button_hover_glass", pad))
		b.add_theme_stylebox_override("pressed", frame("button_press", pad))
		b.add_theme_stylebox_override("focus", frame("button_hover_glass", pad))
		b.add_theme_stylebox_override("disabled", frame("button_off", pad))
	elif kind == "bare":
		var e := empty_box()
		b.add_theme_stylebox_override("normal", e)
		b.add_theme_stylebox_override("hover", frame("slot_hover", pad))
		b.add_theme_stylebox_override("pressed", frame("button_press", pad))
		b.add_theme_stylebox_override("focus", frame("slot_hover", pad))
		b.add_theme_stylebox_override("disabled", e)
	else:
		b.add_theme_stylebox_override("normal", frame("slot_on" if active else "button", pad))
		b.add_theme_stylebox_override("hover", frame("button_hover", pad))
		b.add_theme_stylebox_override("pressed", frame("button_press", pad))
		b.add_theme_stylebox_override("focus", frame("button_hover", pad))
		b.add_theme_stylebox_override("disabled", frame("button_off", pad))

static func style_slider(s: HSlider) -> void:
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.add_theme_icon_override("grabber", grabber(false))
	s.add_theme_icon_override("grabber_highlight", grabber(true))
	s.add_theme_icon_override("grabber_disabled", grabber(false))
	var bg := flat(Color("161310"), Vector2(0, 3))
	bg.border_color = BRASS_DK
	bg.border_width_left = 1
	bg.border_width_right = 1
	bg.border_width_top = 1
	bg.border_width_bottom = 1
	var fill := flat(AMBER, Vector2(0, 2))
	var fill_hi := flat(AMBER_HI, Vector2(0, 2))
	s.add_theme_stylebox_override("slider", bg)
	s.add_theme_stylebox_override("grabber_area", fill)
	s.add_theme_stylebox_override("grabber_area_highlight", fill_hi)

static func style_scroll(sc: ScrollContainer, light_paper := false) -> void:
	sc.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var vb := sc.get_v_scroll_bar()
	if vb == null:
		return
	vb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	vb.custom_minimum_size.x = 6
	var track := flat(Color("b6a888") if light_paper else Color("14110e"), Vector2(1, 0))
	var grab := flat(Color("6c5338") if light_paper else BRASS, Vector2(0, 0))
	var grab_hi := flat(Color("3a2614") if light_paper else AMBER, Vector2(0, 0))
	vb.add_theme_stylebox_override("scroll", track)
	vb.add_theme_stylebox_override("scroll_focus", track)
	vb.add_theme_stylebox_override("grabber", grab)
	vb.add_theme_stylebox_override("grabber_highlight", grab_hi)
	vb.add_theme_stylebox_override("grabber_pressed", grab_hi)

## Procedural tactile pixel-art paper sheet StyleBoxTexture ("crumpled", "stained", "neat", "ledger").
static func paper_sheet(style: String, pad := Vector2(14, 12)) -> StyleBoxTexture:
	var key := "paper_sheet_" + style
	var tex := _cached(key, func(): return _build_paper_image(style))
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = 10
	sb.texture_margin_right = 10
	sb.texture_margin_top = 10
	sb.texture_margin_bottom = 10
	sb.content_margin_left = pad.x + (14.0 if style == "ledger" else (6.0 if style == "neat" else 0.0))
	sb.content_margin_right = pad.x
	sb.content_margin_top = pad.y
	sb.content_margin_bottom = pad.y
	return sb

static func _paper_hash(x: int, y: int) -> float:
	var n := (x * 374761393 + y * 668265263) ^ ((x * 1274126177) >> 13)
	n = (n ^ (n >> 13)) * 1274126177
	return float((n ^ (n >> 16)) & 0xFF) / 255.0

static func _build_paper_image(style: String) -> Image:
	var w := 180
	var h := 140
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var base := Color("dfd5bc")
	var edge := Color("8d7d5f")
	var out_c := Color("19130d")
	if style == "crumpled":
		base = Color("c9b995")
		edge = Color("766143")
	elif style == "stained":
		base = Color("d3c5a3")
		edge = Color("847254")
	elif style == "neat":
		base = Color("e6dec8")
		edge = Color("9e9378")
	elif style == "ledger":
		base = Color("dfd3b6")
		edge = Color("785f46")

	for y in h:
		for x in w:
			var margin_l := 1
			var margin_r := w - 2
			var margin_t := 1
			var margin_b := h - 2
			if style == "crumpled":
				# Ragged torn notches along paper perimeter
				margin_l += int(absf(sin(float(y) * 0.27)) * 3.0) + (2 if y % 29 < 3 else 0)
				margin_r -= int(absf(cos(float(y) * 0.31 + 1.1)) * 3.0) + (2 if (y + 11) % 33 < 3 else 0)
				margin_t += int(absf(sin(float(x) * 0.23 + 0.7)) * 3.0) + (2 if x % 37 < 4 else 0)
				margin_b -= int(absf(cos(float(x) * 0.29 + 2.0)) * 3.0) + (2 if (x + 17) % 31 < 4 else 0)
			elif style == "stained":
				# Minor worn nicks at corners
				if (x < 4 and y < 4) or (x > w - 5 and y > h - 5):
					margin_t = 3
					margin_b = h - 4
			if x < margin_l or x > margin_r or y < margin_t or y > margin_b:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			if x == margin_l or x == margin_r or y == margin_t or y == margin_b:
				img.set_pixel(x, y, out_c)
				continue
			if x == margin_l + 1 or x == margin_r - 1 or y == margin_t + 1 or y == margin_b - 1:
				img.set_pixel(x, y, edge)
				continue

			var c := base
			var n := _paper_hash(x, y)
			var grain := (n - 0.5) * (0.075 if style == "crumpled" else (0.045 if style == "stained" else 0.02))
			c = Color(clampf(c.r + grain, 0.0, 1.0), clampf(c.g + grain, 0.0, 1.0), clampf(c.b + grain, 0.0, 1.0), 1.0)

			if style == "crumpled":
				# Subtle 3D paper-facet fold planes + delicate crease ridges (not harsh lines)
				var p1 := (float(x) * 0.72 + float(y) * 0.69) - 118.0
				var p2 := (float(x) * 0.64 - float(y) * 0.77) - 12.0
				var p3 := float(y) - 68.0 - sin(float(x) * 0.07) * 5.0
				var p4 := float(x) - 92.0 - cos(float(y) * 0.08) * 4.0
				var facet := (0.025 if p1 > 0.0 else -0.020) + (0.022 if p2 > 0.0 else -0.018) + (0.016 if p3 > 0.0 else -0.014)
				c = Color(clampf(c.r + facet, 0.0, 1.0), clampf(c.g + facet, 0.0, 1.0), clampf(c.b + facet * 0.9, 0.0, 1.0), 1.0)
				for dd: float in [absf(p1), absf(p2), absf(p3), absf(p4)]:
					if dd < 0.95:
						c = c.darkened(0.11)
					elif dd < 2.2:
						c = c.lightened(0.055)
				# Organic brown oil/water stains + grime specks
				var s1 := Vector2(float(x) - 144.0, float(y) - 108.0).length()
				if s1 < 22.0 + sin(float(x) * 0.25) * 4.0:
					c = c.lerp(Color("7b5431"), 0.30 if s1 > 14.0 else 0.19)
				var s2 := Vector2(float(x) - 34.0, float(y) - 28.0).length()
				if s2 < 15.0 + cos(float(y) * 0.3) * 3.0:
					c = c.lerp(Color("6c4a2b"), 0.22)
				var s3 := Vector2(float(x) - 138.0, float(y) - 24.0).length()
				if s3 < 11.0:
					c = c.lerp(Color("5d3520"), 0.20)
				if n > 0.986:
					c = c.darkened(0.32)
			elif style == "stained":
				# Crisp center fold creases (horizontal + vertical)
				if absi(x - w / 2) <= 0:
					c = c.darkened(0.18)
				elif x == w / 2 + 1:
					c = c.lightened(0.08)
				if absi(y - h / 2) <= 0:
					c = c.darkened(0.18)
				elif y == h / 2 + 1:
					c = c.lightened(0.08)
				# Damp corner discoloration + coffee ring
				var corner_d := Vector2(float(x) - 18.0, float(y) - 124.0).length()
				if corner_d < 28.0:
					c = c.lerp(Color("8a6d45"), clampf(1.0 - corner_d / 28.0, 0.0, 1.0) * 0.32)
				var ring_d := Vector2(float(x) - 146.0, float(y) - 110.0).length()
				if absf(ring_d - 14.0) < 2.2:
					c = c.lerp(Color("744f2d"), 0.36)
				elif ring_d < 14.0:
					c = c.lerp(Color("94744c"), 0.10)
			elif style == "neat":
				# Clean ruled stationery lines + crimson left margin
				if y > 16 and y < h - 8 and y % 12 == 0:
					c = c.lerp(Color("9ca8b0"), 0.32)
				if x == 16:
					c = c.lerp(Color("b64942"), 0.45)
			elif style == "ledger":
				# Hardcover leather binding strip on left + double crimson header rule
				if x < 10:
					c = Color("4b1e1a") if x > 2 else Color("2b110f")
					if x == 6 and (y % 18 == 8 or y % 18 == 9):
						c = Color("c29a50")
				else:
					if y == 16 or y == 19:
						c = Color("9c2e28")
					elif y > 22 and y < h - 8 and y % 12 == 0:
						c = c.lerp(Color("8a8270"), 0.28)
					if x == 18 and y > 19:
						c = c.lerp(Color("9c2e28"), 0.38)
			img.set_pixel(x, y, c)
	return img

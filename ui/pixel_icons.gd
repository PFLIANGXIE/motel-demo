extends RefCounted
class_name PixelIcons
## High-clarity 32x32 procedural pixel-art icons for all inventory/hotbar items
## (with crisp automatic 1px outlines and layered shading) + 16x16 HUD glyphs.

const C_OUT   := Color("070605")
const C_DARK  := Color("201d1a")
const C_MID   := Color("4c5154")
const C_STEEL := Color("828a8f")
const C_LIGHT := Color("c6cfd4")
const C_CREAM := Color("f0e6cf")
const C_PAPER := Color("cfc09e")
const C_SEPIA := Color("8c7b5c")
const C_BRASS := Color("9a6b32")
const C_AMBER := Color("e29c42")
const C_GOLD  := Color("ffdc7d")
const C_RUST  := Color("8b4220")
const C_LEATH := Color("59321b")
const C_RESIN := Color("4f230e")
const C_RED   := Color("b82a20")
const C_REDHI := Color("ec5848")
const C_REDDK := Color("6e1712")
const C_GREEN := Color("2e6f48")
const C_GRNHI := Color("62b07d")
const C_GRNDK := Color("1b422a")
const C_TEAL  := Color("365f68")
const C_TEALH := Color("699ea8")
const C_TEALD := Color("1f3a40")
const C_TAPE  := Color("1a1715")

static var _cache: Dictionary = {}

static func get_icon(id: String, dim := false) -> Texture2D:
	var key := id + ("_dim" if dim else "")
	if _cache.has(key):
		return _cache[key]
	var img: Image
	if id in ["eye", "hand", "lock", "door", "evidence_gem", "torch_on", "torch_off", "dot_diamond"]:
		img = _draw_hud_glyph(id)
	else:
		img = _draw_item_32(id)
	if dim:
		_apply_dim(img)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex

# ---------------------------------------------------------------- primitives

static func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)

static func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for py in range(y, y + h):
		for px in range(x, x + w):
			_px(img, px, py, c)

static func _disc(img: Image, cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	var x0 := int(floor(cx - rx - 1.0))
	var x1 := int(ceil(cx + rx + 1.0))
	var y0 := int(floor(cy - ry - 1.0))
	var y1 := int(ceil(cy + ry + 1.0))
	for py in range(y0, y1 + 1):
		for px in range(x0, x1 + 1):
			var dx := (float(px) - cx) / maxf(0.5, rx)
			var dy := (float(py) - cy) / maxf(0.5, ry)
			if dx * dx + dy * dy <= 1.0:
				_px(img, px, py, c)

static func _line(img: Image, x0: int, y0: int, x1: int, y1: int, c: Color, r := 0) -> void:
	var steps := maxi(absi(x1 - x0), absi(y1 - y0))
	if steps == 0:
		_rect(img, x0 - r, y0 - r, r * 2 + 1, r * 2 + 1, c)
		return
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var px := int(round(lerpf(float(x0), float(x1), t)))
		var py := int(round(lerpf(float(y0), float(y1), t)))
		if r <= 0:
			_px(img, px, py, c)
		else:
			_rect(img, px - r, py - r, r * 2 + 1, r * 2 + 1, c)

static func _poly_diamond(img: Image, cx: int, cy: int, rx: int, ry: int, c: Color) -> void:
	for py in range(cy - ry, cy + ry + 1):
		for px in range(cx - rx, cx + rx + 1):
			if absf(float(px - cx) / maxf(1.0, float(rx))) + absf(float(py - cy) / maxf(1.0, float(ry))) <= 1.0:
				_px(img, px, py, c)

static func _outline(img: Image, col := C_OUT) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var copy := img.duplicate() as Image
	for y in h:
		for x in w:
			if copy.get_pixel(x, y).a > 0.05:
				continue
			var near := false
			for d: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
				var nx := x + d.x
				var ny := y + d.y
				if nx >= 0 and ny >= 0 and nx < w and ny < h and copy.get_pixel(nx, ny).a > 0.5:
					near = true
					break
			if near:
				img.set_pixel(x, y, col)

static func _apply_dim(img: Image) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.05:
				var g := c.r * 0.30 + c.g * 0.59 + c.b * 0.11
				img.set_pixel(x, y, Color(g * 0.62, g * 0.59, g * 0.55, c.a * 0.78))

# ---------------------------------------------------------------- 32x32 item art

static func _draw_item_32(id: String) -> Image:
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	match id:
		"crowbar":
			# Forged gooseneck crowbar: chisel bottom-left, wrapped grip, J-claw upper-right with amber stain
			_line(img, 5, 27, 21, 11, C_MID, 1)
			_line(img, 5, 26, 20, 11, C_STEEL, 0)
			_line(img, 6, 25, 19, 12, C_LIGHT, 0)
			# Leather handle grip wrap
			_line(img, 8, 24, 14, 18, C_LEATH, 2)
			for k in 4:
				_px(img, 8 + k * 2, 23 - k * 2, C_RUST)
				_px(img, 9 + k * 2, 24 - k * 2, C_DARK)
			# Flat pry chisel tip
			_line(img, 3, 28, 6, 26, C_LIGHT, 1)
			_px(img, 3, 29, C_STEEL)
			# Sculpted J-hook & split claw with dark amber resin smear
			_line(img, 20, 10, 23, 6, C_STEEL, 1)
			_line(img, 23, 6, 27, 7, C_LIGHT, 1)
			_line(img, 27, 7, 28, 12, C_STEEL, 1)
			_line(img, 26, 11, 25, 14, C_RESIN, 0)
			_line(img, 28, 12, 27, 15, C_AMBER, 0)
			_px(img, 27, 13, C_RESIN)

		"flashlight":
			# Heavy aluminum flashlight tilted 45 deg, wide glowing amber-yellow reflector lens upper-right
			_line(img, 6, 25, 18, 13, C_MID, 3)
			_line(img, 5, 24, 17, 12, C_STEEL, 1)
			_line(img, 6, 23, 16, 13, C_LIGHT, 0)
			# Tail cap dark band
			_line(img, 4, 24, 8, 28, C_DARK, 1)
			# Crimson thumb switch
			_rect(img, 12, 13, 4, 3, C_RED)
			_px(img, 13, 13, C_REDHI)
			# Flared chrome bezel head
			_line(img, 17, 8, 24, 15, C_STEEL, 2)
			_line(img, 18, 7, 25, 14, C_LIGHT, 1)
			# Glowing lens face
			_line(img, 20, 6, 26, 12, C_AMBER, 2)
			_line(img, 21, 6, 26, 11, C_GOLD, 1)
			_line(img, 22, 7, 25, 10, C_CREAM, 0)
			# Subtle lens crack
			_px(img, 23, 9, C_DARK)
			_px(img, 24, 8, C_DARK)

		"cutters":
			# Heavy red-handled bolt cutters: twin crimson handles + riveted steel pivot + heavy jaws
			# Left handle
			_line(img, 4, 27, 14, 16, C_REDDK, 2)
			_line(img, 4, 26, 13, 16, C_RED, 1)
			_line(img, 5, 25, 12, 17, C_REDHI, 0)
			# Right handle
			_line(img, 17, 18, 27, 27, C_REDDK, 2)
			_line(img, 17, 17, 27, 26, C_RED, 1)
			_line(img, 18, 17, 26, 24, C_REDHI, 0)
			# Steel neck & pivot bolts
			_rect(img, 13, 11, 7, 7, C_MID)
			_rect(img, 14, 12, 5, 5, C_STEEL)
			_px(img, 15, 14, C_LIGHT)
			_px(img, 18, 14, C_LIGHT)
			# Twin angled hardened steel jaws biting at top
			_line(img, 13, 12, 12, 5, C_MID, 1)
			_line(img, 12, 5, 16, 4, C_LIGHT, 1)
			_line(img, 19, 12, 20, 5, C_MID, 1)
			_line(img, 20, 5, 17, 4, C_STEEL, 1)
			_line(img, 16, 5, 16, 10, C_DARK, 0)

		"canister":
			# Industrial blue-teal solvent canister with brass nozzle, top handle & yellow hazard diamond
			_rect(img, 8, 10, 16, 18, C_TEAL)
			_rect(img, 8, 10, 4, 18, C_TEALH)
			_rect(img, 20, 10, 4, 18, C_TEALD)
			_rect(img, 9, 26, 14, 2, C_DARK)
			_rect(img, 9, 9, 14, 2, C_TEALH)
			# Brass cap & bent spray spout
			_rect(img, 13, 5, 6, 4, C_BRASS)
			_rect(img, 14, 5, 2, 4, C_GOLD)
			_line(img, 19, 6, 24, 4, C_AMBER, 0)
			_px(img, 24, 5, C_GOLD)
			# Side carry handle
			_line(img, 24, 12, 27, 14, C_STEEL, 0)
			_line(img, 27, 14, 27, 21, C_MID, 0)
			_line(img, 27, 21, 24, 23, C_STEEL, 0)
			# Amber hazard diamond label in center
			_poly_diamond(img, 16, 18, 5, 5, C_AMBER)
			_poly_diamond(img, 16, 18, 3, 3, C_GOLD)
			_rect(img, 15, 16, 2, 3, C_DARK)
			_px(img, 16, 20, C_DARK)

		"key_green", "key_red":
			var tag_base := C_GREEN if id == "key_green" else C_RED
			var tag_hi := C_GRNHI if id == "key_green" else C_REDHI
			var tag_dk := C_GRNDK if id == "key_green" else C_REDDK
			# Large retro motel diamond key fob on the left
			_poly_diamond(img, 10, 16, 8, 10, tag_dk)
			_poly_diamond(img, 10, 15, 7, 9, tag_base)
			_poly_diamond(img, 9, 13, 4, 5, tag_hi)
			# Tiny room stamp center dots
			_rect(img, 7, 15, 6, 2, C_CREAM)
			# Brass split ring + detailed brass key extending right
			_rect(img, 17, 14, 4, 4, C_BRASS)
			_px(img, 18, 15, C_DARK)
			_disc(img, 21, 16, 3.0, 3.5, C_AMBER)
			_px(img, 21, 16, C_DARK)
			_rect(img, 21, 15, 9, 3, C_BRASS)
			_rect(img, 21, 15, 9, 1, C_GOLD)
			# Crisp double teeth
			_rect(img, 25, 18, 2, 4, C_AMBER)
			_rect(img, 28, 18, 2, 5, C_GOLD)
			_px(img, 28, 22, C_BRASS)

		"key_iron":
			# Heavy B1 boiler iron key with large forged bow, notched bit & wet cotton string
			_disc(img, 10, 16, 6.0, 7.0, C_MID)
			_disc(img, 9, 15, 5.0, 6.0, C_STEEL)
			_disc(img, 10, 16, 2.5, 3.2, Color(0, 0, 0, 0))
			_rect(img, 15, 14, 14, 4, C_MID)
			_rect(img, 15, 14, 14, 2, C_LIGHT)
			_rect(img, 22, 18, 3, 5, C_STEEL)
			_rect(img, 26, 18, 3, 6, C_MID)
			_rect(img, 24, 21, 2, 2, C_LIGHT)
			# Wet cotton string scrap dangling from bow
			_line(img, 5, 19, 3, 25, C_PAPER, 0)
			_line(img, 3, 25, 6, 27, C_SEPIA, 0)

		"key":
			# Classic oxidized brass skeleton key
			_disc(img, 9, 16, 5.5, 6.0, C_BRASS)
			_disc(img, 9, 15, 4.5, 5.0, C_AMBER)
			_disc(img, 9, 16, 2.0, 2.5, Color(0, 0, 0, 0))
			_rect(img, 14, 15, 15, 3, C_BRASS)
			_rect(img, 14, 15, 15, 1, C_GOLD)
			_rect(img, 22, 18, 2, 4, C_AMBER)
			_rect(img, 26, 18, 3, 5, C_GOLD)

		"laundry_token":
			# Heavy gleaming brass coin with crisp center punch hole & milled rim
			_disc(img, 16, 16, 11.0, 11.0, C_BRASS)
			_disc(img, 15.5, 15.5, 9.5, 9.5, C_AMBER)
			_disc(img, 14.5, 14.5, 7.5, 7.5, C_GOLD)
			_disc(img, 16, 16, 6.5, 6.5, C_AMBER)
			# Center punch hole
			_disc(img, 16, 16, 3.0, 3.0, Color(0, 0, 0, 0))
			# Milled grooves top & bottom
			_rect(img, 13, 9, 6, 1, C_BRASS)
			_rect(img, 13, 22, 6, 1, C_BRASS)
			_px(img, 10, 11, C_CREAM)
			_px(img, 11, 10, C_CREAM)

		"main_fuse":
			# White glazed ceramic cartridge fuse with gold brass end caps & inner filament window
			_rect(img, 3, 11, 7, 10, C_BRASS)
			_rect(img, 3, 12, 7, 3, C_GOLD)
			_rect(img, 22, 11, 7, 10, C_BRASS)
			_rect(img, 22, 12, 7, 3, C_GOLD)
			# Ceramic body
			_rect(img, 10, 11, 12, 10, C_PAPER)
			_rect(img, 10, 11, 12, 4, C_CREAM)
			_rect(img, 10, 19, 12, 2, C_SEPIA)
			# Center filament inspection slot
			_rect(img, 13, 14, 6, 4, C_DARK)
			_line(img, 13, 16, 18, 16, C_AMBER, 0)
			_px(img, 15, 15, C_GOLD)
			# Tiny blue amp stripe
			_rect(img, 11, 12, 1, 8, C_TEAL)
			_rect(img, 20, 12, 1, 8, C_TEAL)

		"battery":
			# Chunky 1987 retro red-and-silver zinc-carbon D-cell battery
			_rect(img, 13, 3, 6, 3, C_GOLD)
			_rect(img, 14, 3, 2, 2, C_CREAM)
			_rect(img, 9, 6, 14, 3, C_STEEL)
			_rect(img, 10, 6, 6, 2, C_LIGHT)
			_rect(img, 9, 9, 14, 17, C_RED)
			_rect(img, 9, 9, 4, 17, C_REDHI)
			_rect(img, 20, 9, 3, 17, C_REDDK)
			# Classic cream label band with dark '+' symbol
			_rect(img, 9, 14, 14, 7, C_CREAM)
			_rect(img, 20, 14, 3, 7, C_PAPER)
			_rect(img, 15, 15, 2, 5, C_DARK)
			_rect(img, 13, 17, 6, 1, C_DARK)
			# Bottom steel rim
			_rect(img, 9, 26, 14, 3, C_MID)
			_rect(img, 10, 26, 6, 2, C_STEEL)

		"photo_l":
			# Left half of torn vintage polaroid with jagged right edge
			_rect(img, 4, 4, 13, 24, C_CREAM)
			_rect(img, 6, 6, 10, 16, C_DARK)
			# Glowing amber motel sign & blurred smiling face
			_rect(img, 7, 8, 5, 3, C_AMBER)
			_disc(img, 11, 15, 3.0, 3.5, C_PAPER)
			_px(img, 10, 14, C_DARK)
			_px(img, 12, 14, C_DARK)
			_rect(img, 10, 17, 3, 1, C_DARK)
			# Ragged torn right edge teeth
			for ty in range(4, 28, 4):
				_rect(img, 17, ty, 2, 2, C_PAPER)
				_px(img, 16, ty + 2, Color(0, 0, 0, 0))

		"photo_r":
			# Right half of torn vintage polaroid with jagged left edge & eerie red 204 window
			_rect(img, 15, 4, 13, 24, C_CREAM)
			_rect(img, 16, 6, 10, 16, C_DARK)
			# Eerie lit red upper-right window (Room 204)
			_rect(img, 20, 7, 5, 6, C_RED)
			_rect(img, 21, 8, 3, 4, C_REDHI)
			_px(img, 22, 10, C_DARK)
			# Dark attendant silhouette on right
			_disc(img, 21, 16, 2.2, 2.2, C_MID)
			_rect(img, 18, 18, 6, 4, C_MID)
			_px(img, 19, 19, C_GOLD)
			# Jagged left torn edge
			for ty in range(5, 27, 4):
				_rect(img, 13, ty, 2, 2, C_PAPER)
				_px(img, 15, ty + 2, Color(0, 0, 0, 0))

		"photo":
			# Complete combined 1988 festival polaroid
			_rect(img, 3, 4, 26, 24, C_CREAM)
			_rect(img, 5, 6, 22, 16, C_DARK)
			# Warm glowing sign & crowd left
			_rect(img, 6, 8, 6, 3, C_AMBER)
			_rect(img, 7, 9, 4, 1, C_GOLD)
			_disc(img, 10, 15, 2.8, 3.0, C_PAPER)
			_disc(img, 15, 16, 2.5, 2.8, C_SEPIA)
			# Red Room 204 window upper-right + attendant silhouette
			_rect(img, 20, 7, 5, 6, C_RED)
			_rect(img, 21, 8, 3, 4, C_REDHI)
			_px(img, 22, 10, C_DARK)
			_rect(img, 18, 17, 6, 5, C_MID)
			_px(img, 20, 19, C_GOLD)
			# Subtle vertical seam down the middle showing it was pieced together
			for sy in range(5, 27, 2):
				_px(img, 16, sy, C_SEPIA)
			# Red approval stamp on bottom border
			_rect(img, 19, 24, 6, 2, C_RED)

		"cassette":
			# Detailed retro black cassette tape with twin spoked reels & top label
			_rect(img, 3, 7, 26, 18, C_TAPE)
			_rect(img, 4, 8, 24, 16, C_DARK)
			# Aged cream label with amber stripe
			_rect(img, 5, 9, 22, 10, C_PAPER)
			_rect(img, 5, 9, 22, 3, C_CREAM)
			_rect(img, 5, 12, 22, 2, C_AMBER)
			# Center dark window + twin spoked tape reels
			_rect(img, 8, 13, 16, 6, C_TAPE)
			_disc(img, 11.5, 16.0, 2.5, 2.5, C_CREAM)
			_px(img, 11, 16, C_DARK)
			_disc(img, 20.5, 16.0, 2.5, 2.5, C_CREAM)
			_px(img, 20, 16, C_DARK)
			_rect(img, 14, 15, 4, 2, C_RUST)
			# Bottom trapezoidal tape housing ridge
			_rect(img, 7, 21, 18, 4, C_MID)
			_px(img, 10, 23, C_TAPE)
			_px(img, 16, 23, C_TAPE)
			_px(img, 21, 23, C_TAPE)

		"letters":
			# Tied bundle of intercepted envelopes with hemp twine & red stamp
			_rect(img, 5, 9, 22, 16, C_SEPIA)
			_rect(img, 4, 7, 22, 15, C_PAPER)
			_rect(img, 5, 8, 20, 12, C_CREAM)
			# Envelope flap V-line
			_line(img, 5, 8, 15, 15, C_SEPIA, 0)
			_line(img, 24, 8, 15, 15, C_SEPIA, 0)
			# Hemp twine cross-binding
			_rect(img, 14, 7, 2, 17, C_BRASS)
			_rect(img, 4, 14, 23, 2, C_BRASS)
			# Vivid red archive wax stamp
			_disc(img, 15, 15, 3.2, 3.2, C_RED)
			_px(img, 14, 14, C_REDHI)

		"watch":
			# Detailed golden pocket watch frozen at 10:42 with amber resin droplet
			_disc(img, 16, 5, 3.0, 2.5, C_AMBER)
			_px(img, 16, 5, Color(0, 0, 0, 0))
			_rect(img, 14, 7, 4, 3, C_BRASS)
			_disc(img, 16, 18, 10.5, 10.5, C_BRASS)
			_disc(img, 15.5, 17.5, 9.5, 9.5, C_GOLD)
			_disc(img, 16, 18, 7.8, 7.8, C_CREAM)
			# Hour marks
			for pt: Vector2i in [Vector2i(16, 12), Vector2i(16, 24), Vector2i(10, 18), Vector2i(22, 18)]:
				_px(img, pt.x, pt.y, C_DARK)
			# Hands at 10:42
			_line(img, 16, 18, 12, 15, C_DARK, 0)
			_line(img, 16, 18, 11, 21, C_RED, 0)
			_px(img, 16, 18, C_DARK)
			# Amber resin drop on glass
			_disc(img, 20, 21, 2.2, 2.5, C_RESIN)
			_px(img, 19, 20, C_AMBER)

		"seal":
			# Heavy director's cast-iron & black-amber stamp seal
			_disc(img, 16, 7, 4.5, 4.0, C_BRASS)
			_disc(img, 15, 6, 2.5, 2.0, C_GOLD)
			_rect(img, 13, 10, 6, 7, C_MID)
			_rect(img, 14, 10, 2, 7, C_STEEL)
			_rect(img, 7, 17, 18, 5, C_DARK)
			_rect(img, 8, 18, 16, 3, C_STEEL)
			_rect(img, 6, 22, 20, 5, C_BRASS)
			_rect(img, 7, 23, 18, 3, C_AMBER)
			_rect(img, 9, 24, 14, 2, C_RESIN)

		"note_crumpled":
			# Wrinkled torn paper scrap with diagonal creases, grime blotches & scribble lines
			_rect(img, 6, 5, 19, 22, C_PAPER)
			# Jagged crumpled outline & notched corners
			_rect(img, 6, 5, 3, 2, Color(0, 0, 0, 0))
			_rect(img, 23, 5, 2, 3, Color(0, 0, 0, 0))
			_rect(img, 6, 24, 2, 3, Color(0, 0, 0, 0))
			_rect(img, 22, 25, 3, 2, Color(0, 0, 0, 0))
			_px(img, 14, 5, Color(0, 0, 0, 0))
			_px(img, 6, 15, Color(0, 0, 0, 0))
			_px(img, 24, 18, Color(0, 0, 0, 0))
			# Diagonal crumple light/shadow folds
			_line(img, 9, 6, 23, 19, C_SEPIA, 0)
			_line(img, 9, 7, 22, 20, C_CREAM, 0)
			_line(img, 7, 20, 21, 9, C_SEPIA, 0)
			# Oil/grime stains
			_disc(img, 20, 22, 3.2, 2.6, C_RUST)
			_disc(img, 19, 21, 1.8, 1.5, C_RESIN)
			_disc(img, 10, 9, 2.0, 1.6, C_BRASS)
			# Slanted rough handwritten lines
			_line(img, 9, 12, 18, 11, C_DARK, 0)
			_line(img, 8, 15, 21, 14, C_DARK, 0)
			_line(img, 9, 18, 17, 18, C_DARK, 0)
			_line(img, 10, 21, 16, 20, C_DARK, 0)

		"note_stained":
			# Folded yellowed paper sheet with cross crease, damp stain & faint red mark
			_rect(img, 6, 4, 20, 24, C_PAPER)
			_rect(img, 7, 5, 18, 22, C_PAPER)
			_rect(img, 22, 4, 4, 4, Color(0, 0, 0, 0))
			# Dog-eared top-right corner
			_line(img, 21, 4, 25, 8, C_SEPIA, 0)
			_rect(img, 21, 5, 2, 3, C_CREAM)
			_px(img, 23, 7, C_CREAM)
			# Cross-fold shadow + highlight
			_rect(img, 15, 5, 1, 22, C_SEPIA)
			_rect(img, 16, 5, 1, 22, C_CREAM)
			_rect(img, 7, 15, 18, 1, C_SEPIA)
			_rect(img, 7, 16, 18, 1, C_CREAM)
			# Damp tea/water stain in corner
			_disc(img, 9, 24, 3.0, 2.5, C_BRASS)
			_disc(img, 9, 24, 1.6, 1.4, C_SEPIA)
			# Ink text rows + small faded red stamp
			for ry in [8, 11, 13, 18, 21]:
				_rect(img, 9, ry, 13 if ry != 21 else 8, 1, C_DARK)
			_disc(img, 21, 23, 2.0, 2.0, C_RED)
			_px(img, 21, 23, C_PAPER)

		"note_neat":
			# Crisp well-preserved cream ruled letter sheet with tidy lines
			_rect(img, 6, 4, 20, 24, C_CREAM)
			_rect(img, 7, 5, 18, 22, C_CREAM)
			# Subtle horizontal ruled lines & crimson left margin
			for ry in [9, 13, 17, 21, 25]:
				_rect(img, 7, ry, 18, 1, C_PAPER)
			_rect(img, 9, 5, 1, 22, C_REDHI)
			# Tidy crisp ink lines
			_rect(img, 11, 7, 10, 1, C_DARK)
			_rect(img, 11, 11, 12, 1, C_DARK)
			_rect(img, 11, 15, 11, 1, C_DARK)
			_rect(img, 11, 19, 12, 1, C_DARK)
			_rect(img, 11, 23, 7, 1, C_DARK)

		"note_ledger":
			# Thick burgundy hardcover ledger open/bound with cream pages & brass corner
			_rect(img, 5, 4, 22, 24, C_REDDK)
			_rect(img, 6, 5, 4, 22, C_LEATH)
			_rect(img, 10, 5, 16, 22, C_CREAM)
			# Spine rivets
			for sy in [8, 16, 23]:
				_px(img, 7, sy, C_GOLD)
			# Double red ledger header & column divider
			_rect(img, 11, 8, 14, 1, C_RED)
			_rect(img, 11, 10, 14, 1, C_RED)
			_rect(img, 16, 11, 1, 15, C_SEPIA)
			for ry in [13, 16, 19, 22]:
				_rect(img, 12, ry, 3, 1, C_DARK)
				_rect(img, 18, ry, 6, 1, C_DARK)
			# Red ribbon bookmark poking bottom
			_rect(img, 14, 26, 2, 4, C_REDHI)

		"tram":
			# 32x32 side-view mine-rail tram car for travel transition
			_line(img, 11, 6, 16, 10, C_STEEL, 0)
			_line(img, 21, 6, 16, 10, C_STEEL, 0)
			_rect(img, 9, 5, 14, 2, C_AMBER)
			_rect(img, 4, 10, 24, 13, C_MID)
			_rect(img, 5, 11, 22, 11, C_STEEL)
			_rect(img, 4, 18, 24, 4, C_RUST)
			# Glowing amber passenger windows
			for wx in [7, 13, 19]:
				_rect(img, wx, 12, 4, 5, C_AMBER)
				_rect(img, wx + 1, 13, 2, 2, C_GOLD)
			# Bogie wheels
			_disc(img, 9, 24, 2.6, 2.6, C_DARK)
			_px(img, 9, 24, C_LIGHT)
			_disc(img, 23, 24, 2.6, 2.6, C_DARK)
			_px(img, 23, 24, C_LIGHT)

		_:
			# Crisp question glyph
			_disc(img, 16, 11, 5.5, 4.5, C_AMBER)
			_disc(img, 16, 11, 2.5, 2.0, Color(0, 0, 0, 0))
			_rect(img, 10, 12, 5, 4, Color(0, 0, 0, 0))
			_rect(img, 15, 14, 3, 5, C_AMBER)
			_rect(img, 15, 22, 3, 3, C_GOLD)

	_outline(img, C_OUT)
	return img

# ---------------------------------------------------------------- 16x16 HUD glyphs

static func _draw_hud_glyph(id: String) -> Image:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	match id:
		"dot_diamond":
			# Subtle minimalist reticle diamond for Player Immersive Mode
			_poly_diamond(img, 8, 8, 3, 3, C_AMBER)
			_poly_diamond(img, 8, 8, 1, 1, C_CREAM)
		"eye":
			_disc(img, 8, 8, 6.0, 3.6, C_CREAM)
			_disc(img, 8, 8, 2.8, 2.8, C_AMBER)
			_disc(img, 8, 8, 1.3, 1.3, C_DARK)
			_px(img, 7, 7, C_CREAM)
		"hand":
			_rect(img, 4, 6, 8, 7, C_CREAM)
			for fx in [4, 6, 8, 10]:
				_rect(img, fx, 2 if fx in [6, 8] else 3, 2, 4, C_CREAM)
				_px(img, fx, 6, C_SEPIA)
			_rect(img, 2, 8, 3, 3, C_PAPER)
			_rect(img, 5, 13, 6, 2, C_PAPER)
		"lock":
			_disc(img, 8, 5, 3.5, 3.5, C_LIGHT)
			_disc(img, 8, 5, 1.8, 1.8, Color(0, 0, 0, 0))
			_rect(img, 3, 7, 10, 7, C_AMBER)
			_rect(img, 3, 7, 10, 2, C_GOLD)
			_rect(img, 7, 9, 2, 4, C_DARK)
		"door":
			_rect(img, 4, 2, 8, 12, C_RUST)
			_rect(img, 5, 3, 6, 4, C_DARK)
			_rect(img, 5, 9, 6, 4, C_DARK)
			_rect(img, 10, 7, 2, 2, C_GOLD)
		"evidence_gem":
			_poly_diamond(img, 8, 8, 5, 6, C_RED)
			_poly_diamond(img, 7, 7, 3, 4, C_AMBER)
			_px(img, 6, 6, C_GOLD)
		"torch_on":
			# Clear horizontal flashlight silhouette pointing right + 3 golden rays
			_rect(img, 2, 6, 7, 4, C_STEEL)
			_rect(img, 2, 6, 7, 1, C_LIGHT)
			_rect(img, 5, 5, 2, 1, C_REDHI)
			_rect(img, 9, 5, 3, 6, C_GOLD)
			_px(img, 13, 4, C_GOLD)
			_px(img, 14, 3, C_AMBER)
			_px(img, 13, 8, C_GOLD)
			_px(img, 15, 8, C_AMBER)
			_px(img, 13, 11, C_GOLD)
			_px(img, 14, 12, C_AMBER)
		"torch_off":
			_rect(img, 2, 6, 7, 4, C_MID)
			_rect(img, 2, 6, 7, 1, C_STEEL)
			_rect(img, 5, 5, 2, 1, C_REDDK)
			_rect(img, 9, 5, 3, 6, C_DARK)
			_rect(img, 10, 6, 1, 4, C_MID)
	_outline(img, C_OUT)
	return img

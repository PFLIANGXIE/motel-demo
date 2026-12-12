extends RefCounted
class_name PixelMotion

# Pixel transitions keep text and icon origins on the logical 1px grid.
static func enter(node: Control, offset := Vector2(0, 7), duration := 0.18) -> void:
	node.modulate.a = 0.0
	var t := node.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(node, "modulate:a", 1.0, duration)
	if node.get_parent() is Container:
		return
	var origin := node.position
	var steps := maxi(1, int(offset.length()))
	for i in steps:
		var weight := 1.0 - float(i + 1) / steps
		t.parallel().tween_callback(node.set_position.bind((origin + offset * weight * weight).round())).set_delay(duration * float(i) / steps)

static func glint(node: CanvasItem, tint := Color(1.48, 1.25, 0.74)) -> void:
	node.self_modulate = tint
	node.create_tween().tween_property(node, "self_modulate", Color.WHITE, 0.26)

static func shake(node: Control) -> void:
	if node.has_meta("shake"):
		return
	node.set_meta("shake", true)
	var x := node.position.x
	var t := node.create_tween()
	for dx: int in [-3, 3, -2, 2, -1, 0]:
		t.tween_callback(node.set_position.bind(Vector2(x+dx, node.position.y)))
		t.tween_interval(0.034)
	t.tween_callback(node.remove_meta.bind("shake"))

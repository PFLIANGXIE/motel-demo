extends Interactable
class_name LockedDoor

## Horizontal normal pointing towards the side with the sliding bolt.
var bolt_side := Vector3.ZERO
var keep_leaf_solid := false
var bolt: Node3D
var required_item := ""
var required_flag := ""
var consume_item := false
var locked_hint := "门被锁住了。"
var unlock_toast := "门锁打开了。"
var unlock_flag := ""
var open_offset := Vector3(0.0, 0.0, 0.0)
var open_rotation_y := 0.0
var door_body: StaticBody3D = null
var seal_visual: Node3D = null
var is_open := false
var closed_pos := Vector3.ZERO
var closed_rot_y := 0.0
var latch_released := false

func get_focus_point() -> Vector3:
	if keep_leaf_solid and is_open:
		return door_body.to_global(Vector3(1.03, 1.16, 0))
	return super.get_focus_point()

func configure_body(body: StaticBody3D, seal: Node3D = null) -> void:
	door_body = body
	seal_visual = seal
	if door_body:
		closed_pos = door_body.position
		closed_rot_y = door_body.rotation.y

func sync_state(game) -> void:
	if uid != "" and game.state.is_door_unlocked(uid):
		_apply_open_visuals()
		if keep_leaf_solid and game.state.get_flag("closed_" + uid):
			is_open = false
			door_body.rotation.y = closed_rot_y

func _apply_open_visuals(animate := false) -> void:
	latch_released = true
	is_open = true
	enabled = false
	var delay := 0.0
	if is_instance_valid(bolt):
		if animate:
			InteractionMotion.slide_bolt(bolt)
			delay = 0.18
		else:
			bolt.position.x -= 0.24
	if is_instance_valid(seal_visual):
		if animate:
			InteractionMotion.open_cover(seal_visual)
			delay = 0.73
		else:
			seal_visual.visible = false
	if is_instance_valid(door_body):
		var layer := 1 if keep_leaf_solid else 0
		if animate:
			var t := InteractionMotion.motion(door_body)
			if delay > 0:
				t.tween_interval(delay)
			t.tween_callback(door_body.set_collision_layer.bind(layer))
			if open_rotation_y != 0.0:
				t.tween_property(door_body, "rotation:y", closed_rot_y+open_rotation_y, 0.51)
			if open_offset != Vector3.ZERO:
				t.tween_property(door_body, "position", closed_pos+open_offset, 0.43)
			if keep_leaf_solid:
				t.tween_callback(set.bind("enabled", true))
		else:
			door_body.collision_layer = layer
			door_body.position = closed_pos + open_offset
			door_body.rotation.y = closed_rot_y + open_rotation_y
			enabled = keep_leaf_solid

# Test the player's capsule against the quadrant swept by a 1.42 m hinged leaf.
func _in_swing_arc(game) -> bool:
	var d: Vector3 = game.player.global_position-door_body.global_position
	var local := d.rotated(Vector3.UP, -closed_rot_y)
	return local.x > -0.34 and local.z*signf(open_rotation_y) < 0.34 and Vector2(local.x, local.z).length() < 1.76

func _toggle_leaf(game) -> void:
	is_open = not is_open
	enabled = false
	game.state.set_flag("closed_" + uid, not is_open)
	var t := InteractionMotion.motion(door_body)
	t.tween_property(door_body, "rotation:y", closed_rot_y + (open_rotation_y if is_open else 0.0), 0.51)
	t.tween_callback(set.bind("enabled", true))
	game.audio.sound("impact", -15, 0.88 if is_open else 0.73)
	game.persist()

func _behind_bolt(game) -> bool:
	return bolt_side != Vector3.ZERO and bolt_side.dot(game.player.global_position - global_position) <= 0.0

func get_prompt(game) -> String:
	if keep_leaf_solid and latch_released:
		return "合上门" if is_open else "推开门"
	if is_open:
		return ""
	if _behind_bolt(game):
		return "推门" if not game.is_dev_mode() else "反锁 · 插销在另一侧"
	if required_item != "" and game.state.inventory.has_item(required_item) and game.is_dev_mode():
		return "使用 " + game.state.inventory.display_name(required_item) + " 开启"
	return prompt_text

func interact(game) -> void:
	if not enabled:
		return
	if keep_leaf_solid and latch_released:
		if _in_swing_arc(game):
			game.hud.toast("给门让点位置。", 2.1)
			game.hud.rattle()
		else:
			_toggle_leaf(game)
		return
	if _behind_bolt(game):
		InteractionMotion.blocked(self, game)
		game.audio.sound("switch", -15, 0.72)
		game.hud.toast("从里面推不动，另一面像是别着插销。", 2.8)
		return
	var ok := true
	if required_item != "" and not game.state.inventory.has_item(required_item):
		ok = false
	if required_flag != "" and not bool(game.state.get_flag(required_flag, false)):
		ok = false
	if not ok:
		InteractionMotion.blocked(self, game)
		game.audio.sound("switch", -15, 0.72)
		game.hud.toast(locked_hint, 3.6)
		return
	if keep_leaf_solid and _in_swing_arc(game):
		game.hud.toast("往后退一点，给门让出位置。", 2.1)
		game.hud.rattle()
		return
	if consume_item and required_item != "":
		game.state.inventory.remove_item(required_item)
	elif required_item != "":
		game.state.inventory.mark_used(required_item)
	if uid != "":
		game.state.mark_door_unlocked(uid)
	if unlock_flag != "":
		game.state.set_flag(unlock_flag, true)
	_apply_open_visuals(true)
	game.audio.sound("impact", -11, 0.85)
	game.hud.toast(unlock_toast, 3.4)
	game.persist()

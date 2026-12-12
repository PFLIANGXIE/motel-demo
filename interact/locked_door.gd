extends Interactable
class_name LockedDoor

## Horizontal normal pointing towards the side with the sliding bolt.
var bolt_side := Vector3.ZERO
var keep_leaf_solid := false
var transit_door := false
var door_normal := Vector3.ZERO
var doorway_floor_pos := Vector3.ZERO
var transit_offset := 1.00
var bolt: Node3D
var required_item := ""
var required_flag := ""
var consume_item := false
var locked_hint := "锁上了。"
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
	if not transit_door and keep_leaf_solid and is_open and is_instance_valid(door_body):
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
		if transit_door:
			latch_released = true
			is_open = false
			enabled = true
			if is_instance_valid(bolt):
				bolt.position.x -= 0.24
			if is_instance_valid(seal_visual):
				seal_visual.visible = false
			if is_instance_valid(door_body):
				door_body.collision_layer = 1
				door_body.position = closed_pos
				door_body.rotation.y = closed_rot_y
			return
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

func _transit_destination(player_pos: Vector3) -> Dictionary:
	var base := doorway_floor_pos if doorway_floor_pos != Vector3.ZERO else Vector3(global_position.x, maxf(0.0, global_position.y - 1.26), global_position.z)
	var n := door_normal
	if n.length_squared() < 0.01 and is_instance_valid(door_body):
		n = Vector3(door_body.global_basis.z.x, 0.0, door_body.global_basis.z.z)
	if n.length_squared() < 0.01:
		n = Vector3.RIGHT
	n = n.normalized()
	var rel := Vector3(player_pos.x - base.x, 0.0, player_pos.z - base.z)
	var exit_dir := -n if rel.dot(n) >= 0.0 else n
	var dest := Vector3(base.x, base.y + 0.05, base.z) + exit_dir * transit_offset
	var yaw := atan2(-exit_dir.x, -exit_dir.z)
	return {"pos": dest, "yaw": yaw}

func _behind_bolt(game) -> bool:
	return bolt_side != Vector3.ZERO and bolt_side.dot(game.player.global_position - global_position) <= 0.0

func get_prompt(game) -> String:
	if transit_door:
		if latch_released:
			return "推门进入"
		if _behind_bolt(game):
			return "推门" if not game.is_dev_mode() else "反锁 · 插销在另一侧"
		if required_item != "" and game.state.inventory.has_item(required_item) and game.is_dev_mode():
			return "使用 " + game.state.inventory.display_name(required_item) + " 开启"
		return prompt_text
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
	if transit_door:
		_interact_transit(game)
		return
	if _behind_bolt(game):
		InteractionMotion.blocked(self, game)
		game.audio.sound("switch", -15, 0.72)
		game.hud.toast("无法从这一侧打开。", 2.4)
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

func _interact_transit(game) -> void:
	if latch_released:
		var dst := _transit_destination(game.player.global_position)
		game.transit_through_door(dst["pos"], float(dst["yaw"]))
		return
	if _behind_bolt(game):
		InteractionMotion.blocked(self, game)
		game.audio.sound("switch", -15, 0.72)
		game.hud.toast("无法从这一侧打开。", 2.4)
		return
	var ok := true
	if required_item != "" and not game.state.inventory.has_item(required_item):
		ok = false
	if required_flag != "" and not bool(game.state.get_flag(required_flag, false)):
		ok = false
	if not ok:
		InteractionMotion.blocked(self, game)
		game.audio.sound("switch", -15, 0.72)
		game.hud.toast(locked_hint, 3.0)
		return
	var had_lock := required_item != "" or required_flag != "" or bolt_side != Vector3.ZERO or is_instance_valid(seal_visual)
	if consume_item and required_item != "":
		game.state.inventory.remove_item(required_item)
	elif required_item != "":
		game.state.inventory.mark_used(required_item)
	if uid != "":
		game.state.mark_door_unlocked(uid)
	if unlock_flag != "":
		game.state.set_flag(unlock_flag, true)
	latch_released = true
	is_open = false
	# Door leaf stays permanently closed & solid!
	if is_instance_valid(door_body):
		door_body.collision_layer = 1
		door_body.position = closed_pos
		door_body.rotation.y = closed_rot_y
	if is_instance_valid(seal_visual):
		# Let the player watch the black-amber seal melt off the closed door, then interact to step inside.
		enabled = false
		game.audio.sound("impact", -12, 0.82)
		game.hud.toast(unlock_toast, 3.2)
		InteractionMotion.open_cover(seal_visual, func():
			enabled = true
		)
		game.persist()
		return
	var pre_delay := 0.0
	if is_instance_valid(bolt):
		InteractionMotion.slide_bolt(bolt)
		pre_delay = 0.18
	var dst := _transit_destination(game.player.global_position)
	game.transit_through_door(dst["pos"], float(dst["yaw"]), unlock_toast if had_lock else "", pre_delay)

extends Interactable
class_name LockedDoor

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

func configure_body(body: StaticBody3D, seal: Node3D = null) -> void:
	door_body = body
	seal_visual = seal
	if door_body:
		closed_pos = door_body.position
		closed_rot_y = door_body.rotation.y

func sync_state(game) -> void:
	if uid != "" and game.state.is_door_unlocked(uid):
		_apply_open_visuals()

func _apply_open_visuals() -> void:
	is_open = true
	enabled = false
	if is_instance_valid(seal_visual):
		seal_visual.visible = false
	if is_instance_valid(door_body):
		door_body.collision_layer = 0
		door_body.position = closed_pos + open_offset
		door_body.rotation.y = closed_rot_y + open_rotation_y

func get_prompt(game) -> String:
	if is_open:
		return ""
	if required_item != "" and game.state.inventory.has_item(required_item):
		var def: Dictionary = game.state.inventory.get_def(required_item)
		return "使用 " + str(def.get("name", required_item)) + " 开启"
	return prompt_text

func interact(game) -> void:
	if is_open:
		return
	var ok := true
	if required_item != "" and not game.state.inventory.has_item(required_item):
		ok = false
	if required_flag != "" and not bool(game.state.get_flag(required_flag, false)):
		ok = false
	if not ok:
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
	_apply_open_visuals()
	game.audio.sound("impact", -11, 0.85)
	game.hud.toast(unlock_toast, 3.4)
	game.persist()

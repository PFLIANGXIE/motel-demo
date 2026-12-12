extends Interactable
class_name Mechanism

signal activated(game)

var flag_key := ""
var one_shot := true
var required_item := ""
var required_flag := ""
var locked_hint := "缺少必要的工具或部件。"
var flag_locked_hint := ""
var active_prompt := "操作机关"
var done_prompt := "已启用"
var activate_toast := "机关已启动。"
var indicator_mesh: MeshInstance3D = null
var active_material: Material = null
var inactive_material: Material = null

func sync_state(game) -> void:
	var active := flag_key != "" and bool(game.state.get_flag(flag_key, false))
	_update_indicator(active)
	if active and one_shot:
		enabled = false

func _update_indicator(active: bool, animate := false) -> void:
	if is_instance_valid(indicator_mesh):
		InteractionMotion.switch_lever(indicator_mesh, active, animate)
		if active and active_material:
			indicator_mesh.material_override = active_material
		elif not active and inactive_material:
			indicator_mesh.material_override = inactive_material

func get_prompt(game) -> String:
	var active := flag_key != "" and bool(game.state.get_flag(flag_key, false))
	if active and one_shot:
		return done_prompt
	return active_prompt

func interact(game) -> void:
	if not enabled:
		return
	var missing_flag: bool = required_flag != "" and not bool(game.state.get_flag(required_flag, false))
	var missing_item: bool = required_item != "" and not bool(game.state.inventory.has_item(required_item))
	if missing_flag or missing_item:
		InteractionMotion.blocked(self, game)
		game.audio.sound("switch", -15, 0.72)
		var msg := flag_locked_hint if (missing_flag and flag_locked_hint != "") else locked_hint
		game.hud.toast(msg, 3.0)
		return
	var next_val := true
	if not one_shot and flag_key != "":
		next_val = not bool(game.state.get_flag(flag_key, false))
	if flag_key != "":
		game.state.set_flag(flag_key, next_val)
	_update_indicator(next_val, true)
	if one_shot:
		enabled = false
	game.audio.sound("switch", -12)
	if activate_toast != "":
		game.hud.toast(activate_toast, 3.4)
	activated.emit(game)
	game.persist()

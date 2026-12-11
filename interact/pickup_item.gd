extends Interactable
class_name PickupItem

var item_id := ""
var auto_equip := false
var toast_override := ""
var set_flag_on_pickup := ""

func sync_state(game) -> void:
	if uid != "" and game.state.is_picked(uid):
		enabled = false
		visible = false

func get_prompt(game) -> String:
	if prompt_text != "" and prompt_text != "检查":
		return prompt_text
	var def: Dictionary = game.state.inventory.get_def(item_id)
	return "拾取 " + str(def.get("name", item_id))

func interact(game) -> void:
	if not enabled:
		return
	var def: Dictionary = game.state.inventory.get_def(item_id)
	game.state.inventory.add_item(item_id)
	if uid != "":
		game.state.mark_picked(uid)
	if set_flag_on_pickup != "":
		game.state.set_flag(set_flag_on_pickup, true)
	enabled = false
	visible = false
	if auto_equip and bool(def.get("equippable", false)):
		game.player.equip(str(def.get("hand_id", "crowbar")), true)
	else:
		game.audio.sound("equip", -14)
	var msg := toast_override if toast_override != "" else ("已获得：" + str(def.get("name", item_id)))
	game.hud.toast(msg, 3.2)
	game.persist()

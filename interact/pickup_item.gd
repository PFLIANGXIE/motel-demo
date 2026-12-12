extends Interactable
class_name PickupItem

var item_id := ""
var amount := 1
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
	var inv = game.state.inventory
	return "拾起 " + inv.display_name(item_id) + (" ×%d" % amount if amount > 1 else "")

func interact(game) -> void:
	if not enabled:
		return
	var inv = game.state.inventory
	var def: Dictionary = inv.get_def(item_id)
	inv.add_item(item_id, amount)
	var slot: int = inv.last_bound_slot
	if uid != "":
		game.state.mark_picked(uid)
	if set_flag_on_pickup != "":
		game.state.set_flag(set_flag_on_pickup, true)
	enabled = false
	InteractionMotion.lift(self, game.player.camera)
	if auto_equip and str(def.get("hand_id", "")) != "":
		game.equip_hand(str(def.get("hand_id", "")))
	else:
		game.audio.sound("equip", -14)
	var label: String = inv.display_name(item_id)
	var msg := ""
	if game.is_dev_mode():
		msg = toast_override if toast_override != "" else ("已获得：" + label + (" ×%d" % amount if amount > 1 else ""))
		var tab_name: String = InventorySystem.TAB_NAMES.get(inv.tab_of(item_id), "")
		if slot >= 0:
			msg += "  ·  已放入快捷栏 [%d]" % (slot + 1)
		elif tab_name != "":
			msg += "  ·  收入携行箱〔%s〕" % tab_name
	else:
		msg = toast_override if toast_override != "" else ("拿起了%s。" % label)
	game.hud.toast(msg, 3.0 if game.is_dev_mode() else 2.2)
	game.hud.notify_item(item_id)
	game.persist()

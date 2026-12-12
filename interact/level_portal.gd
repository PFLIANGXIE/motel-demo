extends Interactable
class_name LevelPortal

var target_level := ""
var target_spawn := "default"
var travel_toast := ""
var required_flag := ""
var required_item := ""
var locked_hint := "通道尚未打通。"
var item_locked_hint := ""
var is_tram_station := false
var station_id := ""
var unlock_flag_on_use := ""
var barrier: Node3D

func get_prompt(game) -> String:
	if not game.is_dev_mode():
		return prompt_text
	if is_tram_station:
		if required_flag != "" and not bool(game.state.get_flag(required_flag, false)):
			return prompt_text + "（未通电）"
		return prompt_text
	if required_flag != "" and not game.state.get_flag(required_flag):
		return prompt_text + "（断电）"
	if required_item != "" and game.state.inventory.has_item(required_item) and (uid == "" or not game.state.is_door_unlocked(uid)):
		return "使用 " + game.state.inventory.display_name(required_item) + " 通行"
	return prompt_text

func interact(game) -> void:
	if game.mode != "play":
		return
	if required_flag != "" and not bool(game.state.get_flag(required_flag, false)):
		InteractionMotion.blocked(self, game)
		game.audio.sound("switch", -15, 0.72)
		game.hud.toast(locked_hint, 3.4)
		return
	var unlocked: bool = uid != "" and game.state.is_door_unlocked(uid)
	if required_item != "" and not unlocked:
		if not game.state.inventory.has_item(required_item):
			InteractionMotion.blocked(self, game)
			game.audio.sound("switch", -15, 0.72)
			game.hud.toast(item_locked_hint if item_locked_hint != "" else locked_hint, 3.2)
			return
		if uid != "":
			game.state.mark_door_unlocked(uid)
		game.state.inventory.mark_used(required_item)
		if unlock_flag_on_use != "":
			game.state.set_flag(unlock_flag_on_use, true)
	if is_tram_station:
		if station_id != "":
			game.state.unlock_station(station_id)
		game.open_tram_menu()
		return
	if is_instance_valid(barrier):
		InteractionMotion.motion(barrier).tween_property(barrier, "rotation:z", 1.29, 0.72)
	game.travel_to_level(target_level, target_spawn, travel_toast, 0.62 if barrier else 0.0)

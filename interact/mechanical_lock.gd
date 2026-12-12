extends Mechanism
class_name MechanicalLock
## Reusable four-wheel lock. Only the scene owns the solution and the release signal.
var combination := ""
var title := ""
var inscription := ""
var mask_item := ""

func interact(game) -> void:
	if not enabled:
		return
	if mask_item != "" and not game.state.inventory.examined.get(mask_item, false):
		InteractionMotion.blocked(self, game)
		game.hud.toast(locked_hint, 4.8)
		game.audio.sound("switch", -16, 0.6)
		return
	game.active_lock = self
	game.set_mode("lock")

func try_code(game, digits: String) -> bool:
	if not enabled or game.active_lock != self or digits.length() != 4 or digits != combination:
		return false
	game.set_mode("play")
	super.interact(game)
	return true

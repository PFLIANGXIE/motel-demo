extends StaticBody3D
class_name PryTarget
## Forward a physical crowbar hit to the same one-shot action used by E.
var mechanism: Mechanism

func on_crowbar_strike(game) -> void:
	if is_instance_valid(mechanism) and mechanism.enabled and game.player.status == "crowbar":
		mechanism.interact(game)

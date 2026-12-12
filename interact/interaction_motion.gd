extends RefCounted
class_name InteractionMotion
## Only animate the live event. Saved flags always reconstruct the stable end pose.
## Bind each tween to the moving object, so unloading a level cancels it.

static func motion(node: Node) -> Tween:
	return node.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

static func blocked(node: Interactable, game) -> void:
	game.hud.rattle()
	if node is LockedDoor and node.door_body and not node.is_open:
		var body: StaticBody3D = node.door_body
		if body.has_meta("rattling"):
			return
		body.set_meta("rattling", true)
		var t := motion(body)
		for offset: float in [0.028, -0.012, 0.016, 0.0]:
			t.tween_property(body, "rotation:y", node.closed_rot_y+offset, 0.055)
		t.tween_callback(body.remove_meta.bind("rattling"))

static func lift(item: Node3D, camera: Camera3D) -> void:
	var start := item.global_position
	var toward := (camera.global_position-start).normalized()
	var t := motion(item)
	t.tween_property(item, "global_position", start+Vector3.UP*0.12+toward*0.06, 0.12)
	t.parallel().tween_property(item, "rotation:z", item.rotation.z-0.13, 0.13)
	t.tween_property(item, "global_position", start.lerp(camera.global_position, 0.46)-Vector3.UP*0.07, 0.21)
	t.parallel().tween_property(item, "scale", Vector3.ONE*0.04, 0.21).set_ease(Tween.EASE_IN)
	t.tween_callback(item.hide)

static func open_cover(cover: Node3D, then: Callable = Callable()) -> void:
	var t := motion(cover)
	match str(cover.get_meta("motion", "")):
		"lid":
			t.tween_property(cover, "rotation:x", -0.13, 0.1)
			t.tween_property(cover, "rotation:x", -0.04, 0.065)
			t.tween_property(cover, "rotation:x", -1.49, 0.31)
		"melt":
			var p := cover.position
			t.tween_property(cover, "scale:y", 0.012, 0.72).set_ease(Tween.EASE_IN)
			t.parallel().tween_property(cover, "position:y", p.y-1.156, 0.72).set_ease(Tween.EASE_IN)
		"grate":
			var links := cover.get_node("Links") as Node3D
			t.tween_property(links, "position:y", -0.83, 0.29).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_callback(links.hide)
			t.tween_property(cover, "rotation:y", 0.0, 0.44)
		_:
			t.tween_property(cover, "position:z", cover.position.z-0.17, 0.14)
			t.parallel().tween_property(cover, "rotation:x", -0.44, 0.14)
			t.tween_property(cover, "position:y", cover.position.y-1.18, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.parallel().tween_property(cover, "rotation:x", -1.52, 0.32)
	t.tween_callback(cover.hide)
	if then.is_valid():
		t.tween_callback(then)

static func switch_lever(indicator: MeshInstance3D, active: bool, animate: bool) -> void:
	if not indicator.has_meta("lever"):
		return
	var lever: Node3D = indicator.get_meta("lever")
	var angle := 2.58 if active else 0.0
	if animate:
		var t := motion(lever)
		t.tween_property(lever, "rotation:x", angle, 0.31)
	else:
		lever.rotation.x = angle

static func slide_bolt(bolt: Node3D) -> void:
	motion(bolt).tween_property(bolt, "position:x", bolt.position.x-0.24, 0.18)

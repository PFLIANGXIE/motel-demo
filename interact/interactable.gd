extends Node3D
class_name Interactable

var uid := ""
var prompt_text := "检查"
var reach := 2.85
var focus_offset := Vector3.ZERO
var enabled := true

func bind_to(level: BaseLevel) -> void:
	level.register_interactable(self)

func get_focus_point() -> Vector3:
	return global_position + focus_offset

func is_interactable(_game) -> bool:
	return enabled and visible

func get_prompt(_game) -> String:
	return prompt_text

func interact(_game) -> void:
	pass

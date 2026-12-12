extends Button
class_name BackpackSlot
## Reusable drag-and-drop pixel slot for the simplified 2-page backpack & 5-slot hotbar.
## Supports:
## - Dragging any physical item or paper document onto hotbar slots 1-5
## - Dragging compatible puzzle items onto each other to combine directly
## - Dragging between hotbar slots to swap, or dragging back to grid / right-click to unbind

var slot_kind := "grid" # "grid", "doc", or "hotbar"
var tab_id := ""
var slot_index := 0
var item_id := ""
var icon_tex: Texture2D = null
var on_drop_cb: Callable
var on_right_click_cb: Callable

func _get_drag_data(_at_position: Vector2) -> Variant:
	if item_id == "":
		return null
	if get_viewport() != null and get_viewport().gui_is_dragging():
		var preview_root := Control.new()
		preview_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", PixelTheme.frame("slot_on_glass", Vector2(2, 2)))
		card.custom_minimum_size = Vector2(38, 38)
		card.scale = Vector2(2.0, 2.0)
		card.position = Vector2(-38, -38)
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if icon_tex != null:
			card.add_child(PixelTheme.icon_rect(icon_tex, Vector2(32, 32)))
		preview_root.add_child(card)
		set_drag_preview(preview_root)
	return {
		"kind": slot_kind,
		"tab": tab_id,
		"idx": slot_index,
		"id": item_id,
	}

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if not (data is Dictionary):
		return false
	var src_kind := str(data.get("kind", ""))
	var src_id := str(data.get("id", ""))
	if src_id == "":
		return false
	if slot_kind == "hotbar":
		return src_kind in ["grid", "doc", "hotbar"]
	if slot_kind in ["grid", "doc"]:
		if src_kind == "hotbar":
			return true
		if slot_kind == "grid" and src_kind == "grid" and item_id != "" and item_id != src_id:
			return true
	return false

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if data is Dictionary and on_drop_cb.is_valid():
		on_drop_cb.call(data, self)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		if item_id != "" and on_right_click_cb.is_valid():
			on_right_click_cb.call(self)
			accept_event()

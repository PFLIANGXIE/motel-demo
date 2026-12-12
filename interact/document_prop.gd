extends Interactable
class_name DocumentProp

var doc_id := ""
var doc_title := ""
var doc_meta := ""
var doc_body := ""
var paper_style := "stained"
var set_flag_on_read := ""
var fixed_fixture := false

func interact(game) -> void:
	if not fixed_fixture and not has_meta("reading"):
		set_meta("reading", true)
		var t := InteractionMotion.motion(self)
		var rest := position
		var angle := rotation.x
		t.tween_property(self, "position", rest + Vector3.UP*0.07, 0.18)
		t.parallel().tween_property(self, "rotation:x", angle+0.09, 0.18)
		t.tween_property(self, "rotation:x", angle, 0.22)
		t.parallel().tween_property(self, "position", rest, 0.22)
		t.tween_callback(remove_meta.bind("reading"))
	game.state.collect_document(doc_id, doc_title, doc_meta, doc_body, paper_style)
	if set_flag_on_read != "":
		game.state.set_flag(set_flag_on_read, true)
	game.audio.sound("equip", -16, 1.15)
	game.persist()
	game.open_document(doc_id, true)

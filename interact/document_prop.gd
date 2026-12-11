extends Interactable
class_name DocumentProp

var doc_id := ""
var doc_title := ""
var doc_meta := ""
var doc_body := ""
var set_flag_on_read := ""

func interact(game) -> void:
	game.state.collect_document(doc_id, doc_title, doc_meta, doc_body)
	if set_flag_on_read != "":
		game.state.set_flag(set_flag_on_read, true)
	game.audio.sound("equip", -16, 1.15)
	game.persist()
	game.open_document(doc_id)

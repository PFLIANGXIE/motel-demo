extends Interactable
class_name DocumentProp

var doc_id := ""
var doc_title := ""
var doc_meta := ""
var doc_body := ""
var paper_style := "stained"
var set_flag_on_read := ""
var fixed_fixture := false

func sync_state(game) -> void:
	if fixed_fixture:
		return
	var collected: bool = (doc_id != "" and bool(game.state.documents.has(doc_id))) or (uid != "" and bool(game.state.is_picked(uid)))
	if collected:
		enabled = false
		visible = false

func interact(game) -> void:
	if not enabled:
		return
	game.state.collect_document(doc_id, doc_title, doc_meta, doc_body, paper_style)
	if set_flag_on_read != "":
		game.state.set_flag(set_flag_on_read, true)
	if not fixed_fixture:
		enabled = false
		visible = false
		if uid != "":
			game.state.mark_picked(uid)
	game.audio.sound("equip", -16, 1.15)
	game.persist()
	game.open_document(doc_id, true)

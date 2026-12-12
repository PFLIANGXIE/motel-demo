extends RefCounted
class_name InventorySystem
## Categorised backpack + 5-slot quickbar with epistemic (appearance-first) naming.
## Tabs: tools / puzzle / keys / notes / supplies / evidence.
## Supports sparse per-tab grid slots so players can freely drag-rearrange items.

signal changed

const HOTBAR_SIZE := 5
const GRID_MIN_SLOTS := 16
const TABS := ["tools", "puzzle", "keys", "notes", "supplies", "evidence"]
const TAB_NAMES := {
	"tools": "工具",
	"puzzle": "解谜",
	"keys": "钥匙",
	"notes": "纸条",
	"supplies": "补给",
	"evidence": "证物",
}
const TAB_CODES := {
	"tools": "TOOLS",
	"puzzle": "PUZZLE",
	"keys": "KEYS",
	"notes": "NOTES",
	"supplies": "SUPPLY",
	"evidence": "EVIDENCE",
}

static func note_item_id(doc_id: String) -> String:
	return "note_" + doc_id

## Sensory-first item catalog: describe physical appearance, weight, markings & smell.
## Items with `unknown_name` display their physical appearance until examined.
const CATALOG := {
	# ---------------- TOOLS ----------------
	"flashlight": {
		"name": "铝壳旧手电",
		"tab": "tools",
		"icon": "flashlight",
		"desc": "掉漆的铝壳手电，镜片裂了一道细纹，开灯时光圈边缘泛黄。电池撑不了太久。",
		"back": "握把底端刻着磨浅的钢印：「AMBERFALL MAINT. #07」。",
		"source": "随身携带",
	},
	"crowbar": {
		"name": "锻钢撬棍",
		"tab": "tools",
		"icon": "crowbar",
		"desc": "六角截面的沉重铁撬棍，柄身缠着磨亮的皮带，弯钩边沾着干硬的黑褐色残渍。",
		"back": "鹅颈弯钩内侧嵌着一圈暗金色硬胶，像是反复撬动同一种东西留下的。",
		"source": "接待处墙边",
		"hand_id": "crowbar",
		"quick": true,
	},
	"bolt_cutters": {
		"name": "重型断线钳",
		"tab": "tools",
		"icon": "cutters",
		"desc": "沉甸甸的长柄铁钳，双柄缠着厚红绝缘胶布，钳口咬痕累累，刃口还算锋利。",
		"back": "红胶布上留着黑笔字迹：「只剪外面的锁」。",
		"source": "暗房工作台",
		"quick": true,
	},
	"amber_solvent": {
		"name": "铁皮溶剂罐",
		"tab": "tools",
		"icon": "canister",
		"desc": "摇起来沉甸甸的蓝灰铁皮罐，铜喷嘴渗出刺鼻的松节油和热胶气味，罐身印着腐蚀警示标。",
		"back": "罐底印着发糊的小字：「黑琥珀软化溶剂 · 严禁用于封存体」。有人用指甲刮掉了「严禁」二字。",
		"source": "地下矿道木箱",
		"quick": true,
	},
	# ---------------- PUZZLE ----------------
	"laundry_token": {
		"name": "带孔黄铜币",
		"tab": "puzzle",
		"icon": "laundry_token",
		"desc": "一枚磨得发亮的厚黄铜圆片，边缘滚着防滑细纹，指腹摸上去有股干洗衣粉的涩味。",
		"back": "背面冲压着三道细槽和一行小字：「PALE PINE · LAUNDRY」。",
		"source": "101 室圆桌",
	},
	"main_fuse": {
		"name": "白瓷管熔断器",
		"tab": "puzzle",
		"icon": "main_fuse",
		"desc": "一截沉甸甸的白色釉瓷管，两端包着黄铜帽，沾着木屑，隔着检视孔能看见粗铜丝完好无损。",
		"back": "瓷管侧身印着蓝字规格：「30A / 240V · GATE-01」。",
		"source": "便利店木箱",
	},
	"photo_left": {
		"name": "撕裂的相纸（左）",
		"tab": "puzzle",
		"icon": "photo_l",
		"desc": "扯断的半张黑白老照片，撕口毛糙。前排挤着几张被闪光灯打白、角度雷同的笑脸。",
		"back": "背面是蓝墨水手写字的左半截：「十点四十二分，钟停了……」",
		"source": "102 室木箱",
	},
	"photo_right": {
		"name": "撕裂的相纸（右）",
		"tab": "puzzle",
		"icon": "photo_r",
		"desc": "扯断的另一半黑白老照片。最右侧站着一个模糊的背影，肩头别着金属编号牌。",
		"back": "背面是蓝墨水手写字的右半截：「……所有人都在笑。除了 204。」",
		"source": "103 室桌面",
	},
	"festival_photo": {
		"name": "拼合的黑白合影",
		"tab": "puzzle",
		"icon": "photo",
		"desc": "两半撕口严丝合缝。众人挤在旅馆前院霓虹灯下仰头微笑——二楼最右那扇暗窗后，有一双贴在玻璃上的手掌。",
		"back": "背面连成了一行完整的蓝墨水字迹：\n「十点四十二分，钟停了，所有人都在笑。除了 204。」\n角落里盖着一枚褪色红章：「品相合格 / 留存」。",
		"examine_doc": "festival_photo_back",
		"examine_doc_title": "合影背面字迹",
		"source": "撕裂相纸拼合",
	},
	# ---------------- KEYS ----------------
	"room_101_key": {
		"name": "绿牌铜钥匙",
		"tab": "keys",
		"icon": "key_green",
		"desc": "一把氧化发暗的黄铜钥匙，铜环挂着褪色菱形绿塑料牌，正中压印着「101」。",
		"back": "塑料牌背面贴着一块发黄胶布，写着极小的字：「自愿 · 勿扰」。",
		"source": "接待台旁",
	},
	"boiler_key": {
		"name": "潮湿的铁钥匙",
		"tab": "keys",
		"icon": "key_iron",
		"desc": "从洗衣机滚筒里滚出来的沉重旧铁钥匙，齿槽里还沾着潮湿棉絮，柄身打着「B1」钢印。",
		"back": "钥匙孔里还缠着半截被搅断的工服系绳。",
		"source": "三号洗衣机",
	},
	"motel_gate_key": {
		"name": "红牌铜钥匙",
		"tab": "keys",
		"icon": "key_red",
		"desc": "挂着暗红漆面铁牌的黄铜钥匙，铁牌中央深深刻着「GATE-01」。",
		"back": "铁牌背面划着四个粗糙刻字：「只进不出」。",
		"source": "绿铁保险柜",
	},
	"director_seal": {
		"name": "沉重的铁铜印",
		"unknown_name": "黑珀铁印",
		"tab": "keys",
		"icon": "seal",
		"desc": "铸铁底座上嵌着一块暗金硬胶的沉重方印，印面阳刻着矿务徽记。",
		"source": "行政室",
	},
	"darkroom_key": {
		"name": "生锈小铜钥",
		"tab": "keys",
		"icon": "key",
		"desc": "氧化泛绿的小号黄铜钥匙，柄身刻着照相馆编号。",
		"source": "暗格",
	},
	"shutdown_key": {
		"name": "双齿工业钥",
		"tab": "keys",
		"icon": "key",
		"desc": "沉重的双齿钢制开关钥匙，柄端涂着褪色黑黄警示纹。",
		"source": "密室",
	},
	# ---------------- SUPPLIES ----------------
	"dry_battery": {
		"name": "旧干电池",
		"tab": "supplies",
		"icon": "battery",
		"desc": "红银铁壳的老式大号锌锰电池，外皮印着「黑珀五金」，拿在手里沉甸甸的。",
		"back": "底部钢印的保质期是「1988.10」。",
		"source": "随处拾得",
		"stack": true,
		"quick": true,
		"use": "battery",
	},
	# ---------------- EVIDENCE ----------------
	"oath_tape": {
		"unknown_name": "发沉的卡式磁带",
		"name": "204 室的录音带",
		"tab": "evidence",
		"icon": "cassette",
		"desc": "外壳发黏的黑色卡式磁带，两个线轴缠得满满当当，侧面贴着一条手写白胶布。",
		"back": "【磁带录音】\n女声：等明早孩子们吃过早饭，再告诉他们矿关了。你答应过我的。\n男声（你的声音）：维护员 07。清醒者一名。封门。\n拍门声：可是你答应过，明天会来的。",
		"examine_doc": "oath_transcript",
		"examine_doc_title": "卡式磁带内容",
		"source": "204 室桌面",
		"truth_evidence": true,
	},
	"strike_list": {
		"unknown_name": "捆扎的退件信封",
		"name": "被截留的信件与名单",
		"tab": "evidence",
		"icon": "letters",
		"desc": "一厚叠用麻绳死死捆住的未寄出信件，每只信封正面都盖着暗红油墨章。",
		"source": "退件金库",
		"truth_evidence": true,
	},
	"old_watch": {
		"unknown_name": "停摆的旧怀表",
		"name": "刻着编号的旧怀表",
		"tab": "evidence",
		"icon": "watch",
		"desc": "黄铜表壳微微发凉，指针停在十点四十二分，玻璃内侧凝着一滴暗褐色的胶。",
		"back": "掀开表盖，内侧刻着你的编号：「#07」。",
		"source": "深井底槽",
		"truth_evidence": true,
	},
}

const RECIPES := [
	{
		"a": "photo_left",
		"b": "photo_right",
		"result": "festival_photo",
		"msg": "两半撕口严丝合缝地拼在了一起。",
	},
]

var items: Array[String] = []
var counts: Dictionary = {}
var hotbar: Array[String] = ["", "", "", "", ""]
var tab_grids: Dictionary = {}
var selected_slot := -1
var used_keys: Dictionary = {}
var examined: Dictionary = {}
var custom_defs: Dictionary = {}
var last_bound_slot := -1

func reset() -> void:
	items.clear()
	counts.clear()
	used_keys.clear()
	examined.clear()
	tab_grids.clear()
	hotbar = ["", "", "", "", ""]
	selected_slot = -1
	last_bound_slot = -1
	changed.emit()

func _ensure_grid(tab: String, min_slots := GRID_MIN_SLOTS) -> Array:
	if not tab_grids.has(tab):
		tab_grids[tab] = []
	var arr: Array = tab_grids[tab]
	var target := maxi(min_slots, ((arr.size() + 3) / 4) * 4)
	while arr.size() < target:
		arr.append("")
	return arr

func grid_slots_for(tab: String) -> Array[String]:
	var raw := _ensure_grid(tab)
	var valid_set := items_in_tab(tab)
	# Remove stale entries not belonging to this tab or removed from inventory.
	for i in raw.size():
		var v := str(raw[i])
		if v != "" and not valid_set.has(v):
			raw[i] = ""
	# Place any item in this tab missing from the sparse grid into the first open cell.
	for id in valid_set:
		if not raw.has(id):
			var free := raw.find("")
			if free < 0:
				free = raw.size()
				for _k in 4:
					raw.append("")
			raw[free] = id
	var out: Array[String] = []
	for entry in raw:
		out.append(str(entry))
	return out

func move_grid_item(tab: String, from_idx: int, to_idx: int) -> String:
	var slots := grid_slots_for(tab)
	if from_idx < 0 or to_idx < 0 or from_idx >= slots.size() or to_idx >= slots.size() or from_idx == to_idx:
		return "noop"
	var src_id: String = slots[from_idx]
	var dst_id: String = slots[to_idx]
	if src_id == "":
		return "noop"
	if dst_id != "" and not find_recipe(src_id, dst_id).is_empty():
		return "combine:" + dst_id
	var raw: Array = tab_grids[tab]
	raw[to_idx] = src_id
	raw[from_idx] = dst_id
	changed.emit()
	return "moved"

func swap_hotbar(slot_a: int, slot_b: int) -> void:
	if slot_a < 0 or slot_a >= HOTBAR_SIZE or slot_b < 0 or slot_b >= HOTBAR_SIZE or slot_a == slot_b:
		return
	var tmp: String = hotbar[slot_a]
	hotbar[slot_a] = hotbar[slot_b]
	hotbar[slot_b] = tmp
	if selected_slot == slot_a:
		selected_slot = slot_b
	elif selected_slot == slot_b:
		selected_slot = slot_a
	changed.emit()

func unbind_hotbar_slot(slot: int) -> void:
	if slot < 0 or slot >= HOTBAR_SIZE:
		return
	if hotbar[slot] != "":
		hotbar[slot] = ""
		if selected_slot == slot:
			selected_slot = -1
		changed.emit()

func register_item(id: String, definition: Dictionary) -> void:
	custom_defs[id] = definition

func get_def(id: String) -> Dictionary:
	if custom_defs.has(id):
		return custom_defs[id]
	return CATALOG.get(id, {"name": id, "tab": "puzzle", "icon": "unknown", "desc": ""})

func display_name(id: String) -> String:
	var def := get_def(id)
	if def.has("unknown_name") and not bool(examined.get(id, false)):
		return str(def["unknown_name"])
	return str(def.get("name", id))

func tab_of(id: String) -> String:
	return str(get_def(id).get("tab", "puzzle"))

func has_item(id: String) -> bool:
	return items.has(id)

func count_of(id: String) -> int:
	if not items.has(id):
		return 0
	return int(counts.get(id, 1))

func add_item(id: String, amount := 1) -> bool:
	last_bound_slot = -1
	var def := get_def(id)
	if items.has(id):
		if bool(def.get("stack", false)):
			counts[id] = count_of(id) + amount
			changed.emit()
			return true
		return false
	items.append(id)
	counts[id] = maxi(1, amount)
	var tab := tab_of(id)
	var raw := _ensure_grid(tab)
	if not raw.has(id):
		var free_cell := raw.find("")
		if free_cell < 0:
			free_cell = raw.size()
			for _k in 4:
				raw.append("")
		raw[free_cell] = id
	if bool(def.get("quick", false)) and not hotbar.has(id):
		var free := hotbar.find("")
		if free >= 0:
			hotbar[free] = id
			last_bound_slot = free
	changed.emit()
	return true

func remove_item(id: String, amount := 1) -> bool:
	var idx := items.find(id)
	if idx < 0:
		return false
	var left := count_of(id) - amount
	if bool(get_def(id).get("stack", false)) and left > 0:
		counts[id] = left
	else:
		items.remove_at(idx)
		counts.erase(id)
		var tab := tab_of(id)
		if tab_grids.has(tab):
			var raw: Array = tab_grids[tab]
			var cell := raw.find(id)
			if cell >= 0:
				raw[cell] = ""
		var slot := hotbar.find(id)
		if slot >= 0:
			hotbar[slot] = ""
			if selected_slot == slot:
				selected_slot = -1
	changed.emit()
	return true

func items_in_tab(tab: String) -> Array[String]:
	var out: Array[String] = []
	for id in items:
		if tab_of(id) == tab:
			out.append(id)
	return out

const GEAR_SORT_ORDER := [
	"flashlight", "crowbar", "bolt_cutters", "amber_solvent",
	"room_101_key", "boiler_key", "motel_gate_key", "director_seal", "darkroom_key", "shutdown_key",
	"laundry_token", "main_fuse", "photo_left", "photo_right", "festival_photo",
	"dry_battery",
	"oath_tape", "strike_list", "old_watch",
]

func _gear_rank(id: String) -> int:
	var tab := tab_of(id)
	if tab == "keys" and is_used(id):
		return 5
	match tab:
		"tools": return 0
		"keys": return 1
		"puzzle": return 2
		"supplies": return 3
		"evidence": return 4
		_: return 6

## Returns all non-note physical items combined into one cleanly auto-sorted list:
## tools -> active keys -> puzzle -> supplies -> evidence -> used keys.
func sorted_gear_items() -> Array[String]:
	var out: Array[String] = []
	for id in items:
		if tab_of(id) != "notes":
			out.append(id)
	out.sort_custom(func(a: String, b: String) -> bool:
		var ra := _gear_rank(a)
		var rb := _gear_rank(b)
		if ra != rb:
			return ra < rb
		var ia := GEAR_SORT_ORDER.find(a)
		var ib := GEAR_SORT_ORDER.find(b)
		if ia >= 0 and ib >= 0:
			return ia < ib
		if ia >= 0:
			return true
		if ib >= 0:
			return false
		return a < b
	)
	return out

func bind_hotbar(slot: int, id: String) -> void:
	if slot < 0 or slot >= HOTBAR_SIZE or not items.has(id):
		return
	var prev := hotbar.find(id)
	if prev >= 0:
		hotbar[prev] = hotbar[slot] if prev != slot else ""
		if prev == slot:
			changed.emit()
			return
	hotbar[slot] = id
	changed.emit()

func unbind_hotbar(id: String) -> void:
	var slot := hotbar.find(id)
	if slot >= 0:
		hotbar[slot] = ""
		if selected_slot == slot:
			selected_slot = -1
		changed.emit()

func mark_used(id: String) -> void:
	if items.has(id) and tab_of(id) == "keys":
		used_keys[id] = true
		changed.emit()

func is_used(id: String) -> bool:
	return bool(used_keys.get(id, false))

func find_recipe(a: String, b: String) -> Dictionary:
	for r in RECIPES:
		if (r["a"] == a and r["b"] == b) or (r["a"] == b and r["b"] == a):
			return r
	return {}

func combine(a: String, b: String) -> Dictionary:
	if a == b or not items.has(a) or not items.has(b):
		return {}
	var r := find_recipe(a, b)
	if r.is_empty():
		return {}
	remove_item(a)
	remove_item(b)
	add_item(str(r["result"]))
	return r

func count_truth_evidence() -> int:
	var n := 0
	for id in items:
		if bool(get_def(id).get("truth_evidence", false)):
			n += 1
	return n

func serialize() -> Dictionary:
	return {
		"items": items.duplicate(),
		"counts": counts.duplicate(),
		"hotbar": hotbar.duplicate(),
		"tab_grids": tab_grids.duplicate(true),
		"selected": selected_slot,
		"used": used_keys.duplicate(),
		"examined": examined.duplicate(),
	}

func deserialize(data: Variant) -> void:
	reset()
	if data is Array:
		for entry in data:
			if entry is String:
				add_item(entry)
	elif data is Dictionary:
		for entry in data.get("items", []):
			if entry is String and not items.has(entry):
				items.append(entry)
		for k in data.get("counts", {}):
			counts[str(k)] = int(data["counts"][k])
		var grids_in = data.get("tab_grids", {})
		if grids_in is Dictionary:
			for tk in grids_in:
				var arr_out: Array = []
				for cell in grids_in[tk]:
					var s := str(cell)
					arr_out.append(s if items.has(s) else "")
				tab_grids[str(tk)] = arr_out
		var hb: Array = data.get("hotbar", [])
		for i in HOTBAR_SIZE:
			var v := str(hb[i]) if i < hb.size() else ""
			hotbar[i] = v if items.has(v) else ""
		selected_slot = int(data.get("selected", -1))
		used_keys = (data.get("used", {}) as Dictionary).duplicate()
		examined = (data.get("examined", {}) as Dictionary).duplicate()
	changed.emit()

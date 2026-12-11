extends RefCounted
class_name InventorySystem

signal changed

const CATALOG := {
	"crowbar": {
		"name": "工业撬棍",
		"category": "工具",
		"desc": "沉重的六角钢撬棍，沾着干涸的暗褐色松脂。可撬开钉死的木箱，也能击退暗处失控的半固化次品。",
		"equippable": true,
		"hand_id": "crowbar",
		"consumable": false,
	},
	"bolt_cutters": {
		"name": "矿区液压钳",
		"category": "工具",
		"desc": "重型断线钳，用于剪断矿井外围生锈的铁链与地下储油井铁栅。",
		"equippable": false,
		"hand_id": "",
		"consumable": false,
	},
	"amber_solvent": {
		"name": "工业热融溶剂",
		"category": "工具",
		"desc": "第三号洗煤厂配制的强溶剂，能软化并融开厚重的黑琥珀封层。散发刺鼻的松节油与金属味。",
		"equippable": false,
		"hand_id": "",
		"consumable": false,
	},
	"room_101_key": {
		"name": "101 室黄铜房卡钥匙",
		"category": "钥匙",
		"desc": "挂着褪色菱形绿塑料牌的旧铜钥匙，标号「101」。",
		"equippable": false,
		"hand_id": "",
		"consumable": false,
	},
	"motel_gate_key": {
		"name": "苍白松道闸钥匙",
		"category": "钥匙",
		"desc": "挂着黄铜铭牌「GATE-01」的旧钥匙，用于打开汽车旅馆通往锈铁老街的公路道闸。",
		"equippable": false,
		"hand_id": "",
		"consumable": false,
	},
	"director_seal": {
		"name": "矿务总监印章",
		"category": "钥匙",
		"desc": "铸铁与黑琥珀嵌制的重印，可开启邮局地下被封存的退件金库。",
		"equippable": false,
		"hand_id": "",
		"consumable": false,
	},
	"darkroom_key": {
		"name": "暗室铜钥",
		"category": "钥匙",
		"desc": "氧化发绿的小铜钥，刻着照相馆编号，用于打开暗房深处的废片暗柜。",
		"equippable": false,
		"hand_id": "",
		"consumable": false,
	},
	"shutdown_key": {
		"name": "总控停机钥",
		"category": "钥匙",
		"desc": "双齿工业停机钥匙，能够强行开启深井 0 号冷却槽的锁定舱盖。",
		"equippable": false,
		"hand_id": "",
		"consumable": false,
	},
	"oath_tape": {
		"name": "维护员誓词与异议录音",
		"category": "证物",
		"desc": "从 204 室黑琥珀封层后找回的磁带与誓词。里面录着你自己的声音——以及当年被你亲手关门的反抗者。",
		"equippable": false,
		"hand_id": "",
		"consumable": false,
		"truth_evidence": true,
	},
	"strike_list": {
		"name": "被截留的罢工与求救名单",
		"category": "证物",
		"desc": "邮局退件金库里成捆未寄出的真信，盖满了「已修补 / 归档」的红印。",
		"equippable": false,
		"hand_id": "",
		"consumable": false,
		"truth_evidence": true,
	},
	"old_watch": {
		"name": "被切除的旧怀表",
		"category": "证物",
		"desc": "表盘停在矿脉枯竭前一晚，玻璃内侧凝着一滴未干的黑琥珀。表盖内刻着你的维护员编号。",
		"equippable": false,
		"hand_id": "",
		"consumable": false,
		"truth_evidence": true,
	},
}

var items: Array[String] = []
var custom_defs: Dictionary = {}

func reset() -> void:
	items.clear()
	changed.emit()

func register_item(id: String, definition: Dictionary) -> void:
	custom_defs[id] = definition

func get_def(id: String) -> Dictionary:
	if custom_defs.has(id):
		return custom_defs[id]
	return CATALOG.get(id, {"name": id, "category": "物品", "desc": "", "equippable": false, "hand_id": "", "consumable": false})

func has_item(id: String) -> bool:
	return items.has(id)

func add_item(id: String) -> bool:
	if items.has(id):
		return false
	items.append(id)
	changed.emit()
	return true

func remove_item(id: String) -> bool:
	var idx := items.find(id)
	if idx < 0:
		return false
	items.remove_at(idx)
	changed.emit()
	return true

func count_truth_evidence() -> int:
	var n := 0
	for id in items:
		if bool(get_def(id).get("truth_evidence", false)):
			n += 1
	return n

func serialize() -> Array:
	return items.duplicate()

func deserialize(data: Array) -> void:
	items.clear()
	for entry in data:
		if entry is String and not items.has(entry):
			items.append(entry)
	changed.emit()

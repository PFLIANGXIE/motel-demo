extends RefCounted
class_name InventorySystem
## Categorised backpack + 5-slot quickbar.
## Tabs: tools / puzzle / keys / supplies / evidence.

signal changed

const HOTBAR_SIZE := 5
const TABS := ["tools", "puzzle", "keys", "supplies", "evidence"]
const TAB_NAMES := {
	"tools": "工具",
	"puzzle": "解谜",
	"keys": "钥匙",
	"supplies": "补给",
	"evidence": "证物",
}
const TAB_CODES := {
	"tools": "TOOLS",
	"puzzle": "PUZZLE",
	"keys": "KEYS",
	"supplies": "SUPPLY",
	"evidence": "EVIDENCE",
}

## Every item: name, tab, icon, desc, [back], [source], [hand_id], [quick], [stack], [use].
const CATALOG := {
	# ---------------- TOOLS ----------------
	"flashlight": {
		"name": "维护员手电",
		"tab": "tools",
		"icon": "flashlight",
		"desc": "掉漆的铝壳手电，按 F 开关。灯头玻璃有一道裂纹，光圈边缘总带着一点琥珀色。电量会随使用消耗，可用干电池补充。",
		"back": "握把底部刻着褪色的钢印：「AMBERFALL MAINT. #07」。这是你的编号。",
		"source": "随身携带",
	},
	"crowbar": {
		"name": "工业撬棍",
		"tab": "tools",
		"icon": "crowbar",
		"desc": "沉重的六角钢撬棍，沾着干涸的暗褐色松脂。可撬开钉死的木箱，也能击退暗处失控的半固化次品。",
		"back": "鹅颈弯钩内侧嵌着一圈黑琥珀残渣，像是长期敲击同一种东西留下的。",
		"source": "第1章 · 值班接待室",
		"hand_id": "crowbar",
		"quick": true,
	},
	"bolt_cutters": {
		"name": "矿区液压钳",
		"tab": "tools",
		"icon": "cutters",
		"desc": "重型断线钳，用于剪断矿井外围生锈的铁链与地下储油井铁栅。",
		"back": "手柄缠着红色绝缘胶布，上面用记号笔写着：「只剪外面的锁」。",
		"source": "第2章 · 血红暗房",
		"quick": true,
	},
	"amber_solvent": {
		"name": "工业热融溶剂",
		"tab": "tools",
		"icon": "canister",
		"desc": "第三号洗煤厂配制的强溶剂，能软化并融开厚重的黑琥珀封层。散发刺鼻的松节油与金属味。",
		"back": "罐底标签：「严禁用于已登记住客。」下方有人用指甲划掉了「严禁」二字。",
		"source": "第2章 · B1 地下矿道",
		"quick": true,
	},
	# ---------------- PUZZLE ----------------
	"laundry_token": {
		"name": "黄铜洗衣币",
		"tab": "puzzle",
		"icon": "laundry_token",
		"desc": "圆孔边缘嵌着一圈干硬的白线。投币洗衣间里，只有一台机器还接着电。",
		"back": "三道刻痕。沿边打着小字「III · 脱色完毕，放行锅炉班」。",
		"source": "第1章 · 101 室",
	},
	"main_fuse": {
		"name": "公路主熔断器",
		"tab": "puzzle",
		"icon": "main_fuse",
		"desc": "釉瓷管还带着木屑。加油站便利店北侧的值班亭里有一只缺芯的配电箱。",
		"back": "两端铜帽之间刻着「47 号公路 · GATE-01」。供电后还得用经理保管的道闸钥匙。",
		"source": "第1章 · 便利店木箱",
	},
	"photo_left": {
		"name": "撕碎的合影（左半）",
		"tab": "puzzle",
		"icon": "photo_l",
		"desc": "庆功夜合影的左半张。前排的人都在笑，笑得一模一样。撕口参差，似乎能与另一半拼合。",
		"back": "撕断的钢笔字「把这张相片翻过来，孔对准保险柜……」",
		"source": "第1章 · 102 室",
	},
	"photo_right": {
		"name": "撕碎的合影（右半）",
		"tab": "puzzle",
		"icon": "photo_r",
		"desc": "合影的右半张。最右侧站着一个模糊的维护员背影，胸口别着编号牌。",
		"back": "背面的齿孔延伸到断口。用携行箱的「组合」拼上左半张，再翻面。",
		"source": "第1章 · 103 室",
	},
	"festival_photo": {
		"name": "1988 庆功夜合影",
		"tab": "puzzle",
		"icon": "photo",
		"desc": "拼合后的完整合影。全镇的人挤在旅馆前院，霓虹灯下每一张脸都在笑——只有二楼 204 的窗口里，有人在拍打玻璃。",
		"back": "四孔正好套住保险柜的销钉。\n先填两位分，再填两位时。\n分看 203 观察口，时看 201，十二小时制。",
		"source": "组合所得",
		"examine_doc": "festival_photo_back",
	},
	# ---------------- KEYS ----------------
	"room_101_key": {
		"name": "101 室黄铜钥匙",
		"tab": "keys",
		"icon": "key_green",
		"desc": "挂着褪色菱形绿塑料牌的旧铜钥匙，标号「101」。",
		"back": "塑料牌背面贴着一张小纸条：「自愿者 · 勿扰」。",
		"source": "第1章 · 值班接待室",
	},
	"motel_gate_key": {
		"name": "道闸钥匙 GATE-01",
		"tab": "keys",
		"icon": "key_red",
		"desc": "挂着黄铜铭牌「GATE-01」的旧钥匙，用于打开汽车旅馆通往锈铁老街的公路道闸。",
		"back": "铭牌背面刻着：「只进不出」。",
		"source": "第1章 · 经理保险柜",
	},
	"director_seal": {
		"name": "矿务总监印章",
		"tab": "keys",
		"icon": "seal",
		"desc": "铸铁与黑琥珀嵌制的重印，可开启邮局地下被封存的退件金库。",
		"source": "第3章 · 矿务行政翼",
	},
	"darkroom_key": {
		"name": "暗室铜钥",
		"tab": "keys",
		"icon": "key",
		"desc": "氧化发绿的小铜钥，刻着照相馆编号，用于打开暗房深处的废片暗柜。",
		"source": "第4章 · 矿长密室",
	},
	"shutdown_key": {
		"name": "总控停机钥",
		"tab": "keys",
		"icon": "key",
		"desc": "双齿工业停机钥匙，能够强行开启深井 0 号冷却槽的锁定舱盖。",
		"source": "第4章 · 矿长密室",
	},
	# ---------------- SUPPLIES ----------------
	"dry_battery": {
		"name": "干电池",
		"tab": "supplies",
		"icon": "battery",
		"desc": "1987 年产的锌锰干电池，外皮印着「黑珀镇五金」。使用后为手电恢复全部电量。",
		"back": "保质期印在底部：「1988.10」。它本该早就过期了。",
		"source": "散落各处",
		"stack": true,
		"quick": true,
		"use": "battery",
	},
	# ---------------- EVIDENCE ----------------
	"oath_tape": {
		"name": "维护员誓词与异议录音",
		"tab": "evidence",
		"icon": "cassette",
		"desc": "从 204 室黑琥珀封层后找回的磁带与誓词。里面录着你自己的声音——以及当年被你亲手关门的反抗者。",
		"back": "【录音】她说，等明早孩子们吃完了早饭，再让他们知道矿关了。我答应她了。\n【我的声音】维护员 07。清醒者一名。封门。\n【隔着门】可是你答应过，明天会来的。",
		"examine_doc": "oath_transcript",
		"source": "第1章 · 2F 204 室",
		"truth_evidence": true,
	},
	"strike_list": {
		"name": "被截留的罢工与求救名单",
		"tab": "evidence",
		"icon": "letters",
		"desc": "邮局退件金库里成捆未寄出的真信，盖满了「已修补 / 归档」的红印。",
		"source": "第2章 · 邮局退件金库",
		"truth_evidence": true,
	},
	"old_watch": {
		"name": "被切除的旧怀表",
		"tab": "evidence",
		"icon": "watch",
		"desc": "表盘停在矿脉枯竭前一晚，玻璃内侧凝着一滴未干的黑琥珀。表盖内刻着你的维护员编号。",
		"source": "第3章 · 深井 0 号冷却槽",
		"truth_evidence": true,
	},
}

const RECIPES := [
	{
		"a": "photo_left",
		"b": "photo_right",
		"result": "festival_photo",
		"msg": "撕口严丝合缝——拼合成《1988 庆功夜合影》。",
	},
]

var items: Array[String] = []
var counts: Dictionary = {}
var hotbar: Array[String] = ["", "", "", "", ""]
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
	hotbar = ["", "", "", "", ""]
	selected_slot = -1
	last_bound_slot = -1
	changed.emit()

func register_item(id: String, definition: Dictionary) -> void:
	custom_defs[id] = definition

func get_def(id: String) -> Dictionary:
	if custom_defs.has(id):
		return custom_defs[id]
	return CATALOG.get(id, {"name": id, "tab": "puzzle", "icon": "unknown", "desc": ""})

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
	if bool(def.get("quick", false)) and not hotbar.has(id):
		var free := hotbar.find("")
		if free >= 0:
			hotbar[free] = id
			last_bound_slot = free
	changed.emit()
	return true

## Removes `amount` (stackables) or the whole entry.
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

## Returns the recipe dict on success, {} otherwise.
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
		"selected": selected_slot,
		"used": used_keys.duplicate(),
		"examined": examined.duplicate(),
	}

func deserialize(data: Variant) -> void:
	reset()
	if data is Array:
		# Legacy v2 save: flat id list. Rebuild quickbar automatically.
		for entry in data:
			if entry is String:
				add_item(entry)
	elif data is Dictionary:
		for entry in data.get("items", []):
			if entry is String and not items.has(entry):
				items.append(entry)
		for k in data.get("counts", {}):
			counts[str(k)] = int(data["counts"][k])
		var hb: Array = data.get("hotbar", [])
		for i in HOTBAR_SIZE:
			var v := str(hb[i]) if i < hb.size() else ""
			hotbar[i] = v if items.has(v) else ""
		selected_slot = int(data.get("selected", -1))
		used_keys = (data.get("used", {}) as Dictionary).duplicate()
		examined = (data.get("examined", {}) as Dictionary).duplicate()
	changed.emit()

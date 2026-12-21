class_name GameData
extends RefCounted
## 公元 2107 年 · 奥斯塔特废墟：单战役数据、人类近未来部队与星辉精灵守军。

const HUMAN := 1
const ELF := 2
const NEUTRAL := 0

const OBJ_DESTROY_CORE := "destroy_core"
const OBJ_HOLD_NODES := "hold_nodes"
const OBJ_BOSS_AND_CORE := "boss_and_core"

const PHASE_PLAYER := 0
const PHASE_ENEMY := 1
const PHASE_VICTORY := 2
const PHASE_DEFEAT := 3

const MAX_STRUCTURES := 20
const MAX_QUEUE := 3
const NODE_INCOME := {"scrap": 26, "aether": 4}
const NODE_NAMES := {"scrap": "合金残骸", "aether": "能源井"}
const NODE_DESC := {
	"scrap": "由工兵在资源点上修建采集器后，每个我方回合采集 26 合金。",
	"aether": "由工兵在资源点上修建采集器后，每个我方回合采集 4 能源。"
}
const ACE_RANK_NAMES := ["新兵", "老兵", "王牌"]
const RANK_VETERAN_XP := 1
const RANK_ACE_XP := 3

const TERRAIN_INFO := {
	"plain": {"name": "碎石空地", "cost": 1, "passable": true, "desc": "移动消耗 1。适合建造与展开阵形。"},
	"forest": {"name": "异星植被", "cost": 2, "passable": true, "desc": "移动消耗 2。其中的单位受到来自 2 格以外的伤害降低 25%。"},
	"hill": {"name": "残楼高台", "cost": 2, "passable": true, "desc": "移动消耗 2。高点：在此发起的攻击伤害 +15%，远程攻击射程 +1，视野 +1。"},
	"highpoint": {"name": "钟楼高台", "cost": 2, "passable": true, "desc": "移动消耗 2。制高点：在此发起的攻击伤害 +20%，远程攻击射程 +1，视野 +1。"},
	"trench": {"name": "战壕", "cost": 2, "passable": true, "desc": "移动消耗 2。其中的单位受到来自 2 格以外的伤害降低 40%；近战攻击对壕内单位仍有 15% 伤害减免。"},
	"water": {"name": "深水区", "cost": 99, "passable": false, "desc": "无法通行。"},
	"shallow": {"name": "浅滩栈桥", "cost": 2, "passable": true, "desc": "移动消耗 2。可供部队跨过积水区。"},
	"mountain": {"name": "坍塌建筑", "cost": 99, "passable": false, "desc": "无法通行，并阻挡远程攻击的视线。"}
}

const CHAR_TO_TERRAIN := {
	".": "plain", "f": "forest", "h": "hill", "o": "highpoint", "t": "trench", "w": "water", "s": "shallow", "m": "mountain"
}

const ROLE_NAMES := {
	"melee": "近战", "ranged": "远程", "support": "辅助", "artillery": "火力",
	"heavy": "重装", "boss": "统帅"
}

const ROLE_PRIORITY := ["support", "artillery", "ranged", "melee", "heavy", "boss"]

const UPGRADES := []

const CAMPAIGNS := {
	"human": {
		"faction": 1,
		"name": "人类远征军",
		"war_title": "奥斯塔特 2107",
		"motto": "以钢铁与数据，夺回明日",
		"kicker": "近未来科技 · 联合远征群",
		"short": "公元 2107 年，人类联合远征军降落在精灵世界的奥斯塔特城废墟。你只有一张地图、一座前线基地和一支混编小队：建立补给线，生产多兵种部队，摧毁城东的月辉枢纽。",
		"long": "公元 2107 年，人类联合远征军的轨道登陆舰降落在精灵世界。奥斯塔特——星辉议会曾经最辉煌的城市——如今只剩下坍塌的高塔、被藤蔓吞没的广场与仍在运转的月辉枢纽。远征军必须在废墟里建立前线基地，击退星辉守卫，并摧毁月辉枢纽，为后续舰队打开通道。",
		"features": ["工兵在资源点修建采集器，维持前线补给", "侦察兵与医疗无人机提供视野与续航", "机枪兵、炮手、狙击手与攻城坦克、机械猎犬组成多兵种协同"],
		"intro": "奥斯塔特 2107 · 人类战役",
		"ending_title": "月辉熄灭",
		"ending": "月辉枢纽的蓝白色光芒在炮火中熄灭。奥斯塔特的废墟重新陷入黑暗，只剩下远征军基地的反应堆与探照灯。对人类来说，这座城市是通往精灵世界深处的桥头堡；对星辉议会来说，这仅仅是战争的开始。"
	},
	"elf": {
		"faction": 2,
		"name": "星辉议会",
		"war_title": "星辉守望",
		"motto": "月辉所照，古林长青",
		"kicker": "奥术与古树",
		"short": "星辉议会的守军仍盘踞在奥斯塔特废墟。",
		"long": "星辉议会的守军仍盘踞在奥斯塔特废墟。",
		"features": ["月刃舞者", "巡林手", "星火法师"],
		"intro": "星辉守望",
		"ending_title": "奥斯塔特防线",
		"ending": "星辉仍在废墟深处闪烁。"
	}
}

const MAP_ORDER := ["austat"]

static var MAPS: Dictionary = _build_maps()
static var MISSIONS: Array = _build_missions()
static var UNITS: Dictionary = _build_units()
static var STRUCTURES: Dictionary = _build_structures()

# ---------------------------------------------------------------------------
# 通用辅助
# ---------------------------------------------------------------------------

static func faction_key(faction: int) -> String:
	return "human" if faction == HUMAN else "elf"

static func other_faction(faction: int) -> int:
	return ELF if faction == HUMAN else HUMAN

static func faction_name(faction: int) -> String:
	return "人类远征军" if faction == HUMAN else "星辉议会"

static func side_label(faction: int, player_faction: int) -> String:
	return "我方" if faction == player_faction else "敌方"

static func role_name(role: String) -> String:
	return str(ROLE_NAMES.get(role, role))

static func primary_core_id(faction: int) -> String:
	return "core_h" if faction == HUMAN else "core_e"

static func barracks_structure_id(faction: int) -> String:
	return "workshop_h" if faction == HUMAN else "altar_e"

static func heavy_structure_id(faction: int) -> String:
	return "heavy_h" if faction == HUMAN else "grove_e"

static func turret_structure_id(faction: int) -> String:
	return "turret_h" if faction == HUMAN else "tower_e"

static func healer_structure_id(faction: int) -> String:
	return "repair_h" if faction == HUMAN else "fountain_e"

static func build_order(faction: int) -> Array:
	if faction == HUMAN:
		return ["workshop_h", "turret_h", "repair_h", "heavy_h"]
	return ["altar_e", "tower_e", "fountain_e", "grove_e"]

static func starter_unit_ids(faction: int) -> Array:
	if faction == HUMAN:
		return ["scout", "engineer", "mgunner", "medic_drone"]
	return ["dancer", "ranger", "lorekeeper"]

static func boss_unit_id(faction: int) -> String:
	return "" if faction == HUMAN else "priestess"

static func get_unit_def(def_id: String) -> Dictionary:
	return UNITS.get(def_id, {})

static func get_structure_def(def_id: String) -> Dictionary:
	return STRUCTURES.get(def_id, {})

static func upgrade_by_id(id: String) -> Dictionary:
	for u in UPGRADES:
		if u.id == id:
			return u
	return {}

static func is_heavy_unlocked(_mission_index: int) -> bool:
	return true

static func is_structure_unlocked(def_id: String, _mission_index: int) -> bool:
	return not get_structure_def(def_id).is_empty()

static func terrain_info(terrain: String) -> Dictionary:
	return TERRAIN_INFO.get(terrain, TERRAIN_INFO["plain"])

static func objective_title(mission: Dictionary) -> String:
	match str(mission.objective):
		OBJ_DESTROY_CORE:
			return "摧毁敌方月辉枢纽"
		OBJ_HOLD_NODES:
			return "控制至少 %d 处资源点，并连续守住 %d 个回合" % [int(mission.hold_needed), int(mission.hold_rounds)]
		OBJ_BOSS_AND_CORE:
			return "击败敌方统帅，并摧毁敌方核心"
	return "取得胜利"

static func objective_brief(mission: Dictionary, player_faction: int) -> String:
	var enemy := other_faction(player_faction)
	match str(mission.objective):
		OBJ_DESTROY_CORE:
			return "在奥斯塔特废墟中建立前线基地，生产部队并推进到城东，摧毁%s的月辉枢纽。我方前线指挥中心一旦被毁，作战立即失败。" % faction_name(enemy)
		OBJ_HOLD_NODES:
			return "让至少 %d 处资源点处于我方控制之下，并连续守住 %d 个回合。" % [int(mission.hold_needed), int(mission.hold_rounds)]
		OBJ_BOSS_AND_CORE:
			return "击败敌方统帅，并摧毁敌方核心。"
	return ""

# ---------------------------------------------------------------------------
# 战术辅助 AI「爱」的台词
# ---------------------------------------------------------------------------

static func ai_title_line() -> String:
	return "指挥官，欢迎回到奥斯塔特。我把战区的星图都整理好了，随时可以出发。"

static func ai_intro_lines() -> Array:
	return [
		"指挥官，信号接通了。我是远征军的战术辅助 AI，代号「爱」——很高兴终于能和你说话。",
		"这里就是精灵世界。公元 2107 年，我们脚下的奥斯塔特曾是星辉议会最明亮的都城；现在高塔塌了，广场长满了藤蔓。",
		"不过城东的「月辉枢纽」还在运转，星辉守军靠它不断补充兵员。只要它不熄灭，我们就无法真正站稳脚跟。",
		"战区里有十二处中立资源点——合金残骸和能源井，但它们被废墟和战争迷雾遮着，得派侦察兵把具体位置探出来。规矩是：只有工兵能在视野内的资源点旁修建采集器，采集器上线后补给才会流进前线；敌方游击兵也会盯着它们。",
		"开局只看得见基地附近；部队只能看清自己周围，不同兵种视野不同，侦察兵看得最远。",
		"雷达扫描只能维持两个我方回合，结束后敌方单位会重新隐入迷雾。",
		"战壕能挡住远程火力，钟楼高台能增加射程与伤害；拆建筑请交给炮手、坦克和轨道炮火，普通步兵的枪弹很难拆掉工事。士兵击杀敌人会晋升，成为王牌后就能解锁兵种专属的王牌技能。"
	]

static func ai_briefing_lines() -> Array:
	return [
		"指挥官，前方就是奥斯塔特废墟。轨道侦察已经标出了月辉枢纽的位置，但城东的具体防线还被迷雾遮着，需要侦察兵靠近确认。",
		"根据旧情报，敌方有咏星祭坛、月辉塔，还有两座星辉壁垒和两座月棱重炮台。壁垒的护盾会让附近的星辉单位更耐打，建议先用炮火或坦克拆掉它们。",
		"战区里有十二处中立资源点，具体位置要派人探出来。侦察兵视野最远，先让她带路找到资源点，再派工兵去相邻位置使用「修建采集器」；采集器是我们唯一的补给来源，敌方游击兵也会来破坏它们。",
		"别忘了利用战壕和钟楼高台，也别让部队被两个以上的敌人贴身围住。准备好了就下令吧，我会在线上。"
	]

static func ai_victory_line() -> String:
	return "指挥官，月辉枢纽的信号……消失了。我们真的做到了。谢谢你愿意相信我。"

static func ai_defeat_line() -> String:
	return "指挥官，前线指挥中心的信号断了。先撤下来吧——我会陪你把这场仗重新打回来。"

static func ai_tip_line() -> String:
	return "先派侦察兵探明基地附近的资源点，再让工兵去修采集器并补步兵营房；机枪兵守住正面，炮手和狙击手借助掩体与高台，等坦克到了再拆敌方壁垒。"

# ---------------------------------------------------------------------------
# 技能与兵种
# ---------------------------------------------------------------------------

static func _basic(style: String, rmin: int = 1, rmax: int = 1, ignore_los: bool = false, ignore_cover: bool = false, display_name: String = "普通攻击") -> Dictionary:
	var rtxt := "射程 %d" % rmax if rmin == rmax else "射程 %d-%d" % [rmin, rmax]
	var d := "消耗 1 行动点，对%s的一名敌人造成 100%% 攻击伤害。" % rtxt
	if ignore_los:
		d += "曲射攻击无视视线阻挡。"
	if ignore_cover:
		d += "此攻击无视森林掩体。"
	return {
		"name": display_name, "desc": d, "ap": 1, "cd": 0,
		"range_min": rmin, "range_max": rmax, "power": 1.0,
		"target": "enemy", "effect": "damage", "radius": 0,
		"ignore_los": ignore_los, "ignore_cover": ignore_cover, "style": style,
		"ace": false, "cost_gears": 0
	}

static func _skill(name: String, desc: String, ap: int, cd: int, rmin: int, rmax: int, power: float, target: String, effect: String, radius: int = 0, ignore_los: bool = false, ignore_cover: bool = false, style: String = "slash", ace: bool = false, cost_gears: int = 0) -> Dictionary:
	return {
		"name": name, "desc": desc, "ap": ap, "cd": cd,
		"range_min": rmin, "range_max": rmax, "power": power,
		"target": target, "effect": effect, "radius": radius,
		"ignore_los": ignore_los, "ignore_cover": ignore_cover, "style": style,
		"ace": ace, "cost_gears": cost_gears
	}

static func _ace_skill(name: String, desc: String, ap: int, cd: int, rmin: int, rmax: int, power: float, target: String, effect: String, radius: int = 0, ignore_los: bool = false, ignore_cover: bool = false, style: String = "slash") -> Dictionary:
	return _skill(name, desc, ap, cd, rmin, rmax, power, target, effect, radius, ignore_los, ignore_cover, style, true)

static func _unit(def_id: String, name: String, title: String, faction: int, role: String, desc: String, art: String, hp: int, atk: int, armor: int, move: int, rmin: int, rmax: int, vision: int, pop: int, gears: int, aether: int, turns: int, producer: String, skills: Array, is_boss: bool = false) -> Dictionary:
	return {
		"id": def_id, "name": name, "title": title, "faction": faction, "role": role,
		"desc": desc, "art": art, "hp": hp, "atk": atk, "armor": armor, "move": move,
		"range_min": rmin, "range_max": rmax, "vision": vision, "pop": pop,
		"cost_gears": gears, "cost_aether": aether, "build_turns": turns,
		"producer": producer, "skills": skills, "is_boss": is_boss
	}

static func _build_units() -> Dictionary:
	var u := {}
	# ---------------- 人类远征军（近未来科技） ----------------
	# 移动力拉开差距：侦察兵/猎犬/医疗无人机机动，坦克/机枪兵缓慢，工兵居中。
	u["scout"] = _unit("scout", "侦察兵", "战场侦察", HUMAN, "ranged", "轻装侦察兵，携带突击步枪与高灵敏度光学组件，拥有全队最远的视野和仅次于猎犬的机动性。", "scout", 62, 15, 1, 6, 1, 3, 8, 1, 40, 0, 1, "core_h", [
		_basic("shot", 1, 3, false, false, "突击步枪"),
		_skill("点射", "消耗 1 行动点，进行一次短点射：射程 +1，造成 135% 攻击伤害。冷却 2 回合。", 1, 2, 1, 4, 1.35, "enemy", "damage", 0, false, false, "shot"),
		_ace_skill("鹰眼猎杀", "王牌技能：消耗 1 行动点，锁定射程 1-6 的一名敌人进行精准射击，造成 170% 攻击伤害并无视掩体。冷却 3 回合。", 1, 3, 1, 6, 1.7, "enemy", "damage", 0, false, true, "shot")
	])
	var engineer_build := _skill("修建采集器", "消耗 1 行动点与 30 合金，在相邻的资源点上修建一座采集器。采集器立即投入工作，每个我方回合提供该资源点的产出。被摧毁后需要重新修建。", 1, 0, 1, 1, 0.0, "node", "build_collector", 0, true, false, "build", false, 30)
	u["engineer"] = _unit("engineer", "工兵", "战地工程", HUMAN, "support", "携带扳手、焊枪与折叠工程臂的工兵。他可以在资源点上修建采集器，也能在火线上抢修单位与工事。", "engineer", 65, 12, 1, 4, 1, 2, 4, 1, 45, 0, 1, "core_h", [
		_basic("shot", 1, 2, false, false, "自卫冲锋枪"),
		engineer_build,
		_ace_skill("紧急抢修", "王牌技能：消耗 1 行动点，为射程 2 内的一名受伤友方单位或建筑恢复 85 点生命。冷却 2 回合。", 1, 2, 1, 2, 85.0, "ally", "heal", 0, false, false, "heal")
	])
	u["medic_drone"] = _unit("medic_drone", "医疗无人机", "战场支援", HUMAN, "support", "悬浮在步兵头顶的医疗无人机，能用纳米凝胶修复伤口，并为小队提供额外视野。", "medic", 50, 6, 0, 6, 1, 2, 7, 1, 55, 0, 1, "core_h", [
		_basic("shot", 1, 2, false, false, "干扰脉冲"),
		_skill("纳米修复", "消耗 1 行动点，为射程 2 内的一名受伤友方单位或友方建筑恢复 45 点生命。冷却 1 回合。", 1, 1, 1, 2, 45.0, "ally", "heal", 0, false, false, "heal"),
		_ace_skill("生命矩阵", "王牌技能：消耗 1 行动点，为射程 3 内的一名受伤友方单位或建筑恢复 90 点生命。冷却 2 回合。", 1, 2, 1, 3, 90.0, "ally", "heal", 0, false, false, "heal")
	])
	u["mgunner"] = _unit("mgunner", "机枪兵", "压制火力", HUMAN, "ranged", "披挂重型外骨骼的机枪手，以持续扫射压制敌方步兵。外骨骼沉重，移动缓慢。", "mgunner", 92, 22, 2, 3, 1, 3, 5, 2, 65, 0, 1, "workshop_h", [
		_basic("shot", 1, 3, false, false, "机枪扫射"),
		_skill("压制射击", "消耗 1 行动点，进行一轮持续压制扫射：射程 3，造成 135% 攻击伤害。冷却 2 回合。", 1, 2, 1, 3, 1.35, "enemy", "damage", 0, false, false, "shot"),
		_ace_skill("交叉火网", "王牌技能：消耗 1 行动点，向射程 2-4 内一块区域倾泻弹雨，对中心及周围 1 格内的所有敌人造成 115% 攻击伤害。冷却 3 回合。", 1, 3, 2, 4, 1.15, "tile", "damage", 1, false, false, "shot")
	])
	u["grenadier"] = _unit("grenadier", "炮手", "爆破火力", HUMAN, "artillery", "携带榴弹发射器的爆破兵，能用高爆榴弹清理掩体后的敌人，也是拆除建筑的主力。", "grenadier", 78, 27, 2, 3, 2, 4, 4, 2, 85, 0, 2, "workshop_h", [
		_basic("artillery", 2, 4, false, false, "榴弹发射器"),
		_skill("高爆榴弹", "消耗 2 行动点，向射程 3-5 内的一块区域发射高爆榴弹，对中心及周围 1 格内的所有敌人造成 95% 攻击伤害。无视掩体。冷却 3 回合。", 2, 3, 3, 5, 0.95, "tile", "damage", 1, false, true, "artillery"),
		_ace_skill("焦土齐射", "王牌技能：消耗 2 行动点，向射程 3-7 内的一块区域齐射，对中心及周围 2 格内的所有敌人造成 125% 攻击伤害。无视掩体。冷却 4 回合。", 2, 4, 3, 7, 1.25, "tile", "damage", 2, false, true, "artillery")
	])
	u["sniper"] = _unit("sniper", "狙击手", "远程狙杀", HUMAN, "ranged", "身披伪装斗篷的精确射手，能从极远处一枪击穿敌方关键单位。他的机动性优于普通步兵，但脆弱怕近身。", "sniper", 58, 32, 0, 4, 2, 5, 6, 2, 85, 0, 2, "workshop_h", [
		_basic("pierce", 2, 5, false, true, "狙击步枪"),
		_skill("定点狙杀", "消耗 1 行动点，瞄准一名敌人进行精确射击：射程 2-6，造成 165% 攻击伤害，无视掩体。冷却 2 回合。", 1, 2, 2, 6, 1.65, "enemy", "damage", 0, false, true, "pierce"),
		_ace_skill("一枪封喉", "王牌技能：消耗 1 行动点，瞄准射程 2-7 的一名敌人，造成 210% 攻击伤害并无视掩体。冷却 3 回合。", 1, 3, 2, 7, 2.1, "enemy", "damage", 0, false, true, "pierce")
	])
	u["hound"] = _unit("hound", "机械猎犬", "突击侦察", HUMAN, "melee", "四足仿生猎犬，全场最快的机动单位，擅长穿越废墟追击落单目标。", "hound", 55, 21, 1, 8, 1, 1, 6, 1, 45, 0, 1, "heavy_h", [
		_basic("slash", 1, 1, false, false, "撕咬"),
		_skill("猎杀扑击", "消耗 1 行动点，扑向近身目标撕咬，造成 155% 攻击伤害。冷却 2 回合。", 1, 2, 1, 1, 1.55, "enemy", "damage", 0, false, false, "slash"),
		_ace_skill("狂猎撕咬", "王牌技能：消耗 1 行动点，扑向射程 1-2 的一名敌人撕咬，造成 190% 攻击伤害。冷却 2 回合。", 1, 2, 1, 2, 1.9, "enemy", "damage", 0, false, false, "slash")
	])
	u["tank"] = _unit("tank", "攻城坦克", "装甲突破", HUMAN, "heavy", "远征军的主力装甲车辆。厚重的复合装甲与重型主炮让它成为进攻废墟的矛头，对建筑有极高破坏力。", "tank", 170, 38, 5, 3, 2, 5, 3, 3, 160, 2, 3, "heavy_h", [
		_basic("artillery", 2, 5, false, false, "主炮射击"),
		_skill("攻城炮击", "消耗 2 行动点，炮击射程 3-6 内的一块区域，对中心及周围 1 格内的所有敌人造成 100% 攻击伤害。无视掩体。冷却 3 回合。", 2, 3, 3, 6, 1.0, "tile", "damage", 1, false, true, "artillery"),
		_ace_skill("破城齐射", "王牌技能：消耗 2 行动点，炮击射程 3-7 内的一块区域，对中心及周围 1 格内的所有敌人造成 135% 攻击伤害。无视掩体。冷却 4 回合。", 2, 4, 3, 7, 1.35, "tile", "damage", 1, false, true, "artillery")
	])
	# ---------------- 星辉议会（敌方守军） ----------------
	var breath := _skill("生命之息", "消耗 1 行动点，为射程 2 内的一名受伤友方单位或建筑恢复 42 点生命。冷却 1 回合。", 1, 1, 1, 2, 42.0, "ally", "heal", 0, false, false, "heal")
	u["lorekeeper"] = _unit("lorekeeper", "林语者", "自然祭司", ELF, "support", "倾听古树低语的祭司，用生命魔法维系战线。", "lorekeeper", 68, 11, 1, 4, 1, 2, 5, 1, 45, 0, 1, "core_e", [
		_basic("nature_shot", 1, 2, false, false, "荆棘弹"),
		breath,
		_ace_skill("星辉祷言", "王牌技能：消耗 1 行动点，为射程 3 内的一名受伤友方单位或建筑恢复 85 点生命。冷却 2 回合。", 1, 2, 1, 3, 85.0, "ally", "heal", 0, false, false, "heal")
	])
	var moon_slash := _skill("月影连斩", "消耗 1 行动点，化作月影连续斩击，造成 150% 攻击伤害。冷却 2 回合。", 1, 2, 1, 1, 1.5, "enemy", "damage", 0, false, false, "slash")
	u["dancer"] = _unit("dancer", "月刃舞者", "迅捷刺客", ELF, "melee", "步伐轻盈的双刃舞者，全场最快的精灵单位，擅长穿过地形直取敌方后排。", "dancer", 86, 28, 2, 6, 1, 1, 5, 1, 60, 0, 1, "altar_e", [
		_basic("slash", 1, 1, false, false, "月刃斩击"), moon_slash,
		_ace_skill("月蚀乱舞", "王牌技能：消耗 1 行动点，扑向射程 1-2 的一名敌人连续斩击，造成 190% 攻击伤害。冷却 2 回合。", 1, 2, 1, 2, 1.9, "enemy", "damage", 0, false, false, "slash")
	])
	var cloud_arrow := _skill("穿云箭", "消耗 1 行动点，射出一支贯穿云霭的利箭：射程 +1，造成 150% 攻击伤害，无视森林掩体。冷却 2 回合。", 1, 2, 1, 4, 1.5, "enemy", "damage", 0, false, true, "pierce")
	u["ranger"] = _unit("ranger", "巡林手", "神射手", ELF, "ranged", "森林是她的瞄准镜。她能在极远处取走敌人的性命，再消失在树影中。", "ranger", 60, 24, 0, 4, 1, 3, 8, 1, 60, 0, 1, "altar_e", [
		_basic("shot", 1, 3, false, false, "长弓射击"), cloud_arrow,
		_ace_skill("贯月一矢", "王牌技能：消耗 1 行动点，对射程 2-6 的一名敌人射出贯穿箭，造成 190% 攻击伤害并无视掩体。冷却 3 回合。", 1, 3, 2, 6, 1.9, "enemy", "damage", 0, false, true, "pierce")
	])
	var starfall := _skill("星陨术", "消耗 2 行动点，召唤星辉坠落于射程 4 内的一块区域，对中心及周围 1 格内的所有敌人造成 90% 攻击伤害。冷却 3 回合。", 2, 3, 1, 4, 0.9, "tile", "damage", 1, false, false, "starfall")
	u["mage"] = _unit("mage", "星火法师", "奥术师", ELF, "artillery", "以星辰为引的施法者，能用一场小型流星雨改写战局。", "mage", 66, 26, 0, 3, 1, 3, 6, 2, 100, 1, 2, "grove_e", [
		_basic("magic", 1, 3, false, false, "星火弹"), starfall,
		_ace_skill("星陨风暴", "王牌技能：消耗 2 行动点，在射程 2-6 内召唤星陨风暴，对中心及周围 2 格内的所有敌人造成 115% 攻击伤害。冷却 4 回合。", 2, 4, 2, 6, 1.15, "tile", "damage", 2, false, false, "starfall")
	])
	var quake := _skill("根须震击", "消耗 2 行动点，唤醒脚下盘根，对自身周围 1 格内的所有敌人造成 90% 攻击伤害。冷却 3 回合。", 2, 3, 0, 0, 0.9, "self", "damage", 1, false, false, "quake")
	u["ent"] = _unit("ent", "森灵巨像", "古树守卫", ELF, "heavy", "被月光唤醒的远古守卫，它移动极为缓慢，但每一条根须都蕴含着愤怒。", "ent", 158, 36, 4, 2, 1, 1, 3, 2, 125, 2, 2, "grove_e", [
		_basic("slash", 1, 1, false, false, "枝干重击"), quake,
		_ace_skill("万根崩裂", "王牌技能：消耗 2 行动点，唤醒周围 2 格内的根须，对所有敌人造成 120% 攻击伤害。冷却 4 回合。", 2, 4, 0, 0, 1.2, "self", "damage", 2, false, false, "quake")
	])
	var eclipse := _skill("月蚀星陨", "消耗 2 行动点，将月蚀之力轰向射程 4 内的一块区域，对中心及周围 1 格内的所有敌人造成 100% 攻击伤害。冷却 2 回合。", 2, 2, 1, 4, 1.0, "tile", "damage", 1, false, false, "starfall")
	var moon_heal := _skill("月辉治愈", "消耗 1 行动点，为射程 3 内的一名受伤友方单位或建筑恢复 45 点生命。冷却 2 回合。", 1, 2, 1, 3, 45.0, "ally", "heal", 0, false, false, "heal")
	u["priestess"] = _unit("priestess", "星辉祭司", "月辉守护者", ELF, "boss", "盘踞在奥斯塔特月辉枢纽前的星辉祭司。", "mage", 185, 31, 3, 4, 1, 3, 6, 2, 0, 0, 0, "", [
		_basic("magic", 1, 3, false, false, "月辉弹"), eclipse, moon_heal,
		_ace_skill("月蚀湮灭", "王牌技能：消耗 2 行动点，向射程 1-5 的一块区域倾泻月蚀，对中心及周围 2 格内所有敌人造成 125% 攻击伤害。冷却 4 回合。", 2, 4, 1, 5, 1.25, "tile", "damage", 2, false, false, "starfall")
	], true)
	# 丰富人物：每支我方单位都有不同的小队成员、性别与声音。
	u["scout"]["voice_profile"] = "scout"
	u["scout"]["callsign"] = "林原"
	u["scout"]["crew"] = "林原（女，24岁）· 原轨道侦察连尖兵"
	u["engineer"]["voice_profile"] = "engineer"
	u["engineer"]["callsign"] = "周牧"
	u["engineer"]["crew"] = "周牧（男，45岁）· 远征军工兵长，前矿区抢修队"
	u["mgunner"]["voice_profile"] = "mgunner"
	u["mgunner"]["callsign"] = "阿德巴约"
	u["mgunner"]["crew"] = "阿德巴约·奥孔（男，34岁）· 重装火力手"
	u["grenadier"]["voice_profile"] = "grenadier"
	u["grenadier"]["callsign"] = "艾琳"
	u["grenadier"]["crew"] = "艾琳·罗斯（女，28岁）· 爆破专家"
	u["sniper"]["voice_profile"] = "sniper"
	u["sniper"]["callsign"] = "伊万"
	u["sniper"]["crew"] = "伊万·索科洛夫（男，43岁）· 前山地狙击教官"
	u["hound"]["voice_profile"] = "hound"
	u["hound"]["callsign"] = "猎犬-07"
	u["hound"]["crew"] = "猎犬-07 · 突击型战场 AI（男性声线）"
	u["tank"]["voice_profile"] = "tank"
	u["tank"]["callsign"] = "重锤"
	u["tank"]["crew"] = "车组：霍克·布伦南（男，39岁）等三人"
	u["medic_drone"]["voice_profile"] = "medic"
	u["medic_drone"]["callsign"] = "白鸽"
	u["medic_drone"]["crew"] = "白鸽 · 医疗支援 AI（女性声线）"
	return u

# ---------------------------------------------------------------------------
# 建筑
# ---------------------------------------------------------------------------

static func _structure(def_id: String, name: String, faction: int, desc: String, art: String, hp: int, armor: int, vision: int, cost_gears: int, cost_aether: int, build_turns: int, produces: Array, is_core: bool = false, is_turret: bool = false, turret_range: int = 0, turret_atk: int = 0, is_healer: bool = false, heal_amount: int = 0, unlock: String = "", is_collector: bool = false, aura_radius: int = 0, aura_damage_mult: float = 1.0) -> Dictionary:
	return {
		"id": def_id, "name": name, "faction": faction, "desc": desc, "art": art,
		"hp": hp, "armor": armor, "vision": vision,
		"cost_gears": cost_gears, "cost_aether": cost_aether, "build_turns": build_turns,
		"produces": produces, "is_core": is_core, "is_turret": is_turret,
		"turret_range": turret_range, "turret_atk": turret_atk,
		"is_healer": is_healer, "heal_amount": heal_amount, "unlock": unlock,
		"is_collector": is_collector, "aura_radius": aura_radius, "aura_damage_mult": aura_damage_mult
	}

static func _build_structures() -> Dictionary:
	var s := {}
	# ---------------- 人类远征军 ----------------
	s["core_h"] = _structure("core_h", "前线指挥中心", HUMAN, "远征军的战术中枢。可以生产侦察兵、工兵与医疗无人机、建造基地设施，并调度雷达扫描与炮火支援。核心被毁即告战败。", "command_center", 300, 5, 4, 0, 0, 0, ["scout", "engineer", "medic_drone"], true)
	s["workshop_h"] = _structure("workshop_h", "步兵营房", HUMAN, "训练机枪兵、炮手与狙击手。若被敌方占据，也会成为其兵营，持续派出增援。", "barracks", 170, 3, 4, 90, 0, 1, ["mgunner", "grenadier", "sniper"])
	s["heavy_h"] = _structure("heavy_h", "重装工厂", HUMAN, "组装机械猎犬与攻城坦克，为前线提供快速突击与装甲突破能力。", "factory", 195, 4, 3, 135, 0, 1, ["hound", "tank"])
	s["turret_h"] = _structure("turret_h", "哨戒机炮", HUMAN, "每回合结束时自动炮击 3 格内的一名敌方单位。", "sentry", 115, 3, 5, 70, 0, 1, [], false, true, 3, 24)
	s["repair_h"] = _structure("repair_h", "战地维修站", HUMAN, "我方回合开始时，为周围 1 格内的友方单位与建筑恢复 20 点生命。", "repair_station", 115, 3, 4, 65, 0, 1, [], false, false, 0, 0, true, 20)
	s["collector_h"] = _structure("collector_h", "前线采集器", HUMAN, "由工兵在资源点上修建的采集器。每回合为远征军采集该资源点的产出；若被摧毁，资源点会重新变为中立。", "collector", 130, 2, 4, 0, 0, 0, [], false, false, 0, 0, false, 0, "", true)
	# ---------------- 星辉议会 ----------------
	s["core_e"] = _structure("core_e", "月辉枢纽", ELF, "奥斯塔特城的月辉能源中枢，也是星辉守军的指挥节点。被毁后守军将失去指挥。", "nexus_e", 300, 5, 4, 0, 0, 0, ["lorekeeper"], true)
	s["altar_e"] = _structure("altar_e", "咏星祭坛", ELF, "训练月刃舞者与巡林手的祭坛，也会持续派出增援。", "altar_e", 165, 3, 4, 90, 0, 1, ["dancer", "ranger"])
	s["grove_e"] = _structure("grove_e", "古树圣所", ELF, "训练星火法师与森灵巨像的圣所。", "grove_e", 190, 4, 3, 135, 0, 1, ["mage", "ent"])
	s["tower_e"] = _structure("tower_e", "月辉塔", ELF, "每回合结束时自动攻击 3 格内的一名敌方单位。", "tower_e", 110, 3, 5, 75, 0, 1, [], false, true, 3, 22)
	s["fountain_e"] = _structure("fountain_e", "灵泉", ELF, "我方回合开始时，为周围 1 格内的友方单位与建筑恢复 18 点生命。", "fountain_e", 110, 3, 4, 65, 0, 1, [], false, false, 0, 0, true, 18)
	s["bastion_e"] = _structure("bastion_e", "星辉壁垒", ELF, "加固的星辉防御壁垒，自动攻击 3 格内的敌人；壁垒开启的护盾会让 2 格内的星辉单位受到的伤害降低 12%。", "bastion_e", 230, 4, 3, 0, 0, 0, [], false, true, 3, 24, false, 0, "", false, 2, 0.88)
	s["prism_e"] = _structure("prism_e", "月棱重炮台", ELF, "星辉守军的远程防御炮台，射程达到 4 格，是进攻月辉枢纽前必须拔除的火力点。", "prism_e", 160, 3, 6, 0, 0, 0, [], false, true, 4, 30)
	return s

# ---------------------------------------------------------------------------
# 地图：奥斯塔特废墟
# ---------------------------------------------------------------------------

static func _build_maps() -> Dictionary:
	var m := {}
	m["austat"] = {
		"id": "austat", "name": "奥斯塔特 · 废墟", "biome": "ruins", "cols": 28, "rows": 18,
		"rows_data": [
			"mm............ww............",
			"m.............wwf........m..",
			".....h...f.....ww.f...m..f..",
			".....f.....h...sssh..f.m....",
			"...f.......m.mwfw.....fh....",
			".....h...f.ttfwwf.h.........",
			"...h..f...t..fhft.....o..f..",
			"....hf.o...tfwwf.t..h...f.m.",
			"......h..fthhsfft..o...f....",
			"..m.f...o..tffshhtf..h...f..",
			".m.f...h.ft.fwwft...o.fh....",
			"..f..o.....tfhf..t...f..h...",
			".........h.fwwftt.f...h.....",
			"....hf.....wfwm.m.......f...",
			"....m.f..hsss...h.....f.....",
			"..f..m...f.ww.....f...h.....",
			"..m........fww.............m",
			"............ww............mm"
		],
		"core_h": Vector2i(3, 8), "core_e": Vector2i(24, 9),
		"starts_h": [Vector2i(2, 8), Vector2i(4, 8), Vector2i(3, 9), Vector2i(2, 10)],
		"starts_e": [Vector2i(25, 8), Vector2i(25, 11), Vector2i(23, 9)],
		"nodes": [
			{"pos": Vector2i(5, 4), "kind": "scrap", "owner": NEUTRAL},
			{"pos": Vector2i(22, 13), "kind": "scrap", "owner": NEUTRAL},
			{"pos": Vector2i(8, 14), "kind": "scrap", "owner": NEUTRAL},
			{"pos": Vector2i(19, 3), "kind": "scrap", "owner": NEUTRAL},
			{"pos": Vector2i(12, 6), "kind": "scrap", "owner": NEUTRAL},
			{"pos": Vector2i(15, 11), "kind": "scrap", "owner": NEUTRAL},
			{"pos": Vector2i(14, 3), "kind": "scrap", "owner": NEUTRAL},
			{"pos": Vector2i(13, 14), "kind": "scrap", "owner": NEUTRAL},
			{"pos": Vector2i(6, 10), "kind": "aether", "owner": NEUTRAL},
			{"pos": Vector2i(21, 7), "kind": "aether", "owner": NEUTRAL},
			{"pos": Vector2i(15, 16), "kind": "aether", "owner": NEUTRAL},
			{"pos": Vector2i(12, 1), "kind": "aether", "owner": NEUTRAL}
		],
		"barracks_h": Vector2i(4, 6), "barracks_e": Vector2i(22, 8),
		"turret_h": Vector2i(5, 8), "turret_e": Vector2i(21, 10),
		"defenses_e": [
			{"def_id": "bastion_e", "pos": Vector2i(18, 7)},
			{"def_id": "bastion_e", "pos": Vector2i(18, 11)},
			{"def_id": "prism_e", "pos": Vector2i(21, 5)},
			{"def_id": "prism_e", "pos": Vector2i(20, 14)}
		],
		"boss_h": Vector2i(-1, -1), "boss_e": Vector2i(-1, -1)
	}
	return m

# ---------------------------------------------------------------------------
# 战役：只有一场，一张地图
# ---------------------------------------------------------------------------

static func _build_missions() -> Array:
	return [
		{
			"index": 0, "map": "austat", "chapter": "战役 01", "reward": 0,
			"start_gears": 550, "start_aether": 6, "pop_cap": 12, "enemy_pop_cap": 4,
			"objective": OBJ_DESTROY_CORE, "hold_needed": 0, "hold_rounds": 0,
			"extra_barracks": true, "extra_turret": true, "boss": false,
			"enemy_core_hp_mul": 1.0, "enemy_core_first": 3, "enemy_core_every": 4,
			"enemy_barracks_first": 4, "enemy_barracks_every": 5,
			"human": {
				"name": "奥斯塔特 · 废墟", "tagline": "建立前线基地，摧毁月辉枢纽",
				"story": "公元 2107 年，人类联合远征军的登陆艇降落在精灵世界。奥斯塔特，这座曾属于星辉议会的城市，如今只剩坍塌的高塔、被藤蔓吞没的广场和仍在运转的月辉枢纽。城东部署着星辉壁垒与月棱重炮台，月辉塔也在城防线上自动开火。建立前线基地，清剿城中的星辉守军，摧毁城东的月辉枢纽，为后续舰队打开通道。",
				"tips": "先派工兵到附近的资源点旁使用「修建采集器」，采集器会直接建成并开始产出；工兵也能抢修前线建筑。地图上分布着多个中立的合金残骸与能源井，敌方的游击单位会来破坏采集器。战壕能挡住大量远程火力，钟楼高台提供射程与伤害加成，被两个以上敌方单位贴身围住的部队会受到额外伤害。步兵不适合拆建筑，炮手、攻城坦克与轨道炮火才能有效摧毁敌方工事。部队击杀敌人会获得经验，晋升为老兵乃至王牌后可解锁每个兵种专属的王牌技能。"
			},
			"elf": {
				"name": "奥斯塔特 · 废墟", "tagline": "守住月辉枢纽",
				"story": "人类远征军降落在奥斯塔特废墟。",
				"tips": "守住月辉枢纽。"
			}
		}
	]

# ---------------------------------------------------------------------------
# 敌方增援配置
# ---------------------------------------------------------------------------

static func enemy_spawn_pool(faction: int, _mission_index: int = 0) -> Array:
	if faction == ELF:
		return ["dancer", "ranger", "dancer", "ranger", "lorekeeper"]
	return ["mgunner", "scout", "mgunner", "medic_drone"]

static func hold_brief() -> String:
	return "让至少 3 处资源点处于我方控制之下。连续守住 2 个回合即可获胜。"

static func starter_order(faction: int) -> Array:
	return starter_unit_ids(faction)

static func maps_count() -> int:
	return MAPS.size()

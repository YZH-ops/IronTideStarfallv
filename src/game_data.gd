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
	"float_bridge": {"name": "工兵浮桥", "cost": 1, "passable": true, "desc": "工兵架设的浮桥，步兵与轻型单位可以通过；坦克、茶壶与泰坦等重型装甲无法驶上浮桥。"},
	"mountain": {"name": "坍塌建筑", "cost": 99, "passable": false, "desc": "无法通行，并阻挡远程攻击的视线。"}
}

const CHAR_TO_TERRAIN := {
	".": "plain", "f": "forest", "h": "hill", "o": "highpoint", "t": "trench", "w": "water", "s": "shallow", "b": "float_bridge", "m": "mountain"
}

const ROLE_NAMES := {
	"melee": "近战", "ranged": "远程", "support": "辅助", "artillery": "火力",
	"heavy": "重装", "boss": "统帅"
}

const ROLE_PRIORITY := ["support", "artillery", "ranged", "melee", "heavy", "boss"]

const UPGRADES := []
const FINAL_SOLUTION_COST := {"gears": 700, "aether": 150}
const FLOAT_BRIDGE_COST := 20
const DEMOLITION_COST := 110

const CAMPAIGNS := {
	"human": {
		"faction": 1,
		"name": "人类远征军",
		"war_title": "奥斯塔特 2107",
		"motto": "以钢铁与数据，夺回明日",
		"kicker": "近未来科技 · 联合远征群",
		"short": "公元 2107 年，人类联合远征军降落在精灵世界的奥斯塔特城废墟。你只有一张地图、一座前线基地和一支混编小队：建立补给线，生产多兵种部队，摧毁城东的月辉枢纽。",
		"long": "公元 2107 年，人类联合远征军的轨道登陆舰降落在精灵世界。奥斯塔特——星辉议会曾经最辉煌的城市——如今只剩下坍塌的高塔、被藤蔓吞没的广场与仍在运转的月辉枢纽。远征军必须沿轨道登陆点、银叶大道、中央运河断桥与月辉外庭推进，建立前线基地并摧毁月辉枢纽。人类可以研究无人战术、磁暴与燃烧武器、高级武器计划与最终方案，投入战术无人机、电子鸟、磁暴步兵、纵火者、茶壶、黑狐与泰坦；星辉守军则祭出亡灵法师、混沌法师、神射法师、雷电法师、月钢守卫、星界游骑与可建造 BOSS「星穹巨像」。",
		"features": [
			"工兵修建采集器与浮桥，王牌工兵可以直接爆破敌方建筑",
			"轨道科技中心研究四项科技，解锁无人战术、磁暴、曲射与黑狐",
			"最终方案：消耗海量资源投放泰坦，终极兵种无视地形影响",
			"精灵新兵种与亡者召唤、范围火球、直线贯穿、雷电压制",
			"星穹圣所启动可建造 BOSS 星穹巨像，城市废墟地标构成连续战役叙事"
		],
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
		"long": "星辉议会的守军仍盘踞在奥斯塔特废墟，以月辉枢纽、星穹圣所和城东防线阻挡人类远征军。",
		"features": ["月刃舞者", "巡林手", "星火法师", "亡灵法师与骸骨召唤", "星穹圣所与星穹巨像"],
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
static var TECHS: Dictionary = _build_techs()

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
		return ["workshop_h", "turret_h", "repair_h", "heavy_h", "tech_h"]
	return ["altar_e", "tower_e", "fountain_e", "grove_e", "sanctum_e"]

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

static func get_tech_def(tech_id: String) -> Dictionary:
	return TECHS.get(tech_id, {})

static func tech_unlock_name(tech_id: String) -> String:
	return str(get_tech_def(tech_id).get("name", tech_id))

static func get_unit_tech_requirement(def_id: String) -> String:
	return str(get_unit_def(def_id).get("require_tech", ""))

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
		"战壕能挡住远程火力，钟楼高台能增加射程与伤害；拆建筑请交给炮手、坦克和轨道炮火，普通步兵的枪弹很难拆掉工事。士兵击杀敌人会晋升，成为王牌后就能解锁兵种专属的王牌技能。",
		"我把旧城划成了一条推进路线：西侧的轨道登陆点、横贯城区的银叶大道、被运河切断的中央断桥、月辉外庭，最后是月辉枢纽。地图上的旧城注记会随着部队靠近逐个亮起，沿途也会留下战地记录。",
		"轨道科技中心可以研究无人战术、磁暴与燃烧武器、高级武器计划，以及最终方案。战术无人机能无视地形和单位穿行，电子鸟静止时隐身；磁暴步兵、纵火者、茶壶和黑狐都在对应科技完成后解锁。研究最终方案后，消耗海量合金与能源就能请求近地轨道中枢投放泰坦。",
		"星辉议会也补充了新兵种：亡灵法师能召唤骸骨士兵，混沌法师投掷范围火球，神射法师的魔矢会贯穿直线，雷电法师会让被命中的单位下一回合少一点行动力且无法移动。城东的星穹圣所还会启动可建造的 BOSS「星穹巨像」。"
	]

static func ai_briefing_lines() -> Array:
	return [
		"指挥官，前方就是奥斯塔特废墟。轨道侦察已经标出了月辉枢纽的位置，但城东的具体防线还被迷雾遮着，需要侦察兵靠近确认。",
		"根据旧情报，敌方有咏星祭坛、月辉塔，还有两座星辉壁垒和两座月棱重炮台。壁垒的护盾会让附近的星辉单位更耐打，建议先用炮火或坦克拆掉它们。",
		"战区里有十二处中立资源点，具体位置要派人探出来。侦察兵视野最远，先让她带路找到资源点，再派工兵去相邻位置使用「修建采集器」；采集器是我们唯一的补给来源，敌方游击兵也会来破坏它们。",
		"城东的星穹圣所是星辉的新高阶建筑。它会持续派出精英部队，并在一段时间后启动星穹巨像。如果推进太慢，我们会在月辉外庭面对一台移动缓慢、火力惊人的构装体；当然，也可以抢先拆掉圣所。",
		"资源点附近的建筑如果会堵住步兵通路，系统会直接拒绝建造。资源点本身可以通行，但采集器一旦建成就会占住那格；把路修在关键通道上之前，最好先确认还有第二条路。",
		"别忘了利用战壕和钟楼高台，也别让部队被两个以上的敌人贴身围住。准备好了就下令吧，我会在线上。"
	]

static func ai_victory_line() -> String:
	return "指挥官，月辉枢纽的信号……消失了。我们真的做到了。谢谢你愿意相信我。"

static func ai_defeat_line() -> String:
	return "指挥官，前线指挥中心的信号断了。先撤下来吧——我会陪你把这场仗重新打回来。"

static func ai_tip_line() -> String:
	return "先派侦察兵探明基地附近的资源点，再让工兵去修采集器并补步兵营房；机枪兵守住正面，炮手和狙击手借助掩体与高台。资源足够后尽早建轨道科技中心，研究无人战术与电磁武器，并用最终方案把泰坦投到月辉外庭。"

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
	var engineer_bridge := _skill("架设浮桥", "消耗 1 行动点与 20 合金，在相邻一格的水面上架设浮桥。步兵、机械猎犬与轻型单位可以通过浮桥；坦克、茶壶和泰坦等重型装甲无法驶上浮桥。", 1, 0, 1, 1, 0.0, "tile", "build_bridge", 0, false, false, "build", false, 20)
	var engineer_demolish := _skill("特种爆破", "王牌技能：消耗 1 行动点与 110 合金，在射程 1 内的一座敌方建筑上部署炸药包，将其直接炸毁。冷却 3 回合。", 1, 3, 1, 1, 0.0, "enemy", "demolish_structure", 0, false, false, "demolish", true, 110)
	u["engineer"] = _unit("engineer", "工兵", "战地工程", HUMAN, "support", "携带扳手、焊枪与折叠工程臂的工兵。他可以在资源点上修建采集器、在水面架设浮桥，并在晋升王牌后执行特种爆破。工兵血量与移动力都较低，需要步兵掩护。", "engineer", 52, 12, 1, 3, 1, 2, 4, 1, 45, 0, 1, "core_h", [
		_basic("shot", 1, 2, false, false, "自卫冲锋枪"),
		engineer_build,
		engineer_bridge,
		_ace_skill("紧急抢修", "王牌技能：消耗 1 行动点，为射程 2 内的一名受伤友方单位或建筑恢复 85 点生命。冷却 2 回合。", 1, 2, 1, 2, 85.0, "ally", "heal", 0, false, false, "heal"),
		engineer_demolish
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
	# ---------------- 人类远征军：轨道科技与最终方案 ----------------
	u["tactical_drone"] = _unit("tactical_drone", "战术无人机", "穿透突击", HUMAN, "ranged", "小型武装无人机。可以越过任何地形、穿过单位和建筑飞行，停在任意未被占用的格子上；机载武器无视视线遮挡，但无法与其他单位重叠。", "tactical_drone", 55, 20, 1, 7, 1, 3, 6, 1, 80, 15, 1, "tech_h", [
		_basic("shot", 1, 3, true, true, "机载速射炮"),
		_skill("掠袭扫射", "消耗 1 行动点，进行一轮俯冲扫射：射程 1-4，造成 135% 攻击伤害并无视视线阻挡。冷却 2 回合。", 1, 2, 1, 4, 1.35, "enemy", "damage", 0, true, true, "shot"),
		_ace_skill("掠食者齐射", "王牌技能：消耗 1 行动点，向射程 1-5 的一名敌人倾泻机载导弹，造成 180% 攻击伤害并无视视线阻挡。冷却 3 回合。", 1, 3, 1, 5, 1.8, "enemy", "damage", 0, true, true, "shot")
	])
	u["tactical_drone"]["require_tech"] = "tech_drone"
	u["tactical_drone"]["ignores_terrain"] = true
	u["tactical_drone"]["ignores_occupancy"] = true
	u["tactical_drone"]["ignore_terrain_debuff"] = true
	u["tactical_drone"]["bridge_blocked"] = false
	u["electronic_bird"] = _unit("electronic_bird", "电子鸟", "静默侦察", HUMAN, "support", "轻量电子侦察鸟。无法攻击，拥有 3 格视野；静止不动时隐身，只有敌人靠近到 1 格内才会显形。每次移动都会暂时暴露。", "electronic_bird", 42, 0, 0, 7, 0, 0, 3, 1, 55, 10, 1, "tech_h", [
		_skill("静默巡航", "消耗 1 行动点，立刻重新进入隐匿状态：即使本回合移动过，只要敌人不在 1 格内就会重新隐身。冷却 2 回合。", 1, 2, 0, 0, 0.0, "self", "vanish", 0, false, false, "emp")
	])
	u["electronic_bird"]["require_tech"] = "tech_drone"
	u["electronic_bird"]["stealth_static"] = true
	u["electronic_bird"]["cannot_attack"] = true
	u["electronic_bird"]["fixed_vision"] = true
	var emp_skill := _skill("磁暴脉冲", "消耗 1 行动点，向射程 2-5 内的一块区域投射电磁脉冲，影响目标周围 4 格内的所有单位：这些单位下回合无法移动。范围内的敌方防御建筑会瘫痪 2 个回合。磁暴步兵每回合只能发动一次攻击。冷却 2 回合。", 1, 2, 2, 5, 0.0, "tile", "emp", 4, true, false, "emp")
	emp_skill["attacks"] = true
	u["emp_trooper"] = _unit("emp_trooper", "磁暴步兵", "电磁压制", HUMAN, "support", "背负脉冲线圈的特种步兵。每回合只能攻击一次；磁暴脉冲会让区域内所有单位暂时失去移动能力，并使敌方防御工事瘫痪。", "emp_trooper", 72, 22, 2, 3, 1, 3, 5, 2, 90, 25, 2, "workshop_h", [
		_basic("emp", 1, 3, false, false, "电磁步枪"), emp_skill,
		_ace_skill("电磁风暴", "王牌技能：消耗 1 行动点，向射程 2-6 内的一块区域投射强化磁暴，影响目标周围 5 格内的所有单位与防御建筑。冷却 3 回合。", 1, 3, 2, 6, 0.0, "tile", "emp", 5, true, false, "emp")
	])
	u["emp_trooper"]["require_tech"] = "tech_emp"
	u["emp_trooper"]["attack_limit"] = 1
	var fire_bolt := _skill("燃烧瓶", "消耗 1 行动点，向射程 1-2 内的一块区域投掷燃烧瓶，对中心及周围 1 格内的所有敌人造成 70% 攻击伤害。对建筑与轻护甲单位伤害更高。冷却 2 回合。", 1, 2, 1, 2, 0.7, "tile", "damage", 1, false, true, "fire")
	fire_bolt["bonus_structure"] = 2.2
	fire_bolt["bonus_light"] = 1.5
	var fire_storm := _ace_skill("炼狱风暴", "王牌技能：消耗 2 行动点，向射程 1-3 内的一块区域喷射烈焰，对中心及周围 2 格内的所有敌人造成 90% 攻击伤害。对建筑与轻护甲单位伤害更高。冷却 4 回合。", 2, 4, 1, 3, 0.9, "tile", "damage", 2, false, true, "fire")
	fire_storm["bonus_structure"] = 2.2
	fire_storm["bonus_light"] = 1.5
	u["firebug"] = _unit("firebug", "纵火者", "近距炽焰", HUMAN, "melee", "扛着燃料罐与喷火器的突击兵。攻击距离只有 1 格，但火焰对敌方建筑和轻护甲单位有额外杀伤。", "firebug", 68, 30, 1, 4, 1, 1, 4, 1, 70, 15, 1, "workshop_h", [
		_basic("fire", 1, 1, false, true, "火焰喷射器"), fire_bolt, fire_storm
	])
	u["firebug"]["require_tech"] = "tech_emp"
	for fsk in u["firebug"]["skills"]:
		fsk["bonus_structure"] = 2.2
		fsk["bonus_light"] = 1.5
	var teapot_fire := _skill("曲射校射", "消耗 2 行动点，向射程 3-7 内的一块区域进行曲射校射。茶壶会原地引导 1 回合，炮弹在我方下个回合开始时落下，对中心及周围 1 格内的所有敌人造成 110% 攻击伤害。无法直接攻击。", 2, 0, 3, 7, 1.1, "tile", "delayed_barrage", 1, false, true, "artillery")
	var teapot_ace := _ace_skill("弹幕覆盖", "王牌技能：消耗 2 行动点，向射程 3-8 内的一块区域进行覆盖校射。炮弹在我方下个回合开始时落下，对中心及周围 2 格内的所有敌人造成 130% 攻击伤害。冷却 4 回合。", 2, 4, 3, 8, 1.3, "tile", "delayed_barrage", 2, false, true, "artillery")
	var teapot_guard := _skill("固定阵地", "消耗 1 行动点进入防御姿态，受到的所有伤害降低 35%。", 1, 2, 0, 0, 0.0, "self", "guard", 0, false, false, "guard")
	u["teapot"] = _unit("teapot", "茶壶", "曲射坦克", HUMAN, "artillery", "安装大口径曲射炮管的试验坦克。射程高于主战坦克，但血量和装甲更薄，无法直接攻击，需要先引导一回合才能让炮弹落到目标区域。", "teapot", 105, 46, 3, 3, 3, 7, 3, 3, 120, 20, 2, "heavy_h", [
		teapot_fire, teapot_guard, teapot_ace
	])
	u["teapot"]["require_tech"] = "tech_advanced"
	u["teapot"]["attack_limit"] = 1
	u["teapot"]["bridge_blocked"] = true
	var fox_shot := _basic("pierce", 2, 6, false, true, "反器材步枪")
	fox_shot["bonus_structure"] = 2.2
	fox_shot["bonus_armored"] = 1.5
	var fox_ap := _skill("钨芯穿甲弹", "消耗 1 行动点，射出一发钨芯穿甲弹：射程 2-7，造成 150% 攻击伤害并无视掩体。对建筑与重甲目标伤害更高。冷却 2 回合。", 1, 2, 2, 7, 1.5, "enemy", "damage", 0, false, true, "pierce")
	fox_ap["bonus_structure"] = 2.2
	fox_ap["bonus_armored"] = 1.5
	var fox_ace := _ace_skill("斩首射击", "王牌技能：消耗 1 行动点，对射程 2-7 的一名敌人进行斩首射击，造成 190% 攻击伤害并无视掩体。对建筑与重甲目标伤害更高。冷却 3 回合。", 1, 3, 2, 7, 1.9, "enemy", "damage", 0, false, true, "pierce")
	fox_ace["bonus_structure"] = 2.2
	fox_ace["bonus_armored"] = 1.5
	u["black_fox"] = _unit("black_fox", "黑狐", "反器材王牌", HUMAN, "ranged", "身穿黑色光学迷彩的高科技射手，出生即为王牌。配备反器材步枪，对敌方建筑和装甲单位伤害更高，是昂贵但致命的精确打击力量。", "black_fox", 95, 44, 3, 4, 2, 6, 6, 3, 150, 40, 2, "tech_h", [
		fox_shot, fox_ap, fox_ace
	])
	u["black_fox"]["require_tech"] = "tech_advanced"
	u["black_fox"]["start_rank"] = 2
	u["titan"] = _unit("titan", "泰坦", "最终方案", HUMAN, "boss", "由近地轨道中枢投放的重型作战机器人。攻击力、护甲与血量极高，移动缓慢；无视地形移动消耗与地形带来的负面效果，但无法通过深水、坍塌建筑与工兵浮桥。", "titan", 360, 76, 6, 3, 2, 5, 4, 6, 0, 0, 0, "", [
		_basic("artillery", 2, 5, false, true, "泰坦轨道炮"),
		_skill("镇压脉冲", "消耗 1 行动点，向射程 1-4 内的一块区域释放震荡脉冲，对中心及周围 1 格内的所有敌人造成 100% 攻击伤害并无视掩体。冷却 2 回合。", 1, 2, 1,4, 1.0, "tile", "damage", 1, false, true, "artillery"),
		_ace_skill("轨道裁决", "王牌技能：消耗 2 行动点，呼叫轨道裁决，对射程 2-6 内中心及周围 2 格内的所有敌人造成 140% 攻击伤害并无视掩体。冷却 4 回合。", 2, 4, 2, 6, 1.4, "tile", "damage", 2, false, true, "artillery")
	], true)
	u["titan"]["ignores_terrain_cost"] = true
	u["titan"]["ignore_terrain_debuff"] = true
	u["titan"]["bridge_blocked"] = true
	u["titan"]["start_rank"] = 2
	# ---------------- 星辉议会（敌方守军） ----------------
	var breath := _skill("生命之息", "消耗 1 行动点，为射程 2 内的一名受伤友方单位或建筑恢复 42 点生命。冷却 1 回合。", 1, 1, 1, 2, 42.0, "ally", "heal", 0, false, false, "heal")
	u["lorekeeper"] = _unit("lorekeeper", "林语者", "自然祭司", ELF, "support", "倾听古树低语的祭司，用生命魔法维系战线。", "lorekeeper", 58, 10, 1, 4, 1, 2, 5, 1, 45, 0, 1, "core_e", [
		_basic("nature_shot", 1, 2, false, false, "荆棘弹"),
		breath,
		_ace_skill("星辉祷言", "王牌技能：消耗 1 行动点，为射程 3 内的一名受伤友方单位或建筑恢复 85 点生命。冷却 2 回合。", 1, 2, 1, 3, 85.0, "ally", "heal", 0, false, false, "heal")
	])
	var moon_slash := _skill("月影连斩", "消耗 1 行动点，化作月影连续斩击，造成 150% 攻击伤害。冷却 2 回合。", 1, 2, 1, 1, 1.5, "enemy", "damage", 0, false, false, "slash")
	u["dancer"] = _unit("dancer", "月刃舞者", "迅捷刺客", ELF, "melee", "步伐轻盈的双刃舞者，全场最快的精灵单位，擅长穿过地形直取敌方后排。", "dancer", 72, 26, 1, 6, 1, 1, 5, 1, 60, 0, 1, "altar_e", [
		_basic("slash", 1, 1, false, false, "月刃斩击"), moon_slash,
		_ace_skill("月蚀乱舞", "王牌技能：消耗 1 行动点，扑向射程 1-2 的一名敌人连续斩击，造成 190% 攻击伤害。冷却 2 回合。", 1, 2, 1, 2, 1.9, "enemy", "damage", 0, false, false, "slash")
	])
	var cloud_arrow := _skill("穿云箭", "消耗 1 行动点，射出一支贯穿云霭的利箭：射程 +1，造成 150% 攻击伤害，无视森林掩体。冷却 2 回合。", 1, 2, 1, 4, 1.5, "enemy", "damage", 0, false, true, "pierce")
	u["ranger"] = _unit("ranger", "巡林手", "神射手", ELF, "ranged", "森林是她的瞄准镜。她能在极远处取走敌人的性命，再消失在树影中。", "ranger", 50, 22, 0, 4, 1, 3, 8, 1, 60, 0, 1, "altar_e", [
		_basic("shot", 1, 3, false, false, "长弓射击"), cloud_arrow,
		_ace_skill("贯月一矢", "王牌技能：消耗 1 行动点，对射程 2-6 的一名敌人射出贯穿箭，造成 190% 攻击伤害并无视掩体。冷却 3 回合。", 1, 3, 2, 6, 1.9, "enemy", "damage", 0, false, true, "pierce")
	])
	var starfall := _skill("星陨术", "消耗 2 行动点，召唤星辉坠落于射程 4 内的一块区域，对中心及周围 1 格内的所有敌人造成 90% 攻击伤害。冷却 3 回合。", 2, 3, 1, 4, 0.9, "tile", "damage", 1, false, false, "starfall")
	u["mage"] = _unit("mage", "星火法师", "奥术师", ELF, "artillery", "以星辰为引的施法者，能用一场小型流星雨改写战局。", "mage", 54, 24, 0, 3, 1, 3, 6, 2, 100, 1, 2, "grove_e", [
		_basic("magic", 1, 3, false, false, "星火弹"), starfall,
		_ace_skill("星陨风暴", "王牌技能：消耗 2 行动点，在射程 2-6 内召唤星陨风暴，对中心及周围 2 格内的所有敌人造成 115% 攻击伤害。冷却 4 回合。", 2, 4, 2, 6, 1.15, "tile", "damage", 2, false, false, "starfall")
	])
	var quake := _skill("根须震击", "消耗 2 行动点，唤醒脚下盘根，对自身周围 1 格内的所有敌人造成 90% 攻击伤害。冷却 3 回合。", 2, 3, 0, 0, 0.9, "self", "damage", 1, false, false, "quake")
	u["ent"] = _unit("ent", "森灵巨像", "古树守卫", ELF, "heavy", "被月光唤醒的远古守卫，它移动极为缓慢，但每一条根须都蕴含着愤怒。", "ent", 128, 32, 3, 2, 1, 1, 3, 2, 125, 2, 2, "grove_e", [
		_basic("slash", 1, 1, false, false, "枝干重击"), quake,
		_ace_skill("万根崩裂", "王牌技能：消耗 2 行动点，唤醒周围 2 格内的根须，对所有敌人造成 120% 攻击伤害。冷却 4 回合。", 2, 4, 0, 0, 1.2, "self", "damage", 2, false, false, "quake")
	])
	var eclipse := _skill("月蚀星陨", "消耗 2 行动点，将月蚀之力轰向射程 4 内的一块区域，对中心及周围 1 格内的所有敌人造成 100% 攻击伤害。冷却 2 回合。", 2, 2, 1, 4, 1.0, "tile", "damage", 1, false, false, "starfall")
	var moon_heal := _skill("月辉治愈", "消耗 1 行动点，为射程 3 内的一名受伤友方单位或建筑恢复 45 点生命。冷却 2 回合。", 1, 2, 1, 3, 45.0, "ally", "heal", 0, false, false, "heal")
	u["priestess"] = _unit("priestess", "星辉祭司", "月辉守护者", ELF, "boss", "盘踞在奥斯塔特月辉枢纽前的星辉祭司。", "mage", 150, 28, 2, 4, 1, 3, 6, 2, 0, 0, 0, "", [
		_basic("magic", 1, 3, false, false, "月辉弹"), eclipse, moon_heal,
		_ace_skill("月蚀湮灭", "王牌技能：消耗 2 行动点，向射程 1-5 的一块区域倾泻月蚀，对中心及周围 2 格内所有敌人造成 125% 攻击伤害。冷却 4 回合。", 2, 4, 1, 5, 1.25, "tile", "damage", 2, false, false, "starfall")
	], true)
	# ---------------- 星辉议会：可建造的 BOSS 与高等兵种 ----------------
	var raise_dead := _skill("亡者归来", "消耗 2 行动点，召唤 2 名骸骨士兵到周围 1 格内的空闲位置。冷却 3 回合。", 2, 3, 0, 0, 0.0, "self", "summon", 1, false, false, "necro")
	raise_dead["summon_id"] = "skeleton"
	raise_dead["summon_count"] = 2
	raise_dead["summon_radius"] = 1
	var raise_legion := _ace_skill("尸潮", "王牌技能：消耗 2 行动点，召唤 3 名骸骨士兵到周围 1 格内的空闲位置。冷却 4 回合。", 2, 4, 0, 0, 0.0, "self", "summon", 1, false, false, "necro")
	raise_legion["summon_id"] = "skeleton"
	raise_legion["summon_count"] = 3
	raise_legion["summon_radius"] = 1
	u["necromancer"] = _unit("necromancer", "亡灵法师", "亡者召集者", ELF, "support", "披着破旧祭袍的亡灵术士。能用枯骨与残魂召唤骸骨士兵，持续补充战线。", "necromancer", 56, 15, 0, 3, 1, 3, 5, 2, 90, 20, 1, "sanctum_e", [
		_basic("magic", 1, 3, false, false, "枯萎箭"), raise_dead, raise_legion
	])
	u["skeleton"] = _unit("skeleton", "骸骨士兵", "亡灵召唤物", ELF, "melee", "由亡灵法术驱动的骸骨战士，生命脆弱但数量众多。", "skeleton", 26, 12, 0, 3, 1, 1, 3, 1, 0, 0, 0, "", [
		_basic("slash", 1, 1, false, false, "骨爪")
	])
	u["skeleton"]["summon_only"] = true
	u["chaos_mage"] = _unit("chaos_mage", "混沌法师", "范围火球", ELF, "artillery", "把不稳定的混沌能量压缩成火球的法师。火球会吞没目标区域内的所有敌人。", "chaos_mage", 58, 28, 0, 3, 1, 4, 6, 2, 100, 20, 1, "sanctum_e", [
		_basic("magic", 1, 3, false, false, "混沌弹"),
		_skill("混乱火球", "消耗 2 行动点，向射程 4 内的一块区域投掷混沌火球，对中心及周围 1 格内的所有敌人造成 105% 攻击伤害。冷却 2 回合。", 2, 2, 1, 4, 1.05, "tile", "damage", 1, false, false, "fire"),
		_ace_skill("混沌风暴", "王牌技能：消耗 2 行动点，向射程 5 内的一块区域引爆混沌风暴，对中心及周围 2 格内的所有敌人造成 125% 攻击伤害。冷却 4 回合。", 2, 4, 1, 5, 1.25, "tile", "damage", 2, false, false, "fire")
	])
	u["astral_marksman"] = _unit("astral_marksman", "神射法师", "直线贯穿", ELF, "ranged", "把星辉凝聚成箭矢的狙击法师。射出的魔矢会贯穿一条直线上的所有敌人，射程内最多命中 5 格。", "astral_marksman", 58, 30, 0, 3, 1, 5, 6, 2, 100, 15, 1, "sanctum_e", [
		_basic("pierce", 1, 4, false, false, "星芒箭"),
		_skill("贯星魔矢", "消耗 2 行动点，向射程 1-5 内的一个方向射出贯穿魔矢，对直线上的所有敌人造成 100% 攻击伤害，最多贯穿 5 格。", 2, 2, 1, 5, 1.0, "tile", "pierce_line", 0, false, true, "pierce"),
		_ace_skill("贯穿齐射", "王牌技能：消耗 2 行动点，向射程 1-5 内的一个方向射出强化贯穿箭，对直线上的所有敌人造成 130% 攻击伤害，最多贯穿 5 格。冷却 4 回合。", 2, 4, 1, 5, 1.3, "tile", "pierce_line", 0, false, true, "pierce")
	])
	u["thunder_mage"] = _unit("thunder_mage", "雷电法师", "感电压制", ELF, "ranged", "操控雷暴的法师。被其攻击命中的单位，在下一回合会失去 1 点行动力并且无法移动。", "thunder_mage", 54, 26, 0, 3, 1, 4, 5, 2, 90, 20, 1, "sanctum_e", [
		_basic("lightning", 1, 4, false, false, "雷击"),
		_skill("雷暴", "消耗 2 行动点，向射程 4 内的一块区域释放雷暴，对中心及周围 1 格内的所有敌人造成 80% 攻击伤害；被命中的单位下一回合失去 1 点行动力且无法移动。冷却 2 回合。", 2, 2, 1, 4, 0.8, "tile", "damage", 1, false, false, "lightning"),
		_ace_skill("天罚", "王牌技能：消耗 2 行动点，对射程 5 内的一名敌人降下天罚，造成 150% 攻击伤害；目标下一回合失去 1 点行动力且无法移动。冷却 3 回合。", 2, 3, 1, 5, 1.5, "enemy", "damage", 0, false, false, "lightning")
	])
	u["thunder_mage"]["thunder_attacks"] = true
	u["moonsteel_guard"] = _unit("moonsteel_guard", "月钢守卫", "重装壁垒", ELF, "heavy", "身披月钢重甲的前线守卫。移动缓慢，但拥有厚重护甲与防御姿态，为后排法师挡住火力。", "moonsteel_guard", 125, 26, 3, 3, 1, 1, 4, 2, 110, 10, 1, "sanctum_e", [
		_basic("slash", 1, 1, false, false, "月钢斩"),
		_skill("月钢壁垒", "消耗 1 行动点进入防御姿态，受到的所有伤害降低 35%。", 1, 2, 0, 0, 0.0, "self", "guard", 0, false, false, "guard"),
		_ace_skill("月辉反击", "王牌技能：消耗 1 行动点，近身重击一名敌人，造成 160% 攻击伤害。冷却 2 回合。", 1, 2, 1, 1, 1.6, "enemy", "damage", 0, false, false, "slash")
	])
	u["astral_rider"] = _unit("astral_rider", "星界游骑", "高速游击", ELF, "ranged", "骑着星界坐骑的快速游击兵，机动性极高，适合贴近侧翼与袭击落单单位。", "astral_rider", 62, 24, 1, 7, 1, 2, 5, 1, 80, 10, 1, "sanctum_e", [
		_basic("shot", 1, 2, false, false, "星界短弓"),
		_skill("星步突袭", "消耗 1 行动点，突进到射程 1-3 的一名敌人身边并射击，造成 135% 攻击伤害。冷却 2 回合。", 1, 2, 1, 3, 1.35, "enemy", "damage", 0, false, false, "pierce"),
		_ace_skill("月影连射", "王牌技能：消耗 1 行动点，对射程 1-3 的一名敌人连续射击，造成 165% 攻击伤害。冷却 3 回合。", 1, 3, 1, 3, 1.65, "enemy", "damage", 0, false, true, "pierce")
	])
	u["astral_colossus"] = _unit("astral_colossus", "星穹巨像", "可建造 BOSS", ELF, "boss", "星穹圣所汇聚月辉与星界之力打造的战争巨像。它移动缓慢，却能用星穹光炮与星落轰击大片区域，是精灵阵营可建造的终极单位。", "astral_colossus", 260, 50, 4, 3, 2, 5, 6, 6, 300, 120, 3, "sanctum_e", [
		_basic("starfall", 2, 5, false, false, "星穹光炮"),
		_skill("星落", "消耗 2 行动点，向射程 2-6 内的一块区域召唤星落，对中心及周围 2 格内的所有敌人造成 110% 攻击伤害。冷却 3 回合。", 2, 3, 2, 6, 1.1, "tile", "damage", 2, false, false, "starfall"),
		_ace_skill("超新星", "王牌技能：消耗 2 行动点，向射程 2-6 内的一块区域引爆超新星，对中心及周围 2 格内的所有敌人造成 140% 攻击伤害。冷却 4 回合。", 2, 4, 2, 6, 1.4, "tile", "damage", 2, false, false, "starfall")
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
	u["tank"]["bridge_blocked"] = true
	u["ent"]["bridge_blocked"] = true
	u["astral_colossus"]["bridge_blocked"] = true
	u["tank"]["voice_profile"] = "tank"
	u["tank"]["callsign"] = "重锤"
	u["tank"]["crew"] = "车组：霍克·布伦南（男，39岁）等三人"
	u["medic_drone"]["voice_profile"] = "medic"
	u["medic_drone"]["callsign"] = "白鸽"
	u["medic_drone"]["crew"] = "白鸽 · 医疗支援 AI（女性声线）"
	u["tactical_drone"]["voice_profile"] = "hound"
	u["tactical_drone"]["callsign"] = "蜂鸟"
	u["tactical_drone"]["crew"] = "蜂鸟-02 · 武装侦察无人机（机械男声）"
	u["electronic_bird"]["voice_profile"] = "medic"
	u["electronic_bird"]["callsign"] = "信鸽"
	u["electronic_bird"]["crew"] = "信鸽 · 电子侦察鸟（电子女声）"
	u["emp_trooper"]["voice_profile"] = "engineer"
	u["emp_trooper"]["callsign"] = "雷隼"
	u["emp_trooper"]["crew"] = "雷隼（男，31岁）· 远征军电磁压制手"
	u["firebug"]["voice_profile"] = "grenadier"
	u["firebug"]["callsign"] = "灯笼"
	u["firebug"]["crew"] = "灯笼·罗西（女，27岁）· 纵火突击手"
	u["teapot"]["voice_profile"] = "tank"
	u["teapot"]["callsign"] = "茶壶"
	u["teapot"]["crew"] = "车组：茶壶-03（男，35岁）等四人"
	u["black_fox"]["voice_profile"] = "sniper"
	u["black_fox"]["callsign"] = "黑狐"
	u["black_fox"]["crew"] = "黑狐（男，36岁）· 反器材射手，出生即王牌"
	u["titan"]["voice_profile"] = "tank"
	u["titan"]["callsign"] = "泰坦"
	u["titan"]["crew"] = "轨道中枢投放 · 泰坦重型作战机体（战术 AI）"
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
	s["core_h"] = _structure("core_h", "前线指挥中心", HUMAN, "远征军的战术中枢。可以生产侦察兵、工兵与医疗无人机、建造基地设施，并调度雷达扫描与炮火支援。核心被毁即告战败。", "command_center", 280, 4, 4, 0, 0, 0, ["scout", "engineer", "medic_drone"], true)
	s["workshop_h"] = _structure("workshop_h", "步兵营房", HUMAN, "训练机枪兵、炮手、狙击手，以及解锁科技后的磁暴步兵与纵火者。", "barracks", 160, 3, 4, 90, 0, 1, ["mgunner", "grenadier", "sniper", "emp_trooper", "firebug"])
	s["heavy_h"] = _structure("heavy_h", "重装工厂", HUMAN, "组装机械猎犬与攻城坦克，并在高级武器计划完成后生产曲射坦克「茶壶」。", "factory", 180, 3, 3, 135, 0, 1, ["hound", "tank", "teapot"])
	s["tech_h"] = _structure("tech_h", "轨道科技中心", HUMAN, "远征军的高端科技建筑。可以研究无人战术、磁暴、高级武器与最终方案，并生产战术无人机、电子鸟和黑狐。", "orbital_lab", 150, 2, 4, 160, 40, 2, ["tactical_drone", "electronic_bird", "black_fox"])
	s["tech_h"]["researches"] = ["tech_drone", "tech_emp", "tech_advanced", "tech_final"]
	s["tech_h"]["is_tech_center"] = true
	s["turret_h"] = _structure("turret_h", "哨戒机炮", HUMAN, "每回合结束时自动炮击 3 格内的一名敌方单位。", "sentry", 105, 2, 5, 70, 0, 1, [], false, true, 3, 24)
	s["repair_h"] = _structure("repair_h", "战地维修站", HUMAN, "我方回合开始时，为周围 1 格内的友方单位与建筑恢复 20 点生命。", "repair_station", 105, 2, 4, 65, 0, 1, [], false, false, 0, 0, true, 20)
	s["collector_h"] = _structure("collector_h", "前线采集器", HUMAN, "由工兵在资源点上修建的采集器。每回合为远征军采集该资源点的产出；若被摧毁，资源点会重新变为中立。", "collector", 115, 2, 4, 0, 0, 0, [], false, false, 0, 0, false, 0, "", true)
	# ---------------- 星辉议会 ----------------
	s["core_e"] = _structure("core_e", "月辉枢纽", ELF, "奥斯塔特城的月辉能源中枢，也是星辉守军的指挥节点。被毁后守军将失去指挥。", "nexus_e", 260, 3, 4, 0, 0, 0, ["lorekeeper"], true)
	s["altar_e"] = _structure("altar_e", "咏星祭坛", ELF, "训练月刃舞者与巡林手的祭坛，也会持续派出增援。", "altar_e", 150, 2, 4, 90, 0, 1, ["dancer", "ranger"])
	s["grove_e"] = _structure("grove_e", "古树圣所", ELF, "训练星火法师与森灵巨像的圣所。", "grove_e", 170, 3, 3, 135, 0, 1, ["mage", "ent"])
	s["sanctum_e"] = _structure("sanctum_e", "星穹圣所", ELF, "星辉议会的高阶战争建筑。可以训练亡灵法师、混沌法师、神射法师、雷电法师、月钢守卫与星界游骑，并建造星穹巨像这位可建造的 BOSS 单位。", "sanctum_e", 180, 3, 4, 220, 90, 2, ["necromancer", "chaos_mage", "astral_marksman", "thunder_mage", "moonsteel_guard", "astral_rider", "astral_colossus"])
	s["sanctum_e"]["is_boss_center"] = true
	s["tower_e"] = _structure("tower_e", "月辉塔", ELF, "每回合结束时自动攻击 3 格内的一名敌方单位。", "tower_e", 100, 2, 5, 75, 0, 1, [], false, true, 3, 22)
	s["fountain_e"] = _structure("fountain_e", "灵泉", ELF, "我方回合开始时，为周围 1 格内的友方单位与建筑恢复 18 点生命。", "fountain_e", 100, 2, 4, 65, 0, 1, [], false, false, 0, 0, true, 18)
	s["bastion_e"] = _structure("bastion_e", "星辉壁垒", ELF, "加固的星辉防御壁垒，自动攻击 3 格内的敌人；壁垒开启的护盾会让 2 格内的星辉单位受到的伤害降低 12%。", "bastion_e", 190, 3, 3, 0, 0, 0, [], false, true, 3, 24, false, 0, "", false, 2, 0.88)
	s["prism_e"] = _structure("prism_e", "月棱重炮台", ELF, "星辉守军的远程防御炮台，射程达到 4 格，是进攻月辉枢纽前必须拔除的火力点。", "prism_e", 140, 2, 6, 0, 0, 0, [], false, true, 4, 30)
	return s

# ---------------------------------------------------------------------------
# 科技：在轨道科技中心研究，解锁新兵种与最终方案
# ---------------------------------------------------------------------------

static func _build_techs() -> Dictionary:
	var t := {}
	t["tech_drone"] = {
		"id": "tech_drone", "name": "无人战术协议", "faction": HUMAN,
		"desc": "解锁战术无人机与电子鸟。战术无人机可越过地形、单位与建筑移动和攻击；电子鸟静止时隐身，拥有 3 格视野。",
		"cost_gears": 140, "cost_aether": 30, "turns": 2, "requires": [],
		"unlocks": ["tactical_drone", "electronic_bird"], "ability": ""
	}
	t["tech_emp"] = {
		"id": "tech_emp", "name": "磁暴与燃烧武器", "faction": HUMAN,
		"desc": "解锁磁暴步兵与纵火者。磁暴步兵每回合只能攻击一次，可投射影响半径 4 格的电磁脉冲；纵火者以近距火焰克制建筑和轻护甲单位。",
		"cost_gears": 160, "cost_aether": 40, "turns": 2, "requires": [],
		"unlocks": ["emp_trooper", "firebug"], "ability": ""
	}
	t["tech_advanced"] = {
		"id": "tech_advanced", "name": "高级武器计划", "faction": HUMAN,
		"desc": "解锁曲射坦克「茶壶」与反器材王牌步兵「黑狐」。茶壶需要引导一回合才能让炮弹命中目标区域；黑狐出生即为王牌，对建筑与重甲目标伤害更高。",
		"cost_gears": 240, "cost_aether": 60, "turns": 2, "requires": [],
		"unlocks": ["teapot", "black_fox"], "ability": ""
	}
	t["tech_final"] = {
		"id": "tech_final", "name": "最终方案", "faction": HUMAN,
		"desc": "解锁战术指挥中的「最终方案」。在轨道科技中心仍在运转时，消耗巨额合金与能源，请求近地轨道中枢投放泰坦机器人；同一时间只能有一台泰坦。",
		"cost_gears": 420, "cost_aether": 100, "turns": 3, "requires": ["tech_advanced"],
		"unlocks": [], "ability": "final_solution"
	}
	return t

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
		"sanctum_e": Vector2i(23, 6),
		"defenses_e": [
			{"def_id": "bastion_e", "pos": Vector2i(18, 7)},
			{"def_id": "bastion_e", "pos": Vector2i(18, 11)},
			{"def_id": "prism_e", "pos": Vector2i(21, 5)},
			{"def_id": "prism_e", "pos": Vector2i(20, 14)}
		],
		"landmarks": [
			{"pos": Vector2i(3, 8), "name": "轨道登陆点", "kind": "landing", "radius": 2, "desc": "远征军登陆艇在奥斯塔特西侧犁出的焦黑坑地。补给舱还冒着白烟，破碎的楼板下能看到旧城的下水道。"},
			{"pos": Vector2i(9, 8), "name": "银叶大道", "kind": "street", "radius": 2, "desc": "贯穿旧城东西的主干道。倒塌的霓虹招牌、废弃车辆与开裂的沥青把路面切成一段段残骸。"},
			{"pos": Vector2i(14, 8), "name": "中央运河断桥", "kind": "bridge", "radius": 2, "desc": "曾经连接两岸的运河水道如今只剩下断裂的桥墩。工兵的浮桥能让步兵重新渡河，但重型装甲仍然需要绕行。"},
			{"pos": Vector2i(19, 7), "name": "月辉外庭", "kind": "plaza", "radius": 2, "desc": "月辉枢纽外围的守卫广场。星辉壁垒与月棱重炮台扼守在这里，把旧城的最后一段大道变成火力走廊。"},
			{"pos": Vector2i(23, 6), "name": "星穹圣所", "kind": "sanctum", "radius": 2, "desc": "星辉议会的高阶战争建筑。月辉与星界能量从倒塌的楼层间渗出，守军正在这里制造新的兵种与巨像。"},
			{"pos": Vector2i(24, 9), "name": "月辉枢纽", "kind": "nexus", "radius": 2, "desc": "奥斯塔特城的核心能源中枢。摧毁它，星辉守军就会失去指挥；但城防炮台和最后的守军不会轻易让它熄灭。"}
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
			"start_gears": 550, "start_aether": 6, "pop_cap": 24, "enemy_pop_cap": 10,
			"objective": OBJ_DESTROY_CORE, "hold_needed": 0, "hold_rounds": 0,
			"extra_barracks": true, "extra_turret": true, "boss": false,
			"extra_sanctum": true, "enemy_colossus_turn": 10,
			"enemy_core_hp_mul": 1.0, "enemy_core_first": 3, "enemy_core_every": 4,
			"enemy_barracks_first": 4, "enemy_barracks_every": 5,
			"enemy_sanctum_first": 6, "enemy_sanctum_every": 7,
			"human": {
				"name": "奥斯塔特 · 废墟", "tagline": "建立前线基地，摧毁月辉枢纽",
				"story": "公元 2107 年，人类联合远征军的登陆艇降落在精灵世界。奥斯塔特，这座曾属于星辉议会的城市，如今只剩坍塌的高塔、被藤蔓吞没的广场和仍在运转的月辉枢纽。登陆点还冒着焦烟，银叶大道横穿旧城，中央运河的断桥切断了东西两岸；再往东就是月辉外庭、星穹圣所与月辉枢纽。星辉守军在那里部署了星辉壁垒、月棱重炮台和不断派出增援的祭坛，如今还启用了新的高等兵种。建立前线基地，让步兵沿旧城干道推进，摧毁城东的月辉枢纽，为后续舰队打开通道。",
				"tips": "先派工兵到附近的资源点旁使用「修建采集器」，采集器会直接建成并开始产出；工兵也能抢修前线建筑、在水面架设浮桥，晋升王牌后还能用炸药包直接摧毁一座敌方建筑。地图上的地标会随着部队接近逐个点亮：轨道登陆点、银叶大道、中央运河断桥、月辉外庭、星穹圣所和月辉枢纽。任何建筑都不能切断现有步兵通路，资源点附近的采集器也一样；如果放下建筑会让某条路变成死路，系统会拒绝放置。战壕能挡住大量远程火力，钟楼高台提供射程与伤害加成，被两个以上敌方单位贴身围住的部队会受到额外伤害。步兵不适合拆建筑，炮手、攻城坦克、黑狐与轨道炮火才能有效摧毁敌方工事。轨道科技中心可以研究无人战术、磁暴与燃烧武器、高级武器计划和最终方案；最终方案能投放泰坦，但需要海量资源，而且轨道科技中心必须保持运转。"
			},
			"elf": {
				"name": "奥斯塔特 · 废墟", "tagline": "守住月辉枢纽",
				"story": "人类远征军降落在奥斯塔特废墟。月辉枢纽、星穹圣所与城东防线仍在运转。",
				"tips": "守住月辉枢纽；让亡灵法师、混沌法师、神射法师、雷电法师与月钢守卫拖住人类推进。"
			}
		}
	]

# ---------------------------------------------------------------------------
# 敌方增援配置
# ---------------------------------------------------------------------------

static func enemy_spawn_pool(faction: int, _mission_index: int = 0) -> Array:
	if faction == ELF:
		return [
			"dancer", "ranger", "lorekeeper", "dancer", "ranger",
			"moonsteel_guard", "astral_rider", "necromancer", "thunder_mage",
			"chaos_mage", "astral_marksman", "astral_rider", "moonsteel_guard"
		]
	return ["mgunner", "scout", "mgunner", "medic_drone"]

static func enemy_sanctum_pool() -> Array:
	return [
		"necromancer", "chaos_mage", "astral_marksman", "thunder_mage",
		"moonsteel_guard", "astral_rider", "necromancer", "chaos_mage"
	]

static func hold_brief() -> String:
	return "让至少 3 处资源点处于我方控制之下。连续守住 2 个回合即可获胜。"

static func starter_order(faction: int) -> Array:
	return starter_unit_ids(faction)

static func maps_count() -> int:
	return MAPS.size()

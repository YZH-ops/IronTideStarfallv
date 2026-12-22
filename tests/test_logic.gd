extends SceneTree
## 战斗核心无头测试：godot --headless --path . --script tests/test_logic.gd

var failures: Array = []
var checks := 0

func check(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		failures.append(msg)
		print("  [FAIL] ", msg)

func section(title: String) -> void:
	print("\n== ", title, " ==")

func _init() -> void:
	test_data()
	test_setup_and_actions()
	test_enemy_turn_terminates()
	test_build_and_production()
	test_los_and_ranges()
	test_vision_and_move_limit()
	test_combat_and_healing()
	test_new_mechanics()
	test_commander_skills()
	test_objective_and_ai()
	print("\nChecks: ", checks, "  Failures: ", failures.size())
	if failures.is_empty():
		print("ALL TESTS PASSED")
	quit(0 if failures.is_empty() else 1)

func test_data() -> void:
	section("静态数据")
	check(GameData.MAPS.size() == 1, "当前版本应有 1 张地图")
	check(GameData.MISSIONS.size() == 1, "当前版本应有 1 场战役")
	check(GameData.UNITS.size() == 29, "应有 15 个人类单位与 14 个星辉单位")
	check(GameData.STRUCTURES.size() == 15, "应有 15 个建筑定义")
	check(GameData.UPGRADES.is_empty(), "单战役版本不启用旧军械库升级")
	check(GameData.MAPS.has("austat"), "地图标识为 austat")
	var m: Dictionary = GameData.MAPS["austat"]
	check(str(m.name).find("奥斯塔特") >= 0, "地图名称为奥斯塔特")
	check(m.rows_data.size() == 18, "地图应有 18 行")
	check(int(m.cols) == 28, "地图应有 28 列")
	var cols := int(m.cols)
	var terrain_counts := {}
	for r in m.rows_data.size():
		check(str(m.rows_data[r]).length() == cols, "第 %d 行宽度" % r)
		for c in cols:
			var chx := str(m.rows_data[r]).substr(c, 1)
			terrain_counts[chx] = int(terrain_counts.get(chx, 0)) + 1
	check(int(terrain_counts.get("t", 0)) >= 10, "地图应有战壕地形")
	check(int(terrain_counts.get("o", 0)) >= 4, "地图应有高点/钟楼高台地形")
	check(int(terrain_counts.get("h", 0)) >= 10, "地图应有残楼高台")
	check(int(terrain_counts.get("s", 0)) >= 3, "地图应有浅滩渡口")
	check(int(terrain_counts.get("f", 0)) >= 10, "地图应有植被")
	check(int(terrain_counts.get("m", 0)) >= 8, "地图应有坍塌建筑")
	check(m.starts_h.size() == 4 and m.starts_e.size() == 3, "初始出生点数量正确")
	check(m.nodes.size() == 12, "地图应有 12 个中立资源点")
	check(m.defenses_e.size() == 4, "地图应有 4 座额外敌方防御工事")
	for nd in m.nodes:
		check(int(nd.owner) == GameData.NEUTRAL, "资源点开局应为中立")
	var points: Array = [m.core_h, m.core_e]
	points.append_array(m.starts_h)
	points.append_array(m.starts_e)
	for nd in m.nodes:
		points.append(nd.pos)
	for d in m.defenses_e:
		points.append(d.pos)
	for p in points:
		var ch := str(m.rows_data[p.y]).substr(p.x, 1)
		check(ch != "w" and ch != "m", "关键点 %s 不可通行(%s)" % [str(p), ch])
	for key in ["h", "e"]:
		var start: Vector2i = m["core_" + key]
		var seen := {start: true}
		var q: Array = [start]
		while not q.is_empty():
			var cur: Vector2i = q.pop_front()
			for nb in BattleState.neighbors(cur):
				if nb.x < 0 or nb.y < 0 or nb.x >= cols or nb.y >= int(m.rows) or seen.has(nb):
					continue
				var tch := str(m.rows_data[nb.y]).substr(nb.x, 1)
				if tch == "w" or tch == "m":
					continue
				seen[nb] = true
				q.append(nb)
		for key2 in ["h", "e"]:
			check(seen.has(m["core_" + key2]), "双方核心不连通")
		for nd in m.nodes:
			check(seen.has(nd.pos), "资源点 %s 不可达" % str(nd.pos))
	check(m.boss_e == Vector2i(-1, -1) and m.boss_h == Vector2i(-1, -1), "本战役无额外统帅出生点")
	# 人类新兵种
	var human_ids := ["scout", "engineer", "mgunner", "grenadier", "sniper", "tank", "hound", "medic_drone", "tactical_drone", "electronic_bird", "emp_trooper", "firebug", "teapot", "black_fox"]
	for uid in human_ids:
		check(GameData.UNITS.has(uid), "存在人类兵种 %s" % uid)
		check(GameData.UNITS[uid].faction == GameData.HUMAN, "%s 属于人类阵营" % uid)
		check(GameData.UNITS[uid].producer != "", "%s 有生产建筑" % uid)
	check(GameData.get_unit_def("tank").pop == 3 and int(GameData.get_unit_def("tank").cost_aether) == 2, "攻城坦克占用 3 人口并消耗能源")
	check(GameData.get_unit_def("medic_drone").role == "support", "医疗无人机为支援单位")
	check(GameData.get_unit_def("medic_drone").skills[1].effect == "heal", "医疗无人机拥有治疗技能")
	check(str(GameData.get_unit_def("sniper").skills[0].desc).find("掩体") >= 0, "狙击手普通攻击说明包含无视掩体")
	check(GameData.get_unit_def("sniper").skills[0].ignore_cover, "狙击手普通攻击无视掩体")
	check(GameData.get_unit_def("grenadier").skills[1].radius == 1, "高爆榴弹半径 1")
	check(GameData.get_unit_def("tank").skills[1].target == "tile", "攻城坦克拥有范围炮击")
	# 机动性和职能拉开差距
	check(GameData.get_unit_def("hound").move == 8, "机械猎犬移动力 8")
	check(GameData.get_unit_def("scout").move == 6, "侦察兵移动力 6")
	check(GameData.get_unit_def("sniper").move == 4, "狙击手移动力 4")
	check(GameData.get_unit_def("engineer").move == 3, "工兵移动力 3")
	check(GameData.get_unit_def("mgunner").move == 3 and GameData.get_unit_def("tank").move == 3, "机枪兵与坦克移动力 3")
	check(GameData.get_unit_def("medic_drone").move == 6, "医疗无人机移动力 6")
	check(GameData.get_unit_def("ent").move == 2, "森灵巨像移动力 2")
	check(GameData.get_unit_def("scout").vision == 8, "侦察兵视野 8")
	check(GameData.get_unit_def("sniper").vision == 6 and GameData.get_unit_def("tank").vision == 3, "不同兵种拥有不同视野")
	check(GameData.get_unit_def("engineer").skills[1].target == "node" and GameData.get_unit_def("engineer").skills[1].effect == "build_collector", "工兵可以修建采集器")
	check(int(GameData.get_unit_def("engineer").skills[1].cost_gears) == 30, "修建采集器消耗 30 合金")
	# 每个兵种都有王牌技能
	for uid in GameData.UNITS.keys():
		var udef: Dictionary = GameData.UNITS[uid]
		if bool(udef.get("cannot_attack", false)) or bool(udef.get("summon_only", false)):
			continue
		check(udef.skills.size() >= 3, "%s 应有王牌技能" % uid)
		var ace_sk: Dictionary = udef.skills[udef.skills.size() - 1]
		check(bool(ace_sk.get("ace", false)), "%s 最后一项技能应为王牌技能" % uid)
	# 建筑与初始单位
	check(GameData.STRUCTURES.has("core_h") and GameData.STRUCTURES["core_h"].name == "前线指挥中心", "前线指挥中心")
	check(GameData.STRUCTURES["core_e"].name == "月辉枢纽", "月辉枢纽")
	check(GameData.STRUCTURES["core_h"].produces.has("engineer"), "指挥中心可以生产工兵")
	check(int(GameData.STRUCTURES["core_h"].armor) == 4 and int(GameData.STRUCTURES["core_h"].vision) == 4, "指挥中心护甲与视野参数正确")
	check(int(GameData.STRUCTURES["bastion_e"].armor) == 3 and int(GameData.STRUCTURES["bastion_e"].vision) == 3, "星辉壁垒的护甲与视野参数正确")
	check(GameData.STRUCTURES["workshop_h"].produces.has("mgunner") and GameData.STRUCTURES["workshop_h"].produces.has("sniper"), "步兵营房生产机枪兵/炮手/狙击手")
	check(GameData.STRUCTURES["heavy_h"].produces.has("tank") and GameData.STRUCTURES["heavy_h"].produces.has("hound"), "重装工厂生产坦克/机械猎犬")
	check(GameData.STRUCTURES["collector_h"].is_collector and GameData.STRUCTURES["collector_h"].faction == GameData.HUMAN, "采集器定义")
	check(bool(GameData.STRUCTURES["bastion_e"].get("is_turret", false)) and int(GameData.STRUCTURES["bastion_e"].aura_radius) == 2, "星辉壁垒提供护盾光环")
	check(int(GameData.STRUCTURES["prism_e"].turret_range) == 4, "月棱重炮台射程 4")
	check(GameData.starter_unit_ids(GameData.HUMAN) == ["scout", "engineer", "mgunner", "medic_drone"], "人类初始编队")
	check(GameData.is_heavy_unlocked(0), "重装工厂开局即可建造")
	# 单位与技能字段
	for uid in GameData.UNITS.keys():
		var def: Dictionary = GameData.UNITS[uid]
		check(def.skills.size() >= 1, "%s 缺少技能" % uid)
		for sk in def.skills:
			for key in ["name", "desc", "ap", "cd", "range_min", "range_max", "power", "target", "effect", "radius", "ignore_los", "ignore_cover", "style", "ace", "cost_gears"]:
				check(sk.has(key), "%s 技能缺少字段 %s" % [uid, key])
	# 战役
	var mission: Dictionary = GameData.MISSIONS[0]
	check(mission.map == "austat", "战役地图为奥斯塔特")
	check(mission.objective == GameData.OBJ_DESTROY_CORE, "单战役目标为摧毁核心")
	check(not mission.boss, "本战役无统帅")
	check(mission.extra_barracks and mission.extra_turret, "敌方有祭坛与月辉塔")
	check(int(mission.start_gears) == 550 and int(mission.start_aether) == 6, "初始资源")
	check(int(mission.pop_cap) == 24 and int(mission.enemy_pop_cap) == 10, "双方人口上限")
	check(GameData.NODE_NAMES.scrap == "合金残骸" and GameData.NODE_NAMES.aether == "能源井", "资源点名")
	check(GameData.TERRAIN_INFO["trench"].name == "战壕" and str(GameData.TERRAIN_INFO["trench"].desc).find("40%") >= 0, "战壕地形说明")
	check(str(GameData.TERRAIN_INFO["highpoint"].desc).find("制高点") >= 0, "制高点地形说明")

func make_state(faction: int = GameData.HUMAN, mission_idx: int = 0, ups: Array = []) -> BattleState:
	var st := BattleState.new()
	st.setup(faction, mission_idx, ups, 42)
	st.consume_events()
	return st

func _free_neighbor_of(st: BattleState, center: Vector2i, avoid: Array = []) -> Vector2i:
	for nb in BattleState.neighbors(center):
		if not st.in_bounds(nb) or st.occupied(nb):
			continue
		if not st.terrain_passable(st.terrain_at(nb)):
			continue
		if avoid.has(nb):
			continue
		return nb
	return Vector2i(-1, -1)

func _find_unit(st: BattleState, def_id: String, player_side: bool = true) -> Dictionary:
	var arr: Array = st.get_player_units() if player_side else st.get_enemy_units()
	for u in arr:
		if str(u.def_id) == def_id:
			return u
	return {}

func _run_enemy_phase(st: BattleState, max_steps: int = 2000) -> int:
	var steps := 0
	while st.phase == BattleState.PHASE_ENEMY and steps < max_steps:
		steps += 1
		if not st.enemy_step():
			st.end_enemy_turn()
	return steps

func test_setup_and_actions() -> void:
	section("初始化与玩家操作")
	var st := make_state(GameData.HUMAN, 0, [])
	check(st.phase == BattleState.PHASE_PLAYER, "开局应为玩家回合")
	check(st.get_player_units().size() == 4, "开局应有 4 个我方单位")
	check(st.get_enemy_units().size() == 3, "开局应有 3 个敌方单位")
	check(st.player_faction == GameData.HUMAN and st.enemy_faction == GameData.ELF, "玩家为人类，敌方为星辉")
	check(st.get_player_core().size() > 0, "我方核心存在")
	check(st.get_enemy_core().size() > 0, "敌方核心存在")
	check(not bool(st.get_player_core().under_construction), "核心已建成")
	check(st.gears == 550 and st.aether == 6, "初始资源为 550 合金 / 6 能源")
	check(st.command_points == 2 and st.max_command_points == 5, "初始指挥点为 2/5")
	check(st.radar_pos == Vector2i(-1, -1) and st.radar_until_turn == -1, "雷达初始未启用")
	check(st.get_player_units()[0].def_id == "scout", "首单位为侦察兵")
	check(st.get_player_units()[1].def_id == "engineer", "第二单位为工兵")
	check(st.get_player_units()[2].def_id == "mgunner", "第三单位为机枪兵")
	check(st.get_player_units()[3].def_id == "medic_drone", "第四单位为医疗无人机")
	# 建造了敌方祭坛、月辉塔以及新防御工事
	var enemy_altar := 0
	var enemy_tower := 0
	var enemy_bastion := 0
	var enemy_prism := 0
	for s in st.get_enemy_structures():
		if str(s.def_id) == "altar_e":
			enemy_altar += 1
		elif str(s.def_id) == "tower_e":
			enemy_tower += 1
		elif str(s.def_id) == "bastion_e":
			enemy_bastion += 1
		elif str(s.def_id) == "prism_e":
			enemy_prism += 1
	check(enemy_altar == 1 and enemy_tower == 1, "敌方开局应有咏星祭坛与月辉塔各一座")
	check(enemy_bastion == 2 and enemy_prism == 2, "敌方开局应有星辉壁垒与月棱重炮台各两座")
	check(st.nodes.size() == 12, "应有 12 个资源点")
	check(st.owned_nodes(st.player_faction) == 0, "开局资源点全部中立")
	check(st.income_gears == 0 and st.income_aether == 0, "没有采集器时没有资源收入")
	check(st.pop_used(st.player_faction) == 5, "初始人口占用 5")
	var u: Dictionary = st.get_player_units()[0]
	var reach := st.get_reachable(u)
	check(reach.dist.size() > 1, "侦察兵应有可移动格")
	var dest := Vector2i(-1, -1)
	for p in reach.dist.keys():
		if p != u.pos:
			dest = p
			break
	check(dest.x >= 0, "应找到移动目标")
	var old_ap := int(u.ap)
	check(st.move_unit(int(u.id), dest), "移动应成功")
	check(u.pos == dest, "移动后位置更新")
	check(int(u.ap) == old_ap - 1, "移动消耗 1 行动点")
	check(bool(u.moved), "移动后标记本回合已移动")
	check(st.get_reachable(u).dist.size() == 1, "本回合不能再次移动")
	check(not st.move_unit(int(u.id), st.get_player_units()[1].pos), "不能移动到已占用格")
	var turn_before := st.turn
	check(st.end_player_turn(), "结束我方回合应成功")
	var steps := _run_enemy_phase(st)
	check(steps < 2000, "敌方 AI 不应死循环")
	check(st.phase == BattleState.PHASE_PLAYER or st.phase == BattleState.PHASE_VICTORY or st.phase == BattleState.PHASE_DEFEAT, "敌方回合应结束")
	if st.phase == BattleState.PHASE_PLAYER:
		check(st.turn == turn_before + 1, "回合数应 +1")
		check(st.command_points == 3, "下一回合指挥点 +1")
		check(st.radar_cd == 0 and st.artillery_cd == 0, "未使用的指挥技能冷却不增长")

func test_enemy_turn_terminates() -> void:
	section("敌方 AI 回合与增援")
	var st := make_state(GameData.HUMAN, 0, [])
	var enemy_grew := false
	var steps_total := 0
	for _round in 6:
		if st.phase != BattleState.PHASE_PLAYER:
			break
		check(st.end_player_turn(), "结束玩家回合")
		var inner := 0
		while st.phase == BattleState.PHASE_ENEMY and inner < 3000:
			inner += 1
			if not st.enemy_step():
				st.end_enemy_turn()
		steps_total += inner
		check(inner < 3000, "AI 回合步数异常")
		if st.get_enemy_units().size() > 3:
			enemy_grew = true
		check(st.enemy_cap == 10, "敌方人口上限为 10")
	check(enemy_grew, "敌方应通过核心/祭坛获得增援")
	check(st.phase == BattleState.PHASE_PLAYER or st.phase == BattleState.PHASE_DEFEAT or st.phase == BattleState.PHASE_VICTORY, "多次回合后阶段有效")
	check(steps_total > 0, "敌方 AI 应执行过行动")

func test_build_and_production() -> void:
	section("建造与生产")
	var st := make_state(GameData.HUMAN, 0, [])
	var core_id := st.player_core_id
	check(st.build_disabled_reason("heavy_h") == "", "重装工厂开局可建造")
	check(st.can_afford_build("workshop_h"), "开局应能建造步兵营房")
	check(st.get_valid_build_tiles("workshop_h").size() > 5, "应有足够建造格")
	var tile: Vector2i = st.get_valid_build_tiles("workshop_h")[0]
	var g0 := st.gears
	check(st.build_structure("workshop_h", tile), "建造步兵营房应成功")
	check(st.gears == g0 - 90, "建造扣除 90 合金")
	check(st.get_player_structures().size() == 2, "建筑数量增加")
	check(not st.build_structure("workshop_h", tile), "不能在已占用格建造")
	check(not st.enqueue_production(core_id, "tank"), "指挥中心不能生产坦克")
	check(st.enqueue_production(core_id, "scout"), "核心应能生产侦察兵")
	check(st.gears == g0 - 90 - 40, "生产侦察兵扣除 40 合金")
	check(st.enqueue_production(core_id, "medic_drone"), "核心应能生产医疗无人机")
	check(st.enqueue_production(core_id, "scout"), "核心生产队列第三格")
	check(not st.enqueue_production(core_id, "scout"), "队列满时应拒绝继续生产")
	check(st.end_player_turn(), "结束回合")
	var guard := 0
	while st.phase == BattleState.PHASE_ENEMY and guard < 2000:
		guard += 1
		if not st.enemy_step():
			st.end_enemy_turn()
	check(st.phase == BattleState.PHASE_PLAYER, "应回到玩家回合")
	var workshop: Dictionary = {}
	for s in st.get_player_structures():
		if s.def_id == "workshop_h":
			workshop = s
	check(not workshop.is_empty(), "步兵营房存在")
	check(not bool(workshop.under_construction), "步兵营房次回合完工")
	check(st.stats.produced >= 1, "至少生产出一个单位")
	check(st.pop_used(st.player_faction) >= 6, "人口增加")
	var produced_new_scout := false
	for uu in st.get_player_units():
		if uu.def_id == "scout" and int(uu.id) > 4:
			produced_new_scout = true
			check(int(uu.ap) == 2, "新单位在抵达回合可行动")
	check(produced_new_scout, "新侦察兵已抵达")
	# 兵营完工后可生产机枪兵
	if st.phase == BattleState.PHASE_PLAYER:
		var w_id := int(workshop.id)
		check(st.production_disabled_reason(w_id, "mgunner") == "", "步兵营房可以生产机枪兵")
		if int(st.gears) >= 65:
			check(st.enqueue_production(w_id, "mgunner"), "入队机枪兵")
	# 重装工厂可建
	var st2 := make_state(GameData.HUMAN, 0, [])
	check(st2.can_afford_build("heavy_h"), "重装工厂造价可负担")
	st2.gears = 1000
	check(st2.build_structure("heavy_h", st2.get_valid_build_tiles("heavy_h")[0]), "重装工厂可建造")
	check(st2.build_structure("turret_h", st2.get_valid_build_tiles("turret_h")[0]), "哨戒机炮可建造")
	check(st2.build_structure("repair_h", st2.get_valid_build_tiles("repair_h")[0]), "战地维修站可建造")

func test_los_and_ranges() -> void:
	section("视线、射程与掩体")
	check(BattleState.hex_distance(Vector2i(0, 0), Vector2i(1, 0)) == 1, "相邻距离为 1")
	check(BattleState.hex_distance(Vector2i(0, 0), Vector2i(0, 1)) == 1, "相邻距离为 1")
	check(BattleState.hex_distance(Vector2i(0, 0), Vector2i(2, 0)) == 2, "两格距离为 2")
	var st := make_state(GameData.HUMAN, 0, [])
	var mgunner := _find_unit(st, "mgunner", true)
	var scout := _find_unit(st, "scout", true)
	check(not mgunner.is_empty() and not scout.is_empty(), "找到机枪兵与侦察兵")
	st.terrain[mgunner.pos.y][mgunner.pos.x] = "plain"
	check(st.get_skill_range_max(mgunner, 0) == 3, "机枪兵平地普攻射程 3")
	st.terrain[mgunner.pos.y][mgunner.pos.x] = "hill"
	check(st.get_skill_range_max(mgunner, 0) == 4, "残楼高台让机枪兵普攻射程 +1")
	st.terrain[mgunner.pos.y][mgunner.pos.x] = "highpoint"
	check(st.get_skill_range_max(mgunner, 0) == 4, "钟楼高台让机枪兵普攻射程 +1")
	st.terrain[mgunner.pos.y][mgunner.pos.x] = "plain"
	# 狙击手基础射程
	check(not _find_unit(st, "tank", true).is_empty() == false, "初始没有坦克")
	st.terrain[1][5] = "mountain"
	check(not st.has_los(Vector2i(4, 1), Vector2i(6, 1)), "坍塌建筑阻挡直线视线")
	st.terrain[1][5] = "plain"
	# 森林掩体：机枪兵（不无视掩体）与狙击手（无视掩体）
	var dummy := scout
	var skills := st.get_skill(mgunner, 0)
	var dist := BattleState.hex_distance(mgunner.pos, dummy.pos)
	var terrain2 := st.terrain_at(dummy.pos)
	if dist > 1:
		var base_dmg := st._effective_damage(mgunner, skills, "unit", dummy)
		st.terrain[dummy.pos.y][dummy.pos.x] = "forest"
		var forest_dmg := st._effective_damage(mgunner, skills, "unit", dummy)
		check(forest_dmg < base_dmg, "森林掩体应减少远程伤害")
		st.terrain[dummy.pos.y][dummy.pos.x] = terrain2
	# 高地增伤
	var st_hi := make_state(GameData.HUMAN, 0, [])
	var a := _find_unit(st_hi, "mgunner", true)
	var b := _find_unit(st_hi, "scout", true)
	var sk0 := st_hi.get_skill(a, 0)
	st_hi.terrain[a.pos.y][a.pos.x] = "plain"
	var plain_dmg := st_hi._effective_damage(a, sk0, "unit", b)
	st_hi.terrain[a.pos.y][a.pos.x] = "hill"
	var hill_dmg := st_hi._effective_damage(a, sk0, "unit", b)
	check(hill_dmg > plain_dmg, "残楼高台应提高造成的伤害")
	# 坦克与炮手数值/范围
	var tdef := GameData.get_unit_def("tank")
	check(int(tdef.range_min) == 2 and int(tdef.range_max) == 5, "坦克射程 2-5")
	check(int(GameData.get_unit_def("grenadier").range_max) == 4, "炮手射程 4")
	check(int(GameData.get_unit_def("sniper").range_max) == 5, "狙击手基础射程 5")
	check(int(GameData.get_unit_def("scout").vision) == 8, "侦察兵视野 8")
	check(int(GameData.get_unit_def("scout").vision) > int(GameData.get_unit_def("tank").vision), "侦察兵视野远于坦克")

func _count_true(grid: Array) -> int:
	var n := 0
	for row in grid:
		for v in row:
			if bool(v):
				n += 1
	return n

func test_vision_and_move_limit() -> void:
	section("战争迷雾、视野与单回合移动限制")
	var st := make_state(GameData.HUMAN, 0, [])
	var scout := _find_unit(st, "scout", true)
	var mgunner := _find_unit(st, "mgunner", true)
	check(not scout.is_empty() and not mgunner.is_empty(), "找到侦察兵与机枪兵")
	check(str(scout.get("voice_profile", "")) == "scout" and str(scout.get("crew", "")) != "", "单位拥有干员档案与独立声线")
	check(str(GameData.UNITS["scout"].crew).find("女") >= 0 and str(GameData.UNITS["sniper"].crew).find("男") >= 0, "干员性别有多样设定")
	# 开局不再标出全图；远处资源点与敌方核心仍在迷雾中。
	var hidden_nodes := 0
	for nd in st.nodes:
		if not bool(st.explored[nd.pos.y][nd.pos.x]):
			hidden_nodes += 1
	check(hidden_nodes > 0, "开局远处资源点未探索")
	var ec: Dictionary = st.structures[st.enemy_core_id]
	check(not bool(st.explored[ec.pos.y][ec.pos.x]), "开局敌方枢纽未探索")
	# 不同单位视野差距
	check(int(scout.vision) == 8 and int(mgunner.vision) == 5, "侦察兵视野高于机枪兵")
	check(int(GameData.get_unit_def("tank").vision) == 3, "坦克视野很低")
	# 移动后视野与探索范围立即扩大
	var vis_before: Array = st.visible.duplicate(true)
	var explored_before := _count_true(st.explored)
	var reach := st.get_reachable(scout)
	var dest := Vector2i(-1, -1)
	var best_dist := 0
	var second := Vector2i(-1, -1)
	for p in reach.dist.keys():
		if p == scout.pos:
			continue
		if second.x < 0:
			second = p
		var d := BattleState.hex_distance(scout.pos, p)
		if d > best_dist:
			best_dist = d
			dest = p
	check(dest.x >= 0 and second.x >= 0, "找到两个移动目标用于测试")
	check(st.move_unit(int(scout.id), dest), "侦察兵可以移动")
	var new_visible := false
	for r in range(st.rows):
		for c in range(st.cols):
			if bool(st.visible[r][c]) and not bool(vis_before[r][c]):
				new_visible = true
				break
		if new_visible:
			break
	check(new_visible or _count_true(st.explored) > explored_before, "移动后视野立即向外扩展")
	# 每回合只能移动一次
	check(bool(scout.moved), "单位已标记本回合移动过")
	check(not st.move_unit(int(scout.id), second), "同一回合不能进行第二次移动")
	check(not st.move_unit(int(scout.id), st.get_player_units()[1].pos), "不能移动到已占用格")
	# 移动后仍可攻击
	var enemy: Dictionary = st.get_enemy_units()[0]
	var spot := _free_neighbor_of(st, scout.pos, [enemy.pos])
	if spot.x >= 0:
		enemy.pos = spot
		enemy.hp = int(enemy.max_hp)
		var attack_ok := st.use_skill(int(scout.id), 0, enemy.pos)
		check(attack_ok, "移动后仍可攻击")
	else:
		check(false, "找不到相邻空格用于移动后攻击测试")

func test_combat_and_healing() -> void:
	section("战斗结算与治疗")
	var st := make_state(GameData.HUMAN, 0, [])
	var mgunner := _find_unit(st, "mgunner", true)
	var enemy: Dictionary = st.get_enemy_units()[0]
	var spot := _free_neighbor_of(st, mgunner.pos, [enemy.pos])
	check(spot.x >= 0, "机枪兵旁边有空位用于测试")
	enemy.pos = spot
	enemy.hp = 5
	st._update_visibility()
	var ap0 := int(mgunner.ap)
	var kills0 := int(st.stats.kills)
	var skill0 := st.get_skill(mgunner, 0)
	check(st.is_valid_skill_target_at(mgunner, skill0, spot, true), "相邻敌人应可被攻击")
	check(st.use_skill(int(mgunner.id), 0, spot), "普通攻击应成功")
	check(not st.units.has(int(enemy.id)), "血量归零的敌人应被移除")
	check(int(st.stats.kills) == kills0 + 1, "击毁数应增加")
	check(int(mgunner.ap) == ap0 - 1, "攻击消耗 1 行动点")
	check(int(mgunner.get("xp", 0)) >= 1, "击杀敌方单位应获得经验")
	check(st.unit_rank(mgunner) >= 1, "击杀后应晋升老兵")
	var got_skill := false
	var got_hit := false
	var got_death := false
	for e in st.consume_events():
		if str(e.get("type", "")) == "skill":
			got_skill = true
		elif str(e.get("type", "")) == "hit":
			got_hit = true
		elif str(e.get("type", "")) == "death":
			got_death = true
	check(got_skill and got_hit and got_death, "攻击应产生 skill/hit/death 事件")
	check(not st.is_valid_skill_target_at(mgunner, skill0, spot, true), "被击毁的位置不再是有效目标")
	# 技能冷却
	mgunner.ap = 2
	var mg2 := _find_unit(st, "mgunner", true)
	if not mg2.is_empty():
		var enemy2: Dictionary = st.get_enemy_units()[0]
		var spot2 := _free_neighbor_of(st, mg2.pos, [enemy2.pos])
		if spot2.x >= 0:
			enemy2.pos = spot2
			enemy2.hp = 200
			st._update_visibility()
			check(st.use_skill(int(mg2.id), 1, spot2), "压制射击可使用")
			check(st.skill_disabled_reason(mg2, 1) != "", "冷却中的技能不可用")
	# 医疗无人机治疗
	var st2 := make_state(GameData.HUMAN, 0, [])
	var medic := _find_unit(st2, "medic_drone", true)
	var scout := _find_unit(st2, "scout", true)
	var spot3 := _free_neighbor_of(st2, scout.pos, [medic.pos])
	medic.pos = spot3
	scout.hp = int(scout.max_hp) - 30
	st2._update_visibility()
	check(st2.get_skill(medic, 1).effect == "heal", "医疗无人机第二技能为治疗")
	check(st2.skill_disabled_reason(medic, 1) == "", "受伤友军在射程内时治疗可用")
	var hp_before := int(scout.hp)
	check(st2.use_skill(int(medic.id), 1, scout.pos), "纳米修复应成功")
	check(int(scout.hp) > hp_before, "治疗回复生命")
	check(int(scout.hp) == min(int(scout.max_hp), hp_before + 45), "治疗量应符合技能值")
	check(not st2.use_skill(int(medic.id), 1, scout.pos), "冷却/行动点不足时不能再次治疗")
	# 坦克、炮手可攻击（若在视野内）不依赖初始位置
	check(GameData.get_unit_def("tank").skills[1].effect == "damage", "攻城炮击为伤害技能")
	check(GameData.get_unit_def("hound").skills[1].power > 1.0, "猎杀扑击有伤害倍率")

func _find_plain_target(st: BattleState, attacker_faction: int, need_two_free_neighbors: bool = false) -> Vector2i:
	var enemy := GameData.other_faction(attacker_faction)
	for r in range(st.rows):
		for c in range(st.cols):
			var p := Vector2i(c, r)
			if st.terrain_at(p) != "plain" or st.occupied(p) or not st.get_node_at(p).is_empty():
				continue
			if st._adjacent_unit_count(p, attacker_faction) > 0:
				continue
			if st._adjacent_unit_count(p, enemy) > 0:
				continue
			if st._aura_damage_mult(enemy, p) < 0.999:
				continue
			if need_two_free_neighbors:
				var free_neighbors := 0
				for nb in BattleState.neighbors(p):
					if st.in_bounds(nb) and not st.occupied(nb) and st.terrain_passable(st.terrain_at(nb)) and st.get_node_at(nb).is_empty():
						free_neighbors += 1
				if free_neighbors < 2:
					continue
			return p
	return Vector2i(-1, -1)

func _collector_id_at(st: BattleState, pos: Vector2i) -> int:
	for s in st.structures.values():
		if s.pos == pos and str(s.def_id) == "collector_h":
			return int(s.id)
	return 0

func test_new_mechanics() -> void:
	section("新机制：采集器、包围、战壕、建筑伤害与王牌")
	# --- 工兵在资源点修建采集器 ---
	var st := make_state(GameData.HUMAN, 0, [])
	var engineer := _find_unit(st, "engineer", true)
	check(not engineer.is_empty(), "开局工兵存在")
	check(st.get_skill(engineer, 1).effect == "build_collector", "工兵第二技能为修建采集器")
	var target_node: Dictionary = {}
	var node_spot := Vector2i(-1, -1)
	for nd in st.nodes:
		var s := _free_neighbor_of(st, nd.pos)
		if s.x >= 0:
			target_node = nd
			node_spot = s
			break
	check(not target_node.is_empty() and node_spot.x >= 0, "找到可修建采集器的资源点")
	if not target_node.is_empty():
		engineer.pos = node_spot
		engineer.ap = 2
		st._update_visibility()
		check(st.get_valid_skill_targets(engineer, 1, true).has(target_node.pos), "相邻空置资源点是采集器有效目标")
		check(st.skill_disabled_reason(engineer, 1) == "", "工兵可以修建采集器")
		var gears_before := int(st.gears)
		var income_before := int(st.income_gears) + int(st.income_aether)
		check(st.use_skill(int(engineer.id), 1, target_node.pos), "修建采集器应成功")
		var cid := _collector_id_at(st, target_node.pos)
		check(cid > 0, "采集器建筑生成")
		check(int(target_node.owner) == GameData.HUMAN, "资源点归工兵阵营")
		check(int(st.gears) == gears_before - 30, "修建采集器消耗 30 合金")
		check(int(engineer.ap) == 1, "修建采集器消耗 1 行动点")
		check(int(st.income_gears) + int(st.income_aether) > income_before, "采集器提供资源收入")
		var got_built_event := false
		for e in st.consume_events():
			if str(e.get("type", "")) == "collector_built":
				got_built_event = true
		check(got_built_event, "修建采集器应产生 collector_built 事件")
		if cid > 0:
			st._remove_dead([], [cid])
			check(int(target_node.owner) == GameData.NEUTRAL, "采集器被毁后资源点重新中立")
			check(int(st.income_gears) + int(st.income_aether) == 0, "失去采集器后收入归零")
	# --- 单位踩踏资源点不再自动占领 ---
	var st_walk := make_state(GameData.HUMAN, 0, [])
	var scout_walk := _find_unit(st_walk, "scout", true)
	var walk_node: Dictionary = st_walk.nodes[0]
	var walk_spot := _free_neighbor_of(st_walk, walk_node.pos)
	check(walk_spot.x >= 0, "资源点旁有空位")
	if walk_spot.x >= 0:
		scout_walk.pos = walk_spot
		scout_walk.ap = 2
		st_walk._update_visibility()
		check(st_walk.move_unit(int(scout_walk.id), walk_node.pos), "侦察兵可以走到资源点上")
		check(int(walk_node.owner) == GameData.NEUTRAL, "踩踏资源点不会自动占领")
		check(int(st_walk.income_gears) == 0 and int(st_walk.income_aether) == 0, "未修采集器时无收入")
	# --- 全局伤害缩放与原野/战壕/高点 ---
	var st_dmg := make_state(GameData.HUMAN, 0, [])
	var mg := _find_unit(st_dmg, "mgunner", true)
	var sk_basic := st_dmg.get_skill(mg, 0)
	var tpos := _find_plain_target(st_dmg, GameData.HUMAN)
	check(tpos.x >= 0, "找到无干扰的测试目标格")
	var dummy := {"id": 99999, "faction": GameData.ELF, "pos": tpos, "armor": 0, "guard": false, "role": "ranged"}
	var plain_terrain := st_dmg.terrain_at(tpos)
	st_dmg.terrain[mg.pos.y][mg.pos.x] = "plain"
	var base_dmg := st_dmg._effective_damage(mg, sk_basic, "unit", dummy)
	var expected_scaled := max(1, int(round(float(mg.atk) * float(sk_basic.power) * BattleState.GLOBAL_DAMAGE_SCALE)))
	check(base_dmg == expected_scaled, "全局伤害缩放生效")
	check(base_dmg < int(round(float(mg.atk) * float(sk_basic.power))), "伤害低于未缩放伤害")
	st_dmg.terrain[tpos.y][tpos.x] = "forest"
	var forest_dmg := st_dmg._effective_damage(mg, sk_basic, "unit", dummy)
	check(forest_dmg < base_dmg, "森林掩体减少远程伤害")
	st_dmg.terrain[tpos.y][tpos.x] = "trench"
	var trench_dmg := st_dmg._effective_damage(mg, sk_basic, "unit", dummy)
	check(trench_dmg < base_dmg and trench_dmg * 100 <= base_dmg * 65, "战壕大幅减少远程伤害")
	check(trench_dmg > 0, "战壕不会完全免疫伤害")
	st_dmg.terrain[tpos.y][tpos.x] = plain_terrain
	# 高点伤害加成
	st_dmg.terrain[mg.pos.y][mg.pos.x] = "highpoint"
	var high_dmg := st_dmg._effective_damage(mg, sk_basic, "unit", dummy)
	check(high_dmg > base_dmg, "制高点提高攻击伤害")
	st_dmg.terrain[mg.pos.y][mg.pos.x] = "plain"
	# 包围伤害加成
	var st_flank := make_state(GameData.HUMAN, 0, [])
	var mg_f := _find_unit(st_flank, "mgunner", true)
	var scout_f := _find_unit(st_flank, "scout", true)
	var eng_f := _find_unit(st_flank, "engineer", true)
	var ft := _find_plain_target(st_flank, GameData.HUMAN, true)
	check(ft.x >= 0, "找到可用于包围测试的空地")
	if ft.x >= 0:
		var fsk := st_flank.get_skill(mg_f, 0)
		var fdummy := {"id": 99998, "faction": GameData.ELF, "pos": ft, "armor": 0, "guard": false, "role": "ranged"}
		st_flank.terrain[mg_f.pos.y][mg_f.pos.x] = "plain"
		var no_flank_dmg := st_flank._effective_damage(mg_f, fsk, "unit", fdummy)
		var free_nbs: Array = []
		for nb in BattleState.neighbors(ft):
			if st_flank.in_bounds(nb) and not st_flank.occupied(nb) and st_flank.terrain_passable(st_flank.terrain_at(nb)) and st_flank.get_node_at(nb).is_empty():
				free_nbs.append(nb)
		if free_nbs.size() >= 2:
			scout_f.pos = free_nbs[0]
			eng_f.pos = free_nbs[1]
			var flank_dmg := st_flank._effective_damage(mg_f, fsk, "unit", fdummy)
			check(flank_dmg > no_flank_dmg, "两个贴身友军形成包围时伤害提高")
			check(st_flank._adjacent_unit_count(ft, GameData.HUMAN) == 2, "包围计数为 2")
	# --- 人类步兵对建筑伤害降低，攻城单位提高 ---
	var st_role := make_state(GameData.HUMAN, 0, [])
	var mg_r := _find_unit(st_role, "mgunner", true)
	var core_r: Dictionary = st_role.structures[st_role.enemy_core_id]
	st_role.terrain[mg_r.pos.y][mg_r.pos.x] = "plain"
	var sk_r := st_role.get_skill(mg_r, 0)
	var inf_struct_dmg := st_role._effective_damage(mg_r, sk_r, "structure", core_r)
	var siege_att := mg_r.duplicate(true)
	siege_att.role = "heavy"
	siege_att.atk = int(mg_r.atk)
	var siege_struct_dmg := st_role._effective_damage(siege_att, sk_r, "structure", core_r)
	check(inf_struct_dmg > 0, "步兵仍能对建筑造成少量伤害")
	check(siege_struct_dmg >= int(inf_struct_dmg * 2.5), "攻城单位对建筑伤害显著高于步兵")
	check(BattleState.ARTILLERY_STRUCTURE_DAMAGE > BattleState.ARTILLERY_UNIT_DAMAGE, "轨道炮火对建筑伤害高于对单位")
	# --- 经验、王牌晋升与技能解锁 ---
	var st_ace := make_state(GameData.HUMAN, 0, [])
	var mg_a := _find_unit(st_ace, "mgunner", true)
	var eng_a := _find_unit(st_ace, "engineer", true)
	check(st_ace.is_skill_locked(mg_a, st_ace.get_skill(mg_a, 2)), "王牌技能初始锁定")
	check(st_ace.skill_disabled_reason(mg_a, 2).find("王牌") >= 0, "王牌技能锁定原因")
	check(not st_ace.use_skill(int(mg_a.id), 2, mg_a.pos), "未晋升时不能使用王牌技能")
	st_ace._award_kill_xp(mg_a, 1)
	check(st_ace.unit_rank(mg_a) == 1, "击毁 1 个敌人晋升老兵")
	check(st_ace.is_skill_locked(mg_a, st_ace.get_skill(mg_a, 2)), "老兵仍不能使用王牌技能")
	st_ace._award_kill_xp(mg_a, 2)
	check(st_ace.unit_rank(mg_a) == 2, "累计击毁 3 个敌人晋升王牌")
	check(not st_ace.is_skill_locked(mg_a, st_ace.get_skill(mg_a, 2)), "王牌解锁专属技能")
	check(st_ace.is_skill_locked(eng_a, st_ace.get_skill(eng_a, 3)), "工兵初始仍锁定")
	var got_rank2 := false
	for er in st_ace.consume_events():
		if str(er.get("type", "")) == "rank" and int(er.get("unit_id", 0)) == int(mg_a.id) and int(er.get("rank", 0)) == 2:
			got_rank2 = true
	check(got_rank2, "王牌晋升应产生 rank 事件")
	# --- 工业壁垒护盾 ---
	var st_aura := make_state(GameData.HUMAN, 0, [])
	var bastion := {}
	for s in st_aura.get_enemy_structures():
		if str(s.def_id) == "bastion_e":
			bastion = s
			break
	check(not bastion.is_empty(), "星辉壁垒存在")
	if not bastion.is_empty():
		check(st_aura._aura_damage_mult(GameData.ELF, bastion.pos) < 0.999, "星辉壁垒护盾在范围内生效")
		check(st_aura._aura_damage_mult(GameData.ELF, bastion.pos + Vector2i(20, 0)) >= 0.999, "星辉壁垒护盾有距离限制")

func test_commander_skills() -> void:
	section("指挥官技能：雷达扫描与炮火支援")
	var st := make_state(GameData.HUMAN, 0, [])
	check(st.commander_disabled_reason(BattleState.COMMANDER_RADAR) == "", "开局可以使用雷达扫描")
	var far_core: Vector2i = st.structures[st.enemy_core_id].pos
	check(not st.is_visible(far_core), "敌方枢纽开局在迷雾中")
	check(st.use_radar(far_core), "雷达扫描应可使用")
	check(st.command_points == 1, "雷达扫描消耗 1 指挥点")
	check(st.radar_cd == BattleState.RADAR_COOLDOWN, "雷达扫描进入冷却")
	check(st.is_visible(far_core), "雷达应揭示目标核心位置")
	check(bool(st.explored[far_core.y][far_core.x]), "雷达应标记已探索")
	check(not st.use_radar(Vector2i(1, 1)), "冷却/指挥点不足时不能再次使用雷达")
	var evs := st.consume_events()
	var has_commander := false
	for e in evs:
		if str(e.get("type", "")) == "commander" and str(e.get("kind", "")) == "radar":
			has_commander = true
	check(has_commander, "雷达应产生 commander 事件")
	# 雷达只持续固定回合数：使用当回合与下一我方回合，之后失效。
	check(st.radar_until_turn == 1 + BattleState.RADAR_LAST_TURNS - 1, "雷达持续时间按常量计算")
	check(st.end_player_turn(), "结束回合")
	var steps := _run_enemy_phase(st)
	check(steps < 2000, "敌方回合正常结束")
	if st.phase == BattleState.PHASE_PLAYER:
		check(st.turn == 2, "进入第 2 回合")
		check(st.radar_pos.x >= 0, "第 2 回合雷达效果仍然存在")
		check(st.is_visible(far_core), "第 2 回合仍能获得雷达视野")
		check(st.command_points == 2, "新回合指挥点 +1")
		check(st.radar_cd == BattleState.RADAR_COOLDOWN - 1, "雷达冷却减少 1")
		# 再经过一个完整回合后，雷达持续时间耗尽。
		check(st.end_player_turn(), "第二次结束回合")
		var steps2 := _run_enemy_phase(st)
		check(steps2 < 2000, "第二个敌方回合正常结束")
		if st.phase == BattleState.PHASE_PLAYER:
			check(st.turn == 3, "进入第 3 回合")
			check(st.radar_pos.x < 0, "雷达持续时间结束后失效")
	# 炮火支援：把敌人拉到可见范围内
	var st2 := make_state(GameData.HUMAN, 0, [])
	var scout := _find_unit(st2, "scout", true)
	var enemy2: Dictionary = st2.get_enemy_units()[0]
	var spot := _free_neighbor_of(st2, scout.pos, [enemy2.pos])
	enemy2.pos = spot
	enemy2.hp = 40
	st2._update_visibility()
	check(st2.get_artillery_centers().has(spot), "炮火支援应能选中可见敌人所在格")
	check(not st2.get_artillery_centers().has(far_core), "炮火支援不能选中迷雾中的格子")
	var kills0 := int(st2.stats.kills)
	check(st2.use_artillery(spot), "炮火支援应可使用")
	check(st2.command_points == 0, "炮火支援消耗 2 指挥点")
	check(st2.artillery_cd == BattleState.ARTILLERY_COOLDOWN, "炮火支援进入冷却")
	check(not st2.units.has(int(enemy2.id)), "炮火支援应能击毁范围内敌人")
	check(int(st2.stats.kills) == kills0 + 1, "炮击击毁应计入击毁数")
	var got_cmd := false
	var got_hit := false
	for e2 in st2.consume_events():
		if str(e2.get("type", "")) == "commander" and str(e2.get("kind", "")) == "artillery":
			got_cmd = true
		elif str(e2.get("type", "")) == "hit" and str(e2.get("source", "")) == "artillery":
			got_hit = true
	check(got_cmd and got_hit, "炮火支援应产生 commander 与 hit 事件")
	check(not st2.use_artillery(scout.pos), "无敌人的位置不能呼叫炮火支援")
	# 进度：冷却递减，指挥点上限
	for i in 5:
		if st2.phase != BattleState.PHASE_PLAYER:
			break
		st2.end_player_turn()
		_run_enemy_phase(st2)
		# 防止测试状态被 AI 打崩：只检查不崩溃
		if st2.phase != BattleState.PHASE_PLAYER:
			break
	check(st2.command_points <= st2.max_command_points, "指挥点不超过上限")
	if st2.phase == BattleState.PHASE_PLAYER:
		check(st2.turn == 6, "回合推进正常")
		check(st2.artillery_cd == 0, "炮火支援冷却随回合回落")
		check(st2.command_points >= 4, "指挥点随回合回复")

func test_objective_and_ai() -> void:
	section("目标、胜负与增援")
	var st := make_state(GameData.HUMAN, 0, [])
	var core: Dictionary = st.structures[st.enemy_core_id]
	core.hp = 1
	var mgunner := _find_unit(st, "mgunner", true)
	var spot := _free_neighbor_of(st, core.pos)
	check(spot.x >= 0, "核心旁边有空位")
	mgunner.pos = spot
	mgunner.ap = 2
	mgunner.cooldowns[0] = 0
	st._update_visibility()
	var bsk := st.get_skill(mgunner, 0)
	check(st.is_valid_skill_target_at(mgunner, bsk, core.pos, true), "核心应可被攻击")
	check(st.use_skill(int(mgunner.id), 0, core.pos), "攻击核心应成功")
	check(not st.structures.has(st.enemy_core_id), "敌方月辉枢纽应被摧毁")
	check(st.phase == BattleState.PHASE_VICTORY, "摧毁月辉枢纽后应获胜")
	check(st.result_turn >= 1, "胜利记录回合")
	var st2 := make_state(GameData.HUMAN, 0, [])
	st2._remove_dead([], [st2.player_core_id])
	check(st2.phase == BattleState.PHASE_DEFEAT, "我方核心被毁应立即战败")
	# 增援
	var st3 := make_state(GameData.HUMAN, 0, [])
	var spawned := false
	for round_i in 5:
		if st3.phase != BattleState.PHASE_PLAYER:
			break
		st3.end_player_turn()
		for e in st3.consume_events():
			if str(e.get("type", "")) == "spawn" and int(e.get("faction", 0)) == st3.enemy_faction:
				spawned = true
		var guard := 0
		while st3.phase == BattleState.PHASE_ENEMY and guard < 3000:
			guard += 1
			var acted := st3.enemy_step()
			if not acted:
				st3.end_enemy_turn()
		check(guard < 3000, "敌方回合不应卡死")
		for e in st3.consume_events():
			if str(e.get("type", "")) == "spawn" and int(e.get("faction", 0)) == st3.enemy_faction:
				spawned = true
	check(spawned, "敌方应派出增援")
	check(st3.phase == BattleState.PHASE_PLAYER or st3.phase == BattleState.PHASE_DEFEAT or st3.phase == BattleState.PHASE_VICTORY, "多次回合后阶段有效")

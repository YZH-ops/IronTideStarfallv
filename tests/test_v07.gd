extends SceneTree
## v0.7 新增机制的无头测试：地图通路、科技、浮桥、EMP、电子鸟、茶壶、泰坦与星辉新兵种。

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
	test_data_v07()
	test_connectivity_guard()
	test_tactical_drone()
	test_electronic_bird()
	test_emp_and_teapot()
	test_engineer_bridge_and_demolition()
	test_tech_and_final_solution()
	test_elf_new_units()
	test_narrative_and_map()
	print("\nv0.7 Checks: ", checks, "  Failures: ", failures.size())
	if failures.is_empty():
		print("V0.7 TESTS PASSED")
	quit(0 if failures.is_empty() else 1)

func make_state(faction: int = GameData.HUMAN) -> BattleState:
	var st := BattleState.new()
	st.setup(faction, 0, [], 42)
	st.consume_events()
	return st

func reveal_all(st: BattleState) -> void:
	for r in range(st.rows):
		for c in range(st.cols):
			st.visible[r][c] = true
			st.explored[r][c] = true

func free_tile(st: BattleState, center: Vector2i, dmin: int = 1, dmax: int = 24, avoid: Array = []) -> Vector2i:
	for d in range(dmin, dmax + 1):
		for r in range(st.rows):
			for c in range(st.cols):
				var p := Vector2i(c, r)
				if BattleState.hex_distance(center, p) != d:
					continue
				if not st.in_bounds(p) or avoid.has(p):
					continue
				if not st.terrain_passable(st.terrain_at(p)) or st.occupied(p):
					continue
				if st.node_at.has(p) or not st.get_entity_at(p).is_empty():
					continue
				return p
	return Vector2i(-1, -1)

func free_tile_at_distance(st: BattleState, center: Vector2i, distance: int) -> Vector2i:
	return free_tile(st, center, distance, distance)

func add_unit(st: BattleState, def_id: String, faction: int, pos: Vector2i, apply_upgrades: bool = false) -> Dictionary:
	var uid := st._create_unit(def_id, faction, pos, apply_upgrades)
	if uid <= 0:
		return {}
	return st.units.get(uid, {})

func add_structure(st: BattleState, def_id: String, faction: int, pos: Vector2i) -> Dictionary:
	var sid := st._create_structure(def_id, faction, pos, 1.0)
	if sid <= 0:
		return {}
	return st.structures.get(sid, {})

func find_bridge_spot(st: BattleState) -> Dictionary:
	for r in range(st.rows):
		for c in range(st.cols):
			var p := Vector2i(c, r)
			if st.terrain_at(p) != "water":
				continue
			for nb in BattleState.neighbors(p):
				if not st.in_bounds(nb):
					continue
				if not st.terrain_passable(st.terrain_at(nb)) or st.occupied(nb):
					continue
				if st.node_at.has(nb) or not st.get_entity_at(nb).is_empty():
					continue
				return {"water": p, "land": nb}
	return {}

func test_data_v07() -> void:
	section("静态数据")
	var human_ids := ["tactical_drone", "electronic_bird", "emp_trooper", "firebug", "teapot", "black_fox", "titan"]
	for uid in human_ids:
		check(GameData.UNITS.has(uid), "存在人类新单位 %s" % uid)
		check(int(GameData.UNITS[uid].faction) == GameData.HUMAN, "%s 属于人类" % uid)
	var elf_ids := ["necromancer", "skeleton", "chaos_mage", "astral_marksman", "thunder_mage", "moonsteel_guard", "astral_rider", "astral_colossus"]
	for uid2 in elf_ids:
		check(GameData.UNITS.has(uid2), "存在星辉新单位 %s" % uid2)
		check(int(GameData.UNITS[uid2].faction) == GameData.ELF, "%s 属于星辉" % uid2)
	check(int(GameData.get_unit_def("engineer").hp) == 52 and int(GameData.get_unit_def("engineer").move) == 3, "工兵血量与移动力下调")
	check(GameData.get_unit_def("tactical_drone").get("ignores_terrain", false), "战术无人机无视地形")
	check(int(GameData.get_unit_def("tactical_drone").move) == 7, "战术无人机高速移动")
	check(bool(GameData.get_unit_def("electronic_bird").get("stealth_static", false)), "电子鸟具有静止隐身")
	check(int(GameData.get_unit_def("electronic_bird").vision) == 3, "电子鸟拥有 3 格视野")
	check(int(GameData.get_unit_def("emp_trooper").get("attack_limit", 2)) == 1, "磁暴步兵每回合只能攻击一次")
	check(int(GameData.get_unit_def("emp_trooper").skills[1].radius) == 4, "EMP 范围半径 4")
	check(str(GameData.get_unit_def("teapot").skills[0].effect) == "delayed_barrage", "茶壶需要延迟炮击")
	check(str(GameData.get_unit_def("teapot").skills[0].target) == "tile", "茶壶无法直接攻击敌人")
	check(int(GameData.get_unit_def("black_fox").get("start_rank", 0)) == 2, "黑狐出生即王牌")
	check(GameData.get_unit_def("titan").is_boss, "泰坦是终极单位")
	check(int(GameData.get_unit_def("titan").get("pop", 0)) == 6, "泰坦占用 6 人口")
	check(bool(GameData.get_unit_def("titan").get("bridge_blocked", false)), "泰坦无法驶上浮桥")
	check(str(GameData.get_unit_def("astral_marksman").skills[1].effect) == "pierce_line", "神射法师拥有直线贯穿")
	check(bool(GameData.get_unit_def("thunder_mage").get("thunder_attacks", false)), "雷电法师攻击附带压制")
	check(GameData.get_unit_def("astral_colossus").is_boss, "星穹巨像是可建造 BOSS")
	check(str(GameData.get_unit_def("astral_colossus").producer) == "sanctum_e", "星穹巨像由星穹圣所生产")
	check(GameData.STRUCTURES.has("tech_h") and GameData.STRUCTURES.has("sanctum_e"), "新增轨道科技中心与星穹圣所")
	check(GameData.STRUCTURES["tech_h"].researches.size() == 4, "轨道科技中心有四项研究")
	check(GameData.STRUCTURES["tech_h"].produces.has("tactical_drone") and GameData.STRUCTURES["tech_h"].produces.has("black_fox"), "科技中心生产新人类单位")
	check(GameData.STRUCTURES["sanctum_e"].produces.has("astral_colossus"), "星穹圣所生产 BOSS")
	check(GameData.build_order(GameData.HUMAN).has("tech_h"), "人类可建造科技中心")
	check(GameData.build_order(GameData.ELF).has("sanctum_e"), "星辉可建造圣所")
	check(GameData.enemy_spawn_pool(GameData.ELF).has("necromancer"), "敌方增援池包含亡灵法师")
	check(GameData.enemy_spawn_pool(GameData.ELF).has("thunder_mage"), "敌方增援池包含雷电法师")
	check(GameData.enemy_sanctum_pool().has("astral_marksman"), "圣所增援池包含神射法师")
	check(int(GameData.MISSIONS[0].pop_cap) == 24 and int(GameData.MISSIONS[0].enemy_pop_cap) == 10, "人口上限已调整")
	check(int(GameData.MISSIONS[0].get("enemy_colossus_turn", 0)) == 10, "星穹巨像有定时登场")
	check(int(GameData.FINAL_SOLUTION_COST.gears) == 700 and int(GameData.FINAL_SOLUTION_COST.aether) == 150, "最终方案消耗巨大")
	check(GameData.get_unit_def("firebug").skills[0].has("bonus_light"), "纵火者对轻甲伤害更高")
	check(GameData.get_unit_def("black_fox").skills[0].has("bonus_armored"), "反器材步枪对重甲伤害更高")

func test_connectivity_guard() -> void:
	section("步兵通路保护")
	var st := make_state()
	reveal_all(st)
	# 原始地图上，12 个资源点都应当能安全修建采集器，且每个合法建筑点都不切断步兵通路。
	for nd in st.nodes:
		check(st._infantry_connectivity_ok(nd.pos), "资源点 %s 上的采集器不会堵死通路" % str(nd.pos))
	for p in st.get_valid_build_tiles("workshop_h"):
		check(st._infantry_connectivity_ok(p), "合法建筑点 %s 不切断步兵通路" % str(p))
	# 人为制造唯一通道：把 12 列改成山体，只留 (12,8) 一格；此时在通道上建造必须被拒绝。
	var wall_col := 12
	for r in range(st.rows):
		st.terrain[r][wall_col] = "mountain"
	st.terrain[8][wall_col] = "plain"
	var gap := Vector2i(wall_col, 8)
	check(st.would_block_infantry_route(gap), "唯一通道格被识别为不可切断")
	st.gears = 5000
	st.aether = 5000
	st.terrain[8][10] = "plain"
	var bridge_head := add_structure(st, "workshop_h", st.player_faction, Vector2i(10, 8))
	check(not bridge_head.is_empty(), "测试用营房就位")
	check(not st.can_build_at("workshop_h", gap), "会堵死步兵通路的建筑不能放置")
	check(st._in_build_zone(gap), "测试通道确实在建造范围内")

func test_tactical_drone() -> void:
	section("战术无人机")
	var st := make_state()
	reveal_all(st)
	var center := Vector2i(8, 9)
	var dpos := free_tile(st, center, 1, 6)
	var drone := add_unit(st, "tactical_drone", GameData.HUMAN, dpos)
	if drone.is_empty():
		check(false, "无法创建战术无人机")
		return
	var block_pos := free_tile(st, dpos, 1, 1)
	if block_pos.x < 0:
		block_pos = free_tile(st, dpos, 1, 2)
	var wall := add_structure(st, "workshop_h", st.player_faction, block_pos)
	check(not wall.is_empty(), "战术无人机测试障碍就位")
	var reach := st.get_reachable(drone)
	check(reach.dist.has(block_pos), "战术无人机可穿过被建筑占据的格子")
	check(not st.unit_can_stop_at(drone, block_pos, reach), "战术无人机不能停在建筑上")
	check(not st.get_move_destinations(drone).has(block_pos), "无人机移动终点过滤占据格")
	var water_pos := Vector2i(-1, -1)
	for r in range(st.rows):
		for c in range(st.cols):
			if st.terrain_at(Vector2i(c, r)) == "water":
				water_pos = Vector2i(c, r)
				break
		if water_pos.x >= 0:
			break
	check(water_pos.x >= 0 and st.unit_can_enter_terrain(drone, water_pos), "战术无人机可越过深水")
	var scout: Dictionary = st.get_player_units()[0]
	check(not st.unit_can_enter_terrain(scout, water_pos), "普通步兵不能进入深水")
	check(bool(GameData.get_unit_def("tactical_drone").skills[0].ignore_los), "战术无人机攻击无视视线阻挡")
	var tank_pos := free_tile(st, center, 2, 8)
	var tank := add_unit(st, "tank", GameData.HUMAN, tank_pos)
	if not tank.is_empty():
		var water_adjacent := find_bridge_spot(st)
		check(not water_adjacent.is_empty(), "找到可用于浮桥测试的水域")
		if not water_adjacent.is_empty():
			check(not st.unit_can_enter_terrain(tank, water_adjacent.water), "坦克无法进入水域")
			check(st.unit_can_enter_terrain(drone, water_adjacent.water), "无人机仍可越过水域")

func test_electronic_bird() -> void:
	section("电子鸟")
	var st := make_state()
	reveal_all(st)
	var bpos := free_tile(st, Vector2i(8, 12), 1, 8)
	var bird := add_unit(st, "electronic_bird", GameData.HUMAN, bpos)
	if bird.is_empty():
		check(false, "无法创建电子鸟")
		return
	check(st.unit_is_stealthed(bird), "电子鸟开局静止时隐身")
	check(st.get_unit_def(bird).get("cannot_attack", false), "电子鸟无法攻击")
	var ai_ids: Array = []
	for e in st._ai_player_entities():
		if str(e.kind) == "unit":
			ai_ids.append(int(e.id))
	check(not ai_ids.has(int(bird.id)), "敌军目标列表忽略隐匿电子鸟")
	var dest := free_tile(st, bpos, 1, 1)
	if dest.x < 0:
		dest = free_tile(st, bpos, 1, 2)
	check(st.move_unit(int(bird.id), dest), "电子鸟可以高速移动")
	check(not st.unit_is_stealthed(st.units[int(bird.id)]), "电子鸟移动后显形")
	var after_move: Dictionary = st.units[int(bird.id)]
	check(int(after_move.ap) >= 1, "电子鸟移动后还有行动点")
	check(st.use_skill(int(bird.id), 0, after_move.pos), "电子鸟使用静默巡航")
	check(st.unit_is_stealthed(st.units[int(bird.id)]), "静默巡航让电子鸟重新隐身")
	# 敌人靠近 1 格会显形
	var enemy_adj := free_tile(st, after_move.pos, 1, 1)
	if enemy_adj.x >= 0:
		var foe := add_unit(st, "ranger", GameData.ELF, enemy_adj)
		if not foe.is_empty():
			check(not st.unit_is_stealthed(st.units[int(bird.id)]), "敌人靠近 1 格会揭破隐身")
			var visible_ids: Array = []
			for e2 in st._ai_player_entities():
				if str(e2.kind) == "unit":
					visible_ids.append(int(e2.id))
			check(visible_ids.has(int(bird.id)), "显形后电子鸟回到敌军目标列表")

func test_emp_and_teapot() -> void:
	section("磁暴步兵与茶壶")
	var st := make_state()
	reveal_all(st)
	st.gears = 3000
	st.aether = 3000
	var emp := add_unit(st, "emp_trooper", GameData.HUMAN, Vector2i(11, 6))
	var tower := add_structure(st, "tower_e", GameData.ELF, Vector2i(8, 6))
	var ally := add_unit(st, "scout", GameData.HUMAN, Vector2i(9, 6))
	var enemy := add_unit(st, "ranger", GameData.ELF, Vector2i(7, 6))
	var out_pos := free_tile_at_distance(st, Vector2i(8, 6), 5)
	var outside: Dictionary = add_unit(st, "ranger", GameData.ELF, out_pos) if out_pos.x >= 0 else {}
	if emp.is_empty() or tower.is_empty():
		check(false, "EMP 测试布置失败")
		return
	var tower_id := int(tower.id)
	var ally_id := int(ally.get("id", 0))
	var enemy_id := int(enemy.get("id", 0))
	var outside_id := int(outside.get("id", 0))
	var use_ok := st.use_skill(int(emp.id), 1, Vector2i(8, 6))
	check(use_ok, "磁暴步兵可以投射 EMP")
	if use_ok:
		check(int(st.structures[tower_id].disabled_turns) == 2, "防御建筑被瘫痪 2 回合")
		check(int(st.units[ally_id].move_lock) == 1, "范围内友军被 EMP 波及")
		check(int(st.units[enemy_id].move_lock) == 1, "范围内敌军失去移动能力")
		if not outside.is_empty():
			check(int(st.units[outside_id].move_lock) == 0, "范围外单位不受 EMP 影响")
		check(st.get_reachable(st.units[int(emp.id)]).dist.size() == 1, "EMP 期间不能移动")
		check(int(st.units[int(emp.id)].attacks_left) == 0, "磁暴步兵已用完本回合攻击次数")
		check(st.skill_disabled_reason(st.units[int(emp.id)], 0).find("攻击次数") >= 0, "磁暴步兵每回合只能攻击一次")
	var st2 := make_state()
	reveal_all(st2)
	st2.gears = 3000
	st2.aether = 3000
	var teapot := add_unit(st2, "teapot", GameData.HUMAN, Vector2i(11, 6))
	var victim := add_unit(st2, "ranger", GameData.ELF, Vector2i(8, 6))
	if teapot.is_empty() or victim.is_empty():
		check(false, "茶壶测试布置失败")
		return
	victim.max_hp = 1000
	victim.hp = 1000
	var victim_id := int(victim.id)
	var target := Vector2i(8, 6)
	check(st2.use_skill(int(teapot.id), 0, target), "茶壶可以引导曲射炮击")
	check(int(st2.units[victim_id].hp) == 1000, "茶壶引导时不会立即造成伤害")
	check(bool(st2.units[int(teapot.id)].channeling), "茶壶进入引导状态")
	check(st2.get_reachable(st2.units[int(teapot.id)]).dist.size() == 1, "茶壶引导期间不能移动")
	st2.turn += 1
	st2._resolve_delayed_barrages(st2.player_faction)
	check(int(st2.units[victim_id].hp) < 1000, "茶壶的炮弹在下个回合落下并造成伤害")
	check(not bool(st2.units[int(teapot.id)].channeling), "茶壶开火后解除引导")

func test_engineer_bridge_and_demolition() -> void:
	section("工兵浮桥与王牌爆破")
	var st := make_state()
	reveal_all(st)
	st.gears = 3000
	st.aether = 3000
	var spot := find_bridge_spot(st)
	check(not spot.is_empty(), "找到可架设浮桥的水域与岸边")
	if spot.is_empty():
		return
	var engineer := add_unit(st, "engineer", GameData.HUMAN, spot.land)
	if engineer.is_empty():
		check(false, "无法创建浮桥工兵")
		return
	var water_pos: Vector2i = spot.water
	check(st.use_skill(int(engineer.id), 2, water_pos), "工兵可以在相邻水面架设浮桥")
	check(st.terrain_at(water_pos) == BattleState.BRIDGE_TERRAIN, "水面地形变为浮桥")
	var tank := add_unit(st, "tank", GameData.HUMAN, free_tile(st, spot.land, 2, 8))
	var teapot := add_unit(st, "teapot", GameData.HUMAN, free_tile(st, spot.land, 2, 8))
	var titan := add_unit(st, "titan", GameData.HUMAN, free_tile(st, spot.land, 2, 8))
	if not tank.is_empty():
		check(not st.unit_can_enter_terrain(tank, water_pos), "坦克无法驶入浮桥")
	if not teapot.is_empty():
		check(not st.unit_can_enter_terrain(teapot, water_pos), "茶壶无法驶入浮桥")
	if not titan.is_empty():
		check(not st.unit_can_enter_terrain(titan, water_pos), "泰坦无法驶入浮桥")
	var scout := add_unit(st, "scout", GameData.HUMAN, free_tile(st, spot.land, 2, 8))
	if not scout.is_empty():
		check(st.unit_can_enter_terrain(scout, water_pos), "步兵可以通过浮桥")
	var st2 := make_state()
	reveal_all(st2)
	st2.gears = 3000
	st2.aether = 3000
	var land := free_tile(st2, Vector2i(8, 9), 1, 5)
	var adjacent := free_tile(st2, land, 1, 1)
	if adjacent.x < 0:
		adjacent = free_tile(st2, land, 1, 2)
	var eng2 := add_unit(st2, "engineer", GameData.HUMAN, land)
	if not eng2.is_empty():
		check(st2.is_skill_locked(eng2, st2.get_skill(eng2, 4)), "特种爆破在非王牌时锁定")
		eng2.rank = 2
		eng2.xp = 3
		var target_st := add_structure(st2, "altar_e", GameData.ELF, adjacent)
		check(not target_st.is_empty(), "爆破目标建筑就位")
		if not target_st.is_empty():
			var target_st_id := int(target_st.id)
			check(st2.use_skill(int(eng2.id), 4, adjacent), "王牌工兵部署炸药包")
			check(not st2.structures.has(target_st_id), "炸药包直接炸毁敌方建筑")

func test_tech_and_final_solution() -> void:
	section("轨道科技与最终方案")
	var st := make_state()
	reveal_all(st)
	st.gears = 50000
	st.aether = 50000
	var center := add_structure(st, "tech_h", st.player_faction, free_tile(st, Vector2i(7, 9), 1, 5))
	var workshop := add_structure(st, "workshop_h", st.player_faction, free_tile(st, Vector2i(7, 9), 1, 5))
	var heavy := add_structure(st, "heavy_h", st.player_faction, free_tile(st, Vector2i(7, 9), 1, 5))
	if center.is_empty() or workshop.is_empty() or heavy.is_empty():
		check(false, "科技测试建筑布置失败")
		return
	var center_id := int(center.id)
	check(st.production_disabled_reason(center_id, "tactical_drone").find("无人战术协议") >= 0, "未研究前无法生产战术无人机")
	check(st.production_disabled_reason(center_id, "black_fox").find("高级武器计划") >= 0, "未研究前无法生产黑狐")
	check(st.tech_disabled_reason(center_id, "tech_final").find("高级武器计划") >= 0, "最终方案需要高级武器计划")
	var before_gears := st.gears
	check(st.enqueue_research(center_id, "tech_drone"), "可以开始研究无人战术协议")
	check(st.gears < before_gears, "研究立即扣除资源")
	var qitem: Dictionary = st.structures[center_id].queue[0]
	check(str(qitem.get("kind", "")) == "tech", "科研项目进入建筑队列")
	qitem.turns_left = 1
	st._begin_player_turn(false)
	reveal_all(st)
	check(st.has_tech("tech_drone"), "无人战术协议研究完成")
	check(st.production_disabled_reason(center_id, "tactical_drone") == "", "研究后科技中心可生产战术无人机")
	check(st.production_disabled_reason(center_id, "electronic_bird") == "", "研究后科技中心可生产电子鸟")
	check(st.production_disabled_reason(center_id, "black_fox") != "", "高级武器尚未解锁")
	st._complete_research("tech_emp", center)
	st._complete_research("tech_advanced", center)
	st._complete_research("tech_final", center)
	check(st.has_tech("tech_emp") and st.has_tech("tech_final"), "其他科技可以被研究完成")
	check(st.production_disabled_reason(int(workshop.id), "emp_trooper") == "", "磁暴步兵生产解锁")
	check(st.production_disabled_reason(int(workshop.id), "firebug") == "", "纵火者生产解锁")
	check(st.production_disabled_reason(int(heavy.id), "teapot") == "", "茶壶生产解锁")
	check(st.production_disabled_reason(center_id, "black_fox") == "", "黑狐生产解锁")
	# 最终方案投放
	var freason := st.commander_disabled_reason(BattleState.COMMANDER_FINAL)
	check(freason == "", "最终方案就绪：%s" % freason)
	var targets := st.get_final_solution_targets()
	check(not targets.is_empty(), "存在合法的泰坦投放点")
	if targets.is_empty():
		return
	var center_pos: Vector2i = st.structures[center_id].pos
	for op in targets:
		check(BattleState.hex_distance(center_pos, op) <= 6, "投放点位于轨道科技中心 6 格内")
	var drop: Vector2i = targets[0]
	var gears_before := st.gears
	var aether_before := st.aether
	check(st.use_final_solution(drop), "可以呼叫泰坦投放")
	var titan: Dictionary = {}
	for u in st.get_units_of(GameData.HUMAN):
		if str(u.def_id) == "titan":
			titan = u
			break
	check(not titan.is_empty(), "泰坦已投放")
	check(int(titan.get("ap", 0)) == 1, "泰坦部署回合只有 1 行动点")
	check(st.gears == gears_before - 700 and st.aether == aether_before - 150, "最终方案扣除巨额资源")
	check(st.unit_ignores_terrain_effects(titan), "泰坦无视地形影响")
	check(st.unit_move_cost_to(titan, Vector2i(4, 6)) == 1, "泰坦无视地形移动消耗")
	check(st.commander_disabled_reason(BattleState.COMMANDER_FINAL).find("泰坦已经在一线") >= 0, "同时只能存在一台泰坦")
	check(st.use_final_solution(drop) == false, "第二台泰坦无法投放")
	# 没有科技中心时应当禁用
	var st_none := make_state()
	reveal_all(st_none)
	st_none.researched_techs.append("tech_final")
	check(st_none.commander_disabled_reason(BattleState.COMMANDER_FINAL).find("轨道科技中心") >= 0, "科技中心被毁则无法投放泰坦")

func test_elf_new_units() -> void:
	section("星辉新兵种与 BOSS")
	var st := make_state()
	reveal_all(st)
	var necro := add_unit(st, "necromancer", GameData.ELF, free_tile(st, Vector2i(20, 10), 1, 6))
	if necro.is_empty():
		check(false, "无法创建亡灵法师")
		return
	check(not st._ai_choose_summon(necro).is_empty(), "AI 会选择召唤技能")
	var before_skel := 0
	for u in st.get_units_of(GameData.ELF):
		if str(u.def_id) == "skeleton":
			before_skel += 1
	st._perform_skill(necro, 1, necro.pos)
	var after_skel := 0
	var summoned_ap := 0
	for u2 in st.get_units_of(GameData.ELF):
		if str(u2.def_id) == "skeleton":
			after_skel += 1
			summoned_ap = int(u2.ap)
	check(after_skel >= before_skel + 2, "亡灵法师召唤骸骨士兵")
	check(summoned_ap == 0, "召唤出的骸骨士兵当回合不能行动")
	# 雷电法师的压制
	var st2 := make_state()
	reveal_all(st2)
	var thunder := add_unit(st2, "thunder_mage", GameData.ELF, Vector2i(11, 6))
	var victim := add_unit(st2, "scout", GameData.HUMAN, Vector2i(9, 6))
	if not thunder.is_empty() and not victim.is_empty():
		victim.max_hp = 999
		victim.hp = 999
		var victim_id := int(victim.id)
		st2._perform_skill(thunder, 0, Vector2i(9, 6))
		check(int(st2.units[victim_id].ap_penalty_next) == 1, "雷电命中后目标下回合行动力 -1")
		check(int(st2.units[victim_id].move_lock) == 1, "雷电命中后目标下回合无法移动")
		st2._reset_units(GameData.HUMAN)
		check(int(st2.units[victim_id].ap) == 1, "目标下回合实际只有 1 行动点")
	# 神射法师的直线贯穿
	var st3 := make_state()
	reveal_all(st3)
	st3.gears = 3000
	st3.aether = 3000
	var line_units: Array = []
	var marksman := add_unit(st3, "astral_marksman", GameData.ELF, Vector2i(7, 3))
	for i in 3:
		var pu := add_unit(st3, "scout", GameData.HUMAN, Vector2i(8 + i, 3))
		if not pu.is_empty():
			line_units.append(int(pu.id))
			pu.max_hp = 999
			pu.hp = 999
	if not marksman.is_empty() and line_units.size() >= 2:
		var hp_before: Array = []
		for lid in line_units:
			hp_before.append(int(st3.units[lid].hp))
		st3._perform_skill(marksman, 1, Vector2i(11, 3))
		for i in line_units.size():
			check(int(st3.units[line_units[i]].hp) < int(hp_before[i]), "贯穿魔矢命中直线上的第 %d 个目标" % (i + 1))
	# 星穹圣所与定时巨像
	var st4 := make_state()
	check(st4.enemy_boss_structure_id > 0 and st4.structures.has(st4.enemy_boss_structure_id), "战役中存在星穹圣所")
	if st4.structures.has(st4.enemy_boss_structure_id):
		check(str(st4.structures[st4.enemy_boss_structure_id].def_id) == "sanctum_e", "圣所定义正确")
	check(not GameData.enemy_sanctum_pool().is_empty(), "圣所有独立增援池")
	st4.turn = 10
	st4._maybe_spawn_enemy_colossus()
	var found_colossus := false
	for u3 in st4.get_units_of(GameData.ELF):
		if str(u3.def_id) == "astral_colossus":
			found_colossus = true
	check(found_colossus, "第 10 回合星穹巨像投入战场")
	check(st4.enemy_colossus_spawned, "巨像登场标记已设置")

func test_narrative_and_map() -> void:
	section("地图叙事与地标")
	var st := make_state()
	check(int(st.map_def.get("landmarks", []).size()) >= 5, "地图有地标注记")
	check(str(st.landmark_at(Vector2i(3, 8)).get("name", "")) == "轨道登陆点", "轨道登陆点地标存在")
	check(st.narrative_seen.has("轨道登陆点"), "开局会记录轨道登陆点")
	if not st.get_player_units().is_empty():
		var scout: Dictionary = st.get_player_units()[0]
		scout.pos = Vector2i(9, 8)
		st._check_narrative()
		check(st.narrative_seen.has("银叶大道"), "靠近银叶大道会记录新的地标")
	check(st.map_def.has("sanctum_e"), "地图定义了星穹圣所位置")

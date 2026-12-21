extends SceneTree
## 自动通关测试：用一个脚本玩家验证“奥斯塔特 · 废墟”单场战役可以被通关。
## 运行：godot --headless --path . --script tests/test_campaign.gd

var failures: Array = []
var checks := 0

func check(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		failures.append(msg)
		print("  [FAIL] ", msg)

func _init() -> void:
	var seeds := [1337, 2024, 711, 4242]
	var wins := 0
	for seed_v in seeds:
		var res := _run_battle(GameData.HUMAN, 0, [], int(seed_v), 70)
		print("CAMPAIGN 奥斯塔特 seed=", seed_v, " => ", _outcome_name(int(res.outcome)), " 回合=", res.turns, " 击杀=", res.kills, " 损失=", res.losses, " 生产=", res.produced, " 占领=", res.captures, " 敌核心HP=", res.get("enemy_core_hp", -1), " 敌建筑=", res.get("enemy_structs", -1), " 敌单位=", res.get("enemy_units", -1), " 我方单位=", res.get("player_units", -1))
		if int(res.outcome) == BattleState.PHASE_VICTORY:
			wins += 1
	print("CAMPAIGN 胜率：", wins, "/", seeds.size())
	check(wins >= 1, "奥斯塔特战役应可通关（至少一次脚本尝试成功）")
	check(wins >= 3, "奥斯塔特战役在四种随机种子下应保持可通关（至少 3/4）")
	print("\nCampaign Checks: ", checks, "  Failures: ", failures.size())
	if failures.is_empty():
		print("CAMPAIGN TESTS PASSED")
	quit(0 if failures.is_empty() else 1)

func _outcome_name(p: int) -> String:
	match p:
		BattleState.PHASE_VICTORY:
			return "VICTORY"
		BattleState.PHASE_DEFEAT:
			return "DEFEAT"
	return "TIMEOUT(phase=%d)" % p

func _run_battle(faction: int, mi: int, ups: Array, seed_v: int, max_turns: int) -> Dictionary:
	var st := BattleState.new()
	st.setup(faction, mi, ups, seed_v)
	st.consume_events()
	var safety := 0
	while st.phase != BattleState.PHASE_VICTORY and st.phase != BattleState.PHASE_DEFEAT and st.turn <= max_turns and safety < 20000:
		safety += 1
		_bot_use_commander(st)
		_bot_manage_base(st, mi, faction)
		# 逐一让所有部队行动；无法继续行动的部队不会被反复选中导致其他部队闲置。
		var guard := 0
		var stuck: Dictionary = {}
		while guard < 50:
			guard += 1
			var progressed := false
			for u in st.get_player_units():
				if st.phase != BattleState.PHASE_PLAYER:
					break
				var uid := int(u.id)
				if not st.units.has(uid) or int(u.ap) <= 0 or stuck.has(uid):
					continue
				var ap_before := int(u.ap)
				_bot_play_unit(st, u, mi, faction)
				if int(u.ap) < ap_before:
					progressed = true
				else:
					stuck[uid] = true
			if not progressed or st.phase != BattleState.PHASE_PLAYER:
				break
		if st.phase != BattleState.PHASE_PLAYER:
			break
		st.end_player_turn()
		st.consume_events()
		var inner := 0
		while st.phase == BattleState.PHASE_ENEMY and inner < 3000:
			inner += 1
			var acted := st.enemy_step()
			st.consume_events()
			if not acted:
				st.end_enemy_turn()
				st.consume_events()
		if inner >= 3000:
			print("  WARN: enemy turn loop guard hit")
			break
	return {
		"outcome": st.phase, "turns": st.turn,
		"kills": int(st.stats.kills), "losses": int(st.stats.losses),
		"produced": int(st.stats.produced), "captures": int(st.stats.captures),
		"enemy_core_hp": int(st.get_enemy_core().get("hp", 0)),
		"enemy_structs": st.get_enemy_structures().size(),
		"enemy_units": st.get_enemy_units().size(),
		"player_units": st.get_player_units().size()
	}

func _bot_manage_base(st: BattleState, _mi: int, faction: int) -> void:
	# 开局先建步兵营房与重装工厂
	for bid in [GameData.barracks_structure_id(faction), GameData.heavy_structure_id(faction)]:
		var has_it := false
		for s in st.get_player_structures():
			if str(s.def_id) == str(bid):
				has_it = true
				break
		if has_it:
			continue
		if st.build_disabled_reason(str(bid)) != "":
			continue
		var tiles := st.get_valid_build_tiles(str(bid))
		if tiles.is_empty():
			continue
		var core := st.get_player_core()
		var best_tile: Vector2i = tiles[0]
		var best_score := -99999.0
		for p in tiles:
			var score := 0.0
			if not core.is_empty():
				score -= float(BattleState.hex_distance(p, core.pos)) * 6.0
			for e in st.get_enemy_units():
				score -= float(BattleState.hex_distance(p, e.pos)) * 2.0
			if score > best_score:
				best_score = score
				best_tile = p
		if st.build_structure(str(bid), best_tile):
			st.consume_events()
	# 统计医疗/工兵/侦察单位（含生产队列）；工兵单独计数，用于补采和采集器。
	var medic_count := 0
	var engineer_count := 0
	var scout_count := 0
	for u in st.get_player_units():
		if str(u.def_id) == "medic_drone":
			medic_count += 1
		elif str(u.def_id) == "engineer":
			engineer_count += 1
		elif str(u.def_id) == "scout":
			scout_count += 1
	for s in st.get_player_structures():
		for item in s.queue:
			if str(item.def_id) == "medic_drone":
				medic_count += 1
			elif str(item.def_id) == "engineer":
				engineer_count += 1
			elif str(item.def_id) == "scout":
				scout_count += 1
	var heavy_id := GameData.heavy_structure_id(faction)
	var barracks_id := GameData.barracks_structure_id(faction)
	for s in st.get_player_structures():
		if bool(s.under_construction):
			continue
		var sdef := st.get_structure_def(s)
		if sdef.produces.is_empty():
			continue
		if bool(sdef.is_core):
			if engineer_count == 0:
				if st.production_disabled_reason(int(s.id), "engineer") == "" and st.enqueue_production(int(s.id), "engineer"):
					st.consume_events()
					engineer_count += 1
			elif medic_count == 0:
				if st.production_disabled_reason(int(s.id), "medic_drone") == "" and st.enqueue_production(int(s.id), "medic_drone"):
					st.consume_events()
					medic_count += 1
			elif scout_count < 2 and s.queue.is_empty() and int(st.gears) >= 100:
				if st.production_disabled_reason(int(s.id), "scout") == "" and st.enqueue_production(int(s.id), "scout"):
					st.consume_events()
					scout_count += 1
			continue
		var prefs: Array = _bot_unit_prefs(st, faction, str(s.def_id), barracks_id, heavy_id)
		for attempt in 2:
			if s.queue.size() >= 2:
				break
			var done := false
			for ud in prefs:
				if st.production_disabled_reason(int(s.id), str(ud)) == "":
					if st.enqueue_production(int(s.id), str(ud)):
						st.consume_events()
						done = true
					break
			if not done:
				break

func _bot_unit_prefs(st: BattleState, faction: int, struct_def_id: String, barracks_id: String, heavy_id: String) -> Array:
	var mg := 0
	var sn := 0
	var gr := 0
	var tank := 0
	var hound := 0
	for u in st.get_player_units():
		match str(u.def_id):
			"mgunner":
				mg += 1
			"sniper":
				sn += 1
			"grenadier":
				gr += 1
			"tank":
				tank += 1
			"hound":
				hound += 1
	for s in st.get_player_structures():
		for item in s.queue:
			match str(item.def_id):
				"mgunner":
					mg += 1
				"sniper":
					sn += 1
				"grenadier":
					gr += 1
				"tank":
					tank += 1
				"hound":
					hound += 1
	if struct_def_id == heavy_id:
		if tank == 0 and int(st.gears) >= 160 and int(st.aether) >= 2:
			return ["tank", "hound"]
		if hound < 2:
			return ["hound", "tank"]
		return ["tank", "hound"]
	if struct_def_id != barracks_id:
		return []
	if mg <= sn and mg <= gr:
		return ["mgunner", "sniper", "grenadier"]
	if sn <= gr:
		return ["sniper", "grenadier", "mgunner"]
	return ["grenadier", "mgunner", "sniper"]

func _bot_use_commander(st: BattleState) -> void:
	if st.phase != BattleState.PHASE_PLAYER:
		return
	# 敌方核心还不在视野内时，用雷达揭示其位置，争取用炮火直接消耗核心。
	var core_pos := Vector2i(-1, -1)
	if st.structures.has(st.enemy_core_id):
		core_pos = st.structures[st.enemy_core_id].pos
	if core_pos.x >= 0 and not st.is_visible(core_pos) and st.command_points >= BattleState.RADAR_COST + BattleState.ARTILLERY_COST:
		if st.commander_disabled_reason(BattleState.COMMANDER_RADAR) == "":
			if st.use_radar(core_pos):
				st.consume_events()
	if st.commander_disabled_reason(BattleState.COMMANDER_ARTILLERY) != "":
		return
	var best_center := Vector2i(-1, -1)
	var best_score := 0.0
	for p in st.get_artillery_centers():
		var victims := st.artillery_victims(p)
		var score := 0.0
		for v in victims:
			if str(v.kind) == "unit":
				score += 2.0
			else:
				score += 1.0
		if score > best_score:
			best_score = score
			best_center = p
	if best_center.x >= 0 and best_score >= 2.0:
		if st.use_artillery(best_center):
			st.consume_events()

func _bot_goals(st: BattleState, unit: Dictionary, mi: int, faction: int) -> Array:
	var role := str(unit.role)
	if str(unit.def_id) == "engineer":
		# 工兵优先前往最近的空置资源点修建采集器。
		var nearest_node := Vector2i(-1, -1)
		var best_nd := 99999
		for nd in st.nodes:
			if int(nd.owner) == faction and _collector_at(st, nd.pos) > 0:
				continue
			if st.get_entity_at(nd.pos).size() > 0:
				continue
			var d := BattleState.hex_distance(unit.pos, nd.pos)
			if d < best_nd:
				best_nd = d
				nearest_node = nd.pos
		if nearest_node.x >= 0:
			return [nearest_node]
	if role == "support":
		# 辅助单位跟随最近的战斗单位
		var nearest := Vector2i(-1, -1)
		var best_d := 99999
		for u in st.get_player_units():
			if int(u.id) == int(unit.id) or str(u.role) == "support":
				continue
			var d := BattleState.hex_distance(unit.pos, u.pos)
			if d < best_d:
				best_d = d
				nearest = u.pos
		if nearest.x >= 0:
			return [nearest]
	var mission := st.mission
	var goals: Array = []
	if str(mission.objective) == GameData.OBJ_HOLD_NODES:
		for nd in st.nodes:
			if bool(nd.objective) and int(nd.owner) != faction:
				goals.append(nd.pos)
		if goals.is_empty():
			for nd in st.nodes:
				if bool(nd.objective):
					goals.append(nd.pos)
	else:
		if st.structures.has(st.enemy_core_id):
			goals.append(st.structures[st.enemy_core_id].pos)
		var core_pos: Vector2i = st.structures[st.enemy_core_id].pos if st.structures.has(st.enemy_core_id) else Vector2i(-1, -1)
		# 外圈壁垒、炮台与兵营本身也是目标：不然部队会挤在墙外反复挨打。
		for es in st.get_enemy_structures():
			if es.pos != core_pos:
				goals.append(es.pos)
		if str(mission.objective) == GameData.OBJ_BOSS_AND_CORE and st.boss_id > 0 and st.units.has(st.boss_id):
			goals.append(st.units[st.boss_id].pos)
	if goals.is_empty():
		for e in st.get_enemy_units():
			goals.append(e.pos)
	return goals

func _collector_at(st: BattleState, pos: Vector2i) -> int:
	for s in st.structures.values():
		if s.pos == pos and str(s.def_id) == "collector_h":
			return int(s.id)
	return 0

func _distance_field(st: BattleState, goals: Array) -> Dictionary:
	var dist: Dictionary = {}
	var open: Array = []
	for g in goals:
		if st.in_bounds(g) and st.terrain_passable(st.terrain_at(g)):
			if not dist.has(g):
				dist[g] = 0
				open.append(g)
	var guard := 0
	while not open.is_empty() and guard < 5000:
		guard += 1
		var bi := 0
		var bc := int(dist[open[0]])
		for i in range(1, open.size()):
			if int(dist[open[i]]) < bc:
				bc = int(dist[open[i]])
				bi = i
		var cur: Vector2i = open[bi]
		open.remove_at(bi)
		for nb in BattleState.neighbors(cur):
			if not st.in_bounds(nb) or not st.terrain_passable(st.terrain_at(nb)):
				continue
			var nc := int(dist[cur]) + int(GameData.TERRAIN_INFO[st.terrain_at(nb)].cost)
			if not dist.has(nb) or nc < int(dist[nb]):
				dist[nb] = nc
				if not open.has(nb):
					open.append(nb)
	return dist

func _score_target(st: BattleState, unit: Dictionary, skill: Dictionary, kind: String, ent: Dictionary) -> float:
	var dmg := st.preview_damage(unit, skill, kind, ent)
	var weight := 1.0
	if kind == "unit":
		match str(ent.role):
			"support":
				weight = 1.45
			"ranged", "artillery":
				weight = 1.25
			"boss":
				weight = 1.8
			"heavy":
				weight = 1.1
	else:
		var sdef := st.get_structure_def(ent)
		if bool(sdef.is_core):
			weight = 1.3
		elif bool(ent.get("is_spawner", false)):
			weight = 1.2
		elif bool(sdef.get("is_turret", false)):
			weight = 1.1
		else:
			weight = 0.9
	var score := float(dmg) * weight
	if dmg >= int(ent.hp):
		score += 40.0
	if str(st.mission.objective) != GameData.OBJ_HOLD_NODES:
		if (kind == "structure" and int(ent.id) == st.enemy_core_id) or (kind == "unit" and int(ent.id) == st.boss_id):
			score += 180.0
	return score

func _bot_pick_action(st: BattleState, unit: Dictionary) -> Dictionary:
	var def := st.get_unit_def(unit)
	var skills: Array = def.skills
	# 工兵优先修建采集器
	if str(unit.def_id) == "engineer":
		for i in skills.size():
			var sk_b: Dictionary = skills[i]
			if str(sk_b.effect) != "build_collector":
				continue
			if int(unit.ap) < int(sk_b.ap) or int(unit.cooldowns[i]) > 0:
				continue
			if int(sk_b.get("cost_gears", 0)) > int(st.gears):
				continue
			if st.is_skill_locked(unit, sk_b):
				continue
			var node_targets := st.get_valid_skill_targets(unit, i, true)
			if not node_targets.is_empty():
				return {"idx": i, "target": node_targets[0], "score": 1500.0}
	# 治疗优先
	for i in skills.size():
		var sk: Dictionary = skills[i]
		if str(sk.effect) != "heal":
			continue
		if st.is_skill_locked(unit, sk):
			continue
		if int(unit.ap) < int(sk.ap) or int(unit.cooldowns[i]) > 0:
			continue
		var best_pos := Vector2i(-1, -1)
		var best_heal := 0.0
		for pos in st.get_valid_skill_targets(unit, i, true):
			var ent := st.get_entity_at(pos)
			if ent.is_empty():
				continue
			var te := st.get_entity(str(ent.kind), int(ent.id))
			if te.is_empty():
				continue
			var missing := int(te.max_hp) - int(te.hp)
			if missing < 18:
				continue
			var score := float(min(missing, int(round(float(sk.power)))))
			if int(te.hp) * 100 < int(te.max_hp) * 45:
				score += 20.0
			if str(ent.kind) == "unit" and str(te.role) != "support":
				score += 5.0
			if score > best_heal:
				best_heal = score
				best_pos = pos
		if best_pos.x >= 0:
			return {"idx": i, "target": best_pos, "score": 1000.0 + best_heal}
	# 攻击技能
	var best := {}
	var best_score := 0.0
	for i in skills.size():
		var sk2: Dictionary = skills[i]
		if str(sk2.effect) != "damage":
			continue
		if st.is_skill_locked(unit, sk2):
			continue
		if int(unit.ap) < int(sk2.ap) or int(unit.cooldowns[i]) > 0:
			continue
		if str(sk2.target) == "self":
			var victims := st.affected_targets_for_preview(unit, sk2, unit.pos)
			if victims.size() >= 2:
				var total := 0.0
				for v in victims:
					var ent2 := st.get_entity(str(v.kind), int(v.id))
					if not ent2.is_empty():
						total += _score_target(st, unit, sk2, str(v.kind), ent2)
				if total > best_score:
					best_score = total
					best = {"idx": i, "target": unit.pos, "score": total}
		elif str(sk2.target) == "tile":
			for pos2 in st.get_valid_skill_targets(unit, i, true):
				var victims2 := st.affected_targets_for_preview(unit, sk2, pos2)
				if victims2.size() < 2:
					continue
				var total2 := 0.0
				for v in victims2:
					var ent3 := st.get_entity(str(v.kind), int(v.id))
					if not ent3.is_empty():
						total2 += _score_target(st, unit, sk2, str(v.kind), ent3)
				if total2 > best_score:
					best_score = total2
					best = {"idx": i, "target": pos2, "score": total2}
		elif str(sk2.target) == "enemy":
			for pos3 in st.get_valid_skill_targets(unit, i, true):
				var ent4 := st.get_entity_at(pos3)
				if ent4.is_empty():
					continue
				var te4 := st.get_entity(str(ent4.kind), int(ent4.id))
				if te4.is_empty():
					continue
				var sc := _score_target(st, unit, sk2, str(ent4.kind), te4)
				if sc > best_score:
					best_score = sc
					best = {"idx": i, "target": pos3, "score": sc}
	return best

func _bot_choose_move(st: BattleState, unit: Dictionary, mi: int, faction: int) -> Vector2i:
	var goals := _bot_goals(st, unit, mi, faction)
	if goals.is_empty():
		return unit.pos
	var df := _distance_field(st, goals)
	var reach := st.get_reachable(unit)
	var enemies := st.get_enemy_units()
	var role := str(unit.role)
	var best_pos: Vector2i = unit.pos
	var best_score := -999999.0
	for p in reach.dist.keys():
		var score := -float(int(df.get(p, 9999))) * 100.0
		var node := st.get_node_at(p)
		if str(unit.def_id) == "engineer":
			# 工兵必须站在资源点旁边而不是站在资源点上，才能修建采集器。
			if not node.is_empty():
				continue
		elif not node.is_empty():
			score -= 6.0
		var terr := st.terrain_at(p)
		if role in ["ranged", "artillery", "support"]:
			if terr == "forest":
				score += 14.0
			elif terr == "trench":
				score += 12.0
			elif terr == "hill":
				score += 10.0
			elif terr == "highpoint":
				score += 16.0
			for e in enemies:
				if BattleState.hex_distance(p, e.pos) <= 1:
					score -= 22.0
		else:
			if terr == "forest":
				score += 8.0
			elif terr == "trench":
				score += 6.0
			elif terr == "hill" or terr == "highpoint":
				score += 4.0
		# 友军之间保持一点距离，避免挤成一团
		for u in st.get_player_units():
			if int(u.id) != int(unit.id) and u.pos == p:
				score -= 5.0
		if score > best_score:
			best_score = score
			best_pos = p
	return best_pos

func _bot_play_unit(st: BattleState, unit: Dictionary, mi: int, faction: int) -> void:
	var safety := 0
	while safety < 10 and st.units.has(int(unit.id)) and st.phase == BattleState.PHASE_PLAYER and int(unit.ap) > 0:
		safety += 1
		var act := _bot_pick_action(st, unit)
		if not act.is_empty():
			var ok := st.use_skill(int(unit.id), int(act.idx), act.target)
			st.consume_events()
			if not ok:
				break
			continue
		var dest := _bot_choose_move(st, unit, mi, faction)
		if dest == unit.pos or dest.x < 0:
			break
		var moved := st.move_unit(int(unit.id), dest)
		st.consume_events()
		if not moved:
			break

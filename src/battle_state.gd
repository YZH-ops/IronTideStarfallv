class_name BattleState
extends RefCounted
## 六边形回合制战斗核心。不依赖任何界面节点，可用于无头测试。

const PHASE_PLAYER := GameData.PHASE_PLAYER
const PHASE_ENEMY := GameData.PHASE_ENEMY
const PHASE_VICTORY := GameData.PHASE_VICTORY
const PHASE_DEFEAT := GameData.PHASE_DEFEAT

const EVEN_DIRS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(-1, -1), Vector2i(0, -1), Vector2i(-1, 1), Vector2i(0, 1)]
const ODD_DIRS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, -1), Vector2i(0, 1), Vector2i(1, 1)]

const COMMANDER_RADAR := "radar"
const COMMANDER_ARTILLERY := "artillery"
const COMMANDER_FINAL := "final"
const RADAR_COST := 1
const RADAR_COOLDOWN := 3
const RADAR_RADIUS := 4
const RADAR_LAST_TURNS := 2
const ARTILLERY_COST := 2
const ARTILLERY_COOLDOWN := 4
const ARTILLERY_RADIUS := 1
const ARTILLERY_UNIT_DAMAGE := 80
const ARTILLERY_STRUCTURE_DAMAGE := 115
# 全局伤害缩放：在保留兵种差异的同时，让交火更接近 RTS 的节奏。
const GLOBAL_DAMAGE_SCALE := 0.70
const HIGH_GROUND_HILL_MULT := 1.15
const HIGH_GROUND_POINT_MULT := 1.20
const FLANK_2_BONUS := 1.15
const FLANK_3_BONUS := 1.30
const TRENCH_RANGED_MULT := 0.60
const TRENCH_MELEE_MULT := 0.85
const COLLECTOR_ID := "collector_h"
const TECH_CENTER_ID := "tech_h"
const FINAL_UNIT_ID := "titan"
const ENEMY_BOSS_STRUCTURE_ID := "sanctum_e"
const ENEMY_BUILDABLE_BOSS_ID := "astral_colossus"
const BRIDGE_TERRAIN := "float_bridge"

var player_faction := GameData.HUMAN
var enemy_faction := GameData.ELF
var mission_index := 0
var mission: Dictionary = {}
var map_def: Dictionary = {}
var biome := "forest"
var cols := 20
var rows := 14
var terrain: Array = []
var nodes: Array = []
var node_at: Dictionary = {}
var units: Dictionary = {}
var structures: Dictionary = {}
var next_id := 1
var gears := 0
var aether := 0
var income_gears := 0
var income_aether := 0
var pop_cap := 7
var upgrades: Array = []
var upgrade_flags: Dictionary = {}
var turn := 1
var phase := PHASE_PLAYER
var events: Array = []
var logs: Array = []
var hold_count := 0
var hold_target := 2
var hold_needed := 3
var boss_id := 0
var boss_defeated := false
var player_core_id := 0
var enemy_core_id := 0
var enemy_cap := 5
var stats: Dictionary = {"kills": 0, "losses": 0, "produced": 0, "built": 0, "captures": 0}
var visible: Array = []
var explored: Array = []
var ai_queue: Array = []
var ai_index := 0
var result_turn := 0
var rng := RandomNumberGenerator.new()
# 指挥官技能：指挥点、冷却与雷达扫描区域
var command_points := 2
var max_command_points := 5
var radar_cd := 0
var artillery_cd := 0
var radar_pos := Vector2i(-1, -1)
var radar_until_turn := -1
# 轨道科技研究与地图叙事
var researched_techs: Array = []
var terrain_version := 0
var narrative_seen: Dictionary = {}
var enemy_boss_structure_id := 0
var enemy_colossus_spawned := false
var spawner_pools: Dictionary = {}

# ---------------------------------------------------------------------------
# 基础几何与地形
# ---------------------------------------------------------------------------

static func _offset_to_cube(pos: Vector2i) -> Vector3i:
	var q := pos.x - int(floor(float(pos.y) / 2.0))
	return Vector3i(q, pos.y, -q - pos.y)

static func hex_distance(a: Vector2i, b: Vector2i) -> int:
	var ca := _offset_to_cube(a)
	var cb := _offset_to_cube(b)
	return max(abs(ca.x - cb.x), max(abs(ca.y - cb.y), abs(ca.z - cb.z)))

static func _line_cube_round(x: float, y: float, z: float) -> Vector3i:
	var rx := roundi(x)
	var ry := roundi(y)
	var rz := roundi(z)
	var dx := abs(float(rx) - x)
	var dy := abs(float(ry) - y)
	var dz := abs(float(rz) - z)
	if dx > dy and dx > dz:
		rx = -ry - rz
	elif dy > dz:
		ry = -rx - rz
	else:
		rz = -rx - ry
	return Vector3i(rx, ry, rz)

static func _line_cube_to_offset(c: Vector3i) -> Vector2i:
	return Vector2i(c.x + int(floor(float(c.y) / 2.0)), c.y)

static func hex_line(from: Vector2i, to: Vector2i) -> Array:
	var a := _offset_to_cube(from)
	var b := _offset_to_cube(to)
	var dist := hex_distance(from, to)
	var out: Array = []
	for i in range(dist + 1):
		var t := 0.0 if dist == 0 else float(i) / float(dist)
		var cube := Vector3(
			float(a.x) + float(b.x - a.x) * t,
			float(a.y) + float(b.y - a.y) * t,
			float(a.z) + float(b.z - a.z) * t
		)
		var rounded := _line_cube_round(cube.x, cube.y, cube.z)
		out.append(_line_cube_to_offset(rounded))
	return out

static func neighbors(pos: Vector2i) -> Array:
	var dirs: Array = EVEN_DIRS if pos.y % 2 == 0 else ODD_DIRS
	var out: Array = []
	for d in dirs:
		out.append(pos + d)
	return out

func in_bounds(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.y >= 0 and pos.x < cols and pos.y < rows

func terrain_at(pos: Vector2i) -> String:
	if not in_bounds(pos):
		return "water"
	return str(terrain[pos.y][pos.x])

func terrain_info_at(pos: Vector2i) -> Dictionary:
	return GameData.terrain_info(terrain_at(pos))

func terrain_passable(terr: String) -> bool:
	return bool(GameData.TERRAIN_INFO.get(terr, {}).get("passable", false))

func move_cost(pos: Vector2i) -> int:
	return int(GameData.TERRAIN_INFO.get(terrain_at(pos), {}).get("cost", 99))

# ---------------------------------------------------------------------------
# 单位地形规则：浮桥重型限制、泰坦与战术无人机的特殊移动
# ---------------------------------------------------------------------------

func unit_ignores_terrain(unit: Dictionary) -> bool:
	return bool(get_unit_def(unit).get("ignores_terrain", false))

func unit_ignores_occupancy(unit: Dictionary) -> bool:
	return bool(get_unit_def(unit).get("ignores_occupancy", false))

func unit_bridge_blocked(unit: Dictionary) -> bool:
	return bool(get_unit_def(unit).get("bridge_blocked", false))

func unit_ignores_terrain_effects(unit: Dictionary) -> bool:
	return bool(get_unit_def(unit).get("ignore_terrain_debuff", false))

func unit_can_enter_terrain(unit: Dictionary, pos: Vector2i) -> bool:
	if not in_bounds(pos):
		return false
	if unit_ignores_terrain(unit):
		return true
	var terr := terrain_at(pos)
	if not terrain_passable(terr):
		return false
	if terr == BRIDGE_TERRAIN and unit_bridge_blocked(unit):
		return false
	return true

func unit_move_cost_to(unit: Dictionary, pos: Vector2i) -> int:
	if unit_ignores_terrain(unit) or bool(get_unit_def(unit).get("ignores_terrain_cost", false)):
		return 1
	return move_cost(pos)

func unit_can_stop_at(unit: Dictionary, pos: Vector2i, reach: Dictionary) -> bool:
	if not reach.get("dist", {}).has(pos):
		return false
	if pos == unit.pos:
		return false
	# 战术无人机可以穿过单位与建筑，但不能停在其他单位或建筑上。
	return get_entity_at(pos).is_empty()

func unit_is_stealthed(unit: Dictionary) -> bool:
	if not bool(get_unit_def(unit).get("stealth_static", false)):
		return false
	if bool(unit.get("moved", false)) and int(unit.get("stealth_override_turn", -1)) != turn:
		return false
	for other in units.values():
		if int(other.id) != int(unit.id) and int(other.faction) != int(unit.faction) and hex_distance(other.pos, unit.pos) <= 1:
			return false
	for st in structures.values():
		if int(st.faction) != int(unit.faction) and hex_distance(st.pos, unit.pos) <= 1:
			return false
	return true

func unit_hidden_from_faction(unit: Dictionary, faction: int) -> bool:
	return int(unit.faction) != faction and unit_is_stealthed(unit)

func is_visible(pos: Vector2i) -> bool:
	if not in_bounds(pos):
		return false
	return bool(visible[pos.y][pos.x])

func world_visual_signature() -> int:
	# 供世界层判断“资源点 + 战争迷雾”的缓存纹理是否需要重绘。
	var sig := 17
	for r in range(rows):
		for c in range(cols):
			var code := 0
			if bool(visible[r][c]):
				code = 2
			elif bool(explored[r][c]):
				code = 1
			sig = (sig * 131 + code + c * 7 + r * 13) % 2147483647
	for nd in nodes:
		sig = (sig * 131 + int(nd.owner) * 3 + int(nd.kind == "aether") + 5) % 2147483647
	return sig

# ---------------------------------------------------------------------------
# 世界搭建
# ---------------------------------------------------------------------------

func setup(p_faction: int, p_mission_index: int, p_upgrades: Array, seed_value: int = -1) -> void:
	events.clear()
	logs.clear()
	units.clear()
	structures.clear()
	nodes.clear()
	node_at.clear()
	next_id = 1
	researched_techs.clear()
	terrain_version = 0
	narrative_seen.clear()
	enemy_boss_structure_id = 0
	enemy_colossus_spawned = false
	spawner_pools.clear()
	player_faction = p_faction
	enemy_faction = GameData.other_faction(p_faction)
	mission_index = p_mission_index
	mission = GameData.MISSIONS[p_mission_index]
	map_def = GameData.MAPS[mission["map"]]
	biome = str(map_def["biome"])
	cols = int(map_def["cols"])
	rows = int(map_def["rows"])
	upgrades = p_upgrades.duplicate()
	upgrade_flags.clear()
	for u in upgrades:
		upgrade_flags[str(u)] = true
	gears = int(mission.start_gears) + (80 if has_upgrade("stockpile") else 0)
	aether = int(mission.start_aether)
	pop_cap = int(mission.pop_cap) + (2 if has_upgrade("doctrine") else 0)
	enemy_cap = int(mission.enemy_pop_cap)
	turn = 1
	phase = PHASE_PLAYER
	hold_count = 0
	hold_target = int(mission.hold_rounds)
	hold_needed = int(mission.hold_needed)
	boss_id = 0
	boss_defeated = false
	player_core_id = 0
	enemy_core_id = 0
	stats = {"kills": 0, "losses": 0, "produced": 0, "built": 0, "captures": 0}
	result_turn = 0
	ai_queue = []
	ai_index = 0
	command_points = 2
	max_command_points = 5
	radar_cd = 0
	artillery_cd = 0
	radar_pos = Vector2i(-1, -1)
	radar_until_turn = -1
	rng.seed = seed_value if seed_value >= 0 else (20261221 + p_mission_index * 101 + p_faction * 7)
	_build_terrain()
	_build_nodes()
	visible = _bool_grid(false)
	explored = _bool_grid(false)
	# 双方核心
	var player_side := _side_key(player_faction)
	var enemy_side := _side_key(enemy_faction)
	var pdef_id := GameData.primary_core_id(player_faction)
	player_core_id = _create_structure(pdef_id, player_faction, map_def["core_" + player_side], 1.0)
	var edef_id := GameData.primary_core_id(enemy_faction)
	enemy_core_id = _create_structure(edef_id, enemy_faction, map_def["core_" + enemy_side], float(mission.enemy_core_hp_mul))
	_mark_enemy_spawner(enemy_core_id, int(mission.enemy_core_first), int(mission.enemy_core_every))
	# 敌方额外建筑
	if bool(mission.extra_barracks):
		var bpos: Vector2i = map_def["barracks_" + enemy_side]
		var bid := _create_structure(GameData.barracks_structure_id(enemy_faction), enemy_faction, bpos, 1.0)
		_mark_enemy_spawner(bid, int(mission.enemy_barracks_first), int(mission.enemy_barracks_every))
	if bool(mission.extra_turret):
		var tpos: Vector2i = map_def["turret_" + enemy_side]
		_create_structure(GameData.turret_structure_id(enemy_faction), enemy_faction, tpos, 1.0)
	if enemy_faction == GameData.ELF and bool(mission.get("extra_sanctum", false)) and map_def.has("sanctum_e"):
		var spos: Vector2i = map_def["sanctum_e"]
		enemy_boss_structure_id = _create_structure(ENEMY_BOSS_STRUCTURE_ID, enemy_faction, spos, 1.0)
		if enemy_boss_structure_id > 0:
			_mark_enemy_spawner(enemy_boss_structure_id, int(mission.get("enemy_sanctum_first", 6)), int(mission.get("enemy_sanctum_every", 7)))
			spawner_pools[enemy_boss_structure_id] = GameData.enemy_sanctum_pool()
	# 敌方防御工事（星辉壁垒、月棱重炮台等）
	var defenses: Array = map_def.get("defenses_" + enemy_side, [])
	for d in defenses:
		var dpos: Vector2i = d.pos
		_create_structure(str(d.def_id), enemy_faction, dpos, 1.0)
	# 初始部队
	var p_starts: Array = map_def["starts_" + player_side]
	var p_ids := GameData.starter_unit_ids(player_faction)
	for i in p_ids.size():
		_create_unit(str(p_ids[i]), player_faction, p_starts[i], true)
	var e_starts: Array = map_def["starts_" + enemy_side]
	var e_ids := GameData.starter_unit_ids(enemy_faction)
	for i in e_ids.size():
		_create_unit(str(e_ids[i]), enemy_faction, e_starts[i], false)
	if bool(mission.boss):
		var bpos2: Vector2i = map_def["boss_" + enemy_side]
		boss_id = _create_unit(GameData.boss_unit_id(enemy_faction), enemy_faction, bpos2, false)
		logs.append({"text": "侦察到敌方统帅：%s" % units[boss_id].name, "tone": "info"})
	# 开局只有我方单位与建筑周围的视野；不再预先标出全图资源点与敌军建筑。
	_update_visibility()
	_update_income()
	_log("战斗开始。目标：%s" % GameData.objective_title(mission), "turn")
	_begin_player_turn(true)
	_check_narrative()

func landmark_at(pos: Vector2i) -> Dictionary:
	for lm in map_def.get("landmarks", []):
		if lm.pos == pos:
			return lm
	return {}

func narrative_progress() -> Dictionary:
	var total := 0
	var seen := 0
	var last := ""
	var next := ""
	for lm in map_def.get("landmarks", []):
		total += 1
		var nm := str(lm.get("name", ""))
		if narrative_seen.has(nm):
			seen += 1
			last = nm
		elif next == "":
			next = nm
	return {"seen": seen, "total": total, "last": last, "next": next}

func _check_narrative() -> void:
	if str(map_def.get("biome", "")) != "ruins":
		return
	for lm in map_def.get("landmarks", []):
		var lname := str(lm.get("name", ""))
		if lname == "" or narrative_seen.has(lname):
			continue
		var radius := int(lm.get("radius", 2))
		var found := false
		for u in get_player_units():
			if hex_distance(u.pos, lm.pos) <= radius:
				found = true
				break
		if not found:
			continue
		narrative_seen[lname] = true
		_log("发现地标：%s。%s" % [lname, str(lm.get("desc", ""))], "info")
		_ev("narrative", {
			"name": lname, "desc": str(lm.get("desc", "")), "kind": str(lm.get("kind", "")),
			"pos": lm.pos, "faction": player_faction
		})

func _build_terrain() -> void:
	terrain = []
	var data: Array = map_def["rows_data"]
	for r in range(rows):
		var row: Array = []
		var line := str(data[r])
		for c in range(cols):
			var ch := line.substr(c, 1)
			row.append(str(GameData.CHAR_TO_TERRAIN.get(ch, "plain")))
		terrain.append(row)

func _build_nodes() -> void:
	var src: Array = map_def["nodes"]
	for i in src.size():
		var n: Dictionary = src[i]
		var nd := {"id": i, "pos": n.pos, "kind": str(n.kind), "owner": int(n.owner), "objective": str(mission.objective) == GameData.OBJ_HOLD_NODES}
		nodes.append(nd)
		node_at[nd.pos] = i

func _bool_grid(value: bool) -> Array:
	var grid: Array = []
	for r in range(rows):
		var row: Array = []
		for c in range(cols):
			row.append(value)
		grid.append(row)
	return grid

func _side_key(faction: int) -> String:
	return "h" if faction == GameData.HUMAN else "e"

# ---------------------------------------------------------------------------
# 实体创建与查询
# ---------------------------------------------------------------------------

func has_upgrade(id: String) -> bool:
	return upgrade_flags.has(id)

func _create_unit(def_id: String, faction: int, pos: Vector2i, apply_upgrades: bool) -> int:
	var def := GameData.get_unit_def(def_id)
	if def.is_empty():
		return 0
	var max_hp := int(def.hp)
	var atk := int(def.atk)
	if apply_upgrades and faction == player_faction:
		if has_upgrade("hull"):
			max_hp = int(round(float(max_hp) * 1.15))
		if has_upgrade("arms"):
			atk = int(round(float(atk) * 1.15))
	var id := next_id
	next_id += 1
	var cds: Array = []
	for _i in def.skills.size():
		cds.append(0)
	var start_rank := int(def.get("start_rank", 0))
	if start_rank > 0 and not apply_upgrades:
		start_rank = int(def.get("start_rank", 0))
	var start_xp := 0
	if start_rank >= 2:
		start_xp = GameData.RANK_ACE_XP
	elif start_rank == 1:
		start_xp = GameData.RANK_VETERAN_XP
	var max_attacks := int(def.get("attack_limit", 2))
	var unit := {
		"id": id, "def_id": def_id, "name": str(def.name), "faction": faction, "pos": pos,
		"hp": max_hp, "max_hp": max_hp, "atk": atk, "armor": int(def.armor),
		"move": int(def.move), "range_min": int(def.range_min), "range_max": int(def.range_max),
		"vision": int(def.vision), "pop": int(def.pop), "ap": 2, "cooldowns": cds,
		"guard": false, "is_boss": bool(def.is_boss), "role": str(def.role),
		"art": str(def.art), "is_raider": false, "xp": start_xp, "rank": start_rank,
		"moved": false, "callsign": str(def.get("callsign", "")),
		"crew": str(def.get("crew", "")), "voice_profile": str(def.get("voice_profile", "")),
		"max_attacks": max_attacks, "attacks_left": max_attacks,
		"move_lock": 0, "ap_penalty_next": 0, "channeling": false,
		"barrage_target": Vector2i(-1, -1), "barrage_turn": -1, "barrage_skill_idx": -1,
		"stealth_override_turn": -1
	}
	units[id] = unit
	return id

func _create_structure(def_id: String, faction: int, pos: Vector2i, hp_mul: float = 1.0) -> int:
	var def := GameData.get_structure_def(def_id)
	if def.is_empty():
		return 0
	var max_hp := int(round(float(def.hp) * hp_mul))
	var id := next_id
	next_id += 1
	var st := {
		"id": id, "def_id": def_id, "name": str(def.name), "faction": faction, "pos": pos,
		"hp": max_hp, "max_hp": max_hp, "armor": int(def.armor), "vision": int(def.vision),
		"under_construction": false, "build_left": 0, "queue": [],
		"is_spawner": false, "spawn_every": 0, "spawn_countdown": 0,
		"art": str(def.art), "is_collector": bool(def.get("is_collector", false)),
		"disabled_turns": 0, "queue_kind": ""
	}
	structures[id] = st
	if bool(st.is_collector):
		var nd := get_node_at(pos)
		if not nd.is_empty():
			nd.owner = faction
	return id

func _mark_enemy_spawner(structure_id: int, first_delay: int, every: int) -> void:
	if not structures.has(structure_id):
		return
	var st: Dictionary = structures[structure_id]
	st.is_spawner = true
	st.spawn_countdown = max(1, first_delay)
	st.spawn_every = max(1, every)

func get_unit(id: int) -> Dictionary:
	return units.get(id, {})

func get_structure(id: int) -> Dictionary:
	return structures.get(id, {})

func get_unit_def(unit: Dictionary) -> Dictionary:
	if unit.is_empty() or not unit.has("def_id"):
		return {}
	return GameData.get_unit_def(str(unit.def_id))

static func rank_from_xp(xp: int) -> int:
	if xp >= GameData.RANK_ACE_XP:
		return 2
	if xp >= GameData.RANK_VETERAN_XP:
		return 1
	return 0

func unit_rank(unit: Dictionary) -> int:
	return clamp(int(unit.get("rank", 0)), 0, 2)

func unit_rank_name(unit: Dictionary) -> String:
	return str(GameData.ACE_RANK_NAMES[unit_rank(unit)])

func is_skill_locked(unit: Dictionary, skill: Dictionary) -> bool:
	return bool(skill.get("ace", false)) and unit_rank(unit) < 2

func get_structure_def(st: Dictionary) -> Dictionary:
	return GameData.get_structure_def(str(st.def_id))

func get_skill(unit: Dictionary, idx: int) -> Dictionary:
	var def := get_unit_def(unit)
	if def.is_empty():
		return {}
	var arr: Array = def.skills
	if idx < 0 or idx >= arr.size():
		return {}
	return arr[idx]

func get_units_of(faction: int) -> Array:
	var arr: Array = []
	for u in units.values():
		if int(u.faction) == faction:
			arr.append(u)
	arr.sort_custom(func(a, b): return int(a.id) < int(b.id))
	return arr

func get_structures_of(faction: int) -> Array:
	var arr: Array = []
	for s in structures.values():
		if int(s.faction) == faction:
			arr.append(s)
	arr.sort_custom(func(a, b): return int(a.id) < int(b.id))
	return arr

func get_player_units() -> Array:
	return get_units_of(player_faction)

func get_enemy_units() -> Array:
	return get_units_of(enemy_faction)

func get_player_structures() -> Array:
	return get_structures_of(player_faction)

func get_enemy_structures() -> Array:
	return get_structures_of(enemy_faction)

func get_player_core() -> Dictionary:
	return structures.get(player_core_id, {})

func get_enemy_core() -> Dictionary:
	return structures.get(enemy_core_id, {})

func get_entity_at(pos: Vector2i) -> Dictionary:
	for u in units.values():
		if u.pos == pos:
			return {"kind": "unit", "id": int(u.id), "faction": int(u.faction), "pos": pos}
	for s in structures.values():
		if s.pos == pos:
			return {"kind": "structure", "id": int(s.id), "faction": int(s.faction), "pos": pos}
	return {}

func get_entity(kind: String, id: int) -> Dictionary:
	if kind == "unit":
		return units.get(id, {})
	return structures.get(id, {})

func get_entity_pos(kind: String, id: int) -> Vector2i:
	var ent := get_entity(kind, id)
	if ent.is_empty():
		return Vector2i(-1, -1)
	return ent.pos

func occupied(pos: Vector2i) -> bool:
	return not get_entity_at(pos).is_empty()

func get_node_at(pos: Vector2i) -> Dictionary:
	if node_at.has(pos):
		return nodes[int(node_at[pos])]
	return {}

func node_by_id(id: int) -> Dictionary:
	if id >= 0 and id < nodes.size():
		return nodes[id]
	return {}

func pop_used(faction: int) -> int:
	var total := 0
	for u in units.values():
		if int(u.faction) == faction:
			total += int(u.pop)
	return total

func pop_reserved(faction: int) -> int:
	if faction != player_faction:
		return 0
	var total := 0
	for s in structures.values():
		if int(s.faction) != faction:
			continue
		for item in s.queue:
			if str(item.get("kind", "unit")) == "tech":
				continue
			var def := GameData.get_unit_def(str(item.def_id))
			total += int(def.get("pop", 0))
	return total

func has_pop_space(faction: int, extra_pop: int) -> bool:
	if faction == player_faction:
		return pop_used(faction) + pop_reserved(faction) + extra_pop <= pop_cap
	return pop_used(faction) + extra_pop <= enemy_cap

func owned_nodes(faction: int) -> int:
	var n := 0
	for nd in nodes:
		if int(nd.owner) == faction:
			n += 1
	return n

func owned_objective_nodes(faction: int) -> int:
	var n := 0
	for nd in nodes:
		if bool(nd.objective) and int(nd.owner) == faction:
			n += 1
	return n

func objective_node_count() -> int:
	var n := 0
	for nd in nodes:
		if bool(nd.objective):
			n += 1
	return n

func _adjacent_unit_count(pos: Vector2i, faction: int) -> int:
	var n := 0
	for u in units.values():
		if int(u.faction) == faction and hex_distance(u.pos, pos) == 1:
			n += 1
	return n

func _aura_damage_mult(faction: int, pos: Vector2i) -> float:
	var best := 1.0
	for st in structures.values():
		if int(st.faction) != faction or bool(st.get("under_construction", false)):
			continue
		var sdef := get_structure_def(st)
		var r := int(sdef.get("aura_radius", 0))
		if r > 0 and hex_distance(st.pos, pos) <= r:
			best = min(best, float(sdef.get("aura_damage_mult", 1.0)))
	return best

func unit_status_tags(unit: Dictionary) -> Array:
	var tags: Array = []
	var def := get_unit_def(unit)
	var terr := terrain_at(unit.pos)
	if unit_ignores_terrain_effects(unit):
		tags.append("无视地形：不受地形加成与掩护影响")
	else:
		if terr == "highpoint":
			tags.append("制高点：伤害 +20% / 射程 +1")
		elif terr == "hill":
			tags.append("高点：伤害 +15% / 射程 +1")
		if terr == "trench":
			tags.append("战壕掩护：远程伤害 -40%")
		elif terr == "forest":
			tags.append("植被掩体：远程伤害 -25%")
	if unit_bridge_blocked(unit):
		tags.append("重型装甲：无法通过工兵浮桥")
	var surrounded := _adjacent_unit_count(unit.pos, GameData.other_faction(int(unit.faction)))
	if surrounded >= 3:
		tags.append("被包围（3+ 敌人）：受到伤害 +30%")
	elif surrounded >= 2:
		tags.append("被包围（2 个敌人）：受到伤害 +15%")
	if bool(unit.get("guard", false)):
		tags.append("防御姿态：受到伤害 -35%")
	var aura := _aura_damage_mult(int(unit.faction), unit.pos)
	if aura < 0.999:
		tags.append("星辉壁垒护盾：受到伤害 -%d%%" % int(round((1.0 - aura) * 100.0)))
	if int(unit.get("move_lock", 0)) > 0:
		tags.append("电磁压制：当前无法移动")
	if bool(unit.get("channeling", false)):
		tags.append("曲射引导中：炮弹将在下个回合落到 (%d, %d)，引导期间不能移动" % [int(unit.get("barrage_target", Vector2i.ZERO).x) + 1, int(unit.get("barrage_target", Vector2i.ZERO).y) + 1])
	if int(unit.get("ap_penalty_next", 0)) > 0:
		tags.append("雷电压制：下回合行动力 -1 且无法移动")
	if bool(def.get("stealth_static", false)):
		if unit_is_stealthed(unit):
			tags.append("隐匿：静止时隐身，只有敌人靠近 1 格才会显形")
		else:
			tags.append("已显形：移动或敌人靠近会打破隐匿")
	if bool(def.get("cannot_attack", false)):
		tags.append("无法攻击：只能侦察与提供视野")
	if int(def.get("attack_limit", 2)) <= 1:
		tags.append("单次攻击：每回合只能发动一次攻击（剩余 %d 次）" % int(unit.get("attacks_left", 0)))
	if unit_rank(unit) == 2:
		tags.append("王牌单位：王牌技能已解锁")
	elif unit_rank(unit) == 1:
		tags.append("老兵：继续击杀敌人以晋升王牌")
	if bool(unit.get("moved", false)):
		tags.append("本回合已移动，不能再次移动")
	return tags

func structure_status_tags(st: Dictionary) -> Array:
	var tags: Array = []
	if int(st.get("disabled_turns", 0)) > 0:
		tags.append("磁暴瘫痪：还需 %d 个回合恢复开火" % int(st.get("disabled_turns", 0)))
	return tags

func _update_income() -> void:
	var g := 0
	var a := 0
	var mul := 1.25 if has_upgrade("scavenge") else 1.0
	# 只有完工的采集器才产出资源；资源点本身不会自动产出。
	for st in structures.values():
		if int(st.faction) != player_faction or bool(st.get("under_construction", false)):
			continue
		var sdef := get_structure_def(st)
		if not bool(sdef.get("is_collector", false)):
			continue
		var nd := get_node_at(st.pos)
		if nd.is_empty():
			continue
		if int(nd.owner) != player_faction:
			nd.owner = player_faction
		if str(nd.kind) == "scrap":
			g += int(round(float(GameData.NODE_INCOME.scrap) * mul))
		elif str(nd.kind) == "aether":
			a += int(round(float(GameData.NODE_INCOME.aether) * mul))
	income_gears = g
	income_aether = a

# ---------------------------------------------------------------------------
# 视野与情报
# ---------------------------------------------------------------------------

func _update_visibility() -> void:
	if visible.is_empty():
		return
	visible = _bool_grid(false)
	for u in units.values():
		if int(u.faction) != player_faction:
			continue
		var radius := int(u.vision)
		if terrain_at(u.pos) in ["hill", "highpoint"] and not unit_ignores_terrain_effects(u) and not bool(get_unit_def(u).get("fixed_vision", false)):
			radius += 1
		_mark_visible_radius(u.pos, radius, true)
	for s in structures.values():
		if int(s.faction) != player_faction:
			continue
		_mark_visible_radius(s.pos, int(s.vision), true)
	if radar_pos.x >= 0 and turn <= radar_until_turn:
		_mark_visible_radius(radar_pos, RADAR_RADIUS, true)

func _mark_visible_radius(center: Vector2i, radius: int, make_explored: bool) -> void:
	for r in range(max(0, center.y - radius - 1), min(rows, center.y + radius + 2)):
		for c in range(max(0, center.x - radius - 1), min(cols, center.x + radius + 2)):
			var p := Vector2i(c, r)
			if hex_distance(center, p) <= radius:
				visible[r][c] = true
				if make_explored:
					explored[r][c] = true

func _mark_explored_radius(center: Vector2i, radius: int) -> void:
	for r in range(max(0, center.y - radius - 1), min(rows, center.y + radius + 2)):
		for c in range(max(0, center.x - radius - 1), min(cols, center.x + radius + 2)):
			if hex_distance(center, Vector2i(c, r)) <= radius:
				explored[r][c] = true

func _reveal_intel() -> void:
	for nd in nodes:
		_mark_explored_radius(nd.pos, 1)
	for s in structures.values():
		if int(s.faction) == enemy_faction:
			_mark_explored_radius(s.pos, 1)
	if boss_id > 0 and units.has(boss_id):
		_mark_explored_radius(units[boss_id].pos, 1)

# ---------------------------------------------------------------------------
# 日志与事件
# ---------------------------------------------------------------------------

func _log(text: String, tone: String = "info") -> void:
	logs.append({"text": text, "tone": tone})
	if logs.size() > 80:
		logs.pop_front()
	_ev("log", {"text": text, "tone": tone})

func _ev(type: String, data: Dictionary = {}) -> void:
	var ev := data.duplicate()
	ev["type"] = type
	events.append(ev)

func consume_events() -> Array:
	var out := events.duplicate()
	events.clear()
	return out

func _side_cn(faction: int) -> String:
	return "我方" if faction == player_faction else "敌方"

# ---------------------------------------------------------------------------
# 回合与回合开始结算
# ---------------------------------------------------------------------------

func _begin_player_turn(first: bool) -> void:
	phase = PHASE_PLAYER
	_ev("phase", {"phase": "player"})
	if radar_pos.x >= 0 and turn > radar_until_turn:
		radar_pos = Vector2i(-1, -1)
		_ev("radar_end", {})
		_log("雷达扫描信号结束，前线恢复常规视野。", "info")
	_update_visibility()
	_update_income()
	if not first:
		_log("── 第 %d 回合 · 我方行动 ──" % turn, "turn")
		if income_gears > 0 or income_aether > 0:
			gears += income_gears
			aether += income_aether
			_ev("income", {"gears": income_gears, "aether": income_aether})
			_log("补给送达：合金 +%d，能源 +%d" % [income_gears, income_aether], "good")
		command_points = min(max_command_points, command_points + 1)
		radar_cd = max(0, radar_cd - 1)
		artillery_cd = max(0, artillery_cd - 1)
		_ev("command", {"points": command_points, "max": max_command_points})
	else:
		_log("── 第 1 回合 · 我方行动 ──", "turn")
	# 施工完成与生产结算
	for st in get_player_structures():
		if bool(st.under_construction):
			st.build_left = int(st.build_left) - 1
			if int(st.build_left) <= 0:
				st.under_construction = false
				st.build_left = 0
				_log("%s 建造完成。" % st.name, "good")
				_ev("build_done", {"structure_id": int(st.id), "pos": st.pos, "faction": player_faction, "def_id": str(st.def_id)})
		elif not st.queue.is_empty():
			var item: Dictionary = st.queue[0]
			item.turns_left = int(item.turns_left) - 1
			if int(item.turns_left) <= 0:
				if str(item.get("kind", "unit")) == "tech":
					var tech_id := str(item.def_id)
					st.queue.pop_front()
					_complete_research(tech_id, st)
				else:
					var tile := _find_spawn_tile(st.pos, 1, 2)
					if tile.x >= 0:
						var uid := _create_unit(str(item.def_id), player_faction, tile, true)
						if uid > 0:
							var new_name := str(units[uid].name)
							st.queue.pop_front()
							stats.produced += 1
							_log("%s 生产完成：%s 已就位。" % [st.name, new_name], "good")
							_ev("spawn", {"unit_id": uid, "pos": tile, "faction": player_faction, "def_id": str(item.def_id)})
					else:
						item.turns_left = 0
	# 先结算上一回合已经完成校射的曲射炮弹。
	_resolve_delayed_barrages(player_faction)
	# 治疗建筑
	_heal_structures(player_faction)
	_update_visibility()
	_reset_units(player_faction)
	# 资源点目标
	if str(mission.objective) == GameData.OBJ_HOLD_NODES:
		_check_hold()
	_check_outcome()

func _begin_enemy_turn() -> void:
	phase = PHASE_ENEMY
	_ev("phase", {"phase": "enemy"})
	_log("── 第 %d 回合 · 敌方行动 ──" % turn, "turn")
	_maybe_spawn_enemy_colossus()
	for st in get_enemy_structures():
		if not bool(st.get("is_spawner", false)) or bool(st.under_construction):
			continue
		st.spawn_countdown = int(st.spawn_countdown) - 1
		if int(st.spawn_countdown) <= 0:
			var did := _pick_enemy_spawn(int(st.id))
			var tile := Vector2i(-1, -1)
			if did != "":
				tile = _find_spawn_tile(st.pos, 1, 2)
			if did != "" and tile.x >= 0:
				var uid := _create_unit(did, enemy_faction, tile, false)
				if uid > 0:
					st.spawn_countdown = max(1, int(st.spawn_every))
					_log("敌方增援抵达：%s" % units[uid].name, "bad")
					_ev("spawn", {"unit_id": uid, "pos": tile, "faction": enemy_faction, "def_id": did})
			else:
				st.spawn_countdown = 1
	_resolve_delayed_barrages(enemy_faction)
	_heal_structures(enemy_faction)
	_reset_units(enemy_faction)
	_build_ai_queue()

func _maybe_spawn_enemy_colossus() -> void:
	if enemy_colossus_spawned or enemy_faction != GameData.ELF:
		return
	var turn_due := int(mission.get("enemy_colossus_turn", -1))
	if turn_due < 0 or turn < turn_due:
		return
	if enemy_boss_structure_id <= 0 or not structures.has(enemy_boss_structure_id):
		return
	var st: Dictionary = structures[enemy_boss_structure_id]
	if bool(st.under_construction):
		return
	var tile := _find_spawn_tile(st.pos, 1, 2)
	if tile.x < 0:
		return
	var uid := _create_unit(ENEMY_BUILDABLE_BOSS_ID, enemy_faction, tile, false)
	if uid > 0:
		enemy_colossus_spawned = true
		_log("星穹圣所启动，星穹巨像投入战场！", "bad")
		_ev("spawn", {"unit_id": uid, "pos": tile, "faction": enemy_faction, "def_id": ENEMY_BUILDABLE_BOSS_ID})

func _resolve_delayed_barrages(faction: int) -> void:
	for u in get_units_of(faction):
		if not bool(u.get("channeling", false)):
			continue
		if int(u.get("barrage_turn", -1)) > turn:
			continue
		var skill := get_skill(u, int(u.get("barrage_skill_idx", -1)))
		var center: Vector2i = u.get("barrage_target", Vector2i(-1, -1))
		if skill.is_empty() or center.x < 0:
			u.channeling = false
			u.barrage_target = Vector2i(-1, -1)
			u.barrage_turn = -1
			u.barrage_skill_idx = -1
			continue
		_log("%s 的曲射炮弹落在 %s。" % [str(u.name), _coord_text(center)], "player" if int(u.faction) == player_faction else "enemy")
		_ev("skill", {
			"caster_unit_id": int(u.id), "caster_pos": u.pos, "skill_idx": int(u.get("barrage_skill_idx", 0)),
			"name": str(skill.name), "effect": "delayed_barrage_hit", "style": str(skill.style),
			"target_pos": center, "target_type": "tile", "radius": int(skill.radius), "faction": int(u.faction)
		})
		var targets := _entities_within(center, int(skill.radius), GameData.other_faction(int(u.faction)))
		_apply_damage_targets(u, skill, targets)
		u.channeling = false
		u.barrage_target = Vector2i(-1, -1)
		u.barrage_turn = -1
		u.barrage_skill_idx = -1

func _reset_units(faction: int) -> void:
	for u in units.values():
		if int(u.faction) != faction:
			continue
		var penalty := int(u.get("ap_penalty_next", 0))
		u.ap = max(0, 2 - penalty)
		u.ap_penalty_next = 0
		u.attacks_left = int(u.get("max_attacks", 2))
		u.guard = false
		u.moved = false
		var cds: Array = u.cooldowns
		for i in cds.size():
			cds[i] = max(0, int(cds[i]) - 1)

func _tick_side_status(faction: int) -> void:
	for u in units.values():
		if int(u.faction) == faction and int(u.get("move_lock", 0)) > 0:
			u.move_lock = int(u.move_lock) - 1
	for st in structures.values():
		if int(st.faction) == faction and int(st.get("disabled_turns", 0)) > 0:
			st.disabled_turns = int(st.disabled_turns) - 1

func _heal_structures(faction: int) -> void:
	for st in get_structures_of(faction):
		if bool(st.under_construction):
			continue
		var def := get_structure_def(st)
		if not bool(def.get("is_healer", false)):
			continue
		var amount := int(def.heal_amount)
		if amount <= 0:
			continue
		for nb in neighbors(st.pos):
			var ent := get_entity_at(nb)
			if ent.is_empty() or int(ent.faction) != faction:
				continue
			var target := get_entity(str(ent.kind), int(ent.id))
			if target.is_empty() or int(target.hp) >= int(target.max_hp):
				continue
			var healed: int = min(amount, int(target.max_hp) - int(target.hp))
			target.hp = int(target.hp) + healed
			_ev("hit", {"target_kind": str(ent.kind), "target_id": int(ent.id), "amount": healed, "pos": target.pos, "effect": "heal", "hp": int(target.hp), "max_hp": int(target.max_hp)})
		# 也治疗相邻建筑
		for nb in neighbors(st.pos):
			for other in structures.values():
				if other.pos == nb and int(other.faction) == faction and int(other.id) != int(st.id):
					if int(other.hp) < int(other.max_hp):
						var healed2: int = min(amount, int(other.max_hp) - int(other.hp))
						other.hp = int(other.hp) + healed2
						_ev("hit", {"target_kind": "structure", "target_id": int(other.id), "amount": healed2, "pos": other.pos, "effect": "heal", "hp": int(other.hp), "max_hp": int(other.max_hp)})

func _check_hold() -> void:
	var owned := owned_objective_nodes(player_faction)
	if owned >= hold_needed:
		hold_count += 1
		_log("已控制 %d 处资源点，守住进度 %d/%d。" % [owned, hold_count, hold_target], "good")
		_ev("hold", {"owned": owned, "count": hold_count, "target": hold_target})
		if hold_count >= hold_target:
			_set_outcome(PHASE_VICTORY)
	else:
		if hold_count > 0:
			_log("资源点不足 %d 处，守住进度清零。" % hold_needed, "bad")
		hold_count = 0
		_ev("hold", {"owned": owned, "count": 0, "target": hold_target})

func _check_outcome() -> void:
	if phase == PHASE_VICTORY or phase == PHASE_DEFEAT:
		return
	if not structures.has(player_core_id):
		_set_outcome(PHASE_DEFEAT)
		return
	match str(mission.objective):
		GameData.OBJ_DESTROY_CORE:
			if not structures.has(enemy_core_id):
				_set_outcome(PHASE_VICTORY)
		GameData.OBJ_BOSS_AND_CORE:
			if boss_defeated and not structures.has(enemy_core_id):
				_set_outcome(PHASE_VICTORY)

func _set_outcome(p: int) -> void:
	if phase == PHASE_VICTORY or phase == PHASE_DEFEAT:
		return
	phase = p
	result_turn = turn
	if p == PHASE_VICTORY:
		_log("胜利！%s" % GameData.objective_title(mission), "gold")
		_ev("outcome", {"winner": player_faction})
	else:
		_log("战败……我方指挥核心被毁。", "bad")
		_ev("outcome", {"winner": enemy_faction})

# ---------------------------------------------------------------------------
# 移动与资源点
# ---------------------------------------------------------------------------

func get_reachable(unit: Dictionary) -> Dictionary:
	var start: Vector2i = unit.pos
	# 每名单位每回合只能移动一次；移动后仍可攻击或使用技能。
	if bool(unit.get("moved", false)):
		return {"dist": {start: 0}, "prev": {}}
	# 电磁脉冲或雷电压制会封锁下一回合的移动；茶壶引导期间也不能移动。
	if int(unit.get("move_lock", 0)) > 0 or bool(unit.get("channeling", false)):
		return {"dist": {start: 0}, "prev": {}}
	var dist: Dictionary = {start: 0}
	var prev: Dictionary = {}
	var open: Array = [start]
	var max_cost := int(unit.move)
	var ignore_occ := unit_ignores_occupancy(unit)
	while not open.is_empty():
		var best_i := 0
		var best_c := int(dist[open[0]])
		for i in range(1, open.size()):
			if int(dist[open[i]]) < best_c:
				best_c = int(dist[open[i]])
				best_i = i
		var cur: Vector2i = open[best_i]
		open.remove_at(best_i)
		var cur_cost := int(dist[cur])
		if cur_cost >= max_cost:
			continue
		for nb in neighbors(cur):
			if not unit_can_enter_terrain(unit, nb):
				continue
			if occupied(nb) and nb != start and not ignore_occ:
				continue
			var nc := cur_cost + unit_move_cost_to(unit, nb)
			if nc > max_cost:
				continue
			if not dist.has(nb) or nc < int(dist[nb]):
				dist[nb] = nc
				prev[nb] = cur
				if not open.has(nb):
					open.append(nb)
	return {"dist": dist, "prev": prev}

func build_move_path(unit: Dictionary, dest: Vector2i, reach: Dictionary) -> Array:
	var start: Vector2i = unit.pos
	var prev: Dictionary = reach.prev
	if not reach.dist.has(dest):
		return []
	var path: Array = [dest]
	var cur := dest
	var guard := 0
	while cur != start and prev.has(cur) and guard < 512:
		cur = prev[cur]
		path.push_front(cur)
		guard += 1
	if path.is_empty() or path[0] != start:
		path.push_front(start)
	return path

func get_move_destinations(unit: Dictionary) -> Array:
	var reach := get_reachable(unit)
	var out: Array = []
	for p in reach.dist.keys():
		if unit_can_stop_at(unit, p, reach):
			out.append(p)
	return out

func _can_control_unit(unit: Dictionary) -> bool:
	return not unit.is_empty() and int(unit.faction) == player_faction and phase == PHASE_PLAYER

func move_unit(unit_id: int, dest: Vector2i) -> bool:
	events.clear()
	if phase != PHASE_PLAYER:
		return false
	var unit := units.get(unit_id, {})
	if unit.is_empty() or not _can_control_unit(unit):
		return false
	if int(unit.ap) < 1 or unit.pos == dest or not in_bounds(dest):
		return false
	if bool(unit.get("moved", false)):
		return false
	if unit_can_stop_at(unit, dest, get_reachable(unit)) == false:
		return false
	var reach := get_reachable(unit)
	_perform_move(unit, dest, reach)
	return true

func _perform_move(unit: Dictionary, dest: Vector2i, reach: Dictionary) -> void:
	if bool(unit.get("moved", false)):
		return
	var path := build_move_path(unit, dest, reach)
	unit.ap = int(unit.ap) - 1
	unit.pos = dest
	unit.moved = true
	# 行军途中每一步都按该单位当时的视野揭开周围地形（只对我方）。
	# 这样单位走过一整段路后，路两侧也会留下已探索区域，而不会只亮终点。
	if int(unit.faction) == player_faction:
		for step in path:
			var sp: Vector2i = step
			if not in_bounds(sp):
				continue
			var step_radius := int(unit.vision)
			if terrain_at(sp) in ["hill", "highpoint"]:
				step_radius += 1
			_mark_explored_radius(sp, step_radius)
	_ev("move", {"unit_id": int(unit.id), "path": path})
	# 资源点不再通过踩踏自动占领；必须先由工兵修建采集器。
	_update_visibility()
	if int(unit.faction) == player_faction:
		_check_narrative()

func _find_spawn_tile(center: Vector2i, rmin: int, rmax: int) -> Vector2i:
	for radius in range(rmin, rmax + 1):
		var best := Vector2i(-1, -1)
		for r in range(max(0, center.y - radius - 1), min(rows, center.y + radius + 2)):
			for c in range(max(0, center.x - radius - 1), min(cols, center.x + radius + 2)):
				var p := Vector2i(c, r)
				if hex_distance(center, p) != radius:
					continue
				if not in_bounds(p) or not terrain_passable(terrain_at(p)) or occupied(p):
					continue
				if node_at.has(p):
					continue
				if best.x < 0:
					best = p
		if best.x >= 0:
			return best
	return Vector2i(-1, -1)

# ---------------------------------------------------------------------------
# 技能：范围、视线、预测与结算
# ---------------------------------------------------------------------------

func _cube_round(q: float, r: float, s: float) -> Vector3i:
	var rq: float = round(q)
	var rr: float = round(r)
	var rs: float = round(s)
	var dq: float = abs(rq - q)
	var dr: float = abs(rr - r)
	var ds: float = abs(rs - s)
	if dq > dr and dq > ds:
		rq = -rr - rs
	elif dr > ds:
		rr = -rq - rs
	else:
		rs = -rq - rr
	return Vector3i(int(rq), int(rr), int(rs))

func has_los(from: Vector2i, to: Vector2i) -> bool:
	if from == to:
		return true
	var ca := _offset_to_cube(from)
	var cb := _offset_to_cube(to)
	var n: int = max(abs(ca.x - cb.x), max(abs(ca.y - cb.y), abs(ca.z - cb.z)))
	if n <= 1:
		return true
	for i in range(1, n):
		var t := float(i) / float(n)
		var q: float = lerp(float(ca.x), float(cb.x), t) + 0.0001
		var r: float = lerp(float(ca.y), float(cb.y), t) + 0.0001
		var s: float = lerp(float(ca.z), float(cb.z), t) - 0.0002
		var cube := _cube_round(q, r, s)
		var col := cube.x + int(floor(float(cube.y) / 2.0))
		var p := Vector2i(col, cube.y)
		if in_bounds(p) and terrain_at(p) == "mountain":
			return false
	return true

func skill_range_max_at(unit: Dictionary, skill: Dictionary, origin: Vector2i) -> int:
	var rmax := int(skill.range_max)
	if str(skill.effect) == "damage" and rmax > 1 and terrain_at(origin) in ["hill", "highpoint"] and not unit_ignores_terrain_effects(unit):
		rmax += 1
	return rmax

func get_skill_range_max(unit: Dictionary, skill_idx: int) -> int:
	var skill := get_skill(unit, skill_idx)
	if skill.is_empty():
		return 0
	return skill_range_max_at(unit, skill, unit.pos)

func _in_skill_range_at(unit: Dictionary, skill: Dictionary, origin: Vector2i, pos: Vector2i) -> bool:
	var d := hex_distance(origin, pos)
	return d >= int(skill.range_min) and d <= skill_range_max_at(unit, skill, origin)

func skill_is_attack(skill: Dictionary) -> bool:
	if bool(skill.get("attacks", false)):
		return true
	var effect := str(skill.effect)
	return effect == "damage" or effect == "demolish_structure" or effect == "delayed_barrage" or effect == "pierce_line" or effect == "emp"

func summon_tiles_for(unit: Dictionary, skill: Dictionary) -> Array:
	var out: Array = []
	var center: Vector2i = unit.pos
	var radius := int(skill.get("summon_radius", int(skill.radius)))
	for nb in neighbors(center):
		if hex_distance(center, nb) <= radius and in_bounds(nb) and terrain_passable(terrain_at(nb)) and get_entity_at(nb).is_empty():
			out.append(nb)
	return out

func skill_line_targets(unit: Dictionary, skill: Dictionary, center: Vector2i) -> Array:
	var out: Array = []
	var line_tiles := hex_line(unit.pos, center)
	var max_line := int(skill.get("line_max", 5))
	for i in range(1, min(line_tiles.size(), max_line + 1)):
		var ent := get_entity_at(line_tiles[i])
		if ent.is_empty() or int(ent.faction) == int(unit.faction):
			continue
		if str(ent.kind) == "unit":
			var target_unit := get_entity("unit", int(ent.id))
			if not target_unit.is_empty() and unit_hidden_from_faction(target_unit, int(unit.faction)):
				continue
		out.append(ent)
	return out

func is_valid_skill_target_at(unit: Dictionary, skill: Dictionary, target: Vector2i, require_visibility: bool = true) -> bool:
	if skill.is_empty() or not in_bounds(target):
		return false
	var ttype := str(skill.target)
	if ttype == "self":
		return true
	if require_visibility and int(unit.faction) == player_faction and not is_visible(target):
		return false
	if not _in_skill_range_at(unit, skill, unit.pos, target):
		return false
	if not bool(skill.ignore_los) and not has_los(unit.pos, target):
		return false
	if ttype == "tile":
		if str(skill.effect) == "build_bridge":
			return terrain_at(target) == "water" and get_entity_at(target).is_empty()
		return true
	if ttype == "node":
		var nd := get_node_at(target)
		if nd.is_empty():
			return false
		if not get_entity_at(target).is_empty():
			return false
		if int(nd.owner) == int(unit.faction):
			return false
		if str(skill.effect) == "build_collector" and not _infantry_connectivity_ok(target):
			return false
		return true
	var ent := get_entity_at(target)
	if ent.is_empty():
		return false
	if ttype == "enemy":
		if int(ent.faction) == int(unit.faction):
			return false
		if str(skill.effect) == "demolish_structure" and str(ent.kind) != "structure":
			return false
		if str(ent.kind) == "unit":
			var enemy_unit := get_entity("unit", int(ent.id))
			if not enemy_unit.is_empty() and unit_hidden_from_faction(enemy_unit, int(unit.faction)):
				return false
		return true
	if ttype == "ally":
		if int(ent.faction) != int(unit.faction):
			return false
		var target_ent := get_entity(str(ent.kind), int(ent.id))
		if target_ent.is_empty():
			return false
		if str(skill.effect) == "heal" and int(target_ent.hp) >= int(target_ent.max_hp):
			return false
		return true
	return false

func get_valid_skill_targets(unit: Dictionary, skill_idx: int, require_visibility: bool = true) -> Array:
	var out: Array = []
	var skill := get_skill(unit, skill_idx)
	if skill.is_empty():
		return out
	var ttype := str(skill.target)
	if ttype == "self":
		return out
	if ttype == "tile":
		for r in range(rows):
			for c in range(cols):
				var p := Vector2i(c, r)
				if is_valid_skill_target_at(unit, skill, p, require_visibility):
					out.append(p)
		return out
	if ttype == "node":
		for nd in nodes:
			if is_valid_skill_target_at(unit, skill, nd.pos, require_visibility):
				out.append(nd.pos)
		return out
	var want_enemy := ttype == "enemy"
	for s in structures.values():
		if (int(s.faction) != int(unit.faction)) == want_enemy:
			if is_valid_skill_target_at(unit, skill, s.pos, require_visibility):
				out.append(s.pos)
	for u in units.values():
		if (int(u.faction) != int(unit.faction)) == want_enemy:
			if is_valid_skill_target_at(unit, skill, u.pos, require_visibility):
				out.append(u.pos)
	return out

func skill_disabled_reason(unit: Dictionary, skill_idx: int) -> String:
	var skill := get_skill(unit, skill_idx)
	if skill.is_empty():
		return "无此技能"
	if phase != PHASE_PLAYER or int(unit.faction) != player_faction:
		return "现在不能行动"
	if is_skill_locked(unit, skill):
		return "王牌技能未解锁（击杀敌方单位晋升为王牌）"
	if str(skill.effect) == "guard" and bool(unit.guard):
		return "已经进入防御姿态"
	if skill_is_attack(skill) and int(unit.get("attacks_left", 0)) <= 0:
		return "本回合的攻击次数已用完"
	if int(unit.ap) < int(skill.ap):
		return "行动点不足"
	if int(unit.cooldowns[skill_idx]) > 0:
		return "冷却中（还需 %d 回合）" % int(unit.cooldowns[skill_idx])
	if int(skill.get("cost_gears", 0)) > gears:
		return "合金不足（需要 %d）" % int(skill.get("cost_gears", 0))
	if str(skill.target) != "self":
		if get_valid_skill_targets(unit, skill_idx, true).is_empty():
			return "射程内没有可用目标"
	elif str(skill.effect) == "summon" and summon_tiles_for(unit, skill).is_empty():
		return "周围没有可用于召唤的空位"
	return ""

func can_use_skill(unit: Dictionary, skill_idx: int) -> bool:
	if phase != PHASE_PLAYER or int(unit.faction) != player_faction:
		return false
	return skill_disabled_reason(unit, skill_idx) == ""

func _effective_damage(attacker: Dictionary, skill: Dictionary, target_kind: String, target: Dictionary) -> int:
	var raw := float(attacker.atk) * float(skill.power) * GLOBAL_DAMAGE_SCALE
	# 占据高点：伤害加成，视野与射程加成在各自函数中计算。泰坦与战术无人机不受地形影响。
	if not unit_ignores_terrain_effects(attacker):
		var atk_terrain := terrain_at(attacker.pos)
		if atk_terrain == "highpoint":
			raw *= HIGH_GROUND_POINT_MULT
		elif atk_terrain == "hill":
			raw *= HIGH_GROUND_HILL_MULT
	var distance := hex_distance(attacker.pos, target.pos)
	# 包围：目标贴身位置有越多同阵营单位，所有攻击方的伤害越高。
	if target_kind == "unit":
		var flankers := _adjacent_unit_count(target.pos, int(attacker.faction))
		if flankers >= 3:
			raw *= FLANK_3_BONUS
		elif flankers >= 2:
			raw *= FLANK_2_BONUS
	var armor := int(target.armor)
	var mult: float = 1.0 - min(0.65, float(armor) * 0.06)
	var dmg: float = raw * mult
	var ignore_cover := bool(skill.get("ignore_cover", false))
	if target_kind == "unit":
		var tterrain := terrain_at(target.pos)
		if unit_ignores_terrain_effects(target):
			pass
		elif tterrain == "forest" and not ignore_cover and distance > 1:
			dmg *= 0.75
		elif tterrain == "trench":
			if distance > 1:
				if not ignore_cover:
					dmg *= TRENCH_RANGED_MULT
			else:
				dmg *= TRENCH_MELEE_MULT
		if bool(target.guard):
			dmg *= 0.65
		dmg *= _aura_damage_mult(int(target.faction), target.pos)
		if armor <= 1 and float(skill.get("bonus_light", 1.0)) > 1.0:
			dmg *= float(skill.get("bonus_light", 1.0))
		if armor >= 3 and float(skill.get("bonus_armored", 1.0)) > 1.0:
			dmg *= float(skill.get("bonus_armored", 1.0))
	elif target_kind == "structure":
		# 人类步兵不擅长拆建筑；炮手/坦克等攻城单位对建筑伤害更高。
		# 星辉步兵同样不擅长拆除人类工事，星辉的重型单位保留了较强的破拆能力。
		var role := str(attacker.get("role", ""))
		if int(attacker.faction) == GameData.HUMAN:
			if role == "artillery" or role == "heavy":
				dmg *= 1.55
			else:
				dmg *= 0.50
		else:
			if role == "artillery" or role == "heavy":
				dmg *= 1.25
			else:
				dmg *= 0.80
		if float(skill.get("bonus_structure", 1.0)) > 1.0:
			dmg *= float(skill.get("bonus_structure", 1.0))
	return max(1, int(round(dmg)))

func preview_damage(attacker: Dictionary, skill: Dictionary, target_kind: String, target: Dictionary) -> int:
	return _effective_damage(attacker, skill, target_kind, target)

func preview_heal(skill: Dictionary, target: Dictionary) -> int:
	return min(int(round(float(skill.power))), int(target.max_hp) - int(target.hp))

func _entities_within(center: Vector2i, radius: int, side: int) -> Array:
	var out: Array = []
	for u in units.values():
		if int(u.faction) == side and hex_distance(center, u.pos) <= radius:
			out.append({"kind": "unit", "id": int(u.id), "faction": int(u.faction), "pos": u.pos})
	for s in structures.values():
		if int(s.faction) == side and hex_distance(center, s.pos) <= radius:
			out.append({"kind": "structure", "id": int(s.id), "faction": int(s.faction), "pos": s.pos})
	return out

func affected_targets_for_preview(unit: Dictionary, skill: Dictionary, target: Vector2i) -> Array:
	var ttype := str(skill.target)
	if str(skill.effect) != "damage":
		return []
	if ttype == "self" or ttype == "tile":
		var center: Vector2i = unit.pos if ttype == "self" else target
		return _entities_within(center, int(skill.radius), GameData.other_faction(int(unit.faction)))
	var ent := get_entity_at(target)
	if ent.is_empty() or int(ent.faction) == int(unit.faction):
		return []
	return [{"kind": str(ent.kind), "id": int(ent.id), "faction": int(ent.faction), "pos": target}]

func use_skill(unit_id: int, skill_idx: int, target: Vector2i) -> bool:
	events.clear()
	if phase != PHASE_PLAYER:
		return false
	var unit := units.get(unit_id, {})
	if unit.is_empty() or int(unit.faction) != player_faction:
		return false
	var skill := get_skill(unit, skill_idx)
	if skill.is_empty():
		return false
	if is_skill_locked(unit, skill):
		return false
	if int(unit.ap) < int(skill.ap) or int(unit.cooldowns[skill_idx]) > 0:
		return false
	if int(skill.get("cost_gears", 0)) > gears:
		return false
	if str(skill.effect) == "guard" and bool(unit.guard):
		return false
	if skill_is_attack(skill) and int(unit.get("attacks_left", 0)) <= 0:
		return false
	if str(skill.target) != "self" and not is_valid_skill_target_at(unit, skill, target, true):
		return false
	if str(skill.target) == "self" and str(skill.effect) == "summon" and summon_tiles_for(unit, skill).is_empty():
		return false
	_perform_skill(unit, skill_idx, target)
	return true

func _apply_thunder_status(attacker: Dictionary, target_ent: Dictionary) -> void:
	if not bool(get_unit_def(attacker).get("thunder_attacks", false)):
		return
	if target_ent.is_empty() or not target_ent.has("ap"):
		return
	target_ent.ap_penalty_next = max(1, int(target_ent.get("ap_penalty_next", 0)))
	target_ent.move_lock = max(1, int(target_ent.get("move_lock", 0)))
	_ev("status", {"kind": "thunder", "unit_id": int(target_ent.id), "pos": target_ent.pos, "faction": int(target_ent.faction)})

func _apply_damage_targets(attacker: Dictionary, skill: Dictionary, targets: Array) -> void:
	var dead_units: Array = []
	var dead_structures: Array = []
	for t in targets:
		var kind := str(t.kind)
		var tid := int(t.id)
		var target_ent := get_entity(kind, tid)
		if target_ent.is_empty():
			continue
		if kind == "unit" and unit_hidden_from_faction(target_ent, int(attacker.faction)):
			continue
		var dmg := _effective_damage(attacker, skill, kind, target_ent)
		target_ent.hp = max(0, int(target_ent.hp) - dmg)
		_ev("hit", {"target_kind": kind, "target_id": tid, "amount": dmg, "pos": target_ent.pos, "effect": "damage", "hp": int(target_ent.hp), "max_hp": int(target_ent.max_hp)})
		if kind == "unit":
			_apply_thunder_status(attacker, target_ent)
		if int(target_ent.hp) <= 0:
			if kind == "unit":
				dead_units.append(tid)
			else:
				dead_structures.append(tid)
	# 击杀敌方单位获得经验：只有造成击杀的施法单位本人获得经验。
	if not dead_units.is_empty():
		_award_kill_xp(attacker, dead_units.size())
	if not dead_units.is_empty() or not dead_structures.is_empty():
		_remove_dead(dead_units, dead_structures)
	else:
		_check_outcome()

func _perform_skill(unit: Dictionary, skill_idx: int, target: Vector2i) -> void:
	var skill := get_skill(unit, skill_idx)
	if skill.is_empty():
		return
	if skill_is_attack(skill) and int(unit.get("attacks_left", 0)) <= 0:
		return
	unit.ap = int(unit.ap) - int(skill.ap)
	unit.cooldowns[skill_idx] = int(skill.cd)
	if skill_is_attack(skill):
		unit.attacks_left = max(0, int(unit.get("attacks_left", 1)) - 1)
	gears -= int(skill.get("cost_gears", 0))
	var style := str(skill.style)
	_log("%s %s 使用【%s】。" % [_side_cn(int(unit.faction)), unit.name, skill.name], "player" if int(unit.faction) == player_faction else "enemy")
	_ev("skill", {
		"caster_unit_id": int(unit.id), "caster_pos": unit.pos, "skill_idx": skill_idx,
		"name": str(skill.name), "effect": str(skill.effect), "style": style,
		"target_pos": target, "target_type": str(skill.target), "radius": int(skill.radius),
		"faction": int(unit.faction)
	})
	var effect := str(skill.effect)
	if effect == "damage":
		var targets: Array = []
		if str(skill.target) == "self":
			targets = _entities_within(unit.pos, int(skill.radius), GameData.other_faction(int(unit.faction)))
		elif str(skill.target) == "tile":
			targets = _entities_within(target, int(skill.radius), GameData.other_faction(int(unit.faction)))
		else:
			var ent := get_entity_at(target)
			if not ent.is_empty() and int(ent.faction) != int(unit.faction):
				targets.append(ent)
		_apply_damage_targets(unit, skill, targets)
	elif effect == "heal":
		var ent := get_entity_at(target)
		if not ent.is_empty():
			var target_ent := get_entity(str(ent.kind), int(ent.id))
			if not target_ent.is_empty():
				var amount := preview_heal(skill, target_ent)
				target_ent.hp = int(target_ent.hp) + amount
				_ev("hit", {"target_kind": str(ent.kind), "target_id": int(ent.id), "amount": amount, "pos": target_ent.pos, "effect": "heal", "hp": int(target_ent.hp), "max_hp": int(target_ent.max_hp)})
				_log("%s 恢复了 %d 点生命。" % [target_ent.name, amount], "good")
	elif effect == "guard":
		unit.guard = true
		_ev("guard", {"unit_id": int(unit.id), "pos": unit.pos})
	elif effect == "build_collector":
		# 工兵在资源点上修建采集器；采集器直接投入工作。修建前再次确认不会切断步兵通路。
		var nd := get_node_at(target)
		if not nd.is_empty() and get_entity_at(target).is_empty() and _infantry_connectivity_ok(target):
			var sid := _create_structure(COLLECTOR_ID, int(unit.faction), target, 1.0)
			if sid > 0:
				stats.built += 1
				stats.captures += 1
				_log("工兵在%s上修建了%s。" % [GameData.NODE_NAMES[str(nd.kind)], str(structures[sid].name)], "good")
				_ev("collector_built", {
					"structure_id": sid, "pos": target, "faction": int(unit.faction),
					"node_id": int(nd.id), "kind": str(nd.kind), "amount": int(GameData.NODE_INCOME[str(nd.kind)])
				})
				_update_income()
	elif effect == "build_bridge":
		if terrain_at(target) == "water" and get_entity_at(target).is_empty():
			terrain[target.y][target.x] = BRIDGE_TERRAIN
			terrain_version += 1
			_log("工兵在 %s 架起了浮桥，步兵与轻型单位现在可以通过这里。" % _coord_text(target), "good")
			_ev("bridge_built", {"pos": target, "faction": int(unit.faction), "terrain": BRIDGE_TERRAIN})
	elif effect == "demolish_structure":
		var dent := get_entity_at(target)
		if not dent.is_empty() and str(dent.kind) == "structure" and int(dent.faction) != int(unit.faction):
			var target_structure := get_entity("structure", int(dent.id))
			var sid := int(dent.id)
			_log("王牌工兵在 %s 部署炸药包，%s 被直接爆破。" % [str(target_structure.name), str(target_structure.name)], "player" if int(unit.faction) == player_faction else "enemy")
			_ev("demolition", {"structure_id": sid, "pos": target_structure.pos, "by_unit_id": int(unit.id), "faction": int(unit.faction)})
			target_structure.hp = 0
			_remove_dead([], [sid])
	elif effect == "delayed_barrage":
		unit.channeling = true
		unit.barrage_target = target
		unit.barrage_turn = turn + 1
		unit.barrage_skill_idx = skill_idx
		_log("%s 开始为 %s 的曲射炮火校射，炮弹将在下个回合落下。" % [str(unit.name), _coord_text(target)], "info")
	elif effect == "pierce_line":
		_apply_damage_targets(unit, skill, skill_line_targets(unit, skill, target))
	elif effect == "emp":
		var affected_units: Array = []
		var affected_structures: Array = []
		for u in units.values():
			if hex_distance(target, u.pos) <= int(skill.radius):
				u.move_lock = max(1, int(u.get("move_lock", 0)))
				affected_units.append(int(u.id))
		for s in structures.values():
			if hex_distance(target, s.pos) > int(skill.radius):
				continue
			var sdef := get_structure_def(s)
			if not bool(sdef.get("is_turret", false)):
				continue
			s.disabled_turns = max(2, int(s.get("disabled_turns", 0)))
			affected_structures.append(int(s.id))
		_ev("emp", {
			"center": target, "radius": int(skill.radius), "unit_ids": affected_units,
			"structure_ids": affected_structures, "faction": int(unit.faction)
		})
		_log("磁暴脉冲在 %s 爆发：%d 个单位失去移动能力，%d 座防御建筑陷入瘫痪。" % [_coord_text(target), affected_units.size(), affected_structures.size()], "info")
	elif effect == "vanish":
		unit.stealth_override_turn = turn
		_ev("vanish", {"unit_id": int(unit.id), "pos": unit.pos, "faction": int(unit.faction)})
		_log("%s 启动静默巡航，在敌人靠近前重新隐入电子噪点。" % str(unit.name), "info")
	elif effect == "summon":
		var summon_def_id := str(skill.get("summon_id", "skeleton"))
		var count := int(skill.get("summon_count", 1))
		var tiles := summon_tiles_for(unit, skill)
		for tile in tiles:
			if count <= 0:
				break
			var summon_def := GameData.get_unit_def(summon_def_id)
			if not has_pop_space(int(unit.faction), int(summon_def.get("pop", 1))):
				break
			var uid := _create_unit(summon_def_id, int(unit.faction), tile, int(unit.faction) == player_faction)
			if uid > 0:
				units[uid].ap = 0
				count -= 1
				_log("%s 召唤了 %s。" % [str(unit.name), str(summon_def.name)], "bad" if int(unit.faction) == enemy_faction else "good")
				_ev("spawn", {"unit_id": uid, "pos": tile, "faction": int(unit.faction), "def_id": summon_def_id})
	_check_outcome()

func _award_kill_xp(caster: Dictionary, kills: int) -> void:
	if kills <= 0 or caster.is_empty():
		return
	var old_xp := int(caster.get("xp", 0))
	var old_rank := int(caster.get("rank", 0))
	var new_xp := old_xp + kills
	caster.xp = new_xp
	var new_rank := rank_from_xp(new_xp)
	if new_rank > old_rank:
		caster.rank = new_rank
		var rname := str(GameData.ACE_RANK_NAMES[new_rank])
		var rank_tone := "gold" if new_rank == 2 else ("good" if int(caster.faction) == player_faction else "bad")
		_log("%s %s 晋升为%s（击毁 %d 个敌方单位）。" % [_side_cn(int(caster.faction)), caster.name, rname, new_xp], rank_tone)
		_ev("rank", {
			"unit_id": int(caster.id), "pos": caster.pos, "faction": int(caster.faction),
			"rank": new_rank, "rank_name": rname, "xp": new_xp
		})

func _remove_dead(dead_units: Array, dead_structures: Array) -> void:
	for uid_v in dead_units:
		var uid := int(uid_v)
		var u := units.get(uid, {})
		if u.is_empty():
			continue
		units.erase(uid)
		_ev("death", {"kind": "unit", "id": uid, "pos": u.pos, "name": str(u.name), "faction": int(u.faction), "art": str(u.art), "is_boss": bool(u.is_boss)})
		if int(u.faction) == enemy_faction:
			stats.kills += 1
			_log("敌方 %s 被击毁。" % u.name, "good")
		else:
			stats.losses += 1
			_log("我方 %s 被击毁。" % u.name, "bad")
		if uid == boss_id:
			boss_defeated = true
			_log("敌方统帅已被击败！", "turn")
	for sid_v in dead_structures:
		var sid := int(sid_v)
		var s := structures.get(sid, {})
		if s.is_empty():
			continue
		var sdef := get_structure_def(s)
		var is_collector := bool(sdef.get("is_collector", false))
		structures.erase(sid)
		_ev("death", {"kind": "structure", "id": sid, "pos": s.pos, "name": str(s.name), "faction": int(s.faction), "art": str(s.art), "is_boss": false})
		if int(s.faction) == enemy_faction:
			_log("敌方 %s 被摧毁。" % s.name, "good")
		else:
			_log("我方 %s 被摧毁。" % s.name, "bad")
		if is_collector:
			var nd := get_node_at(s.pos)
			if not nd.is_empty():
				nd.owner = GameData.NEUTRAL
				_log("%s失去采集器，重新变为中立资源点。" % GameData.NODE_NAMES[str(nd.kind)], "bad" if int(s.faction) == player_faction else "good")
				_ev("collector_lost", {"node_id": int(nd.id), "pos": s.pos, "owner": GameData.NEUTRAL, "kind": str(nd.kind)})
	_update_income()
	_update_visibility()
	_check_outcome()

# ---------------------------------------------------------------------------
# 基地建造与生产
# ---------------------------------------------------------------------------

func can_afford_build(def_id: String) -> bool:
	var def := GameData.get_structure_def(def_id)
	if def.is_empty():
		return false
	if int(def.faction) != player_faction:
		return false
	if not GameData.is_structure_unlocked(def_id, mission_index):
		return false
	if gears < int(def.cost_gears) or aether < int(def.cost_aether):
		return false
	if get_player_structures().size() >= GameData.MAX_STRUCTURES:
		return false
	return true

func build_disabled_reason(def_id: String) -> String:
	var def := GameData.get_structure_def(def_id)
	if def.is_empty() or int(def.faction) != player_faction:
		return "无法建造"
	if not GameData.is_structure_unlocked(def_id, mission_index):
		return "完成第一章后解锁"
	if get_player_structures().size() >= GameData.MAX_STRUCTURES:
		return "建筑数量已达上限"
	if gears < int(def.cost_gears):
		return "合金不足"
	if aether < int(def.cost_aether):
		return "能源不足"
	return ""

func _in_build_zone(pos: Vector2i) -> bool:
	for s in get_player_structures():
		if bool(s.under_construction):
			continue
		if hex_distance(s.pos, pos) <= 3:
			return true
	return false

# ---------------------------------------------------------------------------
# 步兵通路保护：任何建筑（包括采集器）都不能切断现有步兵通路。
# 地图上的资源点本身可以通行；会让步兵绕不过去的建筑位置会被拒绝。
# ---------------------------------------------------------------------------

func _structure_block_map() -> Dictionary:
	var blocked: Dictionary = {}
	for s in structures.values():
		blocked[s.pos] = true
	return blocked

func _infantry_route_open(pos: Vector2i, extra_block: Vector2i, blocked: Dictionary) -> bool:
	if pos == extra_block:
		return false
	if not in_bounds(pos) or not terrain_passable(terrain_at(pos)):
		return false
	if blocked.has(pos):
		return false
	return true

func _infantry_route_set(extra_block: Vector2i, blocked: Dictionary) -> Dictionary:
	var core := structures.get(player_core_id, {})
	if core.is_empty():
		return {}
	var start: Vector2i = core.pos
	var seen: Dictionary = {start: true}
	var stack: Array = []
	for nb in neighbors(start):
		if _infantry_route_open(nb, extra_block, blocked):
			stack.append(nb)
	while not stack.is_empty():
		var cur: Vector2i = stack.pop_back()
		if seen.has(cur):
			continue
		seen[cur] = true
		for nb in neighbors(cur):
			if not seen.has(nb) and _infantry_route_open(nb, extra_block, blocked):
				stack.append(nb)
	return seen

func _infantry_connectivity_ok(extra_block: Vector2i) -> bool:
	var blocked := _structure_block_map()
	var before := _infantry_route_set(Vector2i(-1, -1), blocked)
	if before.is_empty():
		return true
	var after_blocked := blocked.duplicate()
	after_blocked[extra_block] = true
	var after := _infantry_route_set(extra_block, after_blocked)
	for p in before.keys():
		if p == extra_block:
			continue
		if not after.has(p):
			return false
	return true

func would_block_infantry_route(pos: Vector2i) -> bool:
	return in_bounds(pos) and not _infantry_connectivity_ok(pos)

func get_valid_build_tiles(def_id: String) -> Array:
	var out: Array = []
	if not can_afford_build(def_id):
		return out
	for r in range(rows):
		for c in range(cols):
			var p := Vector2i(c, r)
			if can_build_at(def_id, p):
				out.append(p)
	return out

func can_build_at(def_id: String, pos: Vector2i) -> bool:
	if not can_afford_build(def_id):
		return false
	if not in_bounds(pos) or occupied(pos) or node_at.has(pos):
		return false
	if terrain_at(pos) != "plain":
		return false
	if not _in_build_zone(pos):
		return false
	# 任何新建筑都不能把步兵可通行区域切成孤岛，也不能封死通往资源点或敌方核心的路线。
	if not _infantry_connectivity_ok(pos):
		return false
	return true

func build_structure(def_id: String, pos: Vector2i) -> bool:
	events.clear()
	if phase != PHASE_PLAYER or not can_build_at(def_id, pos):
		return false
	var def := GameData.get_structure_def(def_id)
	gears -= int(def.cost_gears)
	aether -= int(def.cost_aether)
	var sid := _create_structure(def_id, player_faction, pos, 1.0)
	if sid <= 0:
		return false
	var st: Dictionary = structures[sid]
	if int(def.build_turns) > 0:
		st.under_construction = true
		st.build_left = int(def.build_turns)
	_ev("build_start", {"structure_id": sid, "pos": pos, "faction": player_faction, "def_id": def_id, "name": str(def.name), "build_turns": int(def.build_turns)})
	stats.built += 1
	_log("开始建造 %s。" % def.name, "good")
	_update_visibility()
	return true

func production_disabled_reason(structure_id: int, def_id: String) -> String:
	var st := structures.get(structure_id, {})
	if st.is_empty():
		return "建筑不存在"
	if int(st.faction) != player_faction:
		return "不是己方建筑"
	var sdef := get_structure_def(st)
	if not (def_id in sdef.produces):
		return "无法生产该单位"
	if bool(st.under_construction):
		return "建筑尚未完工"
	if st.queue.size() >= GameData.MAX_QUEUE:
		return "生产队列已满"
	var def := GameData.get_unit_def(def_id)
	if def.is_empty():
		return "未知单位"
	var req_tech := str(def.get("require_tech", ""))
	if req_tech != "" and not (req_tech in researched_techs):
		return "需要研究：%s" % GameData.tech_unlock_name(req_tech)
	if gears < int(def.cost_gears):
		return "合金不足"
	if aether < int(def.cost_aether):
		return "能源不足"
	if not has_pop_space(player_faction, int(def.pop)):
		return "人口已满（上限 %d）" % pop_cap
	return ""

func enqueue_production(structure_id: int, def_id: String) -> bool:
	events.clear()
	if phase != PHASE_PLAYER:
		return false
	if production_disabled_reason(structure_id, def_id) != "":
		return false
	var st: Dictionary = structures[structure_id]
	var def := GameData.get_unit_def(def_id)
	gears -= int(def.cost_gears)
	aether -= int(def.cost_aether)
	st.queue.append({"def_id": def_id, "turns_left": int(def.build_turns), "kind": "unit"})
	_log("%s 开始生产 %s。" % [st.name, def.name], "info")
	_ev("queue", {"structure_id": structure_id, "def_id": def_id, "name": str(def.name), "turns_left": int(def.build_turns)})
	return true

func cancel_production(structure_id: int, queue_index: int) -> bool:
	events.clear()
	if phase != PHASE_PLAYER:
		return false
	var st := structures.get(structure_id, {})
	if st.is_empty() or int(st.faction) != player_faction:
		return false
	if queue_index < 0 or queue_index >= st.queue.size():
		return false
	var item: Dictionary = st.queue[queue_index]
	var item_name := ""
	var item_gears := 0
	var item_aether := 0
	if str(item.get("kind", "unit")) == "tech":
		var tdef := GameData.get_tech_def(str(item.def_id))
		item_name = str(tdef.get("name", "研究项目"))
		item_gears = int(tdef.get("cost_gears", 0))
		item_aether = int(tdef.get("cost_aether", 0))
	else:
		var def := GameData.get_unit_def(str(item.def_id))
		item_name = str(def.get("name", "生产项目"))
		item_gears = int(def.get("cost_gears", 0))
		item_aether = int(def.get("cost_aether", 0))
	gears += item_gears
	aether += item_aether
	st.queue.remove_at(queue_index)
	_log("取消生产 %s，资源已返还。" % item_name, "info")
	_ev("cancel_queue", {"structure_id": structure_id, "def_id": str(item.def_id)})
	return true

# ---------------------------------------------------------------------------
# 轨道科技研究
# ---------------------------------------------------------------------------

func has_tech(tech_id: String) -> bool:
	return tech_id in researched_techs

func has_completed_structure(def_id: String, faction: int) -> bool:
	for st in structures.values():
		if int(st.faction) == faction and str(st.def_id) == def_id and not bool(st.under_construction):
			return true
	return false

func tech_disabled_reason(structure_id: int, tech_id: String) -> String:
	var st := structures.get(structure_id, {})
	if st.is_empty():
		return "建筑不存在"
	if int(st.faction) != player_faction:
		return "不是己方建筑"
	var sdef := get_structure_def(st)
	if not (tech_id in sdef.get("researches", [])):
		return "该建筑无法研究此科技"
	if bool(st.under_construction):
		return "建筑尚未完工"
	if tech_id in researched_techs:
		return "已经研究完成"
	if st.queue.size() >= GameData.MAX_QUEUE:
		return "生产与研究队列已满"
	var tdef := GameData.get_tech_def(tech_id)
	if tdef.is_empty():
		return "未知科技"
	for req in tdef.get("requires", []):
		if not (str(req) in researched_techs):
			return "需要先研究：%s" % GameData.tech_unlock_name(str(req))
	if gears < int(tdef.get("cost_gears", 0)):
		return "合金不足"
	if aether < int(tdef.get("cost_aether", 0)):
		return "能源不足"
	return ""

func enqueue_research(structure_id: int, tech_id: String) -> bool:
	events.clear()
	if phase != PHASE_PLAYER:
		return false
	if tech_disabled_reason(structure_id, tech_id) != "":
		return false
	var tdef := GameData.get_tech_def(tech_id)
	gears -= int(tdef.get("cost_gears", 0))
	aether -= int(tdef.get("cost_aether", 0))
	var st: Dictionary = structures[structure_id]
	st.queue.append({"def_id": tech_id, "turns_left": int(tdef.get("turns", 1)), "kind": "tech"})
	_log("%s 开始研究 %s。" % [str(st.name), str(tdef.name)], "info")
	_ev("queue", {"structure_id": structure_id, "def_id": tech_id, "name": str(tdef.name), "turns_left": int(tdef.get("turns", 1)), "kind": "tech"})
	return true

func _complete_research(tech_id: String, st: Dictionary) -> void:
	if tech_id in researched_techs:
		return
	var tdef := GameData.get_tech_def(tech_id)
	if tdef.is_empty():
		return
	researched_techs.append(tech_id)
	_log("研究完成：%s。" % str(tdef.name), "good")
	var unlocks: Array = tdef.get("unlocks", [])
	if not unlocks.is_empty():
		var names: Array = []
		for uid in unlocks:
			names.append(str(GameData.get_unit_def(str(uid)).get("name", str(uid))))
		_log("已解锁：%s。" % "、".join(names), "good")
	_ev("tech_done", {"tech_id": tech_id, "name": str(tdef.name), "structure_id": int(st.id), "faction": player_faction})

# ---------------------------------------------------------------------------
# 回合结束与炮塔
# ---------------------------------------------------------------------------

func end_player_turn() -> bool:
	events.clear()
	if phase != PHASE_PLAYER:
		return false
	_fire_turrets(player_faction)
	if phase != PHASE_PLAYER:
		return true
	_tick_side_status(player_faction)
	_check_outcome()
	if phase != PHASE_PLAYER:
		return true
	_begin_enemy_turn()
	return true

func end_enemy_turn() -> void:
	events.clear()
	if phase != PHASE_ENEMY:
		return
	_fire_turrets(enemy_faction)
	if phase != PHASE_ENEMY:
		return
	_tick_side_status(enemy_faction)
	_check_outcome()
	if phase != PHASE_ENEMY:
		return
	turn += 1
	_begin_player_turn(false)

func _fire_turrets(side: int) -> void:
	for st in get_structures_of(side):
		if phase == PHASE_VICTORY or phase == PHASE_DEFEAT:
			break
		if bool(st.under_construction):
			continue
		if int(st.get("disabled_turns", 0)) > 0:
			continue
		var def := get_structure_def(st)
		if not bool(def.get("is_turret", false)):
			continue
		var range := int(def.turret_range)
		var target_id := -1
		var best_score := 999999
		for u in get_units_of(GameData.other_faction(side)):
			if hex_distance(st.pos, u.pos) > range:
				continue
			if not has_los(st.pos, u.pos):
				continue
			# 优先攻击生命最低的目标，其次最近
			var score := int(u.hp) * 10 + hex_distance(st.pos, u.pos)
			if score < best_score:
				best_score = score
				target_id = int(u.id)
		if target_id < 0:
			continue
		var target: Dictionary = units[target_id]
		var raw: float = float(def.turret_atk) * GLOBAL_DAMAGE_SCALE * (1.0 - min(0.65, float(target.armor) * 0.06))
		var tdist := hex_distance(st.pos, target.pos)
		var tterr := terrain_at(target.pos)
		if tdist > 1 and tterr == "forest":
			raw *= 0.75
		elif tterr == "trench":
			if tdist > 1:
				raw *= TRENCH_RANGED_MULT
			else:
				raw *= TRENCH_MELEE_MULT
		if bool(target.guard):
			raw *= 0.65
		raw *= _aura_damage_mult(int(target.faction), target.pos)
		var dmg: int = max(1, int(round(raw)))
		target.hp = max(0, int(target.hp) - dmg)
		_log("%s %s 自动开火，命中 %s。" % [_side_cn(side), st.name, target.name], "player" if side == player_faction else "enemy")
		_ev("turret", {"structure_id": int(st.id), "from": st.pos, "target_unit_id": int(target.id), "target_pos": target.pos, "damage": dmg, "style": "turret"})
		_ev("hit", {"target_kind": "unit", "target_id": int(target.id), "amount": dmg, "pos": target.pos, "effect": "damage", "hp": int(target.hp), "max_hp": int(target.max_hp)})
		if int(target.hp) <= 0:
			_remove_dead([int(target.id)], [])

# ---------------------------------------------------------------------------
# 敌方 AI
# ---------------------------------------------------------------------------

func _build_ai_queue() -> void:
	var arr := get_enemy_units()
	var prio := {}
	for i in GameData.ROLE_PRIORITY.size():
		prio[GameData.ROLE_PRIORITY[i]] = i
	arr.sort_custom(func(a, b):
		var pa := int(prio.get(str(a.role), 99))
		var pb := int(prio.get(str(b.role), 99))
		if pa == pb:
			return int(a.id) < int(b.id)
		return pa < pb
	)
	ai_queue = []
	for u in arr:
		ai_queue.append(int(u.id))
	ai_index = 0

func enemy_step() -> bool:
	events.clear()
	if phase != PHASE_ENEMY:
		return false
	var safety := 0
	while ai_index < ai_queue.size():
		safety += 1
		if safety > 512:
			break
		var uid := int(ai_queue[ai_index])
		var unit := units.get(uid, {})
		if unit.is_empty() or int(unit.faction) != enemy_faction or int(unit.ap) <= 0:
			ai_index += 1
			continue
		var acted := _ai_take_action(unit)
		if acted:
			if phase == PHASE_VICTORY or phase == PHASE_DEFEAT:
				ai_index = ai_queue.size()
			return true
		unit.ap = 0
		ai_index += 1
	return false

func _ai_take_action(unit: Dictionary) -> bool:
	# 1. 治疗
	var heal := _ai_choose_heal(unit)
	if not heal.is_empty():
		_perform_skill(unit, int(heal.skill_idx), heal.target)
		return true
	# 2. 防御姿态
	if _ai_wants_guard(unit):
		var gidx := _ai_find_skill(unit, "guard")
		if gidx >= 0:
			_perform_skill(unit, gidx, unit.pos)
			return true
	# 2.5 召唤骷髅等增援
	var summon := _ai_choose_summon(unit)
	if not summon.is_empty():
		_perform_skill(unit, int(summon.skill_idx), unit.pos)
		return true
	# 3. 范围技能或贯穿射击
	var aoe := _ai_choose_aoe(unit)
	if not aoe.is_empty():
		_perform_skill(unit, int(aoe.skill_idx), aoe.target)
		return true
	# 4. 单体攻击
	var single := _ai_choose_single(unit, int(unit.ap))
	if not single.is_empty():
		_perform_skill(unit, int(single.skill_idx), single.target)
		return true
	# 5. 移动
	if int(unit.ap) >= 1:
		var dest := _ai_choose_move(unit)
		if dest != unit.pos and dest.x >= 0:
			var reach := get_reachable(unit)
			if reach.dist.has(dest):
				_perform_move(unit, dest, reach)
				return true
	return false

func _ai_find_skill(unit: Dictionary, effect: String) -> int:
	var def := get_unit_def(unit)
	var skills: Array = def.skills
	for i in skills.size():
		if str(skills[i].effect) == effect and not is_skill_locked(unit, skills[i]):
			return i
	return -1

func _ai_role_weight(unit: Dictionary) -> float:
	match str(unit.role):
		"support":
			return 1.35
		"ranged":
			return 1.18
		"artillery":
			return 1.15
		"boss":
			return 1.55
		"heavy":
			return 1.08
	return 1.0

func _ai_target_weight(kind: String, target: Dictionary) -> float:
	if kind == "unit":
		return _ai_role_weight(target)
	var def := get_structure_def(target)
	if bool(def.get("is_core", false)):
		return 1.2
	if bool(def.get("is_collector", false)):
		return 1.15
	if bool(def.get("is_spawner", false)):
		return 1.0
	if bool(def.get("is_turret", false)):
		return 0.95
	return 0.9

func _ai_target_score(kind: String, attack_skill: Dictionary, attacker: Dictionary, target: Dictionary, already_damage: int = -1) -> float:
	var dmg := already_damage if already_damage >= 0 else _effective_damage(attacker, attack_skill, kind, target)
	var score := float(dmg) * _ai_target_weight(kind, target)
	if dmg >= int(target.hp):
		score += 30.0
		if kind == "unit":
			score += max(0.0, _ai_role_weight(target) - 1.0) * 20.0
		else:
			score += 10.0
	return score

func _ai_choose_heal(unit: Dictionary) -> Dictionary:
	var def := get_unit_def(unit)
	var skills: Array = def.skills
	var best := {}
	var best_score := 0.0
	for i in skills.size():
		var skill: Dictionary = skills[i]
		if str(skill.effect) != "heal":
			continue
		if is_skill_locked(unit, skill):
			continue
		if int(skill.ap) > int(unit.ap) or int(unit.cooldowns[i]) > 0:
			continue
		for t in _ai_friendly_entities(int(unit.faction)):
			var ent := get_entity(str(t.kind), int(t.id))
			if ent.is_empty() or int(ent.hp) >= int(ent.max_hp):
				continue
			if not is_valid_skill_target_at(unit, skill, ent.pos, false):
				continue
			var missing := int(ent.max_hp) - int(ent.hp)
			var healed := min(missing, int(round(float(skill.power))))
			var weight := _ai_target_weight(str(t.kind), ent)
			if str(t.kind) == "unit" and str(ent.role) == "support":
				weight = 1.25
			var score := float(healed) * weight
			if score > best_score:
				best_score = score
				best = {"skill_idx": i, "target": ent.pos, "score": score}
	return best

func _ai_friendly_entities(faction: int) -> Array:
	var out: Array = []
	for u in get_units_of(faction):
		out.append({"kind": "unit", "id": int(u.id)})
	for s in get_structures_of(faction):
		out.append({"kind": "structure", "id": int(s.id)})
	return out

func _ai_player_entities() -> Array:
	var out: Array = []
	for u in get_player_units():
		if unit_hidden_from_faction(u, enemy_faction):
			continue
		out.append({"kind": "unit", "id": int(u.id)})
	for s in get_player_structures():
		out.append({"kind": "structure", "id": int(s.id)})
	return out

func _ai_wants_guard(unit: Dictionary) -> bool:
	var def := get_unit_def(unit)
	var gidx := _ai_find_skill(unit, "guard")
	if gidx < 0 or bool(unit.guard):
		return false
	var g: Dictionary = def.skills[gidx]
	if is_skill_locked(unit, g):
		return false
	if int(g.ap) > int(unit.ap) or int(unit.cooldowns[gidx]) > 0:
		return false
	if int(unit.hp) * 100 > int(unit.max_hp) * 68:
		return false
	for t in _ai_player_entities():
		var ent := get_entity(str(t.kind), int(t.id))
		if not ent.is_empty() and hex_distance(unit.pos, ent.pos) <= 5:
			return true
	return false

func _ai_choose_aoe(unit: Dictionary) -> Dictionary:
	var def := get_unit_def(unit)
	var skills: Array = def.skills
	var best := {}
	var best_score := 0.0
	for i in skills.size():
		var skill: Dictionary = skills[i]
		var effect := str(skill.effect)
		if effect != "damage" and effect != "pierce_line":
			continue
		var ttype := str(skill.target)
		if ttype != "tile" and ttype != "self":
			continue
		if is_skill_locked(unit, skill):
			continue
		if skill_is_attack(skill) and int(unit.get("attacks_left", 0)) <= 0:
			continue
		if int(skill.ap) > int(unit.ap) or int(unit.cooldowns[i]) > 0:
			continue
		var centers: Array = []
		if ttype == "self":
			centers.append(unit.pos)
		else:
			for r in range(rows):
				for c in range(cols):
					var p := Vector2i(c, r)
					if is_valid_skill_target_at(unit, skill, p, false):
						centers.append(p)
		for center in centers:
			if ttype == "tile" and not is_valid_skill_target_at(unit, skill, center, false):
				continue
			var victims: Array = []
			if effect == "pierce_line":
				victims = skill_line_targets(unit, skill, center)
			else:
				var enemy_side := GameData.other_faction(int(unit.faction))
				for v in _entities_within(center, int(skill.radius), enemy_side):
					var ent_v := get_entity(str(v.kind), int(v.id))
					if ent_v.is_empty():
						continue
					if str(v.kind) == "unit" and unit_hidden_from_faction(ent_v, int(unit.faction)):
						continue
					victims.append(v)
			if victims.size() < 2:
				continue
			var total := 0.0
			for v in victims:
				var ent := get_entity(str(v.kind), int(v.id))
				if ent.is_empty():
					continue
				total += _ai_target_score(str(v.kind), skill, unit, ent)
			if total > best_score:
				best_score = total
				best = {"skill_idx": i, "target": center, "score": total}
	return best

func _ai_choose_summon(unit: Dictionary) -> Dictionary:
	var def := get_unit_def(unit)
	var skills: Array = def.skills
	for i in skills.size():
		var skill: Dictionary = skills[i]
		if str(skill.effect) != "summon":
			continue
		if is_skill_locked(unit, skill):
			continue
		if int(skill.ap) > int(unit.ap) or int(unit.cooldowns[i]) > 0:
			continue
		if summon_tiles_for(unit, skill).is_empty():
			continue
		var summon_def := GameData.get_unit_def(str(skill.get("summon_id", "skeleton")))
		if not has_pop_space(int(unit.faction), int(summon_def.get("pop", 1))):
			continue
		return {"skill_idx": i, "target": unit.pos}
	return {}

func _ai_choose_single(unit: Dictionary, max_ap: int) -> Dictionary:
	var def := get_unit_def(unit)
	var skills: Array = def.skills
	var best := {}
	var best_score := 0.0
	for i in skills.size():
		var skill: Dictionary = skills[i]
		if str(skill.effect) != "damage" or str(skill.target) != "enemy":
			continue
		if is_skill_locked(unit, skill):
			continue
		if skill_is_attack(skill) and int(unit.get("attacks_left", 0)) <= 0:
			continue
		if int(skill.ap) > int(unit.ap) or int(skill.ap) > max_ap:
			continue
		if int(unit.cooldowns[i]) > 0:
			continue
		for t in _ai_player_entities():
			var ent := get_entity(str(t.kind), int(t.id))
			if ent.is_empty():
				continue
			if not is_valid_skill_target_at(unit, skill, ent.pos, false):
				continue
			var dmg := _effective_damage(unit, skill, str(t.kind), ent)
			var score := _ai_target_score(str(t.kind), skill, unit, ent, dmg)
			if score > best_score:
				best_score = score
				best = {"skill_idx": i, "target": ent.pos, "score": score}
	return best

func _is_raider(unit: Dictionary) -> bool:
	# 星辉的近战/远程单位也是资源战游击兵：没有可攻击目标时会向中立/我方资源点移动，破坏采集器并阻挡工兵。
	if int(unit.faction) != enemy_faction:
		return false
	return str(unit.role) == "melee" or str(unit.role) == "ranged"

func _ai_position_bonus(unit: Dictionary, pos: Vector2i) -> float:
	var bonus := 0.0
	var terr := terrain_at(pos)
	var role := str(unit.role)
	if role == "ranged" or role == "artillery" or role == "support":
		if terr == "forest":
			bonus += 5.0
		elif terr == "trench":
			bonus += 4.0
		elif terr == "hill":
			bonus += 3.0
		elif terr == "highpoint":
			bonus += 6.0
		for u in get_player_units():
			if unit_hidden_from_faction(u, enemy_faction):
				continue
			if hex_distance(pos, u.pos) <= 1:
				bonus -= 9.0
	elif role == "melee" or role == "heavy" or role == "boss":
		if terr == "forest":
			bonus += 2.5
		elif terr == "trench" or terr == "highpoint" or terr == "hill":
			bonus += 1.5
	# 对资源点附近的机动略有加分
	for nd in nodes:
		if nd.pos == pos and int(nd.owner) != enemy_faction:
			bonus += 2.0
	return bonus

func _ai_choose_move(unit: Dictionary) -> Vector2i:
	var reach := get_reachable(unit)
	var candidates: Array = []
	for p in reach.dist.keys():
		if unit_can_stop_at(unit, p, reach):
			candidates.append(p)
	if candidates.is_empty():
		return unit.pos
	var remaining := int(unit.ap) - 1
	var best_attack := -1.0
	var best_attack_pos: Vector2i = unit.pos
	var best_attack_dist := 999999
	# 1) 寻找移动后仍可攻击的位置
	if remaining >= 1:
		for cand in candidates:
			if cand == unit.pos:
				continue
			var old_pos: Vector2i = unit.pos
			unit.pos = cand
			var atk := _ai_choose_single(unit, remaining)
			unit.pos = old_pos
			if atk.is_empty():
				continue
			var val := float(atk.score) + _ai_position_bonus(unit, cand)
			var d := hex_distance(cand, atk.target)
			if val > best_attack + 0.001 or (abs(val - best_attack) <= 0.001 and d < best_attack_dist):
				best_attack = val
				best_attack_pos = cand
				best_attack_dist = d
	if best_attack > 0.0:
		return best_attack_pos
	# 2) 没有可攻击位置：向目标靠近
	var goals: Array = []
	if _is_raider(unit):
		# 优先破坏我方采集器，其次向其他资源点施压。
		for s in get_player_structures():
			var sdef := get_structure_def(s)
			if bool(sdef.get("is_collector", false)):
				goals.append(s.pos)
		for nd in nodes:
			if int(nd.owner) != enemy_faction:
				goals.append(nd.pos)
	if goals.is_empty():
		# 普通单位：优先接近玩家单位，其次是建筑；看不见的隐匿单位不参与追击。
		for u in get_player_units():
			if unit_hidden_from_faction(u, enemy_faction):
				continue
			goals.append(u.pos)
		if goals.is_empty():
			for s in get_player_structures():
				goals.append(s.pos)
	if goals.is_empty():
		return unit.pos
	var best_pos: Vector2i = unit.pos
	var best_val := 999999.0
	for cand in candidates:
		if cand == unit.pos:
			continue
		var min_d := 999999
		for g in goals:
			min_d = min(min_d, hex_distance(cand, g))
		var val := float(min_d) * 100.0 - _ai_position_bonus(unit, cand)
		if val < best_val - 0.001:
			best_val = val
			best_pos = cand
	return best_pos

func _pick_enemy_spawn(structure_id: int = 0) -> String:
	var pool := GameData.enemy_spawn_pool(enemy_faction, mission_index)
	if structure_id > 0 and spawner_pools.has(structure_id):
		pool = spawner_pools[structure_id]
	if pool.is_empty():
		return ""
	var start := rng.randi_range(0, max(0, pool.size() - 1))
	for step in pool.size():
		var did := str(pool[(start + step) % pool.size()])
		var def := GameData.get_unit_def(did)
		if def.is_empty():
			continue
		if has_pop_space(enemy_faction, int(def.pop)):
			return did
	return ""

# ---------------------------------------------------------------------------
# 界面辅助查询
# ---------------------------------------------------------------------------

func objective_progress() -> Dictionary:
	match str(mission.objective):
		GameData.OBJ_DESTROY_CORE:
			return {"mode": "core", "enemy_core_alive": structures.has(enemy_core_id)}
		GameData.OBJ_HOLD_NODES:
			return {"mode": "hold", "owned": owned_objective_nodes(player_faction), "needed": hold_needed, "count": hold_count, "target": hold_target, "total": objective_node_count()}
		GameData.OBJ_BOSS_AND_CORE:
			return {"mode": "boss_core", "boss_defeated": boss_defeated, "enemy_core_alive": structures.has(enemy_core_id)}
	return {}

func can_afford_upgrade(id: String, honors: int) -> bool:
	var u := GameData.upgrade_by_id(id)
	if u.is_empty():
		return false
	return honors >= int(u.cost)

func get_income_text() -> String:
	return "合金 +%d / 回合 · 能源 +%d / 回合" % [income_gears, income_aether]

# ---------------------------------------------------------------------------
# 指挥官技能：雷达扫描与炮火支援
# ---------------------------------------------------------------------------

func commander_disabled_reason(kind: String) -> String:
	if phase != PHASE_PLAYER:
		return "现在不能行动"
	if kind == COMMANDER_RADAR:
		if int(radar_cd) > 0:
			return "冷却中（还需 %d 回合）" % int(radar_cd)
		if command_points < RADAR_COST:
			return "指挥点不足（需要 %d）" % RADAR_COST
		return ""
	if kind == COMMANDER_ARTILLERY:
		if int(artillery_cd) > 0:
			return "冷却中（还需 %d 回合）" % int(artillery_cd)
		if command_points < ARTILLERY_COST:
			return "指挥点不足（需要 %d）" % ARTILLERY_COST
		if get_artillery_centers().is_empty():
			return "当前没有可见目标"
		return ""
	if kind == COMMANDER_FINAL:
		if not has_tech("tech_final"):
			return "需要先研究「最终方案」"
		if not has_completed_structure(TECH_CENTER_ID, player_faction):
			return "需要一座完工的轨道科技中心"
		if titan_alive():
			return "泰坦已经在一线"
		var cost: Dictionary = GameData.FINAL_SOLUTION_COST
		if gears < int(cost.gears):
			return "合金不足（需要 %d）" % int(cost.gears)
		if aether < int(cost.aether):
			return "能源不足（需要 %d）" % int(cost.aether)
		if not has_pop_space(player_faction, int(GameData.get_unit_def(FINAL_UNIT_ID).get("pop", 6))):
			return "人口不足（泰坦需要 %d）" % int(GameData.get_unit_def(FINAL_UNIT_ID).get("pop", 6))
		if get_final_solution_targets().is_empty():
			return "科技中心 6 格内没有可投放的空地"
		return ""
	return "未知技能"

func titan_alive() -> bool:
	for u in units.values():
		if int(u.faction) == player_faction and str(u.def_id) == FINAL_UNIT_ID:
			return true
	return false

func get_final_solution_targets() -> Array:
	var out: Array = []
	if phase != PHASE_PLAYER:
		return out
	var centers: Array = []
	for st in structures.values():
		if int(st.faction) == player_faction and str(st.def_id) == TECH_CENTER_ID and not bool(st.under_construction):
			centers.append(st.pos)
	if centers.is_empty():
		return out
	for r in range(rows):
		for c in range(cols):
			var p := Vector2i(c, r)
			if not bool(visible[r][c]):
				continue
			if node_at.has(p) or not get_entity_at(p).is_empty():
				continue
			var terr := terrain_at(p)
			if terr == "water" or terr == "mountain" or terr == BRIDGE_TERRAIN:
				continue
			for center in centers:
				if hex_distance(center, p) <= 6:
					out.append(p)
					break
	return out

func radar_disabled_reason() -> String:
	return commander_disabled_reason(COMMANDER_RADAR)

func artillery_disabled_reason() -> String:
	return commander_disabled_reason(COMMANDER_ARTILLERY)

func artillery_victims(center: Vector2i) -> Array:
	var out: Array = []
	if not in_bounds(center):
		return out
	for e in _entities_within(center, ARTILLERY_RADIUS, enemy_faction):
		if not bool(visible[int(e.pos.y)][int(e.pos.x)]):
			continue
		var ent := get_entity(str(e.kind), int(e.id))
		if not ent.is_empty():
			out.append(e)
	return out

func get_artillery_centers() -> Array:
	var out: Array = []
	if phase != PHASE_PLAYER:
		return out
	for r in range(rows):
		for c in range(cols):
			if not bool(visible[r][c]):
				continue
			var p := Vector2i(c, r)
			if not artillery_victims(p).is_empty():
				out.append(p)
	return out

func use_radar(target: Vector2i) -> bool:
	if commander_disabled_reason(COMMANDER_RADAR) != "" or not in_bounds(target):
		return false
	events.clear()
	command_points -= RADAR_COST
	radar_cd = RADAR_COOLDOWN
	radar_pos = target
	radar_until_turn = turn + RADAR_LAST_TURNS - 1
	_log("雷达扫描：已揭示 %s 周围 %d 格区域，持续 %d 个我方回合。" % [_coord_text(target), RADAR_RADIUS, RADAR_LAST_TURNS], "info")
	_ev("commander", {"kind": COMMANDER_RADAR, "pos": target, "radius": RADAR_RADIUS, "faction": player_faction})
	_update_visibility()
	return true

func _coord_text(pos: Vector2i) -> String:
	return "(%d, %d)" % [pos.x + 1, pos.y + 1]

func use_artillery(target: Vector2i) -> bool:
	if commander_disabled_reason(COMMANDER_ARTILLERY) != "":
		return false
	if not in_bounds(target) or not is_visible(target):
		return false
	var victims := artillery_victims(target)
	if victims.is_empty():
		return false
	events.clear()
	command_points -= ARTILLERY_COST
	artillery_cd = ARTILLERY_COOLDOWN
	_log("炮火支援：轨道火力覆盖 %s，区域内发现 %d 个目标。" % [_coord_text(target), victims.size()], "player")
	_ev("commander", {"kind": COMMANDER_ARTILLERY, "pos": target, "radius": ARTILLERY_RADIUS, "faction": player_faction})
	var dead_units: Array = []
	var dead_structures: Array = []
	for v in victims:
		var kind := str(v.kind)
		var tid := int(v.id)
		var ent := get_entity(kind, tid)
		if ent.is_empty():
			continue
		var base: float = float(ARTILLERY_UNIT_DAMAGE if kind == "unit" else ARTILLERY_STRUCTURE_DAMAGE)
		var mult: float = 1.0 - min(0.65, float(int(ent.armor)) * 0.06)
		if kind == "unit":
			if bool(ent.get("guard", false)):
				mult *= 0.65
			# 轨道炮击无视地表掩体，但星辉壁垒的护盾仍会保护范围内单位。
			mult *= _aura_damage_mult(enemy_faction, ent.pos)
		var dmg: int = max(1, int(round(base * GLOBAL_DAMAGE_SCALE * mult)))
		ent.hp = max(0, int(ent.hp) - dmg)
		_ev("hit", {"target_kind": kind, "target_id": tid, "amount": dmg, "pos": ent.pos, "effect": "damage", "hp": int(ent.hp), "max_hp": int(ent.max_hp), "source": "artillery"})
		if int(ent.hp) <= 0:
			if kind == "unit":
				dead_units.append(tid)
			else:
				dead_structures.append(tid)
	if not dead_units.is_empty() or not dead_structures.is_empty():
		_remove_dead(dead_units, dead_structures)
	else:
		_check_outcome()
	return true

func use_final_solution(target: Vector2i) -> bool:
	if commander_disabled_reason(COMMANDER_FINAL) != "":
		return false
	if not get_final_solution_targets().has(target):
		return false
	events.clear()
	var cost: Dictionary = GameData.FINAL_SOLUTION_COST
	gears -= int(cost.gears)
	aether -= int(cost.aether)
	var uid := _create_unit(FINAL_UNIT_ID, player_faction, target, true)
	if uid <= 0:
		gears += int(cost.gears)
		aether += int(cost.aether)
		return false
	# 投放回合只能进行一次部署动作，下一回合起恢复完整的 2 点行动力。
	units[uid].ap = 1
	units[uid].attacks_left = 1
	_log("最终方案启动：近地轨道中枢向 %s 投放泰坦，合金 -%d，能源 -%d。" % [_coord_text(target), int(cost.gears), int(cost.aether)], "turn")
	_ev("commander", {
		"kind": COMMANDER_FINAL, "pos": target, "radius": 2, "faction": player_faction,
		"unit_id": uid, "def_id": FINAL_UNIT_ID
	})
	_ev("spawn", {"unit_id": uid, "pos": target, "faction": player_faction, "def_id": FINAL_UNIT_ID})
	_update_visibility()
	_check_outcome()
	return true

class_name MiniMapCanvas
extends Control
## 小地图的实际绘制画布。它只在 SubViewport 缓存刷新时绘制，不参与每帧重绘。

var state: BattleState
var world: BattleWorld
var player_faction := 1
var map_rect := Rect2()

func _draw() -> void:
	if state == null or world == null:
		return
	Art.rrect(self, size * 0.5, size.x, size.y, 3.0, Color("#0b0f0c", 0.97), Color("#5b8172"), 1.2)
	if map_rect.size.x <= 0.0 or size.x <= 8.0:
		return
	var p := WarArt.palette(state.biome)
	var scale_x := map_rect.size.x / world.world_size.x
	var scale_y := map_rect.size.y / world.world_size.y
	var mini_rx: float = BattleWorld.HEX_W * 0.58 * scale_x
	var mini_ry := 64.0 * scale_y
	for r in range(state.rows):
		for c in range(state.cols):
			if not bool(state.explored[r][c]) and not bool(state.visible[r][c]):
				continue
			var wc: Vector2 = world.hex_center(Vector2i(c, r))
			var mc := map_rect.position + Vector2(wc.x * scale_x, wc.y * scale_y)
			var terr := state.terrain_at(Vector2i(c, r))
			var col: Color = p.ground
			match terr:
				"forest": col = Color("#2b3a29")
				"hill": col = Color("#5a5541")
				"highpoint": col = Color("#8b8060")
				"trench": col = Color("#3a2d20")
				"water": col = Color("#20363b")
				"shallow": col = Color("#46564d")
				"float_bridge": col = Color("#9a8760")
				"mountain": col = Color("#4f5350")
			if not bool(state.visible[r][c]):
				col = col.darkened(0.48)
				col.a = 0.72
			else:
				col.a = 0.92
			var pts := Art.ellipse_poly(mc, mini_rx, mini_ry, 0.0, 6)
			Art.poly(self, pts, col)
	# 已探索地标
	for lm in state.map_def.get("landmarks", []):
		var lpos: Vector2i = lm.pos
		if not (state.explored[lpos.y][lpos.x] or state.is_visible(lpos)):
			continue
		var lwc: Vector2 = world.hex_center(lpos)
		var lmc := map_rect.position + Vector2(lwc.x * scale_x, lwc.y * scale_y)
		Art.polyline(self, Art.diamond(lmc, 2.8, 3.6), Color("#d8c59d", 0.55), 0.9, true)
	# 资源点
	for nd in state.nodes:
		var discovered: bool = bool(nd.objective) or (state.explored[nd.pos.y][nd.pos.x] or state.is_visible(nd.pos))
		if not discovered:
			continue
		var wc2: Vector2 = world.hex_center(nd.pos)
		var mc2 := map_rect.position + Vector2(wc2.x * scale_x, wc2.y * scale_y)
		var oc := Color("#8d8c7d")
		if int(nd.owner) == state.player_faction:
			oc = WarArt.C_PLAYER
		elif int(nd.owner) != 0:
			oc = WarArt.C_ENEMY
		if str(nd.kind) == "aether":
			Art.poly(self, Art.diamond(mc2, 3.6, 4.6), Color("#9fb5aa") if int(nd.owner) == 0 or int(nd.owner) == state.player_faction else Color(oc.lightened(0.15)))
			Art.polyline(self, Art.diamond(mc2, 3.6, 4.6), oc, 1.1, true)
		else:
			Art.circle(self, mc2, 3.4, Color("#0b0f0c"))
			Art.circle(self, mc2, 2.4, oc)
		if bool(nd.objective):
			Art.polyline(self, Art.diamond(mc2, 5.2, 6.4), Color("#c9b78f"), 1.2, true)
	# 建筑
	for s in state.structures.values():
		var f := int(s.faction)
		if f != state.player_faction and not (state.is_visible(s.pos) or state.explored[s.pos.y][s.pos.x]):
			continue
		var wc3: Vector2 = world.hex_center(s.pos)
		var mc3 := map_rect.position + Vector2(wc3.x * scale_x, wc3.y * scale_y)
		var col3 := WarArt.C_PLAYER if f == state.player_faction else WarArt.C_ENEMY
		var sdef := state.get_structure_def(s)
		if bool(sdef.is_core):
			Art.poly(self, Art.diamond(mc3, 4.6, 5.8), col3)
			Art.polyline(self, Art.diamond(mc3, 4.6, 5.8), Color("#cdbb94"), 1.0, true)
		else:
			Art.rrect(self, mc3, 5.2, 5.2, 1.0, col3)
	# 敌方核心/统帅情报标记（即使未探索）
	if state.structures.has(state.enemy_core_id):
		var ec: Dictionary = state.structures[state.enemy_core_id]
		if not (state.is_visible(ec.pos) or state.explored[ec.pos.y][ec.pos.x]):
			var wc4: Vector2 = world.hex_center(ec.pos)
			var mc4 := map_rect.position + Vector2(wc4.x * scale_x, wc4.y * scale_y)
			Art.polyline(self, Art.diamond(mc4, 5.0, 6.2), Ui.C_RED, 1.3, true)
	if state.boss_id > 0 and state.units.has(state.boss_id):
		var b: Dictionary = state.units[state.boss_id]
		var wc5: Vector2 = world.hex_center(b.pos)
		var mc5 := map_rect.position + Vector2(wc5.x * scale_x, wc5.y * scale_y)
		Art.polyline(self, Art.diamond(mc5, 4.2, 5.4), Color("#b6a27a"), 1.3, true)
	# 单位
	for u in state.units.values():
		var f2 := int(u.faction)
		if f2 != state.player_faction and not state.is_visible(u.pos):
			continue
		if f2 != state.player_faction and state.unit_hidden_from_faction(u, state.player_faction):
			continue
		var wc6: Vector2 = world.hex_center(u.pos)
		var mc6 := map_rect.position + Vector2(wc6.x * scale_x, wc6.y * scale_y)
		var col6 := WarArt.C_PLAYER if f2 == state.player_faction else WarArt.C_ENEMY
		var rad := 2.4 if not bool(u.is_boss) else 3.8
		Art.circle(self, mc6, rad + 1.1, Color(0.02, 0.04, 0.05, 0.9))
		Art.circle(self, mc6, rad, col6)
	# 视野框
	var vr := world.get_view_world_rect()
	var x1 := clampf(map_rect.position.x + vr.position.x * scale_x, map_rect.position.x, map_rect.end.x)
	var y1 := clampf(map_rect.position.y + vr.position.y * scale_y, map_rect.position.y, map_rect.end.y)
	var x2 := clampf(map_rect.position.x + vr.end.x * scale_x, map_rect.position.x, map_rect.end.x)
	var y2 := clampf(map_rect.position.y + vr.end.y * scale_y, map_rect.position.y, map_rect.end.y)
	if x2 - x1 > 4.0 and y2 - y1 > 4.0:
		Art.polyline(self, [Vector2(x1, y1), Vector2(x2, y1), Vector2(x2, y2), Vector2(x1, y2)], Color(0.82, 0.74, 0.58, 0.9), 1.4, true)

class_name WarArt
extends RefCounted
## 战地写实手绘风格：低饱和橄榄、旧钢、焦褐与褪色羊皮纸色系；
## 单位与建筑以硬朗装甲、冷青传感光、暖黄火光与轮廓光构成电影感的工业层次。

const C_PLAYER := Color("#76e0cc")
const C_ENEMY := Color("#ff8a6d")
const C_PARCHMENT := Color("#f3e2bd")
const C_BRASS := Color("#b9925a")
const C_BRASS_HI := Color("#f2d395")
const C_STEEL := Color("#6d8079")
const C_STEEL_HI := Color("#b4c6bb")
const C_STEEL_LO := Color("#33433d")
const C_IRON := Color("#22302b")
const C_LEATHER := Color("#493a2c")
const C_CLOTH := Color("#5a4a36")
const C_LENS := Color("#ffd06f")
const C_FIRE := Color("#e6844d")
const C_WOOD := Color("#4d3a29")
const C_WOOD_HI := Color("#705941")
const C_SKIN := Color("#c9b59c")
const C_HAIR := Color("#cdc4ad")
const C_CLOAK := Color("#2d3b2b")
const C_CLOAK_HI := Color("#45563c")
const C_SILVER := Color("#9ca49d")
const C_SILVER_HI := Color("#c8c7ba")
const C_MAGIC := Color("#8fe0b7")
const C_MAGIC2 := Color("#c4a5e1")
const C_MOSS := Color("#6a8f57")
const C_BARK := Color("#645039")
const C_BARK_LO := Color("#443624")
# 人类远征军：陶瓷装甲、石墨金属、冷青传感光与旧黄铜
const C_TECH := Color("#496462")
const C_TECH_HI := Color("#a4c2b7")
const C_TECH_LO := Color("#223a37")
const C_GLOW := Color("#7df5df")
const C_AMBER := Color("#f6bd62")
const C_ARMOR_LIGHT := Color("#c9d1be")

# ---------------------------------------------------------------------------
# 调色板
# ---------------------------------------------------------------------------

static func palette(biome: String) -> Dictionary:
	match biome:
		"valley":
			return {
				"ground": Color("#6d634a"), "ground_hi": Color("#91815d"), "ground_lo": Color("#4d4636"),
				"grass": Color("#a7a374"), "grass_alt": Color("#d6a96a"), "forest_ground": Color("#3d553c"),
				"leaf": Color("#4a7446"), "leaf_hi": Color("#8bc75f"), "leaf_lo": Color("#2c4c31"),
				"trunk": Color("#6e4f34"), "hill": Color("#7c6a4e"), "hill_hi": Color("#b29567"), "hill_lo": Color("#584b37"),
				"water": Color("#2d6f7e"), "water_hi": Color("#7ccfd0"), "water_lo": Color("#1a4b5b"),
				"shallow": Color("#7fa585"), "bridge": Color("#a17d52"), "bridge_lo": Color("#6d5334"),
				"rock": Color("#7b7b6c"), "rock_hi": Color("#b3af9b"), "rock_lo": Color("#4f4f44"),
				"snow": Color("#ece7d7"), "accent": Color("#ffcc7f"), "edge": Color("#2a3c35"), "smoke": Color("#d6d3c0")
			}
		"ruins":
			return {
				"ground": Color("#5c6b50"), "ground_hi": Color("#8c9060"), "ground_lo": Color("#405341"),
				"grass": Color("#b0bd7e"), "grass_alt": Color("#e6b774"), "forest_ground": Color("#375640"),
				"leaf": Color("#4a7a4d"), "leaf_hi": Color("#89c96a"), "leaf_lo": Color("#2e5536"),
				"trunk": Color("#745036"), "hill": Color("#78684d"), "hill_hi": Color("#b39665"), "hill_lo": Color("#524636"),
				"water": Color("#2e7a85"), "water_hi": Color("#87d7d3"), "water_lo": Color("#1c5261"),
				"shallow": Color("#84a98c"), "bridge": Color("#ab8455"), "bridge_lo": Color("#735a3a"),
				"rock": Color("#777a70"), "rock_hi": Color("#b9b39c"), "rock_lo": Color("#4b4f46"),
				"snow": Color("#f1ecdc"), "accent": Color("#ffd692"), "edge": Color("#2a3d36"), "smoke": Color("#dcd8c3")
			}
		_:
			return {
				"ground": Color("#5d6850"), "ground_hi": Color("#7d8b66"), "ground_lo": Color("#404b3a"),
				"grass": Color("#a9aa7c"), "grass_alt": Color("#d7ab6e"), "forest_ground": Color("#3c573c"),
				"leaf": Color("#4c7c4c"), "leaf_hi": Color("#8fcb6c"), "leaf_lo": Color("#2f5434"),
				"trunk": Color("#6d4f34"), "hill": Color("#78694d"), "hill_hi": Color("#b0936a"), "hill_lo": Color("#554936"),
				"water": Color("#2d6f7e"), "water_hi": Color("#80d2d1"), "water_lo": Color("#1a4b5a"),
				"shallow": Color("#7ea987"), "bridge": Color("#a48053"), "bridge_lo": Color("#6b5134"),
				"rock": Color("#7b7d71"), "rock_hi": Color("#b6b29e"), "rock_lo": Color("#4e5147"),
				"snow": Color("#eee9da"), "accent": Color("#ffd18a"), "edge": Color("#293c34"), "smoke": Color("#d7d5c2")
			}

# ---------------------------------------------------------------------------
# 通用笔触
# ---------------------------------------------------------------------------

static func _tuft(canvas: CanvasItem, pos: Vector2, color: Color, s: float = 1.0, rng: RandomNumberGenerator = null) -> void:
	var spread := 4.0 if rng == null else rng.randf_range(2.4, 5.4)
	Art.line(canvas, pos, pos + Vector2(-spread, -8.0 * s), color, 1.2)
	Art.line(canvas, pos + Vector2(0.6, 0), pos + Vector2(1.6, -10.5 * s), color.lightened(0.08), 1.1)
	Art.line(canvas, pos + Vector2(1.2, 0), pos + Vector2(spread + 1.0, -6.5 * s), color.darkened(0.1), 1.1)

static func _grass_patch(canvas: CanvasItem, p: Dictionary, rng: RandomNumberGenerator, count: int = 4) -> void:
	for i in count:
		var pos := Vector2(rng.randf_range(-32, 32), rng.randf_range(-6, 32))
		_tuft(canvas, pos, Color(p.grass, 0.72) if i % 2 == 0 else Color(p.grass_alt, 0.64), rng.randf_range(0.7, 1.15), rng)
	# 零星的野花，为战场增加被阳光照亮的色彩
	for i in 4:
		if rng.randf() < 0.72:
			var fp := Vector2(rng.randf_range(-30, 30), rng.randf_range(-4, 28))
			var fc: Color = [Color("#ffe08c"), Color("#ffc7c2"), Color("#b7e5ff"), Color("#c9a6ff")][rng.randi() % 4]
			Art.line(canvas, fp, fp + Vector2(rng.randf_range(-1.5, 1.5), -4.5), Color(p.grass, 0.62), 1.0)
			Art.circle(canvas, fp + Vector2(0, -5.0), rng.randf_range(1.2, 1.8), Color(fc, 0.88))
			Art.circle(canvas, fp + Vector2(-1.0, -5.6), 0.7, Color(1.0, 1.0, 0.92, 0.8))

static func _dabs(canvas: CanvasItem, p: Dictionary, rng: RandomNumberGenerator, count: int = 6, radius: float = 28.0) -> void:
	var base: Color = p.ground
	for i in count:
		var pos := Vector2(rng.randf_range(-radius, radius), rng.randf_range(-radius * 0.8, radius))
		var c: Color = base.lightened(rng.randf_range(0.03, 0.14)) if i % 2 == 0 else base.darkened(rng.randf_range(0.04, 0.12))
		Art.ellipse(canvas, pos, rng.randf_range(9.0, 24.0), rng.randf_range(2.5, 6.0), Color(c, rng.randf_range(0.18, 0.34)), rng.randf_range(-0.6, 0.6))

static func _unit_shadow(canvas: CanvasItem, center: Vector2, s: float, w: float = 28.0) -> void:
	Art.ellipse(canvas, center + Vector2(3.0, 22.0) * s, w * 1.26, w * 0.44, Color(0.06, 0.1, 0.08, 0.28))
	Art.ellipse(canvas, center + Vector2(0.0, 19.0) * s, w, w * 0.34, Color(0.06, 0.1, 0.08, 0.20))

static func _team_ring(canvas: CanvasItem, center: Vector2, col: Color, selected: bool, hovered: bool, pulse: float, radius: float = 25.0) -> void:
	Art.circle(canvas, center, radius, Color(0.08, 0.14, 0.11, 0.34))
	Art.ring(canvas, center, radius, Color(col, 0.86), 1.9)
	Art.ring(canvas, center, radius - 2.3, Color(0.08, 0.13, 0.1, 0.28), 1.0)
	Art.arc(canvas, center, radius - 4.0, -2.6, -0.6, Color(1.0, 1.0, 0.94, 0.35), 1.2)
	if selected:
		Art.ring(canvas, center, radius + 4.0 + pulse * 1.2, Color(C_PARCHMENT, 0.92), 1.8)
		for i in 4:
			var a := float(i) * PI * 0.5 + PI * 0.25
			var t := Vector2(cos(a), sin(a))
			Art.line(canvas, center + t * (radius + 7.0), center + t * (radius + 12.0), Color(C_PARCHMENT, 0.8), 1.6)
	elif hovered:
		Art.ring(canvas, center, radius + 3.0, Color(0.85, 0.82, 0.73, 0.5), 1.3)

static func _flag(canvas: CanvasItem, base: Vector2, col: Color, s: float = 1.0) -> void:
	Art.line(canvas, base, base + Vector2(0, -18.0 * s), Color("#8b8777"), 1.4 * s)
	var pts := [base + Vector2(0.5, -17.0 * s), base + Vector2(11.0, -14.0 * s), base + Vector2(7.5, -10.5 * s), base + Vector2(11.0, -7.5 * s), base + Vector2(0.5, -8.0 * s)]
	Art.poly(canvas, pts, Color(col.darkened(0.18), 0.92))
	Art.line(canvas, base + Vector2(0.5, -17.0 * s), base + Vector2(11.0, -14.0 * s), Color(col.lightened(0.15), 0.6), 1.0)

# ---------------------------------------------------------------------------
# 徽记
# ---------------------------------------------------------------------------

static func draw_emblem(canvas: CanvasItem, center: Vector2, radius: float, faction: int, time: float = 0.0) -> void:
	var r := radius
	Art.circle(canvas, center, r * 0.96, Color("#111511"))
	Art.ring(canvas, center, r * 0.95, Color("#3c4137"), max(1.2, r * 0.032))
	Art.ring(canvas, center, r * 0.86, Color("#282c25"), max(1.0, r * 0.02))
	if faction == GameData.HUMAN:
		# 旧铜齿轮与铁剑
		Art.gear(canvas, center, r * 0.67, Color("#8f7b56"), 12, Color("#141813"), time * 0.04, 0.24)
		Art.circle(canvas, center, r * 0.48, Color("#1a1f19"))
		Art.ring(canvas, center, r * 0.48, Color("#6f6349"), max(1.0, r * 0.025))
		Art.line(canvas, center + Vector2(-r * 0.34, r * 0.36), center + Vector2(r * 0.34, -r * 0.36), Color("#b9ae93"), max(2.0, r * 0.075))
		Art.line(canvas, center + Vector2(-r * 0.34, r * 0.36), center + Vector2(r * 0.34, -r * 0.36), Color("#777365"), max(1.0, r * 0.03))
		Art.line(canvas, center + Vector2(-r * 0.36, r * 0.12), center + Vector2(-r * 0.08, r * 0.40), Color("#8a7b5e"), max(2.0, r * 0.05))
		Art.poly(canvas, [center + Vector2(r * 0.3, -r * 0.42), center + Vector2(r * 0.48, -r * 0.52), center + Vector2(r * 0.4, -r * 0.26)], Color("#c7b997"))
	else:
		# 褪色月牙与古树
		Art.arc(canvas, center + Vector2(r * 0.1, -r * 0.1), r * 0.52, -2.3, -0.2, Color("#a8a48f"), max(1.6, r * 0.055))
		Art.arc(canvas, center + Vector2(r * 0.05, -r * 0.05), r * 0.64, -2.0, -0.55, Color("#6e7565"), max(1.0, r * 0.025))
		Art.line(canvas, center + Vector2(-r * 0.04, r * 0.62), center + Vector2(-r * 0.02, -r * 0.05), Color("#6a5a43"), max(2.0, r * 0.075))
		for b in [[Vector2(-0.02, 0.08), Vector2(-0.3, -0.2), Vector2(-0.46, -0.42)], [Vector2(-0.01, 0.0), Vector2(0.28, -0.25), Vector2(0.46, -0.5)], [Vector2(-0.02, 0.26), Vector2(-0.3, 0.5), Vector2(-0.42, 0.62)], [Vector2(0.0, 0.25), Vector2(0.28, 0.48), Vector2(0.4, 0.62)]]:
			var a: Vector2 = center + (b[0] as Vector2) * r
			var m: Vector2 = center + (b[1] as Vector2) * r
			var e: Vector2 = center + (b[2] as Vector2) * r
			Art.polyline(canvas, Art.bezier_pts(a, m, e, 8), Color("#6a5a43"), max(1.4, r * 0.045))
		for cluster in [Vector2(-0.4, -0.4), Vector2(0.4, -0.48), Vector2(-0.2, -0.62), Vector2(0.18, -0.68), Vector2(0.0, -0.52)]:
			var cp: Vector2 = center + (cluster as Vector2) * r
			Art.ellipse(canvas, cp, r * 0.19, r * 0.13, Color("#48563f", 0.9), -0.4)
			Art.ellipse(canvas, cp + Vector2(-r * 0.04, -r * 0.03), r * 0.8 * 0.19, r * 0.08, Color("#6e7b5b", 0.6), -0.4)
		for k in 3:
			Art.circle(canvas, center + Vector2(r * (-0.55 + 0.18 * k), r * (0.2 - 0.16 * k)), r * 0.022, Color(0.82, 0.8, 0.67, 0.65))

# ---------------------------------------------------------------------------
# 地形
# ---------------------------------------------------------------------------

static func draw_terrain_ground(canvas: CanvasItem, biome: String, world_size: Vector2) -> void:
	# 整张地图的连续底色：天空光从上到下铺开，再叠大块柔和笔触。
	# 不再逐格绘制六边形色块，因此平铺的战场是一整块手绘地形。
	var p := palette(biome)
	var strips := 32
	for i in strips:
		var t := float(i) / float(max(1, strips - 1))
		var col: Color = (p.ground_hi as Color).lerp(p.ground_lo as Color, t)
		canvas.draw_rect(Rect2(0.0, world_size.y * float(i) / float(strips), world_size.x, world_size.y / float(strips) + 2.0), col)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5179 + biome.hash()
	for i in 28:
		var col2: Color = [p.accent as Color, p.leaf as Color, p.rock_hi as Color, p.water_hi as Color][i % 4]
		var pos := Vector2(rng.randf_range(0.0, world_size.x), rng.randf_range(0.0, world_size.y))
		Art.ellipse(canvas, pos, rng.randf_range(world_size.x * 0.06, world_size.x * 0.18), rng.randf_range(world_size.y * 0.04, world_size.y * 0.12), Color(col2, 0.032), rng.randf_range(-0.55, 0.55))
	# 左上暖光、右下轻微冷影，把地面统一在同一束环境光里。
	Art.ellipse(canvas, Vector2(world_size.x * 0.22, world_size.y * 0.16), world_size.x * 0.25, world_size.y * 0.22, Color(p.accent, 0.045), -0.2)
	Art.ellipse(canvas, Vector2(world_size.x * 0.82, world_size.y * 0.86), world_size.x * 0.28, world_size.y * 0.2, Color(p.edge, 0.06), 0.15)

static func draw_terrain_patch(canvas: CanvasItem, center: Vector2, terrain: String, biome: String, rng: RandomNumberGenerator) -> void:
	# 特殊地形的色块采用柔和、不规则的圆形笔触，并允许相互重叠；
	# 这样森林、水域、丘陵都会连成自然区域，而不是露出六边形边界。
	var p := palette(biome)
	var col := Color()
	match terrain:
		"forest":
			col = (p.forest_ground as Color).lightened(0.025)
		"hill":
			col = (p.hill_hi as Color).lerp(p.hill_lo as Color, 0.45)
		"highpoint":
			col = (p.rock_lo as Color).darkened(0.04)
		"trench":
			col = Color("#554534")
		"water":
			col = (p.water_hi as Color).lerp(p.water_lo as Color, 0.45)
		"shallow":
			col = (p.shallow as Color).lightened(0.02)
		"float_bridge":
			col = (p.water_lo as Color).darkened(0.08)
		"mountain":
			col = (p.rock_lo as Color).darkened(0.06)
		_:
			return
	var c := center + Vector2(rng.randf_range(-5.0, 5.0), rng.randf_range(-4.0, 4.0))
	var rx := rng.randf_range(58.0, 65.0)
	var ry := rng.randf_range(50.0, 57.0)
	var pts := PackedVector2Array()
	var base_pts: Array = Art.ellipse_poly(c, rx, ry, rng.randf_range(-0.25, 0.25), 22)
	for bp in base_pts:
		var dir: Vector2 = (bp as Vector2) - c
		pts.append(c + dir * rng.randf_range(0.93, 1.05))
	Art.poly(canvas, pts, col)
	# 给地形区域一点手绘受光与积色。
	Art.ellipse(canvas, c + Vector2(-14, -13), rx * 0.45, ry * 0.28, Color(p.accent, 0.05), -0.25)
	Art.ellipse(canvas, c + Vector2(16, 18), rx * 0.47, ry * 0.23, Color(p.edge, 0.08), 0.2)

static func draw_terrain_tile(canvas: CanvasItem, center: Vector2, terrain: String, biome: String, rng: RandomNumberGenerator, col: int, row: int) -> void:
	# 在连续地面与地形色块之上绘制该格的植被、废墟、水面、战壕等细节。
	var p := palette(biome)
	_dabs(canvas, p, rng, 7, 30.0)
	match terrain:
		"plain":
			_draw_plain(canvas, center, p, biome, rng)
		"forest":
			_draw_forest(canvas, center, p, biome, rng)
		"hill":
			_draw_hill(canvas, center, p, rng)
		"highpoint":
			_draw_highpoint(canvas, center, p, rng)
		"trench":
			_draw_trench(canvas, center, p, rng)
		"water":
			_draw_water(canvas, center, p, rng)
		"shallow":
			_draw_ford(canvas, center, p, rng)
		"float_bridge":
			_draw_float_bridge(canvas, center, p, rng)
		"mountain":
			if biome == "ruins":
				_draw_ruin_tower(canvas, center, p, rng)
			else:
				_draw_mountain(canvas, center, p, rng)
	if biome == "ruins":
		_draw_ruins_city_details(canvas, center, terrain, p, rng, col, row)

static func _draw_ruins_city_details(canvas: CanvasItem, center: Vector2, terrain: String, p: Dictionary, rng: RandomNumberGenerator, col: int, row: int) -> void:
	# 奥斯塔特不是荒野：在泥土和植被之间保留断裂的沥青路、人行道、弹坑和霓虹残片。
	if terrain == "plain":
		var road_row := row == 8 or row == 12 or row == 5
		var road_col := col == 4 or col == 9 or col == 19 or col == 23
		var on_road := (road_row and col >= 3 and col <= 25) or (road_col and row >= 3 and row <= 15)
		if on_road:
			var slab := [center + Vector2(-47, -25), center + Vector2(30, -31), center + Vector2(51, -8), center + Vector2(43, 24), center + Vector2(-28, 32), center + Vector2(-53, 8)]
			Art.poly(canvas, slab, Color("#343630", 0.50))
			Art.poly(canvas, [center + Vector2(-38, -23), center + Vector2(26, -27), center + Vector2(42, -9), center + Vector2(34, 15), center + Vector2(-26, 23), center + Vector2(-44, 7)], Color("#4a4a41", 0.28))
			Art.polyline(canvas, [center + Vector2(-47, -25), center + Vector2(30, -31), center + Vector2(51, -8)], Color("#8d8976", 0.24), 1.6)
			Art.polyline(canvas, [center + Vector2(-28, 32), center + Vector2(43, 24), center + Vector2(51, -8)], Color("#7c7765", 0.18), 1.2)
			for i in 3:
				var x := -28.0 + float(i) * 26.0
				if road_row:
					Art.line(canvas, center + Vector2(x, 14), center + Vector2(x + 11, 15), Color("#c0b58f", 0.28), 2.0)
				else:
					Art.line(canvas, center + Vector2(x * 0.5, -20), center + Vector2(x * 0.5, -9), Color("#c0b58f", 0.26), 2.0)
			for i in 3:
				var cp := center + Vector2(rng.randf_range(-34, 34), rng.randf_range(-14, 22))
				Art.polyline(canvas, [cp, cp + Vector2(rng.randf_range(-11, 11), rng.randf_range(-7, 7)), cp + Vector2(rng.randf_range(-17, 17), rng.randf_range(-11, 11))], Color("#171712", 0.42), 1.2)
		else:
			# 人行道碎板、碎砖与裸露钢筋
			for i in 2:
				var sp := center + Vector2(rng.randf_range(-33, 30), rng.randf_range(-18, 24))
				var sw := rng.randf_range(11.0, 22.0)
				Art.poly(canvas, [sp + Vector2(-sw, -5), sp + Vector2(sw, -8), sp + Vector2(sw + 3, 5), sp + Vector2(-sw + 2, 7)], Color("#777362", 0.18))
				Art.polyline(canvas, [sp + Vector2(-sw, -5), sp + Vector2(sw, -8), sp + Vector2(sw + 3, 5)], Color("#b4ad90", 0.23), 1.0)
		# 弹坑、碎石、断钢筋与顽强生长的草
		for i in 2:
			var hole := center + Vector2(rng.randf_range(-34, 34), rng.randf_range(-22, 26))
			Art.ellipse(canvas, hole, rng.randf_range(4.5, 9.5), rng.randf_range(2.4, 5.0), Color("#25251f", 0.35), rng.randf_range(-0.5, 0.5))
			Art.arc(canvas, hole, rng.randf_range(6.0, 11.0), -1.2, 1.8, Color("#7c7561", 0.2), 1.0)
		for i in 3:
			var rp := center + Vector2(rng.randf_range(-34, 34), rng.randf_range(-20, 28))
			Art.poly(canvas, [rp + Vector2(-4, 2), rp + Vector2(-1, -5), rp + Vector2(5, -1), rp + Vector2(3, 4)], Color("#746b5b", 0.45))
			Art.polyline(canvas, [rp + Vector2(0, 1), rp + Vector2(7, -3), rp + Vector2(10, 5)], Color("#855b3e", 0.4), 0.9)
		if rng.randf() < 0.35:
			var gp := center + Vector2(rng.randf_range(-30, 30), rng.randf_range(8, 27))
			for j in 3:
				Art.line(canvas, gp + Vector2(float(j) * 3.0 - 3.0, 0), gp + Vector2(float(j) * 3.8 - 4.0, -5.0 - float(j)), Color(C_MOSS, 0.46), 1.0)
		# 倒塌的街灯/告示牌与褪色全息广告
		if rng.randf() < 0.12:
			var px := center + Vector2(rng.randf_range(-44, 44), rng.randf_range(-24, 22))
			Art.line(canvas, px + Vector2(0, 23), px + Vector2(6, -24), Color("#3b352c", 0.9), 1.8)
			Art.line(canvas, px + Vector2(6, -24), px + Vector2(22, -17), Color("#3b352c", 0.85), 1.2)
			Art.circle(canvas, px + Vector2(22, -17), 2.2, Color(C_GLOW, 0.25 + rng.randf_range(0.0, 0.12)))
		if rng.randf() < 0.075:
			var bx := center + Vector2(rng.randf_range(-30, 30), rng.randf_range(-30, -4))
			Art.rrect(canvas, bx, 23.0, 12.0, 2.0, Color("#1d1e1b", 0.55), Color("#b3945c", 0.28), 1.0)
			Art.line(canvas, bx + Vector2(-7, -1), bx + Vector2(-1, -2), Color("#8cd2c1", 0.35 + rng.randf_range(0.0, 0.18)), 2.4)
			Art.line(canvas, bx + Vector2(2, 2), bx + Vector2(8, 1), Color(C_FIRE, 0.28), 1.8)
		# 城市地下管网的小井盖/断裂格栅
		if rng.randf() < 0.2:
			var mh := center + Vector2(rng.randf_range(-28, 28), rng.randf_range(-12, 24))
			Art.ellipse(canvas, mh, 7.5, 3.6, Color("#373a33", 0.5), 0.0)
			Art.arc(canvas, mh, 8.0, 0.2, PI - 0.2, Color("#9a947e", 0.25), 1.1)
			for j in 2:
				Art.line(canvas, mh + Vector2(-4.0 + float(j) * 4.0, -2.0), mh + Vector2(-4.0 + float(j) * 4.0, 2.0), Color("#191b17", 0.55), 0.8)
	elif terrain == "mountain":
		# 塌楼脚下散落更多混凝土碎块与扭曲钢筋
		for i in 3:
			var mp := center + Vector2(rng.randf_range(-38, 38), rng.randf_range(8, 30))
			Art.poly(canvas, [mp + Vector2(-7, 4), mp + Vector2(-2, -5), mp + Vector2(7, 0), mp + Vector2(4, 6)], Color("#716a5b", 0.36))
		for i in 2:
			var rp2 := center + Vector2(rng.randf_range(-32, 32), rng.randf_range(6, 26))
			Art.polyline(canvas, [rp2, rp2 + Vector2(rng.randf_range(-12, 12), rng.randf_range(-10, 4))], Color("#8b5e3f", 0.36), 1.2)
	elif terrain == "trench":
		for i in 2:
			var tp := center + Vector2(rng.randf_range(-30, 30), rng.randf_range(-14, 20))
			Art.poly(canvas, [tp + Vector2(-5, 2), tp + Vector2(-1, -4), tp + Vector2(6, -1), tp + Vector2(3, 5)], Color("#6e6657", 0.35))

static func draw_landmark_label(canvas: CanvasItem, center: Vector2, name: String, kind: String) -> void:
	# 城区的旧地图注记：把地标与城市叙事固定在同一张战图上
	var icon := "arrow"
	var tint := Color("#d6c39b")
	match kind:
		"landing":
			icon = "arrow"
			tint = Color("#b6e8df")
		"street":
			icon = "gear"
		"bridge":
			icon = "shield"
		"plaza":
			icon = "shield"
		"sanctum":
			icon = "star"
			tint = Color("#e0c1df")
		"nexus":
			icon = "crown"
			tint = Color("#f0d08a")
	var f := Ui.font("semibold")
	var fsize := 12
	var tw := f.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x
	var w := tw + 38.0
	var pos := center + Vector2(0, -64.0)
	Art.rrect(canvas, pos, w + 8.0, 24.0, 8.0, Color(0.035, 0.05, 0.047, 0.72), Color(tint, 0.42), 1.0)
	Art.draw_icon(canvas, icon, pos + Vector2(-w * 0.5 + 14.0, 0.0), 15.0, tint)
	canvas.draw_string(f, pos + Vector2(-w * 0.5 + 26.0, 4.0), name, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color(tint.lightened(0.18), 0.88))
	Art.line(canvas, pos + Vector2(0, 12.0), pos + Vector2(0, 28.0), Color(tint, 0.22), 1.0)

static func _draw_plain(canvas: CanvasItem, center: Vector2, p: Dictionary, biome: String, rng: RandomNumberGenerator) -> void:
	# 泥地、苔藓与草笔触
	for i in 4:
		var mp := center + Vector2(rng.randf_range(-26, 26), rng.randf_range(-14, 28))
		Art.ellipse(canvas, mp, rng.randf_range(11.0, 24.0), rng.randf_range(3.5, 6.5), Color(p.ground_lo.darkened(0.10), rng.randf_range(0.10, 0.20)), rng.randf_range(-0.5, 0.5))
	# 斑驳的苔藓让地面不再是一片土色
	for i in 3:
		var moss := center + Vector2(rng.randf_range(-27, 27), rng.randf_range(-16, 27))
		Art.ellipse(canvas, moss, rng.randf_range(8.0, 16.0), rng.randf_range(3.0, 5.0), Color(p.leaf, rng.randf_range(0.24, 0.40)), rng.randf_range(-0.4, 0.4))
		Art.ellipse(canvas, moss + Vector2(-2, -1.5), rng.randf_range(4.0, 8.0), rng.randf_range(1.6, 2.8), Color(p.leaf_hi, 0.28), rng.randf_range(-0.4, 0.4))
	_grass_patch(canvas, p, rng, 5)
	# 雨后的浅水洼与天空反光
	if rng.randf() < 0.34:
		var pond := center + Vector2(rng.randf_range(-18, 16), rng.randf_range(2, 24))
		Art.ellipse(canvas, pond, rng.randf_range(10.0, 17.0), rng.randf_range(3.5, 5.5), Color(p.water, 0.60), rng.randf_range(-0.3, 0.3))
		Art.ellipse(canvas, pond + Vector2(-3, -1.2), rng.randf_range(5.0, 9.0), 1.8, Color(p.water_hi, 0.55), rng.randf_range(-0.3, 0.3))
		Art.line(canvas, pond + Vector2(-5, -1), pond + Vector2(1, -2), Color(1, 0.96, 0.84, 0.55), 1.0)
	if rng.randf() < 0.3:
		var sp := center + Vector2(rng.randf_range(-24, 24), rng.randf_range(-8, 26))
		Art.ellipse(canvas, sp, 5.0, 2.2, Color(p.rock, 0.75), rng.randf_range(-0.6, 0.6))
		Art.ellipse(canvas, sp + Vector2(-1.5, -1.3), 2.0, 1.0, Color(p.rock_hi, 0.5))
	if biome == "ruins":
		# 残破石砖、苔藓与带光泽的精灵铺路石
		if rng.randf() < 0.68:
			var c := center + Vector2(rng.randf_range(-18, 18), rng.randf_range(-12, 22))
			var ang := rng.randf_range(-0.4, 0.4)
			var w := rng.randf_range(9.0, 16.0)
			var h := rng.randf_range(4.0, 6.5)
			var rp := [c + Vector2(-w, -h).rotated(ang), c + Vector2(w, -h + 1).rotated(ang), c + Vector2(w - 2, h).rotated(ang), c + Vector2(-w + 1, h).rotated(ang)]
			Art.poly(canvas, rp, Color("#8c917d", 0.92))
			Art.poly(canvas, [rp[0], rp[1], rp[1] + Vector2(-1, 2.5), rp[0] + Vector2(1, 3)], Color("#c3bd9f", 0.7))
			Art.polyline(canvas, rp, Color("#3c493f", 0.75), 1.0, true)
			if rng.randf() < 0.45:
				Art.ellipse(canvas, c + Vector2(1, 1), w * 0.55, h * 0.45, Color(p.grass, 0.6), -0.2)
		if rng.randf() < 0.42:
			var a := center + Vector2(rng.randf_range(-20, 8), rng.randf_range(-8, 20))
			var b := a + Vector2(rng.randf_range(8, 18), rng.randf_range(-3, 5))
			Art.line(canvas, a, b, Color("#323f37", 0.6), 1.2)
			Art.line(canvas, a.lerp(b, 0.55), a.lerp(b, 0.55) + Vector2(4, 5), Color("#323f37", 0.42), 1.0)
		if rng.randf() < 0.35:
			var rc := center + Vector2(rng.randf_range(-16, 16), rng.randf_range(-4, 20))
			Art.ring(canvas, rc, 7.0, Color("#ffe2a0", 0.28), 1.2)
			Art.line(canvas, rc + Vector2(-3.5, 0), rc + Vector2(3.5, 0), Color("#fff0c2", 0.38), 1.0)
		if rng.randf() < 0.30:
			# 倒塌的短墙与柱础
			var wp := center + Vector2(rng.randf_range(-22, 12), rng.randf_range(-14, 7))
			Art.rrect(canvas, wp, 16.0, 6.5, 2.0, Color("#989c88", 0.93), Color("#4b594f", 0.7), 1.0)
			Art.rrect(canvas, wp + Vector2(-4, -5.5), 11.0, 5.0, 1.4, Color("#b7b49a", 0.86), Color("#4b594f", 0.5), 0.8)
			Art.line(canvas, wp + Vector2(-7, 1), wp + Vector2(7, 2), Color("#f0d8a4", 0.28), 1.0)
	elif biome == "valley":
		for i in 2:
			var sp2 := center + Vector2(rng.randf_range(-26, 26), rng.randf_range(-4, 26))
			for j in 3:
				Art.line(canvas, sp2 + Vector2(j * 3.0 - 3.0, 0), sp2 + Vector2(j * 3.6 - 4.0, -7.0 - j), Color(p.grass_alt, 0.50), 1.1)

static func _draw_forest(canvas: CanvasItem, center: Vector2, p: Dictionary, biome: String, rng: RandomNumberGenerator) -> void:
	Art.ellipse(canvas, center + Vector2(2, 15), 38, 14, Color(0.08, 0.14, 0.09, 0.25))
	# 林下灌木与花丛，让森林更有层次
	for i in 4:
		var bp := center + Vector2(rng.randf_range(-32, 32), rng.randf_range(2, 28))
		Art.ellipse(canvas, bp, rng.randf_range(8.0, 15.0), rng.randf_range(4.0, 7.0), Color(p.leaf_lo, 0.6), rng.randf_range(-0.4, 0.4))
		Art.ellipse(canvas, bp + Vector2(-2, -2), rng.randf_range(4.5, 8.0), rng.randf_range(2.0, 4.0), Color(p.leaf_hi, 0.55), rng.randf_range(-0.4, 0.4))
		if rng.randf() < 0.55:
			var fc: Color = [Color("#ffcfc2"), Color("#ffe596"), Color("#c9a4ff"), Color("#a8e8ff")][rng.randi() % 4]
			Art.circle(canvas, bp + Vector2(rng.randf_range(-6, 6), rng.randf_range(-4, 1)), 1.5, Color(fc, 0.9))
	var offsets: Array = [Vector2(-17, -2), Vector2(15, -9), Vector2(-1, 16), Vector2(-7, 21)]
	for i in 4:
		var off: Vector2 = offsets[i]
		var pos: Vector2 = center + off + Vector2(rng.randf_range(-4, 4), rng.randf_range(-4, 4))
		_tree(canvas, pos, rng.randf_range(0.76, 1.08), p, rng, biome)
	# 部分精灵古树带有发光花瓣
	if biome == "ruins" and rng.randf() < 0.5:
		var fp2 := center + Vector2(rng.randf_range(-22, 22), rng.randf_range(-24, -8))
		for k in 4:
			Art.circle(canvas, fp2 + Vector2(rng.randf_range(-10, 10), rng.randf_range(-7, 7)), rng.randf_range(1.2, 2.2), Color(0.72, 0.95, 0.9, 0.75))

static func _tree(canvas: CanvasItem, base: Vector2, s: float, p: Dictionary, rng: RandomNumberGenerator, biome: String) -> void:
	Art.ellipse(canvas, base + Vector2(4, 10) * s, 12 * s, 4.5 * s, Color(0, 0, 0, 0.22))
	Art.line(canvas, base + Vector2(0, 9) * s, base + Vector2(0, -8) * s, p.trunk, 3.8 * s)
	Art.line(canvas, base + Vector2(-0.8, 8) * s, base + Vector2(-0.8, -8) * s, Color((p.trunk as Color).lightened(0.28), 0.75), 1.2 * s)
	Art.line(canvas, base + Vector2(1.2, 6) * s, base + Vector2(1.2, -4) * s, Color((p.accent as Color), 0.35), 0.9 * s)
	Art.line(canvas, base + Vector2(0, -2) * s, base + Vector2(-9, -11) * s, Color(p.trunk, 0.9), 2.2 * s)
	if rng.randf() < 0.5:
		# 针叶树：不规则三角轮廓
		for layer in 4:
			var w := (20.0 - float(layer) * 3.8) * s
			var y := base.y + (3.0 - float(layer) * 8.0) * s
			var col: Color = [p.leaf_lo, p.leaf, p.leaf, p.leaf_hi][layer]
			var pts := [Vector2(base.x, y - 17.0 * s), Vector2(base.x + w * 0.55, y - 8.0 * s), Vector2(base.x + w, y + 1.0 * s), Vector2(base.x + w * 0.4, y - 1.0 * s), Vector2(base.x + w * 0.2, y + 2.0 * s), Vector2(base.x - w * 0.2, y + 1.0 * s), Vector2(base.x - w, y + 1.5 * s), Vector2(base.x - w * 0.6, y - 8.0 * s)]
			Art.poly(canvas, pts, Color(col, 0.96))
			Art.line(canvas, Vector2(base.x - w * 0.2, y - 11.0 * s), Vector2(base.x + w * 0.5, y - 2.0 * s), Color(p.leaf_hi, 0.28), 1.8 * s)
	else:
		# 阔叶树：团块状树冠与受光面
		var col1: Color = p.leaf if rng.randf() < 0.65 else p.leaf_hi.darkened(0.12)
		var col2: Color = p.leaf_lo if col1 == p.leaf else p.leaf
		Art.ellipse(canvas, base + Vector2(-5, -12) * s, 13.0 * s, 11.0 * s, col2, -0.3)
		Art.ellipse(canvas, base + Vector2(7, -14) * s, 12.0 * s, 10.0 * s, col1, 0.3)
		Art.ellipse(canvas, base + Vector2(0, -23) * s, 15.0 * s, 11.0 * s, col1.lightened(0.035), -0.1)
		Art.ellipse(canvas, base + Vector2(-6, -27) * s, 6.0 * s, 3.4 * s, Color((p.leaf_hi as Color).lightened(0.12), 0.52), -0.6)
		Art.ellipse(canvas, base + Vector2(-15, -9) * s, 5.5 * s, 2.8 * s, Color(p.leaf_lo, 0.8), 0.4)
		Art.ellipse(canvas, base + Vector2(9, -18) * s, 4.8 * s, 2.4 * s, Color((p.leaf_hi as Color).lightened(0.18), 0.4), 0.5)
		if rng.randf() < 0.4:
			var blossom: Color = [Color("#ffd6cf"), Color("#ffe79d"), Color("#d6b8ff"), Color("#b7f0ff")][rng.randi() % 4]
			for k in 3:
				var fp := base + Vector2(rng.randf_range(-12, 12), rng.randf_range(-30, -12)) * s
				Art.circle(canvas, fp, rng.randf_range(1.4, 2.3) * s, Color(blossom, 0.85))
				Art.circle(canvas, fp + Vector2(-0.5, -0.5) * s, 0.7 * s, Color(1, 1, 0.95, 0.8))
		if biome == "valley" and rng.randf() < 0.4:
			Art.ellipse(canvas, base + Vector2(8, -19) * s, 4.8 * s, 3.0 * s, Color(p.leaf_hi, 0.38), 0.5)

static func _draw_hill(canvas: CanvasItem, center: Vector2, p: Dictionary, rng: RandomNumberGenerator) -> void:
	Art.ellipse(canvas, center + Vector2(2, 16), 38, 15, Color(0.10, 0.14, 0.09, 0.20))
	# 层叠的台地与土坡亮面
	for i in 4:
		var y := center.y - 19.0 + float(i) * 11.0
		var pts: Array = []
		for j in 9:
			var x := center.x - 36.0 + float(j) * 9.0
			pts.append(Vector2(x, y + sin(float(j) * 0.85 + float(i) * 1.4) * 3.2))
		Art.polyline(canvas, pts, Color(p.hill_hi if i % 2 == 0 else p.hill_lo, 0.66 if i < 2 else 0.44), 2.6 if i == 0 else 1.8)
		Art.polyline(canvas, pts, Color(1.0, 0.9, 0.66, 0.10 if i < 2 else 0.05), 1.0)
	var rock_c := center + Vector2(rng.randf_range(-16, 18), rng.randf_range(4, 22))
	var rp := [rock_c + Vector2(-11, 7), rock_c + Vector2(-4, -6), rock_c + Vector2(4, -9), rock_c + Vector2(12, 5), rock_c + Vector2(4, 9), rock_c + Vector2(-5, 8)]
	Art.poly(canvas, rp, p.rock)
	Art.poly(canvas, [rock_c + Vector2(-4, -6), rock_c + Vector2(4, -9), rock_c + Vector2(3, 0), rock_c + Vector2(-4, 1)], Color((p.rock_hi as Color).lightened(0.1), 0.95))
	Art.polyline(canvas, [rp[0], rp[1], rp[2]], Color(p.rock_lo, 0.7), 1.2)
	Art.line(canvas, rock_c + Vector2(4, -9), rock_c + Vector2(8, 3), Color(1.0, 0.92, 0.72, 0.22), 1.0)
	for i in 3:
		_tuft(canvas, center + Vector2(rng.randf_range(-28, 28), rng.randf_range(-16, 26)), Color(p.grass, 0.72), rng.randf_range(0.65, 1.0), rng)
	if rng.randf() < 0.35:
		var fp := center + Vector2(rng.randf_range(-24, 22), rng.randf_range(-20, 10))
		Art.circle(canvas, fp, 1.8, Color("#ffe29a", 0.9))

static func _draw_trench(canvas: CanvasItem, center: Vector2, p: Dictionary, rng: RandomNumberGenerator) -> void:
	# 壕沟阴影与土坡
	Art.ellipse(canvas, center + Vector2(2, 14), 44.0, 16.0, Color(0.07, 0.05, 0.035, 0.30), 0.0)
	Art.ellipse(canvas, center + Vector2(-10, -16), 30.0, 12.0, Color(1.0, 0.88, 0.64, 0.08), -0.2)
	# 折线形主壕沟
	var pts: Array = [
		center + Vector2(-40, -8), center + Vector2(-25, 8), center + Vector2(-10, -4),
		center + Vector2(7, 10), center + Vector2(22, -4), center + Vector2(40, 8)
	]
	Art.polyline(canvas, pts, Color("#2a2017", 0.95), 12.0)
	Art.polyline(canvas, pts, Color("#6b4f35", 0.96), 7.0)
	var hi: Array = []
	for pt in pts:
		hi.append(pt + Vector2(0, -2.2))
	Art.polyline(canvas, hi, Color("#b08256", 0.66), 2.1)
	# 支撑木板
	for i in range(1, pts.size()):
		var mid: Vector2 = (pts[i - 1] as Vector2).lerp(pts[i], 0.5)
		Art.line(canvas, mid + Vector2(-2, -8), mid + Vector2(5, 9), Color("#94724d", 0.62), 2.0)
	# 前沿沙袋
	for i in 7:
		var x := -38.0 + float(i) * 11.0
		var y := -4.0 + sin(float(i) * 1.1) * 3.0
		var c := center + Vector2(x, y - 13.0)
		Art.rrect(canvas, c, 12.0, 5.5, 2.3, Color("#b7996c", 0.92), Color("#59472f", 0.72), 1.0)
		Art.line(canvas, c + Vector2(-3.5, -1.2), c + Vector2(3.5, -1.2), Color("#d0b07d", 0.50), 1.0)
	# 铁丝网与木桩
	for i in 5:
		var px := center + Vector2(-35.0 + float(i) * 17.5, -22.0)
		Art.line(canvas, px, px + Vector2(0, 8), Color("#5d4a33", 0.85), 1.5)
	Art.polyline(canvas, [
		center + Vector2(-38, -20), center + Vector2(-19, -16), center + Vector2(0, -20),
		center + Vector2(19, -16), center + Vector2(38, -20)
	], Color(0.15, 0.13, 0.10, 0.52), 1.1)
	if rng.randf() < 0.55:
		Art.ellipse(canvas, center + Vector2(rng.randf_range(-24, 24), 18.0), 8.0, 2.2, Color(p.water, 0.4), 0.0)

static func _draw_highpoint(canvas: CanvasItem, center: Vector2, p: Dictionary, rng: RandomNumberGenerator) -> void:
	Art.ellipse(canvas, center + Vector2(3, 18), 44.0, 15.0, Color(0.06, 0.08, 0.06, 0.34))
	# 石质高台：不规则手绘台地，而不是规则的六边形格子
	Art.ellipse(canvas, center + Vector2(0, -2), 43.0, 34.0, (p.rock_lo as Color).darkened(0.18))
	Art.ellipse(canvas, center + Vector2(0, -5), 41.0, 30.0, (p.rock_hi as Color).lightened(0.08))
	Art.polyline(canvas, Art.ellipse_poly(center + Vector2(0, -5), 40.0, 29.0, 0.0, 18), Color(0.19, 0.23, 0.19, 0.78), 2.0, true)
	Art.arc(canvas, center + Vector2(0, -4), 34.0, -2.8, -1.35, Color(1.0, 0.93, 0.75, 0.32), 2.0)
	# 台阶
	for i in 3:
		Art.rrect(canvas, center + Vector2(0, 18.0 + float(i) * 7.0), 27.0 - float(i) * 5.0, 7.0, 1.5, Color("#8b8c78", 0.94), Color("#4b5449", 0.72), 1.0)
	# 护栏
	for sx in [-1.0, 1.0]:
		Art.line(canvas, center + Vector2(sx * 26.0, -23.0), center + Vector2(sx * 33.0, -3.0), Color("#7c8776", 0.92), 2.6)
		Art.line(canvas, center + Vector2(sx * 32.0, -12.0), center + Vector2(sx * 26.0, -30.0), Color("#b8b69d", 0.48), 1.3)
		Art.circle(canvas, center + Vector2(sx * 26.0, -30.0), 2.6, Color("#c7b487", 0.8))
	# 指挥塔楼与旗帜
	var mast_base := center + Vector2(-6, -16)
	var mast_top := center + Vector2(-6, -58)
	Art.line(canvas, mast_base, mast_top, Color("#3e4b43", 0.95), 2.4)
	Art.line(canvas, mast_base, mast_top, Color("#8ea997", 0.38), 1.0)
	Art.poly(canvas, [mast_top + Vector2(0, 2), mast_top + Vector2(19, 5), mast_top + Vector2(2, 14)], Color("#4da79a", 0.95))
	Art.poly(canvas, [mast_top + Vector2(0, 2), mast_top + Vector2(19, 5), mast_top + Vector2(11, 8)], Color("#82e3d2", 0.72))
	Art.circle(canvas, mast_top + Vector2(0, -1), 8.0, Color("#ffe0a0", 0.10))
	Art.circle(canvas, mast_top + Vector2(0, -1), 3.2, Color("#ffe8b0", 0.92))
	Art.ring(canvas, mast_top + Vector2(0, -1), 6.0, Color("#f0d096", 0.6), 1.1)
	# 精灵风格的地面纹章与植被
	Art.ring(canvas, center + Vector2(2, 0), 24.0, Color("#e3d29f", 0.20), 1.2)
	Art.line(canvas, center + Vector2(-18, 2), center + Vector2(22, -2), Color("#e3d29f", 0.18), 1.0)
	if rng.randf() < 0.7:
		for i in 2:
			Art.ellipse(canvas, center + Vector2(rng.randf_range(-30, 30), rng.randf_range(18, 28)), 6.0, 2.4, Color(p.leaf, 0.55), rng.randf_range(-0.4, 0.4))
			Art.circle(canvas, center + Vector2(rng.randf_range(-30, 30), rng.randf_range(12, 24)), 1.4, Color("#ffe29a", 0.8))

static func _draw_water(canvas: CanvasItem, center: Vector2, p: Dictionary, rng: RandomNumberGenerator) -> void:
	Art.ellipse(canvas, center + Vector2(0, 15), 35, 14, Color(p.water_lo, 0.5))
	Art.ellipse(canvas, center + Vector2(-16, -14), 20.0, 8.0, Color(p.water_hi, 0.22), -0.2)
	for i in 4:
		var y := center.y - 24.0 + float(i) * 16.0
		var pts: Array = []
		var phase := rng.randf_range(0.0, TAU)
		for j in 7:
			pts.append(Vector2(center.x - 33.0 + float(j) * 11.0, y + sin(float(j) * 1.15 + phase) * 2.6))
		Art.polyline(canvas, pts, Color((p.water_hi as Color).lightened(0.12), 0.34 + 0.10 * float(i % 2)), 1.6)
		Art.polyline(canvas, pts, Color(1.0, 1.0, 0.92, 0.10), 0.8)
	for i in 4:
		var gp := center + Vector2(rng.randf_range(-24, 22), rng.randf_range(-18, 22))
		Art.line(canvas, gp, gp + Vector2(rng.randf_range(4.0, 9.0), 0), Color(1.0, 0.95, 0.78, 0.65), 1.3)
	if rng.randf() < 0.55:
		# 淹水的精灵庭院中的睡莲
		for k in 2:
			var lp := center + Vector2(rng.randf_range(-24, 24), rng.randf_range(-12, 22))
			Art.ellipse(canvas, lp, 7.0, 2.8, Color(p.leaf_hi, 0.82), rng.randf_range(-0.5, 0.5))
			Art.ellipse(canvas, lp + Vector2(-1.0, -1.0), 3.4, 1.3, Color(p.leaf, 0.8), 0.2)
			if rng.randf() < 0.6:
				Art.circle(canvas, lp + Vector2(2, -1), 1.8, Color("#ffd5d0", 0.9))
				Art.circle(canvas, lp + Vector2(2, -1), 0.8, Color("#fff3bf", 0.95))

static func _draw_ford(canvas: CanvasItem, center: Vector2, p: Dictionary, rng: RandomNumberGenerator) -> void:
	for i in 2:
		var y := center.y - 23.0 + float(i) * 42.0
		var pts: Array = []
		for j in 7:
			pts.append(Vector2(center.x - 31.0 + float(j) * 10.3, y + sin(float(j) * 1.2 + float(i)) * 2.2))
		Art.polyline(canvas, pts, Color(p.water_hi, 0.3), 1.5)
	var top := center.y - 15.0
	var bottom := center.y + 18.0
	Art.poly(canvas, [Vector2(center.x - 30, top + 1), Vector2(center.x + 30, top - 2), Vector2(center.x + 31, bottom - 1), Vector2(center.x - 29, bottom + 2)], Color(p.bridge_lo, 0.96))
	for i in 5:
		var x := center.x - 28.0 + float(i) * 12.8
		var tilt := 1.2 if i % 2 == 0 else -0.8
		Art.line(canvas, Vector2(x, top + 2 + tilt), Vector2(x + 9, bottom + tilt), Color(p.bridge, 0.98), 9.4)
		Art.line(canvas, Vector2(x - 1.4, top + 2 + tilt), Vector2(x + 7.6, bottom + tilt), Color(p.bridge.darkened(0.25), 0.6), 1.4)
		Art.line(canvas, Vector2(x + 1.8, top + 2 + tilt), Vector2(x + 10.2, bottom + tilt), Color(p.bridge.lightened(0.14), 0.3), 1.2)
	for yy in [top + 4.0, bottom - 3.0]:
		Art.line(canvas, Vector2(center.x - 30, yy), Vector2(center.x + 30, yy - 1.5), Color(p.trunk, 0.8), 2.6)
	for x in [center.x - 29.0, center.x, center.x + 28.0]:
		Art.circle(canvas, Vector2(x, top + 3), 2.6, Color(p.trunk.lightened(0.05)))
		Art.circle(canvas, Vector2(x, bottom - 1), 2.6, Color(p.trunk.lightened(0.05)))

static func _draw_mountain(canvas: CanvasItem, center: Vector2, p: Dictionary, rng: RandomNumberGenerator) -> void:
	Art.ellipse(canvas, center + Vector2(0, 24), 41, 13, Color(0.12, 0.15, 0.10, 0.22))
	var back := [center + Vector2(-34, 22), center + Vector2(-15, -20), center + Vector2(11, 6), center + Vector2(28, 22)]
	Art.poly(canvas, back, Color(p.rock_lo, 0.95))
	var main := [center + Vector2(-30, 28), center + Vector2(4, -36), center + Vector2(35, 28)]
	Art.poly(canvas, main, p.rock)
	var lit := [center + Vector2(-30, 28), center + Vector2(4, -36), center + Vector2(8, 15), center + Vector2(2, 30)]
	Art.poly(canvas, lit, Color((p.rock_hi as Color).lightened(0.08), 0.9))
	var shade := [center + Vector2(4, -36), center + Vector2(35, 28), center + Vector2(2, 30), center + Vector2(8, 15)]
	Art.poly(canvas, shade, Color(p.rock_lo, 0.88))
	var snow := [center + Vector2(4, -36), center + Vector2(11, -15), center + Vector2(6, -18), center + Vector2(2, -11), center + Vector2(-3, -16)]
	Art.poly(canvas, snow, Color((p.snow as Color), 0.86))
	Art.ellipse(canvas, center + Vector2(1, -17), 7.0, 2.0, Color((p.snow as Color).darkened(0.2), 0.25), -0.2)
	Art.line(canvas, center + Vector2(-3, -14), center + Vector2(-8, 9), Color(p.rock_lo, 0.85), 1.7)
	Art.line(canvas, center + Vector2(-8, 9), center + Vector2(-1, 23), Color(p.rock_lo, 0.8), 1.4)
	Art.line(canvas, center + Vector2(13, 3), center + Vector2(23, 22), Color(p.rock_lo, 0.55), 1.3)
	Art.line(canvas, center + Vector2(4, -36), center + Vector2(2, 30), Color(1.0, 0.92, 0.74, 0.18), 1.2)
	Art.ellipse(canvas, center + Vector2(0, 14), 28, 8, Color(p.smoke, 0.12))

static func _draw_ruin_tower(canvas: CanvasItem, center: Vector2, p: Dictionary, rng: RandomNumberGenerator) -> void:
	# 奥斯塔特的坍塌高塔：残破的精灵石构、裸露钢筋、发光窗户与攀附的藤蔓
	Art.ellipse(canvas, center + Vector2(0, 26), 44.0, 13.0, Color(0.10, 0.14, 0.10, 0.26))
	Art.ellipse(canvas, center + Vector2(0, 20), 37.0, 12.0, Color(p.rock_lo, 0.55))
	# 基座碎石
	var rubble: Array = [Vector2(-31, 18), Vector2(28, 22), Vector2(13, 27), Vector2(-17, 25)]
	for i in rubble.size():
		var rp: Vector2 = center + (rubble[i] as Vector2)
		var ang := -0.25 + float(i) * 0.19
		var pts := [rp + Vector2(-10, 1), rp + Vector2(-7, -6).rotated(ang), rp + Vector2(3, -8), rp + Vector2(11, -2), rp + Vector2(8, 5), rp + Vector2(-4, 6)]
		Art.poly(canvas, pts, Color((p.rock_hi as Color).darkened(0.12), 0.95))
		Art.polyline(canvas, pts, Color(p.rock_lo, 0.55), 1.1, true)
	# 后侧塔身：向左倾斜的断墙
	var back := [center + Vector2(-27, 22), center + Vector2(-24, -9), center + Vector2(-32, -19), center + Vector2(-23, -25), center + Vector2(-18, -43), center + Vector2(-9, -37), center + Vector2(-3, -26), center + Vector2(6, -18), center + Vector2(11, 24)]
	Art.poly(canvas, back, Color(p.rock, 0.97))
	Art.polyline(canvas, back, Color(p.rock_lo, 0.65), 1.5, true)
	Art.poly(canvas, [center + Vector2(-27, 22), center + Vector2(-24, -9), center + Vector2(-18, -43), center + Vector2(-12, -37), center + Vector2(-13, -7), center + Vector2(-16, 24)], Color((p.rock_hi as Color).lightened(0.08), 0.92))
	Art.poly(canvas, [center + Vector2(-3, -26), center + Vector2(6, -18), center + Vector2(11, 24), center + Vector2(2, 20)], Color(p.rock_lo, 0.72))
	# 前侧倒塌楼块
	var front := [center + Vector2(8, 28), center + Vector2(10, -8), center + Vector2(18, -22), center + Vector2(31, -13), center + Vector2(37, 2), center + Vector2(36, 29)]
	Art.poly(canvas, front, Color((p.rock_hi as Color).darkened(0.16), 0.97))
	Art.polyline(canvas, front, Color(p.rock_lo, 0.6), 1.4, true)
	Art.poly(canvas, [center + Vector2(8, 28), center + Vector2(10, -8), center + Vector2(18, -22), center + Vector2(22, -15), center + Vector2(19, 8), center + Vector2(19, 28)], Color((p.rock_hi as Color).lightened(0.1), 0.85))
	# 残留窗洞与暖灯
	for i in 4:
		var wp := center + Vector2(-18.0 + float(i % 2) * 8.0, -30.0 + float(i / 2) * 15.0) + Vector2(float(i) * 0.8, 0)
		Art.rrect(canvas, wp, 7.0, 8.5, 1.2, Color("#203b3c", 0.94), Color("#4e6e66", 0.7), 0.9)
		if i == 0 or rng.randf() < 0.35:
			Art.ellipse(canvas, wp + Vector2(0, 1), 2.2, 2.8, Color("#ffd27c", 0.72))
	for i in 3:
		var wp2 := center + Vector2(17.0 + float(i % 2) * 8.0, -8.0 + float(i) * 10.0)
		Art.rrect(canvas, wp2, 6.0, 7.0, 1.0, Color("#2a4442", 0.92), Color("#567268", 0.55), 0.8)
		if rng.randf() < 0.45:
			Art.ellipse(canvas, wp2, 1.8, 2.2, Color("#8ce6d0", 0.65))
	# 裂纹与墙面砖缝
	for i in 3:
		var a := center + Vector2(-21.0 + float(i) * 7.0, -34.0 + float(i) * 8.0)
		Art.line(canvas, a, a + Vector2(rng.randf_range(-4, 5), rng.randf_range(8, 16)), Color("#414d43", 0.6), 1.0)
	for i in 3:
		Art.line(canvas, center + Vector2(11, 2 + i * 7) + Vector2(0, 0), center + Vector2(35, 4 + i * 7), Color("#4a564a", 0.38), 1.0)
	# 裸露的弯曲钢筋
	for i in 4:
		var base := center + Vector2(-22.0 + float(i) * 9.0, -22.0 - float(i % 2) * 8.0)
		var pts2 := [base, base + Vector2(-2, -9), base + Vector2(4, -15), base + Vector2(3, -6)]
		Art.polyline(canvas, pts2, Color("#51463a", 0.9), 1.4)
	# 攀附藤蔓与月光水晶
	for i in 4:
		var vx := center + Vector2(-23.0 + float(i) * 11.0, -18.0 + float(i % 2) * 6.0)
		Art.polyline(canvas, [vx, vx + Vector2(4, 8), vx + Vector2(1, 16), vx + Vector2(7, 25)], Color(p.leaf, 0.82), 1.8)
		Art.ellipse(canvas, vx + Vector2(4, 10), 4.4, 2.2, Color(p.leaf_hi, 0.78), 0.5)
		Art.ellipse(canvas, vx + Vector2(2, 19), 3.8, 1.8, Color(p.leaf_hi, 0.68), -0.4)
	var crystal := center + Vector2(-14, -40)
	Art.poly(canvas, [crystal + Vector2(0, -10), crystal + Vector2(5, 0), crystal + Vector2(0, 9), crystal + Vector2(-5, 1)], Color(0.62, 0.93, 0.9, 0.78))
	Art.circle(canvas, crystal, 10.0, Color(0.48, 0.84, 0.8, 0.08))
	Art.circle(canvas, crystal + Vector2(-1, -1), 1.4, Color(0.93, 1.0, 0.94, 0.85))

# ---------------------------------------------------------------------------
# 资源点与标记
# ---------------------------------------------------------------------------

static func draw_resource_node(canvas: CanvasItem, center: Vector2, kind: String, owner: int, player_faction: int, objective: bool, time: float) -> void:
	var owner_col := Color("#8d8c7d")
	if owner == player_faction:
		owner_col = C_PLAYER
	elif owner != 0:
		owner_col = C_ENEMY
	var base := center + Vector2(0, 16)
	Art.ellipse(canvas, base + Vector2(2, 7), 33, 11, Color(0.015, 0.02, 0.018, 0.42))
	Art.ring(canvas, base, 26.0, Color(0.06, 0.075, 0.065, 0.85), 4.0)
	Art.ring(canvas, base, 26.8, Color(owner_col, 0.66), 1.4)
	Art.circle(canvas, base, 5.0, Color(0.035, 0.045, 0.04, 0.8))
	if kind == "scrap":
		# 废料堆：旧齿轮、木箱与废铁
		Art.poly(canvas, [center + Vector2(-21, 9), center + Vector2(-12, -7), center + Vector2(-2, 10)], Color("#3d3529"))
		Art.poly(canvas, [center + Vector2(-12, -7), center + Vector2(-2, 10), center + Vector2(-10, 13)], Color("#2b251c"))
		Art.rrect(canvas, center + Vector2(7, 6), 18.0, 14.0, 1.5, Color("#5f4f37"))
		Art.line(canvas, center + Vector2(-1, -1), center + Vector2(15, 13), Color("#2d2419"), 1.5)
		Art.line(canvas, center + Vector2(15, -1), center + Vector2(-1, 13), Color("#2d2419"), 1.5)
		Art.rrect(canvas, center + Vector2(7, 6), 18.0, 14.0, 1.5, Color(0, 0, 0, 0), Color("#2a2218"), 1.0)
		Art.gear(canvas, center + Vector2(-9, 1), 9.5, Color("#806d4c"), 8, Color("#2a251d"), time * 0.04, 0.28)
		Art.gear(canvas, center + Vector2(14, -10), 5.5, Color("#9a855f"), 7, Color("#332b1f"), -time * 0.03, 0.3)
		Art.circle(canvas, center + Vector2(-17, -8), 3.0, Color("#626a6b"))
		Art.line(canvas, center + Vector2(18, 3), center + Vector2(24, -7), Color("#5d5d57"), 3.0)
	else:
		# 以太泉：灰白晶簇与幽微光
		var glow := Color("#a7c8bd")
		var pulse := 0.5 + 0.5 * sin(time * 1.5 + center.x * 0.02)
		Art.circle(canvas, center + Vector2(0, 0), 21.0, Color(glow, 0.05 + pulse * 0.035))
		Art.ring(canvas, center + Vector2(0, 4), 18.0, Color(glow, 0.20), 1.2)
		var c := center + Vector2(0, -3 + sin(time * 1.3 + center.x * 0.01) * 1.2)
		Art.poly(canvas, [c + Vector2(0, -21), c + Vector2(9, -3), c + Vector2(5, 15), c + Vector2(-7, 15), c + Vector2(-10, -4)], Color("#8fa39a"))
		Art.poly(canvas, [c + Vector2(0, -21), c + Vector2(9, -3), c + Vector2(2, 3), c + Vector2(-2, -1)], Color("#cdd5c6"))
		Art.poly(canvas, [c + Vector2(0, -21), c + Vector2(-2, -1), c + Vector2(-10, -4)], Color("#5e7068"))
		Art.poly(canvas, [center + Vector2(-16, 5), center + Vector2(-10, -3), center + Vector2(-4, 9), center + Vector2(-10, 17)], Color("#7e8e85"))
		Art.poly(canvas, [center + Vector2(12, 8), center + Vector2(18, 1), center + Vector2(22, 12), center + Vector2(16, 17)], Color("#6c7873"))
		for i in 3:
			var a := time * 1.0 + float(i) * 2.1 + center.x * 0.015
			Art.circle(canvas, c + Vector2(cos(a) * 19.0, sin(a * 1.2) * 16.0 - 4.0), 1.3, Color(0.82, 0.9, 0.85, 0.5))
	_flag(canvas, base + Vector2(22, -17), owner_col, 0.85)
	if objective:
		WarArt.draw_objective_marker(canvas, center, owner_col, time, true, Color(0.92, 0.84, 0.68))

static func draw_objective_marker(canvas: CanvasItem, pos: Vector2, color: Color, time: float, major: bool = true, ink: Color = Color("#d6c5a2")) -> void:
	var bob := sin(time * 2.0 + pos.x * 0.02) * 1.4
	var c := pos + Vector2(0, -52.0 + bob)
	var s := 8.5 if major else 6.0
	# 用旧地图图钉/菱形标绘代替发光标记
	Art.poly(canvas, Art.diamond(c, s, s * 1.35), Color(0.055, 0.065, 0.055, 0.9))
	Art.polyline(canvas, Art.diamond(c, s, s * 1.35), Color(ink, 0.9), 1.6, true)
	Art.poly(canvas, Art.diamond(c, s * 0.42, s * 0.6), Color(color, 0.95))
	if major:
		Art.line(canvas, c + Vector2(-s - 3.0, 0), c + Vector2(-s - 12.0, 0), Color(ink, 0.4), 1.2)
		Art.line(canvas, c + Vector2(s + 3.0, 0), c + Vector2(s + 12.0, 0), Color(ink, 0.4), 1.2)

# ---------------------------------------------------------------------------
# 单位
# ---------------------------------------------------------------------------

static func draw_unit(canvas: CanvasItem, center: Vector2, unit: Dictionary, player_faction: int, selected: bool = false, hovered: bool = false, time: float = 0.0, scale: float = 1.0, show_bars: bool = true, stealthed: bool = false) -> void:
	var faction := int(unit.faction)
	var team_col := C_PLAYER if faction == player_faction else C_ENEMY
	var is_boss := bool(unit.get("is_boss", false))
	var s := scale
	if is_boss:
		s *= 1.22
	var pulse := 0.5 + 0.5 * sin(time * 2.4)
	var ring_c := center + Vector2(0, 21.0 * s)
	_unit_shadow(canvas, center, s, 26.0 if not is_boss else 33.0)
	_team_ring(canvas, ring_c, team_col, selected, hovered, pulse, 24.0 if not is_boss else 30.0)
	if is_boss:
		Art.ring(canvas, ring_c, 35.0 * s, Color(C_PARCHMENT, 0.22 + pulse * 0.1), 1.2)
	var o := center + Vector2(0, -3.0 * s)
	match str(unit.art):
		"engineer":
			_h_engineer(canvas, o, s, time)
		"guard":
			_h_guard(canvas, o, s, time)
		"rifleman":
			_h_rifleman(canvas, o, s, time)
		"mortar":
			_h_mortar(canvas, o, s, time)
		"steam":
			_h_steam(canvas, o, s, time)
		"scout":
			_h_scout(canvas, o, s, time)
		"mgunner":
			_h_mgunner(canvas, o, s, time)
		"grenadier":
			_h_grenadier(canvas, o, s, time)
		"sniper":
			_h_sniper(canvas, o, s, time)
		"tank":
			_h_tank(canvas, o, s, time)
		"hound":
			_h_hound(canvas, o, s, time)
		"medic":
			_h_medic_drone(canvas, o, s, time)
		"tactical_drone":
			_h_tactical_drone(canvas, o, s, time)
		"electronic_bird":
			_h_electronic_bird(canvas, o, s, time)
		"emp_trooper":
			_h_emp_trooper(canvas, o, s, time)
		"firebug":
			_h_firebug(canvas, o, s, time)
		"teapot":
			_h_teapot(canvas, o, s, time)
		"black_fox":
			_h_black_fox(canvas, o, s, time)
		"titan":
			_h_titan(canvas, o, s, time)
		"lorekeeper":
			_e_lorekeeper(canvas, o, s, time)
		"dancer":
			_e_dancer(canvas, o, s, time)
		"ranger":
			_e_ranger(canvas, o, s, time)
		"mage":
			_e_mage(canvas, o, s, time)
		"ent":
			_e_ent(canvas, o, s, time)
		"necromancer":
			_e_necromancer(canvas, o, s, time)
		"skeleton":
			_e_skeleton(canvas, o, s, time)
		"chaos_mage":
			_e_chaos_mage(canvas, o, s, time)
		"astral_marksman":
			_e_astral_marksman(canvas, o, s, time)
		"thunder_mage":
			_e_thunder_mage(canvas, o, s, time)
		"moonsteel_guard":
			_e_moonsteel_guard(canvas, o, s, time)
		"astral_rider":
			_e_astral_rider(canvas, o, s, time)
		"astral_colossus":
			_e_astral_colossus(canvas, o, s, time)
		_:
			Art.circle(canvas, o, 15.0 * s, C_STEEL)
	if stealthed:
		# 静止隐身的电子鸟：玩家视野中用淡青色隐匿光环与注记标示。
		Art.ellipse(canvas, o + Vector2(0, 2) * s, 30.0 * s, 35.0 * s, Color(0.08, 0.23, 0.24, 0.26), 0.0)
		Art.ring(canvas, center + Vector2(0, 24.0 * s), 30.0 * s, Color("#8ee6dd", 0.38 + 0.12 * sin(time * 2.4)), 1.2 * s)
		for i in 3:
			var a := time * 0.8 + float(i) * 2.1
			Art.circle(canvas, center + Vector2(cos(a) * 26.0, -8.0 + sin(a) * 17.0) * s, 1.3 * s, Color("#b7f4ee", 0.4))
		_label(canvas, "隐匿", center + Vector2(0, -62.0 * s), 12, Color("#bfe9e6"))
	if is_boss:
		Art.draw_icon(canvas, "crown", o + Vector2(0, -50.0) * s, 22.0 * s, Color("#b9a67c"))
	if bool(unit.get("guard", false)):
		Art.draw_icon(canvas, "shield", center + Vector2(-27.0 * s, -27.0 * s), 17.0 * s, Color("#91aaa2"))
	if show_bars:
		# 旧铁框血条
		var bar_w := 50.0 * s
		var bar_h := 4.2 * s
		var bar_pos := Vector2(center.x - bar_w * 0.5, center.y + 37.5 * s)
		Art.rrect(canvas, bar_pos + Vector2(bar_w * 0.5, bar_h * 0.5), bar_w + 4.0, bar_h + 4.0, 1.0, Color(0.035, 0.04, 0.032, 0.88), Color(0.38, 0.35, 0.28, 0.75), 1.0)
		var ratio: float = clampf(float(unit.hp) / float(unit.max_hp), 0.0, 1.0)
		var hp_col := Color("#8d9c78") if faction == player_faction else Color("#a45f51")
		if ratio <= 0.5:
			hp_col = Color("#a58f5e") if faction == player_faction else Color("#a0714f")
		if ratio <= 0.25:
			hp_col = Color("#9d5d4d")
		if ratio > 0.0:
			var fw: float = max(2.0, (bar_w - 2.0) * ratio)
			Art.rrect(canvas, bar_pos + Vector2(1.0 + fw * 0.5, bar_h * 0.5 + 1.0), fw, bar_h - 1.0, 0.6, hp_col)
		if faction == player_faction:
			for i in 2:
				var p := center + Vector2(-5.0 * s + float(i) * 10.0 * s, 48.5 * s)
				Art.circle(canvas, p, 2.7 * s, Color(C_BRASS_HI) if int(unit.ap) > i else Color(0.13, 0.15, 0.12, 0.9))
		if is_boss:
			_label(canvas, str(unit.name), center + Vector2(0, 58.0 * s), 15, Color("#d9c7a3"))
		# 军衔徽记：老兵 / 王牌
		var rank := int(unit.get("rank", 0))
		if rank > 0:
			var rank_col := Color("#f2d28f") if rank >= 2 else Color("#b9b29a")
			for i in rank:
				var rp := center + Vector2(-bar_w * 0.5 + 4.0 + float(i) * 8.0, 35.5 * s)
				Art.line(canvas, rp + Vector2(-3.5, 1.6) * s, rp + Vector2(0, -2.0) * s, Color(0.06, 0.05, 0.04, 0.88), 3.2 * s)
				Art.line(canvas, rp + Vector2(0, -2.0) * s, rp + Vector2(3.5, 1.6) * s, Color(0.06, 0.05, 0.04, 0.88), 3.2 * s)
				Art.line(canvas, rp + Vector2(-3.5, 1.6) * s, rp + Vector2(0, -2.0) * s, rank_col, 1.9 * s)
				Art.line(canvas, rp + Vector2(0, -2.0) * s, rp + Vector2(3.5, 1.6) * s, rank_col, 1.9 * s)

static func _label(canvas: CanvasItem, text: String, center: Vector2, fsize: int, color: Color) -> void:
	var f := Ui.font("semibold")
	var w := 260.0
	canvas.draw_string(f, center + Vector2(-w * 0.5 + 1.0, fsize * 0.35 + 1.0), text, HORIZONTAL_ALIGNMENT_CENTER, w, fsize, Color(0, 0, 0, 0.8))
	canvas.draw_string(f, center + Vector2(-w * 0.5, fsize * 0.35), text, HORIZONTAL_ALIGNMENT_CENTER, w, fsize, color)

static func _arm(canvas: CanvasItem, shoulder: Vector2, hand: Vector2, s: float, col: Color, width: float = 5.0) -> void:
	Art.line(canvas, shoulder, hand, Color(0.05, 0.06, 0.05, 0.7), (width + 1.6) * s)
	Art.line(canvas, shoulder, hand, col, width * s)
	Art.circle(canvas, hand, (width * 0.55) * s, col.lightened(0.08))
	# 肘甲、护臂高光与腕环：让小人也有可读的装甲层次。
	var dir := (hand - shoulder).normalized()
	var perp := Vector2(-dir.y, dir.x)
	var elbow := shoulder.lerp(hand, 0.56)
	Art.circle(canvas, elbow, width * 0.39 * s, col.darkened(0.12))
	Art.ellipse(canvas, elbow, width * 0.27 * s, width * 0.36 * s, Color(C_STEEL_HI, 0.26), atan2(dir.y, dir.x) + PI * 0.5)
	Art.line(canvas, shoulder.lerp(hand, 0.16) - perp * width * 0.23 * s, shoulder.lerp(hand, 0.80) - perp * width * 0.23 * s, Color(C_STEEL_HI, 0.22), 0.9 * s)
	Art.line(canvas, hand - dir * width * 0.86 * s - perp * width * 0.40 * s, hand - dir * width * 0.86 * s + perp * width * 0.40 * s, Color(C_BRASS, 0.34), 1.1 * s)

static func _armor_grad(canvas: CanvasItem, pts: Array, hi: Color, lo: Color) -> void:
	# 上亮下暗的装甲薄涂；用于车体、头盔和大型护板。
	if pts.size() < 3:
		return
	var min_y := INF
	var max_y := -INF
	for p in pts:
		var v := p as Vector2
		min_y = minf(min_y, v.y)
		max_y = maxf(max_y, v.y)
	var span := maxf(max_y - min_y, 1.0)
	var cols: Array = []
	for p in pts:
		var v2 := p as Vector2
		cols.append(hi.lerp(lo, clampf((v2.y - min_y) / span, 0.0, 1.0)))
	Art.poly_gradient(canvas, pts, cols)

static func _unit_rim(canvas: CanvasItem, pts: Array, color: Color, width: float, s: float, glow: float = 0.0) -> void:
	# 单位轮廓上的一道亮边，模拟冷青色或暖黄的环境反射光。
	if glow > 0.0:
		Art.polyline(canvas, pts, Color(color, color.a * 0.24), (width + glow) * s)
	Art.polyline(canvas, pts, color, width * s)

static func _h_legs(canvas: CanvasItem, o: Vector2, s: float, spread: float = 7.0, w: float = 4.6) -> void:
	for sx in [-1.0, 1.0]:
		var hip: Vector2 = o + Vector2(sx * spread, 10.0) * s
		var knee: Vector2 = o + Vector2(sx * (spread + 1.0), 18.0) * s
		var foot: Vector2 = o + Vector2(sx * (spread + 1.8), 27.0) * s
		Art.line(canvas, hip, knee, Color(C_STEEL_LO, 0.95), w * s)
		Art.line(canvas, knee, foot, Color(C_STEEL_LO, 0.95), (w - 0.6) * s)
		Art.line(canvas, hip + Vector2(0, -1) * s, knee, Color(C_STEEL_HI, 0.28), 1.5 * s)
		Art.rrect(canvas, foot + Vector2(sx * 2.2, 0.2) * s, 12.0 * s, 4.6 * s, 1.2 * s, Color(C_IRON, 0.95))
		# 腿甲：大腿束带、护膝与胫甲高光，靴面加黄铜扣。
		Art.line(canvas, hip.lerp(knee, 0.52) - Vector2(w * 0.55, 0) * s, hip.lerp(knee, 0.52) + Vector2(w * 0.55, 0) * s, Color(C_LEATHER, 0.65), 1.2 * s)
		Art.ellipse(canvas, knee, w * 0.54 * s, .62 * w * s, Color(C_STEEL_LO, 0.94), sx * 0.20)
		Art.ellipse(canvas, knee + Vector2(-0.6 * sx, -0.7) * s, w * 0.34 * s, w * 0.22 * s, Color(C_STEEL_HI, 0.27), sx * 0.20)
		Art.line(canvas, knee.lerp(foot, 0.16) + Vector2(-0.8 * sx, 0) * s, knee.lerp(foot, 0.86), Color(C_STEEL_HI, 0.24), 1.0 * s)
		Art.line(canvas, foot + Vector2(sx * 1.0, -1.1) * s, foot + Vector2(sx * 7.0, -1.1) * s, Color(C_STEEL_HI, 0.28), 0.9 * s)
		Art.circle(canvas, foot + Vector2(sx * 6.0, 1.0) * s, 0.95 * s, Color(C_BRASS, 0.45))

static func _h_helmet(canvas: CanvasItem, head: Vector2, s: float, lamp: bool = false, visor_col: Color = C_LENS, brim: bool = true) -> void:
	# 颈部与阴影，使头盔不再像卡通圆脸
	Art.rrect(canvas, head + Vector2(0, 6.2) * s, 5.2 * s, 7.0 * s, 1.2 * s, Color(C_STEEL_LO, 0.95))
	Art.circle(canvas, head + Vector2(0, 0.5) * s, 5.8 * s, Color(0.12, 0.13, 0.11, 0.96))
	# 钢盔：压低盔沿，突出下颌轮廓
	Art.ellipse(canvas, head + Vector2(0, -2.4) * s, 7.1 * s, 5.6 * s, Color(C_STEEL, 0.98), 0.0)
	Art.ellipse(canvas, head + Vector2(-1.4, -4.0) * s, 3.6 * s, 1.8 * s, Color(C_STEEL_HI, 0.32), -0.2)
	Art.line(canvas, head + Vector2(-7.2, 0.2) * s, head + Vector2(7.0, 0.2) * s, Color(C_IRON, 0.86), 1.4 * s)
	Art.poly(canvas, [head + Vector2(-5.6, -0.2) * s, head + Vector2(5.6, -0.2) * s, head + Vector2(4.4, 4.8) * s, head + Vector2(0, 6.4) * s, head + Vector2(-4.4, 4.8) * s], Color(0.16, 0.17, 0.145, 0.97))
	# 只留一道窄窄的面罩阴影，不画明亮的大眼睛
	Art.line(canvas, head + Vector2(-4.2, 1.6) * s, head + Vector2(4.2, 1.6) * s, Color(0.035, 0.04, 0.032, 0.95), 2.0 * s)
	Art.line(canvas, head + Vector2(-2.8, 3.4) * s, head + Vector2(2.0, 3.8) * s, Color(visor_col, 0.22), 0.9 * s)
	# 盔体接缝、护颚板、铆钉与面罩冷光。
	Art.line(canvas, head + Vector2(0, -7.1) * s, head + Vector2(0, -3.4) * s, Color(C_STEEL_HI, 0.24), 0.9 * s)
	Art.arc(canvas, head + Vector2(-0.6, -2.7) * s, 5.8 * s, -2.35, -0.8, Color(C_STEEL_HI, 0.32), 1.0 * s)
	Art.poly(canvas, [head + Vector2(-3.8, 4.6) * s, head + Vector2(3.2, 4.6) * s, head + Vector2(2.1, 7.1) * s, head + Vector2(-2.2, 7.1) * s], Color(C_STEEL_LO, 0.72))
	Art.circle(canvas, head + Vector2(-6.1, 1.8) * s, 0.9 * s, Color(C_BRASS, 0.48))
	Art.circle(canvas, head + Vector2(6.1, 1.8) * s, 0.9 * s, Color(C_BRASS, 0.38))
	Art.line(canvas, head + Vector2(-3.0, 2.8) * s, head + Vector2(2.0, 3.0) * s, Color(0.82, 1.0, 0.92, 0.16), 0.8 * s)
	if lamp:
		Art.circle(canvas, head + Vector2(4.8, -2.4) * s, 1.9 * s, Color(C_IRON, 0.95))
		Art.circle(canvas, head + Vector2(5.0, -2.4) * s, 1.0 * s, Color(C_LENS, 0.65))
		Art.circle(canvas, head + Vector2(4.7, -2.6) * s, 0.4 * s, Color(1.0, 0.94, 0.76, 0.7))

static func _h_engineer(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	_h_legs(canvas, o, s, 7.0, 4.8)
	# 工具背包
	Art.rrect(canvas, o + Vector2(-14, -1) * s, 13.0 * s, 23.0 * s, 2.0 * s, Color(C_CLOTH, 0.95), Color(0.06, 0.07, 0.055, 0.8), 1.2 * s)
	Art.rrect(canvas, o + Vector2(-16, -9) * s, 7.0 * s, 9.0 * s, 1.8 * s, Color(C_BRASS, 0.8))
	Art.line(canvas, o + Vector2(-15, -12) * s, o + Vector2(-9, -23) * s, Color(C_BRASS_HI, 0.75), 2.2 * s)
	Art.line(canvas, o + Vector2(-11.5, -14) * s, o + Vector2(-15.5, -18) * s, Color(C_BRASS_HI, 0.65), 1.6 * s)
	# 躯干
	Art.rrect(canvas, o + Vector2(0, 3) * s, 23.0 * s, 27.0 * s, 4.0 * s, Color(C_STEEL_LO, 0.96), Color(0.05, 0.06, 0.05, 0.8), 1.5 * s)
	Art.rrect(canvas, o + Vector2(1, 1) * s, 16.0 * s, 15.0 * s, 2.5 * s, Color(C_BRASS, 0.9), Color(C_BRASS_HI, 0.35), 1.0 * s)
	for px in [-4.0, 5.0]:
		Art.circle(canvas, o + Vector2(px, -3) * s, 1.0 * s, Color(C_IRON, 0.8))
	Art.line(canvas, o + Vector2(-6, 8) * s, o + Vector2(7, 8) * s, Color(C_LEATHER, 0.9), 2.0 * s)
	# 肩臂
	Art.poly(canvas, [o + Vector2(-15, -6) * s, o + Vector2(-21, -2) * s, o + Vector2(-19, 6) * s, o + Vector2(-12, 4) * s], Color(C_STEEL, 0.9))
	_arm(canvas, o + Vector2(-14, -2) * s, o + Vector2(-19, 10) * s, s, Color(C_STEEL, 0.95), 4.4)
	_arm(canvas, o + Vector2(12, -2) * s, o + Vector2(18, 9) * s, s, Color(C_STEEL, 0.95), 4.4)
	# 扳手
	Art.line(canvas, o + Vector2(17, 10) * s, o + Vector2(26, -6) * s, Color(C_STEEL_HI, 0.9), 2.8 * s)
	Art.arc(canvas, o + Vector2(27.5, -9) * s, 4.3 * s, 0.4, 2.4, Color(C_STEEL_HI, 0.92), 2.6 * s)
	# 头
	_h_helmet(canvas, o + Vector2(0, -20) * s, s, true, C_LENS)
	# 工兵专属：工具袋、焊枪、背包线缆、护肩铆钉与黄铜边光。
	Art.rrect(canvas, o + Vector2(-10, 5) * s, 5.0 * s, 6.5 * s, 1.3 * s, Color(C_LEATHER, 0.94), Color(C_BRASS, 0.35), 0.8 * s)
	Art.circle(canvas, o + Vector2(-10, 3) * s, 0.95 * s, Color(C_BRASS_HI, 0.65))
	Art.polyline(canvas, [o + Vector2(8, 5) * s, o + Vector2(13, 11) * s, o + Vector2(18, 8) * s], Color(C_TECH_HI, 0.45), 1.5 * s)
	Art.rrect(canvas, o + Vector2(18, 8) * s, 4.0 * s, 2.4 * s, 0.7 * s, Color(C_IRON, 0.95))
	Art.circle(canvas, o + Vector2(20.2, 8) * s, 1.5 * s, Color(C_GLOW, 0.35 + 0.2 * sin(time * 3.0)))
	Art.polyline(canvas, [o + Vector2(-13, -9) * s, o + Vector2(-7, -4) * s, o + Vector2(-10, 2) * s], Color(C_TECH_LO, 0.88), 1.5 * s)
	Art.polyline(canvas, [o + Vector2(-12, -9) * s, o + Vector2(-6, -4) * s, o + Vector2(-9, 2) * s], Color(C_TECH_HI, 0.22), 0.8 * s)
	Art.poly(canvas, [o + Vector2(-15, -7) * s, o + Vector2(-22, -4) * s, o + Vector2(-20, 5) * s, o + Vector2(-13, 3) * s], Color(C_TECH_LO, 0.9))
	Art.line(canvas, o + Vector2(-15, -7) * s, o + Vector2(-22, -4) * s, Color(C_STEEL_HI, 0.35), 1.1 * s)
	for i in 2:
		Art.rrect(canvas, o + Vector2(2 + i * 7.0, 8) * s, 5.2 * s, 4.4 * s, 1.2 * s, Color(C_STEEL_LO, 0.92), Color(C_BRASS, 0.32), 0.7 * s)
	Art.circle(canvas, o + Vector2(-4, -1) * s, 1.2 * s, Color(C_AMBER, 0.5 + 0.2 * sin(time * 2.0)))
	_unit_rim(canvas, [o + Vector2(-18, -6) * s, o + Vector2(-22, -1) * s, o + Vector2(-20, 6) * s], Color(1.0, 0.83, 0.52, 0.32), 1.2, s, 2.0)
	_unit_rim(canvas, [o + Vector2(-5, -27) * s, o + Vector2(-1, -31) * s, o + Vector2(4, -28) * s], Color(1.0, 0.83, 0.52, 0.35), 1.2, s, 2.0)

static func _h_guard(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	_h_legs(canvas, o, s, 9.0, 5.6)
	# 躯干
	Art.rrect(canvas, o + Vector2(0, 3) * s, 29.0 * s, 30.0 * s, 4.5 * s, Color(C_STEEL_LO, 0.97), Color(0.05, 0.06, 0.05, 0.85), 1.6 * s)
	Art.rrect(canvas, o + Vector2(3, 1) * s, 20.0 * s, 19.0 * s, 3.0 * s, Color(C_STEEL, 0.9), Color(C_BRASS, 0.4), 1.0 * s)
	Art.line(canvas, o + Vector2(-4, -5) * s, o + Vector2(8, 7) * s, Color(C_BRASS_HI, 0.25), 1.6 * s)
	# 肩甲
	for sx in [-1.0, 1.0]:
		Art.poly(canvas, [o + Vector2(sx * 12.0, -8.0) * s, o + Vector2(sx * 24.0, -5.0) * s, o + Vector2(sx * 25.0, 6.0) * s, o + Vector2(sx * 13.0, 4.0) * s], Color(C_STEEL, 0.95))
		Art.line(canvas, o + Vector2(sx * 14.0, -7.0) * s, o + Vector2(sx * 23.0, -4.0) * s, Color(C_STEEL_HI, 0.45), 1.5 * s)
		Art.circle(canvas, o + Vector2(sx * 21.0, -1.0) * s, 1.3 * s, Color(C_BRASS_HI, 0.7))
	# 右臂与短锤
	_arm(canvas, o + Vector2(16, -1) * s, o + Vector2(22, 10) * s, s, Color(C_STEEL, 0.95), 4.8)
	Art.line(canvas, o + Vector2(22, 12) * s, o + Vector2(31, -18) * s, Color(C_WOOD, 0.95), 3.2 * s)
	Art.rrect(canvas, o + Vector2(31.5, -21) * s, 15.0 * s, 10.0 * s, 1.6 * s, Color(C_STEEL, 0.95), Color(C_STEEL_HI, 0.4), 1.0 * s)
	# 头
	_h_helmet(canvas, o + Vector2(0, -22) * s, s, false, C_LENS)
	Art.line(canvas, o + Vector2(0, -29) * s, o + Vector2(0, -35) * s, Color(C_BRASS, 0.8), 2.2 * s)
	# 塔盾（旧化木面与铁边）
	var sc := o + Vector2(-17, 7) * s
	var shp := Art.shield_shape(sc, 25.0 * s, 40.0 * s)
	Art.poly(canvas, shp, Color("#4c4030"))
	for i in 3:
		Art.line(canvas, sc + Vector2(-9 + i * 8.0, -16) * s, sc + Vector2(-9 + i * 8.0, 17) * s, Color(C_WOOD_HI, 0.35), 1.4 * s)
	Art.polyline(canvas, shp, Color(C_STEEL, 0.95), 2.2 * s, true)
	Art.poly(canvas, Art.shield_shape(sc, 16.0 * s, 26.0 * s), Color(C_STEEL_LO, 0.55))
	Art.circle(canvas, sc + Vector2(0, -2) * s, 6.2 * s, Color(C_BRASS, 0.9))
	Art.circle(canvas, sc + Vector2(0, -2) * s, 2.4 * s, Color(C_IRON, 0.9))
	for corner in [Vector2(-8, -14), Vector2(8, -14), Vector2(-7, 12), Vector2(7, 12)]:
		Art.circle(canvas, sc + (corner as Vector2) * s, 1.2 * s, Color(C_BRASS_HI, 0.7))

static func _h_rifleman(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 长外套下摆
	Art.poly(canvas, [o + Vector2(-10, 7) * s, o + Vector2(-4, 9) * s, o + Vector2(-7, 28) * s, o + Vector2(-17, 26) * s], Color(C_CLOTH, 0.85))
	Art.poly(canvas, [o + Vector2(5, 8) * s, o + Vector2(11, 7) * s, o + Vector2(15, 26) * s, o + Vector2(7, 27) * s], Color(C_CLOTH, 0.75))
	_h_legs(canvas, o, s, 6.5, 4.3)
	# 躯干与胸挂
	Art.rrect(canvas, o + Vector2(0, 3) * s, 21.0 * s, 27.0 * s, 3.5 * s, Color(C_STEEL_LO, 0.96), Color(0.05, 0.06, 0.05, 0.8), 1.4 * s)
	Art.rrect(canvas, o + Vector2(0, 0) * s, 15.0 * s, 14.0 * s, 2.5 * s, Color(C_CLOTH, 0.92), Color(C_BRASS, 0.3), 1.0 * s)
	Art.line(canvas, o + Vector2(-5, 8) * s, o + Vector2(7, 7) * s, Color(C_LEATHER, 0.95), 2.0 * s)
	Art.poly(canvas, [o + Vector2(-10, -6) * s, o + Vector2(-17, -3) * s, o + Vector2(-15, 6) * s, o + Vector2(-9, 4) * s], Color(C_STEEL, 0.9))
	# 背包
	Art.rrect(canvas, o + Vector2(-12, 1) * s, 9.0 * s, 16.0 * s, 1.8 * s, Color(C_LEATHER, 0.9))
	# 长铳：斜持
	var butt := o + Vector2(-22, 12) * s
	var muzzle := o + Vector2(31, -16) * s
	Art.line(canvas, butt, muzzle, Color(C_IRON, 0.95), 5.0 * s)
	Art.line(canvas, butt.lerp(muzzle, 0.22), muzzle, Color(C_STEEL_HI, 0.85), 2.1 * s)
	Art.poly(canvas, [butt + Vector2(-6, 1) * s, butt + Vector2(4, -4) * s, butt + Vector2(11, 3) * s, butt + Vector2(2, 8) * s], Color(C_WOOD, 0.95))
	# 瞄准镜
	Art.rrect(canvas, o + Vector2(3, -4) * s, 10.0 * s, 3.2 * s, 1.0 * s, Color(C_IRON, 0.95))
	# 手臂
	_arm(canvas, o + Vector2(-10, -2) * s, o + Vector2(-4, 6) * s, s, Color(C_STEEL, 0.92), 4.0)
	_arm(canvas, o + Vector2(10, -2) * s, o + Vector2(12, 5) * s, s, Color(C_STEEL, 0.92), 4.0)
	# 头
	_h_helmet(canvas, o + Vector2(0, -20) * s, s, false, C_LENS)

static func _h_mortar(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 履带底盘
	Art.rrect(canvas, o + Vector2(0, 22) * s, 48.0 * s, 15.0 * s, 4.0 * s, Color(C_IRON, 0.95), Color(0.035, 0.04, 0.035, 0.9), 1.6 * s)
	for wx in [-16.0, 0.0, 16.0]:
		Art.circle(canvas, o + Vector2(wx, 22) * s, 5.6 * s, Color(C_STEEL_LO, 0.95))
		Art.circle(canvas, o + Vector2(wx, 22) * s, 2.4 * s, Color(C_BRASS, 0.75))
	Art.line(canvas, o + Vector2(-22, 15.5) * s, o + Vector2(22, 15.5) * s, Color(C_STEEL, 0.6), 1.4 * s)
	# 弹药箱
	Art.rrect(canvas, o + Vector2(-18, 4) * s, 13.0 * s, 17.0 * s, 1.8 * s, Color(C_WOOD, 0.9), Color(C_BRASS, 0.25), 1.0 * s)
	for i in 2:
		Art.rrect(canvas, o + Vector2(-20 + i * 6.0, -8) * s, 4.2 * s, 10.0 * s, 1.2 * s, Color(C_BRASS, 0.85))
	# 炮座与护盾
	Art.poly(canvas, [o + Vector2(-15, 13) * s, o + Vector2(-10, -7) * s, o + Vector2(10, -9) * s, o + Vector2(16, 13) * s], Color(C_STEEL_LO, 0.96))
	Art.polyline(canvas, [o + Vector2(-13, 12) * s, o + Vector2(-8, -6) * s, o + Vector2(9, -8) * s, o + Vector2(14, 12) * s], Color(C_STEEL_HI, 0.3), 1.4 * s, true)
	Art.line(canvas, o + Vector2(-8, 9) * s, o + Vector2(8, 9) * s, Color(C_LEATHER, 0.7), 2.0 * s)
	# 炮管
	var base := o + Vector2(1, -6) * s
	var muzzle := o + Vector2(27, -37) * s
	Art.line(canvas, base, muzzle, Color(C_IRON, 0.95), 13.0 * s)
	Art.line(canvas, base, muzzle, Color(C_STEEL_LO, 0.96), 9.4 * s)
	Art.line(canvas, base.lerp(muzzle, 0.2), base.lerp(muzzle, 0.9), Color(C_STEEL_HI, 0.35), 3.0 * s)
	Art.circle(canvas, base, 8.2 * s, Color(C_STEEL_LO, 0.95))
	Art.circle(canvas, base, 4.6 * s, Color(C_BRASS, 0.65))
	Art.circle(canvas, muzzle, 7.6 * s, Color(C_IRON, 0.97))
	Art.ring(canvas, muzzle, 7.6 * s, Color(C_STEEL, 0.85), 1.8 * s)
	Art.circle(canvas, muzzle, 4.2 * s, Color(0.025, 0.03, 0.028, 0.95))
	# 炮手小头盔
	_h_helmet(canvas, o + Vector2(-8, -18) * s, s * 0.85, false, C_STEEL_HI)

static func _h_steam(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 重装机甲：粗壮机械腿
	for sx in [-1.0, 1.0]:
		Art.line(canvas, o + Vector2(sx * 9.0, 9.0) * s, o + Vector2(sx * 11.0, 18.0) * s, Color(C_STEEL_LO, 0.96), 7.0 * s)
		Art.line(canvas, o + Vector2(sx * 11.0, 18.0) * s, o + Vector2(sx * 11.0, 28.0) * s, Color(C_STEEL_LO, 0.96), 7.8 * s)
		Art.line(canvas, o + Vector2(sx * 10.2, 16.0) * s, o + Vector2(sx * 10.2, 27.0) * s, Color(C_STEEL_HI, 0.24), 1.6 * s)
		Art.rrect(canvas, o + Vector2(sx * 13.0, 29.0) * s, 14.0 * s, 4.6 * s, 1.2 * s, Color(C_IRON, 0.96))
		Art.circle(canvas, o + Vector2(sx * 11.0, 18.0) * s, 4.4 * s, Color(C_STEEL, 0.85))
	# 锅炉背包与烟囱
	Art.rrect(canvas, o + Vector2(-14, -5) * s, 14.0 * s, 27.0 * s, 3.5 * s, Color(C_STEEL_LO, 0.95), Color(0.04, 0.05, 0.045, 0.85), 1.4 * s)
	Art.line(canvas, o + Vector2(-17, -16) * s, o + Vector2(-20, -30) * s, Color(C_IRON, 0.95), 3.6 * s)
	for k in 2:
		var t := fposmod(time * 0.10 + float(k) * 0.5, 1.0)
		Art.circle(canvas, o + Vector2(-20.0 - t * 4.0, -32.0 - t * 16.0) * s, (3.0 + t * 4.0) * s, Color(0.55, 0.56, 0.5, 0.10 + 0.10 * (1.0 - t)))
	# 躯干与锅炉
	Art.rrect(canvas, o + Vector2(1, 3) * s, 33.0 * s, 33.0 * s, 5.0 * s, Color(C_STEEL_LO, 0.97), Color(0.04, 0.05, 0.045, 0.9), 1.8 * s)
	Art.rrect(canvas, o + Vector2(2, 1) * s, 23.0 * s, 22.0 * s, 3.5 * s, Color(C_STEEL, 0.9), Color(C_BRASS, 0.35), 1.1 * s)
	var glow := Color(C_FIRE, 0.70 + 0.14 * sin(time * 2.5))
	Art.circle(canvas, o + Vector2(2, 2) * s, 8.0 * s, Color(C_IRON, 0.95))
	Art.circle(canvas, o + Vector2(2, 2) * s, 5.6 * s, glow)
	Art.circle(canvas, o + Vector2(0.8, 0.8) * s, 2.2 * s, Color("#d99a61", 0.8))
	for px in [-7.0, 8.0]:
		Art.circle(canvas, o + Vector2(px, 9.0) * s, 1.2 * s, Color(C_BRASS_HI, 0.55))
	# 肩甲
	for sx in [-1.0, 1.0]:
		Art.poly(canvas, [o + Vector2(sx * 14.0, -8.0) * s, o + Vector2(sx * 27.0, -6.0) * s, o + Vector2(sx * 29.0, 7.0) * s, o + Vector2(sx * 16.0, 7.0) * s], Color(C_STEEL, 0.97))
		Art.line(canvas, o + Vector2(sx * 17.0, -8.0) * s, o + Vector2(sx * 26.0, -5.0) * s, Color(C_STEEL_HI, 0.45), 1.6 * s)
		Art.poly(canvas, [o + Vector2(sx * 22.0, -10.0) * s, o + Vector2(sx * 29.0, -19.0) * s, o + Vector2(sx * 18.0, -11.0) * s], Color(C_BRASS, 0.85))
		Art.circle(canvas, o + Vector2(sx * 20.0, 1.0) * s, 1.6 * s, Color(C_BRASS_HI, 0.65))
	# 左臂
	_arm(canvas, o + Vector2(-18, 0) * s, o + Vector2(-25, 14) * s, s, Color(C_STEEL_LO, 0.96), 6.2)
	Art.rrect(canvas, o + Vector2(-26, 18) * s, 11.0 * s, 9.0 * s, 2.0 * s, Color(C_STEEL, 0.92), Color(0.04, 0.05, 0.045, 0.8), 1.0 * s)
	# 头部驾驶舱
	Art.rrect(canvas, o + Vector2(1, -24) * s, 15.0 * s, 13.0 * s, 3.0 * s, Color(C_STEEL_LO, 0.97), Color(0.04, 0.05, 0.045, 0.9), 1.5 * s)
	Art.ellipse(canvas, o + Vector2(1, -25) * s, 8.2 * s, 5.6 * s, Color(C_STEEL, 0.95))
	Art.line(canvas, o + Vector2(-5.2, -24.5) * s, o + Vector2(7.2, -24.5) * s, Color(C_IRON, 0.9), 1.8 * s)
	Art.ellipse(canvas, o + Vector2(3.4, -24.3) * s, 2.2 * s, 1.2 * s, Color(C_LENS, 0.85))
	Art.poly(canvas, [o + Vector2(-2, -30) * s, o + Vector2(2, -41) * s, o + Vector2(6, -30) * s], Color(C_CLOTH, 0.85))
	# 右臂与战锤
	_arm(canvas, o + Vector2(20, 1) * s, o + Vector2(25, 10) * s, s, Color(C_STEEL_LO, 0.96), 6.0)
	Art.line(canvas, o + Vector2(25, 26) * s, o + Vector2(25, -24) * s, Color(C_WOOD, 0.95), 3.6 * s)
	Art.line(canvas, o + Vector2(23.8, 26) * s, o + Vector2(23.8, -24) * s, Color(C_WOOD_HI, 0.35), 1.2 * s)
	Art.rrect(canvas, o + Vector2(25, -30) * s, 24.0 * s, 15.0 * s, 2.0 * s, Color(C_STEEL, 0.96), Color(0.04, 0.05, 0.045, 0.9), 1.5 * s)
	Art.rrect(canvas, o + Vector2(25, -30) * s, 8.0 * s, 17.0 * s, 1.2 * s, Color(C_BRASS, 0.8))
	Art.circle(canvas, o + Vector2(25, 10) * s, 3.2 * s, Color(C_STEEL_HI, 0.8))

static func _e_robe(canvas: CanvasItem, o: Vector2, s: float, main: Color, dark: Color, trim: Color) -> void:
	Art.poly(canvas, [o + Vector2(-10, -7) * s, o + Vector2(10, -7) * s, o + Vector2(19, 29) * s, o + Vector2(-20, 29) * s, o + Vector2(-16, 18) * s], Color(dark, 0.96))
	Art.poly(canvas, [o + Vector2(-7, -7) * s, o + Vector2(8, -7) * s, o + Vector2(12, 29) * s, o + Vector2(-11, 29) * s], Color(main, 0.96))
	Art.poly(canvas, [o + Vector2(-7, -7) * s, o + Vector2(-1, -5) * s, o + Vector2(-3, 29) * s, o + Vector2(-11, 29) * s], Color(dark.lightened(0.06), 0.6))
	Art.line(canvas, o + Vector2(0, -6) * s, o + Vector2(1, 29) * s, Color(trim, 0.55), 1.2 * s)
	Art.line(canvas, o + Vector2(-9, 8) * s, o + Vector2(10, 8) * s, Color(trim, 0.6), 1.8 * s)
	# 叠加深浅层次、肩部披肩、布褶、下摆叶纹与胸针。
	_armor_grad(canvas, [o + Vector2(-7, -7) * s, o + Vector2(8, -7) * s, o + Vector2(12, 29) * s, o + Vector2(-11, 29) * s], Color(1.0, 0.93, 0.76, 0.13), Color(0.01, 0.04, 0.03, 0.35))
	Art.poly(canvas, [o + Vector2(-13, -6) * s, o + Vector2(-5, -9) * s, o + Vector2(2, -6) * s, o + Vector2(10, -8) * s, o + Vector2(15, -1) * s, o + Vector2(7, 2) * s, o + Vector2(-10, 1) * s], Color(dark.lightened(0.08), 0.88))
	Art.polyline(canvas, [o + Vector2(-13, -6) * s, o + Vector2(-5, -9) * s, o + Vector2(2, -6) * s, o + Vector2(10, -8) * s, o + Vector2(15, -1) * s], Color(trim, 0.38), 1.1 * s)
	for i in 3:
		Art.polyline(canvas, [o + Vector2(-5.0 + float(i) * 4.6, 0.0 + float(i) * 3.0) * s, o + Vector2(-2.0 + float(i) * 4.0, 10.0 + float(i) * 4.0) * s, o + Vector2(0.0 + float(i) * 4.0, 22.0 + float(i) * 2.5) * s], Color(dark.lightened(0.16), 0.36), 0.9 * s)
	for i in 4:
		var lx := -9.0 + float(i) * 6.0
		Art.ellipse(canvas, o + Vector2(lx, 24.0 + float(i % 2) * 1.5) * s, 2.2 * s, 0.9 * s, Color(trim, 0.34), 0.7 if i % 2 == 0 else -0.7)
	Art.circle(canvas, o + Vector2(0, -4.5) * s, 2.2 * s, Color(C_BRASS, 0.8))
	Art.circle(canvas, o + Vector2(-0.6, -5.0) * s, 0.9 * s, Color(main.lightened(0.25), 0.7))
	_unit_rim(canvas, [o + Vector2(-8, 12) * s, o + Vector2(-11, 23) * s, o + Vector2(-13, 28) * s], Color(0.9, 1.0, 0.86, 0.24), 1.0, s, 1.6)

static func _e_face(canvas: CanvasItem, head: Vector2, s: float) -> void:
	# 更小的头部、更长的耳廓与面阴影，让精灵看起来修长而非 Q 版
	Art.ellipse(canvas, head + Vector2(0, 1.2) * s, 5.2 * s, 4.4 * s, Color(0.1, 0.11, 0.09, 0.55))
	Art.circle(canvas, head, 5.7 * s, Color(C_SKIN, 0.95))
	Art.poly(canvas, [head + Vector2(-5.2, -0.8) * s, head + Vector2(-10.4, -4.4) * s, head + Vector2(-4.8, -3.8) * s], Color(C_SKIN, 0.9))
	Art.poly(canvas, [head + Vector2(5.2, -0.8) * s, head + Vector2(10.4, -4.4) * s, head + Vector2(4.8, -3.8) * s], Color(C_SKIN, 0.9))
	# 脸颊切面、额角亮面与鬓发投影
	Art.poly(canvas, [head + Vector2(1.6, -4.2) * s, head + Vector2(5.0, -1.2) * s, head + Vector2(4.3, 3.0) * s, head + Vector2(1.2, 4.9) * s, head + Vector2(1.8, 0.5) * s], Color(0.1, 0.085, 0.07, 0.34))
	Art.ellipse(canvas, head + Vector2(-2.4, -2.6) * s, 3.3 * s, 1.7 * s, Color(1.0, 0.92, 0.74, 0.14), -0.2)
	Art.ellipse(canvas, head + Vector2(-3.1, 2.6) * s, 2.1 * s, 1.1 * s, Color(0.9, 0.55, 0.45, 0.14), 0.0)
	Art.line(canvas, head + Vector2(-3.6, -0.8) * s, head + Vector2(-1.9, -0.5) * s, Color(0.06, 0.065, 0.055, 0.85), 0.9 * s)
	Art.line(canvas, head + Vector2(1.9, -0.5) * s, head + Vector2(3.6, -0.8) * s, Color(0.06, 0.065, 0.055, 0.85), 0.9 * s)
	Art.circle(canvas, head + Vector2(-2.2, -0.6) * s, 0.35 * s, Color(1.0, 1.0, 0.92, 0.8))
	Art.circle(canvas, head + Vector2(2.4, -0.6) * s, 0.35 * s, Color(1.0, 1.0, 0.92, 0.8))
	Art.line(canvas, head + Vector2(-1.4, 2.4) * s, head + Vector2(1.4, 2.4) * s, Color(0.2, 0.15, 0.12, 0.6), 0.7 * s)
	Art.polyline(canvas, [head + Vector2(-3.6, -1.9) * s, head + Vector2(-0.6, -2.3) * s, head + Vector2(0.6, -2.3) * s, head + Vector2(3.6, -1.9) * s], Color(C_HAIR.darkened(0.28), 0.72), 0.8 * s)
	Art.line(canvas, head + Vector2(0.4, 0.4) * s, head + Vector2(0.1, 2.2) * s, Color(0.3, 0.2, 0.15, 0.32), 0.7 * s)
	# 金叶耳坠与发际冷光
	Art.ellipse(canvas, head + Vector2(-9.8, -4.2) * s, 1.5 * s, 0.7 * s, Color(C_BRASS_HI, 0.46), -0.45)
	Art.ellipse(canvas, head + Vector2(9.8, -4.2) * s, 1.5 * s, 0.7 * s, Color(C_BRASS_HI, 0.34), 0.45)
	Art.arc(canvas, head + Vector2(0, -1.4) * s, 5.2 * s, -2.35, -0.9, Color(C_HAIR, 0.36), 1.3 * s)
	# 侧发与阴影
	Art.poly(canvas, [head + Vector2(-5.8, -1.2) * s, head + Vector2(-4.2, 3.4) * s, head + Vector2(-7.0, 2.6) * s], Color(C_HAIR.darkened(0.2), 0.8))
	Art.poly(canvas, [head + Vector2(5.8, -1.2) * s, head + Vector2(4.5, 3.1) * s, head + Vector2(6.9, 2.4) * s], Color(C_HAIR.darkened(0.28), 0.65))

static func _e_lorekeeper(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 法杖
	var top := o + Vector2(22, -26) * s + Vector2(0, sin(time * 1.2) * 1.2) * s
	Art.line(canvas, o + Vector2(19, 28) * s, top, Color(C_WOOD, 0.96), 2.8 * s)
	Art.line(canvas, o + Vector2(18.4, 28) * s, top + Vector2(-0.4, 0), Color(C_WOOD_HI, 0.35), 1.0 * s)
	Art.arc(canvas, top + Vector2(0, -8) * s, 6.6 * s, -2.8, 0.6, Color(C_BRASS, 0.8), 1.8 * s)
	Art.circle(canvas, top + Vector2(0, -8) * s, 3.8 * s + sin(time * 1.5) * 0.3, Color(C_MAGIC, 0.55))
	Art.circle(canvas, top + Vector2(0, -8) * s, 1.8 * s, Color(0.84, 0.88, 0.75, 0.85))
	Art.ellipse(canvas, top + Vector2(4.8, -14) * s, 4.2 * s, 1.8 * s, Color(C_MAGIC, 0.45), 0.7)
	# 长袍
	_e_robe(canvas, o, s, Color("#344436"), Color("#1d281e"), Color("#9a8a68"))
	# 手臂
	_arm(canvas, o + Vector2(-9, -2) * s, o + Vector2(-17, 9) * s, s, Color("#2d3b2c", 0.95), 3.8)
	_arm(canvas, o + Vector2(9, -2) * s, o + Vector2(18, -5) * s, s, Color("#2d3b2c", 0.95), 3.8)
	# 头与鹿角叶冠
	_e_face(canvas, o + Vector2(0, -19) * s, s)
	Art.poly(canvas, [o + Vector2(-7, -21) * s, o + Vector2(0, -31) * s, o + Vector2(8, -21) * s, o + Vector2(4, -18) * s, o + Vector2(-4, -18) * s], Color("#2c3a2c", 0.95))
	for sx in [-1.0, 1.0]:
		Art.line(canvas, o + Vector2(sx * 5.6, -25) * s, o + Vector2(sx * 11.0, -35) * s, Color(C_BARK, 0.9), 1.8 * s)
		Art.line(canvas, o + Vector2(sx * 9.0, -30) * s, o + Vector2(sx * 14.5, -32) * s, Color(C_BARK, 0.85), 1.5 * s)
		Art.ellipse(canvas, o + Vector2(sx * 12.0, -36.5) * s, 3.2 * s, 1.6 * s, Color(C_MAGIC, 0.65), sx * 0.6)
	# 月辉祭司：鹿角金环、披肩滚边、悬浮符文与权杖星尘。
	for sx in [-1.0, 1.0]:
		Art.arc(canvas, o + Vector2(sx * 8.4, -29.5) * s, 4.0 * s, -2.3, -0.3, Color(C_BRASS, 0.42), 1.4 * s)
		Art.circle(canvas, o + Vector2(sx * 11.6, -34.2) * s, 1.4 * s, Color(C_GLOW, 0.55))
	for i in 2:
		Art.arc(canvas, top + Vector2(0, -8) * s, 10.0 + float(i) * 3.0, -2.4, 0.1, Color(C_MAGIC, 0.16 + float(i) * 0.04), 0.9 * s)
	for i in 4:
		var ang := time * 0.24 + float(i) * 1.57
		Art.circle(canvas, top + Vector2(cos(ang) * 11.5, -8.0 + sin(ang) * 5.0) * s, 1.2 * s, Color("#d8ffe9", 0.38))
	Art.polyline(canvas, [o + Vector2(-9, 8) * s, o + Vector2(0, 12) * s, o + Vector2(10, 8) * s], Color(C_BRASS_HI, 0.52), 1.4 * s)
	Art.circle(canvas, o + Vector2(0, -4.5) * s, 2.0 * s, Color(C_MAGIC, 0.42 + 0.14 * sin(time * 1.6)))
	_unit_rim(canvas, [o + Vector2(-8, -32) * s, o + Vector2(-2, -39) * s, o + Vector2(8, -34) * s], Color(0.62, 1.0, 0.82, 0.30), 1.1, s, 2.0)
	_unit_rim(canvas, [o + Vector2(-12, 7) * s, o + Vector2(-15, 24) * s], Color(0.86, 0.78, 0.4, 0.22), 1.0, s)

static func _e_dancer(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 褪色月弧
	Art.arc(canvas, o + Vector2(0, -4) * s, 26.0 * s, -2.4, 0.9, Color(0.68, 0.65, 0.72, 0.30), 2.8 * s)
	# 披风
	Art.poly(canvas, [o + Vector2(-8, -5) * s, o + Vector2(-22, 23) * s, o + Vector2(-2, 19) * s, o + Vector2(3, 1) * s], Color("#263229", 0.92))
	Art.poly(canvas, [o + Vector2(10, -2) * s, o + Vector2(21, 21) * s, o + Vector2(6, 19) * s], Color("#202b24", 0.9))
	# 腿
	Art.line(canvas, o + Vector2(-4, 14) * s, o + Vector2(-9, 30) * s, Color("#252b25", 0.95), 4.4 * s)
	Art.line(canvas, o + Vector2(5, 14) * s, o + Vector2(11, 29) * s, Color("#252b25", 0.95), 4.4 * s)
	Art.rrect(canvas, o + Vector2(-10, 31) * s, 8.0 * s, 3.8 * s, 1.0 * s, Color(C_STEEL, 0.85))
	Art.rrect(canvas, o + Vector2(12, 30) * s, 8.0 * s, 3.8 * s, 1.0 * s, Color(C_STEEL, 0.85))
	# 身躯
	Art.rrect(canvas, o + Vector2(0, 1) * s, 18.0 * s, 26.0 * s, 3.5 * s, Color("#29362e", 0.95), Color(0.04, 0.05, 0.04, 0.8), 1.2 * s)
	Art.rrect(canvas, o + Vector2(0, -1) * s, 13.0 * s, 12.0 * s, 2.2 * s, Color(C_LEATHER, 0.9))
	Art.line(canvas, o + Vector2(-6, 9) * s, o + Vector2(6, 9) * s, Color(C_BRASS, 0.65), 1.8 * s)
	# 双臂与双刃
	var hl := o + Vector2(-24, -10) * s
	var hr := o + Vector2(25, -16) * s
	_arm(canvas, o + Vector2(-7, -3) * s, hl, s, Color("#2c392f", 0.95), 3.8)
	_arm(canvas, o + Vector2(7, -3) * s, hr, s, Color("#2c392f", 0.95), 3.8)
	Art.arc(canvas, hl + Vector2(-7, 3) * s, 14.0 * s, -2.25, -0.45, Color(C_SILVER_HI, 0.9), 2.6 * s)
	Art.arc(canvas, hl + Vector2(-9.5, 1.5) * s, 16.5 * s, -2.1, -0.85, Color(C_SILVER, 0.35), 1.2 * s)
	Art.arc(canvas, hr + Vector2(7, 0) * s, 15.0 * s, PI + 0.45, PI + 2.25, Color(C_SILVER_HI, 0.9), 2.6 * s)
	Art.arc(canvas, hr + Vector2(9.5, 2) * s, 17.0 * s, PI + 0.85, PI + 2.1, Color(C_SILVER, 0.35), 1.2 * s)
	# 头与浅发
	_e_face(canvas, o + Vector2(0, -19) * s, s)
	Art.poly(canvas, [o + Vector2(-7, -20) * s, o + Vector2(0, -29) * s, o + Vector2(8, -21) * s, o + Vector2(4, -16) * s, o + Vector2(-1, -24) * s, o + Vector2(-4, -16) * s], Color(C_HAIR, 0.92))
	Art.poly(canvas, [o + Vector2(3, -26) * s, o + Vector2(13, -19) * s, o + Vector2(8, -10) * s, o + Vector2(7, -19) * s], Color(C_HAIR, 0.82))
	Art.arc(canvas, o + Vector2(2, -24) * s, 8.5 * s, -2.2, -0.6, Color(C_SILVER, 0.65), 1.4 * s)
	# 月刃舞者：刃缘寒光、飘带、腰间月饰与旋转残影。
	Art.arc(canvas, o + Vector2(-33, -13) * s, 16.5 * s, -2.0, -0.75, Color(C_SILVER_HI, 0.55), 1.2 * s)
	Art.arc(canvas, o + Vector2(33, -16) * s, 17.0 * s, PI + 0.75, PI + 2.0, Color(C_SILVER_HI, 0.55), 1.2 * s)
	Art.polyline(canvas, [o + Vector2(-5, 11) * s, o + Vector2(-22, 19) * s, o + Vector2(-29, 28) * s], Color(C_SILVER, 0.34), 2.4 * s)
	Art.polyline(canvas, [o + Vector2(10, 19) * s, o + Vector2(23, 24) * s, o + Vector2(28, 31) * s], Color(C_SILVER, 0.28), 1.8 * s)
	Art.circle(canvas, o + Vector2(0, 9) * s, 2.6 * s, Color(C_SILVER, 0.55))
	Art.arc(canvas, o + Vector2(0, -4) * s, 26.0 * s, -1.9, -0.7, Color(C_SILVER_HI, 0.35), 1.1 * s)
	Art.polyline(canvas, [o + Vector2(-2, -26) * s, o + Vector2(8, -23) * s, o + Vector2(12, -15) * s], Color(C_HAIR, 0.38), 1.4 * s)
	Art.polyline(canvas, [o + Vector2(-8, 11) * s, o + Vector2(-14, 21) * s, o + Vector2(-13, 29) * s], Color(C_SILVER_HI, 0.24), 1.3 * s)
	_unit_rim(canvas, [o + Vector2(-8, -23) * s, o + Vector2(-1, -28) * s, o + Vector2(8, -22) * s], Color(0.92, 0.84, 0.98, 0.35), 1.1, s, 2.0)
	_unit_rim(canvas, [o + Vector2(10, 1) * s, o + Vector2(18, 16) * s, o + Vector2(18, 26) * s], Color(0.72, 1.0, 0.88, 0.22), 1.0, s)

static func _e_ranger(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 箭袋
	Art.rrect(canvas, o + Vector2(-15, -5) * s, 8.0 * s, 22.0 * s, 2.2 * s, Color(C_LEATHER, 0.95), Color(0.04, 0.05, 0.04, 0.8), 1.1 * s)
	for i in 3:
		Art.line(canvas, o + Vector2(-18 + i * 2.6, -16) * s, o + Vector2(-17 + i * 3.4, -24) * s, Color(C_WOOD, 0.9), 1.6 * s)
		Art.ellipse(canvas, o + Vector2(-17 + i * 3.4, -25) * s, 2.0 * s, 2.8 * s, Color(C_CLOAK_HI, 0.8))
	# 斗篷
	Art.poly(canvas, [o + Vector2(-9, -7) * s, o + Vector2(9, -7) * s, o + Vector2(16, 28) * s, o + Vector2(-18, 28) * s], Color("#2c392b", 0.95))
	Art.poly(canvas, [o + Vector2(-7, -6) * s, o + Vector2(2, -6) * s, o + Vector2(4, 26) * s, o + Vector2(-4, 26) * s], Color("#3c4a35", 0.85))
	Art.line(canvas, o + Vector2(-9, 9) * s, o + Vector2(12, 9) * s, Color(C_BRASS, 0.5), 1.8 * s)
	# 长弓
	var bow_pts: Array = []
	for i in 13:
		var t := float(i) / 12.0
		var y := lerpf(-28.0, 28.0, t)
		var x := 16.0 + sin(t * PI) * 15.0
		bow_pts.append(o + Vector2(x, y) * s)
	Art.polyline(canvas, bow_pts, Color(C_WOOD, 0.96), 2.8 * s)
	Art.polyline(canvas, bow_pts, Color(C_WOOD_HI, 0.35), 1.0 * s)
	Art.line(canvas, o + Vector2(16, -28) * s, o + Vector2(16, 28) * s, Color(0.76, 0.74, 0.66, 0.55), 1.0 * s)
	Art.line(canvas, o + Vector2(-4, -2) * s, o + Vector2(31, -2) * s, Color(C_SILVER_HI, 0.85), 1.8 * s)
	Art.poly(canvas, [o + Vector2(35, -2) * s, o + Vector2(29, -5.4) * s, o + Vector2(29, 1.4) * s], Color(C_SILVER_HI, 0.9))
	# 手臂
	_arm(canvas, o + Vector2(-8, -2) * s, o + Vector2(-2, 2) * s, s, Color("#3a4835", 0.95), 3.8)
	_arm(canvas, o + Vector2(8, -2) * s, o + Vector2(20, -4) * s, s, Color("#3a4835", 0.95), 3.8)
	# 兜帽
	Art.circle(canvas, o + Vector2(0, -20) * s, 7.0 * s, Color(C_SKIN, 0.92))
	Art.poly(canvas, [o + Vector2(-9, -19) * s, o + Vector2(0, -33) * s, o + Vector2(10, -19) * s, o + Vector2(7, -8) * s, o + Vector2(-7, -8) * s], Color("#2f4030", 0.95))
	Art.poly(canvas, [o + Vector2(-6, -20) * s, o + Vector2(0, -29) * s, o + Vector2(7, -20) * s, o + Vector2(3, -16) * s, o + Vector2(-3, -16) * s], Color("#1a281d", 0.98))
	Art.circle(canvas, o + Vector2(-2.4, -19) * s, 1.0 * s, Color(C_MAGIC, 0.8))
	Art.circle(canvas, o + Vector2(2.4, -19) * s, 1.0 * s, Color(C_MAGIC, 0.8))
	# 巡林手：兜帽边缘、披风叶纹、箭羽与弓弦冷光。
	Art.polyline(canvas, [o + Vector2(-8, -19) * s, o + Vector2(0, -32) * s, o + Vector2(10, -19) * s], Color(C_CLOAK_HI, 0.45), 1.2 * s)
	Art.polyline(canvas, [o + Vector2(-8, -19) * s, o + Vector2(-7, -8) * s, o + Vector2(16, 25) * s], Color(0.62, 0.85, 0.64, 0.26), 1.1 * s)
	for i in 4:
		var ly := 2.0 + float(i) * 6.0
		Art.poly(canvas, [o + Vector2(-11, ly) * s, o + Vector2(-7, ly - 2) * s, o + Vector2(-5, ly + 2) * s, o + Vector2(-9, ly + 4) * s], Color(C_MOSS, 0.42))
	for i in 2:
		Art.ellipse(canvas, o + Vector2(-17.4 + float(i) * 3.4, -20.0) * s, 2.4 * s, 3.4 * s, Color(C_CLOAK_HI, 0.58), -0.3)
	Art.line(canvas, o + Vector2(16, -28) * s, o + Vector2(16, 28) * s, Color(C_MAGIC, 0.20), 0.8 * s)
	Art.circle(canvas, o + Vector2(36, -2) * s, 1.6 * s, Color(C_MAGIC, 0.35 + 0.18 * sin(time * 2.2)))
	Art.poly(canvas, [o + Vector2(-17, 21) * s, o + Vector2(-4, 25) * s, o + Vector2(4, 22) * s, o + Vector2(-7, 15) * s], Color("#2a3a2c", 0.60))
	_unit_rim(canvas, [o + Vector2(-7, -20) * s, o + Vector2(0, -33) * s, o + Vector2(10, -20) * s], Color(0.66, 1.0, 0.78, 0.30), 1.1, s, 2.0)
	_unit_rim(canvas, [o + Vector2(-7, 5) * s, o + Vector2(-15, 22) * s], Color(0.66, 0.95, 0.74, 0.20), 1.0, s)

static func _e_mage(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 法杖
	var top := o + Vector2(-22, -27) * s + Vector2(0, sin(time * 1.2) * 1.4) * s
	Art.line(canvas, o + Vector2(-18, 28) * s, top, Color("#463f39", 0.96), 2.8 * s)
	Art.line(canvas, o + Vector2(-18.6, 28) * s, top + Vector2(-0.4, 0), Color(C_SILVER, 0.35), 1.0 * s)
	Art.arc(canvas, top + Vector2(0, -8) * s, 7.0 * s, time * 0.5, time * 0.5 + 4.2, Color(0.58, 0.55, 0.62, 0.65), 1.6 * s)
	Art.poly(canvas, Art.star(top + Vector2(0, -8) * s, 7.6 * s + sin(time * 1.6) * 0.4, 3.0 * s, 4, 0.0), Color(C_MAGIC2, 0.8))
	Art.circle(canvas, top + Vector2(0, -8) * s, 2.2 * s, Color(0.8, 0.78, 0.82, 0.85))
	# 长袍
	_e_robe(canvas, o, s, Color("#3a3843"), Color("#23222c"), Color("#9a8f99"))
	# 手臂
	_arm(canvas, o + Vector2(-9, -2) * s, o + Vector2(-16, -6) * s, s, Color("#32313b", 0.95), 3.8)
	_arm(canvas, o + Vector2(9, -2) * s, o + Vector2(18, 8) * s, s, Color("#32313b", 0.95), 3.8)
	# 头与尖帽
	_e_face(canvas, o + Vector2(0, -19) * s, s)
	Art.poly(canvas, [o + Vector2(-10, -21) * s, o + Vector2(-2, -36) * s, o + Vector2(2, -44) * s, o + Vector2(7, -33) * s, o + Vector2(11, -21) * s], Color("#302e3b", 0.96))
	Art.poly(canvas, [o + Vector2(-10, -21) * s, o + Vector2(11, -21) * s, o + Vector2(7, -17) * s, o + Vector2(-8, -17) * s], Color("#262630", 0.95))
	Art.poly(canvas, [o + Vector2(-7, -22) * s, o + Vector2(-5, -12) * s, o + Vector2(-2, -22) * s], Color(C_HAIR, 0.8))
	Art.poly(canvas, [o + Vector2(7, -22) * s, o + Vector2(5, -12) * s, o + Vector2(2, -22) * s], Color(C_HAIR, 0.8))
	Art.arc(canvas, o + Vector2(0, -31) * s, 6.5 * s, -2.5, 0.6, Color(C_SILVER_HI, 0.6), 1.5 * s)
	for i in 2:
		var sp := o + Vector2(-16 + i * 31.0, -16 + i * 7.0) * s
		Art.circle(canvas, sp + Vector2(sin(time * 1.3 + i * 2.0) * 2.6, cos(time * 1.1 + i) * 2.6) * s, 1.6 * s, Color(C_MAGIC2, 0.55))
	# 星火法师：星纹、帽饰、法杖光晕与漂浮星尘。
	for i in 3:
		var ang := time * 0.26 + float(i) * 2.09
		Art.circle(canvas, top + Vector2(cos(ang) * 10.5, -8.0 + sin(ang) * 5.5) * s, 1.3 * s, Color(C_MAGIC2, 0.42))
	for i in 3:
		Art.poly(canvas, Art.star(o + Vector2(-5.0 + float(i) * 7.0, 14.0 + float(i % 2) * 5.0) * s, 2.2 * s, 0.8 * s, 4, 0.4), Color(C_MAGIC2, 0.35))
	Art.arc(canvas, top + Vector2(0, -8) * s, 11.0 * s, time * 0.4, time * 0.4 + 2.0, Color(C_MAGIC2, 0.32), 1.0 * s)
	Art.polyline(canvas, [o + Vector2(-10, -21) * s, o + Vector2(11, -21) * s], Color(C_SILVER, 0.4), 1.4 * s)
	Art.circle(canvas, o + Vector2(0, -31) * s, 2.0 * s, Color(C_MAGIC, 0.42 + 0.15 * sin(time * 1.6)))
	Art.polyline(canvas, [o + Vector2(-2, -6) * s, o + Vector2(1, 29) * s], Color(C_SILVER, 0.30), 1.0 * s)
	_unit_rim(canvas, [o + Vector2(-2, -36) * s, o + Vector2(2, -44) * s, o + Vector2(8, -33) * s], Color(C_MAGIC2, 0.36), 1.1, s, 2.2)
	_unit_rim(canvas, [o + Vector2(-12, 10) * s, o + Vector2(-15, 22) * s], Color(0.98, 0.86, 0.92, 0.20), 1.0, s)

static func _e_ent(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	Art.ellipse(canvas, o + Vector2(2, 29) * s, 30.0 * s, 9.0 * s, Color(0, 0, 0, 0.28))
	for i in 4:
		var sx := -1.0 if i % 2 == 0 else 1.0
		var rx := sx * (17.0 + float(i / 2) * 9.0)
		Art.line(canvas, o + Vector2(sx * 7.0, 24.0) * s, o + Vector2(rx, 30.0) * s, Color(C_BARK_LO, 0.95), 4.4 * s)
	# 树干
	Art.poly(canvas, [o + Vector2(-14, -10) * s, o + Vector2(14, -10) * s, o + Vector2(19, 27) * s, o + Vector2(-19, 27) * s], Color(C_BARK, 0.98))
	Art.poly(canvas, [o + Vector2(-14, -10) * s, o + Vector2(-4, -10) * s, o + Vector2(-6, 27) * s, o + Vector2(-19, 27) * s], Color(C_BARK_LO, 0.85))
	Art.line(canvas, o + Vector2(6, -7) * s, o + Vector2(9, 24) * s, Color(C_WOOD_HI, 0.35), 1.7 * s)
	Art.line(canvas, o + Vector2(12, 2) * s, o + Vector2(13, 20) * s, Color(C_WOOD_HI, 0.25), 1.3 * s)
	Art.line(canvas, o + Vector2(-8, 4) * s, o + Vector2(-11, 22) * s, Color(C_WOOD_HI, 0.22), 1.4 * s)
	# 灵光树纹
	Art.circle(canvas, o + Vector2(0, 7) * s, 6.2 * s, Color("#1f291f", 0.95))
	Art.poly(canvas, Art.star(o + Vector2(0, 7) * s, 4.0 * s, 1.8 * s, 4), Color(C_MAGIC, 0.62 + 0.1 * sin(time * 1.8)))
	# 眼睛与面部
	for sx in [-1.0, 1.0]:
		Art.ellipse(canvas, o + Vector2(sx * 5.8, -3.0) * s, 2.5 * s, 1.7 * s, Color(C_LENS, 0.8))
		Art.circle(canvas, o + Vector2(sx * 5.4, -3.0) * s, 0.8 * s, Color(0.06, 0.07, 0.055, 0.95))
	Art.line(canvas, o + Vector2(-3.4, 1.2) * s, o + Vector2(3.6, 1.2) * s, Color("#1f1812", 0.9), 1.6 * s)
	# 枝臂
	for sx in [-1.0, 1.0]:
		var shoulder := o + Vector2(sx * 12.0, -3.0) * s
		var elbow := o + Vector2(sx * 27.0, -16.0) * s
		var hand := o + Vector2(sx * 35.0, -28.0) * s
		Art.line(canvas, shoulder, elbow, Color(C_BARK, 0.96), 5.8 * s)
		Art.line(canvas, elbow, hand, Color(C_BARK, 0.96), 4.4 * s)
		Art.line(canvas, elbow, elbow + Vector2(sx * 10.0, 5.0) * s, Color(C_BARK, 0.9), 3.2 * s)
		Art.line(canvas, elbow, elbow + Vector2(sx * 3.0, -8.0) * s, Color(C_BARK, 0.9), 3.0 * s)
	# 树冠：不规则暗绿团块
	var canopy := [Vector2(-24, -27), Vector2(22, -31), Vector2(-2, -40), Vector2(-9, -24), Vector2(12, -22), Vector2(-33, -37), Vector2(34, -41), Vector2(0, -52)]
	for i in canopy.size():
		var cp: Vector2 = o + (canopy[i] as Vector2) * s
		var rx := (12.0 if i < 5 else 9.0) * s
		Art.ellipse(canvas, cp, rx * 1.1, rx * 0.82, Color("#243126", 0.92), float(i) * 0.4)
		Art.ellipse(canvas, cp + Vector2(-rx * 0.25, -rx * 0.24), rx * 0.62, rx * 0.42, Color("#3c4c36", 0.72), float(i) * 0.4 - 0.2)
		Art.ellipse(canvas, cp + Vector2(-rx * 0.42, -rx * 0.42), rx * 0.2, rx * 0.12, Color("#7a8663", 0.35), 0.2)
	for i in 2:
		Art.circle(canvas, o + Vector2(8 + i * 10.0, -38 - i * 5.0) * s, 1.2 * s, Color(C_LENS, 0.55 + 0.2 * sin(time * 1.5 + i)))
	# 森灵巨像：树冠亮叶、树皮裂纹、发光树液与小花。
	for i in 6:
		var cq: Vector2 = o + (canopy[i] as Vector2) * s
		var rx3 := (10.0 if i < 5 else 7.5) * s
		Art.ellipse(canvas, cq + Vector2(-rx3 * 0.28, -rx3 * 0.34), rx3 * 0.56, rx3 * 0.24, Color(0.42, 0.56, 0.35, 0.34), float(i) * 0.4 - 0.2)
		Art.circle(canvas, cq + Vector2(-rx3 * 0.36, -rx3 * 0.42), 0.9 * s, Color(0.78, 0.82, 0.48, 0.38))
	Art.polyline(canvas, [o + Vector2(-8, 10) * s, o + Vector2(-2, 15) * s, o + Vector2(5, 12) * s, o + Vector2(10, 21) * s], Color(C_MAGIC, 0.34 + 0.1 * sin(time * 1.8)), 1.2 * s)
	Art.polyline(canvas, [o + Vector2(-11, 2) * s, o + Vector2(-6, 7) * s, o + Vector2(-9, 18) * s], Color(C_BARK_LO, 0.70), 1.1 * s)
	Art.polyline(canvas, [o + Vector2(9, 0) * s, o + Vector2(12, 10) * s, o + Vector2(13, 19) * s], Color(C_BARK_LO, 0.65), 1.1 * s)
	for sx in [-1.0, 1.0]:
		Art.circle(canvas, o + Vector2(sx * 5.8, -3.0) * s, 4.0 * s, Color(C_LENS, 0.10))
	for i in 4:
		Art.circle(canvas, o + Vector2(-14.0 + float(i) * 8.6, 24.0 + float(i % 2) * 2.0) * s, 1.5 * s, Color(0.84, 0.82, 0.5, 0.55))
	_unit_rim(canvas, [o + Vector2(-26, -30) * s, o + Vector2(-8, -43) * s, o + Vector2(14, -42) * s], Color(0.8, 0.96, 0.65, 0.28), 1.2, s, 2.2)
	_unit_rim(canvas, [o + Vector2(-18, 6) * s, o + Vector2(-19, 23) * s], Color(0.62, 0.9, 0.66, 0.20), 1.0, s)

# ---------------------------------------------------------------------------
# 人类远征军：近未来部队
# ---------------------------------------------------------------------------

static func _tech_helmet(canvas: CanvasItem, head: Vector2, s: float, visor: Color = C_GLOW, antenna: bool = false, crest: bool = false) -> void:
	Art.rrect(canvas, head + Vector2(0, 5.6) * s, 5.2 * s, 6.6 * s, 1.2 * s, Color(C_TECH_LO, 0.96))
	Art.circle(canvas, head, 5.4 * s, Color("#3a4444", 0.97))
	Art.ellipse(canvas, head + Vector2(0, -2.0) * s, 6.1 * s, 4.4 * s, Color(C_TECH, 0.98), 0.0)
	Art.ellipse(canvas, head + Vector2(-1.5, -3.6) * s, 3.1 * s, 1.5 * s, Color(C_TECH_HI, 0.38), -0.2)
	# 全息面罩：一条窄的冷青反光
	Art.rrect(canvas, head + Vector2(0.8, 0.6) * s, 7.2 * s, 3.0 * s, 1.2 * s, Color(0.045, 0.065, 0.06, 0.97))
	Art.rrect(canvas, head + Vector2(0.6, 0.0) * s, 5.6 * s, 1.0 * s, 0.5 * s, Color(visor, 0.68))
	Art.line(canvas, head + Vector2(-4.4, 2.6) * s, head + Vector2(4.2, 2.6) * s, Color(C_TECH_HI, 0.35), 0.9 * s)
	Art.ellipse(canvas, head + Vector2(5.2, -2.2) * s, 1.5 * s, 2.4 * s, Color(C_TECH_LO, 0.95), 0.2)
	# 更立体的盔壳：顶脊、颊甲、通讯模块与面罩切面反光。
	Art.line(canvas, head + Vector2(0, -6.1) * s, head + Vector2(0, -3.0) * s, Color(C_TECH_HI, 0.24), 0.9 * s)
	Art.poly(canvas, [head + Vector2(-5.5, -0.6) * s, head + Vector2(-5.0, 3.4) * s, head + Vector2(-2.8, 4.9) * s, head + Vector2(-2.2, 2.0) * s], Color(C_TECH_LO, 0.82))
	Art.poly(canvas, [head + Vector2(5.5, -0.6) * s, head + Vector2(4.8, 3.4) * s, head + Vector2(2.8, 4.8) * s, head + Vector2(2.4, 2.0) * s], Color(C_TECH_LO, 0.76))
	Art.poly(canvas, [head + Vector2(-3.7, 0.25) * s, head + Vector2(2.7, 0.05) * s, head + Vector2(2.3, 1.35) * s, head + Vector2(-2.0, 1.4) * s], Color(0.58, 0.95, 0.9, 0.11))
	Art.circle(canvas, head + Vector2(-5.7, 2.0) * s, 1.2 * s, Color(C_TECH_LO, 0.95))
	Art.circle(canvas, head + Vector2(-5.7, 2.0) * s, 0.52 * s, Color(C_GLOW, 0.5))
	Art.rrect(canvas, head + Vector2(-5.8, 4.3) * s, 3.2 * s, 2.0 * s, 0.8 * s, Color(C_TECH_HI, 0.20))
	if antenna:
		Art.line(canvas, head + Vector2(-4.8, -2.6) * s, head + Vector2(-7.2, -11.0) * s, Color(C_TECH_HI, 0.8), 1.0 * s)
		Art.circle(canvas, head + Vector2(-7.3, -11.4) * s, 1.2 * s, Color(C_GLOW, 0.6 + 0.25 * sin(head.x * 0.2)))
	if crest:
		Art.poly(canvas, [head + Vector2(-3.6, -5.6) * s, head + Vector2(0, -8.8) * s, head + Vector2(3.8, -5.6) * s, head + Vector2(1.4, -4.8) * s, head + Vector2(-1.4, -4.8) * s], Color(C_TECH, 0.95))

static func _tech_torso(canvas: CanvasItem, o: Vector2, s: float, bulk: float = 1.0) -> void:
	var b := bulk
	Art.poly(canvas, [o + Vector2(-10, -7) * s, o + Vector2(10, -7) * s, o + Vector2(13 * b, 2) * s, o + Vector2(9 * b, 15) * s, o + Vector2(-9 * b, 15) * s, o + Vector2(-13 * b, 2) * s], Color(C_TECH, 0.98))
	Art.poly(canvas, [o + Vector2(-10, -7) * s, o + Vector2(-4, -8) * s, o + Vector2(-5, 10) * s, o + Vector2(-9 * b, 15) * s, o + Vector2(-13 * b, 2) * s], Color(C_TECH_LO, 0.75))
	Art.poly(canvas, [o + Vector2(4, -7) * s, o + Vector2(10, -7) * s, o + Vector2(13 * b, 2) * s, o + Vector2(9 * b, 15) * s, o + Vector2(4, 14) * s], Color(C_TECH_HI, 0.22))
	Art.line(canvas, o + Vector2(-8, -4) * s, o + Vector2(8, -4) * s, Color(0.04, 0.055, 0.05, 0.8), 1.4 * s)
	Art.line(canvas, o + Vector2(-8, 7) * s, o + Vector2(8, 7) * s, Color(0.04, 0.055, 0.05, 0.7), 1.2 * s)
	Art.rrect(canvas, o + Vector2(-5, 1.0) * s, 6.4 * s, 3.6 * s, 1.0 * s, Color(C_AMBER, 0.55), Color(0.05, 0.06, 0.05, 0.6), 0.8 * s)
	Art.rrect(canvas, o + Vector2(5, 1.5) * s, 4.0 * s, 2.6 * s, 0.6 * s, Color(C_TECH_LO, 0.95))
	# 领甲、肩带、胸侧格栅、铆钉与腰侧附件。
	Art.poly(canvas, [o + Vector2(-8, -7) * s, o + Vector2(-3.2, -6.2) * s, o + Vector2(2.4, -3.0) * s, o + Vector2(-3.2, -1.0) * s, o + Vector2(-9, -2.5) * s], Color(C_TECH_LO, 0.90))
	Art.polyline(canvas, [o + Vector2(-8, -6) * s, o + Vector2(-2, -2) * s, o + Vector2(7, -6.2) * s], Color(C_TECH_HI, 0.30), 1.1 * s)
	Art.polyline(canvas, [o + Vector2(-8.5, -1.5) * s, o + Vector2(-12 * b, 2) * s, o + Vector2(-8.5 * b, 10) * s], Color(C_LEATHER, 0.88), 1.9 * s)
	Art.polyline(canvas, [o + Vector2(8.5, -1.5) * s, o + Vector2(12 * b, 2) * s, o + Vector2(8.5 * b, 10) * s], Color(C_LEATHER, 0.72), 1.9 * s)
	Art.polyline(canvas, [o + Vector2(-9.5, -5) * s, o + Vector2(-11.5 * b, 1.5) * s], Color(C_TECH_HI, 0.30), 1.0 * s)
	Art.polyline(canvas, [o + Vector2(9.5, -5) * s, o + Vector2(11.5 * b, 1.5) * s], Color(C_TECH_HI, 0.16), 1.0 * s)
	for i in 3:
		Art.line(canvas, o + Vector2(1.0, 5.0 + float(i) * 1.7) * s, o + Vector2(5.0, 5.0 + float(i) * 1.7) * s, Color(0.04, 0.06, 0.05, 0.68), 1.0 * s)
	for p in [Vector2(-10.0, -4.0), Vector2(10.0, -4.0), Vector2(-7.0, 12.0), Vector2(7.0, 12.0)]:
		var bp: Vector2 = o + (p as Vector2) * s
		Art.circle(canvas, bp, 0.95 * s, Color(C_BRASS, 0.55))
		Art.circle(canvas, bp + Vector2(-0.25, -0.3) * s, 0.35 * s, Color(1.0, 0.93, 0.77, 0.38))
	Art.rrect(canvas, o + Vector2(8.0 * b, 11.0) * s, 5.0 * s, 6.0 * s, 1.4 * s, Color(C_TECH_LO, 0.95), Color(C_TECH_HI, 0.25), 0.8 * s)
	Art.circle(canvas, o + Vector2(8.0 * b, 9.0) * s, 0.85 * s, Color(C_AMBER, 0.55))
	Art.line(canvas, o + Vector2(8.5, 13.0) * s, o + Vector2(8.5, 15.6) * s, Color(C_BRASS, 0.45), 1.6 * s)

static func _tech_pack(canvas: CanvasItem, o: Vector2, s: float, w: float = 15.0, h: float = 20.0) -> void:
	Art.rrect(canvas, o + Vector2(-13, 3) * s, w * s, h * s, 2.4 * s, Color(C_TECH_LO, 0.97), Color(0.05, 0.065, 0.06, 0.85), 1.2 * s)
	Art.rrect(canvas, o + Vector2(-13, -1) * s, w * 0.72 * s, h * 0.2 * s, 1.0 * s, Color(C_TECH, 0.92))
	Art.line(canvas, o + Vector2(-13, 8) * s, o + Vector2(-4, 8) * s, Color(C_TECH_HI, 0.4), 1.2 * s)
	Art.circle(canvas, o + Vector2(-9, 13) * s, 2.0 * s, Color(C_AMBER, 0.55 + 0.2 * sin(o.x * 0.1)))
	# 背包附件：提手、散热格栅、侧罐、铆钉与状态灯。
	var px := -13.0
	var top_y := 3.0 - h * 0.5
	Art.line(canvas, o + Vector2(px - w * 0.22, top_y - 1.2) * s, o + Vector2(px + w * 0.22, top_y - 1.2) * s, Color(C_TECH_HI, 0.35), 1.4 * s)
	for i in 3:
		var gy := 3.0 - h * 0.18 + float(i) * 2.0
		Art.line(canvas, o + Vector2(px - w * 0.38, gy) * s, o + Vector2(px - w * 0.08, gy) * s, Color(0.04, 0.06, 0.055, 0.8), 1.1 * s)
		Art.line(canvas, o + Vector2(px - w * 0.38, gy - 0.65) * s, o + Vector2(px - w * 0.08, gy - 0.65) * s, Color(C_TECH_HI, 0.18), 0.7 * s)
	Art.rrect(canvas, o + Vector2(px - w * 0.5 - 2.0, 4.0) * s, 4.2 * s, h * 0.48 * s, 1.6 * s, Color(C_STEEL_LO, 0.9), Color(C_TECH_HI, 0.20), 0.8 * s)
	Art.circle(canvas, o + Vector2(px - w * 0.5 - 2.0, 4.0 - h * 0.24) * s, 1.5 * s, Color(C_BRASS, 0.5))
	Art.circle(canvas, o + Vector2(px - w * 0.5 - 2.0, 4.0 + h * 0.24) * s, 1.2 * s, Color(C_TECH_LO, 0.95))
	Art.line(canvas, o + Vector2(px - w * 0.38, top_y + 2.0) * s, o + Vector2(px - w * 0.38, 3.0 + h * 0.3) * s, Color(C_TECH_HI, 0.22), 1.0 * s)
	for bp in [Vector2(px - w * 0.40, 3.0 - h * 0.36), Vector2(px + w * 0.30, top_y + 2.4), Vector2(px - w * 0.40, 3.0 + h * 0.28)]:
		Art.circle(canvas, o + (bp as Vector2) * s, 0.85 * s, Color(0.56, 0.52, 0.38, 0.45))
	Art.circle(canvas, o + Vector2(px - w * 0.28, 3.0 + h * 0.26) * s, 0.95 * s, Color(C_GLOW, 0.42))

static func _tech_rifle(canvas: CanvasItem, start: Vector2, dir: Vector2, s: float, length: float = 27.0, heavy: bool = false) -> void:
	var d := dir.normalized()
	var endp := start + d * length * s
	Art.line(canvas, start, endp, Color(0.04, 0.05, 0.045, 0.92), (5.0 if heavy else 3.6) * s)
	Art.line(canvas, start, endp, Color(C_TECH_HI, 0.55), 1.4 * s)
	Art.line(canvas, start + d * -3.0 * s + Vector2(0, 2.0) * s, start + d * 5.0 * s + Vector2(0, 2.0) * s, Color(C_TECH_LO, 0.95), 2.2 * s)
	Art.rrect(canvas, start + d * (length * 0.55) * s, 5.0 * s, 2.0 * s, 0.6 * s, Color(C_TECH_LO, 0.9))
	Art.rrect(canvas, start + d * (length * 0.88) * s, 2.2 * s, 4.4 * s, 0.6 * s, Color(C_TECH_HI, 0.75))
	if heavy:
		Art.rrect(canvas, start + d * 6.0 * s + Vector2(0, 5.0) * s, 8.0 * s, 2.4 * s, 0.8 * s, Color(C_AMBER, 0.45))
	# 枪托、瞄具、散热孔、枪口与重武器两脚架。
	var perp := Vector2(-d.y, d.x)
	Art.rrect(canvas, start - d * 3.2 * s + Vector2(0, 1.2) * s, 4.4 * s, 4.8 * s, 1.0 * s, Color(C_TECH_LO, 0.95), Color(C_TECH_HI, 0.22), 0.8 * s)
	var scope_a := start + d * (length * 0.2) * s - perp * 2.3 * s
	var scope_b := start + d * (length * 0.45) * s - perp * 2.3 * s
	Art.line(canvas, scope_a, scope_b, Color(C_IRON, 0.95), 2.0 * s)
	Art.line(canvas, scope_a - perp * 0.35 * s, scope_b - perp * 0.35 * s, Color(C_TECH_HI, 0.5), 0.8 * s)
	Art.circle(canvas, scope_a, 1.4 * s, Color(C_TECH_LO, 0.95))
	Art.circle(canvas, scope_a, 0.65 * s, Color(C_GLOW, 0.58))
	for i in 2:
		var sp := start + d * (length * (0.30 + float(i) * 0.075)) * s
		Art.line(canvas, sp - perp * 1.5 * s, sp + perp * 1.2 * s, Color(0.04, 0.06, 0.05, 0.66), 1.0 * s)
	Art.rrect(canvas, start + d * (length + 0.8) * s, 3.0 * s, 3.6 * s, 0.7 * s, Color(C_TECH_LO, 0.95), Color(C_AMBER, 0.3), 0.8 * s)
	if heavy:
		Art.line(canvas, start + d * length * 0.42 * s, start + d * length * 0.30 * s + perp * 8.0 * s, Color(C_TECH_LO, 0.88), 1.3 * s)
		Art.line(canvas, start + d * length * 0.58 * s, start + d * length * 0.46 * s + perp * 7.0 * s, Color(C_TECH_LO, 0.80), 1.2 * s)

static func _h_scout(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	_h_legs(canvas, o, s, 6.2, 4.0)
	_tech_pack(canvas, o, s, 11.0, 16.0)
	Art.line(canvas, o + Vector2(-13, -4) * s, o + Vector2(-17, -29) * s, Color(C_TECH_HI, 0.8), 1.3 * s)
	Art.circle(canvas, o + Vector2(-17.2, -30) * s, 1.5 * s, Color(C_GLOW, 0.6 + 0.3 * sin(time * 2.0)))
	_tech_torso(canvas, o, s, 0.94)
	# 轻量化肩甲
	for sx in [-1.0, 1.0]:
		Art.ellipse(canvas, o + Vector2(sx * 11.0, -4.0) * s, 4.8 * s, 3.4 * s, Color(C_TECH_HI, 0.33), sx * 0.3)
	_arm(canvas, o + Vector2(-9, -3) * s, o + Vector2(4, 4) * s, s, Color(C_TECH, 0.96), 4.2)
	_arm(canvas, o + Vector2(9, -3) * s, o + Vector2(16, 1) * s, s, Color(C_TECH, 0.96), 4.2)
	_tech_helmet(canvas, o + Vector2(0, -19) * s, s, C_GLOW, true, false)
	_tech_rifle(canvas, o + Vector2(-1, 2) * s, Vector2(1, -0.12), s, 26.0, false)
	Art.line(canvas, o + Vector2(-3, 2) * s, o + Vector2(7, 5) * s, Color(C_TECH_LO, 0.9), 2.0 * s)
	# 轻甲肩片、胸带与腰包
	for sx in [-1.0, 1.0]:
		Art.poly(canvas, [o + Vector2(sx * 7.5, -8.0) * s, o + Vector2(sx * 14.0, -9.5) * s, o + Vector2(sx * 16.5, -4.0) * s, o + Vector2(sx * 11.0, -1.5) * s], Color(C_TECH, 0.93))
		Art.polyline(canvas, [o + Vector2(sx * 7.5, -8.0) * s, o + Vector2(sx * 14.0, -9.5) * s, o + Vector2(sx * 16.5, -4.0) * s], Color(C_TECH_HI, 0.42), 0.9 * s)
	Art.polyline(canvas, [o + Vector2(-8, -5) * s, o + Vector2(5, 6) * s], Color(C_LEATHER, 0.88), 1.7 * s)
	Art.line(canvas, o + Vector2(-6, -4) * s, o + Vector2(6, 5) * s, Color(C_AMBER, 0.35), 0.7 * s)
	Art.rrect(canvas, o + Vector2(8, 11) * s, 5.5 * s, 6.5 * s, 1.5 * s, Color(C_TECH_LO, 0.95), Color(C_TECH_HI, 0.3), 0.8 * s)
	Art.circle(canvas, o + Vector2(8, 9) * s, 0.9 * s, Color(C_GLOW, 0.45))
	# 肩部暖色轮廓光
	_unit_rim(canvas, [o + Vector2(-15, -6) * s, o + Vector2(-18, 1) * s], Color(1.0, 0.82, 0.5, 0.28), 1.0, s)

static func _h_mgunner(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	_h_legs(canvas, o, s, 7.6, 5.2)
	# 外骨骼与弹药背包
	_tech_pack(canvas, o, s, 18.0, 23.0)
	for sx in [-1.0, 1.0]:
		Art.line(canvas, o + Vector2(sx * 12.0, 6.0) * s, o + Vector2(sx * 14.0, 20.0) * s, Color(C_TECH_LO, 0.9), 2.4 * s)
		Art.circle(canvas, o + Vector2(sx * 14.0, 20.5) * s, 2.2 * s, Color(C_TECH, 0.95))
	_tech_torso(canvas, o, s, 1.16)
	# 宽厚肩甲
	for sx in [-1.0, 1.0]:
		Art.poly(canvas, [o + Vector2(sx * 8.0, -8.0) * s, o + Vector2(sx * 16.0, -9.0) * s, o + Vector2(sx * 20.5, -3.0) * s, o + Vector2(sx * 15.0, 0.5) * s, o + Vector2(sx * 8.0, -1.5) * s], Color(C_TECH, 0.98))
		Art.polyline(canvas, [o + Vector2(sx * 8.0, -8.0) * s, o + Vector2(sx * 16.0, -9.0) * s, o + Vector2(sx * 20.5, -3.0) * s, o + Vector2(sx * 15.0, 0.5) * s, o + Vector2(sx * 8.0, -1.5) * s], Color(0.04, 0.055, 0.05, 0.8), 1.1 * s, true)
		Art.line(canvas, o + Vector2(sx * 9.0, -4.0) * s, o + Vector2(sx * 17.0, -5.0) * s, Color(C_AMBER, 0.42), 1.1 * s)
	_tech_helmet(canvas, o + Vector2(0, -20) * s, s, C_GLOW, true, true)
	# 双手重机枪
	_arm(canvas, o + Vector2(-12, -2) * s, o + Vector2(5, 4) * s, s, Color(C_TECH, 0.96), 4.8)
	_arm(canvas, o + Vector2(13, -2) * s, o + Vector2(23, 0) * s, s, Color(C_TECH, 0.96), 4.8)
	_tech_rifle(canvas, o + Vector2(1, 1) * s, Vector2(1, -0.03), s, 35.0, true)
	Art.rrect(canvas, o + Vector2(13, 7) * s, 9.0 * s, 8.5 * s, 2.2 * s, Color(C_TECH_LO, 0.97), Color(C_TECH_HI, 0.45), 1.0 * s)
	for i in 3:
		Art.line(canvas, o + Vector2(11.0 + i * 2.4, 0.5) * s, o + Vector2(12.0 + i * 2.4, 7.0) * s, Color(C_AMBER, 0.52), 1.1 * s)
	# 外骨骼液压杆、肩甲铆钉、背包散热口与输弹链。
	for sx in [-1.0, 1.0]:
		Art.line(canvas, o + Vector2(sx * 18.0, 3.0) * s, o + Vector2(sx * 20.0, 17.0) * s, Color(C_TECH_HI, 0.28), 1.5 * s)
		Art.circle(canvas, o + Vector2(sx * 20.0, 17.6) * s, 1.8 * s, Color(C_TECH_LO, 0.94))
		Art.circle(canvas, o + Vector2(sx * 20.0, 17.6) * s, 0.75 * s, Color(C_BRASS, 0.55))
		Art.circle(canvas, o + Vector2(sx * 13.5, -8.0) * s, 0.9 * s, Color(C_TECH_HI, 0.35))
	for i in 3:
		Art.line(canvas, o + Vector2(-17.0, -5.0 + float(i) * 2.4) * s, o + Vector2(-12.0, -5.0 + float(i) * 2.4) * s, Color(0.04, 0.06, 0.05, 0.75), 1.0 * s)
	Art.polyline(canvas, [o + Vector2(-18, 1) * s, o + Vector2(-10, 5) * s, o + Vector2(2, 4) * s], Color(C_AMBER, 0.42), 1.3 * s)
	for i in 4:
		Art.circle(canvas, o + Vector2(-4.0 + float(i) * 2.6, 3.2 + float(i) * 1.1) * s, 1.15 * s, Color(C_AMBER, 0.55))
		Art.circle(canvas, o + Vector2(-4.0 + float(i) * 2.6, 3.2 + float(i) * 1.1) * s, 0.45 * s, Color(1.0, 0.92, 0.70, 0.55))
	# 重枪口的高光与包侧弹药筒
	Art.rrect(canvas, o + Vector2(-13, 2) * s, 9.0 * s, 9.0 * s, 2.2 * s, Color(C_TECH_LO, 0.90), Color(C_TECH_HI, 0.28), 0.7 * s)
	Art.circle(canvas, o + Vector2(-13, -4) * s, 1.5 * s, Color(C_AMBER, 0.55))
	_unit_rim(canvas, [o + Vector2(-20, 2) * s, o + Vector2(-15, 10) * s], Color(0.65, 0.95, 0.9, 0.22), 1.0, s)

static func _h_grenadier(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	_h_legs(canvas, o, s, 7.0, 4.8)
	# 后部弹药筒与发射器背包
	_tech_pack(canvas, o, s, 19.0, 24.0)
	Art.rrect(canvas, o + Vector2(-13, -3) * s, 9.0 * s, 20.0 * s, 3.2 * s, Color(C_TECH_LO, 0.97), Color(C_TECH_HI, 0.35), 1.0 * s)
	Art.circle(canvas, o + Vector2(-13, -6) * s, 3.0 * s, Color(C_AMBER, 0.45))
	Art.circle(canvas, o + Vector2(-13, -6) * s, 1.4 * s, Color(C_TECH_LO, 0.95))
	_tech_torso(canvas, o, s, 1.08)
	for sx in [-1.0, 1.0]:
		Art.ellipse(canvas, o + Vector2(sx * 12.5, -4.0) * s, 5.2 * s, 3.6 * s, Color(C_TECH_HI, 0.25), sx * 0.3)
	_tech_helmet(canvas, o + Vector2(0, -19) * s, s, C_AMBER, false, true)
	# 肩扛式榴弹发射器
	Art.line(canvas, o + Vector2(-14, -12) * s, o + Vector2(30, -22) * s, Color(0.035, 0.05, 0.045, 0.95), 8.0 * s)
	Art.line(canvas, o + Vector2(-14, -12) * s, o + Vector2(30, -22) * s, Color(C_TECH, 0.98), 5.2 * s)
	Art.line(canvas, o + Vector2(-10, -13) * s, o + Vector2(26, -22) * s, Color(C_TECH_HI, 0.5), 1.3 * s)
	Art.rrect(canvas, o + Vector2(31, -22.5) * s, 7.0 * s, 8.0 * s, 2.0 * s, Color(C_TECH_LO, 0.97), Color(C_AMBER, 0.45), 1.0 * s)
	Art.rrect(canvas, o + Vector2(8, -18) * s, 9.0 * s, 5.0 * s, 1.2 * s, Color(C_AMBER, 0.4))
	_arm(canvas, o + Vector2(-9, 0) * s, o + Vector2(7, 3) * s, s, Color(C_TECH, 0.96), 4.6)
	_arm(canvas, o + Vector2(10, -2) * s, o + Vector2(17, -10) * s, s, Color(C_TECH, 0.96), 4.4)
	Art.line(canvas, o + Vector2(17, -10) * s, o + Vector2(11, -17) * s, Color(C_TECH_LO, 0.9), 2.4 * s)
	# 弹链、肩甲扣板与炮口热光。
	for i in 3:
		Art.ellipse(canvas, o + Vector2(-7.0 + float(i) * 4.6, 5.0 + float(i % 2) * 1.2) * s, 1.7 * s, 3.2 * s, Color(C_AMBER, 0.52), 0.35)
		Art.circle(canvas, o + Vector2(-7.0 + float(i) * 4.6, 2.4 + float(i % 2) * 1.2) * s, 0.8 * s, Color(C_BRASS_HI, 0.58))
	Art.rrect(canvas, o + Vector2(9.0, -18.0) * s, 9.0 * s, 4.3 * s, 1.1 * s, Color(C_TECH_LO, 0.95), Color(C_TECH_HI, 0.35), 0.8 * s)
	Art.circle(canvas, o + Vector2(12.8, -18.6) * s, 1.3 * s, Color(C_AMBER, 0.65))
	for i in 2:
		Art.line(canvas, o + Vector2(18.0 + float(i) * 4.0, -21.0 - float(i) * 1.1) * s, o + Vector2(21.0 + float(i) * 4.0, -17.5 - float(i) * 1.1) * s, Color(C_TECH_HI, 0.3), 0.9 * s)
	Art.circle(canvas, o + Vector2(34.0, -23.0) * s, 2.2 * s, Color(C_AMBER, 0.14 + 0.08 * sin(time * 2.2)))
	_unit_rim(canvas, [o + Vector2(-20, 4) * s, o + Vector2(-13, 12) * s], Color(0.65, 0.95, 0.9, 0.20), 1.0, s)

static func _h_sniper(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	_h_legs(canvas, o, s, 6.2, 4.2)
	# 伪装斗篷：破碎布条遮住身体轮廓
	Art.poly(canvas, [o + Vector2(-13, -8) * s, o + Vector2(8, -9) * s, o + Vector2(18, 4) * s, o + Vector2(13, 27) * s, o + Vector2(3, 20) * s, o + Vector2(-4, 28) * s, o + Vector2(-11, 18) * s, o + Vector2(-18, 23) * s, o + Vector2(-15, 7) * s], Color("#344038", 0.97))
	Art.poly(canvas, [o + Vector2(-8, -6) * s, o + Vector2(5, -7) * s, o + Vector2(9, 8) * s, o + Vector2(1, 18) * s, o + Vector2(-6, 10) * s], Color("#4c5a4b", 0.72))
	for i in 4:
		var cl := o + Vector2(-11.0 + float(i) * 7.4, 13.0 + float(i % 2) * 4.0) * s
		Art.line(canvas, cl, cl + Vector2(-2.0 + float(i) * 0.6, 10.0) * s, Color(0.14, 0.18, 0.15, 0.8), 1.5 * s)
	Art.rrect(canvas, o + Vector2(-13, 0) * s, 9.0 * s, 14.0 * s, 2.4 * s, Color(C_TECH_LO, 0.88))
	Art.line(canvas, o + Vector2(-14, 3) * s, o + Vector2(-12, 14) * s, Color(C_AMBER, 0.3), 1.0 * s)
	# 兜帽与头部
	Art.poly(canvas, [o + Vector2(-8, -18) * s, o + Vector2(0, -25) * s, o + Vector2(8, -18) * s, o + Vector2(6, -10) * s, o + Vector2(-6, -10) * s], Color("#2c372f", 0.97))
	Art.ellipse(canvas, o + Vector2(0.5, -15.5) * s, 4.6 * s, 4.0 * s, Color("#161d19", 0.95))
	Art.line(canvas, o + Vector2(-2.4, -15.2) * s, o + Vector2(3.6, -15.2) * s, Color(C_GLOW, 0.55), 1.2 * s)
	# 超长狙击步枪与瞄具
	_arm(canvas, o + Vector2(-5, -2) * s, o + Vector2(6, 1) * s, s, Color("#3a443c", 0.96), 4.0)
	Art.line(canvas, o + Vector2(2, -6) * s, o + Vector2(42, -12) * s, Color(0.035, 0.05, 0.045, 0.95), 3.2 * s)
	Art.line(canvas, o + Vector2(2, -6) * s, o + Vector2(42, -12) * s, Color(C_TECH_HI, 0.55), 1.0 * s)
	Art.rrect(canvas, o + Vector2(10, -11) * s, 13.0 * s, 3.8 * s, 1.2 * s, Color(C_TECH_LO, 0.97), Color(C_GLOW, 0.35), 0.8 * s)
	Art.line(canvas, o + Vector2(-3, -2) * s, o + Vector2(13, -6) * s, Color(C_TECH_HI, 0.35), 1.0 * s)
	Art.rrect(canvas, o + Vector2(39, -13) * s, 3.5 * s, 5.0 * s, 0.8 * s, Color(C_AMBER, 0.45))
	Art.circle(canvas, o + Vector2(19, -13.4) * s, 1.3 * s, Color(C_GLOW, 0.55))
	# 吉利伪装：碎叶、布条、兜帽缝线与瞄具镜圈。
	for i in 6:
		var lp := o + Vector2(-16.0 + float(i) * 5.8, 2.0 + float(i % 3) * 6.2) * s
		Art.poly(canvas, [lp, lp + Vector2(4.0, -3.5) * s, lp + Vector2(6.2, 0.2) * s, lp + Vector2(2.2, 2.0) * s], Color(C_MOSS, 0.58))
		Art.line(canvas, lp + Vector2(1.5, -0.8) * s, lp + Vector2(4.8, -0.4) * s, Color(C_MOSS, 0.30), 0.7 * s)
	Art.line(canvas, o + Vector2(-7, -24) * s, o + Vector2(7, -24) * s, Color(C_TECH_HI, 0.22), 1.0 * s)
	Art.line(canvas, o + Vector2(-3, -2) * s, o + Vector2(13, -6) * s, Color(C_TECH_HI, 0.26), 0.8 * s)
	Art.rrect(canvas, o + Vector2(42.0, -15.0) * s, 5.0 * s, 4.0 * s, 1.0 * s, Color(C_AMBER, 0.38))
	_unit_rim(canvas, [o + Vector2(-8, -23) * s, o + Vector2(-1, -26) * s, o + Vector2(7, -21) * s], Color(0.68, 1.0, 0.82, 0.30), 1.2, s, 2.0)
	_unit_rim(canvas, [o + Vector2(-16, 5) * s, o + Vector2(-11, 16) * s], Color(0.94, 0.78, 0.46, 0.20), 1.0, s)

static func _h_tank(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	var base := o + Vector2(0, 2) * s
	# 履带与负重轮
	Art.rrect(canvas, base + Vector2(0, 18) * s, 82.0 * s, 19.0 * s, 7.5 * s, Color(C_TECH_LO, 0.98), Color(0.035, 0.045, 0.04, 0.95), 1.6 * s)
	for i in 6:
		Art.circle(canvas, base + Vector2(-31.0 + float(i) * 12.4, 18.2) * s, 6.0 * s, Color("#313a39", 0.98))
		Art.circle(canvas, base + Vector2(-31.0 + float(i) * 12.4, 18.2) * s, 2.5 * s, Color(C_TECH_HI, 0.35))
	for i in 9:
		Art.line(canvas, base + Vector2(-36.0 + float(i) * 9.0, 10.5) * s, base + Vector2(-33.0 + float(i) * 9.0, 25.5) * s, Color(0.12, 0.14, 0.13, 0.45), 1.0 * s)
	# 车体
	Art.poly(canvas, [base + Vector2(-39, -2) * s, base + Vector2(-30, -12) * s, base + Vector2(28, -12) * s, base + Vector2(42, -1) * s, base + Vector2(39, 10) * s, base + Vector2(-37, 10) * s], Color(C_TECH, 0.98))
	Art.polyline(canvas, [base + Vector2(-39, -2) * s, base + Vector2(-30, -12) * s, base + Vector2(28, -12) * s, base + Vector2(42, -1) * s, base + Vector2(39, 10) * s, base + Vector2(-37, 10) * s], Color(0.035, 0.05, 0.045, 0.92), 1.8 * s, true)
	Art.poly(canvas, [base + Vector2(-30, -12) * s, base + Vector2(28, -12) * s, base + Vector2(33, -6) * s, base + Vector2(-36, -6) * s], Color(C_TECH_HI, 0.32))
	Art.line(canvas, base + Vector2(-35, 4) * s, base + Vector2(38, 4) * s, Color(0.04, 0.055, 0.05, 0.75), 1.2 * s)
	# 侧裙板与识别条
	Art.poly(canvas, [base + Vector2(-36, 8) * s, base + Vector2(37, 8) * s, base + Vector2(36, 14) * s, base + Vector2(-37, 14) * s], Color(C_TECH_LO, 0.88))
	Art.polyline(canvas, [base + Vector2(-36, 8) * s, base + Vector2(37, 8) * s, base + Vector2(36, 14) * s, base + Vector2(-37, 14) * s], Color(C_TECH_HI, 0.25), 1.0 * s, true)
	for i in 3:
		Art.line(canvas, base + Vector2(-4.0 + float(i) * 4.0, 7.0) * s, base + Vector2(-2.5 + float(i) * 4.0, 15.0) * s, Color(C_AMBER, 0.55), 1.6 * s)
	# 炮塔
	Art.poly(canvas, [base + Vector2(-22, -12) * s, base + Vector2(-16, -28) * s, base + Vector2(8, -29) * s, base + Vector2(20, -18) * s, base + Vector2(20, -9) * s, base + Vector2(-18, -9) * s], Color("#3d4948", 0.98))
	Art.polyline(canvas, [base + Vector2(-22, -12) * s, base + Vector2(-16, -28) * s, base + Vector2(8, -29) * s, base + Vector2(20, -18) * s, base + Vector2(20, -9) * s, base + Vector2(-18, -9) * s], Color(0.035, 0.05, 0.045, 0.95), 1.6 * s, true)
	Art.line(canvas, base + Vector2(-16, -27) * s, base + Vector2(7, -28) * s, Color(C_TECH_HI, 0.35), 1.4 * s)
	Art.ellipse(canvas, base + Vector2(-2, -22) * s, 7.0 * s, 3.2 * s, Color(C_TECH_LO, 0.8), -0.1)
	# 主炮
	Art.line(canvas, base + Vector2(17, -17) * s, base + Vector2(62, -19) * s, Color(0.03, 0.045, 0.04, 0.98), 7.0 * s)
	Art.line(canvas, base + Vector2(17, -17) * s, base + Vector2(62, -19) * s, Color(C_TECH, 0.98), 4.4 * s)
	Art.line(canvas, base + Vector2(17, -19) * s, base + Vector2(60, -21) * s, Color(C_TECH_HI, 0.5), 1.2 * s)
	Art.rrect(canvas, base + Vector2(63, -19) * s, 8.0 * s, 6.4 * s, 1.2 * s, Color(C_TECH_LO, 0.97), Color(C_AMBER, 0.4), 1.0 * s)
	# 舱盖、天线与传感器
	Art.rrect(canvas, base + Vector2(-10, -29) * s, 11.0 * s, 4.0 * s, 1.4 * s, Color(C_TECH_LO, 0.95), Color(C_TECH_HI, 0.35), 0.8 * s)
	Art.line(canvas, base + Vector2(-15, -27) * s, base + Vector2(-19, -45) * s, Color(C_TECH_HI, 0.75), 1.2 * s)
	Art.circle(canvas, base + Vector2(-19.2, -45.5) * s, 1.3 * s, Color(C_GLOW, 0.55 + 0.25 * sin(time * 2.0)))
	Art.circle(canvas, base + Vector2(3, -29.5) * s, 1.5 * s, Color(C_AMBER, 0.55))
	Art.line(canvas, base + Vector2(-39, -3) * s, base + Vector2(-45, -11) * s, Color(C_TECH_HI, 0.5), 1.0 * s)
	# 炮塔舱盖、观察窗、侧裙装甲块、备用履带与尾烟。
	Art.rrect(canvas, base + Vector2(7, -26) * s, 9.0 * s, 4.0 * s, 1.2 * s, Color(C_TECH_LO, 0.95), Color(C_TECH_HI, 0.32), 0.8 * s)
	Art.circle(canvas, base + Vector2(10.5, -27.0) * s, 1.2 * s, Color(C_GLOW, 0.4))
	Art.line(canvas, base + Vector2(2, -27.2) * s, base + Vector2(15, -27.6) * s, Color(C_TECH_HI, 0.32), 1.0 * s)
	for i in 4:
		Art.circle(canvas, base + Vector2(-28.0 + float(i) * 14.0, -4.6) * s, 0.95 * s, Color(C_BRASS, 0.42))
	Art.poly(canvas, [base + Vector2(-31, 4.5) * s, base + Vector2(-15, 4.5) * s, base + Vector2(-16, 9.6) * s, base + Vector2(-31, 9.6) * s], Color(C_TECH_LO, 0.78))
	Art.poly(canvas, [base + Vector2(10, 4.5) * s, base + Vector2(34, 4.5) * s, base + Vector2(32, 9.6) * s, base + Vector2(11, 9.6) * s], Color(C_TECH_LO, 0.74))
	Art.line(canvas, base + Vector2(10, 8.0) * s, base + Vector2(33, 8.0) * s, Color(C_GLOW, 0.22), 0.9 * s)
	Art.rrect(canvas, base + Vector2(-28, -9) * s, 10.0 * s, 5.0 * s, 1.0 * s, Color(C_TECH_LO, 0.92), Color(C_TECH_HI, 0.25), 0.7 * s)
	Art.line(canvas, base + Vector2(-33, -9.2) * s, base + Vector2(-23, -9.2) * s, Color(C_TECH_HI, 0.25), 0.8 * s)
	Art.circle(canvas, base + Vector2(37.5, 1.0) * s, 2.3 * s, Color(C_LENS, 0.34 + 0.1 * sin(time * 2.0)))
	Art.line(canvas, base + Vector2(44, 1.0) * s, base + Vector2(47, -1.5) * s, Color(C_LENS, 0.18), 1.8 * s)
	for k in 2:
		var t := fposmod(time * 0.06 + float(k) * 0.5, 1.0)
		Art.circle(canvas, base + Vector2(-37.0 - t * 10.0, -6.0 - t * 9.0) * s, (2.5 + t * 5.0) * s, Color(0.42, 0.45, 0.4, 0.10 * (1.0 - t)))
	_unit_rim(canvas, [base + Vector2(-30, -13) * s, base + Vector2(-17, -29) * s, base + Vector2(7, -30) * s], Color(1.0, 0.80, 0.49, 0.28), 1.2, s, 2.2)
	_unit_rim(canvas, [base + Vector2(20, -9) * s, base + Vector2(39, 0) * s, base + Vector2(61, -20) * s], Color(0.7, 0.96, 0.92, 0.24), 1.1, s)

static func _h_hound(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	var b := o + Vector2(0, 8) * s
	# 四足：后腿与前腿，带伺服关节
	for leg in [Vector2(-19, 6), Vector2(-11, 8), Vector2(10, 8), Vector2(18, 6)]:
		var hip: Vector2 = b + leg * s
		var knee: Vector2 = hip + Vector2(-3.0 if leg.x < 0 else 3.0, 9.0) * s
		var paw: Vector2 = knee + Vector2(-1.0 if leg.x < 0 else 2.0, 11.0) * s
		Art.line(canvas, hip, knee, Color(C_TECH_LO, 0.97), 3.6 * s)
		Art.line(canvas, knee, paw, Color(C_TECH_LO, 0.97), 3.0 * s)
		Art.circle(canvas, knee, 2.2 * s, Color(C_TECH_HI, 0.55))
		Art.poly(canvas, [paw + Vector2(-3, 0) * s, paw + Vector2(5, 0) * s, paw + Vector2(4, 3) * s, paw + Vector2(-3, 3) * s], Color(C_TECH, 0.97))
	# 躯干
	Art.poly(canvas, [b + Vector2(-23, -5) * s, b + Vector2(-12, -12) * s, b + Vector2(10, -10) * s, b + Vector2(23, -4) * s, b + Vector2(18, 7) * s, b + Vector2(-9, 8) * s, b + Vector2(-24, 4) * s], Color(C_TECH, 0.98))
	Art.polyline(canvas, [b + Vector2(-23, -5) * s, b + Vector2(-12, -12) * s, b + Vector2(10, -10) * s, b + Vector2(23, -4) * s, b + Vector2(18, 7) * s, b + Vector2(-9, 8) * s, b + Vector2(-24, 4) * s], Color(0.035, 0.05, 0.045, 0.95), 1.5 * s, true)
	Art.poly(canvas, [b + Vector2(-20, -6) * s, b + Vector2(-10, -11) * s, b + Vector2(6, -9) * s, b + Vector2(2, -3) * s, b + Vector2(-15, -2) * s], Color(C_TECH_HI, 0.28))
	Art.line(canvas, b + Vector2(-14, 4) * s, b + Vector2(12, 2) * s, Color(0.04, 0.055, 0.05, 0.75), 1.2 * s)
	# 背脊散热片与传感器
	for i in 3:
		Art.line(canvas, b + Vector2(-10.0 + float(i) * 7.0, -11.0) * s, b + Vector2(-13.0 + float(i) * 7.0, -18.0) * s, Color(C_TECH_HI, 0.65), 1.7 * s)
	Art.circle(canvas, b + Vector2(1, -12) * s, 1.4 * s, Color(C_AMBER, 0.55 + 0.25 * sin(time * 2.2)))
	# 头部与下颚
	Art.poly(canvas, [b + Vector2(22, -7) * s, b + Vector2(31, -11) * s, b + Vector2(39, -5) * s, b + Vector2(36, 1) * s, b + Vector2(28, 3) * s, b + Vector2(21, 2) * s], Color(C_TECH_LO, 0.98))
	Art.polyline(canvas, [b + Vector2(22, -7) * s, b + Vector2(31, -11) * s, b + Vector2(39, -5) * s, b + Vector2(36, 1) * s, b + Vector2(28, 3) * s, b + Vector2(21, 2) * s], Color(C_TECH_HI, 0.45), 1.1 * s, true)
	Art.line(canvas, b + Vector2(30, 1) * s, b + Vector2(36, 0) * s, Color(C_TECH_HI, 0.5), 1.0 * s)
	Art.ellipse(canvas, b + Vector2(32, -5) * s, 3.0 * s, 1.7 * s, Color(C_GLOW, 0.7 + 0.2 * sin(time * 2.5)), -0.2)
	Art.line(canvas, b + Vector2(-22, -4) * s, b + Vector2(-32, -17) * s, Color(C_TECH_HI, 0.75), 1.2 * s)
	Art.circle(canvas, b + Vector2(-32.4, -17.8) * s, 1.4 * s, Color(C_AMBER, 0.5))
	# 装甲分块、背部散热缆、下颚齿列与第二传感器环。
	Art.poly(canvas, [b + Vector2(-20, -5) * s, b + Vector2(-12, -9.5) * s, b + Vector2(-3, -7.5) * s, b + Vector2(-10, -2.5) * s], Color(C_TECH_HI, 0.16))
	for i in 3:
		Art.circle(canvas, b + Vector2(-7.0 + float(i) * 7.0, -11.2) * s, 1.1 * s, Color(C_TECH_HI, 0.32))
		Art.line(canvas, b + Vector2(-8.0 + float(i) * 7.0, -8.0) * s, b + Vector2(-11.0 + float(i) * 7.0, -14.0) * s, Color(C_TECH_LO, 0.90), 2.0 * s)
	Art.polyline(canvas, [b + Vector2(-17, 0) * s, b + Vector2(-5, 6) * s, b + Vector2(10, 4) * s], Color(C_GLOW, 0.28), 1.1 * s)
	Art.rrect(canvas, b + Vector2(-3.0, 4.0) * s, 14.0 * s, 4.0 * s, 1.2 * s, Color(C_TECH_LO, 0.92), Color(C_TECH_HI, 0.25), 0.7 * s)
	Art.circle(canvas, b + Vector2(1.5, 4.0) * s, 1.0 * s, Color(C_AMBER, 0.50))
	for i in 3:
		Art.poly(canvas, [b + Vector2(26.0 + float(i) * 2.8, 1.0) * s, b + Vector2(28.2 + float(i) * 2.8, 3.4) * s, b + Vector2(29.0 + float(i) * 2.8, 0.4) * s], Color(C_SILVER_HI, 0.55))
	Art.arc(canvas, b + Vector2(30.0, -4.8) * s, 4.2 * s, -1.5, 1.2, Color(C_GLOW, 0.42), 0.9 * s)
	Art.line(canvas, b + Vector2(-32.6, -17.4) * s, b + Vector2(-36.5, -24.0) * s, Color(C_TECH_HI, 0.55), 1.0 * s)
	Art.circle(canvas, b + Vector2(-36.8, -24.8) * s, 1.1 * s, Color(C_GLOW, 0.48))
	_unit_rim(canvas, [b + Vector2(-21, -6) * s, b + Vector2(-11, -13) * s, b + Vector2(9, -11) * s], Color(0.69, 0.98, 0.93, 0.35), 1.2, s, 2.0)
	_unit_rim(canvas, [b + Vector2(22, -7) * s, b + Vector2(31, -12) * s, b + Vector2(39, -6) * s], Color(1.0, 0.80, 0.48, 0.30), 1.0, s)

static func _h_medic_drone(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	var bob := sin(time * 2.2 + o.x * 0.02) * 2.2
	var b := o + Vector2(0, -9.0 + bob) * s
	# 下洗流场：淡淡的气流与医疗光束
	Art.ellipse(canvas, b + Vector2(0, 20) * s, 25.0 * s, 6.0 * s, Color(0.32, 0.45, 0.38, 0.12))
	for sx in [-1.0, 1.0]:
		Art.poly(canvas, [b + Vector2(sx * 13.0, 4.0) * s, b + Vector2(sx * 23.0, -2.0) * s, b + Vector2(sx * 28.0, 18.0) * s, b + Vector2(sx * 18.0, 22.0) * s], Color(0.34, 0.5, 0.42, 0.13))
	# 四旋翼臂与旋翼
	for arm in [Vector2(-17, -4), Vector2(17, -4), Vector2(-15, 5), Vector2(15, 5)]:
		var hub: Vector2 = b + arm * s
		Art.line(canvas, b + Vector2(0, 0) * s, hub, Color(C_TECH_LO, 0.96), 2.6 * s)
		Art.ellipse(canvas, hub + Vector2(0, -2) * s, 10.0 * s, 2.2 * s, Color(C_TECH_HI, 0.28), 0.0)
		Art.line(canvas, hub + Vector2(-9, -2) * s, hub + Vector2(9, -2) * s, Color(C_TECH_HI, 0.45), 1.0 * s)
		Art.circle(canvas, hub + Vector2(0, -3) * s, 2.0 * s, Color(C_TECH, 0.95))
	# 机身
	Art.rrect(canvas, b, 30.0 * s, 15.0 * s, 6.0 * s, Color(C_TECH, 0.98), Color(0.035, 0.05, 0.045, 0.97), 1.5 * s)
	Art.rrect(canvas, b + Vector2(0, -3.2) * s, 20.0 * s, 5.0 * s, 2.0 * s, Color(C_TECH_HI, 0.33))
	# 白色陶瓷医疗舱与绿色十字
	Art.rrect(canvas, b + Vector2(0, 2.0) * s, 16.0 * s, 8.0 * s, 2.4 * s, Color(C_ARMOR_LIGHT, 0.92), Color(0.06, 0.075, 0.065, 0.8), 1.0 * s)
	Art.rrect(canvas, b + Vector2(0, 2.0) * s, 6.2 * s, 1.8 * s, 0.4 * s, Color(0.24, 0.42, 0.32, 0.95))
	Art.rrect(canvas, b + Vector2(0, 2.0) * s, 1.8 * s, 6.2 * s, 0.4 * s, Color(0.24, 0.42, 0.32, 0.95))
	# 传感器与天线
	Art.circle(canvas, b + Vector2(13.5, 2.0) * s, 2.4 * s, Color(C_TECH_LO, 0.97))
	Art.circle(canvas, b + Vector2(14.0, 2.0) * s, 1.2 * s, Color(C_GLOW, 0.65 + 0.25 * sin(time * 2.4)))
	Art.line(canvas, b + Vector2(-12, -6) * s, b + Vector2(-15, -14) * s, Color(C_TECH_HI, 0.8), 1.1 * s)
	Art.circle(canvas, b + Vector2(-15.2, -15.0) * s, 1.2 * s, Color(C_AMBER, 0.55))
	# 底部注射/扫描探头
	Art.line(canvas, b + Vector2(0, 8) * s, b + Vector2(0, 14) * s, Color(C_TECH_LO, 0.95), 2.0 * s)
	Art.circle(canvas, b + Vector2(0, 14.5) * s, 1.5 * s, Color(C_GLOW, 0.45 + 0.25 * sin(time * 2.8)))
	# 旋翼护圈、机身缝线、信标与医疗信标脉冲。
	for sx in [-1.0, 1.0]:
		Art.arc(canvas, b + Vector2(sx * 17.0, -6.0) * s, 10.4 * s, PI + 0.15, TAU - 0.15, Color(C_TECH_HI, 0.30), 1.0 * s)
		Art.line(canvas, b + Vector2(sx * 8.0, -2.0) * s, b + Vector2(sx * 13.0, 2.0) * s, Color(C_TECH_HI, 0.24), 1.0 * s)
	for i in 3:
		Art.line(canvas, b + Vector2(-11.0 + float(i) * 7.0, -5.0) * s, b + Vector2(-11.0 + float(i) * 7.0, 2.5) * s, Color(C_TECH_HI, 0.18), 0.8 * s)
	for i in 3:
		Art.line(canvas, b + Vector2(-14.0, -3.0 + float(i) * 2.2) * s, b + Vector2(-8.0, -3.0 + float(i) * 2.2) * s, Color(0.04, 0.06, 0.05, 0.55), 0.8 * s)
	Art.circle(canvas, b + Vector2(-4.0, -5.0) * s, 2.0 * s, Color(C_GLOW, 0.35 + 0.15 * sin(time * 2.4)))
	Art.line(canvas, b + Vector2(5.0, -6.0) * s, b + Vector2(7.0, -14.0) * s, Color(C_TECH_HI, 0.68), 1.0 * s)
	Art.circle(canvas, b + Vector2(7.2, -15.0) * s, 1.2 * s, Color(C_AMBER, 0.5))
	Art.polyline(canvas, [b + Vector2(-13, 2) * s, b + Vector2(-18, 7) * s, b + Vector2(-15, 11) * s], Color(C_TECH_LO, 0.78), 1.3 * s)
	Art.rrect(canvas, b + Vector2(0, 6.0) * s, 22.0 * s, 4.0 * s, 1.2 * s, Color(C_TECH_LO, 0.92), Color(C_TECH_HI, 0.28), 0.8 * s)
	Art.line(canvas, b + Vector2(-8, 6.0) * s, b + Vector2(7, 6.0) * s, Color(C_GLOW, 0.32), 0.8 * s)
	Art.circle(canvas, b + Vector2(0, 2.0) * s, 3.4 * s + 0.4 * sin(time * 2.8), Color("#7cf5df", 0.48 + 0.18 * sin(time * 2.8)))
	Art.circle(canvas, b + Vector2(0, 2.0) * s, 7.5 * s, Color("#7cf5df", 0.10))
	_unit_rim(canvas, [b + Vector2(-13, -7) * s, b + Vector2(-1, -9) * s, b + Vector2(10, -8) * s], Color(0.74, 0.98, 0.90, 0.36), 1.2, s, 2.0)
	_unit_rim(canvas, [b + Vector2(-12, 7) * s, b + Vector2(0, 9) * s, b + Vector2(11, 7) * s], Color(0.64, 0.96, 0.9, 0.18), 1.0, s)

# ---------------------------------------------------------------------------
# 建筑
# ---------------------------------------------------------------------------

static func draw_structure(canvas: CanvasItem, center: Vector2, st: Dictionary, player_faction: int, selected: bool = false, hovered: bool = false, time: float = 0.0, scale: float = 1.0, show_ui: bool = true) -> void:
	var faction := int(st.faction)
	var def := GameData.get_structure_def(str(st.def_id))
	var is_core := bool(def.get("is_core", false))
	var team_col := C_PLAYER if faction == player_faction else C_ENEMY
	var s := scale * (1.06 if is_core else 1.0)
	var pulse := 0.5 + 0.5 * sin(time * 2.2)
	# 地基阴影与阵地
	Art.ellipse(canvas, center + Vector2(2, 30.0) * s, 47.0 * s, 17.0 * s, Color(0.015, 0.02, 0.018, 0.46))
	Art.ellipse(canvas, center + Vector2(0, 25.0) * s, 42.0 * s, 14.0 * s, Color(0.045, 0.055, 0.048, 0.86))
	Art.polyline(canvas, Art.ellipse_poly(center + Vector2(0, 25.0) * s, 42.0 * s, 14.0 * s), Color(team_col, 0.45), 1.4 * s, true)
	if selected:
		Art.ellipse(canvas, center + Vector2(0, 25.0) * s, 47.0 * s + pulse, 18.0 * s, Color(0.82, 0.77, 0.64, 0.08))
		Art.polyline(canvas, Art.ellipse_poly(center + Vector2(0, 25.0) * s, 47.5 * s + pulse, 18.5 * s, 0.0, 24), Color(C_PARCHMENT, 0.85), 1.8 * s, true)
	elif hovered:
		Art.polyline(canvas, Art.ellipse_poly(center + Vector2(0, 25.0) * s, 45.0 * s, 17.0 * s), Color(0.8, 0.78, 0.7, 0.4), 1.4 * s, true)
	var art := str(st.art)
	match art:
		"core_h":
			_s_core_h(canvas, center, s, time)
		"workshop_h":
			_s_workshop_h(canvas, center, s, time)
		"heavy_h":
			_s_heavy_h(canvas, center, s, time)
		"turret_h":
			_s_gun_emplacement(canvas, center, s, time, 1.0)
		"repair_h":
			_s_repair_h(canvas, center, s, time)
		"core_e":
			_s_core_e(canvas, center, s, time)
		"altar_e":
			_s_altar_e(canvas, center, s, time)
		"grove_e":
			_s_grove_e(canvas, center, s, time)
		"tower_e":
			_s_tower_e(canvas, center, s, time)
		"fountain_e":
			_s_fountain_e(canvas, center, s, time)
		"collector":
			_s_collector(canvas, center, s, time)
		"bastion_e":
			_s_bastion_e(canvas, center, s, time)
		"prism_e":
			_s_prism_e(canvas, center, s, time)
		"command_center":
			_s_command_center(canvas, center, s, time)
		"barracks":
			_s_barracks(canvas, center, s, time)
		"factory":
			_s_factory(canvas, center, s, time)
		"sentry":
			_s_sentry(canvas, center, s, time)
		"repair_station":
			_s_repair_station(canvas, center, s, time)
		"nexus_e":
			_s_nexus_e(canvas, center, s, time)
		"orbital_lab":
			_s_orbital_lab(canvas, center, s, time)
		"sanctum_e":
			_s_sanctum_e(canvas, center, s, time)
		_:
			Art.rrect(canvas, center, 44.0 * s, 34.0 * s, 4.0 * s, C_STEEL_LO)
	if bool(st.get("under_construction", false)):
		# 施工：脚手架、帆布与木料
		Art.ellipse(canvas, center + Vector2(0, 3.0) * s, 39.0 * s, 31.0 * s, Color(0.025, 0.035, 0.03, 0.58))
		var wood := Color("#8a7458")
		for sx in [-1.0, 1.0]:
			Art.line(canvas, center + Vector2(sx * 27.0, 27.0) * s, center + Vector2(sx * 27.0, -24.0) * s, wood, 2.2 * s)
		for yy in [-24.0, -6.0, 14.0]:
			Art.line(canvas, center + Vector2(-27, yy) * s, center + Vector2(27, yy) * s, Color(wood, 0.9), 1.8 * s)
		Art.poly(canvas, [center + Vector2(-27, 14) * s, center + Vector2(27, 27) * s, center + Vector2(27, 38) * s, center + Vector2(-27, 25) * s], Color(0.32, 0.33, 0.28, 0.8))
		Art.line(canvas, center + Vector2(-27, 27.0) * s, center + Vector2(27, 15.0) * s, Color(wood, 0.75), 1.6 * s)
	if bool(st.get("is_spawner", false)) and faction != player_faction and not is_core:
		var mc := center + Vector2(0, -50.0) * s + Vector2(0, sin(time * 2.1) * 1.4)
		Art.poly(canvas, Art.diamond(mc, 6.0, 8.0), Color(0.12, 0.075, 0.065, 0.9))
		Art.polyline(canvas, Art.diamond(mc, 6.0, 8.0), Color(C_ENEMY, 0.9), 1.4, true)
		Art.circle(canvas, mc, 2.0 + pulse * 0.4, Color(C_ENEMY, 0.9))
	_flag(canvas, center + Vector2(34.0, 22.0) * s, team_col, 0.8)
	if show_ui:
		var bar_w := 72.0 * s
		var bar_h := 5.0 * s
		var bar_y := center.y + 43.0 * s
		Art.rrect(canvas, Vector2(center.x, bar_y + bar_h * 0.5), bar_w + 4.0, bar_h + 4.0, 1.0, Color(0.03, 0.035, 0.028, 0.9), Color(0.4, 0.36, 0.28, 0.7), 1.0)
		var ratio: float = clampf(float(st.hp) / float(st.max_hp), 0.0, 1.0)
		var hp_col := Color("#8a9a77") if faction == player_faction else Color("#a15f51")
		if ratio <= 0.3:
			hp_col = Color("#9a5e4d")
		if ratio > 0.0:
			var fw: float = max(2.0, (bar_w - 2.0) * ratio)
			Art.rrect(canvas, Vector2(center.x - bar_w * 0.5 + 1.0 + fw * 0.5, bar_y + bar_h * 0.5), fw, bar_h - 1.0, 0.5, hp_col)
		if bool(st.get("under_construction", false)):
			_label(canvas, "施工中 · 还需 %d 回合" % int(st.build_left), Vector2(center.x, center.y - 52.0 * s), 13, Color("#c7b38b"))
		elif bool(st.get("is_spawner", false)) and faction != player_faction and not is_core:
			_label(canvas, "敌方祭坛", Vector2(center.x, center.y - 58.0 * s), 13, Color("#c68f7e"))

static func _sandbags(canvas: CanvasItem, start: Vector2, s: float, count: int = 5, dir: float = 1.0) -> void:
	for i in count:
		var p := start + Vector2(dir * float(i) * 10.0, sin(float(i) * 1.4) * 1.2) * s
		Art.rrect(canvas, p, 12.0 * s, 6.4 * s, 2.8 * s, Color("#6e634a", 0.95), Color(0.12, 0.1, 0.07, 0.65), 1.0 * s)
		Art.line(canvas, p + Vector2(-4.0, -1.2) * s, p + Vector2(4.0, -1.2) * s, Color("#8d8162", 0.35), 1.0 * s)

static func _s_core_h(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 沙袋阵地
	_sandbags(canvas, o + Vector2(-48, 26) * s, s, 5, 1.0)
	_sandbags(canvas, o + Vector2(-38, 33) * s, s, 5, 1.0)
	_sandbags(canvas, o + Vector2(9, 30) * s, s, 4, 1.0)
	# 后部烟囱与管线
	Art.rrect(canvas, o + Vector2(-26, -12) * s, 12.0 * s, 40.0 * s, 1.5 * s, Color("#3f433d", 0.96), Color(0.04, 0.05, 0.045, 0.85), 1.2 * s)
	Art.rrect(canvas, o + Vector2(-26, -35) * s, 14.0 * s, 5.0 * s, 1.2 * s, Color("#54564d", 0.95))
	for k in 3:
		var t := fposmod(time * 0.08 + float(k) * 0.33, 1.0)
		Art.circle(canvas, o + Vector2(-26.0 + sin(t * 4.0 + k) * 5.0, -42.0 - t * 34.0) * s, (4.0 + t * 8.0) * s, Color(0.42, 0.43, 0.39, 0.12 * (1.0 - t) * 1.8))
	Art.line(canvas, o + Vector2(-32, 8) * s, o + Vector2(-44, 12) * s, Color("#4b4e47", 0.9), 2.2 * s)
	Art.line(canvas, o + Vector2(-44, 12) * s, o + Vector2(-44, 26) * s, Color("#4b4e47", 0.9), 2.2 * s)
	# 主体掩体：铁灰色装甲指挥所
	Art.rrect(canvas, o + Vector2(0, 8) * s, 68.0 * s, 40.0 * s, 3.0 * s, Color("#3a403b", 0.97), Color(0.045, 0.055, 0.05, 0.9), 1.8 * s)
	Art.poly(canvas, [o + Vector2(-34, -12) * s, o + Vector2(-22, -24) * s, o + Vector2(22, -24) * s, o + Vector2(34, -12) * s], Color("#4c524a", 0.96))
	Art.polyline(canvas, [o + Vector2(-34, -12) * s, o + Vector2(-22, -24) * s, o + Vector2(22, -24) * s, o + Vector2(34, -12) * s], Color(0.06, 0.07, 0.06, 0.85), 1.6 * s)
	Art.line(canvas, o + Vector2(-34, -12) * s, o + Vector2(34, -12) * s, Color(0.06, 0.07, 0.06, 0.75), 1.6 * s)
	# 顶部指挥塔
	Art.rrect(canvas, o + Vector2(2, -30) * s, 28.0 * s, 18.0 * s, 2.0 * s, Color("#3f4640", 0.97), Color(0.04, 0.05, 0.045, 0.9), 1.5 * s)
	Art.rrect(canvas, o + Vector2(3, -30) * s, 18.0 * s, 6.0 * s, 1.0 * s, Color(C_IRON, 0.85))
	Art.ellipse(canvas, o + Vector2(3.0, -30.0) * s, 5.0 * s, 1.6 * s, Color(C_LENS, 0.6))
	Art.line(canvas, o + Vector2(10, -39) * s, o + Vector2(14, -57) * s, Color("#646a61", 0.95), 1.7 * s)
	Art.circle(canvas, o + Vector2(14, -58) * s, 1.8 * s, Color(C_LENS, 0.55 + 0.2 * pulse_of(time)))
	# 正面大门与标语牌
	Art.rrect(canvas, o + Vector2(0, 16) * s, 28.0 * s, 22.0 * s, 1.5 * s, Color("#1c211d", 0.96), Color("#5a5140", 0.55), 1.2 * s)
	for i in 5:
		Art.line(canvas, o + Vector2(-13 + i * 6.5, 17) * s, o + Vector2(-13 + i * 6.5, 27) * s, Color("#2f3630", 0.9), 1.2 * s)
	Art.line(canvas, o + Vector2(0, 5) * s, o + Vector2(0, 27) * s, Color("#4b4435", 0.65), 1.4 * s)
	# 侧翼箱体与齿轮
	Art.rrect(canvas, o + Vector2(-25, 15) * s, 22.0 * s, 22.0 * s, 2.0 * s, Color("#3e433d", 0.96), Color(0.04, 0.05, 0.045, 0.85), 1.4 * s)
	Art.gear(canvas, o + Vector2(-25, 14) * s, 7.0 * s, Color("#7e7055", 0.9), 8, Color("#272720", 0.95), time * 0.06, 0.26)
	Art.rrect(canvas, o + Vector2(26, 16) * s, 16.0 * s, 20.0 * s, 1.5 * s, Color("#343a35", 0.96), Color(0.04, 0.05, 0.045, 0.85), 1.2 * s)
	for i in 3:
		Art.line(canvas, o + Vector2(20, 11 + i * 5.0) * s, o + Vector2(31, 11 + i * 5.0) * s, Color("#1e2420", 0.85), 1.2 * s)
	# 正面观察窗
	Art.rrect(canvas, o + Vector2(-12, -3) * s, 12.0 * s, 4.0 * s, 0.8 * s, Color(C_LENS, 0.35))
	Art.rrect(canvas, o + Vector2(9, -3) * s, 12.0 * s, 4.0 * s, 0.8 * s, Color(C_LENS, 0.28))
	# 外挂探照灯
	Art.line(canvas, o + Vector2(30, -18) * s, o + Vector2(37, -30) * s, Color("#5b6058", 0.9), 1.6 * s)
	Art.circle(canvas, o + Vector2(38, -32) * s, 3.0 * s, Color("#2a2e29", 0.95))
	Art.circle(canvas, o + Vector2(38.7, -32.4) * s, 1.4 * s, Color(C_LENS, 0.6))

static func pulse_of(time: float) -> float:
	return 0.5 + 0.5 * sin(time * 2.0)

static func _s_workshop_h(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 厂房：砖石基座与波纹铁皮
	Art.rrect(canvas, o + Vector2(0, 12) * s, 66.0 * s, 32.0 * s, 2.0 * s, Color("#3b3f38", 0.97), Color(0.04, 0.05, 0.045, 0.85), 1.7 * s)
	Art.rrect(canvas, o + Vector2(0, 14) * s, 60.0 * s, 10.0 * s, 1.0 * s, Color("#2a2e28", 0.55))
	# 锯齿屋顶
	for i in 2:
		var x := -25.0 + float(i) * 26.0
		Art.poly(canvas, [o + Vector2(x, -4) * s, o + Vector2(x + 15, -23) * s, o + Vector2(x + 28, -4) * s], Color("#4a4c43", 0.96))
		Art.poly(canvas, [o + Vector2(x + 15, -23) * s, o + Vector2(x + 28, -4) * s, o + Vector2(x + 22, -4) * s], Color("#33362f", 0.95))
		Art.line(canvas, o + Vector2(x, -4) * s, o + Vector2(x + 15, -23) * s, Color(0.55, 0.52, 0.43, 0.36), 1.4 * s)
		Art.line(canvas, o + Vector2(x + 15, -23) * s, o + Vector2(x + 28, -4) * s, Color(0.04, 0.05, 0.045, 0.8), 1.4 * s)
	# 烟囱与黑烟
	Art.rrect(canvas, o + Vector2(-26, -28) * s, 10.0 * s, 29.0 * s, 1.3 * s, Color("#45463e", 0.96), Color(0.04, 0.05, 0.045, 0.8), 1.2 * s)
	Art.rrect(canvas, o + Vector2(-26, -43) * s, 12.0 * s, 4.0 * s, 1.0 * s, Color("#55564b", 0.95))
	for k in 3:
		var t := fposmod(time * 0.075 + float(k) * 0.33, 1.0)
		Art.circle(canvas, o + Vector2(-26.0 + sin(t * 3.5 + k) * 7.0, -49.0 - t * 30.0) * s, (4.0 + t * 7.0) * s, Color(0.32, 0.33, 0.31, 0.16 * (1.0 - t) * 1.7))
	# 卷帘门与暖光
	Art.rrect(canvas, o + Vector2(17, 15) * s, 18.0 * s, 22.0 * s, 1.2 * s, Color("#1b201d", 0.97), Color("#4e483a", 0.6), 1.2 * s)
	for i in 4:
		Art.line(canvas, o + Vector2(9, 5 + i * 5.0) * s, o + Vector2(25, 5 + i * 5.0) * s, Color("#3a3f37", 0.8), 1.2 * s)
	Art.rrect(canvas, o + Vector2(1, 3) * s, 14.0 * s, 8.0 * s, 1.0 * s, Color(C_LENS, 0.26))
	Art.line(canvas, o + Vector2(-6, 3) * s, o + Vector2(8, 3) * s, Color("#1a1e1a", 0.9), 1.4 * s)
	# 齿轮招牌与工具
	Art.gear(canvas, o + Vector2(-13, 4) * s, 8.0 * s, Color("#857457", 0.9), 8, Color("#23251f", 0.95), time * 0.08, 0.26)
	Art.line(canvas, o + Vector2(-34, 22) * s, o + Vector2(-42, 30) * s, Color("#5e5b4e", 0.8), 2.0 * s)
	Art.rrect(canvas, o + Vector2(-44, 23) * s, 10.0 * s, 8.0 * s, 1.0 * s, Color(C_WOOD, 0.85))

static func _s_heavy_h(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 后方高炉与烟囱
	Art.rrect(canvas, o + Vector2(-27, -10) * s, 16.0 * s, 44.0 * s, 1.5 * s, Color("#3e413b", 0.95), Color(0.04, 0.05, 0.045, 0.8), 1.2 * s)
	Art.rrect(canvas, o + Vector2(-27, -35) * s, 12.0 * s, 8.0 * s, 1.0 * s, Color(C_FIRE, 0.35))
	Art.line(canvas, o + Vector2(-27, -39) * s, o + Vector2(-30, -62) * s, Color("#3e413b", 0.95), 8.0 * s)
	for k in 2:
		var t := fposmod(time * 0.07 + float(k) * 0.5, 1.0)
		Art.circle(canvas, o + Vector2(-31.0 + sin(t * 3.0) * 5.0, -64.0 - t * 26.0) * s, (4.0 + t * 7.0) * s, Color(0.34, 0.33, 0.3, 0.16 * (1.0 - t) * 1.6))
	# 龙门架
	Art.line(canvas, o + Vector2(-20, 24) * s, o + Vector2(-20, -28) * s, Color("#56574d", 0.95), 4.2 * s)
	Art.line(canvas, o + Vector2(24, 24) * s, o + Vector2(24, -28) * s, Color("#56574d", 0.95), 4.2 * s)
	Art.line(canvas, o + Vector2(-26, -28) * s, o + Vector2(29, -28) * s, Color("#626256", 0.95), 5.0 * s)
	Art.line(canvas, o + Vector2(-20, 12) * s, o + Vector2(24, 22) * s, Color("#45473e", 0.9), 2.2 * s)
	Art.line(canvas, o + Vector2(24, 12) * s, o + Vector2(-20, 22) * s, Color("#45473e", 0.9), 2.2 * s)
	# 吊钩
	Art.line(canvas, o + Vector2(14, -26) * s, o + Vector2(14, -12) * s, Color("#7f7868", 0.8), 1.4 * s)
	Art.arc(canvas, o + Vector2(14, -8) * s, 4.2 * s, -1.0, 2.3, Color("#8d8675", 0.85), 2.0 * s)
	# 平台与巨炮
	Art.rrect(canvas, o + Vector2(0, 18) * s, 58.0 * s, 15.0 * s, 2.0 * s, Color("#3b3e37", 0.96), Color(0.04, 0.05, 0.045, 0.85), 1.4 * s)
	var a := o + Vector2(-10, 6) * s
	var b := o + Vector2(33, -11) * s
	Art.line(canvas, a, b, Color(C_IRON, 0.95), 12.0 * s)
	Art.line(canvas, a, b, Color("#4a4e47", 0.96), 8.4 * s)
	Art.line(canvas, a.lerp(b, 0.2), a.lerp(b, 0.94), Color(C_STEEL_HI, 0.32), 2.2 * s)
	Art.circle(canvas, a, 9.5 * s, Color("#3c3f38", 0.96))
	Art.circle(canvas, a, 4.4 * s, Color("#7f7358", 0.9))
	Art.circle(canvas, b, 6.6 * s, Color(C_IRON, 0.97))
	Art.ring(canvas, b, 6.6 * s, Color("#69685b", 0.8), 1.6 * s)
	Art.circle(canvas, b, 3.4 * s, Color(0.025, 0.03, 0.028, 0.9))
	# 弹药箱与工字钢
	for i in 2:
		Art.rrect(canvas, o + Vector2(-28 + i * 8.0, 18) * s, 7.0 * s, 12.0 * s, 1.2 * s, Color("#6d5b41", 0.88))
	for i in 3:
		Art.line(canvas, o + Vector2(25 + i * 4.0, 28) * s, o + Vector2(25 + i * 4.0, 15) * s, Color("#56564c", 0.7), 1.3 * s)
	_sandbags(canvas, o + Vector2(-14, 31) * s, s, 4, 1.0)

static func _s_gun_emplacement(canvas: CanvasItem, o: Vector2, s: float, time: float, dir: float) -> void:
	# 沙袋掩体与炮位
	_sandbags(canvas, o + Vector2(-42, 18) * s, s, 4, 1.0)
	_sandbags(canvas, o + Vector2(-38, 25) * s, s, 4, 1.0)
	_sandbags(canvas, o + Vector2(10 * dir, 28) * s, s * (1.0 if dir > 0.0 else -1.0), 4, 1.0)
	Art.circle(canvas, o + Vector2(0, 15) * s, 23.0 * s, Color("#2c302b", 0.95))
	Art.rrect(canvas, o + Vector2(0, 13) * s, 30.0 * s, 14.0 * s, 2.0 * s, Color("#444840", 0.96), Color(0.04, 0.05, 0.045, 0.85), 1.4 * s)
	# 炮塔与防盾
	Art.poly(canvas, [o + Vector2(-16, 2) * s, o + Vector2(-12, -14) * s, o + Vector2(12, -14) * s, o + Vector2(16, 2) * s], Color("#4c5047", 0.96))
	Art.polyline(canvas, [o + Vector2(-16, 2) * s, o + Vector2(-12, -14) * s, o + Vector2(12, -14) * s, o + Vector2(16, 2) * s], Color(0.05, 0.06, 0.05, 0.85), 1.5 * s, true)
	Art.rrect(canvas, o + Vector2(0, -17) * s, 20.0 * s, 8.0 * s, 1.5 * s, Color("#5a5d52", 0.95), Color(0.04, 0.05, 0.045, 0.85), 1.2 * s)
	Art.ellipse(canvas, o + Vector2(4.0 * dir, -17.0) * s, 3.0 * s, 1.2 * s, Color(C_LENS, 0.65))
	for yy in [-10.0, -2.0]:
		var a := o + Vector2(8.0 * dir, yy - 4.0) * s
		var b := o + Vector2(38.0 * dir, yy - 7.0) * s
		Art.line(canvas, a, b, Color(C_IRON, 0.97), 6.4 * s)
		Art.line(canvas, a, b, Color("#4b4f47", 0.95), 3.8 * s)
		Art.line(canvas, a.lerp(b, 0.2), b, Color(C_STEEL_HI, 0.28), 1.2 * s)
		Art.circle(canvas, b, 3.6 * s, Color("#383c35", 0.95))
		Art.circle(canvas, b, 1.8 * s, Color(0.025, 0.03, 0.028, 0.95))
	# 弹壳与弹药箱
	for i in 3:
		Art.line(canvas, o + Vector2(-18 + i * 4.0, 25) * s, o + Vector2(-15 + i * 4.0, 21) * s, Color("#8c7852", 0.8), 1.6 * s)
	Art.rrect(canvas, o + Vector2(-20, 14) * s + Vector2(0, 8) * s, 9.0 * s, 7.0 * s, 1.0 * s, Color("#6b5a41", 0.85))

static func _s_repair_h(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	Art.rrect(canvas, o + Vector2(0, 14) * s, 58.0 * s, 29.0 * s, 2.0 * s, Color("#3c4039", 0.97), Color(0.04, 0.05, 0.045, 0.85), 1.6 * s)
	# 帆布顶棚
	Art.poly(canvas, [o + Vector2(-32, -1) * s, o + Vector2(-18, -16) * s, o + Vector2(15, -18) * s, o + Vector2(32, -2) * s], Color("#555741", 0.95))
	Art.poly(canvas, [o + Vector2(-32, -1) * s, o + Vector2(-18, -16) * s, o + Vector2(-5, -16) * s, o + Vector2(-20, -1) * s], Color("#64654c", 0.8))
	Art.line(canvas, o + Vector2(-32, -1) * s, o + Vector2(32, -2) * s, Color(0.05, 0.06, 0.05, 0.85), 1.4 * s)
	# 顶棚绳索与支杆
	for x in [-31.0, 31.0]:
		Art.line(canvas, o + Vector2(x, 18) * s, o + Vector2(x * 0.96, -8) * s, Color("#5d5c4d", 0.8), 1.6 * s)
	# 维修标志：暗红圆环中的扳手
	Art.circle(canvas, o + Vector2(0, 6) * s, 14.0 * s, Color("#2c302b", 0.95))
	Art.ring(canvas, o + Vector2(0, 6) * s, 14.0 * s, Color("#7e6e54", 0.75), 1.4 * s)
	Art.line(canvas, o + Vector2(-6, 11) * s, o + Vector2(6, 1) * s, Color("#b6aa8c", 0.9), 3.2 * s)
	Art.arc(canvas, o + Vector2(7.2, -0.8) * s, 4.0 * s, 0.3, 2.3, Color("#b6aa8c", 0.9), 2.8 * s)
	Art.rrect(canvas, o + Vector2(0, 6) * s, 3.0 * s, 3.0 * s, 1.0 * s, Color(C_IRON, 0.6))
	# 气罐、工具箱与焊花
	Art.rrect(canvas, o + Vector2(-22, 10) * s, 7.0 * s, 20.0 * s, 2.0 * s, Color("#4c5047", 0.95), Color(0.04, 0.05, 0.045, 0.85), 1.0 * s)
	Art.rrect(canvas, o + Vector2(-22, -1) * s, 4.0 * s, 4.0 * s, 1.0 * s, Color("#827357", 0.8))
	Art.rrect(canvas, o + Vector2(20, 16) * s, 14.0 * s, 11.0 * s, 1.2 * s, Color("#6a5941", 0.9))
	Art.line(canvas, o + Vector2(24, 24) * s, o + Vector2(30, 28) * s, Color("#59574a", 0.9), 2.6 * s)
	Art.circle(canvas, o + Vector2(30.5, 28.5) * s, 1.6 + 0.6 * sin(time * 5.0), Color(C_LENS, 0.75))
	Art.arc(canvas, o + Vector2(30.5, 28.5) * s, 6.0, time * 2.4, time * 2.4 + 1.2, Color(0.9, 0.75, 0.45, 0.35), 1.0)

static func _s_core_e(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 石质祭台与根系
	Art.ellipse(canvas, o + Vector2(0, 24) * s, 39.0 * s, 14.0 * s, Color("#293229", 0.95))
	Art.polyline(canvas, Art.ellipse_poly(o + Vector2(0, 24) * s, 39.0 * s, 14.0 * s), Color("#807862", 0.35), 1.4 * s, true)
	for i in 6:
		var ang := -2.8 + float(i) * 0.56
		var a := Vector2(cos(ang) * 20.0, 22.0 + sin(ang) * 7.0) * s + o
		var b := Vector2(cos(ang) * 41.0, 26.0 + sin(ang) * 10.0) * s + o
		Art.line(canvas, a, b, Color(C_BARK_LO, 0.95), 4.4 * s)
		Art.line(canvas, a, b, Color(C_BARK, 0.6), 1.5 * s)
	# 主干（扭曲古树）
	Art.poly(canvas, [o + Vector2(-18, 25) * s, o + Vector2(-14, -8) * s, o + Vector2(-8, -18) * s, o + Vector2(6, -15) * s, o + Vector2(14, 2) * s, o + Vector2(19, 25) * s], Color(C_BARK, 0.98))
	Art.poly(canvas, [o + Vector2(-18, 25) * s, o + Vector2(-14, -8) * s, o + Vector2(-8, -18) * s, o + Vector2(-2, -9) * s, o + Vector2(-4, 25) * s], Color(C_BARK_LO, 0.78))
	Art.line(canvas, o + Vector2(7, -6) * s, o + Vector2(11, 22) * s, Color(C_WOOD_HI, 0.32), 1.7 * s)
	Art.line(canvas, o + Vector2(-8, 2) * s, o + Vector2(-11, 21) * s, Color(C_WOOD_HI, 0.24), 1.4 * s)
	# 圣树之心：暗金与幽绿
	var pulse := 0.5 + 0.5 * sin(time * 1.8)
	Art.circle(canvas, o + Vector2(0, 4) * s, 10.2 * s, Color("#20291f", 0.95))
	Art.arc(canvas, o + Vector2(0, 4) * s, 8.2 * s, -2.5, 0.6, Color("#b5aa7c", 0.65), 1.8 * s)
	Art.arc(canvas, o + Vector2(0, 4) * s, 5.8 * s, 0.6, 3.5, Color(C_MAGIC, 0.55), 1.5 * s)
	Art.circle(canvas, o + Vector2(0, 4) * s, 2.8 * s + pulse * 0.5, Color(0.77, 0.82, 0.68, 0.8))
	# 枝干
	var branches := [
		[Vector2(-9, -7), Vector2(-25, -26), Vector2(-36, -44)],
		[Vector2(9, -7), Vector2(27, -29), Vector2(38, -46)],
		[Vector2(-5, -14), Vector2(-18, -38), Vector2(-20, -56)],
		[Vector2(5, -12), Vector2(12, -38), Vector2(18, -58)],
		[Vector2(-16, 3), Vector2(-39, 2), Vector2(-48, 10)],
		[Vector2(16, 3), Vector2(40, 0), Vector2(49, 8)]
	]
	for b in branches:
		Art.polyline(canvas, Art.bezier_pts(o + (b[0] as Vector2) * s, o + (b[1] as Vector2) * s, o + (b[2] as Vector2) * s, 9), Color(C_BARK, 0.95), 4.2 * s)
	# 树冠：厚重暗绿
	var canopy := [Vector2(-27, -35), Vector2(27, -38), Vector2(0, -52), Vector2(-12, -30), Vector2(14, -29), Vector2(-38, -48), Vector2(39, -51), Vector2(-18, -62), Vector2(20, -64)]
	for i in canopy.size():
		var cp: Vector2 = o + (canopy[i] as Vector2) * s
		var rx := (13.0 if i < 5 else 10.0) * s
		Art.ellipse(canvas, cp, rx * 1.08, rx * 0.8, Color("#1d2a20", 0.93), float(i) * 0.5)
		Art.ellipse(canvas, cp + Vector2(-rx * 0.22, -rx * 0.25), rx * 0.6, rx * 0.42, Color("#364631", 0.7), float(i) * 0.5 - 0.2)
		Art.ellipse(canvas, cp + Vector2(-rx * 0.4, -rx * 0.4), rx * 0.2, rx * 0.12, Color("#7e8766", 0.32), 0.2)
	# 垂藤与微光
	for i in 3:
		var x := -20.0 + i * 20.0
		Art.line(canvas, o + Vector2(x, -18) * s, o + Vector2(x + sin(time * 0.7 + i) * 1.6, 2) * s, Color("#3e4d35", 0.75), 1.3 * s)
		for j in 2:
			var t := fposmod(time * 0.16 + float(i) * 0.3 + float(j) * 0.5, 1.0)
			Art.circle(canvas, o + Vector2(x + 5 + i * 2, -6 - t * 28.0) * s, 1.2 * s, Color(0.82, 0.77, 0.56, 0.5 * (1.0 - t * 0.5)))
	# 缠绕在根部的石灯
	for sx in [-1.0, 1.0]:
		Art.rrect(canvas, o + Vector2(sx * 28.0, 20.0) * s, 7.0 * s, 11.0 * s, 1.0 * s, Color("#5f5d50", 0.9))
		Art.rrect(canvas, o + Vector2(sx * 28.0, 17.0) * s, 3.6 * s, 4.6 * s, 0.6 * s, Color(C_MAGIC, 0.42 + pulse * 0.25))

static func _s_altar_e(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 苔藓石环
	Art.ellipse(canvas, o + Vector2(0, 22) * s, 37.0 * s, 14.0 * s, Color("#283229", 0.95))
	Art.polyline(canvas, Art.ellipse_poly(o + Vector2(0, 22) * s, 36.0 * s, 13.0 * s), Color("#7e7863", 0.5), 1.6 * s, true)
	Art.polyline(canvas, Art.ellipse_poly(o + Vector2(0, 22) * s, 25.0 * s, 9.0 * s), Color(0.55, 0.55, 0.48, 0.25), 1.2 * s, true)
	# 立石
	var stones := [Vector2(-29, 3), Vector2(-15, -6), Vector2(15, -6), Vector2(29, 3)]
	for i in stones.size():
		var c: Vector2 = o + (stones[i] as Vector2) * s
		var h := (23.0 if i % 2 == 0 else 30.0) * s
		var w := 10.5 * s
		Art.poly(canvas, [c + Vector2(-w, 17 * s), c + Vector2(-w * 0.72, -h * 0.55), c + Vector2(-w * 0.15, -h), c + Vector2(w * 0.76, -h * 0.5), c + Vector2(w, 17 * s)], Color("#5a5e55", 0.96))
		Art.poly(canvas, [c + Vector2(-w, 17 * s), c + Vector2(-w * 0.72, -h * 0.55), c + Vector2(-w * 0.15, -h), c + Vector2(-w * 0.12, 17 * s)], Color("#73776b", 0.72))
		Art.polyline(canvas, [c + Vector2(-w, 17 * s), c + Vector2(-w * 0.72, -h * 0.55), c + Vector2(-w * 0.15, -h), c + Vector2(w * 0.76, -h * 0.5), c + Vector2(w, 17 * s)], Color(0.07, 0.08, 0.07, 0.8), 1.3 * s)
		# 苔藓
		Art.ellipse(canvas, c + Vector2(0, 12) * s, w * 0.85, 3.2 * s, Color(C_MOSS, 0.55))
		Art.line(canvas, c + Vector2(0, -h * 0.52), c + Vector2(0, 5 * s), Color(C_MAGIC, 0.26 + 0.1 * sin(time * 1.5 + i)), 1.5 * s)
		Art.arc(canvas, c + Vector2(0, -h * 0.52) * s, 3.0 * s, -2.2, 0.9, Color(C_MAGIC, 0.6), 1.2 * s)
	# 中央月石
	var bob := sin(time * 1.4) * 2.0
	var sc := o + Vector2(0, -17 + bob) * s
	Art.circle(canvas, sc, 20.0 * s, Color(0.28, 0.3, 0.26, 0.06))
	Art.arc(canvas, sc, 14.0 * s, -2.6, -0.5, Color("#c0b592", 0.6), 2.2 * s)
	Art.arc(canvas, sc, 16.0 * s + sin(time * 1.6) * 1.0, time * 0.4, time * 0.4 + 1.9, Color(C_MAGIC2, 0.48), 1.6 * s)
	Art.poly(canvas, Art.star(sc, 6.0 * s, 2.4 * s, 4, 0.0), Color("#b7b09d", 0.85))
	Art.circle(canvas, sc, 2.0 * s, Color(0.84, 0.85, 0.78, 0.8))
	# 苔藓与野草
	for i in 3:
		_tuft(canvas, o + Vector2(-28 + i * 28.0, 27) * s, Color(C_MOSS, 0.6), 0.8)

static func _s_grove_e(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 两株古树形成拱门
	for side in [-1.0, 1.0]:
		var x: float = 24.0 * float(side)
		Art.poly(canvas, [o + Vector2(x - 9.0 * side, 27) * s, o + Vector2(x - 5.0 * side, -8) * s, o + Vector2(x + 8.0 * side, -22) * s, o + Vector2(x + 14.0 * side, 27) * s], Color(C_BARK if side < 0.0 else C_BARK_LO, 0.96))
		Art.line(canvas, o + Vector2(x, -6) * s, o + Vector2(x, 23) * s, Color(C_WOOD_HI, 0.28), 1.6 * s)
		for i in 4:
			var t := float(i) / 3.0
			var a := o + Vector2(x * 0.78, -17.0 - t * 12.0) * s
			var b := o + Vector2(float(side) * (33.0 + t * 14.0), -29.0 - t * 15.0) * s
			Art.line(canvas, a, b, Color(C_BARK, 0.9), 3.2 * s)
	# 中央拱形树干与树洞
	Art.poly(canvas, [o + Vector2(-17, 27) * s, o + Vector2(-12, -10) * s, o + Vector2(0, -28) * s, o + Vector2(12, -10) * s, o + Vector2(17, 27) * s, o + Vector2(10, 27) * s, o + Vector2(8, 2) * s, o + Vector2(0, -5) * s, o + Vector2(-8, 2) * s, o + Vector2(-10, 27) * s], Color(C_BARK, 0.98))
	Art.poly(canvas, [o + Vector2(-8, 27) * s, o + Vector2(-6, 2) * s, o + Vector2(0, -3) * s, o + Vector2(6, 2) * s, o + Vector2(8, 27) * s], Color("#131a14", 0.96))
	Art.ellipse(canvas, o + Vector2(0, 13) * s, 6.0 * s, 14.0 * s, Color(C_MAGIC, 0.10 + 0.06 * sin(time * 1.7)))
	Art.arc(canvas, o + Vector2(0, 8) * s, 6.8 * s, 0.15, PI - 0.15, Color(C_MAGIC, 0.45), 1.6 * s)
	# 树冠
	var parts := [Vector2(-30, -29), Vector2(30, -31), Vector2(-16, -40), Vector2(15, -42), Vector2(0, -49), Vector2(-34, -18), Vector2(34, -20)]
	for i in parts.size():
		var cp: Vector2 = o + (parts[i] as Vector2) * s
		var rx := (13.0 if i < 2 else 11.0) * s
		Art.ellipse(canvas, cp, rx * 1.08, rx * 0.8, Color("#1d2a20", 0.92), float(i) * 0.4)
		Art.ellipse(canvas, cp + Vector2(-rx * 0.22, -rx * 0.22), rx * 0.6, rx * 0.4, Color("#34452f", 0.65), float(i) * 0.4)
	# 垂灯
	for i in 3:
		var x2 := -24.0 + i * 24.0
		var ly := -12.0 + sin(time * 1.2 + i) * 1.2
		Art.line(canvas, o + Vector2(x2, -27) * s, o + Vector2(x2, ly) * s, Color("#3f4a36", 0.75), 1.2 * s)
		Art.circle(canvas, o + Vector2(x2, ly + 3) * s, 3.2 * s, Color(C_LENS, 0.15))
		Art.circle(canvas, o + Vector2(x2, ly + 3) * s, 1.7 * s, Color("#b9ab7b", 0.75))
	_sandbags(canvas, o + Vector2(-33, 30) * s, s, 2, 1.0)

static func _s_tower_e(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	Art.ellipse(canvas, o + Vector2(0, 24) * s, 26.0 * s, 9.0 * s, Color("#262f27", 0.95))
	Art.polyline(canvas, Art.ellipse_poly(o + Vector2(0, 24) * s, 26.0 * s, 9.0 * s), Color("#807862", 0.4), 1.3 * s, true)
	var body := [o + Vector2(-12, 24) * s, o + Vector2(-7, -16) * s, o + Vector2(0, -29) * s, o + Vector2(7, -16) * s, o + Vector2(12, 24) * s]
	Art.poly(canvas, body, Color("#525a52", 0.97))
	Art.poly(canvas, [o + Vector2(-12, 24) * s, o + Vector2(-7, -16) * s, o + Vector2(0, -29) * s, o + Vector2(-1, 24) * s], Color("#737b6e", 0.68))
	Art.polyline(canvas, body, Color(0.06, 0.07, 0.06, 0.85), 1.5 * s, true)
	# 砖石与木梁
	for i in 3:
		var y := 15.0 - float(i) * 12.0
		Art.line(canvas, o + Vector2(-5.2 + i * 0.4, y) * s, o + Vector2(5.4 - i * 0.4, y) * s, Color("#2c322b", 0.75), 1.2 * s)
		Art.rrect(canvas, o + Vector2(0, y - 5.0) * s, 3.4 * s, 5.2 * s, 1.0 * s, Color(C_LENS, 0.22))
	# 扶壁与藤蔓
	Art.line(canvas, o + Vector2(-12, 22) * s, o + Vector2(-21, 4) * s, Color("#4c544c", 0.9), 2.0 * s)
	Art.line(canvas, o + Vector2(12, 22) * s, o + Vector2(21, 4) * s, Color("#4c544c", 0.9), 2.0 * s)
	for i in 3:
		Art.line(canvas, o + Vector2(-10 + i * 4.0, 20) * s, o + Vector2(-7 + i * 5.0, 4) * s, Color(C_MOSS, 0.32), 1.4 * s)
	# 顶部晶体与星环
	var bob := sin(time * 1.5) * 1.0
	var tc := o + Vector2(0, -37 + bob) * s
	Art.circle(canvas, tc, 13.0 * s, Color(C_MAGIC2, 0.07))
	Art.poly(canvas, [tc + Vector2(0, -14) * s, tc + Vector2(8, 0) * s, tc + Vector2(3, 11) * s, tc + Vector2(-4, 11) * s, tc + Vector2(-8, 0) * s], Color("#8d939b"))
	Art.poly(canvas, [tc + Vector2(0, -14) * s, tc + Vector2(8, 0) * s, tc + Vector2(2, 2) * s], Color("#c3c5c0"))
	Art.poly(canvas, [tc + Vector2(0, -14) * s, tc + Vector2(2, 2) * s, tc + Vector2(-8, 0) * s], Color("#5c636a"))
	Art.arc(canvas, tc, 16.0 * s, time * 0.5, time * 0.5 + 1.8, Color(C_MAGIC2, 0.45), 1.4 * s)
	Art.arc(canvas, tc, 20.0 * s, -time * 0.4 + 1.0, -time * 0.4 + 2.6, Color(C_MAGIC, 0.28), 1.0 * s)
	Art.circle(canvas, tc + Vector2(cos(time * 0.8) * 18.0, sin(time * 0.8) * 6.0 - 3.0) * s, 1.8 * s, Color("#b7b1bd", 0.6))

static func _s_fountain_e(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 石砌水池
	Art.ellipse(canvas, o + Vector2(0, 16) * s, 38.0 * s, 18.0 * s, Color("#444a42", 0.95))
	Art.ellipse(canvas, o + Vector2(0, 14) * s, 34.0 * s, 15.0 * s, Color("#646a5f", 0.9))
	Art.ellipse(canvas, o + Vector2(0, 15) * s, 29.0 * s, 11.4 * s, Color("#1f3a37", 0.96))
	Art.ellipse(canvas, o + Vector2(-4, 13) * s, 19.0 * s, 5.6 * s, Color("#3e5c54", 0.7))
	Art.ellipse(canvas, o + Vector2(-9, 11) * s, 8.0 * s, 2.2 * s, Color("#9eb3a2", 0.35))
	for i in 6:
		var ang := TAU * float(i) / 6.0 + 0.3
		Art.circle(canvas, o + Vector2(cos(ang) * 31.0, 14.0 + sin(ang) * 14.0) * s, 2.2 * s, Color("#8b8b78", 0.55))
	# 苔藓与石块
	for i in 4:
		Art.ellipse(canvas, o + Vector2(-30 + i * 19.0, 28.0) * s, 10.0 * s, 3.0 * s, Color(C_MOSS, 0.38))
	# 背后月牙石雕
	Art.arc(canvas, o + Vector2(0, -8) * s, 22.0 * s, -2.55, -0.55, Color("#7f877e", 0.95), 5.0 * s)
	Art.arc(canvas, o + Vector2(0, -8) * s, 22.0 * s, -2.35, -0.75, Color(C_MAGIC2, 0.28), 1.3 * s)
	# 池中莲花与幽光
	var bob := sin(time * 1.6) * 1.0
	var lc := o + Vector2(0, 10 + bob) * s
	for i in 6:
		var a := TAU * float(i) / 6.0
		Art.ellipse(canvas, lc + Vector2(cos(a) * 7.4, sin(a) * 3.0) * s, 5.8 * s, 2.2 * s, Color("#607f6a") if i % 2 == 0 else Color("#8ba092"), a)
	Art.circle(canvas, lc, 3.3 * s, Color("#b9ad82"))
	Art.circle(canvas, lc, 1.5 * s, Color("#d7d1b7"))
	for i in 3:
		var t := fposmod(time * 0.18 + float(i) * 0.33, 1.0)
		Art.circle(canvas, lc + Vector2(sin(t * 4.0 + i) * 14.0, -t * 32.0) * s, 1.2 * s, Color(0.72, 0.8, 0.72, 0.45 * (1.0 - t * 0.4)))
	# 芦苇
	for i in 3:
		var x := -30.0 + i * 27.0
		tuft_static(canvas, o + Vector2(x, 29) * s, Color(C_MOSS, 0.6), s * 0.8)

# ---------------------------------------------------------------------------
# 人类远征军：近未来基地与星辉枢纽
# ---------------------------------------------------------------------------

static func _s_platform(canvas: CanvasItem, o: Vector2, s: float, w: float, h: float) -> void:
	Art.ellipse(canvas, o + Vector2(0, 26) * s, 40.0 * s, 12.0 * s, Color(0.06, 0.075, 0.07, 0.95))
	Art.polyline(canvas, Art.ellipse_poly(o + Vector2(0, 24) * s, w, h), Color(C_TECH_HI, 0.25), 1.2 * s, true)
	for i in 4:
		Art.line(canvas, o + Vector2(-w * 0.7, 22 + i * 2.0) * s, o + Vector2(w * 0.7, 22 + i * 2.0) * s, Color(0.25, 0.3, 0.28, 0.16), 0.9 * s)
	# 底座细节：前缘铆钉、警示条、地脚灯与金属反光。
	for i in 7:
		var pa := PI * 0.1 + float(i) * PI * 0.125
		Art.circle(canvas, o + Vector2(cos(pa) * w * 0.84, 25.0 + sin(pa) * h * 0.82) * s, 1.1 * s, Color(C_TECH_HI, 0.30))
		Art.circle(canvas, o + Vector2(cos(pa) * w * 0.84 - 0.25, 25.0 + sin(pa) * h * 0.82 - 0.25) * s, 0.38 * s, Color(1.0, 0.94, 0.78, 0.45))
	for i in 4:
		Art.line(canvas, o + Vector2(-20.0 + float(i) * 10.0, 31.0) * s, o + Vector2(-15.0 + float(i) * 10.0, 36.0) * s, Color(C_AMBER, 0.22), 1.7 * s)
	Art.ellipse(canvas, o + Vector2(0, 25) * s, w * 0.88, h * 0.72, Color(C_AMBER, 0.035))
	Art.circle(canvas, o + Vector2(-w * 0.8, 18.0) * s, 1.3 * s, Color(C_GLOW, 0.48 + 0.16 * sin(o.x * 0.12)))
	Art.circle(canvas, o + Vector2(w * 0.8, 18.0) * s, 1.3 * s, Color(C_GLOW, 0.40 + 0.14 * sin(o.x * 0.12 + 1.4)))

static func _s_command_center(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	_s_platform(canvas, o, s, 40.0, 13.0)
	# 主体：预制装甲指挥舱
	Art.poly(canvas, [o + Vector2(-32, 14) * s, o + Vector2(-27, -12) * s, o + Vector2(17, -14) * s, o + Vector2(31, 4) * s, o + Vector2(30, 23) * s, o + Vector2(-28, 24) * s], Color(C_TECH, 0.98))
	Art.polyline(canvas, [o + Vector2(-32, 14) * s, o + Vector2(-27, -12) * s, o + Vector2(17, -14) * s, o + Vector2(31, 4) * s, o + Vector2(30, 23) * s, o + Vector2(-28, 24) * s], Color(0.035, 0.05, 0.045, 0.95), 1.8 * s, true)
	Art.poly(canvas, [o + Vector2(-27, -12) * s, o + Vector2(17, -14) * s, o + Vector2(22, -7) * s, o + Vector2(-30, -5) * s], Color(C_TECH_HI, 0.34))
	Art.poly(canvas, [o + Vector2(-28, 18) * s, o + Vector2(30, 17) * s, o + Vector2(30, 24) * s, o + Vector2(-28, 25) * s], Color(C_TECH_LO, 0.9))
	# 正面装甲门与照明
	Art.rrect(canvas, o + Vector2(-4, 10) * s, 20.0 * s, 22.0 * s, 2.0 * s, Color(0.06, 0.08, 0.075, 0.97), Color(C_TECH_HI, 0.38), 1.4 * s)
	for i in 3:
		Art.line(canvas, o + Vector2(-11 + i * 6.4, 3) * s, o + Vector2(-11 + i * 6.4, 18) * s, Color(C_TECH_HI, 0.16), 1.0 * s)
	Art.rrect(canvas, o + Vector2(-3.5, 0.5) * s, 8.0 * s, 2.0 * s, 0.6 * s, Color(C_AMBER, 0.62))
	# 侧翼集装箱与动力模块
	Art.rrect(canvas, o + Vector2(-28, 7) * s, 15.0 * s, 23.0 * s, 2.0 * s, Color(C_TECH_LO, 0.97), Color(C_TECH_HI, 0.25), 1.1 * s)
	Art.rrect(canvas, o + Vector2(25, 6) * s, 13.0 * s, 22.0 * s, 2.4 * s, Color(C_TECH_LO, 0.96), Color(C_TECH_HI, 0.25), 1.1 * s)
	for i in 3:
		Art.line(canvas, o + Vector2(20, 1 + i * 5.0) * s, o + Vector2(30, 1 + i * 5.0) * s, Color(C_GLOW, 0.35), 1.1 * s)
	# 顶部指挥塔与雷达
	Art.rrect(canvas, o + Vector2(-7, -24) * s, 24.0 * s, 20.0 * s, 2.0 * s, Color("#3a4645", 0.97), Color(0.035, 0.05, 0.045, 0.95), 1.5 * s)
	Art.rrect(canvas, o + Vector2(-7, -23) * s, 16.0 * s, 4.2 * s, 0.8 * s, Color(C_GLOW, 0.4))
	Art.rrect(canvas, o + Vector2(-7, -16) * s, 16.0 * s, 1.2 * s, 0.4 * s, Color(C_TECH_HI, 0.2))
	Art.line(canvas, o + Vector2(11, -32) * s, o + Vector2(13, -47) * s, Color(C_TECH_HI, 0.85), 1.5 * s)
	Art.circle(canvas, o + Vector2(13.2, -48) * s, 1.8 * s, Color(C_GLOW, 0.6 + 0.25 * sin(time * 2.0)))
	# 旋转雷达盘
	var dish_c := o + Vector2(13, -32) * s
	Art.line(canvas, o + Vector2(8, -40) * s, dish_c, Color(C_TECH_LO, 0.95), 2.4 * s)
	Art.ellipse(canvas, dish_c, 12.0 * s, 3.8 * s, Color(C_TECH_HI, 0.55), 0.3 + sin(time * 0.6) * 0.12)
	Art.ellipse(canvas, dish_c, 8.0 * s, 2.0 * s, Color(C_TECH_LO, 0.45), 0.3 + sin(time * 0.6) * 0.12)
	# 太阳能板与探照灯
	Art.poly(canvas, [o + Vector2(-43, -10) * s, o + Vector2(-30, -14) * s, o + Vector2(-27, -8) * s, o + Vector2(-41, -3) * s], Color("#273a3c", 0.9))
	Art.polyline(canvas, [o + Vector2(-43, -10) * s, o + Vector2(-30, -14) * s, o + Vector2(-27, -8) * s, o + Vector2(-41, -3) * s], Color(C_TECH_HI, 0.35), 1.1 * s, true)
	for i in 3:
		Art.line(canvas, o + Vector2(-41 + i * 4.6, -10.5 + i * 1.4) * s, o + Vector2(-38 + i * 4.6, -4.0 + i * 1.4) * s, Color(C_GLOW, 0.15), 0.9 * s)
	Art.line(canvas, o + Vector2(32, -20) * s, o + Vector2(38, -33) * s, Color(C_TECH_HI, 0.8), 1.5 * s)
	Art.circle(canvas, o + Vector2(39, -35) * s, 3.0 * s, Color(C_TECH_LO, 0.96))
	Art.circle(canvas, o + Vector2(39.8, -35.5) * s, 1.5 * s, Color(C_GLOW, 0.6))
	# 舱体上的编号和指示灯
	Art.line(canvas, o + Vector2(-22, 3) * s, o + Vector2(-14, 2.2) * s, Color(C_AMBER, 0.55), 2.0 * s)
	Art.line(canvas, o + Vector2(-22, 7) * s, o + Vector2(-14, 6.2) * s, Color(C_AMBER, 0.45), 1.4 * s)

static func _s_barracks(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	_s_platform(canvas, o, s, 37.0, 12.0)
	# 预制营房模块
	Art.poly(canvas, [o + Vector2(-32, 17) * s, o + Vector2(-29, -12) * s, o + Vector2(19, -16) * s, o + Vector2(29, -3) * s, o + Vector2(29, 21) * s, o + Vector2(-29, 23) * s], Color("#485351", 0.98))
	Art.polyline(canvas, [o + Vector2(-32, 17) * s, o + Vector2(-29, -12) * s, o + Vector2(19, -16) * s, o + Vector2(29, -3) * s, o + Vector2(29, 21) * s, o + Vector2(-29, 23) * s], Color(0.035, 0.05, 0.045, 0.95), 1.7 * s, true)
	Art.poly(canvas, [o + Vector2(-29, -12) * s, o + Vector2(19, -16) * s, o + Vector2(24, -8) * s, o + Vector2(-32, -5) * s], Color(C_TECH_HI, 0.3))
	for i in 4:
		Art.line(canvas, o + Vector2(-24 + i * 12.0, -10.0 - float(i % 2) * 2.0) * s, o + Vector2(-22 + i * 12.0, 7.0) * s, Color(0.05, 0.065, 0.06, 0.45), 1.3 * s)
	# 营房大门
	Art.rrect(canvas, o + Vector2(-9, 12) * s, 22.0 * s, 22.0 * s, 2.0 * s, Color(0.045, 0.06, 0.055, 0.96), Color(C_TECH_HI, 0.32), 1.3 * s)
	Art.rrect(canvas, o + Vector2(-9, 9) * s, 16.0 * s, 3.0 * s, 0.8 * s, Color(C_AMBER, 0.55))
	for i in 2:
		Art.line(canvas, o + Vector2(-16, 8 + i * 8.0) * s, o + Vector2(-2, 8 + i * 8.0) * s, Color(C_TECH_HI, 0.15), 1.0 * s)
	# 侧面窗与通风
	for i in 3:
		Art.rrect(canvas, o + Vector2(21, 0 + i * 6.0) * s, 8.0 * s, 3.2 * s, 0.8 * s, Color(C_GLOW, 0.3))
	Art.rrect(canvas, o + Vector2(-26, 4) * s, 10.0 * s, 17.0 * s, 1.8 * s, Color(C_TECH_LO, 0.95), Color(C_TECH_HI, 0.2), 1.0 * s)
	# 训练场灯与通讯桅杆
	Art.line(canvas, o + Vector2(24, -10) * s, o + Vector2(31, -36) * s, Color(C_TECH_HI, 0.75), 1.5 * s)
	Art.rrect(canvas, o + Vector2(31, -38) * s, 9.0 * s, 3.6 * s, 1.0 * s, Color(C_TECH_LO, 0.96), Color(C_AMBER, 0.4), 1.0 * s)
	Art.circle(canvas, o + Vector2(34, -37) * s, 1.2 * s, Color(C_GLOW, 0.5 + 0.3 * sin(time * 2.4)))
	Art.rrect(canvas, o + Vector2(17, -19) * s, 16.0 * s, 5.0 * s, 1.0 * s, Color(C_TECH_LO, 0.95))
	# 门口沙袋与物资箱
	_sandbags(canvas, o + Vector2(-47, 27) * s, s, 4, 1.0)
	Art.rrect(canvas, o + Vector2(33, 26) * s, 14.0 * s, 10.0 * s, 1.6 * s, Color("#544b37", 0.95), Color(0.045, 0.045, 0.035, 0.8), 1.0 * s)
	Art.line(canvas, o + Vector2(26, 25) * s, o + Vector2(40, 27) * s, Color(C_AMBER, 0.4), 1.0 * s)

static func _s_factory(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	_s_platform(canvas, o, s, 42.0, 13.0)
	# 重装厂房：开放式机库
	Art.poly(canvas, [o + Vector2(-38, 20) * s, o + Vector2(-36, -17) * s, o + Vector2(-18, -31) * s, o + Vector2(18, -27) * s, o + Vector2(35, -10) * s, o + Vector2(36, 22) * s], Color("#3d4a49", 0.98))
	Art.polyline(canvas, [o + Vector2(-38, 20) * s, o + Vector2(-36, -17) * s, o + Vector2(-18, -31) * s, o + Vector2(18, -27) * s, o + Vector2(35, -10) * s, o + Vector2(36, 22) * s], Color(0.035, 0.05, 0.045, 0.95), 1.8 * s, true)
	Art.poly(canvas, [o + Vector2(-36, -17) * s, o + Vector2(-18, -31) * s, o + Vector2(18, -27) * s, o + Vector2(30, -13) * s, o + Vector2(-35, -11) * s], Color(C_TECH_HI, 0.3))
	# 机库开口
	Art.poly(canvas, [o + Vector2(-22, 20) * s, o + Vector2(-22, -4) * s, o + Vector2(14, -8) * s, o + Vector2(24, 5) * s, o + Vector2(24, 21) * s], Color(0.035, 0.05, 0.045, 0.96))
	Art.polyline(canvas, [o + Vector2(-22, 20) * s, o + Vector2(-22, -4) * s, o + Vector2(14, -8) * s, o + Vector2(24, 5) * s, o + Vector2(24, 21) * s], Color(C_TECH_HI, 0.28), 1.4 * s, true)
	# 内部装配中的坦克轮廓
	Art.rrect(canvas, o + Vector2(-4, 13) * s, 30.0 * s, 9.0 * s, 3.2 * s, Color(C_TECH_LO, 0.95), Color(C_TECH_HI, 0.2), 1.0 * s)
	Art.rrect(canvas, o + Vector2(-5, 6) * s, 14.0 * s, 8.0 * s, 2.0 * s, Color(C_TECH, 0.95), Color(C_AMBER, 0.25), 1.0 * s)
	Art.line(canvas, o + Vector2(2, 5) * s, o + Vector2(17, 3) * s, Color(C_TECH_HI, 0.55), 2.0 * s)
	# 龙门吊
	Art.line(canvas, o + Vector2(-26, 18) * s, o + Vector2(-26, -19) * s, Color(C_TECH_LO, 0.96), 3.0 * s)
	Art.line(canvas, o + Vector2(-26, -19) * s, o + Vector2(28, -17) * s, Color(C_TECH_LO, 0.96), 3.0 * s)
	Art.line(canvas, o + Vector2(28, -17) * s, o + Vector2(28, 20) * s, Color(C_TECH_LO, 0.96), 3.0 * s)
	Art.line(canvas, o + Vector2(4, -17) * s, o + Vector2(4, -2) * s, Color(C_TECH_HI, 0.55), 1.3 * s)
	Art.circle(canvas, o + Vector2(4, 0) * s, 3.0 * s, Color(C_AMBER, 0.55))
	# 烟囱与散热
	Art.rrect(canvas, o + Vector2(-25, -26) * s, 8.0 * s, 14.0 * s, 1.6 * s, Color(C_TECH_LO, 0.96))
	for k in 3:
		var t := fposmod(time * 0.08 + float(k) * 0.34, 1.0)
		Art.circle(canvas, o + Vector2(-25.0 + sin(t * 4.0 + k) * 4.0, -33.0 - t * 28.0) * s, (3.0 + t * 6.0) * s, Color(0.45, 0.5, 0.46, 0.16 * (1.0 - t)))
	# 厂房上的编号与警示条纹
	for i in 3:
		Art.line(canvas, o + Vector2(-15 + i * 6.0, 4) * s, o + Vector2(-9 + i * 6.0, 4) * s, Color(C_AMBER, 0.55), 1.6 * s)
	Art.rrect(canvas, o + Vector2(-5, -18) * s, 18.0 * s, 5.0 * s, 1.0 * s, Color(C_TECH_LO, 0.96), Color(C_TECH_HI, 0.25), 1.0 * s)
	Art.rrect(canvas, o + Vector2(-5, -18) * s, 8.0 * s, 1.8 * s, 0.5 * s, Color(C_GLOW, 0.38))

static func _s_sentry(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 三脚底座与旋转炮塔
	Art.line(canvas, o + Vector2(0, 6) * s, o + Vector2(-24, 29) * s, Color(C_TECH_LO, 0.97), 4.4 * s)
	Art.line(canvas, o + Vector2(0, 6) * s, o + Vector2(23, 28) * s, Color(C_TECH_LO, 0.97), 4.4 * s)
	Art.line(canvas, o + Vector2(0, 6) * s, o + Vector2(2, 31) * s, Color(C_TECH_LO, 0.97), 4.0 * s)
	Art.rrect(canvas, o + Vector2(0, 14) * s, 28.0 * s, 18.0 * s, 4.0 * s, Color(C_TECH, 0.97), Color(C_TECH_HI, 0.28), 1.2 * s)
	Art.rrect(canvas, o + Vector2(0, -8) * s, 42.0 * s, 25.0 * s, 5.0 * s, Color("#3c4847", 0.98), Color(0.035, 0.05, 0.045, 0.95), 1.6 * s)
	Art.rrect(canvas, o + Vector2(-5, -14) * s, 23.0 * s, 11.0 * s, 2.4 * s, Color(C_TECH_LO, 0.95), Color(C_TECH_HI, 0.3), 1.0 * s)
	# 双联机炮
	for yy in [-11.0, -4.0]:
		var st := o + Vector2(16, yy) * s
		var en := o + Vector2(59, yy - 2.0) * s
		Art.line(canvas, st, en, Color(0.035, 0.05, 0.045, 0.97), 5.0 * s)
		Art.line(canvas, st, en, Color(C_TECH, 0.96), 2.8 * s)
		Art.line(canvas, st + Vector2(0, -1) * s, en + Vector2(0, -1) * s, Color(C_TECH_HI, 0.4), 1.0 * s)
		Art.rrect(canvas, en, 5.4 * s, 5.0 * s, 1.0 * s, Color(C_TECH_LO, 0.96), Color(C_AMBER, 0.35), 0.9 * s)
	# 感应桅杆与扫描灯
	Art.line(canvas, o + Vector2(-11, -20) * s, o + Vector2(-15, -42) * s, Color(C_TECH_HI, 0.8), 1.5 * s)
	Art.circle(canvas, o + Vector2(-15.2, -43.5) * s, 2.6 * s, Color(C_TECH_LO, 0.96))
	Art.circle(canvas, o + Vector2(-14.8, -43.8) * s, 1.4 * s, Color(C_GLOW, 0.55 + 0.3 * sin(time * 2.6)))
	# 炮塔顶部传感器与警示条
	Art.rrect(canvas, o + Vector2(10, -19) * s, 10.0 * s, 2.2 * s, 0.6 * s, Color(C_AMBER, 0.5))
	Art.poly(canvas, [o + Vector2(-21, 18) * s, o + Vector2(-16, 22) * s, o + Vector2(-12, 18) * s], Color(C_AMBER, 0.35))
	Art.line(canvas, o + Vector2(-4, 1) * s, o + Vector2(9, 0) * s, Color(C_GLOW, 0.35), 1.1 * s)

static func _s_repair_station(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	_s_platform(canvas, o, s, 36.0, 12.0)
	# 维修龙门架
	Art.line(canvas, o + Vector2(-27, 22) * s, o + Vector2(-27, -24) * s, Color(C_TECH_LO, 0.97), 3.0 * s)
	Art.line(canvas, o + Vector2(27, 22) * s, o + Vector2(27, -24) * s, Color(C_TECH_LO, 0.97), 3.0 * s)
	Art.line(canvas, o + Vector2(-27, -24) * s, o + Vector2(27, -24) * s, Color(C_TECH_LO, 0.97), 3.0 * s)
	Art.line(canvas, o + Vector2(-27, -8) * s, o + Vector2(-18, 4) * s, Color(C_TECH_HI, 0.28), 1.4 * s)
	Art.line(canvas, o + Vector2(27, -8) * s, o + Vector2(18, 4) * s, Color(C_TECH_HI, 0.28), 1.4 * s)
	# 维修舱与夹具
	Art.rrect(canvas, o + Vector2(0, 13) * s, 34.0 * s, 15.0 * s, 3.0 * s, Color(C_TECH_LO, 0.96), Color(C_TECH_HI, 0.25), 1.2 * s)
	Art.line(canvas, o + Vector2(0, -23) * s, o + Vector2(0, -5) * s, Color(C_TECH_HI, 0.65), 1.6 * s)
	Art.poly(canvas, [o + Vector2(-5, -5) * s, o + Vector2(5, -5) * s, o + Vector2(2, 3) * s, o + Vector2(-2, 3) * s], Color(C_TECH, 0.97))
	Art.polyline(canvas, [o + Vector2(-5, -5) * s, o + Vector2(5, -5) * s, o + Vector2(2, 3) * s, o + Vector2(-2, 3) * s], Color(C_AMBER, 0.4), 1.0 * s, true)
	# 医疗绿光与维修无人机
	Art.rrect(canvas, o + Vector2(-17, -1) * s, 8.0 * s, 17.0 * s, 2.0 * s, Color(C_TECH, 0.95))
	Art.rrect(canvas, o + Vector2(-17, -1) * s, 2.2 * s, 12.0 * s, 0.8 * s, Color(0.33, 0.5, 0.4, 0.8))
	Art.rrect(canvas, o + Vector2(-17, -1) * s, 8.0 * s, 2.2 * s, 0.8 * s, Color(0.33, 0.5, 0.4, 0.8))
	for i in 2:
		var bx := o + Vector2(-10.0 + float(i) * 25.0, -16.0 - sin(time * 1.8 + float(i)) * 2.0) * s
		Art.ellipse(canvas, bx + Vector2(0, -4) * s, 7.0 * s, 1.8 * s, Color(C_TECH_HI, 0.28))
		Art.rrect(canvas, bx, 10.0 * s, 5.0 * s, 1.8 * s, Color(C_TECH, 0.95))
		Art.circle(canvas, bx + Vector2(0, 1) * s, 1.2 * s, Color(C_GLOW, 0.55))
	# 工具架与线缆
	Art.rrect(canvas, o + Vector2(22, 6) * s, 10.0 * s, 20.0 * s, 1.6 * s, Color("#3e4a47", 0.96), Color(C_TECH_HI, 0.25), 1.0 * s)
	for i in 3:
		Art.line(canvas, o + Vector2(18, 0 + i * 5.0) * s, o + Vector2(26, 0 + i * 5.0) * s, Color(C_AMBER, 0.35), 1.2 * s)
	Art.line(canvas, o + Vector2(-27, 14) * s, o + Vector2(-38, 27) * s, Color(C_TECH_HI, 0.35), 1.2 * s)
	Art.line(canvas, o + Vector2(27, 14) * s, o + Vector2(38, 27) * s, Color(C_TECH_HI, 0.35), 1.2 * s)
	# 龙门架顶灯
	for i in 3:
		Art.circle(canvas, o + Vector2(-14.0 + float(i) * 14.0, -27.0) * s, 1.5 * s, Color(C_GLOW, 0.45 + 0.2 * sin(time * 2.2 + i)))

static func _s_nexus_e(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 星辉月辉枢纽：废墟广场上的奥术核心
	Art.ellipse(canvas, o + Vector2(0, 26) * s, 38.0 * s, 13.0 * s, Color(0.055, 0.075, 0.07, 0.96))
	Art.ellipse(canvas, o + Vector2(0, 25) * s, 28.0 * s, 9.0 * s, Color(0.14, 0.2, 0.19, 0.82))
	for i in 3:
		var ang := -2.6 + float(i) * 1.0
		var base := o + Vector2(cos(ang) * 31.0, 20.0 + sin(ang) * 10.0) * s
		Art.rrect(canvas, base + Vector2(0, 0) * s, 11.0 * s, 20.0 * s, 1.4 * s, Color("#6f766f", 0.82), Color(0.04, 0.055, 0.05, 0.8), 1.0 * s)
		Art.line(canvas, base + Vector2(-3, -5) * s, base + Vector2(1, -13) * s, Color("#7f8f7e", 0.55), 2.0 * s)
	# 破损的环形石构
	for i in 2:
		Art.arc(canvas, o + Vector2(0, -9 - float(i) * 5.0) * s, (27.0 - float(i) * 6.0) * s, -2.6 - float(i) * 0.25, -0.1, Color("#737d74", 0.86 - float(i) * 0.2), (3.6 - float(i) * 0.7) * s)
		Art.arc(canvas, o + Vector2(0, -9 - float(i) * 5.0) * s, (27.0 - float(i) * 6.0) * s, -2.55 - float(i) * 0.25, -0.5, Color("#a9b3a0", 0.28), 1.1 * s)
	# 悬浮的月辉水晶
	var bob := sin(time * 1.2) * 2.2
	var cc := o + Vector2(0, -18 + bob) * s
	Art.poly(canvas, [cc + Vector2(0, -26) * s, cc + Vector2(8, -4) * s, cc + Vector2(0, 20) * s, cc + Vector2(-8, -4) * s], Color("#a7b7b0", 0.82))
	Art.polyline(canvas, [cc + Vector2(0, -26) * s, cc + Vector2(8, -4) * s, cc + Vector2(0, 20) * s, cc + Vector2(-8, -4) * s], Color(0.62, 0.72, 0.68, 0.55), 1.2 * s, true)
	Art.poly(canvas, [cc + Vector2(0, -25) * s, cc + Vector2(7, -4) * s, cc + Vector2(0, 8) * s], Color("#d7ddd0", 0.55))
	Art.poly(canvas, [cc + Vector2(0, -25) * s, cc + Vector2(-7, -4) * s, cc + Vector2(0, 14) * s], Color("#677d79", 0.65))
	for i in 4:
		var a := TAU * float(i) / 4.0 + time * 0.16
		Art.line(canvas, cc + Vector2(cos(a) * 13.0, sin(a) * 7.0) * s, cc + Vector2(cos(a + 0.8) * 18.0, sin(a + 0.6) * 9.0) * s, Color("#b8c7b7", 0.3), 1.0 * s)
	# 基座月环 与 藤蔓
	Art.ellipse(canvas, o + Vector2(0, 18) * s, 20.0 * s, 6.0 * s, Color("#344844", 0.9))
	Art.arc(canvas, o + Vector2(0, 13) * s, 16.0 * s, 0.1, 3.1, Color("#98aa9b", 0.45), 1.8 * s)
	for i in 5:
		var vx := -28.0 + float(i) * 14.0
		Art.line(canvas, o + Vector2(vx, 29) * s, o + Vector2(vx + 4.0, 16.0 + float(i % 2) * 4.0) * s, Color(C_MOSS, 0.7), 1.5 * s)
	for i in 7:
		var t := fposmod(time * 0.07 + float(i) * 0.17, 1.0)
		Art.circle(canvas, cc + Vector2(sin(float(i) * 2.1 + t * 3.0) * 23.0, -t * 46.0 + 8.0) * s, 1.2 * s, Color(0.7, 0.8, 0.78, 0.42 * (1.0 - t * 0.6)))
	# 月辉在废墟上的光晕
	Art.ellipse(canvas, cc, 19.0 * s, 25.0 * s, Color(0.5, 0.62, 0.58, 0.06))
	tuft_static(canvas, o + Vector2(-34, 31) * s, Color(C_MOSS, 0.6), s * 0.8)
	tuft_static(canvas, o + Vector2(31, 30) * s, Color(C_MOSS, 0.5), s * 0.7)

static func _s_collector(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 前线采集器：钻塔、储罐与输送管
	Art.ellipse(canvas, o + Vector2(0, 26) * s, 35.0 * s, 12.0 * s, Color(0.04, 0.06, 0.05, 0.95))
	Art.ellipse(canvas, o + Vector2(0, 24) * s, 30.0 * s, 10.0 * s, Color("#4d554b", 0.9))
	Art.polyline(canvas, Art.ellipse_poly(o + Vector2(0, 24) * s, 30.0 * s, 10.0 * s), Color(C_BRASS, 0.35), 1.2 * s, true)
	# 储罐
	for sx in [-1.0, 1.0]:
		var tc := o + Vector2(sx * 21.0, 5.0) * s
		Art.rrect(canvas, tc, 14.0 * s, 30.0 * s, 4.0 * s, Color(C_STEEL, 0.95), Color(0.05, 0.07, 0.06, 0.82), 1.4 * s)
		Art.rrect(canvas, tc + Vector2(0, -9.0) * s, 10.0 * s, 6.0 * s, 2.5 * s, Color(C_STEEL_HI, 0.6))
		Art.line(canvas, tc + Vector2(-4.0, 2.0) * s, tc + Vector2(4.0, 2.0) * s, Color(C_BRASS, 0.6), 1.5 * s)
		Art.circle(canvas, tc + Vector2(0, 9.0) * s, 2.4 * s, Color(C_GLOW, 0.55 + 0.2 * sin(time * 2.0 + sx)))
	# 中央钻塔
	var top := o + Vector2(2, -47) * s
	Art.line(canvas, o + Vector2(2, 16) * s, top, Color("#8f7b58", 0.95), 3.0 * s)
	Art.line(canvas, o + Vector2(-6, 12) * s, o + Vector2(2, -30) * s, Color("#6e6047", 0.9), 2.0 * s)
	Art.line(canvas, o + Vector2(10, 12) * s, o + Vector2(2, -30) * s, Color("#6e6047", 0.9), 2.0 * s)
	for i in 3:
		var y := -28.0 + float(i) * 17.0
		Art.line(canvas, o + Vector2(-6 + i * 1.2, y) * s, o + Vector2(10 - i * 1.2, y + 10.0) * s, Color(C_BRASS_HI, 0.35), 1.2 * s)
	Art.gear(canvas, o + Vector2(2, 8) * s, 10.5 * s, Color(C_BRASS, 0.95), 8, Color("#3b3428"), time * 0.16, 0.34)
	Art.poly(canvas, [top + Vector2(0, -8) * s, top + Vector2(7, 4) * s, top + Vector2(-7, 4) * s], Color(C_BRASS_HI, 0.9))
	Art.line(canvas, top, top + Vector2(0, -10) * s, Color("#e6cf9c", 0.75), 1.6 * s)
	Art.circle(canvas, top + Vector2(0, -12) * s, 2.6 * s, Color(C_GLOW, 0.55 + 0.25 * sin(time * 2.4)))
	# 输送管与货箱
	Art.polyline(canvas, [o + Vector2(-18, 18) * s, o + Vector2(-8, 13) * s, o + Vector2(2, 16) * s, o + Vector2(12, 12) * s, o + Vector2(19, 17) * s], Color("#917e5f", 0.9), 2.6 * s)
	Art.rrect(canvas, o + Vector2(12, -5) * s, 11.0 * s, 9.0 * s, 1.4 * s, Color("#5d5b4c", 0.92), Color(0.04, 0.055, 0.05, 0.75), 1.0 * s)
	Art.line(canvas, o + Vector2(8, -5) * s, o + Vector2(16, -5) * s, Color(C_BRASS_HI, 0.55), 1.3 * s)
	Art.circle(canvas, o + Vector2(-20, -13) * s, 2.1 * s, Color(C_LENS, 0.65 + 0.2 * sin(time * 1.8)))

static func _s_bastion_e(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 星辉壁垒：低矮厚重的月牙形防御工事
	Art.ellipse(canvas, o + Vector2(0, 25) * s, 39.0 * s, 13.0 * s, Color(0.05, 0.06, 0.055, 0.95))
	Art.ellipse(canvas, o + Vector2(0, 23) * s, 33.0 * s, 10.5 * s, Color("#4b534c", 0.92))
	# 主体墙体
	var wall := [o + Vector2(-31, 22) * s, o + Vector2(-27, -4) * s, o + Vector2(-12, -18) * s,
		o + Vector2(10, -18) * s, o + Vector2(27, -4) * s, o + Vector2(31, 22) * s, o + Vector2(18, 27) * s,
		o + Vector2(-18, 27) * s]
	Art.poly(canvas, wall, Color("#4f5a54", 0.98))
	Art.poly(canvas, [o + Vector2(-27, -4) * s, o + Vector2(-12, -18) * s, o + Vector2(10, -18) * s,
		o + Vector2(8, -8) * s, o + Vector2(-11, -8) * s, o + Vector2(-22, 3) * s], Color("#6e7970", 0.8))
	Art.polyline(canvas, wall, Color(0.04, 0.055, 0.05, 0.9), 1.7 * s, true)
	# 墙缝与金属护板
	for i in 3:
		Art.line(canvas, o + Vector2(-20 + i * 18.0, 22) * s, o + Vector2(-16 + i * 16.0, -4) * s, Color("#1e2925", 0.55), 1.2 * s)
	Art.rrect(canvas, o + Vector2(0, 12) * s, 25.0 * s, 9.0 * s, 2.0 * s, Color("#303c37", 0.95), Color(C_BRASS, 0.45), 1.2 * s)
	# 射击孔
	for sx in [-1.0, 1.0]:
		Art.rrect(canvas, o + Vector2(sx * 16.0, 2.0) * s, 11.0 * s, 4.8 * s, 1.6 * s, Color(0.03, 0.05, 0.045, 0.95))
		Art.line(canvas, o + Vector2(sx * 16.0 - 4.0, 2.0) * s, o + Vector2(sx * 16.0 + 4.0, 2.0) * s, Color(C_LENS, 0.42), 1.0 * s)
	# 月牙护盾与悬浮棱晶
	var bob := sin(time * 1.4) * 1.2
	var cc := o + Vector2(0, -26 + bob) * s
	Art.arc(canvas, o + Vector2(0, -10) * s, 26.0 * s, 3.35, 6.08, Color("#7c8f89", 0.95), 4.2 * s)
	Art.arc(canvas, o + Vector2(0, -10) * s, 26.0 * s, 3.45, 5.98, Color("#a9c3b8", 0.35), 1.3 * s)
	Art.circle(canvas, cc, 15.0 * s, Color(0.46, 0.78, 0.72, 0.07 + 0.03 * sin(time * 2.0)))
	Art.poly(canvas, [cc + Vector2(0, -11) * s, cc + Vector2(6.5, 0) * s, cc + Vector2(0, 10) * s, cc + Vector2(-6.5, 0) * s], Color("#a9c3bd", 0.78))
	Art.polyline(canvas, [cc + Vector2(0, -11) * s, cc + Vector2(6.5, 0) * s, cc + Vector2(0, 10) * s, cc + Vector2(-6.5, 0) * s], Color(0.72, 0.88, 0.83, 0.55), 1.0 * s, true)
	# 壁垒金饰与藤蔓
	Art.line(canvas, o + Vector2(-24, 18) * s, o + Vector2(-21, 2) * s, Color(C_BRASS, 0.55), 2.0 * s)
	Art.line(canvas, o + Vector2(24, 18) * s, o + Vector2(21, 2) * s, Color(C_BRASS, 0.55), 2.0 * s)
	for i in 4:
		Art.line(canvas, o + Vector2(-27 + i * 18.0, 27) * s, o + Vector2(-24 + i * 17.0, 14) * s, Color(C_MOSS, 0.5), 1.5 * s)

static func _s_prism_e(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 月棱重炮台：高塔式远程炮台与细长晶体炮管
	Art.ellipse(canvas, o + Vector2(0, 25) * s, 34.0 * s, 12.0 * s, Color(0.045, 0.06, 0.055, 0.96))
	Art.ellipse(canvas, o + Vector2(0, 23) * s, 28.0 * s, 9.0 * s, Color("#4c554e", 0.94))
	# 塔身
	var body := [o + Vector2(-20, 22) * s, o + Vector2(-11, -20) * s, o + Vector2(-4, -34) * s,
		o + Vector2(4, -34) * s, o + Vector2(13, -20) * s, o + Vector2(20, 22) * s]
	Art.poly(canvas, body, Color("#4f5b55", 0.98))
	Art.poly(canvas, [o + Vector2(-20, 22) * s, o + Vector2(-11, -20) * s, o + Vector2(-4, -34) * s,
		o + Vector2(-2, 22) * s], Color("#758178", 0.65))
	Art.polyline(canvas, body, Color(0.04, 0.055, 0.05, 0.9), 1.6 * s, true)
	for i in 4:
		var y := 15.0 - float(i) * 11.5
		Art.line(canvas, o + Vector2(-13.0 - i * 0.4, y) * s, o + Vector2(14.0 + i * 0.4, y) * s, Color("#26332e", 0.7), 1.2 * s)
	Art.line(canvas, o + Vector2(-7, 10) * s, o + Vector2(7, 10) * s, Color(C_BRASS, 0.45), 1.6 * s)
	# 侧翼支撑
	Art.line(canvas, o + Vector2(-20, 22) * s, o + Vector2(-28, 3) * s, Color("#3f4b45", 0.95), 2.6 * s)
	Art.line(canvas, o + Vector2(20, 22) * s, o + Vector2(28, 3) * s, Color("#3f4b45", 0.95), 2.6 * s)
	# 晶体炮管，斜指向前方
	var pivot := o + Vector2(0, -27) * s
	var dir := Vector2(0.88, -0.47)
	var barrel_end := pivot + dir * 52.0 * s
	Art.line(canvas, pivot, barrel_end, Color("#2f3935", 0.95), 8.0 * s)
	Art.line(canvas, pivot + Vector2(0, -2) * s, barrel_end + Vector2(0, -2) * s, Color("#85958b", 0.6), 2.2 * s)
	for i in 3:
		var t := 0.25 + float(i) * 0.22
		var bp := pivot.lerp(barrel_end, t)
		Art.line(canvas, bp + Vector2(-2, -6) * s, bp + Vector2(2, 6) * s, Color(C_BRASS, 0.55), 2.0 * s)
	Art.poly(canvas, [barrel_end, barrel_end + Vector2(8, -2) * s, barrel_end + Vector2(16, 1) * s, barrel_end + Vector2(8, 5) * s], Color("#9fc0b6", 0.9))
	Art.circle(canvas, barrel_end + Vector2(8, 1) * s, 7.0 * s, Color(0.45, 0.76, 0.7, 0.18 + 0.06 * sin(time * 2.4)))
	Art.circle(canvas, barrel_end + Vector2(8, 1) * s, 2.7 * s, Color("#d1e9df", 0.82))
	# 顶部月棱与能量环
	var tc := o + Vector2(0, -40) * s
	Art.poly(canvas, [tc + Vector2(0, -12) * s, tc + Vector2(6, 0) * s, tc + Vector2(0, 11) * s, tc + Vector2(-6, 0) * s], Color("#a6bbb3", 0.8))
	Art.ring(canvas, pivot + Vector2(0, 0) * s, 22.0 * s, Color("#b4c9c0", 0.28), 1.6 * s)
	Art.arc(canvas, pivot, 25.0 * s, time * 0.6, time * 0.6 + 1.9, Color("#8fb0a7", 0.38), 1.3 * s)
	# 塔基藤蔓
	for i in 3:
		Art.line(canvas, o + Vector2(-22 + i * 20.0, 26) * s, o + Vector2(-18 + i * 18.0, 12) * s, Color(C_MOSS, 0.55), 1.5 * s)

static func tuft_static(canvas: CanvasItem, pos: Vector2, color: Color, s: float) -> void:
	Art.line(canvas, pos, pos + Vector2(-4, -10) * s, color, 1.2 * s)
	Art.line(canvas, pos, pos + Vector2(1, -13) * s, color.lightened(0.06), 1.1 * s)
	Art.line(canvas, pos, pos + Vector2(5, -8) * s, color.darkened(0.08), 1.2 * s)

# ---------------------------------------------------------------------------
# v0.7 单位：人类高科技与轨道武器
# ---------------------------------------------------------------------------

static func _h_tactical_drone(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	var bob := sin(time * 2.8 + o.x * 0.02) * 2.0
	var b := o + Vector2(0, -8.0 + bob) * s
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			var hub := b + Vector2(sx * 8.0, sy * 2.2) * s
			var rotor := b + Vector2(sx * 25.0, sy * 8.0) * s
			Art.line(canvas, hub, rotor, Color(C_TECH_LO, 0.97), 2.7 * s)
			Art.line(canvas, hub + Vector2(0, -0.8) * s, rotor + Vector2(0, -0.8) * s, Color(C_TECH_HI, 0.32), 0.9 * s)
			var ang: float = time * 9.0 * sx * sy + sx * 0.8
			Art.ellipse(canvas, rotor, 14.0 * s, 4.4 * s, Color(0.68, 0.84, 0.8, 0.13), 0.0)
			Art.line(canvas, rotor - Vector2(cos(ang), sin(ang) * 0.35) * 11.5 * s, rotor + Vector2(cos(ang), sin(ang) * 0.35) * 11.5 * s, Color(C_TECH_HI, 0.6), 1.4 * s)
			Art.line(canvas, rotor - Vector2(cos(ang + 1.57), sin(ang + 1.57) * 0.35) * 11.5 * s, rotor + Vector2(cos(ang + 1.57), sin(ang + 1.57) * 0.35) * 11.5 * s, Color(C_TECH_LO, 0.86), 1.1 * s)
			Art.ellipse(canvas, rotor, 3.0 * s, 2.0 * s, Color(C_TECH_LO, 0.98))
			Art.circle(canvas, rotor, 1.0 * s, Color(C_GLOW, 0.58 + 0.18 * sin(time * 5.0 + sx + sy)))
	var body := [b + Vector2(-14, -8) * s, b + Vector2(-5, -15) * s, b + Vector2(11, -13) * s, b + Vector2(17, -2) * s, b + Vector2(9, 9) * s, b + Vector2(-9, 10) * s, b + Vector2(-16, 2) * s]
	Art.poly(canvas, body, Color(C_TECH, 0.99))
	_armor_grad(canvas, body, Color(C_TECH_HI, 0.30), Color(C_TECH_LO, 0.5))
	Art.polyline(canvas, body, Color(0.03, 0.045, 0.04, 0.95), 1.7 * s, true)
	Art.ellipse(canvas, b + Vector2(9, -2) * s, 4.0 * s, 3.0 * s, Color("#0a1210", 0.97), -0.1)
	Art.ellipse(canvas, b + Vector2(10, -2) * s, 2.4 * s, 1.6 * s, Color(C_GLOW, 0.74 + 0.2 * sin(time * 3.0)), -0.1)
	Art.line(canvas, b + Vector2(-10, -7) * s, b + Vector2(-5, -2) * s, Color(C_TECH_HI, 0.36), 1.0 * s)
	for sx2 in [-1.0, 1.0]:
		Art.rrect(canvas, b + Vector2(sx2 * 11.0, 8.6) * s, 12.0 * s, 4.0 * s, 1.3 * s, Color(C_TECH_LO, 0.96), Color(C_TECH_HI, 0.28), 0.8 * s)
		Art.line(canvas, b + Vector2(sx2 * 17.5, 8.6) * s, b + Vector2(sx2 * 25.0, 9.0) * s, Color(C_TECH_LO, 0.96), 2.0 * s)
		Art.line(canvas, b + Vector2(sx2 * 19.0, 7.6) * s, b + Vector2(sx2 * 24.0, 8.0) * s, Color(C_TECH_HI, 0.35), 0.8 * s)
	Art.line(canvas, b + Vector2(-13, -9) * s, b + Vector2(-21, -24) * s, Color(C_TECH_HI, 0.62), 1.1 * s)
	Art.circle(canvas, b + Vector2(-21.4, -24.8) * s, 1.3 * s, Color(C_AMBER, 0.55 + 0.2 * sin(time * 3.0)))
	Art.line(canvas, b + Vector2(-8, 3) * s, b + Vector2(7, 4) * s, Color(C_GLOW, 0.30), 1.0 * s)
	Art.circle(canvas, b + Vector2(-5, 1) * s, 1.1 * s, Color(C_BRASS, 0.55))
	_unit_rim(canvas, [b + Vector2(-16, 2) * s, b + Vector2(-9, -13) * s, b + Vector2(11, -14) * s], Color(0.73, 1.0, 0.94, 0.32), 1.2, s, 2.0)
	_unit_rim(canvas, [b + Vector2(-18, 18) * s, b + Vector2(-5, 20) * s, b + Vector2(16, 16) * s], Color(1.0, 0.79, 0.45, 0.28), 1.0, s)

static func _h_electronic_bird(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	var bob := sin(time * 2.4 + o.x * 0.02) * 1.6
	var b := o + Vector2(0, -5.0 + bob) * s
	# 电子鸟：两片棱角分明的人工羽翼
	for sx in [-1.0, 1.0]:
		var wing := [b + Vector2(sx * 4.0, -3.0) * s, b + Vector2(sx * 18.0, -9.0) * s, b + Vector2(sx * 33.0, -2.0) * s, b + Vector2(sx * 25.0, 5.0) * s, b + Vector2(sx * 13.0, 3.5) * s, b + Vector2(sx * 5.0, 4.0) * s]
		Art.poly(canvas, wing, Color("#28494e", 0.95))
		Art.polyline(canvas, wing, Color(C_TECH_HI, 0.48), 1.1 * s, true)
		for i in 3:
			var t := 0.32 + float(i) * 0.19
			var p0 := b + Vector2(sx * (5.0 + t * 18.0), -1.0 - t * 4.5) * s
			var p1 := b + Vector2(sx * (8.0 + t * 19.0), 3.0 + t * 0.7) * s
			Art.line(canvas, p0, p1, Color(C_GLOW, 0.42), 0.9 * s)
		Art.line(canvas, b + Vector2(sx * 12, 2.5) * s, b + Vector2(sx * 27, 4.0) * s, Color(C_TECH_HI, 0.28), 1.0 * s)
		Art.circle(canvas, b + Vector2(sx * 30.5, -2.4) * s, 1.25 * s, Color(C_AMBER, 0.5 + 0.15 * sin(time * 4.0 + sx)))
	# 机体与尾羽
	var body := [b + Vector2(-11, 0) * s, b + Vector2(-5, -7) * s, b + Vector2(9, -6) * s, b + Vector2(16, -1) * s, b + Vector2(8, 6) * s, b + Vector2(-5, 6) * s]
	Art.poly(canvas, body, Color(C_TECH, 0.99))
	_armor_grad(canvas, body, Color(C_TECH_HI, 0.28), Color(C_TECH_LO, 0.42))
	Art.polyline(canvas, body, Color(0.03, 0.05, 0.045, 0.95), 1.5 * s, true)
	Art.poly(canvas, [b + Vector2(-9, 2) * s, b + Vector2(-21, 10) * s, b + Vector2(-25, 3) * s, b + Vector2(-16, 1) * s], Color(C_TECH_LO, 0.94))
	Art.polyline(canvas, [b + Vector2(-9, 2) * s, b + Vector2(-21, 10) * s, b + Vector2(-25, 3) * s], Color(C_TECH_HI, 0.35), 1.0 * s, true)
	Art.ellipse(canvas, b + Vector2(9, -2) * s, 4.0 * s, 3.0 * s, Color("#09120f", 0.98), -0.15)
	Art.circle(canvas, b + Vector2(10, -2.2) * s, 1.8 * s, Color(C_GLOW, 0.78 + 0.18 * sin(time * 3.4)))
	Art.circle(canvas, b + Vector2(10.4, -2.5) * s, 1.1 * s, Color("#f4fff8", 0.75))
	Art.line(canvas, b + Vector2(-5, -7) * s, b + Vector2(-12, -19) * s, Color(C_TECH_HI, 0.68), 1.1 * s)
	Art.circle(canvas, b + Vector2(-12.4, -19.8) * s, 1.25 * s, Color(C_GLOW, 0.56 + 0.18 * sin(time * 3.0)))
	Art.line(canvas, b + Vector2(0, 5) * s, b + Vector2(-2, 14) * s, Color(C_TECH_LO, 0.92), 1.4 * s)
	Art.line(canvas, b + Vector2(-2, 14) * s, b + Vector2(4, 16) * s, Color(C_TECH_HI, 0.33), 1.0 * s)
	Art.arc(canvas, b + Vector2(0, 1) * s, 13.0 * s, -0.8, 0.9, Color(C_GLOW, 0.25), 0.9 * s)
	_unit_rim(canvas, [b + Vector2(-5, -7) * s, b + Vector2(9, -7) * s, b + Vector2(16, -1) * s], Color(0.64, 1.0, 0.95, 0.30), 1.0, s, 1.8)

static func _h_emp_trooper(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	_h_legs(canvas, o, s, 7.0, 4.6)
	_tech_pack(canvas, o, s, 14.0, 22.0)
	# 磁暴步兵的脉冲线圈背包
	for i in 3:
		var cy := -14.0 + float(i) * 6.5
		Art.arc(canvas, o + Vector2(-12, cy) * s, 8.5 * s, -1.1, 1.1, Color("#78cce4", 0.58), 1.7 * s)
		Art.arc(canvas, o + Vector2(-12, cy) * s, 11.0 * s, -0.9, 0.9, Color("#527f91", 0.36), 1.1 * s)
	Art.rrect(canvas, o + Vector2(-19, -4) * s, 5.4 * s, 18.0 * s, 1.8 * s, Color(C_TECH_LO, 0.97), Color("#7bc6df", 0.32), 0.9 * s)
	_tech_torso(canvas, o, s, 1.04)
	for sx in [-1.0, 1.0]:
		Art.poly(canvas, [o + Vector2(sx * 12, -8) * s, o + Vector2(sx * 21, -5) * s, o + Vector2(sx * 20, 4) * s, o + Vector2(sx * 12, 2) * s], Color(C_TECH, 0.95))
		Art.line(canvas, o + Vector2(sx * 14, -7) * s, o + Vector2(sx * 20, -4) * s, Color(C_TECH_HI, 0.44), 1.2 * s)
		Art.circle(canvas, o + Vector2(sx * 19, -1) * s, 1.2 * s, Color(C_GLOW, 0.45 + 0.15 * sin(time * 3.0 + sx)))
	_arm(canvas, o + Vector2(-9, -3) * s, o + Vector2(-3, 5) * s, s, Color(C_TECH, 0.96), 4.3)
	_arm(canvas, o + Vector2(10, -3) * s, o + Vector2(17, 2) * s, s, Color(C_TECH, 0.96), 4.3)
	_tech_helmet(canvas, o + Vector2(0, -20) * s, s, Color("#8bd8f0"), true, false)
	_tech_rifle(canvas, o + Vector2(-2, 1) * s, Vector2(1, -0.12), s, 29.0, true)
	# 电磁步枪线圈与枪口电火花
	for i in 3:
		var ep := o + Vector2(6.0 + float(i) * 6.0, 0.8 - float(i) * 0.7) * s
		Art.arc(canvas, ep, 4.0 * s, -1.0, 1.0, Color("#92d8ed", 0.66), 1.2 * s)
	Art.circle(canvas, o + Vector2(28, -2.8) * s, 3.6 * s + sin(time * 4.0) * 0.5, Color("#7bd2ea", 0.28))
	Art.circle(canvas, o + Vector2(28, -2.8) * s, 1.5 * s, Color("#e4fbff", 0.88))
	for i in 3:
		var ax := o + Vector2(25.0 + float(i) * 4.0, -3.0 - float(i) * 3.5) * s
		Art.polyline(canvas, [o + Vector2(-16, -23 + i * 3) * s, ax, ax + Vector2(3, 2) * s], Color("#92d8ed", 0.42), 0.9 * s)
	_unit_rim(canvas, [o + Vector2(-18, -10) * s, o + Vector2(-9, -26) * s, o + Vector2(8, -27) * s], Color(0.56, 0.94, 1.0, 0.35), 1.1, s, 2.0)

static func _h_firebug(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	var flare := 0.5 + 0.5 * sin(time * 5.0 + o.x * 0.03)
	_h_legs(canvas, o, s, 7.2, 4.6)
	# 双燃料罐背包
	for sx in [-1.0, 1.0]:
		Art.rrect(canvas, o + Vector2(sx * 9.5 - 5.0, -2.0) * s, 10.0 * s, 27.0 * s, 4.0 * s, Color("#7a3f2c", 0.98), Color("#e2a15e", 0.45), 1.2 * s)
		Art.ellipse(canvas, o + Vector2(sx * 9.5, -15.0) * s, 5.5 * s, 2.4 * s, Color("#b25c33", 0.95))
		Art.ellipse(canvas, o + Vector2(sx * 9.5, -14.3) * s, 3.4 * s, 1.2 * s, Color("#f2b272", 0.36))
		Art.line(canvas, o + Vector2(sx * 9.5 - 4.0, 2.0) * s, o + Vector2(sx * 9.5 + 4.0, 2.0) * s, Color(C_BRASS, 0.6), 1.2 * s)
		Art.circle(canvas, o + Vector2(sx * 9.5, 12.0) * s, 2.0 * s, Color("#3a231c", 0.95))
		Art.circle(canvas, o + Vector2(sx * 9.5, 12.0) * s, 0.9 * s, Color(C_FIRE, 0.42 + flare * 0.2))
	_tech_torso(canvas, o, s, 1.0)
	for sx in [-1.0, 1.0]:
		Art.poly(canvas, [o + Vector2(sx * 12, -8) * s, o + Vector2(sx * 22, -5) * s, o + Vector2(sx * 21, 4) * s, o + Vector2(sx * 12, 2) * s], Color("#5e3b2c", 0.96))
		Art.line(canvas, o + Vector2(sx * 14, -7) * s, o + Vector2(sx * 21, -4) * s, Color("#dd9959", 0.5), 1.2 * s)
	_arm(canvas, o + Vector2(-9, -3) * s, o + Vector2(-4, 5) * s, s, Color(C_TECH, 0.96), 4.3)
	_arm(canvas, o + Vector2(10, -3) * s, o + Vector2(17, 1) * s, s, Color(C_TECH, 0.96), 4.3)
	_tech_helmet(canvas, o + Vector2(0, -20) * s, s, Color("#ffb56f"), true, false)
	# 软管与喷火器
	Art.polyline(canvas, [o + Vector2(-16, -12) * s, o + Vector2(-21, 1) * s, o + Vector2(-4, 8) * s, o + Vector2(8, 5) * s], Color("#241b18", 0.92), 2.5 * s)
	Art.polyline(canvas, [o + Vector2(-16, -12) * s, o + Vector2(-21, 1) * s, o + Vector2(-4, 8) * s, o + Vector2(8, 5) * s], Color("#a35b3d", 0.55), 1.0 * s)
	Art.line(canvas, o + Vector2(5, 2) * s, o + Vector2(29, 4) * s, Color(0.03, 0.04, 0.035, 0.96), 5.0 * s)
	Art.line(canvas, o + Vector2(5, 2) * s, o + Vector2(29, 4) * s, Color(C_TECH_HI, 0.40), 1.6 * s)
	Art.rrect(canvas, o + Vector2(28, 4) * s, 5.0 * s, 6.2 * s, 1.2 * s, Color(C_TECH_LO, 0.96), Color(C_FIRE, 0.5), 0.9 * s)
	Art.circle(canvas, o + Vector2(31, 4) * s, 2.0 * s + flare * 0.5, Color(C_FIRE, 0.58 + flare * 0.25))
	Art.poly(canvas, [o + Vector2(32, 4) * s, o + Vector2(42, 1.5) * s, o + Vector2(37, 5.5) * s, o + Vector2(43, 7.0) * s, o + Vector2(32, 6.0) * s], Color("#e6a160", 0.5 + flare * 0.18))
	_unit_rim(canvas, [o + Vector2(-20, -15) * s, o + Vector2(-11, -8) * s, o + Vector2(-6, 9) * s], Color(1.0, 0.65, 0.38, 0.34), 1.2, s, 2.2)
	_unit_rim(canvas, [o + Vector2(-8, -26) * s, o + Vector2(2, -29) * s, o + Vector2(8, -25) * s], Color(1.0, 0.78, 0.48, 0.28), 1.0, s)

static func _h_teapot(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	var base := o + Vector2(0, 6) * s
	# 履带负重轮
	Art.rrect(canvas, base + Vector2(0, 16) * s, 76.0 * s, 17.0 * s, 7.0 * s, Color(C_TECH_LO, 0.98), Color(0.035, 0.045, 0.04, 0.95), 1.5 * s)
	for i in 6:
		Art.circle(canvas, base + Vector2(-29.0 + float(i) * 11.6, 16.0) * s, 5.2 * s, Color("#303a38", 0.98))
		Art.circle(canvas, base + Vector2(-29.0 + float(i) * 11.6, 16.0) * s, 2.0 * s, Color(C_TECH_HI, 0.32))
	for i in 8:
		Art.line(canvas, base + Vector2(-34.0 + float(i) * 9.0, 9.0) * s, base + Vector2(-31.0 + float(i) * 9.0, 23.0) * s, Color(0.12, 0.14, 0.13, 0.45), 1.0 * s)
	# 车体：更轻、更低矮
	Art.poly(canvas, [base + Vector2(-35, -3) * s, base + Vector2(-27, -12) * s, base + Vector2(24, -12) * s, base + Vector2(37, -2) * s, base + Vector2(34, 9) * s, base + Vector2(-33, 9) * s], Color("#4e5d55", 0.98))
	Art.polyline(canvas, [base + Vector2(-35, -3) * s, base + Vector2(-27, -12) * s, base + Vector2(24, -12) * s, base + Vector2(37, -2) * s, base + Vector2(34, 9) * s, base + Vector2(-33, 9) * s], Color(0.035, 0.05, 0.045, 0.94), 1.7 * s, true)
	Art.poly(canvas, [base + Vector2(-27, -12) * s, base + Vector2(24, -12) * s, base + Vector2(29, -6) * s, base + Vector2(-31, -6) * s], Color(C_TECH_HI, 0.26))
	Art.line(canvas, base + Vector2(-31, 4) * s, base + Vector2(34, 4) * s, Color(0.04, 0.055, 0.05, 0.72), 1.2 * s)
	for i in 3:
		Art.line(canvas, base + Vector2(-8.0 + float(i) * 4.5, 7.0) * s, base + Vector2(-6.0 + float(i) * 4.5, 14.0) * s, Color(C_AMBER, 0.58), 1.4 * s)
	# 圆形炮塔与上扬的曲射炮
	Art.ellipse(canvas, base + Vector2(-4, -17) * s, 21.0 * s, 11.5 * s, Color("#3c4945", 0.99))
	Art.ellipse(canvas, base + Vector2(-5, -19) * s, 17.0 * s, 8.0 * s, Color(C_TECH, 0.96))
	Art.arc(canvas, base + Vector2(-4, -17) * s, 17.5 * s, PI, TAU, Color(C_TECH_HI, 0.35), 1.2 * s)
	var pivot := base + Vector2(4, -22) * s
	var dir := Vector2(0.45, -0.89).normalized()
	var muzzle := pivot + dir * 50.0 * s
	Art.line(canvas, pivot, muzzle, Color(0.035, 0.045, 0.04, 0.98), 9.0 * s)
	Art.line(canvas, pivot, muzzle, Color("#64776f", 0.98), 6.2 * s)
	Art.line(canvas, pivot + Vector2(-1.5, 0) * s, muzzle + Vector2(-1.5, 0) * s, Color(C_TECH_HI, 0.48), 1.5 * s)
	for i in 3:
		var t := 0.42 + float(i) * 0.19
		var bp := pivot.lerp(muzzle, t)
		Art.line(canvas, bp - Vector2(4, 2) * s, bp + Vector2(4, 2) * s, Color(C_BRASS, 0.48), 2.0 * s)
	Art.rrect(canvas, muzzle + dir * 3.0 * s, 8.0 * s, 6.5 * s, 1.5 * s, Color(C_TECH_LO, 0.97), Color(C_AMBER, 0.45), 1.0 * s)
	Art.circle(canvas, muzzle + dir * 8.0 * s, 2.2 * s, Color(C_AMBER, 0.45 + 0.1 * sin(time * 2.0)))
	# 弹药架、观瞄仪与感测天线
	Art.rrect(canvas, base + Vector2(-20, -5) * s, 14.0 * s, 4.2 * s, 1.2 * s, Color(C_TECH_LO, 0.94), Color(C_TECH_HI, 0.25), 0.7 * s)
	for i in 3:
		Art.ellipse(canvas, base + Vector2(-24.0 + float(i) * 4.0, -5.0) * s, 1.8 * s, 1.4 * s, Color(C_AMBER, 0.52))
	Art.rrect(canvas, base + Vector2(9, -25) * s, 9.0 * s, 4.0 * s, 1.2 * s, Color(C_TECH_LO, 0.95), Color(C_TECH_HI, 0.32), 0.8 * s)
	Art.circle(canvas, base + Vector2(12.5, -26.0) * s, 1.2 * s, Color(C_GLOW, 0.44))
	Art.line(canvas, base + Vector2(-15, -22) * s, base + Vector2(-19, -39) * s, Color(C_TECH_HI, 0.75), 1.2 * s)
	Art.circle(canvas, base + Vector2(-19.3, -39.5) * s, 1.3 * s, Color(C_GLOW, 0.52 + 0.2 * sin(time * 2.2)))
	Art.line(canvas, base + Vector2(22, -13) * s, base + Vector2(28, -9) * s, Color(C_AMBER, 0.45), 1.2 * s)
	_unit_rim(canvas, [base + Vector2(-27, -12) * s, base + Vector2(-7, -29) * s, base + Vector2(16, -25) * s], Color(1.0, 0.78, 0.48, 0.30), 1.2, s, 2.2)
	_unit_rim(canvas, [base + Vector2(16, 6) * s, base + Vector2(35, 2) * s, base + Vector2(42, -15) * s], Color(0.72, 0.98, 0.92, 0.25), 1.1, s)

static func _h_black_fox(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 深色披风与高领
	Art.poly(canvas, [o + Vector2(-15, -9) * s, o + Vector2(-25, 10) * s, o + Vector2(-18, 32) * s, o + Vector2(-2, 29) * s, o + Vector2(6, 4) * s], Color("#101d1d", 0.93))
	Art.poly(canvas, [o + Vector2(-15, -9) * s, o + Vector2(-22, 8) * s, o + Vector2(-10, 26) * s], Color("#1e3334", 0.65))
	_h_legs(canvas, o, s, 7.0, 4.5)
	_tech_pack(canvas, o, s, 12.0, 19.0)
	_tech_torso(canvas, o, s, 0.98)
	for sx in [-1.0, 1.0]:
		Art.poly(canvas, [o + Vector2(sx * 12, -8) * s, o + Vector2(sx * 21, -4) * s, o + Vector2(sx * 19, 5) * s, o + Vector2(sx * 11, 2) * s], Color("#141f20", 0.97))
		Art.polyline(canvas, [o + Vector2(sx * 12, -8) * s, o + Vector2(sx * 21, -4) * s, o + Vector2(sx * 19, 5) * s], Color(C_BRASS_HI, 0.36), 1.0 * s)
		Art.circle(canvas, o + Vector2(sx * 19, -1) * s, 1.1 * s, Color("#f0b35e", 0.5))
	# 披风内衬与腰带
	Art.poly(canvas, [o + Vector2(-12, -2) * s, o + Vector2(-4, 4) * s, o + Vector2(-10, 18) * s, o + Vector2(-20, 14) * s], Color("#203d3d", 0.75))
	Art.line(canvas, o + Vector2(-10, 8) * s, o + Vector2(10, 8) * s, Color(C_BRASS, 0.6), 1.8 * s)
	Art.circle(canvas, o + Vector2(0, 8) * s, 1.6 * s, Color("#e9bd71", 0.7))
	_arm(canvas, o + Vector2(-9, -3) * s, o + Vector2(-1, 5) * s, s, Color("#152224", 0.97), 4.2)
	_arm(canvas, o + Vector2(10, -3) * s, o + Vector2(17, 1) * s, s, Color("#152224", 0.97), 4.2)
	_tech_helmet(canvas, o + Vector2(0, -20) * s, s, Color("#f0b35e"), false, false)
	# 黑狐耳状传感器与单眼瞄具
	Art.poly(canvas, [o + Vector2(-6.5, -26) * s, o + Vector2(-13, -36) * s, o + Vector2(-2.5, -30) * s], Color("#111f1f", 0.97))
	Art.poly(canvas, [o + Vector2(6.5, -26) * s, o + Vector2(13, -36) * s, o + Vector2(2.5, -30) * s], Color("#111f1f", 0.97))
	Art.circle(canvas, o + Vector2(4.6, -20.5) * s, 1.6 * s, Color("#ffcf8a", 0.7 + 0.18 * sin(time * 3.0)))
	# 反器材步枪
	_tech_rifle(canvas, o + Vector2(-4, 1) * s, Vector2(1, -0.10), s, 39.0, true)
	Art.rrect(canvas, o + Vector2(19, -9.0) * s, 12.0 * s, 3.0 * s, 0.8 * s, Color("#0b1616", 0.95), Color(C_BRASS_HI, 0.3), 0.8 * s)
	Art.circle(canvas, o + Vector2(25, -10.0) * s, 1.3 * s, Color(C_GLOW, 0.5))
	Art.line(canvas, o + Vector2(33, -1.4) * s, o + Vector2(44, -2.4) * s, Color("#d5b377", 0.46), 1.6 * s)
	Art.line(canvas, o + Vector2(35, -3.0) * s, o + Vector2(42, 0.4) * s, Color(C_BRASS, 0.3), 1.0 * s)
	_unit_rim(canvas, [o + Vector2(-20, -10) * s, o + Vector2(-9, -27) * s, o + Vector2(6, -29) * s], Color(1.0, 0.78, 0.46, 0.30), 1.1, s, 2.0)
	_unit_rim(canvas, [o + Vector2(-24, 12) * s, o + Vector2(-18, 29) * s], Color(0.58, 0.92, 0.88, 0.22), 1.0, s)

static func _h_titan(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 泰坦：轨道投放的重型双足作战机体
	for sx in [-1.0, 1.0]:
		var hip := o + Vector2(sx * 13.0, -2.0) * s
		var knee := o + Vector2(sx * 18.0, 13.0) * s
		var foot := o + Vector2(sx * 21.0, 29.0) * s
		Art.line(canvas, hip, knee, Color(0.035, 0.05, 0.045, 0.97), 12.0 * s)
		Art.line(canvas, hip, knee, Color("#4e605a", 0.98), 8.4 * s)
		Art.line(canvas, knee, foot, Color(0.035, 0.05, 0.045, 0.97), 10.0 * s)
		Art.line(canvas, knee, foot, Color("#46544f", 0.98), 6.6 * s)
		Art.circle(canvas, knee, 7.2 * s, Color("#263632", 0.98))
		Art.circle(canvas, knee, 3.6 * s, Color("#8c9c8c", 0.45))
		Art.arc(canvas, knee, 8.4 * s, -1.6, 0.6, Color(C_GLOW, 0.30), 1.2 * s)
		Art.rrect(canvas, foot + Vector2(sx * 3.0, 1.0) * s, 25.0 * s, 10.0 * s, 2.4 * s, Color("#202e2a", 0.98), Color("#596a60", 0.45), 1.1 * s)
		for i in 2:
			Art.circle(canvas, foot + Vector2(sx * (5.0 + i * 5.0), 2.0) * s, 2.0 * s, Color(C_TECH_HI, 0.28))
	# 背部散热架
	Art.rrect(canvas, o + Vector2(0, -45) * s, 30.0 * s, 16.0 * s, 3.0 * s, Color("#243734", 0.97), Color(C_TECH_HI, 0.3), 1.0 * s)
	for i in 4:
		Art.line(canvas, o + Vector2(-11.0 + float(i) * 7.5, -51.0) * s, o + Vector2(-14.0 + float(i) * 7.5, -38.0) * s, Color(C_TECH_HI, 0.35), 1.4 * s)
	# 躯干与核心
	var chest := [o + Vector2(-26, -24) * s, o + Vector2(-17, -35) * s, o + Vector2(17, -35) * s, o + Vector2(27, -24) * s, o + Vector2(22, -2) * s, o + Vector2(9, 6) * s, o + Vector2(-10, 6) * s, o + Vector2(-24, -2) * s]
	Art.poly(canvas, chest, Color("#344843", 0.99))
	_armor_grad(canvas, chest, Color(0.62, 0.78, 0.72, 0.26), Color(0.02, 0.05, 0.045, 0.42))
	Art.polyline(canvas, chest, Color(0.025, 0.04, 0.035, 0.96), 1.8 * s, true)
	Art.poly(canvas, [o + Vector2(-21, -28) * s, o + Vector2(-9, -33) * s, o + Vector2(-5, -4) * s, o + Vector2(-19, -4) * s], Color(C_TECH_HI, 0.13))
	Art.ellipse(canvas, o + Vector2(0, -16) * s, 10.0 * s, 9.0 * s, Color("#0a1614", 0.98), 0.0)
	Art.circle(canvas, o + Vector2(0, -16) * s, 6.4 * s + sin(time * 2.0) * 0.4, Color(C_AMBER, 0.34 + 0.10 * sin(time * 3.0)))
	Art.circle(canvas, o + Vector2(0, -16) * s, 3.0 * s, Color("#ffe3a9", 0.84))
	Art.ring(canvas, o + Vector2(0, -16) * s, 12.0 * s, Color(C_GLOW, 0.22), 1.2 * s)
	Art.line(canvas, o + Vector2(-20, -3) * s, o + Vector2(20, -3) * s, Color(0.03, 0.05, 0.045, 0.82), 1.6 * s)
	for i in 3:
		Art.line(canvas, o + Vector2(-9.0 + float(i) * 8.0, 0.0) * s, o + Vector2(-9.0 + float(i) * 8.0, 5.0) * s, Color(C_AMBER, 0.34), 1.1 * s)
	# 肩甲
	for sx in [-1.0, 1.0]:
		var pad := [o + Vector2(sx * 17, -35) * s, o + Vector2(sx * 33, -31) * s, o + Vector2(sx * 38, -16) * s, o + Vector2(sx * 28, -7) * s, o + Vector2(sx * 15, -14) * s]
		Art.poly(canvas, pad, Color("#3d514b", 0.99))
		Art.polyline(canvas, pad, Color(0.025, 0.04, 0.035, 0.95), 1.5 * s, true)
		Art.line(canvas, o + Vector2(sx * 20, -33) * s, o + Vector2(sx * 32, -30) * s, Color(C_TECH_HI, 0.42), 1.4 * s)
		Art.circle(canvas, o + Vector2(sx * 31, -16) * s, 2.6 * s, Color(C_GLOW, 0.36 + 0.12 * sin(time * 2.4)))
	# 左臂与防御盾
	Art.line(canvas, o + Vector2(-30, -23) * s, o + Vector2(-43, 2) * s, Color(0.03, 0.05, 0.045, 0.97), 8.0 * s)
	Art.line(canvas, o + Vector2(-30, -23) * s, o + Vector2(-43, 2) * s, Color("#40534d", 0.98), 5.4 * s)
	var shield := [o + Vector2(-54, -12) * s, o + Vector2(-42, -19) * s, o + Vector2(-33, -9) * s, o + Vector2(-37, 14) * s, o + Vector2(-48, 20) * s, o + Vector2(-58, 9) * s]
	Art.poly(canvas, shield, Color("#233731", 0.97))
	Art.polyline(canvas, shield, Color(C_TECH_HI, 0.45), 1.5 * s, true)
	Art.line(canvas, o + Vector2(-51, -11) * s, o + Vector2(-43, 11) * s, Color(C_GLOW, 0.33), 1.2 * s)
	Art.circle(canvas, o + Vector2(-46, 1) * s, 3.6 * s, Color(C_AMBER, 0.42 + 0.1 * sin(time * 2.0)))
	# 右臂与泰坦轨道炮
	Art.line(canvas, o + Vector2(29, -23) * s, o + Vector2(40, -6) * s, Color(0.03, 0.05, 0.045, 0.97), 8.8 * s)
	Art.line(canvas, o + Vector2(29, -23) * s, o + Vector2(40, -6) * s, Color("#40534d", 0.98), 5.6 * s)
	Art.line(canvas, o + Vector2(35, -9) * s, o + Vector2(58, -1) * s, Color(0.03, 0.045, 0.04, 0.98), 8.8 * s)
	Art.line(canvas, o + Vector2(35, -9) * s, o + Vector2(58, -1) * s, Color("#5b6e67", 0.98), 6.0 * s)
	Art.line(canvas, o + Vector2(37, -11) * s, o + Vector2(57, -3.5) * s, Color(C_TECH_HI, 0.45), 1.5 * s)
	Art.rrect(canvas, o + Vector2(58, -1) * s, 8.0 * s, 7.0 * s, 1.6 * s, Color(C_TECH_LO, 0.98), Color(C_AMBER, 0.42), 1.0 * s)
	Art.circle(canvas, o + Vector2(63, -1) * s, 2.4 * s, Color(C_AMBER, 0.4 + 0.12 * sin(time * 2.4)))
	# 头部、散热口与轨道信标
	Art.rrect(canvas, o + Vector2(0, -46) * s, 15.0 * s, 11.0 * s, 2.5 * s, Color("#2e423d", 0.98), Color(0.03, 0.05, 0.045, 0.95), 1.2 * s)
	Art.rrect(canvas, o + Vector2(0, -46) * s, 10.0 * s, 2.8 * s, 1.0 * s, Color(C_GLOW, 0.54 + 0.18 * sin(time * 3.0)))
	Art.ellipse(canvas, o + Vector2(0, -50) * s, 5.2 * s, 2.6 * s, Color("#1d2e2a", 0.96))
	Art.line(canvas, o + Vector2(-6, -50) * s, o + Vector2(-10, -61) * s, Color(C_TECH_HI, 0.7), 1.1 * s)
	Art.circle(canvas, o + Vector2(-10.2, -61.8) * s, 1.5 * s, Color(C_GLOW, 0.56 + 0.2 * sin(time * 2.6)))
	for i in 2:
		Art.arc(canvas, o + Vector2(0, -20) * s, 30.0 + float(i) * 5.0, -2.6, -0.55, Color(C_GLOW, 0.14 - float(i) * 0.03), 1.2 * s)
	for i in 4:
		var t := fposmod(time * 0.08 + float(i) * 0.25, 1.0)
		Art.circle(canvas, o + Vector2(-26.0 + float(i) * 17.0, -34.0 - t * 10.0) * s, 1.2 * s, Color(1.0, 0.81, 0.5, 0.26 * (1.0 - t)))
	_unit_rim(canvas, [o + Vector2(-25, -25) * s, o + Vector2(-17, -37) * s, o + Vector2(16, -37) * s], Color(0.62, 0.95, 0.88, 0.33), 1.4, s, 2.4)
	_unit_rim(canvas, [o + Vector2(-38, 6) * s, o + Vector2(-32, 24) * s], Color(1.0, 0.76, 0.45, 0.28), 1.1, s, 2.0)

# ---------------------------------------------------------------------------
# v0.7 单位：星辉议会高等兵种与可建造 BOSS
# ---------------------------------------------------------------------------

static func _e_necromancer(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	var top := o + Vector2(-23, -30) * s + Vector2(0, sin(time * 1.3) * 1.3) * s
	# 枯木法杖与亡魂灯
	Art.line(canvas, o + Vector2(-20, 29) * s, top, Color("#3c3028", 0.97), 2.8 * s)
	Art.line(canvas, o + Vector2(-20.6, 29) * s, top + Vector2(-0.2, 0), Color("#7c6950", 0.35), 1.0 * s)
	Art.arc(canvas, top + Vector2(0, -9) * s, 7.0 * s, -2.9, 0.4, Color("#85745b", 0.85), 1.9 * s)
	Art.circle(canvas, top + Vector2(0, -9) * s, 5.0 * s + sin(time * 2.0) * 0.5, Color("#8ccf91", 0.30))
	Art.circle(canvas, top + Vector2(0, -9) * s, 2.4 * s, Color("#c9efc1", 0.82))
	Art.arc(canvas, top + Vector2(0, -9) * s, 2.8 * s, 0.2, 2.8, Color("#5b8d60", 0.82), 1.2 * s)
	_e_robe(canvas, o, s, Color("#3b3146"), Color("#1e1826"), Color("#a39373"))
	_arm(canvas, o + Vector2(-9, -2) * s, o + Vector2(-19, 5) * s, s, Color("#30283a", 0.95), 3.7)
	_arm(canvas, o + Vector2(9, -2) * s, o + Vector2(18, -5) * s, s, Color("#30283a", 0.95), 3.7)
	# 兜帽与枯瘦面容
	Art.poly(canvas, [o + Vector2(-12, -17) * s, o + Vector2(0, -35) * s, o + Vector2(12, -17) * s, o + Vector2(8, -10) * s, o + Vector2(-8, -10) * s], Color("#211c2c", 0.98))
	_e_face(canvas, o + Vector2(0, -18) * s, s)
	Art.poly(canvas, [o + Vector2(-8, -25) * s, o + Vector2(0, -35) * s, o + Vector2(8, -25) * s], Color("#18131f", 0.92))
	for sx in [-1.0, 1.0]:
		Art.circle(canvas, o + Vector2(sx * 2.6, -18) * s, 0.9 * s, Color("#bdf2c4", 0.7 + 0.2 * sin(time * 3.0 + sx)))
	Art.poly(canvas, [o + Vector2(-4, -12.0) * s, o + Vector2(0, -9.0) * s, o + Vector2(4, -12.0) * s, o + Vector2(0, -6.0) * s], Color("#c8c1af", 0.72))
	# 漂浮的骨片与魂火
	for i in 3:
		var ang := time * 0.5 + float(i) * 2.1
		var bp := o + Vector2(cos(ang) * 23.0, -4.0 + sin(ang * 1.3) * 13.0) * s
		Art.rrect(canvas, bp, 3.2 * s, 7.6 * s, 1.2 * s, Color("#c3bba8", 0.6))
		Art.circle(canvas, bp + Vector2(0, -5) * s, 1.3 * s, Color("#a5e5a8", 0.5))
	for i in 2:
		var t := fposmod(time * 0.22 + float(i) * 0.4, 1.0)
		Art.circle(canvas, o + Vector2(-18.0 + t * 15.0, 5.0 - t * 30.0) * s, 1.5 * s, Color("#9fe0a2", 0.28 * (1.0 - t)))
	_unit_rim(canvas, [o + Vector2(-10, -22) * s, o + Vector2(0, -37) * s, o + Vector2(11, -22) * s], Color(0.64, 0.92, 0.7, 0.30), 1.1, s, 2.0)

static func _e_skeleton(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	var bone := Color("#c4bca9")
	var bone_lo := Color("#8c8574")
	var dark := Color("#262d28")
	# 破碎的裹布与腿骨
	for sx in [-1.0, 1.0]:
		Art.line(canvas, o + Vector2(sx * 4.0, 7.0) * s, o + Vector2(sx * 6.4, 22.0) * s, bone_lo, 2.4 * s)
		Art.line(canvas, o + Vector2(sx * 6.4, 22.0) * s, o + Vector2(sx * 7.2, 30.0) * s, bone, 2.2 * s)
		Art.line(canvas, o + Vector2(sx * 4.6, 30.0) * s, o + Vector2(sx * 10.0, 30.0) * s, bone_lo, 2.0 * s)
		Art.poly(canvas, [o + Vector2(sx * 6, -4) * s, o + Vector2(sx * 12, 8) * s, o + Vector2(sx * 8, 15) * s, o + Vector2(sx * 3, 5) * s, o + Vector2(sx * 2, -6) * s], Color("#3e463d", 0.72))
	# 骨盆、脊柱与肋骨
	Art.ellipse(canvas, o + Vector2(0, 7) * s, 6.0 * s, 3.2 * s, bone_lo, 0.0)
	for i in 3:
		Art.ellipse(canvas, o + Vector2(0, 0.0 + float(i) * 5.0) * s, 4.5 * s, 2.8 * s, Color(bone, 0.72), 0.0)
	for i in 4:
		var y := -8.0 + float(i) * 4.2
		Art.arc(canvas, o + Vector2(0, y) * s, 8.5 * s, -0.15, PI + 0.15, Color(bone, 0.72 - float(i) * 0.06), 1.5 * s)
		Art.line(canvas, o + Vector2(0, -9 + float(i) * 4.2) * s, o + Vector2(0, 6) * s, Color(bone_lo, 0.8), 1.0 * s)
	# 肩臂与锈剑
	Art.line(canvas, o + Vector2(-20, -7) * s, o + Vector2(-28, 7) * s, bone_lo, 2.4 * s)
	Art.line(canvas, o + Vector2(-28, 7) * s, o + Vector2(-24, 17) * s, bone, 2.0 * s)
	Art.arc(canvas, o + Vector2(-30, 14) * s, 4.4 * s, -0.8, 1.2, Color("#d6d2c2", 0.8), 1.2 * s)
	Art.line(canvas, o + Vector2(21, -6) * s, o + Vector2(26, 8) * s, bone, 2.3 * s)
	Art.line(canvas, o + Vector2(26, 8) * s, o + Vector2(37, -11) * s, Color("#707266", 0.92), 2.6 * s)
	Art.line(canvas, o + Vector2(27, 10) * s, o + Vector2(31, 11) * s, Color("#a98d5d", 0.88), 2.0 * s)
	Art.line(canvas, o + Vector2(37, -11) * s, o + Vector2(42, -17) * s, Color("#b6b5a5", 0.6), 1.2 * s)
	# 头骨、眼窝与破损头盔
	Art.circle(canvas, o + Vector2(0, -23) * s, 7.6 * s, Color("#8e8676", 0.96))
	Art.ellipse(canvas, o + Vector2(0, -25) * s, 6.7 * s, 6.0 * s, bone, 0.0)
	Art.ellipse(canvas, o + Vector2(-2.7, -24.5) * s, 2.1 * s, 2.4 * s, Color("#101512", 0.94), 0.0)
	Art.ellipse(canvas, o + Vector2(2.8, -24.5) * s, 2.1 * s, 2.4 * s, Color("#101512", 0.94), 0.0)
	Art.circle(canvas, o + Vector2(-2.5, -24.5) * s, 0.65 * s, Color("#9be7a7", 0.68 + 0.2 * sin(time * 3.0)))
	Art.circle(canvas, o + Vector2(2.8, -24.5) * s, 0.65 * s, Color("#9be7a7", 0.68 + 0.2 * sin(time * 3.0 + 0.7)))
	Art.poly(canvas, [o + Vector2(-2.5, -20.0) * s, o + Vector2(0, -18.2) * s, o + Vector2(2.4, -20.0) * s, o + Vector2(0, -21.0) * s], Color("#3f3b34", 0.85))
	for i in 3:
		Art.line(canvas, o + Vector2(-3.6 + float(i) * 3.6, -16.4) * s, o + Vector2(-3.2 + float(i) * 3.6, -13.8) * s, Color("#242b27", 0.75), 0.9 * s)
	Art.poly(canvas, [o + Vector2(-8, -28) * s, o + Vector2(-3, -34) * s, o + Vector2(4, -33) * s, o + Vector2(8, -28) * s, o + Vector2(2, -29) * s, o + Vector2(-4, -29) * s], Color("#4c554c", 0.78))
	Art.line(canvas, o + Vector2(-1.5, -34.0) * s, o + Vector2(0.5, -38.0) * s, Color("#7d8b73", 0.55), 1.1 * s)
	_unit_rim(canvas, [o + Vector2(-8, -30) * s, o + Vector2(0, -37) * s, o + Vector2(9, -29) * s], Color(0.76, 0.95, 0.8, 0.26), 1.0, s, 1.6)

static func _e_chaos_mage(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	var bob := sin(time * 1.8) * 2.0
	# 法杖与火球
	var top := o + Vector2(25, -26 + bob) * s
	Art.line(canvas, o + Vector2(22, 29) * s, top, Color("#382c26", 0.98), 2.8 * s)
	Art.arc(canvas, top + Vector2(0, -8) * s, 7.2 * s, -2.8, 0.4, Color("#7f6b50", 0.8), 1.7 * s)
	for i in 2:
		Art.circle(canvas, top + Vector2(0, -8) * s, (6.0 + float(i) * 3.0) * s, Color(C_FIRE, 0.18 - float(i) * 0.05))
	Art.circle(canvas, top + Vector2(0, -8) * s, 4.3 * s + sin(time * 3.0) * 0.6, Color(C_FIRE, 0.5))
	Art.circle(canvas, top + Vector2(0, -8) * s, 2.2 * s, Color("#ffd8a0", 0.86))
	# 火焰纹章长袍
	_e_robe(canvas, o, s, Color("#4a2f32"), Color("#251b22"), Color("#b18a64"))
	_arm(canvas, o + Vector2(-9, -2) * s, o + Vector2(-18, 8) * s, s, Color("#3c252b", 0.95), 3.8)
	_arm(canvas, o + Vector2(9, -2) * s, o + Vector2(19, -5) * s, s, Color("#3c252b", 0.95), 3.8)
	# 兜帽与尖角
	Art.poly(canvas, [o + Vector2(-12, -17) * s, o + Vector2(0, -35) * s, o + Vector2(13, -17) * s, o + Vector2(8, -10) * s, o + Vector2(-8, -10) * s], Color("#221a22", 0.98))
	_e_face(canvas, o + Vector2(0, -18) * s, s)
	for sx in [-1.0, 1.0]:
		Art.line(canvas, o + Vector2(sx * 7, -27) * s, o + Vector2(sx * 15, -38) * s, Color("#5e4038", 0.95), 2.8 * s)
		Art.line(canvas, o + Vector2(sx * 12, -35) * s, o + Vector2(sx * 18, -34) * s, Color("#87654c", 0.85), 1.6 * s)
		Art.circle(canvas, o + Vector2(sx * 3.0, -18) * s, 0.9 * s, Color("#ffd29a", 0.65 + 0.2 * sin(time * 3.0 + sx)))
	Art.poly(canvas, [o + Vector2(-4, -13) * s, o + Vector2(0, -10) * s, o + Vector2(4, -13) * s, o + Vector2(0, -7) * s], Color("#c98f5c", 0.74))
	# 环绕火屑与熔火之环
	for i in 4:
		var t := fposmod(time * 0.22 + float(i) * 0.25, 1.0)
		Art.circle(canvas, o + Vector2(-20.0 + float(i) * 12.0 + sin(t * 6.0) * 8.0, -30.0 + t * 48.0) * s, 1.3 * s, Color("#ffb56e", 0.30 * (1.0 - t)))
	Art.arc(canvas, o + Vector2(0, 2) * s, 28.0 * s, 0.1, 1.8, Color("#e89258", 0.28), 1.5 * s)
	_unit_rim(canvas, [o + Vector2(-10, -22) * s, o + Vector2(0, -37) * s, o + Vector2(11, -22) * s], Color(1.0, 0.67, 0.4, 0.34), 1.1, s, 2.0)

static func _e_astral_marksman(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 星界长弓
	var bow_c := o + Vector2(22, -5) * s
	Art.arc(canvas, bow_c, 26.0 * s, -1.4, 1.4, Color("#8fae9a", 0.8), 2.2 * s)
	Art.arc(canvas, bow_c, 28.0 * s, -1.2, 1.1, Color(C_MAGIC, 0.26), 1.1 * s)
	Art.line(canvas, bow_c + Vector2(-2.5, -26) * s, bow_c + Vector2(-2.5, 26) * s, Color("#d5d2bc", 0.45), 0.8 * s)
	Art.line(canvas, o + Vector2(7, -2) * s, bow_c + Vector2(-10, 0) * s, Color("#d7dfc0", 0.72), 1.1 * s)
	Art.poly(canvas, [bow_c + Vector2(-12, 0) * s, bow_c + Vector2(21, -1.4) * s, bow_c + Vector2(23, 0) * s, bow_c + Vector2(21, 1.4) * s], Color(C_GLOW, 0.55))
	# 长袍、箭袋与披肩
	_e_robe(canvas, o, s, Color("#35493a"), Color("#1d2a21"), Color("#b9aa7f"))
	_arm(canvas, o + Vector2(-9, -2) * s, o + Vector2(-4, 7) * s, s, Color("#2d3e31", 0.95), 3.7)
	_arm(canvas, o + Vector2(10, -3) * s, o + Vector2(14, 1) * s, s, Color("#2d3e31", 0.95), 3.7)
	Art.poly(canvas, [o + Vector2(-18, 0) * s, o + Vector2(-14, -16) * s, o + Vector2(-5, -12) * s, o + Vector2(-1, 12) * s, o + Vector2(-10, 23) * s], Color("#26382c", 0.9))
	for i in 3:
		Art.line(canvas, o + Vector2(-17.0 + float(i) * 3.5, -15) * s, o + Vector2(-20.0 + float(i) * 3.5, -30) * s, Color("#c1b88f", 0.6), 1.3 * s)
		Art.circle(canvas, o + Vector2(-20.0 + float(i) * 3.5, -31.0) * s, 1.2 * s, Color("#d8d3b8", 0.45))
	# 兜帽与星纹
	Art.poly(canvas, [o + Vector2(-11, -17) * s, o + Vector2(0, -34) * s, o + Vector2(11, -17) * s, o + Vector2(7, -10) * s, o + Vector2(-8, -10) * s], Color("#1f2d25", 0.98))
	_e_face(canvas, o + Vector2(0, -18) * s, s)
	Art.poly(canvas, [o + Vector2(-3, -28) * s, o + Vector2(0, -35) * s, o + Vector2(4, -28) * s, o + Vector2(0, -24) * s], Color(C_MAGIC, 0.28))
	Art.circle(canvas, o + Vector2(0, -30.5) * s, 1.3 * s, Color("#e3f6df", 0.75))
	for sx in [-1.0, 1.0]:
		Art.circle(canvas, o + Vector2(sx * 2.5, -18.5) * s, 0.8 * s, Color("#d6f0cf", 0.6))
	for i in 3:
		var a := time * 0.6 + float(i) * 1.7
		Art.circle(canvas, bow_c + Vector2(cos(a) * 17.0, -4.0 + sin(a) * 17.0) * s, 1.2 * s, Color("#c5f2cf", 0.42))
	_unit_rim(canvas, [o + Vector2(-10, -22) * s, o + Vector2(0, -36) * s, o + Vector2(10, -22) * s], Color(0.62, 0.96, 0.78, 0.32), 1.1, s, 2.0)

static func _e_thunder_mage(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	var top := o + Vector2(-23, -29) * s + Vector2(sin(time * 1.5) * 1.0, 0) * s
	# 引雷长杖
	Art.line(canvas, o + Vector2(-20, 29) * s, top, Color("#2b3537", 0.97), 2.8 * s)
	Art.line(canvas, o + Vector2(-20.6, 29) * s, top + Vector2(-0.2, 0), Color("#a9bdbb", 0.32), 1.0 * s)
	for i in 3:
		Art.arc(canvas, top + Vector2(0, -8) * s, (5.0 + float(i) * 3.3) * s, -1.2, 1.2, Color("#9fd5ec", 0.5 - float(i) * 0.1), 1.1 * s)
	Art.poly(canvas, [top + Vector2(0, -19) * s, top + Vector2(4, -8) * s, top + Vector2(0, -1) * s, top + Vector2(-4, -8) * s], Color("#bfe4ef", 0.72))
	Art.circle(canvas, top + Vector2(0, -8) * s, 3.2 * s + sin(time * 4.0) * 0.4, Color("#a8dff1", 0.4))
	Art.circle(canvas, top + Vector2(0, -8) * s, 1.4 * s, Color("#f2fcff", 0.9))
	# 蓝灰长袍与浮空金属环
	_e_robe(canvas, o, s, Color("#304453"), Color("#1c2933"), Color("#a2b6b9"))
	_arm(canvas, o + Vector2(-9, -2) * s, o + Vector2(-18, 6) * s, s, Color("#273743", 0.95), 3.8)
	_arm(canvas, o + Vector2(9, -2) * s, o + Vector2(18, -5) * s, s, Color("#273743", 0.95), 3.8)
	for i in 2:
		var ry := -2.0 + float(i) * 15.0
		Art.ellipse(canvas, o + Vector2(0, ry) * s, 29.0 * s, 7.0 * s, Color("#7eb7cb", 0.13 + float(i) * 0.04), 0.0)
	Art.poly(canvas, [o + Vector2(-12, -17) * s, o + Vector2(0, -35) * s, o + Vector2(12, -17) * s, o + Vector2(8, -10) * s, o + Vector2(-8, -10) * s], Color("#1b2a35", 0.98))
	_e_face(canvas, o + Vector2(0, -18) * s, s)
	for sx in [-1.0, 1.0]:
		Art.line(canvas, o + Vector2(sx * 7, -27) * s, o + Vector2(sx * 13, -34) * s, Color("#8ea8ad", 0.65), 1.3 * s)
		Art.circle(canvas, o + Vector2(sx * 2.6, -18.5) * s, 0.85 * s, Color("#b4e8fb", 0.8))
	# 电弧
	for i in 4:
		var a1 := time * 2.0 + float(i) * 1.7
		var p1 := o + Vector2(cos(a1) * 26.0, -6.0 + sin(a1 * 1.4) * 18.0) * s
		Art.polyline(canvas, [top + Vector2(0, -8) * s, p1 + Vector2(sin(a1 * 3.0) * 5.0, -5.0) * s, p1], Color("#b9e7f5", 0.45), 1.0 * s)
		Art.circle(canvas, p1, 1.4 * s, Color("#eafcff", 0.5))
	for i in 3:
		Art.circle(canvas, o + Vector2(-18.0 + float(i) * 8.0, -30.0 - sin(time * 1.8 + i) * 2.0) * s, 1.8 * s, Color("#8fd5ef", 0.7))
	_unit_rim(canvas, [o + Vector2(-8, -10) * s, o + Vector2(0, -37) * s, o + Vector2(10, -12) * s], Color(0.62, 0.9, 1.0, 0.36), 1.1, s, 2.0)

static func _e_moonsteel_guard(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 厚重的月钢铠甲
	# 腿甲与战靴
	for sx in [-1.0, 1.0]:
		Art.line(canvas, o + Vector2(sx * 10, 8) * s, o + Vector2(sx * 14, 28) * s, Color("#3c4b49", 0.96), 8.4 * s)
		Art.line(canvas, o + Vector2(sx * 10, 8) * s, o + Vector2(sx * 14, 28) * s, Color("#73827b", 0.92), 5.6 * s)
		Art.rrect(canvas, o + Vector2(sx * 15, 30) * s, 13.0 * s, 5.4 * s, 1.6 * s, Color("#2d3b38", 0.97), Color("#9fae9f", 0.4), 0.9 * s)
		Art.circle(canvas, o + Vector2(sx * 14, 15) * s, 4.2 * s, Color("#50645e", 0.95))
		Art.circle(canvas, o + Vector2(sx * 14, 15) * s, 2.0 * s, Color("#a2b7a7", 0.55))
	# 躯干与大肩甲
	Art.poly(canvas, [o + Vector2(-19, -17) * s, o + Vector2(18, -18) * s, o + Vector2(21, 2) * s, o + Vector2(11, 13) * s, o + Vector2(-12, 13) * s, o + Vector2(-22, 2) * s], Color("#40534e", 0.98))
	_armor_grad(canvas, [o + Vector2(-19, -17) * s, o + Vector2(18, -18) * s, o + Vector2(21, 2) * s, o + Vector2(11, 13) * s, o + Vector2(-12, 13) * s, o + Vector2(-22, 2) * s], Color(0.74, 0.84, 0.78, 0.26), Color(0.02, 0.04, 0.035, 0.42))
	Art.polyline(canvas, [o + Vector2(-19, -17) * s, o + Vector2(18, -18) * s, o + Vector2(21, 2) * s, o + Vector2(11, 13) * s, o + Vector2(-12, 13) * s, o + Vector2(-22, 2) * s], Color(0.025, 0.04, 0.04, 0.95), 1.6 * s, true)
	for sx in [-1.0, 1.0]:
		Art.poly(canvas, [o + Vector2(sx * 12, -18) * s, o + Vector2(sx * 28, -12) * s, o + Vector2(sx * 28, 4) * s, o + Vector2(sx * 13, 6) * s], Color("#566b64", 0.97))
		Art.polyline(canvas, [o + Vector2(sx * 12, -18) * s, o + Vector2(sx * 28, -12) * s, o + Vector2(sx * 28, 4) * s, o + Vector2(sx * 13, 6) * s], Color(C_BRASS_HI, 0.35), 1.2 * s, true)
		Art.circle(canvas, o + Vector2(sx * 21, -6) * s, 2.8 * s, Color(C_BRASS, 0.5))
		Art.circle(canvas, o + Vector2(sx * 21, -6) * s, 1.2 * s, Color(C_MAGIC, 0.45))
		Art.rrect(canvas, o + Vector2(sx * 13, 13) * s, 8.0 * s, 11.0 * s, 2.0 * s, Color("#2f403b", 0.95), Color("#859587", 0.35), 0.8 * s)
	Art.arc(canvas, o + Vector2(0, -15) * s, 13.0 * s, 0.2, PI - 0.2, Color("#b39a6c", 0.42), 1.4 * s)
	Art.circle(canvas, o + Vector2(0, -2) * s, 2.6 * s, Color("#e0c785", 0.68))
	# 头盔与精灵面容
	_e_face(canvas, o + Vector2(0, -27) * s, s)
	Art.poly(canvas, [o + Vector2(-11, -22) * s, o + Vector2(-7, -31) * s, o + Vector2(0, -35) * s, o + Vector2(8, -31) * s, o + Vector2(11, -21) * s, o + Vector2(6, -27) * s, o + Vector2(0, -30) * s, o + Vector2(-6, -27) * s], Color("#4c605a", 0.95))
	Art.line(canvas, o + Vector2(0, -35) * s, o + Vector2(0, -40) * s, Color(C_BRASS, 0.6), 1.6 * s)
	Art.circle(canvas, o + Vector2(0, -41) * s, 2.0 * s, Color(C_MAGIC, 0.55))
	# 左手月钢塔盾
	var sc := o + Vector2(-33, 2) * s
	var sh := Art.shield_shape(sc, 26.0 * s, 42.0 * s)
	Art.poly(canvas, sh, Color("#3a4b47"))
	Art.poly(canvas, Art.shield_shape(sc, 19.0 * s, 32.0 * s), Color("#516c63", 0.78))
	Art.polyline(canvas, sh, Color("#b0bfae", 0.72), 2.2 * s, true)
	Art.arc(canvas, sc + Vector2(0, -2) * s, 14.0 * s, -2.1, -0.8, Color(C_BRASS_HI, 0.7), 2.4 * s)
	Art.circle(canvas, sc + Vector2(0, -1) * s, 4.0 * s, Color(C_BRASS, 0.65))
	Art.circle(canvas, sc + Vector2(0, -1) * s, 1.8 * s, Color(C_GLOW, 0.55))
	# 右手月钢长剑
	Art.line(canvas, o + Vector2(29, -1) * s, o + Vector2(48, -18) * s, Color("#b8c5b8", 0.95), 3.4 * s)
	Art.line(canvas, o + Vector2(26, 4) * s, o + Vector2(33, 4) * s, Color(C_BRASS, 0.75), 2.0 * s)
	Art.poly(canvas, [o + Vector2(48, -18) * s, o + Vector2(57, -27) * s, o + Vector2(51, -42) * s, o + Vector2(50, -27) * s], Color("#c9d3c1", 0.85))
	_unit_rim(canvas, [o + Vector2(-18, -19) * s, o + Vector2(0, -36) * s, o + Vector2(19, -20) * s], Color(0.7, 0.9, 0.78, 0.28), 1.3, s, 2.2)

static func _e_astral_rider(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 星界角鹿与骑手
	var b := o + Vector2(0, 9) * s
	# 鹿身
	Art.ellipse(canvas, b + Vector2(0, 0) * s, 31.0 * s, 13.0 * s, Color("#3a4f4c", 0.95), 0.0)
	Art.ellipse(canvas, b + Vector2(-2, -5) * s, 25.0 * s, 7.0 * s, Color("#59736b", 0.68), 0.0)
	for sx in [-1.0, 1.0]:
		Art.line(canvas, b + Vector2(sx * 18.0, 5.0) * s, b + Vector2(sx * 24.0, 20.0) * s, Color("#40554e", 0.95), 4.4 * s)
		Art.line(canvas, b + Vector2(sx * 24.0, 20.0) * s, b + Vector2(sx * 28.0, 31.0) * s, Color("#4a6259", 0.95), 3.6 * s)
		Art.line(canvas, b + Vector2(sx * 10.0, 8.0) * s, b + Vector2(sx * 14.0, 23.0) * s, Color("#344a44", 0.92), 4.0 * s)
		Art.line(canvas, b + Vector2(sx * 14.0, 23.0) * s, b + Vector2(sx * 18.0, 31.0) * s, Color("#334842", 0.92), 3.2 * s)
	# 颈部与头
	Art.line(canvas, b + Vector2(25, -5) * s, b + Vector2(38, -20) * s, Color("#425a53", 0.96), 7.0 * s)
	Art.poly(canvas, [b + Vector2(35, -24) * s, b + Vector2(48, -20) * s, b + Vector2(53, -13) * s, b + Vector2(44, -10) * s, b + Vector2(35, -14) * s], Color("#526c63", 0.96))
	Art.circle(canvas, b + Vector2(43, -18) * s, 1.5 * s, Color(C_GLOW, 0.7 + 0.2 * sin(time * 3.0)))
	Art.line(canvas, b + Vector2(36, -24) * s, b + Vector2(29, -43) * s, Color("#7e9688", 0.85), 1.8 * s)
	Art.line(canvas, b + Vector2(34, -32) * s, b + Vector2(41, -49) * s, Color("#8aab98", 0.8), 1.5 * s)
	Art.line(canvas, b + Vector2(43, -30) * s, b + Vector2(49, -44) * s, Color("#a0b5a5", 0.72), 1.3 * s)
	Art.arc(canvas, b + Vector2(3, 0) * s, 20.0 * s, -2.4, -0.8, Color(C_MAGIC, 0.2), 1.4 * s)
	# 尾巴与鞍毯
	Art.polyline(canvas, [b + Vector2(-30, -2) * s, b + Vector2(-43, -10) * s, b + Vector2(-48, -1) * s], Color("#7fab9b", 0.55), 2.6 * s)
	Art.polyline(canvas, [b + Vector2(-42, -9) * s, b + Vector2(-50, -14) * s], Color(C_MAGIC, 0.3), 1.2 * s)
	Art.poly(canvas, [b + Vector2(-17, -9) * s, b + Vector2(14, -10) * s, b + Vector2(10, 8) * s, b + Vector2(-15, 7) * s], Color("#513f54", 0.92))
	Art.line(canvas, b + Vector2(-10, 3) * s, b + Vector2(10, 2) * s, Color(C_BRASS_HI, 0.45), 1.5 * s)
	# 骑手
	var r := o + Vector2(-2, -25) * s
	Art.line(canvas, r + Vector2(-4, 11) * s, r + Vector2(3, 26) * s, Color("#263632", 0.9), 4.0 * s)
	Art.line(canvas, r + Vector2(7, 11) * s, r + Vector2(14, 24) * s, Color("#263632", 0.9), 4.0 * s)
	Art.poly(canvas, [r + Vector2(-10, -4) * s, r + Vector2(10, -4) * s, r + Vector2(13, 17) * s, r + Vector2(-9, 17) * s], Color("#3f5450", 0.96))
	Art.polyline(canvas, [r + Vector2(-10, -4) * s, r + Vector2(10, -4) * s, r + Vector2(13, 13) * s], Color(C_BRASS, 0.45), 1.3 * s, true)
	Art.line(canvas, r + Vector2(-8, 2) * s, r + Vector2(-22, -4) * s, Color("#364a45", 0.9), 4.8 * s)
	Art.line(canvas, r + Vector2(9, 2) * s, r + Vector2(22, 7) * s, Color("#364a45", 0.9), 4.8 * s)
	_e_face(canvas, r + Vector2(0, -16) * s, s)
	Art.poly(canvas, [r + Vector2(-7, -22) * s, r + Vector2(0, -33) * s, r + Vector2(8, -22) * s, r + Vector2(5, -18) * s, r + Vector2(-5, -18) * s], Color("#2b3b37", 0.96))
	Art.circle(canvas, r + Vector2(0, -28) * s, 1.5 * s, Color(C_GLOW, 0.6))
	# 星界长枪
	Art.line(canvas, r + Vector2(20, 0) * s, r + Vector2(42, -22) * s, Color("#c0c7ab", 0.8), 2.2 * s)
	Art.poly(canvas, [r + Vector2(42, -22) * s, r + Vector2(50, -28) * s, r + Vector2(44, -15) * s], Color(C_GLOW, 0.58))
	for i in 4:
		var t := fposmod(time * 0.22 + float(i) * 0.25, 1.0)
		Art.circle(canvas, b + Vector2(-24.0 + float(i) * 16.0, 24.0 - t * 15.0) * s, 1.2 * s, Color("#bcebdc", 0.34 * (1.0 - t)))
	_unit_rim(canvas, [r + Vector2(-10, -4) * s, r + Vector2(0, -34) * s, r + Vector2(11, -4) * s], Color(0.67, 0.96, 0.87, 0.3), 1.1, s, 2.0)

static func _s_orbital_lab(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	_s_platform(canvas, o, s, 37.0, 13.0)
	var pulse := 0.5 + 0.5 * sin(time * 2.1)
	# 主楼：倾斜的轨道通信枢纽
	var body := [o + Vector2(-31, 14) * s, o + Vector2(-27, -13) * s, o + Vector2(-12, -21) * s, o + Vector2(22, -16) * s, o + Vector2(31, 2) * s, o + Vector2(29, 23) * s, o + Vector2(-27, 24) * s]
	Art.poly(canvas, body, Color("#3d5451", 0.98))
	_armor_grad(canvas, body, Color(C_TECH_HI, 0.26), Color(C_TECH_LO, 0.5))
	Art.polyline(canvas, body, Color(0.025, 0.04, 0.035, 0.95), 1.6 * s, true)
	Art.poly(canvas, [o + Vector2(-27, -13) * s, o + Vector2(-12, -21) * s, o + Vector2(22, -16) * s, o + Vector2(22, -9) * s, o + Vector2(-29, -5) * s], Color(C_TECH_HI, 0.30))
	Art.polyline(canvas, [o + Vector2(-27, -13) * s, o + Vector2(-12, -21) * s, o + Vector2(22, -16) * s], Color(1.0, 0.83, 0.53, 0.35), 1.2 * s, true)
	# 侧翼服务器机柜与散热格栅
	for i in 3:
		var bx := -24.0 + float(i) * 9.0
		Art.rrect(canvas, o + Vector2(bx, 8) * s, 7.0 * s, 17.0 * s, 1.3 * s, Color(C_TECH_LO, 0.94), Color(C_TECH_HI, 0.28), 0.8 * s)
		Art.circle(canvas, o + Vector2(bx, 2) * s, 0.9 * s, Color(C_AMBER, 0.5 + 0.15 * sin(time * 2.3 + float(i))))
		Art.line(canvas, o + Vector2(bx - 2.2, 7.0) * s, o + Vector2(bx - 2.2, 13.0) * s, Color(C_GLOW, 0.22), 0.7 * s)
	for i in 2:
		Art.rrect(canvas, o + Vector2(22 + float(i) * 0.0, 8 + i * 6.0) * s, 9.0 * s, 4.2 * s, 1.0 * s, Color(C_TECH_LO, 0.85), Color(C_TECH_HI, 0.2), 0.6 * s)
	# 轨道上行天线与碟形接收器
	var mast_top := o + Vector2(8, -61) * s
	Art.line(canvas, o + Vector2(7, -18) * s, mast_top, Color(C_TECH_HI, 0.72), 2.2 * s)
	Art.line(canvas, o + Vector2(1, -20) * s, o + Vector2(6, -46) * s, Color(C_TECH_LO, 0.9), 1.3 * s)
	Art.line(canvas, o + Vector2(14, -20) * s, o + Vector2(11, -39) * s, Color(C_TECH_LO, 0.9), 1.3 * s)
	var dish := o + Vector2(-14, -36) * s
	Art.ellipse(canvas, dish, 19.0 * s, 8.0 * s, Color("#2d4b4a", 0.97), -0.30)
	Art.arc(canvas, dish, 21.0 * s, -0.7, 2.4, Color(C_TECH_HI, 0.58), 1.6 * s)
	Art.ellipse(canvas, dish + Vector2(-2, -2) * s, 12.0 * s, 4.4 * s, Color(0.32, 0.52, 0.5, 0.5), -0.30)
	Art.line(canvas, dish + Vector2(-8, 9) * s, o + Vector2(-8, -16) * s, Color(C_TECH_LO, 0.94), 2.0 * s)
	Art.circle(canvas, dish + Vector2(-2, -5) * s, 2.6 * s, Color(C_GLOW, 0.4 + 0.2 * pulse))
	# 卫星面板与全息轨道环
	for i in 3:
		var a := time * 0.55 + float(i) * 2.1
		Art.ellipse(canvas, o + Vector2(cos(a) * 30.0, -22.0 + sin(a) * 6.0) * s, 8.0 * s, 2.2 * s, Color(C_GLOW, 0.16), -0.2)
	Art.arc(canvas, o + Vector2(0, -32) * s, 25.0 * s + pulse * 1.0, -2.8, -0.4, Color(C_GLOW, 0.28), 1.3 * s)
	Art.circle(canvas, mast_top, 2.0 * s + pulse * 0.8, Color(C_AMBER, 0.68))
	Art.circle(canvas, mast_top, 5.0 * s + pulse * 1.2, Color(C_GLOW, 0.12))
	for i in 2:
		Art.rrect(canvas, o + Vector2(-31 + i * 0.0, 17 + i * 5.0) * s, 16.0 * s, 3.0 * s, 0.8 * s, Color(C_AMBER, 0.34), Color(0.05, 0.055, 0.05, 0.5), 0.6 * s)
	_unit_rim(canvas, [o + Vector2(-27, -14) * s, o + Vector2(-11, -23) * s, o + Vector2(22, -17) * s], Color(1.0, 0.82, 0.52, 0.30), 1.2, s, 2.2)

static func _s_sanctum_e(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	var pulse := 0.5 + 0.5 * sin(time * 2.0)
	# 阶梯式星穹基座
	for i in 3:
		var w := 37.0 - float(i) * 6.5
		Art.ellipse(canvas, o + Vector2(0, 27 - i * 6.0) * s, w * s, (11.0 - i * 2.0) * s, Color("#3b4743", 0.98 - float(i) * 0.05))
		Art.polyline(canvas, Art.ellipse_poly(o + Vector2(0, 27 - i * 6.0) * s, w * s, (11.0 - i * 2.0) * s), Color("#a7b5a8", 0.28 + float(i) * 0.03), 1.1 * s, true)
	Art.ellipse(canvas, o + Vector2(0, 21) * s, 24.0 * s, 7.0 * s, Color("#1b3237", 0.94))
	Art.ellipse(canvas, o + Vector2(0, 19) * s, 19.0 * s, 4.8 * s, Color(C_MAGIC2, 0.18))
	# 后方月牙拱环
	Art.arc(canvas, o + Vector2(0, -20) * s, 45.0 * s, -2.65, -0.45, Color("#a9b6ac", 0.85), 3.6 * s)
	Art.arc(canvas, o + Vector2(0, -20) * s, 45.0 * s, -2.45, -0.65, Color(C_MAGIC2, 0.30), 1.3 * s)
	Art.arc(canvas, o + Vector2(0, -20) * s, 39.0 * s, -2.4, -0.7, Color("#c8cfb9", 0.22), 1.2 * s)
	# 左右晶石塔
	for sx in [-1.0, 1.0]:
		var tower := [o + Vector2(sx * 18, 22) * s, o + Vector2(sx * 14, -21) * s, o + Vector2(sx * 7, -37) * s, o + Vector2(sx * 2, -26) * s, o + Vector2(sx * 4, 15) * s]
		Art.poly(canvas, tower, Color("#4a5a54", 0.97))
		Art.polyline(canvas, tower, Color("#b4c3b2", 0.36), 1.2 * s, true)
		Art.line(canvas, o + Vector2(sx * 14, -21) * s, o + Vector2(sx * 7, -37) * s, Color(C_MAGIC2, 0.35), 1.3 * s)
		Art.circle(canvas, o + Vector2(sx * 8.5, -36.0) * s, 3.0 * s, Color(C_MAGIC2, 0.55))
		Art.circle(canvas, o + Vector2(sx * 8.5, -36.0) * s, 1.3 * s, Color("#f0e5ff", 0.84))
		Art.line(canvas, o + Vector2(sx * 14, -15) * s, o + Vector2(sx * 18, 11) * s, Color(C_GLOW, 0.22), 1.0 * s)
		for i in 2:
			Art.rrect(canvas, o + Vector2(sx * 17, -4 + i * 8.0) * s, 4.0 * s, 5.0 * s, 1.0 * s, Color(C_MAGIC2, 0.2), Color("#c7b688", 0.28), 0.6 * s)
	# 中央浮空圣所与水晶
	Art.poly(canvas, [o + Vector2(-13, 18) * s, o + Vector2(-10, -13) * s, o + Vector2(-5, -27) * s, o + Vector2(5, -27) * s, o + Vector2(10, -13) * s, o + Vector2(13, 18) * s], Color("#4d6059", 0.98))
	Art.polyline(canvas, [o + Vector2(-13, 18) * s, o + Vector2(-10, -13) * s, o + Vector2(-5, -27) * s, o + Vector2(5, -27) * s, o + Vector2(10, -13) * s, o + Vector2(13, 18) * s], Color("#c0c9b7", 0.4), 1.4 * s, true)
	Art.poly(canvas, [o + Vector2(-7, -26) * s, o + Vector2(0, -40) * s, o + Vector2(7, -26) * s], Color("#7d9291", 0.82))
	Art.poly(canvas, [o + Vector2(0, -58) * s, o + Vector2(8, -40) * s, o + Vector2(4, -23) * s, o + Vector2(-4, -23) * s, o + Vector2(-8, -40) * s], Color(C_MAGIC2, 0.75))
	Art.poly(canvas, [o + Vector2(0, -58) * s, o + Vector2(8, -40) * s, o + Vector2(1, -34) * s, o + Vector2(-3, -41) * s], Color("#eedfff", 0.7))
	Art.circle(canvas, o + Vector2(0, -38) * s, 13.0 * s + sin(time * 2.4) * 0.7, Color(C_MAGIC2, 0.16 + pulse * 0.06))
	Art.ring(canvas, o + Vector2(0, -38) * s, 19.0 * s, Color(C_MAGIC2, 0.22), 1.2 * s)
	for i in 3:
		var t := fposmod(time * 0.2 + float(i) * 0.31, 1.0)
		Art.circle(canvas, o + Vector2(sin(t * 5.0 + i) * 27.0, -38.0 - t * 20.0 + 10.0) * s, 1.4 * s, Color("#e2d6ff", 0.32 * (1.0 - t)))
	# 星纹门与藤蔓
	Art.arc(canvas, o + Vector2(0, 7) * s, 8.0 * s, PI, TAU, Color(C_MAGIC2, 0.52), 1.4 * s)
	Art.circle(canvas, o + Vector2(0, 7) * s, 3.0 * s, Color("#b9925a", 0.55))
	Art.line(canvas, o + Vector2(0, 7) * s, o + Vector2(0, -2) * s, Color(C_GLOW, 0.4), 1.1 * s)
	for i in 4:
		Art.line(canvas, o + Vector2(-27 + i * 17.0, 26) * s, o + Vector2(-23 + i * 16.0, 11) * s, Color(C_MOSS, 0.55), 1.4 * s)
		Art.circle(canvas, o + Vector2(-22 + i * 15.0, 10.0) * s, 1.2 * s, Color(C_MAGIC, 0.36))
	_unit_rim(canvas, [o + Vector2(-18, 12) * s, o + Vector2(-10, -29) * s, o + Vector2(0, -57) * s], Color(0.86, 0.74, 0.95, 0.32), 1.2, s, 2.0)

static func _draw_float_bridge(canvas: CanvasItem, center: Vector2, p: Dictionary, rng: RandomNumberGenerator) -> void:
	# 水面波纹与浮桥桥面
	var water := (p.water_hi as Color).lightened(0.06)
	for i in 4:
		var wp := center + Vector2(rng.randf_range(-34, 34), rng.randf_range(-20, 30))
		Art.line(canvas, wp, wp + Vector2(rng.randf_range(10, 24), rng.randf_range(-2, 3)), Color(0.64, 0.84, 0.82, 0.24), 1.1)
	var deck := [center + Vector2(-52, -14), center + Vector2(-38, -22), center + Vector2(48, -16), center + Vector2(53, 2), center + Vector2(38, 16), center + Vector2(-42, 12)]
	Art.poly(canvas, deck, Color("#6f5d43", 0.98))
	Art.polyline(canvas, deck, Color("#c9b487", 0.7), 1.8, true)
	# 木板横梁与金属铆钉
	for i in 7:
		var t := float(i) / 6.0
		var x := -43.0 + t * 84.0
		Art.line(canvas, center + Vector2(x, -17 - t * 3.0), center + Vector2(x + 1.0, 10 + t * 1.5), Color("#3b2d21", 0.55), 1.5)
		Art.circle(canvas, center + Vector2(x, -15 - t * 2.0), 1.0, Color(C_BRASS_HI, 0.55))
	for i in 3:
		Art.line(canvas, center + Vector2(-37.0 + float(i) * 30.0, -17) + Vector2(0, 0), center + Vector2(-37.0 + float(i) * 30.0, 13), Color("#4e3d2c", 0.6), 2.2)
	# 两侧浮筒、绳索与护栏
	for sx in [-1.0, 1.0]:
		for i in 3:
			var fpos := center + Vector2(-30.0 + float(i) * 30.0, 19.0 + sx * 3.0)
			Art.ellipse(canvas, fpos, 12.0, 6.2, Color("#4c5048", 0.96), sx * 0.16)
			Art.ellipse(canvas, fpos + Vector2(-2, -1.2), 7.0, 2.8, Color("#a19a7d", 0.35), sx * 0.16)
			Art.line(canvas, fpos + Vector2(-7, 0), fpos + Vector2(7, 0), Color("#c2ae82", 0.35), 1.0)
		Art.polyline(canvas, [center + Vector2(-44, -17) * 1.0, center + Vector2(0, -23), center + Vector2(46, -17)], Color("#b9a67d", 0.5), 1.4)
		Art.polyline(canvas, [center + Vector2(-44, -17), center + Vector2(-40, -29), center + Vector2(-30, -18)], Color(C_BRASS, 0.5), 1.2)
		Art.polyline(canvas, [center + Vector2(46, -17), center + Vector2(42, -29), center + Vector2(32, -18)], Color(C_BRASS, 0.5), 1.2)
	Art.polyline(canvas, [center + Vector2(-38, -22), center + Vector2(-20, -18), center + Vector2(0, -19), center + Vector2(22, -17), center + Vector2(48, -16)], Color("#c5b48a", 0.42), 2.0)
	Art.line(canvas, center + Vector2(-15, -8), center + Vector2(18, -8), Color("#e3d29e", 0.35), 1.2)
	Art.circle(canvas, center + Vector2(49, -10), 2.2, Color(C_GLOW, 0.42 + 0.18 * sin(center.x * 0.02)))
	# 桥头旗
	Art.line(canvas, center + Vector2(-45, -16), center + Vector2(-45, -38), Color("#3a3027", 0.95), 1.5)
	Art.poly(canvas, [center + Vector2(-45, -37), center + Vector2(-28, -32), center + Vector2(-45, -27)], Color("#7a9b8e", 0.85))

static func _e_astral_colossus(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 星穹巨像：月辉与星界晶石驱动的战争构装体
	for sx in [-1.0, 1.0]:
		var hip := o + Vector2(sx * 12.0, -1.0) * s
		var knee := o + Vector2(sx * 17.0, 13.0) * s
		var foot := o + Vector2(sx * 21.0, 30.0) * s
		Art.line(canvas, hip, knee, Color("#2e3e3c", 0.98), 11.0 * s)
		Art.line(canvas, hip, knee, Color("#71877e", 0.95), 7.4 * s)
		Art.line(canvas, knee, foot, Color("#293a37", 0.98), 9.0 * s)
		Art.line(canvas, knee, foot, Color("#647a72", 0.95), 5.8 * s)
		Art.circle(canvas, knee, 6.6 * s, Color("#3b514c", 0.98))
		Art.circle(canvas, knee, 2.8 * s, Color(C_MAGIC2, 0.55))
		Art.rrect(canvas, foot + Vector2(sx * 3.5, 2.0) * s, 23.0 * s, 8.0 * s, 2.0 * s, Color("#2c3e3a", 0.98), Color("#a1b7a8", 0.35), 1.0 * s)
	# 背后月轮
	var halo_c := o + Vector2(0, -18) * s
	Art.arc(canvas, halo_c, 39.0 * s, -2.55, -0.59, Color(C_SILVER, 0.35), 2.6 * s)
	Art.arc(canvas, halo_c, 44.0 * s, -2.35, -0.8, Color(C_MAGIC2, 0.22), 1.4 * s)
	# 躯干与星界核心
	var torso := [o + Vector2(-22, -24) * s, o + Vector2(-12, -35) * s, o + Vector2(12, -35) * s, o + Vector2(23, -24) * s, o + Vector2(18, -3) * s, o + Vector2(7, 5) * s, o + Vector2(-8, 5) * s, o + Vector2(-20, -3) * s]
	Art.poly(canvas, torso, Color("#41534f", 0.99))
	_armor_grad(canvas, torso, Color(0.75, 0.84, 0.83, 0.25), Color(0.02, 0.04, 0.045, 0.45))
	Art.polyline(canvas, torso, Color(0.025, 0.04, 0.04, 0.95), 1.6 * s, true)
	Art.poly(canvas, [o + Vector2(-18, -26) * s, o + Vector2(-6, -33) * s, o + Vector2(-2, -6) * s, o + Vector2(-16, -5) * s], Color(C_SILVER_HI, 0.18))
	# 胸口的星界晶核
	Art.poly(canvas, [o + Vector2(0, -29) * s, o + Vector2(9, -19) * s, o + Vector2(4, -7) * s, o + Vector2(-4, -7) * s, o + Vector2(-9, -19) * s], Color("#b78fd9", 0.88))
	Art.poly(canvas, [o + Vector2(0, -29) * s, o + Vector2(9, -19) * s, o + Vector2(2, -15) * s, o + Vector2(-3, -19) * s], Color("#e5cdf7", 0.75))
	Art.circle(canvas, o + Vector2(0, -18) * s, 6.0 * s + sin(time * 2.2) * 0.6, Color(C_MAGIC2, 0.28))
	Art.line(canvas, o + Vector2(-14, -4) * s, o + Vector2(14, -4) * s, Color("#b8a88d", 0.45), 1.5 * s)
	Art.circle(canvas, o + Vector2(0, -3) * s, 2.1 * s, Color("#dcc184", 0.65))
	# 肩部星晶与双炮臂
	for sx in [-1.0, 1.0]:
		Art.poly(canvas, [o + Vector2(sx * 15, -34) * s, o + Vector2(sx * 31, -33) * s, o + Vector2(sx * 36, -19) * s, o + Vector2(sx * 25, -10) * s, o + Vector2(sx * 13, -16) * s], Color("#4d6460", 0.98))
		Art.polyline(canvas, [o + Vector2(sx * 15, -34) * s, o + Vector2(sx * 31, -33) * s, o + Vector2(sx * 36, -19) * s], Color(C_SILVER_HI, 0.35), 1.2 * s, true)
		Art.poly(canvas, [o + Vector2(sx * 27, -25) * s, o + Vector2(sx * 36, -37) * s, o + Vector2(sx * 41, -21) * s, o + Vector2(sx * 32, -13) * s], Color(C_MAGIC2, 0.40))
		Art.line(canvas, o + Vector2(sx * 30, -32) * s, o + Vector2(sx * 38, -43) * s, Color("#d8c2a1", 0.48), 1.2 * s)
		Art.line(canvas, o + Vector2(sx * 33, -23) * s, o + Vector2(sx * 48, -8) * s, Color("#263635", 0.98), 7.6 * s)
		Art.line(canvas, o + Vector2(sx * 33, -23) * s, o + Vector2(sx * 48, -8) * s, Color("#6f8c83", 0.95), 4.8 * s)
		Art.circle(canvas, o + Vector2(sx * 49, -7) * s, 3.6 * s, Color(C_MAGIC2, 0.42 + 0.12 * sin(time * 2.0 + sx)))
		Art.circle(canvas, o + Vector2(sx * 49, -7) * s, 1.4 * s, Color("#e8e1ff", 0.82))
	# 头部：月牙冠与星界面甲
	Art.rrect(canvas, o + Vector2(0, -46) * s, 14.0 * s, 11.0 * s, 2.5 * s, Color("#506660", 0.98), Color(0.025, 0.04, 0.04, 0.95), 1.1 * s)
	Art.rrect(canvas, o + Vector2(0, -46) * s, 9.0 * s, 2.6 * s, 1.0 * s, Color(C_MAGIC2, 0.7 + 0.15 * sin(time * 3.0)))
	Art.arc(canvas, o + Vector2(0, -49) * s, 9.0 * s, PI + 0.2, TAU - 0.2, Color(C_SILVER_HI, 0.72), 1.8 * s)
	Art.poly(canvas, [o + Vector2(0, -58) * s, o + Vector2(4, -51) * s, o + Vector2(0, -44) * s, o + Vector2(-4, -51) * s], Color(C_MAGIC2, 0.56))
	for i in 4:
		var a := time * 0.25 + float(i) * 1.57
		var fp := o + Vector2(cos(a) * 33.0, -26.0 + sin(a) * 12.0) * s
		Art.poly(canvas, Art.diamond(fp, 2.4 * s, 5.0 * s), Color(C_MAGIC2, 0.5))
	_unit_rim(canvas, [o + Vector2(-22, -24) * s, o + Vector2(-11, -37) * s, o + Vector2(13, -37) * s], Color(0.8, 0.77, 1.0, 0.34), 1.3, s, 2.2)
	_unit_rim(canvas, [o + Vector2(-38, 4) * s, o + Vector2(-28, 23) * s], Color(1.0, 0.82, 0.55, 0.22), 1.0, s, 2.0)

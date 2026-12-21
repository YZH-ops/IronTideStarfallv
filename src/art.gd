class_name Art
extends RefCounted
## 程序化美术：地形、资源点、图标、阵营徽记与通用绘制工具。

# ---------------------------------------------------------------------------
# 基础绘制工具
# ---------------------------------------------------------------------------

static func poly(canvas: CanvasItem, pts: Array, color: Color) -> void:
	if pts.size() < 3:
		return
	canvas.draw_colored_polygon(PackedVector2Array(pts), color)

static func poly_gradient(canvas: CanvasItem, pts: Array, colors: Array) -> void:
	if pts.size() < 3:
		return
	canvas.draw_polygon(PackedVector2Array(pts), PackedColorArray(colors))

static func line(canvas: CanvasItem, a: Vector2, b: Vector2, color: Color, width: float = 2.0) -> void:
	canvas.draw_line(a, b, color, width, true)

static func polyline(canvas: CanvasItem, pts: Array, color: Color, width: float = 2.0, closed: bool = false) -> void:
	var arr := PackedVector2Array()
	for p in pts:
		arr.append(p)
	if closed and arr.size() > 2:
		arr.append(arr[0])
	canvas.draw_polyline(arr, color, width, true)

static func circle(canvas: CanvasItem, center: Vector2, radius: float, color: Color) -> void:
	canvas.draw_circle(center, radius, color)

static func ring(canvas: CanvasItem, center: Vector2, radius: float, color: Color, width: float = 2.0) -> void:
	canvas.draw_arc(center, radius, 0.0, TAU, 40, color, width, true)

static func arc(canvas: CanvasItem, center: Vector2, radius: float, a0: float, a1: float, color: Color, width: float = 2.0) -> void:
	canvas.draw_arc(center, radius, a0, a1, 24, color, width, true)

static func ellipse_poly(center: Vector2, rx: float, ry: float, rot: float = 0.0, segments: int = 20) -> Array:
	var pts: Array = []
	for i in segments:
		var a := TAU * float(i) / float(segments)
		var p := Vector2(cos(a) * rx, sin(a) * ry)
		if rot != 0.0:
			p = p.rotated(rot)
		pts.append(center + p)
	return pts

static func ellipse(canvas: CanvasItem, center: Vector2, rx: float, ry: float, color: Color, rot: float = 0.0) -> void:
	poly(canvas, ellipse_poly(center, rx, ry, rot), color)

static func diamond(center: Vector2, rx: float, ry: float) -> Array:
	return [center + Vector2(0, -ry), center + Vector2(rx, 0), center + Vector2(0, ry), center + Vector2(-rx, 0)]

static func star(center: Vector2, outer: float, inner: float, count: int = 4, rot: float = 0.0) -> Array:
	var pts: Array = []
	for i in count * 2:
		var r := outer if i % 2 == 0 else inner
		var a := rot + TAU * float(i) / float(count * 2) - PI * 0.5
		pts.append(center + Vector2(cos(a), sin(a)) * r)
	return pts

static func rr_points(center: Vector2, w: float, h: float, r: float, steps: int = 3) -> Array:
	var hw := w * 0.5
	var hh := h * 0.5
	r = min(r, min(hw, hh))
	var pts: Array = []
	var corners := [
		[Vector2(hw - r, -hh + r), -PI * 0.5],
		[Vector2(hw - r, hh - r), 0.0],
		[Vector2(-hw + r, hh - r), PI * 0.5],
		[Vector2(-hw + r, -hh + r), PI]
	]
	for c in corners:
		var cc: Vector2 = center + c[0]
		for i in range(steps + 1):
			var a: float = float(c[1]) + PI * 0.5 * float(i) / float(steps)
			pts.append(cc + Vector2(cos(a), sin(a)) * r)
	return pts

static func rrect(canvas: CanvasItem, center: Vector2, w: float, h: float, r: float, color: Color, border: Color = Color(0, 0, 0, 0), border_w: float = 0.0) -> void:
	var pts := rr_points(center, w, h, r)
	poly(canvas, pts, color)
	if border_w > 0.0 and border.a > 0.0:
		polyline(canvas, pts, border, border_w, true)

static func bezier_pts(p0: Vector2, p1: Vector2, p2: Vector2, steps: int = 12) -> Array:
	var pts: Array = []
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		pts.append(p0.lerp(p1, t).lerp(p1.lerp(p2, t), t))
	return pts

static func gear(canvas: CanvasItem, center: Vector2, r: float, color: Color, teeth: int = 8, hole_color: Color = Color(0, 0, 0, 0), rot: float = 0.0, tooth_len: float = 0.28) -> void:
	for i in teeth:
		var a := rot + TAU * float(i) / float(teeth)
		var d := Vector2(cos(a), sin(a))
		canvas.draw_line(center + d * r * (1.0 - tooth_len * 0.5), center + d * r * (1.0 + tooth_len), color, max(2.0, r * 0.34), true)
	canvas.draw_circle(center, r, color)
	if hole_color.a > 0.0:
		canvas.draw_circle(center, r * 0.54, hole_color)
		canvas.draw_circle(center, r * 0.18, color)

static func shield_shape(center: Vector2, w: float, h: float) -> Array:
	return [
		center + Vector2(-w * 0.5, -h * 0.42), center + Vector2(0, -h * 0.56),
		center + Vector2(w * 0.5, -h * 0.42), center + Vector2(w * 0.5, h * 0.1),
		center + Vector2(w * 0.28, h * 0.42), center + Vector2(0, h * 0.56),
		center + Vector2(-w * 0.28, h * 0.42), center + Vector2(-w * 0.5, h * 0.1)
	]

static func hex_points(center: Vector2, radius: float) -> Array:
	var pts: Array = []
	for i in 6:
		var a := deg_to_rad(60.0 * float(i) - 90.0)
		pts.append(center + Vector2(cos(a), sin(a)) * radius)
	return pts

static func draw_hex_fill(canvas: CanvasItem, center: Vector2, radius: float, top: Color, bottom: Color) -> void:
	var pts := hex_points(center, radius)
	var cols := PackedColorArray()
	for i in pts.size():
		var y := (pts[i] as Vector2).y - center.y
		var t := clampf((y / radius + 1.0) * 0.5, 0.0, 1.0)
		cols.append(top.lerp(bottom, t))
	canvas.draw_polygon(PackedVector2Array(pts), cols)

static func draw_hex_outline(canvas: CanvasItem, center: Vector2, radius: float, color: Color, width: float = 1.5) -> void:
	polyline(canvas, hex_points(center, radius), color, width, true)

static func draw_hex_glow(canvas: CanvasItem, center: Vector2, radius: float, color: Color, fill_alpha: float = 0.22, line_width: float = 2.0) -> void:
	var fill := Color(color.r, color.g, color.b, fill_alpha)
	poly(canvas, hex_points(center, radius - 2.0), fill)
	draw_hex_outline(canvas, center, radius - 2.0, color, line_width)

static func text_width(font: Font, text: String, size: int) -> float:
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x

# ---------------------------------------------------------------------------
# 生物群系配色
# ---------------------------------------------------------------------------

static func palette(biome: String) -> Dictionary:
	match biome:
		"valley":
			return {
				"ground": Color("#46442f"), "ground_hi": Color("#5a563a"), "ground_lo": Color("#343223"),
				"grass": Color("#9b925e"), "grass_alt": Color("#c1a15c"), "forest_ground": Color("#2b382a"),
				"leaf": Color("#536b3c"), "leaf_hi": Color("#b07a3f"), "leaf_lo": Color("#30452d"),
				"trunk": Color("#4c3422"), "hill": Color("#5c5138"), "hill_hi": Color("#8c7a52"), "hill_lo": Color("#39311f"),
				"water": Color("#214a58"), "water_hi": Color("#55939a"), "water_lo": Color("#122e39"),
				"shallow": Color("#3f7878"), "bridge": Color("#80623c"), "bridge_lo": Color("#4f3a24"),
				"rock": Color("#4b4e51"), "rock_hi": Color("#767b7c"), "rock_lo": Color("#2c2f31"),
				"snow": Color("#d0d1c5"), "accent": Color("#e1b56b"), "edge": Color("#191b12")
			}
		"ruins":
			return {
				"ground": Color("#27313e"), "ground_hi": Color("#344252"), "ground_lo": Color("#1b242e"),
				"grass": Color("#638083"), "grass_alt": Color("#8e9a7c"), "forest_ground": Color("#1d3135"),
				"leaf": Color("#27554e"), "leaf_hi": Color("#4b8377"), "leaf_lo": Color("#163a36"),
				"trunk": Color("#3d322e"), "hill": Color("#403d52"), "hill_hi": Color("#6d6887"), "hill_lo": Color("#28273b"),
				"water": Color("#152f49"), "water_hi": Color("#427696"), "water_lo": Color("#0b1d2f"),
				"shallow": Color("#356a80"), "bridge": Color("#776552"), "bridge_lo": Color("#473c31"),
				"rock": Color("#3b4556"), "rock_hi": Color("#637085"), "rock_lo": Color("#222b39"),
				"snow": Color("#bcc8d8"), "accent": Color("#d9bd7a"), "edge": Color("#0c1219")
			}
		_:
			return {
				"ground": Color("#294333"), "ground_hi": Color("#36563f"), "ground_lo": Color("#1e3327"),
				"grass": Color("#739b64"), "grass_alt": Color("#a4af62"), "forest_ground": Color("#1d3529"),
				"leaf": Color("#2f5d44"), "leaf_hi": Color("#4d8059"), "leaf_lo": Color("#193b2c"),
				"trunk": Color("#493221"), "hill": Color("#4c4935"), "hill_hi": Color("#7a734f"), "hill_lo": Color("#2f3023"),
				"water": Color("#163c4a"), "water_hi": Color("#4a858f"), "water_lo": Color("#0b2733"),
				"shallow": Color("#336b6d"), "bridge": Color("#7c5f3c"), "bridge_lo": Color("#4e3923"),
				"rock": Color("#484f57"), "rock_hi": Color("#707a80"), "rock_lo": Color("#2a3036"),
				"snow": Color("#c9d2cf"), "accent": Color("#d8b86a"), "edge": Color("#0e1c16")
			}

# ---------------------------------------------------------------------------
# 地形
# ---------------------------------------------------------------------------

static func draw_terrain_tile(canvas: CanvasItem, center: Vector2, terrain: String, biome: String, rng: RandomNumberGenerator, col: int, row: int) -> void:
	var p := palette(biome)
	var radius := 59.0
	var base_top: Color = p.ground_hi
	var base_bottom: Color = p.ground_lo
	var detail := terrain
	if detail == "forest":
		base_top = (p.forest_ground as Color).lightened(0.06)
		base_bottom = (p.forest_ground as Color).darkened(0.1)
	elif detail == "hill":
		base_top = p.hill_hi
		base_bottom = p.hill_lo
	elif detail == "water":
		base_top = p.water_hi
		base_bottom = p.water_lo
	elif detail == "shallow":
		base_top = (p.shallow as Color).lightened(0.1)
		base_bottom = (p.water_lo as Color).lightened(0.08)
	elif detail == "mountain":
		base_top = p.rock_hi
		base_bottom = p.rock_lo
	# 细微的棋盘色差
	var noise := float((col * 13 + row * 7) % 5) / 5.0
	base_top = base_top.lightened(noise * 0.035)
	base_bottom = base_bottom.darkened(noise * 0.03)
	draw_hex_fill(canvas, center, radius, base_top, base_bottom)
	match detail:
		"plain":
			_draw_plain_detail(canvas, center, p, biome, rng)
		"forest":
			_draw_forest_tile(canvas, center, p, biome, rng)
		"hill":
			_draw_hill_tile(canvas, center, p, rng)
		"water":
			_draw_water_tile(canvas, center, p, rng)
		"shallow":
			_draw_bridge_tile(canvas, center, p, rng)
		"mountain":
			_draw_mountain_tile(canvas, center, p, rng)
	draw_hex_outline(canvas, center, radius, Color(p.edge, 0.55), 1.6)

static func _grass_tuft(canvas: CanvasItem, pos: Vector2, color: Color, scale: float = 1.0) -> void:
	line(canvas, pos, pos + Vector2(-3.0, -7.0) * scale, color, 1.3)
	line(canvas, pos, pos + Vector2(0.0, -9.0) * scale, color, 1.3)
	line(canvas, pos, pos + Vector2(3.5, -6.0) * scale, color, 1.3)

static func _draw_plain_detail(canvas: CanvasItem, center: Vector2, p: Dictionary, biome: String, rng: RandomNumberGenerator) -> void:
	var grass: Color = p.grass
	var alt: Color = p.grass_alt
	# 柔软地被色斑
	if rng.randf() < 0.5:
		ellipse(canvas, center + Vector2(rng.randf_range(-20, 20), rng.randf_range(-16, 22)), rng.randf_range(14, 28), rng.randf_range(5, 10), Color(grass, 0.07), rng.randf_range(-0.5, 0.5))
	var count := rng.randi_range(3, 5)
	for i in count:
		var pos := center + Vector2(rng.randf_range(-30, 30), rng.randf_range(-16, 28))
		_grass_tuft(canvas, pos, Color(grass, 0.85) if i % 2 == 0 else Color(alt, 0.8), rng.randf_range(0.75, 1.15))
	if rng.randf() < 0.35:
		var fp := center + Vector2(rng.randf_range(-26, 26), rng.randf_range(-8, 26))
		circle(canvas, fp, 2.2, Color(alt, 0.95))
		circle(canvas, fp + Vector2(5, 2), 1.8, Color(alt.lightened(0.25), 0.9))
	if biome == "ruins":
		# 残破石板与符文刻痕
		if rng.randf() < 0.6:
			var c := center + Vector2(rng.randf_range(-18, 18), rng.randf_range(-10, 20))
			var ang := rng.randf_range(-0.6, 0.6)
			var rect := [c + Vector2(-13, -5).rotated(ang), c + Vector2(12, -6).rotated(ang), c + Vector2(14, 5).rotated(ang), c + Vector2(-11, 6).rotated(ang)]
			poly(canvas, rect, Color("#33404b"))
			polyline(canvas, rect, Color("#1a232c"), 1.2, true)
			line(canvas, c + Vector2(-6, 0).rotated(ang), c + Vector2(4, 1).rotated(ang), Color(p.accent, 0.6), 1.4)
		if rng.randf() < 0.35:
			var rc := center + Vector2(rng.randf_range(-22, 22), rng.randf_range(-4, 22))
			ring(canvas, rc, 8.0, Color(p.accent, 0.18), 1.4)
			line(canvas, rc + Vector2(-4, 0), rc + Vector2(4, 0), Color(p.accent, 0.28), 1.2)
			line(canvas, rc + Vector2(0, -4), rc + Vector2(0, 4), Color(p.accent, 0.28), 1.2)
	elif biome == "valley":
		# 秋日草穗
		for i in 3:
			var pos2 := center + Vector2(rng.randf_range(-28, 28), rng.randf_range(-12, 24))
			ellipse(canvas, pos2 + Vector2(0, -5), 1.8, 6.0, Color(alt, 0.8))
	elif biome == "forest":
		if rng.randf() < 0.3:
			var sh := center + Vector2(rng.randf_range(-24, 24), rng.randf_range(-6, 24))
			ellipse(canvas, sh, 10, 4, Color(0.04, 0.09, 0.06, 0.35))

static func _draw_forest_tile(canvas: CanvasItem, center: Vector2, p: Dictionary, biome: String, rng: RandomNumberGenerator) -> void:
	# 林下暗影
	ellipse(canvas, center + Vector2(0, 16), 38, 15, Color(0.02, 0.06, 0.04, 0.32))
	var count := 4
	var positions := [Vector2(-17, -6), Vector2(14, -14), Vector2(4, 14), Vector2(-6, 18)]
	for i in range(count):
		var base: Vector2 = center + positions[i] + Vector2(rng.randf_range(-5, 5), rng.randf_range(-5, 5))
		var s := rng.randf_range(0.82, 1.13)
		_draw_tree(canvas, base, s, p, rng, biome)

static func _draw_tree(canvas: CanvasItem, base: Vector2, s: float, p: Dictionary, rng: RandomNumberGenerator, biome: String) -> void:
	ellipse(canvas, base + Vector2(3, 10) * s, 13 * s, 5 * s, Color(0, 0, 0, 0.24))
	line(canvas, base + Vector2(0, 10) * s, base + Vector2(0, -7) * s, p.trunk, 4.2 * s)
	var leaves := [p.leaf, p.leaf_hi, p.leaf_lo]
	var pine := rng.randf() < 0.42
	if pine:
		for layer in 3:
			var w := (23.0 - float(layer) * 5.0) * s
			var y := base.y + (4.0 - float(layer) * 9.0) * s
			var col: Color = leaves[(layer + rng.randi_range(0, 2)) % 3]
			var pts := [Vector2(base.x, y - 18.0 * s), Vector2(base.x + w, y), Vector2(base.x - w, y)]
			poly(canvas, pts, col)
			line(canvas, Vector2(base.x, y - 17.0 * s), Vector2(base.x + w * 0.75, y - 1.0 * s), Color(p.leaf_hi, 0.35), 1.2)
	else:
		var col1: Color = leaves[1] if rng.randf() < 0.38 else leaves[0]
		var col2: Color = leaves[0] if col1 == leaves[1] else leaves[1]
		circle(canvas, base + Vector2(-7, -10) * s, 12.0 * s, col2.darkened(0.12))
		circle(canvas, base + Vector2(8, -12) * s, 13.0 * s, col1.darkened(0.06))
		circle(canvas, base + Vector2(0, -22) * s, 14.0 * s, col1)
		circle(canvas, base + Vector2(-7, -27) * s, 5.0 * s, Color(p.leaf_hi, 0.42))
		if biome == "valley":
			circle(canvas, base + Vector2(9, -18) * s, 6.0 * s, Color(p.leaf_hi, 0.5))

static func _draw_hill_tile(canvas: CanvasItem, center: Vector2, p: Dictionary, rng: RandomNumberGenerator) -> void:
	ellipse(canvas, center + Vector2(0, 15), 38, 16, Color(0.05, 0.06, 0.04, 0.2))
	# 山脊等高线
	for i in 3:
		var y := center.y - 12.0 + float(i) * 12.0
		var pts: Array = []
		for j in 9:
			var x := center.x - 35.0 + float(j) * 8.75
			pts.append(Vector2(x, y + sin(float(j) * 0.9 + float(i) * 1.3) * 3.2))
		polyline(canvas, pts, Color(p.hill_hi if i == 0 else p.hill_lo, 0.7), 2.6 if i == 0 else 2.0)
	# 岩块
	var rock_c := center + Vector2(rng.randf_range(-18, 18), rng.randf_range(4, 22))
	var rp := [rock_c + Vector2(-11, 6), rock_c + Vector2(-5, -7), rock_c + Vector2(4, -9), rock_c + Vector2(12, 5), rock_c + Vector2(4, 9), rock_c + Vector2(-5, 8)]
	poly(canvas, rp, p.rock)
	poly(canvas, [rock_c + Vector2(-5, -7), rock_c + Vector2(4, -9), rock_c + Vector2(3, 0), rock_c + Vector2(-4, 1)], p.rock_hi)
	_grass_tuft(canvas, center + Vector2(rng.randf_range(-28, 28), rng.randf_range(-18, 10)), Color(p.grass, 0.8), 0.9)
	_grass_tuft(canvas, center + Vector2(rng.randf_range(-26, 26), rng.randf_range(10, 30)), Color(p.grass_alt, 0.75), 0.8)

static func _draw_water_tile(canvas: CanvasItem, center: Vector2, p: Dictionary, rng: RandomNumberGenerator) -> void:
	# 深水暗纹
	ellipse(canvas, center + Vector2(0, 14), 34, 14, Color(p.water_lo, 0.45))
	for i in 3:
		var y := center.y - 22.0 + float(i) * 20.0
		var pts: Array = []
		var phase := rng.randf_range(0.0, TAU)
		for j in 7:
			var x := center.x - 33.0 + float(j) * 11.0
			pts.append(Vector2(x, y + sin(float(j) * 1.3 + phase) * 2.8))
		polyline(canvas, pts, Color(p.water_hi, 0.36 + 0.12 * (i % 2)), 1.8)
	for i in 2:
		var gp := center + Vector2(rng.randf_range(-24, 24), rng.randf_range(-18, 24))
		line(canvas, gp, gp + Vector2(7, 0), Color(p.water_hi, 0.55), 1.5)
		line(canvas, gp + Vector2(10, -2), gp + Vector2(15, -2), Color(p.water_hi, 0.32), 1.2)

static func _draw_bridge_tile(canvas: CanvasItem, center: Vector2, p: Dictionary, rng: RandomNumberGenerator) -> void:
	# 浅水波纹
	for i in 2:
		var y := center.y - 24.0 + float(i) * 42.0
		var pts: Array = []
		for j in 7:
			var x := center.x - 32.0 + float(j) * 10.7
			pts.append(Vector2(x, y + sin(float(j) * 1.2 + float(i)) * 2.5))
		polyline(canvas, pts, Color(p.water_hi, 0.4), 1.7)
	# 木桥：横向铺设
	var top := center.y - 16.0
	var bottom := center.y + 18.0
	var left := center.x - 30.0
	var right := center.x + 30.0
	poly(canvas, [Vector2(left, top + 2), Vector2(right, top - 2), Vector2(right + 2, bottom - 2), Vector2(left + 2, bottom + 2)], Color(p.bridge_lo, 0.95))
	for i in 5:
		var x := left + 2.0 + float(i) * 13.0
		var tilt := 1.4 if i % 2 == 0 else -1.0
		line(canvas, Vector2(x, top + 2 + tilt), Vector2(x + 9, bottom + tilt), Color(p.bridge, 0.98), 10.0)
		line(canvas, Vector2(x, top + 2 + tilt), Vector2(x + 9, bottom + tilt), Color(p.bridge.lightened(0.2), 0.35), 1.4)
	# 横梁
	line(canvas, Vector2(left - 2, top + 2), Vector2(right + 2, top), Color(p.trunk, 1.0), 3.6)
	line(canvas, Vector2(left - 2, bottom), Vector2(right + 2, bottom - 1), Color(p.trunk, 1.0), 3.6)
	# 桥桩
	for x in [left + 1.0, center.x, right - 2.0]:
		circle(canvas, Vector2(x, top + 1), 3.0, Color(p.trunk.lightened(0.1)))
		circle(canvas, Vector2(x, bottom), 3.0, Color(p.trunk.lightened(0.1)))

static func _draw_mountain_tile(canvas: CanvasItem, center: Vector2, p: Dictionary, rng: RandomNumberGenerator) -> void:
	ellipse(canvas, center + Vector2(0, 22), 42, 14, Color(0, 0, 0, 0.3))
	# 后峰
	var back := [center + Vector2(-34, 22), center + Vector2(-14, -22), center + Vector2(12, 6), center + Vector2(28, 22)]
	poly(canvas, back, p.rock_lo)
	# 主峰
	var main := [center + Vector2(-30, 28), center + Vector2(4, -36), center + Vector2(36, 28)]
	poly(canvas, main, p.rock)
	# 受光面
	var lit := [center + Vector2(-30, 28), center + Vector2(4, -36), center + Vector2(9, 16), center + Vector2(2, 30)]
	poly(canvas, lit, p.rock_hi)
	# 阴影面
	var shade := [center + Vector2(4, -36), center + Vector2(36, 28), center + Vector2(2, 30), center + Vector2(9, 16)]
	poly(canvas, shade, p.rock_lo.darkened(0.06))
	# 雪顶
	var snow := [center + Vector2(4, -36), center + Vector2(15, -11), center + Vector2(7, -15), center + Vector2(2, -6), center + Vector2(-6, -14)]
	poly(canvas, snow, p.snow)
	# 岩石裂纹
	line(canvas, center + Vector2(-3, -14), center + Vector2(-9, 9), Color(p.rock_lo, 0.75), 1.7)
	line(canvas, center + Vector2(-9, 9), center + Vector2(-2, 24), Color(p.rock_lo, 0.7), 1.4)
	line(canvas, center + Vector2(13, 2), center + Vector2(24, 22), Color(p.rock_lo, 0.5), 1.4)

# ---------------------------------------------------------------------------
# 图标
# ---------------------------------------------------------------------------

static func draw_icon(canvas: CanvasItem, kind: String, center: Vector2, size: float, color: Color = Color("#d6b36a")) -> void:
	var s := size
	match kind:
		"gear":
			gear(canvas, center, s * 0.42, color, 8, Color(color.r * 0.35, color.g * 0.35, color.b * 0.35, 1.0), 0.0, 0.34)
		"aether":
			var glow := Color("#7fe9dc")
			var pts := [center + Vector2(0, -s * 0.55), center + Vector2(s * 0.42, -s * 0.1), center + Vector2(s * 0.22, s * 0.52), center + Vector2(-s * 0.2, s * 0.52), center + Vector2(-s * 0.42, -s * 0.08)]
			poly(canvas, pts, color)
			poly(canvas, [pts[0], pts[1], center + Vector2(s * 0.05, s * 0.2), center + Vector2(-s * 0.08, s * 0.2)], Color(color.lightened(0.45)))
			poly(canvas, [pts[0], center + Vector2(-s * 0.08, s * 0.2), pts[4]], Color(color.darkened(0.18)))
			line(canvas, center + Vector2(-s * 0.05, -s * 0.35), center + Vector2(-s * 0.05, s * 0.3), Color(glow, 0.65), max(1.0, s * 0.06))
		"helm":
			var hp := [center + Vector2(-s * 0.4, s * 0.5), center + Vector2(-s * 0.44, -s * 0.08), center + Vector2(-s * 0.2, -s * 0.48), center + Vector2(s * 0.2, -s * 0.48), center + Vector2(s * 0.44, -s * 0.08), center + Vector2(s * 0.4, s * 0.5), center + Vector2(s * 0.14, s * 0.34), center + Vector2(s * 0.14, 0), center + Vector2(-s * 0.14, 0), center + Vector2(-s * 0.14, s * 0.34)]
			poly(canvas, hp, color)
			poly(canvas, [center + Vector2(-s * 0.24, -s * 0.2), center + Vector2(0, -s * 0.28), center + Vector2(s * 0.24, -s * 0.2), center + Vector2(s * 0.12, -s * 0.1), center + Vector2(-s * 0.12, -s * 0.1)], Color("#101820"))
		"shield":
			var sh := shield_shape(center, s * 0.85, s)
			poly(canvas, sh, color)
			polyline(canvas, sh, color.lightened(0.35), max(1.0, s * 0.07), true)
			line(canvas, center + Vector2(0, -s * 0.32), center + Vector2(0, s * 0.35), Color(0, 0, 0, 0.35), max(1.2, s * 0.1))
			line(canvas, center + Vector2(-s * 0.2, -s * 0.04), center + Vector2(s * 0.2, -s * 0.04), Color(0, 0, 0, 0.35), max(1.2, s * 0.1))
		"sword":
			line(canvas, center + Vector2(-s * 0.44, s * 0.44), center + Vector2(s * 0.32, -s * 0.32), color, max(2.0, s * 0.16))
			poly(canvas, [center + Vector2(s * 0.28, -s * 0.38), center + Vector2(s * 0.52, -s * 0.58), center + Vector2(s * 0.42, -s * 0.24)], color.lightened(0.3))
			line(canvas, center + Vector2(-s * 0.46, s * 0.12), center + Vector2(-s * 0.12, s * 0.46), color.darkened(0.15), max(2.0, s * 0.13))
			line(canvas, center + Vector2(-s * 0.48, s * 0.48), center + Vector2(-s * 0.3, s * 0.3), color.darkened(0.3), max(2.0, s * 0.18))
		"heart":
			circle(canvas, center + Vector2(-s * 0.2, -s * 0.12), s * 0.27, color)
			circle(canvas, center + Vector2(s * 0.2, -s * 0.12), s * 0.27, color)
			poly(canvas, [center + Vector2(-s * 0.45, s * 0.02), center + Vector2(s * 0.45, s * 0.02), center + Vector2(0, s * 0.5)], color)
		"crate":
			rrect(canvas, center, s * 0.9, s * 0.78, s * 0.08, color)
			polyline(canvas, [center + Vector2(-s * 0.4, -s * 0.34), center + Vector2(s * 0.4, s * 0.34)], color.darkened(0.35), max(1.2, s * 0.08))
			polyline(canvas, [center + Vector2(s * 0.4, -s * 0.34), center + Vector2(-s * 0.4, s * 0.34)], color.darkened(0.35), max(1.2, s * 0.08))
			polyline(canvas, rr_points(center, s * 0.9, s * 0.78, s * 0.08), color.lightened(0.25), max(1.0, s * 0.06), true)
		"star":
			poly(canvas, star(center, s * 0.55, s * 0.22, 4), color)
			circle(canvas, center, s * 0.12, color.lightened(0.5))
		"arrow":
			line(canvas, center + Vector2(-s * 0.45, 0), center + Vector2(s * 0.3, 0), color, max(2.0, s * 0.12))
			poly(canvas, [center + Vector2(s * 0.5, 0), center + Vector2(s * 0.18, -s * 0.22), center + Vector2(s * 0.18, s * 0.22)], color)
		"crown":
			poly(canvas, [center + Vector2(-s * 0.46, s * 0.3), center + Vector2(-s * 0.5, -s * 0.28), center + Vector2(-s * 0.18, s * 0.02), center + Vector2(0, -s * 0.44), center + Vector2(s * 0.18, s * 0.02), center + Vector2(s * 0.5, -s * 0.28), center + Vector2(s * 0.46, s * 0.3)], color)
			line(canvas, center + Vector2(-s * 0.46, s * 0.34), center + Vector2(s * 0.46, s * 0.34), color.darkened(0.25), max(1.5, s * 0.1))
		"clock":
			ring(canvas, center, s * 0.42, color, max(1.5, s * 0.1))
			line(canvas, center, center + Vector2(0, -s * 0.28), color, max(1.5, s * 0.09))
			line(canvas, center, center + Vector2(s * 0.2, s * 0.08), color, max(1.5, s * 0.09))
		_:
			circle(canvas, center, s * 0.35, color)

# ---------------------------------------------------------------------------
# 阵营徽记
# ---------------------------------------------------------------------------

static func draw_emblem(canvas: CanvasItem, center: Vector2, radius: float, faction: int, time: float = 0.0) -> void:
	var r := radius
	if faction == GameData.HUMAN:
		var brass := Color("#d4ac62")
		var dark := Color("#0d171d")
		circle(canvas, center, r * 0.94, Color("#0c151b"))
		ring(canvas, center, r * 0.94, Color("#2e424a"), max(1.5, r * 0.035))
		gear(canvas, center, r * 0.64, brass, 12, dark, time * 0.06, 0.26)
		# 内六边形与星
		var hp := hex_points(center, r * 0.34)
		poly(canvas, hp, Color("#132229"))
		polyline(canvas, hp, Color("#5ad8c4"), max(1.2, r * 0.028), true)
		poly(canvas, star(center, r * 0.23, r * 0.1, 4), Color("#f1d48c"))
		circle(canvas, center, r * 0.055, Color("#fff4d0"))
	else:
		var jade := Color("#8ed8ac")
		var violet := Color("#b7a1ff")
		circle(canvas, center, r * 0.94, Color("#0a1716"))
		ring(canvas, center, r * 0.94, Color("#254543"), max(1.5, r * 0.035))
		# 世界树
		line(canvas, center + Vector2(0, r * 0.62), center + Vector2(0, -r * 0.1), Color("#7a5a3b"), max(2.0, r * 0.1))
		line(canvas, center + Vector2(0, r * 0.1), center + Vector2(-r * 0.36, -r * 0.22), Color("#7a5a3b"), max(1.5, r * 0.065))
		line(canvas, center + Vector2(0, r * 0.0), center + Vector2(r * 0.36, -r * 0.34), Color("#7a5a3b"), max(1.5, r * 0.065))
		line(canvas, center + Vector2(0, r * 0.46), center + Vector2(-r * 0.3, r * 0.66), Color("#7a5a3b"), max(1.5, r * 0.07))
		line(canvas, center + Vector2(0, r * 0.46), center + Vector2(r * 0.3, r * 0.66), Color("#7a5a3b"), max(1.5, r * 0.07))
		var leaf_positions := [Vector2(-0.34, -0.34), Vector2(0.36, -0.42), Vector2(0.0, -0.56), Vector2(-0.48, -0.1), Vector2(0.48, -0.12), Vector2(-0.14, -0.66), Vector2(0.22, -0.7)]
		for i in leaf_positions.size():
			var lp: Vector2 = center + (leaf_positions[i] as Vector2) * r
			circle(canvas, lp, r * (0.19 + 0.03 * (i % 2)), jade if i % 2 == 0 else Color("#4eaa86"))
			circle(canvas, lp + Vector2(-r * 0.05, -r * 0.05), r * 0.045, Color("#d8ffe7"))
		# 月牙
		arc(canvas, center + Vector2(r * 0.28, -r * 0.58), r * 0.27, -0.9, 1.3, violet, max(1.8, r * 0.07))
		circle(canvas, center + Vector2(r * 0.46, -r * 0.72), r * 0.04, Color("#f0e9ff"))
		# 星点
		for sp in [Vector2(-0.62, -0.5), Vector2(0.66, 0.2), Vector2(-0.55, 0.32)]:
			circle(canvas, center + (sp as Vector2) * r, r * 0.025, Color(0.85, 0.95, 1.0, 0.8))

# ---------------------------------------------------------------------------
# 资源点与目标标记
# ---------------------------------------------------------------------------

static func draw_resource_node(canvas: CanvasItem, center: Vector2, kind: String, owner: int, player_faction: int, objective: bool, time: float) -> void:
	var owner_col := Color("#b8b9ab")
	if owner == player_faction:
		owner_col = Ui.C_TEAL
	elif owner != 0:
		owner_col = Ui.C_RED
	var base := center + Vector2(0, 13)
	var pulse := 0.5 + 0.5 * sin(time * 2.4 + center.x * 0.02)
	circle(canvas, base, 30.0, Color(0.02, 0.04, 0.05, 0.45))
	if objective or owner == 0:
		ring(canvas, base, 31.0 + pulse * 2.0, Color(owner_col, 0.18 + 0.12 * pulse), 3.0)
	ring(canvas, base, 27.5, Color(owner_col, 0.85), 3.0)
	ring(canvas, base, 23.5, Color(owner_col, 0.2), 1.2)
	if kind == "scrap":
		# 废料堆：齿轮、箱体与零件
		var brass := Color("#c99f55")
		gear(canvas, center + Vector2(-7, 2), 11.0, brass, 8, Color("#5a4423"), time * 0.08, 0.3)
		rrect(canvas, center + Vector2(10, 7), 17.0, 14.0, 2.5, Color("#8d7b5f"))
		polyline(canvas, rr_points(center + Vector2(10, 7), 17.0, 14.0, 2.5), Color("#3f3425"), 1.4, true)
		line(canvas, center + Vector2(2, 1), center + Vector2(18, 13), Color("#5a4a35"), 1.5)
		line(canvas, center + Vector2(18, 1), center + Vector2(2, 13), Color("#5a4a35"), 1.5)
		gear(canvas, center + Vector2(13, -12), 7.0, Color("#e0be7a"), 7, Color("#6c512b"), -time * 0.05, 0.32)
		circle(canvas, center + Vector2(-17, -10), 4.0, Color("#9aacb2"))
	else:
		# 以太泉：漂浮水晶
		var glow := Color("#76eadf")
		var violet := Color("#b79cff")
		circle(canvas, center + Vector2(0, 0), 20.0, Color(glow, 0.08 + 0.04 * pulse))
		ring(canvas, center + Vector2(0, 2), 18.0 + pulse * 2.0, Color(glow, 0.3), 1.5)
		var bob := sin(time * 1.8 + center.x * 0.01) * 2.0
		var c := center + Vector2(0, -3 + bob)
		poly(canvas, [c + Vector2(0, -22), c + Vector2(12, -2), c + Vector2(5, 16), c + Vector2(-7, 16), c + Vector2(-12, -3)], glow)
		poly(canvas, [c + Vector2(0, -22), c + Vector2(12, -2), c + Vector2(4, 4), c + Vector2(-2, 2)], Color("#d0fff8"))
		poly(canvas, [c + Vector2(0, -22), c + Vector2(-2, 2), c + Vector2(-12, -3)], Color("#3fa5aa"))
		poly(canvas, [center + Vector2(-15, 6), center + Vector2(-8, -2), center + Vector2(-3, 10), center + Vector2(-9, 16)], violet)
		poly(canvas, [center + Vector2(14, 8), center + Vector2(19, 0), center + Vector2(23, 11), center + Vector2(17, 16)], Color("#8d7be0"))
		for i in 3:
			var spark_a := time * 1.6 + float(i) * 2.1 + center.x * 0.02
			var sp := c + Vector2(cos(spark_a) * 22.0, sin(spark_a * 1.3) * 18.0 - 4.0)
			circle(canvas, sp, 1.6, Color(0.86, 0.98, 1.0, 0.7))
	# 归属旗标
	var flag_base := base + Vector2(23, -20)
	line(canvas, flag_base, flag_base + Vector2(0, 14), Color("#d8d2c0"), 1.8)
	poly(canvas, [flag_base + Vector2(0.5, 0), flag_base + Vector2(11, 3.5), flag_base + Vector2(0.5, 8)], owner_col)
	if objective:
		var bob2 := sin(time * 3.0 + center.x * 0.03) * 2.0
		var mc := center + Vector2(0, -48 + bob2)
		poly(canvas, diamond(mc, 8.5, 11.0), Color("#0e1a20"))
		polyline(canvas, diamond(mc, 8.5, 11.0), Color("#f0d18b"), 2.0, true)
		poly(canvas, diamond(mc, 3.5, 5.0), owner_col.lightened(0.2))

static func draw_objective_marker(canvas: CanvasItem, pos: Vector2, color: Color, time: float, major: bool = true) -> void:
	var bob := sin(time * 2.6 + pos.x * 0.03) * 2.5
	var c := pos + Vector2(0, -50.0 + bob)
	var s := 10.0 if major else 7.0
	poly(canvas, diamond(c, s, s * 1.3), Color(0.04, 0.07, 0.09, 0.88))
	polyline(canvas, diamond(c, s, s * 1.3), Color(1.0, 0.9, 0.68, 0.95), 2.0, true)
	poly(canvas, diamond(c, s * 0.42, s * 0.55), color)
	# 指向标
	if major:
		var p0 := c + Vector2(-s - 4.0, 0)
		var p1 := c + Vector2(-s - 13.0, 0)
		line(canvas, p0, p1, Color(color, 0.5), 1.5)
		line(canvas, c + Vector2(s + 4.0, 0), c + Vector2(s + 13.0, 0), Color(color, 0.5), 1.5)

# ---------------------------------------------------------------------------
# 通用场景装饰
# ---------------------------------------------------------------------------

static func draw_vignette(canvas: CanvasItem, size: Vector2, strength: float = 0.5) -> void:
	# 用多层半透明渐变模拟暗角
	canvas.draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.0))
	# 顶/底部暗带
	var steps := 7
	for i in steps:
		var t := float(i) / float(steps)
		var h := size.y * 0.2 * (1.0 - t)
		var a := strength * 0.18 * (1.0 - t)
		canvas.draw_rect(Rect2(0, 0, size.x, h), Color(0, 0, 0, a))
		canvas.draw_rect(Rect2(0, size.y - h, size.x, h), Color(0, 0, 0, a))

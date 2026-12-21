class_name PortraitArt
extends RefCounted
## 手绘风兵种立绘与战术辅助 AI「爱」的肖像。
## 所有立绘都在 200×200 的设计坐标内绘制，再由调用方缩放到界面区域。

# ---------------------------------------------------------------------------
# 公共底图与笔触
# ---------------------------------------------------------------------------

static func _bands(canvas: CanvasItem, top: Color, mid: Color, bottom: Color, steps: int = 28) -> void:
	for i in steps:
		var t := float(i) / float(steps - 1)
		var col: Color
		if t < 0.52:
			col = top.lerp(mid, t / 0.52)
		else:
			col = mid.lerp(bottom, (t - 0.52) / 0.48)
		canvas.draw_rect(Rect2(0, 200.0 * float(i) / float(steps), 200, 200.0 / float(steps) + 1.0), col)

static func _bg(canvas: CanvasItem, top: Color, mid: Color, bottom: Color, sun: Vector2, sun_col: Color, accent: Color, seed_i: int, ruins: bool = true) -> void:
	_bands(canvas, top, mid, bottom)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_i
	# 太阳/月光的光晕与圆盘
	for i in 6:
		var rr := (78.0 - float(i) * 9.5)
		canvas.draw_circle(sun, rr, Color(sun_col, 0.035 + float(i) * 0.018))
	canvas.draw_circle(sun, 23.0, Color(sun_col.lightened(0.24), 0.92))
	canvas.draw_circle(sun + Vector2(-5, 3), 15.0, Color(sun_col.lightened(0.38), 0.38))
	# 手绘云层：大块暖色与冷色刷痕
	for i in 10:
		var p := Vector2(rng.randf_range(5, 190), rng.randf_range(12, 112))
		var rx := rng.randf_range(24.0, 58.0)
		var ry := rng.randf_range(5.0, 12.0)
		var warm := i % 2 == 0
		var cc: Color = Color(0.99, 0.82, 0.64, 0.15) if warm else Color(0.72, 0.9, 0.94, 0.13)
		Art.ellipse(canvas, p, rx, ry, cc, rng.randf_range(-0.16, 0.12))
		Art.ellipse(canvas, p + Vector2(-rx * 0.25, -ry * 0.3), rx * 0.6, ry * 0.55, Color(1, 1, 1, 0.08), 0.0)
	# 斜射的光束
	for i in 3:
		var x0 := 80.0 + float(i) * 34.0
		Art.poly(canvas, [Vector2(x0, 0), Vector2(x0 + 26.0, 0), Vector2(x0 + 82.0, 200), Vector2(x0 + 40.0, 200)], Color(accent, 0.055))
	# 远处的奥斯塔特废墟与树影
	if ruins:
		_far_ruins(canvas, rng, seed_i)
	# 地平线暖雾
	Art.ellipse(canvas, Vector2(96, 164), 92.0, 19.0, Color(accent, 0.20), 0.0)
	Art.ellipse(canvas, Vector2(150, 178), 80.0, 15.0, Color(0.09, 0.22, 0.19, 0.26), 0.0)
	# 笔触、飞溅与小颗粒
	for i in 26:
		var p2 := Vector2(rng.randf_range(4, 196), rng.randf_range(4, 196))
		var col2 := Color(1.0, 0.92, 0.75, 0.05) if i % 2 == 0 else Color(0.05, 0.13, 0.12, 0.08)
		Art.ellipse(canvas, p2, rng.randf_range(8.0, 26.0), rng.randf_range(1.2, 3.0), col2, rng.randf_range(-0.3, 0.3))
	for i in 14:
		var dp := Vector2(rng.randf_range(5, 195), rng.randf_range(8, 150))
		Art.circle(canvas, dp, rng.randf_range(0.8, 1.8), Color([accent, Color("#fff7df"), Color("#a9f4e7")][i % 3], 0.32))

static func _far_ruins(canvas: CanvasItem, rng: RandomNumberGenerator, seed_i: int) -> void:
	var base_y := 165.0
	# 左侧折毁的高塔与残墙
	var tower_col := Color("#2f4a45")
	Art.poly(canvas, [Vector2(8, base_y), Vector2(12, 118), Vector2(20, 110), Vector2(24, 132), Vector2(31, 124), Vector2(37, base_y)], tower_col)
	Art.poly(canvas, [Vector2(8, base_y), Vector2(12, 118), Vector2(16, 122), Vector2(13, base_y)], Color("#78936e"))
	Art.poly(canvas, [Vector2(46, base_y), Vector2(50, 140), Vector2(58, 136), Vector2(63, base_y)], Color("#34534c"))
	Art.poly(canvas, [Vector2(154, base_y), Vector2(158, 126), Vector2(166, 118), Vector2(171, 138), Vector2(180, 128), Vector2(188, base_y)], Color("#3d5c50"))
	Art.poly(canvas, [Vector2(158, 126), Vector2(166, 118), Vector2(166, 140), Vector2(160, 142)], Color("#c4b487"))
	# 残窗灯火
	for i in 4:
		var wx := 16.0 + float(i % 2) * 9.0 + float(i / 2) * 5.0
		var wy := 130.0 + float(i) * 7.0
		Art.rrect(canvas, Vector2(wx, wy), 4.0, 4.5, 0.8, Color("#ffd58a", 0.62 if (i + seed_i) % 2 == 0 else 0.25))
	for i in 3:
		Art.rrect(canvas, Vector2(163.0 + float(i % 2) * 9.0, 136.0 + float(i) * 6.0), 4.0, 4.0, 0.8, Color("#a7ebd9", 0.35))
	# 右侧精灵古树剪影
	Art.ellipse(canvas, Vector2(176, 143), 30.0, 20.0, Color("#234a37", 0.75), -0.1)
	Art.ellipse(canvas, Vector2(188, 130), 19.0, 16.0, Color("#346449", 0.72), 0.2)
	Art.ellipse(canvas, Vector2(156, 127), 14.0, 11.0, Color("#2b5740", 0.68), -0.3)
	Art.line(canvas, Vector2(172, 162), Vector2(170, 115), Color("#4e4c32", 0.9), 4.0)
	for i in 5:
		Art.circle(canvas, Vector2(rng.randf_range(146, 194), rng.randf_range(111, 141)), 1.6, Color("#ffd9dd", 0.42))
	# 地面与碎石
	Art.poly(canvas, [Vector2(0, 176), Vector2(44, 169), Vector2(90, 175), Vector2(132, 168), Vector2(200, 178), Vector2(200, 200), Vector2(0, 200)], Color("#29473b", 0.95))
	for i in 5:
		var sx := float(12 + i * 37)
		var sy := 181.0 + float(i % 2) * 5.0
		Art.poly(canvas, [Vector2(sx - 8, sy + 3), Vector2(sx - 3, sy - 4), Vector2(sx + 6, sy - 1), Vector2(sx + 3, sy + 5)], Color("#918f7a", 0.85))
		Art.line(canvas, Vector2(sx - 4, sy + 1), Vector2(sx + 4, sy + 1), Color("#d3c7a2", 0.35), 1.0)

static func _set_local(canvas: CanvasItem, rect: Rect2) -> void:
	canvas.draw_set_transform(rect.position, 0.0, Vector2(rect.size.x / 200.0, rect.size.y / 200.0))

static func _reset(canvas: CanvasItem) -> void:
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func _frame(canvas: CanvasItem, accent: Color) -> void:
	Art.rrect(canvas, Vector2(100, 100), 198.0, 198.0, 7.0, Color.TRANSPARENT, Color(accent, 0.62), 2.0)
	Art.rrect(canvas, Vector2(100, 100), 192.0, 192.0, 5.0, Color.TRANSPARENT, Color(1, 0.96, 0.84, 0.16), 1.0)
	# 在画面边缘加一点暖光与暗角
	Art.ellipse(canvas, Vector2(0, 0), 26.0, 22.0, Color(0.14, 0.2, 0.18, 0.22), 0.0)
	Art.ellipse(canvas, Vector2(200, 0), 34.0, 24.0, Color(1.0, 0.85, 0.6, 0.13), 0.0)
	Art.ellipse(canvas, Vector2(0, 200), 30.0, 22.0, Color(0.03, 0.08, 0.07, 0.3), 0.0)
	Art.ellipse(canvas, Vector2(200, 200), 30.0, 24.0, Color(0.03, 0.08, 0.07, 0.3), 0.0)
	# 细笔触与纸面干刷，让立绘更有手绘质感
	var rng := RandomNumberGenerator.new()
	rng.seed = 7307
	for i in 26:
		var p := Vector2(rng.randf_range(4, 196), rng.randf_range(4, 196))
		var rx := rng.randf_range(7.0, 24.0)
		var ry := rng.randf_range(0.6, 2.0)
		var col := Color(1.0, 0.94, 0.8, 0.055) if i % 2 == 0 else Color(0.03, 0.11, 0.12, 0.06)
		Art.ellipse(canvas, p, rx, ry, col, rng.randf_range(-0.7, 0.7))
	for i in 5:
		var a := Vector2(rng.randf_range(6, 190), rng.randf_range(6, 190))
		var b := a + Vector2(rng.randf_range(8, 28), rng.randf_range(-5, 4))
		Art.line(canvas, a, b, Color(0.08, 0.12, 0.11, 0.07), 1.0)
	# 细小的亮色飞溅
	for i in 7:
		Art.circle(canvas, Vector2(rng.randf_range(8, 192), rng.randf_range(8, 180)), rng.randf_range(0.5, 1.1), Color(1.0, 0.93, 0.76, 0.35))

# ---------------------------------------------------------------------------
# 人物基础部件
# ---------------------------------------------------------------------------

static func _face(canvas: CanvasItem, c: Vector2, s: float, skin: Color, shade: Color, eye: Color, brow: Color, lip: Color, mouth_mode: String = "calm", stubble: bool = false) -> void:
	# 颈部
	Art.poly(canvas, [c + Vector2(-12, 24) * s, c + Vector2(12, 24) * s, c + Vector2(15, 52) * s, c + Vector2(-15, 52) * s], shade.darkened(0.12))
	Art.poly(canvas, [c + Vector2(-8, 25) * s, c + Vector2(6, 25) * s, c + Vector2(7, 46) * s, c + Vector2(-8, 46) * s], skin.darkened(0.08))
	# 耳朵与脸部轮廓
	Art.ellipse(canvas, c + Vector2(-25.5, 3.5) * s, 5.2 * s, 9.5 * s, skin.darkened(0.05), -0.12)
	Art.ellipse(canvas, c + Vector2(25.5, 3.5) * s, 5.2 * s, 9.5 * s, shade, 0.12)
	Art.ellipse(canvas, c + Vector2(0, 0.5) * s, 24.5 * s, 31.0 * s, skin)
	Art.poly(canvas, [c + Vector2(-24.0, -3.0) * s, c + Vector2(-22.0, 16.0) * s, c + Vector2(-13.0, 30.0) * s, c + Vector2(0, 35.0) * s, c + Vector2(13.0, 30.0) * s, c + Vector2(22.0, 16.0) * s, c + Vector2(24.0, -3.0) * s], skin)
	# 侧面阴影与下巴
	Art.poly(canvas, [c + Vector2(8, -29) * s, c + Vector2(23, -6) * s, c + Vector2(20, 18) * s, c + Vector2(8, 31) * s, c + Vector2(0, 34) * s, c + Vector2(9, 10) * s, c + Vector2(10, -10) * s], Color(shade, 0.46))
	Art.ellipse(canvas, c + Vector2(-14, 14) * s, 8.0 * s, 4.0 * s, Color(0.96, 0.58, 0.52, 0.16), -0.1)
	Art.ellipse(canvas, c + Vector2(14, 14) * s, 8.0 * s, 4.0 * s, Color(0.96, 0.58, 0.52, 0.15), 0.1)
	# 眼睛
	for side in [-1.0, 1.0]:
		var sx: float = float(side)
		var ex: Vector2 = c + Vector2(sx * 10.8, -2.0) * s
		Art.ellipse(canvas, ex, 7.6 * s, 5.0 * s, Color(shade, 0.3))
		Art.ellipse(canvas, ex, 6.9 * s, 4.2 * s, Color("#fffaf1"))
		Art.ellipse(canvas, ex + Vector2(0, 0.4) * s, 3.8 * s, 3.7 * s, eye.darkened(0.28))
		Art.ellipse(canvas, ex + Vector2(0, 0.4) * s, 3.0 * s, 3.0 * s, eye)
		Art.ellipse(canvas, ex + Vector2(0, 0.4) * s, 1.6 * s, 1.8 * s, Color(0.05, 0.065, 0.075))
		Art.circle(canvas, ex + Vector2(-1.4, -1.2) * s, 1.2 * s, Color(1, 1, 1, 0.95))
		Art.circle(canvas, ex + Vector2(1.6, 1.5) * s, 0.6 * s, Color(1, 1, 1, 0.5))
		# 上眼睑与睫毛
		Art.polyline(canvas, [ex + Vector2(-7.8, -1.9) * s, ex + Vector2(-5.2, -4.8) * s, ex + Vector2(0, -5.4) * s, ex + Vector2(5.2, -4.6) * s, ex + Vector2(7.7, -1.7) * s], Color(0.12, 0.095, 0.085, 0.96), 1.7 * s)
		Art.line(canvas, ex + Vector2(sx * 5.0, -5.0) * s, ex + Vector2(sx * 8.6, -6.2) * s, Color(0.1, 0.08, 0.07, 0.9), 1.2 * s)
		Art.polyline(canvas, [ex + Vector2(-5.8, 2.4) * s, ex + Vector2(0, 3.6) * s, ex + Vector2(5.8, 2.3) * s], Color(0.3, 0.21, 0.18, 0.38), 0.8 * s)
		# 眉毛
		Art.polyline(canvas, [ex + Vector2(-8.4, -9.4) * s, ex + Vector2(-1.0, -10.8) * s, ex + Vector2(8.0, -9.0) * s], brow, 2.0 * s)
	# 鼻子与嘴巴
	Art.polyline(canvas, [c + Vector2(-0.8, -1.0) * s, c + Vector2(-2.6, 10.0) * s, c + Vector2(0.6, 11.2) * s, c + Vector2(3.6, 10.4) * s], Color(shade, 0.62), 1.5 * s)
	Art.ellipse(canvas, c + Vector2(0.5, 12.0) * s, 3.2 * s, 1.2 * s, Color(shade, 0.28))
	if mouth_mode == "smile":
		Art.polyline(canvas, [c + Vector2(-9, 20.0) * s, c + Vector2(-2, 22.6) * s, c + Vector2(5, 22.2) * s, c + Vector2(10, 19.4) * s], lip, 2.1 * s)
		Art.polyline(canvas, [c + Vector2(-4, 24.4) * s, c + Vector2(2, 25.0) * s, c + Vector2(6, 23.6) * s], Color(lip.lightened(0.28), 0.55), 1.1 * s)
	else:
		Art.polyline(canvas, [c + Vector2(-8, 21.0) * s, c + Vector2(-2, 22.0) * s, c + Vector2(5, 21.5) * s, c + Vector2(8.5, 20.2) * s], lip, 2.0 * s)
		Art.line(canvas, c + Vector2(-5, 24.4) * s, c + Vector2(5, 24.1) * s, Color(shade, 0.45), 1.2 * s)
	# 下颌高光与草茬
	Art.polyline(canvas, [c + Vector2(-12, 30) * s, c + Vector2(0, 35.2) * s, c + Vector2(12, 30) * s], Color(skin.lightened(0.2), 0.45), 1.5 * s)
	if stubble:
		for k in 12:
			var ang := -0.5 + float(k) * 0.24
			Art.circle(canvas, c + Vector2(sin(ang) * 17.0, 21.0 + cos(ang) * 9.0) * s, 0.8, Color(0.11, 0.1, 0.085, 0.35))

static func _hair_short(canvas: CanvasItem, c: Vector2, s: float, hair: Color, highlight: Color, swept: float = 1.0) -> void:
	# 后发与鬓角
	Art.ellipse(canvas, c + Vector2(0, -7) * s, 30.0 * s, 29.0 * s, hair.darkened(0.18))
	Art.poly(canvas, [c + Vector2(-28, -12) * s, c + Vector2(-22, 9) * s, c + Vector2(-18, -8) * s], hair.darkened(0.08))
	Art.poly(canvas, [c + Vector2(28, -12) * s, c + Vector2(22, 9) * s, c + Vector2(18, -8) * s], hair.darkened(0.22))
	# 顶部发束
	for i in 5:
		var off := Vector2(-22.0 + float(i) * 10.5, -17.0 - float(i % 2) * 4.0) * s
		Art.ellipse(canvas, c + off, 10.5 * s, 6.8 * s, Color(hair.lightened(0.06), 0.95), -0.55 + float(i) * 0.22)
	Art.ellipse(canvas, c + Vector2(-7, -27) * s, 15.0 * s, 5.0 * s, Color(highlight, 0.48), -0.25)

static func _hair_long(canvas: CanvasItem, c: Vector2, s: float, hair: Color, shade: Color, hi: Color) -> void:
	# 背后的长发与两侧发束
	for side in [-1.0, 1.0]:
		var sx := float(side)
		var pts: Array = [
			c + Vector2(sx * 22, -25) * s, c + Vector2(sx * 36, -8) * s, c + Vector2(sx * 40, 38) * s,
			c + Vector2(sx * 30, 78) * s, c + Vector2(sx * 15, 92) * s, c + Vector2(sx * 20, 62) * s,
			c + Vector2(sx * 24, 18) * s, c + Vector2(sx * 26, -2) * s
		]
		Art.poly(canvas, pts, Color(hair, 0.97))
		Art.polyline(canvas, [pts[1], pts[2], pts[3], pts[4]], Color(shade, 0.70), 2.3 * s)
		Art.polyline(canvas, [c + Vector2(sx * 27, -2) * s, c + Vector2(sx * 32, 24) * s, c + Vector2(sx * 30, 55) * s], Color(hi, 0.65), 1.8 * s)
		Art.polyline(canvas, [c + Vector2(sx * 20, 6) * s, c + Vector2(sx * 26, 35) * s, c + Vector2(sx * 21, 72) * s], Color(shade, 0.45), 1.2 * s)
	# 头顶与刘海
	Art.ellipse(canvas, c + Vector2(0, -12) * s, 29.0 * s, 27.0 * s, Color(hair.darkened(0.08), 0.98))
	for i in 4:
		var off := Vector2(-18.0 + float(i) * 12.0, -29.0 - float(i % 2) * 2.0) * s
		Art.ellipse(canvas, c + off, 11.0 * s, 7.0 * s, Color(hair.lightened(0.03), 0.96), -0.45 + float(i) * 0.26)
	# 前额细发束
	var bangs: Array = [Vector2(-21, -17), Vector2(-10, -4), Vector2(-1, -13), Vector2(8, -3), Vector2(17, -17)]
	for i in 4:
		var a: Vector2 = c + (bangs[i] as Vector2) * s
		var b: Vector2 = c + (bangs[i + 1] as Vector2) * s
		Art.poly(canvas, [a, b, b + Vector2(0, 13) * s, a + Vector2(-3, 10) * s], Color(hair.lightened(0.1), 0.94))
		Art.line(canvas, a, a + Vector2(-3, 11) * s, Color(shade, 0.5), 1.3 * s)
	Art.ellipse(canvas, c + Vector2(-8, -28) * s, 15.0 * s, 4.4 * s, Color(hi, 0.52), -0.15)

static func _beard(canvas: CanvasItem, c: Vector2, s: float, color: Color, fullness: float = 1.0) -> void:
	# 沿下颌与脸颊的胡须，避开嘴部；让各兵种的面部年龄与性别特征更鲜明。
	for side in [-1.0, 1.0]:
		var sx := float(side)
		Art.poly(canvas, [
			c + Vector2(sx * 21.0, 9.0) * s, c + Vector2(sx * 21.0, 21.0) * s,
			c + Vector2(sx * 11.0, 31.0) * s, c + Vector2(sx * 4.0, 27.0) * s,
			c + Vector2(sx * 12.0, 18.0) * s, c + Vector2(sx * 16.0, 9.0) * s
		], Color(color, 0.76))
		Art.ellipse(canvas, c + Vector2(sx * 7.0, 17.0) * s, 7.5 * s, 2.0 * s * fullness, Color(color, 0.78), sx * 0.16)
	Art.ellipse(canvas, c + Vector2(0, 30.0) * s, 10.0 * s * fullness, 6.0 * s * fullness, Color(color, 0.80))
	Art.polyline(canvas, [c + Vector2(-8.0, 17.0) * s, c + Vector2(0, 16.0) * s, c + Vector2(8.0, 17.0) * s], Color(color.lightened(0.22), 0.55), 1.0 * s)

static func _ponytail(canvas: CanvasItem, c: Vector2, s: float, hair: Color, shade: Color, hi: Color, side: float = 1.0) -> void:
	# 从头盔/发顶后方垂下的马尾，为女性干员提供清晰轮廓。
	var sx := side
	var pts: Array = [
		c + Vector2(sx * 19.0, -18.0) * s, c + Vector2(sx * 34.0, -10.0) * s,
		c + Vector2(sx * 46.0, 12.0) * s, c + Vector2(sx * 43.0, 42.0) * s,
		c + Vector2(sx * 34.0, 64.0) * s, c + Vector2(sx * 29.0, 48.0) * s,
		c + Vector2(sx * 33.0, 24.0) * s, c + Vector2(sx * 23.0, 0.0) * s
	]
	Art.poly(canvas, pts, Color(hair, 0.97))
	Art.polyline(canvas, [pts[1], pts[2], pts[3], pts[4]], Color(shade, 0.72), 2.0 * s)
	Art.polyline(canvas, [c + Vector2(sx * 31.0, 0.0) * s, c + Vector2(sx * 38.0, 26.0) * s, c + Vector2(sx * 34.0, 52.0) * s], Color(hi, 0.58), 1.4 * s)
	Art.ellipse(canvas, c + Vector2(sx * 24.0, -12.0) * s, 9.0 * s, 5.0 * s, Color(hi, 0.4), -0.3 * sx)

static func _frame_light(canvas: CanvasItem, color: Color, side: float = -1.0) -> void:
	# 在画面一侧加暖色或冷色轮廓光
	if side < 0.0:
		Art.poly(canvas, [Vector2(4, 22), Vector2(17, 28), Vector2(20, 176), Vector2(6, 184)], Color(color, 0.12))
		Art.line(canvas, Vector2(9, 20), Vector2(8, 184), Color(color, 0.25), 2.0)
	else:
		Art.poly(canvas, [Vector2(196, 18), Vector2(186, 26), Vector2(183, 180), Vector2(195, 188)], Color(color, 0.11))
		Art.line(canvas, Vector2(191, 16), Vector2(192, 188), Color(color, 0.22), 2.0)

# ---------------------------------------------------------------------------
# 各兵种立绘
# ---------------------------------------------------------------------------

static func _p_scout(canvas: CanvasItem, time: float) -> void:
	_bg(canvas, Color("#2b7890"), Color("#ffb867"), Color("#2e5a48"), Vector2(150, 56), Color("#ffe5ae"), Color("#ffd18c"), 101)
	_frame_light(canvas, Color("#ffd28c"), -1.0)
	# 后发（侦察兵林原，女性）
	_hair_short(canvas, Vector2(100, 86), 0.9, Color("#6e4a30"), Color("#b7814e"), 1.0)
	# 肩部与轻装甲
	Art.poly(canvas, [Vector2(22, 200), Vector2(40, 141), Vector2(75, 120), Vector2(126, 120), Vector2(160, 142), Vector2(181, 200)], Color("#30564f"))
	Art.poly(canvas, [Vector2(40, 141), Vector2(82, 118), Vector2(118, 119), Vector2(160, 142), Vector2(146, 159), Vector2(102, 147), Vector2(61, 161)], Color("#416e61"))
	Art.poly(canvas, [Vector2(125, 132), Vector2(181, 200), Vector2(143, 200), Vector2(105, 144)], Color("#5d9584"))
	Art.poly(canvas, [Vector2(22, 200), Vector2(40, 141), Vector2(61, 161), Vector2(52, 200)], Color("#233f3b"))
	# 橙色围巾，增加活泼的暖色
	Art.poly(canvas, [Vector2(67, 120), Vector2(133, 120), Vector2(147, 141), Vector2(119, 136), Vector2(104, 150), Vector2(86, 137), Vector2(58, 144)], Color("#e68a42"))
	Art.polyline(canvas, [Vector2(68, 126), Vector2(96, 122), Vector2(130, 128)], Color("#ffc37e", 0.7), 2.4)
	Art.poly(canvas, [Vector2(119, 136), Vector2(134, 172), Vector2(119, 184), Vector2(108, 148)], Color("#c96d2f"))
	# 从兜帽下垂到肩前的马尾
	_ponytail(canvas, Vector2(100, 86), 0.9, Color("#6e4a30"), Color("#3f2a1c"), Color("#b7814e"), 1.0)
	# 背包与天线
	Art.rrect(canvas, Vector2(44, 154), 36.0, 46.0, 8.0, Color("#263e3b"), Color("#6f9a89", 0.5), 1.4)
	Art.rrect(canvas, Vector2(48, 146), 10.0, 33.0, 2.5, Color("#40665c"), Color("#a7c7b8", 0.45), 1.0)
	Art.line(canvas, Vector2(119, 148), Vector2(141, 53), Color("#506f66"), 3.0)
	Art.line(canvas, Vector2(119, 148), Vector2(141, 53), Color("#9bbdb0", 0.65), 1.0)
	Art.circle(canvas, Vector2(141, 51), 4.0, Color("#6fe4d2", 0.9))
	Art.circle(canvas, Vector2(141, 51), 8.0, Color("#6fe4d2", 0.16))
	# 头部
	_face(canvas, Vector2(100, 86), 0.9, Color("#e2b58d"), Color("#a87858"), Color("#5a9d8d"), Color("#4b3324"), Color("#b65f52"), "smile")
	# 头盔：开口侦察头盔与耳机
	Art.poly(canvas, [Vector2(67, 71), Vector2(73, 45), Vector2(102, 33), Vector2(129, 43), Vector2(139, 68), Vector2(133, 76), Vector2(119, 62), Vector2(96, 57), Vector2(78, 64)], Color("#2e5d55"))
	Art.poly(canvas, [Vector2(73, 45), Vector2(102, 33), Vector2(129, 43), Vector2(119, 52), Vector2(96, 48), Vector2(78, 56)], Color("#5b9483"))
	Art.polyline(canvas, [Vector2(73, 45), Vector2(102, 33), Vector2(129, 43)], Color("#cfe0cd", 0.55), 2.0)
	Art.line(canvas, Vector2(69, 68), Vector2(135, 66), Color("#1c3e38"), 3.2)
	Art.line(canvas, Vector2(76, 60), Vector2(130, 57), Color("#ffbe6d", 0.85), 2.0)
	# 侧导轨、耳机与麦克风
	Art.rrect(canvas, Vector2(137, 82), 14.0, 22.0, 5.0, Color("#223c39"), Color("#78a89b", 0.55), 1.0)
	Art.circle(canvas, Vector2(137, 84), 3.0, Color("#78ead6", 0.9))
	Art.polyline(canvas, [Vector2(138, 94), Vector2(128, 108), Vector2(112, 110)], Color("#274641"), 2.0)
	Art.circle(canvas, Vector2(111, 110), 2.4, Color("#2c4e48"))
	# 头盔上的识别色带
	Art.rrect(canvas, Vector2(85, 39), 8.0, 4.0, 1.0, Color("#ffd07a"))
	# 前额碎发
	Art.poly(canvas, [Vector2(78, 63), Vector2(85, 57), Vector2(93, 62), Vector2(87, 71)], Color("#704b31"))
	Art.poly(canvas, [Vector2(108, 58), Vector2(118, 61), Vector2(115, 70), Vector2(105, 64)], Color("#704b31"))
	# 步枪：斜挎在胸前
	Art.line(canvas, Vector2(28, 191), Vector2(170, 116), Color("#162724"), 11.0)
	Art.line(canvas, Vector2(28, 191), Vector2(170, 116), Color("#49675e"), 6.0)
	Art.line(canvas, Vector2(30, 186), Vector2(166, 112), Color("#a9c8b8", 0.6), 1.6)
	Art.rrect(canvas, Vector2(53, 178), 27.0, 14.0, 3.0, Color("#bb8148"), Color("#3c3024"), 1.3)
	Art.rrect(canvas, Vector2(146, 124), 19.0, 11.0, 2.5, Color("#1f3833"), Color("#7ba896", 0.5), 1.0)
	Art.rrect(canvas, Vector2(96, 156), 20.0, 8.0, 2.0, Color("#243d37"))
	Art.line(canvas, Vector2(162, 120), Vector2(185, 109), Color("#243d37"), 4.0)
	# 双手（戴手套）
	Art.ellipse(canvas, Vector2(54, 181), 11.0, 8.0, Color("#2e4c43"), -0.45)
	Art.ellipse(canvas, Vector2(114, 151), 11.0, 7.5, Color("#36574c"), -0.45)
	Art.polyline(canvas, [Vector2(44, 185), Vector2(56, 180)], Color("#ffd08b", 0.4), 1.4)
	# 肩甲高光与胸口指示灯
	Art.ellipse(canvas, Vector2(64, 141), 23.0, 7.5, Color("#ffd490", 0.35), -0.5)
	Art.circle(canvas, Vector2(118, 173), 3.2, Color("#ffe18f", 0.85))
	Art.circle(canvas, Vector2(118, 173), 6.4, Color("#ffe18f", 0.16))
	# 前景飞尘
	for i in 5:
		var t := fposmod(time * 0.15 + float(i) * 0.17, 1.0)
		Art.circle(canvas, Vector2(150 + sin(t * 5.0 + i) * 20.0, 175.0 - t * 24.0), 1.5, Color("#ffe0a6", 0.45 * (1.0 - t)))

static func _p_engineer(canvas: CanvasItem, time: float) -> void:
	# 清晨的工兵：扳手、安全帽、反光背心与工程吊臂
	_bg(canvas, Color("#2f6874"), Color("#f1aa5d"), Color("#34544b"), Vector2(148, 52), Color("#ffe4ac"), Color("#ffd08c"), 404)
	# 背景吊臂与脚手架
	Art.line(canvas, Vector2(151, 200), Vector2(127, 34), Color("#26443e", 0.86), 4.0)
	Art.line(canvas, Vector2(138, 102), Vector2(187, 89), Color("#26443e", 0.8), 3.0)
	Art.line(canvas, Vector2(187, 89), Vector2(187, 126), Color("#26443e", 0.8), 1.8)
	Art.line(canvas, Vector2(127, 34), Vector2(98, 57), Color("#26443e", 0.7), 1.4)
	Art.rrect(canvas, Vector2(187, 131), 8.0, 12.0, 2.0, Color("#d2a35f", 0.9))
	Art.poly(canvas, [Vector2(0, 200), Vector2(0, 154), Vector2(34, 141), Vector2(57, 166), Vector2(78, 153), Vector2(98, 200)], Color("#263c36", 0.88))
	_frame_light(canvas, Color("#ffd28c"), -1.0)
	# 短发
	_hair_short(canvas, Vector2(100, 86), 0.9, Color("#4a3424"), Color("#9a744e"), 0.8)
	# 肩部与工装夹克
	Art.poly(canvas, [Vector2(23, 200), Vector2(41, 142), Vector2(76, 120), Vector2(126, 120), Vector2(159, 143), Vector2(180, 200)], Color("#33584f"))
	Art.poly(canvas, [Vector2(41, 142), Vector2(82, 118), Vector2(118, 120), Vector2(159, 143), Vector2(145, 160), Vector2(102, 148), Vector2(62, 162)], Color("#4b786c"))
	Art.poly(canvas, [Vector2(23, 200), Vector2(41, 142), Vector2(62, 162), Vector2(53, 200)], Color("#223e39"))
	# 橙色反光背心
	Art.poly(canvas, [Vector2(66, 122), Vector2(92, 118), Vector2(105, 164), Vector2(101, 200), Vector2(58, 200), Vector2(58, 147)], Color("#e6953c"))
	Art.poly(canvas, [Vector2(108, 118), Vector2(134, 123), Vector2(145, 200), Vector2(102, 200), Vector2(105, 164)], Color("#f0a84e"))
	Art.line(canvas, Vector2(69, 138), Vector2(130, 138), Color("#f7e7c3", 0.85), 5.0)
	Art.line(canvas, Vector2(66, 172), Vector2(143, 169), Color("#f7e7c3", 0.78), 4.0)
	Art.line(canvas, Vector2(69, 138), Vector2(128, 137), Color("#c7a36a", 0.35), 1.0)
	Art.polyline(canvas, [Vector2(88, 160), Vector2(110, 172), Vector2(126, 160)], Color("#b97a33", 0.5), 2.0)
	# 工具背包：卷起的工程图、扳手与折叠支架
	Art.rrect(canvas, Vector2(34, 153), 31.0, 47.0, 6.0, Color("#223d38"), Color("#6e9585", 0.45), 1.4)
	Art.rrect(canvas, Vector2(38, 161), 23.0, 15.0, 3.0, Color("#41675b"), Color("#9bbcad", 0.35), 1.0)
	Art.rrect(canvas, Vector2(39, 143), 8.0, 38.0, 2.5, Color("#d4b177"), Color("#6b583c", 0.7), 1.0)
	Art.line(canvas, Vector2(46, 159), Vector2(71, 151), Color("#2b4640"), 1.2)
	Art.line(canvas, Vector2(46, 171), Vector2(71, 163), Color("#2b4640"), 1.2)
	Art.line(canvas, Vector2(49, 150), Vector2(44, 126), Color("#b6c4bb"), 2.8)
	Art.ring(canvas, Vector2(43, 123), 5.0, Color("#d5e0d6"), 2.2)
	# 头部：年长的工兵长周牧，花白络腮胡
	_face(canvas, Vector2(100, 86), 0.9, Color("#d59b73"), Color("#9f6c4f"), Color("#3e9087"), Color("#463022"), Color("#a35d4e"), "smile", true)
	_beard(canvas, Vector2(100, 86), 0.9, Color("#77644f"), 1.0)
	# 橙色安全帽
	Art.poly(canvas, [Vector2(64, 76), Vector2(73, 51), Vector2(96, 36), Vector2(123, 46), Vector2(135, 72), Vector2(137, 81), Vector2(66, 82)], Color("#d98a36"))
	Art.poly(canvas, [Vector2(73, 51), Vector2(96, 36), Vector2(123, 46), Vector2(116, 54), Vector2(94, 47), Vector2(78, 61)], Color("#f2b256"))
	Art.poly(canvas, [Vector2(66, 76), Vector2(137, 79), Vector2(137, 88), Vector2(64, 86)], Color("#a96527"))
	Art.polyline(canvas, [Vector2(89, 37), Vector2(99, 34), Vector2(112, 40)], Color("#ffe8bb", 0.55), 2.0)
	Art.rrect(canvas, Vector2(91, 61), 21.0, 8.0, 3.0, Color("#2c3d38"), Color("#88a89a", 0.5), 1.0)
	Art.circle(canvas, Vector2(101, 65), 3.2, Color("#75ead8", 0.9))
	Art.circle(canvas, Vector2(101, 65), 7.0, Color("#75ead8", 0.14))
	# 护目镜与耳罩
	Art.circle(canvas, Vector2(78, 72), 7.6, Color("#2a3f39"))
	Art.circle(canvas, Vector2(78, 72), 5.2, Color("#75dcc9", 0.55))
	Art.polyline(canvas, [Vector2(84, 72), Vector2(94, 69)], Color("#d2b27c", 0.75), 2.0)
	Art.rrect(canvas, Vector2(136, 79), 14.0, 25.0, 5.0, Color("#233d38"), Color("#789e8f", 0.55), 1.0)
	Art.circle(canvas, Vector2(137, 82), 3.0, Color("#73e3d0", 0.8))
	# 工具腰带与扳手
	Art.line(canvas, Vector2(60, 188), Vector2(146, 143), Color("#5d422b"), 8.0)
	Art.line(canvas, Vector2(60, 188), Vector2(146, 143), Color("#a67d50", 0.75), 2.0)
	Art.rrect(canvas, Vector2(83, 163), 15.0, 12.0, 2.0, Color("#6b5135"), Color("#d0a970", 0.5), 1.0)
	Art.line(canvas, Vector2(126, 161), Vector2(169, 111), Color("#c4d0c8"), 4.8)
	Art.line(canvas, Vector2(126, 161), Vector2(169, 111), Color("#f0f6ef", 0.65), 1.2)
	Art.arc(canvas, Vector2(173, 106), 8.2, -0.8, 1.9, Color("#dbe6dc"), 3.2)
	Art.arc(canvas, Vector2(174, 105), 8.2, 0.2, 2.6, Color("#9fb5aa", 0.7), 1.2)
	# 手套
	Art.ellipse(canvas, Vector2(126, 161), 11.0, 8.0, Color("#2b4a43"), -0.55)
	Art.ellipse(canvas, Vector2(82, 176), 10.0, 7.0, Color("#33554c"), -0.6)
	Art.polyline(canvas, [Vector2(118, 164), Vector2(131, 157)], Color("#e9b76a", 0.36), 1.5)
	# 肩部照明与漂浮尘埃
	Art.ellipse(canvas, Vector2(64, 143), 22.0, 7.0, Color("#ffd490", 0.35), -0.5)
	Art.circle(canvas, Vector2(119, 176), 3.0, Color("#ffe18f", 0.8))
	Art.circle(canvas, Vector2(119, 176), 6.0, Color("#ffe18f", 0.14))
	for i in 5:
		var t := fposmod(time * 0.14 + float(i) * 0.17, 1.0)
		Art.circle(canvas, Vector2(154 + sin(t * 5.0 + i) * 19.0, 170.0 - t * 24.0), 1.5, Color("#ffe0a6", 0.45 * (1.0 - t)))

static func _p_mgunner(canvas: CanvasItem, time: float) -> void:
	_bg(canvas, Color("#33344b"), Color("#d67b53"), Color("#3a4e45"), Vector2(42, 66), Color("#ffd08b"), Color("#ffa66c"), 202)
	# 工业残影与烟柱
	for i in 3:
		Art.ellipse(canvas, Vector2(30 + i * 52, 96 - i * 10), 26.0, 8.0 + float(i) * 3.0, Color(0.12, 0.16, 0.17, 0.35), 0.15)
	Art.poly(canvas, [Vector2(0, 200), Vector2(0, 160), Vector2(30, 147), Vector2(42, 169), Vector2(70, 156), Vector2(89, 200)], Color("#2a3935", 0.86))
	_frame_light(canvas, Color("#ffc27e"), -1.0)
	# 短发
	_hair_short(canvas, Vector2(99, 84), 0.9, Color("#2b2926"), Color("#6c6053"), 0.6)
	# 厚重外骨骼
	Art.poly(canvas, [Vector2(4, 200), Vector2(18, 139), Vector2(53, 114), Vector2(145, 112), Vector2(186, 141), Vector2(198, 200)], Color("#253d3f"))
	Art.poly(canvas, [Vector2(18, 139), Vector2(53, 114), Vector2(145, 112), Vector2(186, 141), Vector2(168, 166), Vector2(112, 143), Vector2(51, 158)], Color("#375c5b"))
	Art.poly(canvas, [Vector2(145, 112), Vector2(186, 141), Vector2(198, 200), Vector2(160, 200), Vector2(132, 137)], Color("#4a7671"))
	Art.poly(canvas, [Vector2(4, 200), Vector2(18, 139), Vector2(51, 158), Vector2(44, 200)], Color("#1b3033"))
	# 重装肩甲与铆钉
	Art.poly(canvas, [Vector2(20, 146), Vector2(35, 116), Vector2(78, 116), Vector2(90, 142), Vector2(64, 166), Vector2(36, 164)], Color("#41645e"))
	Art.polyline(canvas, [Vector2(20, 146), Vector2(35, 116), Vector2(78, 116), Vector2(90, 142), Vector2(64, 166), Vector2(36, 164)], Color("#8fb3a4", 0.5), 1.6, true)
	for i in 3:
		Art.circle(canvas, Vector2(44 + i * 12, 132 + float(i % 2) * 8), 2.2, Color("#e6b56c", 0.65))
	Art.polyline(canvas, [Vector2(35, 116), Vector2(78, 116), Vector2(90, 142)], Color("#ffd892", 0.38), 2.0)
	# 胸前弹药箱与背带
	Art.rrect(canvas, Vector2(147, 154), 42.0, 35.0, 6.0, Color("#273b36"), Color("#7aa092", 0.5), 1.3)
	Art.polyline(canvas, [Vector2(54, 126), Vector2(118, 152), Vector2(160, 189)], Color("#8c643e"), 9.0)
	for i in 5:
		Art.circle(canvas, Vector2(76.0 + float(i) * 11.0, 143.0 + float(i) * 5.2), 3.1, Color("#f0bd6c"))
		Art.circle(canvas, Vector2(76.0 + float(i) * 11.0, 143.0 + float(i) * 5.2), 5.2, Color("#f0bd6c", 0.14))
	# 颈部：重装火力手阿德巴约，深肤色与浓密短须
	_face(canvas, Vector2(100, 86), 0.92, Color("#9c6b4a"), Color("#68442f"), Color("#99703e"), Color("#2a2019"), Color("#7e4438"), "serious", true)
	_beard(canvas, Vector2(100, 86), 0.92, Color("#211812"), 1.25)
	# 重型头盔：眉甲、侧甲与抬起的面罩
	Art.poly(canvas, [Vector2(67, 62), Vector2(72, 40), Vector2(100, 30), Vector2(130, 40), Vector2(135, 64), Vector2(129, 79), Vector2(116, 60), Vector2(84, 60), Vector2(71, 79)], Color("#314c49"))
	Art.poly(canvas, [Vector2(72, 40), Vector2(100, 30), Vector2(130, 40), Vector2(118, 51), Vector2(82, 51)], Color("#52766e"))
	Art.poly(canvas, [Vector2(63, 71), Vector2(73, 57), Vector2(86, 54), Vector2(85, 68), Vector2(73, 86), Vector2(62, 89)], Color("#263e3c"))
	Art.poly(canvas, [Vector2(137, 71), Vector2(127, 57), Vector2(114, 54), Vector2(115, 68), Vector2(127, 86), Vector2(138, 89)], Color("#1e3635"))
	Art.line(canvas, Vector2(67, 63), Vector2(132, 62), Color("#162e2c"), 3.4)
	Art.line(canvas, Vector2(73, 50), Vector2(128, 52), Color("#ffcc7c", 0.32), 1.8)
	Art.rrect(canvas, Vector2(86, 34), 9.0, 3.8, 1.0, Color("#ffcc70"))
	Art.rrect(canvas, Vector2(96, 34), 4.0, 3.8, 1.0, Color("#263d3a"))
	# 耳机、麦克风与呼吸管
	Art.rrect(canvas, Vector2(139, 82), 15.0, 25.0, 5.0, Color("#1e3836"), Color("#7ba69b", 0.55), 1.2)
	Art.circle(canvas, Vector2(139, 85), 3.0, Color("#ffc56e", 0.9))
	Art.polyline(canvas, [Vector2(63, 117), Vector2(49, 156), Vector2(43, 188)], Color("#263f3a"), 5.0)
	# 重机枪，占据画面下半部
	Art.poly(canvas, [Vector2(0, 196), Vector2(22, 169), Vector2(108, 156), Vector2(190, 183), Vector2(200, 200), Vector2(0, 200)], Color("#1c302e"))
	Art.line(canvas, Vector2(14, 186), Vector2(188, 158), Color("#172b29"), 22.0)
	Art.line(canvas, Vector2(14, 186), Vector2(188, 158), Color("#486e64"), 14.0)
	Art.line(canvas, Vector2(17, 181), Vector2(184, 154), Color("#9dc4b5", 0.55), 2.2)
	Art.rrect(canvas, Vector2(143, 164), 54.0, 20.0, 4.0, Color("#2d4842"), Color("#7ca395", 0.5), 1.5)
	Art.rrect(canvas, Vector2(163, 160), 22.0, 28.0, 5.0, Color("#1c312f"), Color("#ffbc64", 0.4), 1.6)
	Art.circle(canvas, Vector2(174, 174), 8.0, Color("#0f1e1d"))
	Art.circle(canvas, Vector2(174, 174), 9.5, Color("#ffc16a", 0.25))
	# 弹链
	for i in 4:
		Art.circle(canvas, Vector2(118.0 + float(i) * 11.0, 147.0 - float(i) * 2.4), 3.6, Color("#f0b85f"))
		Art.circle(canvas, Vector2(118.0 + float(i) * 11.0, 147.0 - float(i) * 2.4), 5.8, Color("#f0b85f", 0.12))
	# 双手
	Art.ellipse(canvas, Vector2(58, 178), 15.0, 10.0, Color("#29443e"), -0.4)
	Art.ellipse(canvas, Vector2(118, 170), 14.0, 10.0, Color("#2d4a42"), -0.35)
	Art.polyline(canvas, [Vector2(51, 177), Vector2(66, 176)], Color("#ffd28c", 0.4), 1.8)
	# 胸口警示灯与面甲高光
	Art.circle(canvas, Vector2(157, 126), 4.0, Color("#ffcb72", 0.85))
	Art.circle(canvas, Vector2(157, 126), 8.0, Color("#ffcb72", 0.15))
	Art.polyline(canvas, [Vector2(31, 128), Vector2(66, 124)], Color("#ffe3ab", 0.45), 2.0)
	for i in 4:
		var t := fposmod(time * 0.2 + float(i) * 0.21, 1.0)
		Art.circle(canvas, Vector2(30 + float(i) * 43.0, 32.0 + t * 40.0), 1.6, Color("#ffe0ad", 0.32 * (1.0 - t)))

static func _p_grenadier(canvas: CanvasItem, time: float) -> void:
	_bg(canvas, Color("#3a2940"), Color("#e28d5e"), Color("#45483a"), Vector2(56, 62), Color("#ffe1a0"), Color("#ffbd7c"), 303)
	_frame_light(canvas, Color("#ffbe78"), -1.0)
	# 肩扛榴弹发射器：位于人物身后，先画出炮管
	Art.line(canvas, Vector2(14, 127), Vector2(180, 36), Color("#142726"), 27.0)
	Art.line(canvas, Vector2(14, 127), Vector2(180, 36), Color("#435d57"), 18.0)
	Art.line(canvas, Vector2(38, 114), Vector2(166, 43), Color("#9fbcb1", 0.55), 3.0)
	Art.rrect(canvas, Vector2(167, 47), 23.0, 16.0, 3.5, Color("#243b38"), Color("#ffbf6f", 0.55), 1.6)
	Art.poly(canvas, [Vector2(186, 34), Vector2(199, 38), Vector2(178, 58), Vector2(169, 55)], Color("#1a2e2d"))
	Art.rrect(canvas, Vector2(66, 87), 17.0, 25.0, 3.0, Color("#304d47"), Color("#e59c59", 0.45), 1.2)
	Art.rrect(canvas, Vector2(132, 61), 15.0, 22.0, 3.0, Color("#3e5e55"), Color("#ffd08a", 0.45), 1.2)
	# 耳机与颈部
	_hair_short(canvas, Vector2(90, 86), 0.88, Color("#743c25"), Color("#c57a49"), 0.8)
	# 上身护甲
	Art.poly(canvas, [Vector2(18, 200), Vector2(40, 140), Vector2(78, 121), Vector2(122, 121), Vector2(157, 143), Vector2(179, 200)], Color("#3c5450"))
	Art.poly(canvas, [Vector2(40, 140), Vector2(78, 120), Vector2(122, 120), Vector2(157, 143), Vector2(142, 161), Vector2(98, 147), Vector2(58, 160)], Color("#56716a"))
	Art.poly(canvas, [Vector2(126, 132), Vector2(179, 200), Vector2(143, 200), Vector2(108, 142)], Color("#7b9b8b"))
	Art.rrect(canvas, Vector2(49, 145), 32.0, 47.0, 7.0, Color("#2c443e"), Color("#93b2a0", 0.5), 1.3)
	for i in 3:
		Art.rrect(canvas, Vector2(40, 150 + i * 12.0), 9.0, 13.0, 2.5, Color("#b88047"), Color("#4d3828", 0.6), 1.0)
		Art.line(canvas, Vector2(42, 154 + i * 12.0), Vector2(46, 158 + i * 12.0), Color("#ffe0a6", 0.5), 1.1)
	# 头部，女性炮手
	_face(canvas, Vector2(94, 88), 0.91, Color("#e6b893"), Color("#ad7a5b"), Color("#8a673e"), Color("#6e3a25"), Color("#c76d66"), "smile")
	# 头发与护目镜
	Art.poly(canvas, [Vector2(60, 86), Vector2(63, 57), Vector2(86, 43), Vector2(115, 52), Vector2(125, 74), Vector2(117, 61), Vector2(98, 52), Vector2(75, 62), Vector2(70, 92)], Color("#874329"))
	Art.poly(canvas, [Vector2(63, 57), Vector2(86, 43), Vector2(115, 52), Vector2(101, 59), Vector2(81, 55)], Color("#bd6a3d"))
	Art.poly(canvas, [Vector2(106, 52), Vector2(125, 62), Vector2(129, 83), Vector2(117, 70)], Color("#6d3422"))
	Art.polyline(canvas, [Vector2(64, 56), Vector2(87, 44), Vector2(115, 52)], Color("#ffd08b", 0.5), 2.0)
	# 红色长马尾（炮手艾琳，女性）
	_ponytail(canvas, Vector2(92, 86), 0.88, Color("#874329"), Color("#4a2415"), Color("#c57a49"), -1.0)
	# 护目镜推到额前
	Art.rrect(canvas, Vector2(82, 57), 32.0, 10.0, 3.5, Color("#243c39"), Color("#eab061", 0.65), 1.2)
	Art.rrect(canvas, Vector2(75, 58), 9.0, 8.0, 2.5, Color("#ffc36f", 0.8))
	Art.rrect(canvas, Vector2(95, 57), 9.0, 8.0, 2.5, Color("#ffc36f", 0.8))
	Art.line(canvas, Vector2(76, 57), Vector2(113, 55), Color("#fff0c4", 0.4), 1.2)
	# 耳罩
	Art.ellipse(canvas, Vector2(121, 85), 8.0, 12.0, Color("#233b37"), -0.2)
	Art.ellipse(canvas, Vector2(123, 85), 4.0, 7.0, Color("#4b6c64"), -0.2)
	Art.ellipse(canvas, Vector2(64, 87), 7.0, 10.5, Color("#233b37"), 0.2)
	# 腰部与弹药、引信
	Art.rrect(canvas, Vector2(92, 175), 68.0, 20.0, 5.0, Color("#2b403b"), Color("#789987", 0.45), 1.2)
	Art.rrect(canvas, Vector2(72, 170), 20.0, 27.0, 4.0, Color("#bb8247"), Color("#5f452d", 0.6), 1.2)
	Art.rrect(canvas, Vector2(96, 170), 17.0, 25.0, 4.0, Color("#ca8f50"), Color("#5f452d", 0.6), 1.2)
	for i in 3:
		Art.circle(canvas, Vector2(126.0 + i * 15.0, 169.0 - float(i) * 1.0), 3.2, Color("#f6c06e"))
		Art.circle(canvas, Vector2(126.0 + i * 15.0, 169.0 - float(i) * 1.0), 5.4, Color("#f6c06e", 0.14))
	# 手持握把与手套
	Art.line(canvas, Vector2(84, 160), Vector2(75, 113), Color("#273e39"), 7.0)
	Art.ellipse(canvas, Vector2(75, 113), 10.0, 8.0, Color("#315048"), -0.2)
	Art.ellipse(canvas, Vector2(102, 166), 13.0, 9.0, Color("#2c4841"), -0.3)
	Art.polyline(canvas, [Vector2(43, 146), Vector2(63, 134)], Color("#ffcd82", 0.38), 1.8)
	# 火花
	for i in 4:
		var t := fposmod(time * 0.16 + float(i) * 0.25, 1.0)
		Art.circle(canvas, Vector2(160 + sin(t * 4.0 + i) * 14.0, 80.0 - t * 30.0), 1.6, Color("#ffe08e", 0.45 * (1.0 - t)))

static func _p_sniper(canvas: CanvasItem, time: float) -> void:
	_bg(canvas, Color("#1d4a54"), Color("#6da985"), Color("#233f35"), Vector2(160, 46), Color("#ddffd8"), Color("#97ffd3"), 404)
	# 半透明的林间光柱
	for i in 3:
		Art.poly(canvas, [Vector2(35.0 + float(i) * 45.0, 0), Vector2(55.0 + float(i) * 45.0, 0), Vector2(95.0 + float(i) * 40.0, 200), Vector2(64.0 + float(i) * 40.0, 200)], Color(0.61, 0.95, 0.76, 0.07))
	_frame_light(canvas, Color("#9fffe0"), 1.0)
	# 兜帽与披风的深绿体积
	Art.poly(canvas, [Vector2(12, 200), Vector2(36, 141), Vector2(73, 118), Vector2(128, 118), Vector2(163, 142), Vector2(191, 200)], Color("#27463b"))
	Art.poly(canvas, [Vector2(36, 141), Vector2(73, 118), Vector2(128, 118), Vector2(163, 142), Vector2(145, 170), Vector2(99, 151), Vector2(53, 171)], Color("#3a6554"))
	Art.poly(canvas, [Vector2(128, 132), Vector2(163, 142), Vector2(191, 200), Vector2(153, 200), Vector2(118, 149)], Color("#4e7c67"))
	# 破碎的吉利伪装布条
	for i in 9:
		var x := 30.0 + float(i) * 17.5
		var h := 17.0 + float(i % 3) * 9.0
		var yy := 141.0 + float(i % 2) * 11.0
		Art.poly(canvas, [Vector2(x, yy), Vector2(x + 10, yy + 4), Vector2(x + 5.0 + float(i % 3), yy + h), Vector2(x - 5, yy + h - 5)], Color(["#3c6b55", "#2f5544", "#517c61"][i % 3], 0.82))
		Art.line(canvas, Vector2(x + 1, yy + 6), Vector2(x + 2, yy + h - 3), Color("#a6cfad", 0.3), 1.0)
	# 背后的长步枪（从画面下方斜向上）
	Art.line(canvas, Vector2(148, 200), Vector2(163, 28), Color("#142222"), 8.0)
	Art.line(canvas, Vector2(148, 200), Vector2(163, 28), Color("#435851"), 4.2)
	Art.line(canvas, Vector2(162, 31), Vector2(165, 8), Color("#364a44"), 5.0)
	Art.rrect(canvas, Vector2(154, 48), 11.0, 26.0, 3.0, Color("#1d302d"), Color("#9cb9aa", 0.45), 1.0)
	# 头部与兜帽：年长的男性狙击教官伊万
	_hair_short(canvas, Vector2(103, 84), 0.88, Color("#49483f"), Color("#8d8878"), 0.7)
	_face(canvas, Vector2(103, 88), 0.88, Color("#d8b391"), Color("#9b7358"), Color("#5ca89a"), Color("#393a35"), Color("#a95e59"), "serious", true)
	_beard(canvas, Vector2(103, 88), 0.88, Color("#514a3e"), 1.08)
	# 兜帽覆盖头顶与两侧
	Art.poly(canvas, [Vector2(68, 83), Vector2(70, 58), Vector2(84, 36), Vector2(121, 36), Vector2(139, 62), Vector2(139, 90), Vector2(124, 69), Vector2(99, 58), Vector2(79, 72)], Color("#2c5142"))
	Art.poly(canvas, [Vector2(84, 36), Vector2(121, 36), Vector2(131, 54), Vector2(95, 50)], Color("#466f5a"))
	Art.poly(canvas, [Vector2(70, 58), Vector2(84, 36), Vector2(90, 46), Vector2(79, 68)], Color("#58816a"))
	Art.polyline(canvas, [Vector2(84, 36), Vector2(99, 58), Vector2(124, 69), Vector2(139, 90)], Color("#9bcab0", 0.35), 1.4)
	# 拉下的面巾围在颈间，让脸部与胡须露出来
	Art.poly(canvas, [Vector2(78, 118), Vector2(103, 124), Vector2(129, 118), Vector2(137, 140), Vector2(105, 150), Vector2(75, 140)], Color("#355c4e"))
	Art.polyline(canvas, [Vector2(83, 123), Vector2(105, 128), Vector2(129, 122)], Color("#83ab93", 0.45), 1.5)
	Art.polyline(canvas, [Vector2(86, 137), Vector2(105, 142), Vector2(126, 135)], Color("#203d35", 0.45), 1.0)
	# 脸颊上的一道旧伤疤
	Art.line(canvas, Vector2(117, 92), Vector2(123, 105), Color("#a76e5c", 0.55), 1.2)
	# 披风扣与胸前的皮带
	Art.circle(canvas, Vector2(57, 155), 4.0, Color("#d6a85f"))
	Art.polyline(canvas, [Vector2(57, 155), Vector2(100, 173), Vector2(144, 159)], Color("#87643d"), 4.0)
	# 胸前的弹袋
	for i in 3:
		Art.rrect(canvas, Vector2(78 + i * 14.0, 165.0), 11.0, 17.0, 2.5, Color("#3c5f50"), Color("#839f88", 0.4), 1.0)
		Art.circle(canvas, Vector2(83.5 + i * 14.0, 167.0), 1.9, Color("#e0b56a"))
	# 握枪的右手
	Art.ellipse(canvas, Vector2(145, 150), 11.0, 8.0, Color("#2d4e41"), -0.4)
	Art.line(canvas, Vector2(146, 150), Vector2(158, 142), Color("#506f5f"), 4.0)
	# 枪械瞄具反光与光尘
	Art.circle(canvas, Vector2(158, 44), 3.5, Color("#8ffce8", 0.8))
	Art.circle(canvas, Vector2(158, 44), 7.0, Color("#8ffce8", 0.15))
	for i in 6:
		var t := fposmod(time * 0.12 + float(i) * 0.19, 1.0)
		Art.circle(canvas, Vector2(35 + i * 26.0 + sin(t * 5.0) * 6.0, 30.0 + t * 125.0), 1.4, Color("#c8ffe7", 0.55 * (1.0 - t * 0.7)))

static func _p_tank(canvas: CanvasItem, time: float) -> void:
	_bg(canvas, Color("#3b3f5e"), Color("#e5975e"), Color("#3a483d"), Vector2(150, 64), Color("#ffd495"), Color("#ffb16f"), 505)
	# 远处爆炸的橘色烟团
	for i in 3:
		Art.ellipse(canvas, Vector2(38 + i * 30, 131 - i * 9), 25.0 + i * 7.0, 15.0 + i * 3.0, Color(1.0, 0.62, 0.36, 0.10), 0.2)
	Art.poly(canvas, [Vector2(0, 200), Vector2(0, 178), Vector2(43, 171), Vector2(82, 181), Vector2(121, 171), Vector2(200, 183), Vector2(200, 200)], Color("#31483d", 0.94))
	_frame_light(canvas, Color("#ffd08b"), -1.0)
	# 履带与负重轮
	Art.rrect(canvas, Vector2(112, 186), 154.0, 30.0, 13.0, Color("#172a28"))
	Art.rrect(canvas, Vector2(112, 184), 150.0, 22.0, 10.0, Color("#29443f"), Color("#90b4a5", 0.4), 1.3)
	for i in 6:
		var wx := 44.0 + float(i) * 25.0
		Art.circle(canvas, Vector2(wx, 187), 9.0, Color("#203732"))
		Art.circle(canvas, Vector2(wx, 187), 5.0, Color("#4f7368"))
		Art.circle(canvas, Vector2(wx, 187), 2.2, Color("#d3ae70", 0.75))
		Art.arc(canvas, Vector2(wx, 187), 8.0, -2.8, -0.3, Color("#f4d29a", 0.25), 1.2)
	for i in 9:
		Art.line(canvas, Vector2(38.0 + i * 18.0, 194), Vector2(30.0 + i * 18.0, 200), Color("#101f1e", 0.7), 2.0)
	# 底盘与车体
	Art.poly(canvas, [Vector2(23, 167), Vector2(38, 132), Vector2(70, 118), Vector2(147, 115), Vector2(181, 137), Vector2(188, 165), Vector2(173, 176), Vector2(31, 177)], Color("#3d5f58"))
	Art.poly(canvas, [Vector2(38, 132), Vector2(70, 118), Vector2(147, 115), Vector2(181, 137), Vector2(152, 151), Vector2(78, 151), Vector2(47, 154)], Color("#65897b"))
	Art.poly(canvas, [Vector2(23, 167), Vector2(38, 132), Vector2(47, 154), Vector2(38, 175)], Color("#243f3a"))
	Art.poly(canvas, [Vector2(147, 115), Vector2(181, 137), Vector2(188, 165), Vector2(159, 172), Vector2(152, 151)], Color("#54796d"))
	# 装甲缝线与侧面标识
	Art.polyline(canvas, [Vector2(53, 143), Vector2(149, 141), Vector2(175, 150)], Color("#1e3430", 0.7), 1.8)
	Art.polyline(canvas, [Vector2(79, 119), Vector2(88, 146)], Color("#1e3430", 0.65), 1.5)
	Art.polyline(canvas, [Vector2(139, 116), Vector2(134, 145)], Color("#1e3430", 0.65), 1.5)
	for i in 3:
		Art.line(canvas, Vector2(68.0 + i * 7.0, 160), Vector2(75.0 + i * 7.0, 160), Color("#ffcd75", 0.7), 2.4)
	Art.rrect(canvas, Vector2(155, 156), 22.0, 7.0, 2.0, Color("#bf8b4d", 0.65))
	# 炮塔
	Art.poly(canvas, [Vector2(66, 120), Vector2(75, 93), Vector2(112, 84), Vector2(143, 95), Vector2(152, 120), Vector2(137, 131), Vector2(81, 131)], Color("#385a53"))
	Art.poly(canvas, [Vector2(75, 93), Vector2(112, 84), Vector2(143, 95), Vector2(129, 109), Vector2(94, 108), Vector2(83, 116)], Color("#6c9285"))
	Art.polyline(canvas, [Vector2(75, 93), Vector2(112, 84), Vector2(143, 95)], Color("#ffd18d", 0.55), 2.0)
	# 指挥塔/舱盖、观看窗
	Art.rrect(canvas, Vector2(84, 91), 21.0, 15.0, 4.0, Color("#26433e"), Color("#b2cbbb", 0.5), 1.2)
	Art.rrect(canvas, Vector2(79, 96), 11.0, 7.0, 2.0, Color("#ffd07d", 0.8))
	Art.circle(canvas, Vector2(94, 92), 2.6, Color("#ffce79"))
	# 主炮
	Art.line(canvas, Vector2(135, 107), Vector2(197, 88), Color("#162927"), 18.0)
	Art.line(canvas, Vector2(135, 107), Vector2(197, 88), Color("#47675f"), 11.0)
	Art.line(canvas, Vector2(137, 102), Vector2(195, 84), Color("#bad3c4", 0.55), 2.0)
	Art.rrect(canvas, Vector2(196, 88), 18.0, 16.0, 4.0, Color("#2e4b45"), Color("#ffc774", 0.45), 1.4)
	Art.circle(canvas, Vector2(198, 89), 4.0, Color("#0d1c1b"))
	# 天线与炮口烟雾
	Art.line(canvas, Vector2(78, 92), Vector2(58, 55), Color("#334d46"), 3.0)
	Art.line(canvas, Vector2(78, 92), Vector2(58, 55), Color("#b2cec0", 0.55), 1.0)
	Art.circle(canvas, Vector2(58, 54), 3.2, Color("#ffcf78", 0.75))
	for i in 4:
		var t := fposmod(time * 0.14 + float(i) * 0.2, 1.0)
		Art.ellipse(canvas, Vector2(180.0 + t * 17.0, 82.0 - t * 42.0), 10.0 + t * 22.0, 8.0 + t * 14.0, Color(0.9, 0.74, 0.58, 0.14 * (1.0 - t)), -0.2)
	# 车灯与尾部火花
	Art.circle(canvas, Vector2(181, 145), 4.0, Color("#ffd089", 0.9))
	Art.circle(canvas, Vector2(181, 145), 9.0, Color("#ffd089", 0.18))
	Art.rrect(canvas, Vector2(39, 153), 13.0, 9.0, 2.0, Color("#263f3a"))
	for i in 5:
		var t2 := fposmod(time * 0.21 + float(i) * 0.17, 1.0)
		Art.circle(canvas, Vector2(25.0 - t2 * 15.0 + sin(t2 * 4.0 + i) * 5.0, 148.0 - t2 * 28.0), 1.8, Color("#ffcd80", 0.45 * (1.0 - t2)))
	# 底部尘土
	for i in 4:
		Art.ellipse(canvas, Vector2(80 + i * 27, 197), 29.0, 7.0, Color(0.85, 0.72, 0.55, 0.13), 0.1)

static func _p_hound(canvas: CanvasItem, time: float) -> void:
	_bg(canvas, Color("#28314f"), Color("#db8055"), Color("#334639"), Vector2(164, 58), Color("#ffd38b"), Color("#ffad70"), 606)
	Art.poly(canvas, [Vector2(0, 200), Vector2(0, 172), Vector2(60, 164), Vector2(111, 176), Vector2(160, 166), Vector2(200, 178), Vector2(200, 200)], Color("#2a4038", 0.95))
	_frame_light(canvas, Color("#ffcf8d"), -1.0)
	# 机械猎犬：低伏、准备扑击的四足机体
	# 后腿
	Art.polyline(canvas, [Vector2(60, 137), Vector2(45, 153), Vector2(52, 178), Vector2(39, 191)], Color("#1f3431"), 11.0)
	Art.polyline(canvas, [Vector2(60, 137), Vector2(45, 153), Vector2(52, 178), Vector2(39, 191)], Color("#44645b"), 6.0)
	Art.circle(canvas, Vector2(45, 153), 8.0, Color("#2e4a43"))
	Art.ring(canvas, Vector2(45, 153), 8.0, Color("#a2c2b3", 0.5), 1.4)
	Art.rrect(canvas, Vector2(43, 192), 29.0, 10.0, 4.0, Color("#203632"), Color("#9bb9a9", 0.35), 1.0)
	# 前腿
	Art.polyline(canvas, [Vector2(130, 145), Vector2(145, 160), Vector2(142, 179), Vector2(152, 191)], Color("#203532"), 12.0)
	Art.polyline(canvas, [Vector2(130, 145), Vector2(145, 160), Vector2(142, 179), Vector2(152, 191)], Color("#4b6c62"), 6.5)
	Art.circle(canvas, Vector2(145, 160), 8.5, Color("#37554c"))
	Art.ring(canvas, Vector2(145, 160), 8.5, Color("#bad5c6", 0.5), 1.4)
	Art.rrect(canvas, Vector2(154, 192), 29.0, 10.0, 4.0, Color("#1d3430"), Color("#a3bfb0", 0.4), 1.0)
	# 远侧腿（画面较暗）
	Art.polyline(canvas, [Vector2(88, 143), Vector2(79, 164), Vector2(88, 189)], Color("#192c29"), 9.0)
	Art.polyline(canvas, [Vector2(141, 139), Vector2(152, 161), Vector2(160, 184)], Color("#1a2e2b"), 8.0)
	# 机体
	Art.poly(canvas, [Vector2(42, 122), Vector2(74, 98), Vector2(130, 101), Vector2(165, 121), Vector2(170, 145), Vector2(139, 160), Vector2(73, 157), Vector2(43, 146)], Color("#3c5b53"))
	Art.poly(canvas, [Vector2(63, 113), Vector2(88, 95), Vector2(134, 98), Vector2(154, 112), Vector2(126, 128), Vector2(81, 125)], Color("#668a7b"))
	Art.poly(canvas, [Vector2(42, 122), Vector2(74, 98), Vector2(81, 105), Vector2(55, 132), Vector2(70, 150), Vector2(43, 146)], Color("#29443f"))
	Art.polyline(canvas, [Vector2(74, 98), Vector2(130, 101), Vector2(165, 121)], Color("#ffd18f", 0.55), 2.2)
	# 装甲分区与编号
	Art.polyline(canvas, [Vector2(98, 101), Vector2(96, 127), Vector2(104, 155)], Color("#1d3330", 0.6), 1.8)
	Art.polyline(canvas, [Vector2(133, 101), Vector2(128, 127), Vector2(139, 158)], Color("#1d3330", 0.6), 1.8)
	Art.rrect(canvas, Vector2(117, 127), 27.0, 10.0, 2.5, Color("#233b36"), Color("#a5c0b1", 0.35), 1.0)
	Art.polyline(canvas, [Vector2(109, 126), Vector2(123, 131)], Color("#ffcf7c", 0.8), 1.6)
	# 背部传感器排与散热鳍片
	for i in 4:
		Art.line(canvas, Vector2(80.0 + i * 10.0, 97.0 - float(i % 2) * 2.0), Vector2(75.0 + i * 10.0, 78.0 - float(i % 2) * 4.0), Color("#8bafa1", 0.75), 3.0)
		Art.circle(canvas, Vector2(75.0 + i * 10.0, 77.0 - float(i % 2) * 4.0), 2.0, Color("#ffca74" if i % 2 == 0 else "#86f1e1", 0.85))
	# 头部：楔形装甲与下颚
	Art.poly(canvas, [Vector2(154, 121), Vector2(173, 106), Vector2(191, 113), Vector2(181, 133), Vector2(163, 142), Vector2(146, 133)], Color("#2a443f"))
	Art.poly(canvas, [Vector2(160, 121), Vector2(174, 108), Vector2(188, 116), Vector2(177, 125), Vector2(161, 129)], Color("#63887a"))
	Art.poly(canvas, [Vector2(170, 128), Vector2(190, 121), Vector2(199, 131), Vector2(184, 142), Vector2(166, 140)], Color("#1e3632"))
	Art.polyline(canvas, [Vector2(167, 131), Vector2(189, 124), Vector2(196, 130)], Color("#ffd28b", 0.6), 1.8)
	Art.ellipse(canvas, Vector2(179, 119), 7.0, 4.0, Color("#89f4e4", 0.9), -0.25)
	Art.ellipse(canvas, Vector2(179, 119), 11.0, 6.0, Color("#89f4e4", 0.15), -0.25)
	# 颈圈编号与天线
	Art.polyline(canvas, [Vector2(146, 133), Vector2(152, 149), Vector2(143, 158)], Color("#1d3631"), 4.0)
	Art.ellipse(canvas, Vector2(147, 138), 6.0, 2.8, Color("#ffcf78", 0.6), 0.2)
	Art.line(canvas, Vector2(60, 112), Vector2(30, 86), Color("#5d7d6f"), 2.2)
	Art.line(canvas, Vector2(60, 112), Vector2(30, 86), Color("#d1ede0", 0.55), 0.9)
	Art.circle(canvas, Vector2(30, 85), 2.6, Color("#7df2e1", 0.8))
	# 尾部机械鞭与火花
	Art.polyline(canvas, [Vector2(44, 121), Vector2(22, 108), Vector2(14, 124)], Color("#253d38"), 4.0)
	Art.circle(canvas, Vector2(14, 124), 2.2, Color("#ffcb78"))
	for i in 5:
		var t := fposmod(time * 0.18 + float(i) * 0.2, 1.0)
		Art.circle(canvas, Vector2(87.0 + i * 12.0, 84.0 - t * 27.0), 1.4, Color("#c7fff2", 0.4 * (1.0 - t)))

static func _p_medic(canvas: CanvasItem, time: float) -> void:
	_bg(canvas, Color("#387b8d"), Color("#d5e8b8"), Color("#496a53"), Vector2(150, 52), Color("#fff6ca"), Color("#b9ffd8"), 707)
	# 几道柔和晨光
	for i in 3:
		Art.poly(canvas, [Vector2(30.0 + i * 40.0, 0), Vector2(54.0 + i * 40.0, 0), Vector2(110.0 + i * 33.0, 200), Vector2(70.0 + i * 33.0, 200)], Color(1, 0.98, 0.73, 0.055))
	_frame_light(canvas, Color("#ffe4a6"), -1.0)
	# 医疗无人机悬浮在画面中央，白色医疗舱与青绿色十字
	var bob := sin(time * 1.4) * 3.0
	var o := Vector2(100, 112 + bob)
	# 下洗气流
	Art.ellipse(canvas, Vector2(100, 177), 65.0, 14.0, Color(0.74, 0.92, 0.82, 0.18), 0.0)
	Art.ellipse(canvas, Vector2(100, 170), 43.0, 8.0, Color(0.93, 1.0, 0.9, 0.13), 0.0)
	# 四个旋翼臂与旋翼
	for arm in [Vector2(-54, -20), Vector2(54, -20), Vector2(-47, 13), Vector2(47, 13)]:
		var hub: Vector2 = o + (arm as Vector2) * 1.25
		Art.line(canvas, o + Vector2(0, -6), hub, Color("#31514a"), 7.0)
		Art.line(canvas, o + Vector2(0, -6), hub, Color("#7aa294"), 3.2)
		Art.ellipse(canvas, hub + Vector2(0, -5), 33.0, 7.5, Color(0.55, 0.92, 0.8, 0.25), 0.0)
		Art.ellipse(canvas, hub + Vector2(0, -5), 25.0, 5.0, Color(0.92, 1.0, 0.9, 0.35), 0.0)
		Art.line(canvas, hub + Vector2(-29, -8), hub + Vector2(29, -2), Color(0.84, 1.0, 0.92, 0.45), 1.6)
		Art.line(canvas, hub + Vector2(-29, -2), hub + Vector2(29, -8), Color(0.84, 1.0, 0.92, 0.45), 1.6)
		Art.circle(canvas, hub + Vector2(0, -8), 5.0, Color("#31514a"))
		Art.circle(canvas, hub + Vector2(0, -8), 2.0, Color("#ffcf80", 0.7))
	# 白色医疗舱体（胶囊形）
	Art.rrect(canvas, o, 112.0, 50.0, 22.0, Color("#dfe8dc"), Color("#517f72", 0.7), 2.4)
	Art.rrect(canvas, o + Vector2(0, -12), 78.0, 16.0, 8.0, Color("#f8ffe9", 0.9))
	Art.rrect(canvas, o + Vector2(0, 15), 87.0, 12.0, 6.0, Color("#a8c7b6", 0.8))
	Art.polyline(canvas, [o + Vector2(-50, -13), o + Vector2(0, -21), o + Vector2(49, -11)], Color("#ffffff", 0.65), 2.0)
	# 机身下方的医疗胶囊
	Art.rrect(canvas, o + Vector2(0, 20), 44.0, 20.0, 9.0, Color("#8bd9b8"), Color("#e7fff2", 0.65), 1.4)
	Art.rrect(canvas, o + Vector2(0, 20), 30.0, 10.0, 5.0, Color("#c7f5dc", 0.85))
	# 青绿色十字标识
	Art.rrect(canvas, o + Vector2(-3, 0), 30.0, 7.0, 2.0, Color("#2d8c74"))
	Art.rrect(canvas, o + Vector2(-3, 0), 7.0, 27.0, 2.0, Color("#2d8c74"))
	Art.rrect(canvas, o + Vector2(-4, -1), 22.0, 3.0, 1.0, Color("#6fe0bd", 0.7))
	# 侧部传感器与舱体文字
	Art.circle(canvas, o + Vector2(44, 4), 5.5, Color("#2a4f47"))
	Art.circle(canvas, o + Vector2(44, 4), 2.6, Color("#7df2de", 0.9))
	Art.circle(canvas, o + Vector2(44, 4), 9.0, Color("#7df2de", 0.13))
	Art.circle(canvas, o + Vector2(-43, 4), 4.0, Color("#f6c46b", 0.8))
	# 顶部天线与信号灯
	Art.line(canvas, o + Vector2(-24, -25), o + Vector2(-32, -57), Color("#587f72"), 2.2)
	Art.circle(canvas, o + Vector2(-32, -59), 3.0, Color("#ffcf7a", 0.85))
	Art.line(canvas, o + Vector2(20, -25), o + Vector2(27, -48), Color("#587f72"), 2.0)
	Art.circle(canvas, o + Vector2(27, -50), 2.4, Color("#88f0dd", 0.8))
	# 扫描光束与治愈粒子
	Art.poly(canvas, [o + Vector2(-25, 31), o + Vector2(25, 31), o + Vector2(54, 83), o + Vector2(-54, 83)], Color(0.64, 1.0, 0.82, 0.13))
	Art.poly(canvas, [o + Vector2(-14, 31), o + Vector2(14, 31), o + Vector2(31, 74), o + Vector2(-31, 74)], Color(0.84, 1.0, 0.9, 0.12))
	for i in 6:
		var t := fposmod(time * 0.15 + float(i) * 0.2, 1.0)
		Art.circle(canvas, Vector2(70.0 + i * 11.0 + sin(t * 4.0 + i) * 6.0, 150.0 + t * 23.0), 1.6, Color("#d1ffe8", 0.7 * (1.0 - t)))
	# 背景中的十字医疗信标
	Art.circle(canvas, Vector2(163, 96), 17.0, Color(0.72, 1.0, 0.85, 0.14))
	Art.rrect(canvas, Vector2(164, 96), 18.0, 4.0, 1.0, Color(0.86, 1.0, 0.9, 0.72))
	Art.rrect(canvas, Vector2(164, 96), 4.0, 18.0, 1.0, Color(0.86, 1.0, 0.9, 0.72))
	# 前景暖色小花
	for i in 3:
		Art.circle(canvas, Vector2(27.0 + float(i) * 15.0, 181.0 - float(i % 2) * 5.0), 2.2, Color("#ffe49a", 0.75))

# ---------------------------------------------------------------------------
# 入口：单位 / 建筑 / AI
# ---------------------------------------------------------------------------

static func draw_unit(canvas: CanvasItem, rect: Rect2, art_id: String, time: float = 0.0) -> void:
	_set_local(canvas, rect)
	match art_id:
		"scout":
			_p_scout(canvas, time)
		"engineer":
			_p_engineer(canvas, time)
		"mgunner":
			_p_mgunner(canvas, time)
		"grenadier":
			_p_grenadier(canvas, time)
		"sniper":
			_p_sniper(canvas, time)
		"tank":
			_p_tank(canvas, time)
		"hound":
			_p_hound(canvas, time)
		"medic":
			_p_medic(canvas, time)
		_:
			_bg(canvas, Color("#2c4a4a"), Color("#b98c60"), Color("#263e35"), Vector2(140, 60), Color("#ffe1a0"), Color("#ffcf88"), 801)
			WarArt.draw_unit(canvas, Vector2(100, 112), {"art": art_id, "faction": GameData.HUMAN, "hp": 100, "max_hp": 100, "ap": 2, "name": "", "guard": false, "is_boss": false}, GameData.HUMAN, false, false, time, 1.35, false)
	_frame(canvas, Color("#f4d595"))
	_reset(canvas)

static func draw_structure(canvas: CanvasItem, rect: Rect2, st: Dictionary, player_faction: int, time: float = 0.0) -> void:
	_set_local(canvas, rect)
	var faction := int(st.get("faction", player_faction))
	var warm := faction == player_faction
	_bg(canvas, Color("#244b54") if warm else Color("#3e3559"), Color("#e0a060") if warm else Color("#c98c88"), Color("#304840"), Vector2(152, 58), Color("#ffe3a8") if warm else Color("#e6e2ff"), Color("#ffd18b") if warm else Color("#e3b8ff"), 900 + int(st.get("id", 0)))
	_frame_light(canvas, Color("#ffd08b") if warm else Color("#e0bdf2"), -1.0)
	Art.ellipse(canvas, Vector2(100, 170), 83.0, 19.0, Color(0.12, 0.18, 0.14, 0.26), 0.0)
	WarArt.draw_structure(canvas, Vector2(100, 112), st, player_faction, false, false, time, 1.46, false)
	_frame(canvas, Color("#f4d595") if warm else Color("#d7b8e8"))
	_reset(canvas)

# ---------------------------------------------------------------------------
# 战术辅助 AI「爱」
# ---------------------------------------------------------------------------

static func _ai_face(canvas: CanvasItem, c: Vector2, s: float) -> void:
	var skin := Color("#f8e7da")
	var shade := Color("#d2ada5")
	# 颈部
	Art.poly(canvas, [c + Vector2(-11, 24) * s, c + Vector2(11, 24) * s, c + Vector2(14, 48) * s, c + Vector2(-14, 48) * s], Color("#d5e2e6"))
	Art.poly(canvas, [c + Vector2(-7, 26) * s, c + Vector2(7, 26) * s, c + Vector2(8, 42) * s, c + Vector2(-8, 42) * s], Color("#e9c8bd"))
	# 脸形：柔和的下颌与尖下巴
	Art.ellipse(canvas, c + Vector2(0, 0.5) * s, 23.4 * s, 28.8 * s, skin)
	Art.poly(canvas, [c + Vector2(-23, -3) * s, c + Vector2(-21, 13) * s, c + Vector2(-13, 27) * s, c + Vector2(-3, 33) * s, c + Vector2(0, 34) * s, c + Vector2(4, 32.5) * s, c + Vector2(14, 26) * s, c + Vector2(21, 13) * s, c + Vector2(23, -3) * s], skin)
	# 右侧柔和阴影
	Art.poly(canvas, [c + Vector2(8, -27) * s, c + Vector2(21, -8) * s, c + Vector2(20, 14) * s, c + Vector2(10, 28) * s, c + Vector2(2, 33) * s, c + Vector2(9, 12) * s, c + Vector2(10, -8) * s], Color(shade, 0.38))
	Art.polyline(canvas, [c + Vector2(-19, 12) * s, c + Vector2(-12, 26) * s, c + Vector2(-2, 32.6) * s, c + Vector2(8, 28) * s], Color(skin.lightened(0.25), 0.42), 1.4 * s)
	# 腮红
	Art.ellipse(canvas, c + Vector2(-14.8, 11.5) * s, 7.2 * s, 3.8 * s, Color(1.0, 0.62, 0.64, 0.24), 0.0)
	Art.ellipse(canvas, c + Vector2(14.8, 11.5) * s, 7.2 * s, 3.8 * s, Color(1.0, 0.62, 0.64, 0.22), 0.0)
	# 眼睛：大而温柔的水蓝色
	for side in [-1.0, 1.0]:
		var sx: float = float(side)
		var ex: Vector2 = c + Vector2(sx * 10.7, -1.4) * s
		Art.ellipse(canvas, ex + Vector2(0, 0.5) * s, 8.0 * s, 5.7 * s, Color(0.47, 0.38, 0.4, 0.24))
		Art.ellipse(canvas, ex, 7.5 * s, 5.0 * s, Color("#fffdf8"))
		Art.ellipse(canvas, ex + Vector2(sx * 0.2, 0.4) * s, 4.2 * s, 4.4 * s, Color("#245d91"))
		Art.ellipse(canvas, ex + Vector2(sx * 0.2, 0.7) * s, 3.3 * s, 3.5 * s, Color("#5cc9e3"))
		Art.ellipse(canvas, ex + Vector2(sx * 0.2, 0.8) * s, 1.9 * s, 2.1 * s, Color("#13395f"))
		Art.ellipse(canvas, ex + Vector2(sx * 0.2, 0.8) * s, 0.9 * s, 1.1 * s, Color("#071a2c"))
		Art.circle(canvas, ex + Vector2(sx * 0.2 - 1.6, -1.4) * s, 1.5 * s, Color(1, 1, 1, 0.96))
		Art.circle(canvas, ex + Vector2(sx * 0.2 + 1.6, 1.5) * s, 0.75 * s, Color(1, 1, 1, 0.68))
		# 上睫毛与眼尾
		Art.polyline(canvas, [ex + Vector2(-8.4, -1.2) * s, ex + Vector2(-6.0, -4.5) * s, ex + Vector2(-1.4, -5.8) * s, ex + Vector2(3.5, -5.5) * s, ex + Vector2(7.6, -3.3) * s, ex + Vector2(10.0, -5.0) * s], Color("#2b3a4a", 0.96), 1.7 * s)
		Art.line(canvas, ex + Vector2(7.0, -3.8) * s, ex + Vector2(10.4, -6.2) * s, Color("#2b3a4a", 0.9), 1.3 * s)
		# 下眼睑
		Art.arc(canvas, ex + Vector2(0, 1.0) * s, 7.2 * s, 0.28, PI - 0.28, Color(0.43, 0.36, 0.38, 0.32), 0.9 * s)
		# 眉毛：纤细的银蓝
		Art.polyline(canvas, [ex + Vector2(-8.2, -9.6) * s, ex + Vector2(-2.2, -11.2) * s, ex + Vector2(4.4, -10.8) * s, ex + Vector2(8.6, -9.0) * s], Color("#98b0bd", 0.95), 1.8 * s)
	# 鼻子
	Art.polyline(canvas, [c + Vector2(-0.4, -1.0) * s, c + Vector2(-1.8, 7.2) * s, c + Vector2(0.9, 8.4) * s], Color(shade, 0.5), 1.2 * s)
	Art.ellipse(canvas, c + Vector2(0.3, 9.0) * s, 2.5 * s, 0.9 * s, Color(shade, 0.22), 0.0)
	# 微笑的嘴唇
	Art.polyline(canvas, [c + Vector2(-7.0, 17.8) * s, c + Vector2(-2.4, 19.8) * s, c + Vector2(2.6, 19.6) * s, c + Vector2(7.4, 17.2) * s], Color("#bf707b", 0.95), 1.8 * s)
	Art.polyline(canvas, [c + Vector2(-3.0, 21.0) * s, c + Vector2(0.3, 21.8) * s, c + Vector2(3.5, 20.8) * s], Color("#f4b6b5", 0.55), 1.0 * s)
	Art.ellipse(canvas, c + Vector2(0, 22.2) * s, 2.8 * s, 0.8 * s, Color(shade, 0.22), 0.0)

static func _p_ai(canvas: CanvasItem, time: float) -> void:
	# 数字式清晨水色背景
	_bg(canvas, Color("#0f4d5c"), Color("#6bd9c1"), Color("#1e4e55"), Vector2(146, 46), Color("#f2ffef"), Color("#adffe7"), 777, false)
	# 环形数据界面与悬浮界面
	for i in 3:
		Art.ring(canvas, Vector2(100, 88), 61.0 + float(i) * 4.0 + sin(time * 0.6 + float(i)) * 1.2, Color(0.74, 1.0, 0.95, 0.16 - float(i) * 0.035), 1.6)
		for k in 3:
			var a := -2.7 + float(k) * 1.75 + time * 0.04
			Art.line(canvas, Vector2(100, 88) + Vector2(cos(a), sin(a)) * 63.0, Vector2(100, 88) + Vector2(cos(a), sin(a)) * 69.0, Color(0.86, 1.0, 0.95, 0.38), 1.6)
	for i in 3:
		var bx := 19.0 + float(i) * 70.0
		var by := 22.0 + float(i % 2) * 6.0
		Art.rrect(canvas, Vector2(bx + 34.0, by), 54.0, 25.0, 4.0, Color(0.05, 0.16, 0.17, 0.35), Color(0.67, 1.0, 0.93, 0.38), 1.0)
		Art.line(canvas, Vector2(bx + 15.0, by + 5.0), Vector2(bx + 52.0, by + 5.0), Color(0.8, 1.0, 0.94, 0.34), 1.2)
		Art.circle(canvas, Vector2(bx + 12.0, by), 2.2, Color("#aefced"))
	_frame_light(canvas, Color("#b6ffed"), 1.0)
	# 头部周围的深色柔光，让银白长发更醒目
	Art.ellipse(canvas, Vector2(100, 88), 56.0, 60.0, Color(0.04, 0.18, 0.2, 0.36), 0.0)
	# 背后的长发（银白，带浅蓝阴影）
	var back_hair: Array = [Vector2(100, 29), Vector2(75, 32), Vector2(56, 45), Vector2(45, 73), Vector2(38, 110), Vector2(30, 146), Vector2(23, 181), Vector2(47, 191), Vector2(62, 174), Vector2(68, 138), Vector2(73, 104), Vector2(80, 72), Vector2(120, 72), Vector2(128, 104), Vector2(133, 138), Vector2(139, 174), Vector2(154, 191), Vector2(178, 181), Vector2(170, 146), Vector2(161, 110), Vector2(154, 73), Vector2(144, 45), Vector2(125, 32)]
	Art.poly(canvas, back_hair, Color("#e9f3f4", 0.99))
	Art.polyline(canvas, back_hair, Color("#84a1ad", 0.6), 1.6, true)
	Art.poly(canvas, [Vector2(71, 48), Vector2(54, 78), Vector2(47, 116), Vector2(39, 158), Vector2(29, 180), Vector2(48, 187), Vector2(61, 164), Vector2(65, 126), Vector2(68, 91), Vector2(78, 62)], Color("#bed4dc", 0.78))
	Art.poly(canvas, [Vector2(129, 48), Vector2(146, 78), Vector2(153, 116), Vector2(162, 158), Vector2(171, 180), Vector2(153, 187), Vector2(140, 164), Vector2(136, 126), Vector2(132, 91), Vector2(122, 62)], Color("#c6dbe2", 0.72))
	Art.polyline(canvas, [Vector2(62, 62), Vector2(48, 104), Vector2(43, 148), Vector2(32, 174)], Color("#ffffff", 0.7), 1.8)
	Art.polyline(canvas, [Vector2(139, 64), Vector2(153, 104), Vector2(158, 148), Vector2(169, 174)], Color("#ffffff", 0.62), 1.8)
	# 肩部与白色高领制服
	Art.poly(canvas, [Vector2(25, 200), Vector2(41, 161), Vector2(76, 140), Vector2(124, 140), Vector2(159, 161), Vector2(175, 200)], Color("#e8f2f2"))
	Art.poly(canvas, [Vector2(41, 161), Vector2(76, 140), Vector2(100, 150), Vector2(124, 140), Vector2(159, 161), Vector2(143, 180), Vector2(100, 164), Vector2(57, 181)], Color("#fbfefd", 0.98))
	Art.poly(canvas, [Vector2(25, 200), Vector2(41, 161), Vector2(57, 181), Vector2(51, 200)], Color("#2e5661", 0.95))
	Art.poly(canvas, [Vector2(175, 200), Vector2(159, 161), Vector2(143, 180), Vector2(149, 200)], Color("#294b57", 0.95))
	Art.line(canvas, Vector2(43, 168), Vector2(57, 188), Color("#68f0e1", 0.65), 1.8)
	Art.line(canvas, Vector2(154, 168), Vector2(142, 188), Color("#68f0e1", 0.65), 1.8)
	Art.line(canvas, Vector2(53, 195), Vector2(119, 195), Color("#b1cdd3", 0.55), 1.3)
	# 高领
	Art.poly(canvas, [Vector2(78, 126), Vector2(122, 126), Vector2(134, 148), Vector2(100, 158), Vector2(66, 148)], Color("#f6fcfb"))
	Art.polyline(canvas, [Vector2(80, 129), Vector2(100, 139), Vector2(120, 129)], Color("#a7c2c9", 0.75), 1.3)
	Art.polyline(canvas, [Vector2(84, 135), Vector2(100, 145), Vector2(116, 135)], Color("#55d9cf", 0.8), 1.8)
	# 胸前能量核心
	Art.polyline(canvas, [Vector2(74, 162), Vector2(100, 176), Vector2(126, 162)], Color("#4ae4d6", 0.92), 3.0)
	Art.polyline(canvas, [Vector2(82, 169), Vector2(100, 178), Vector2(118, 169)], Color("#ecfffb", 0.72), 1.2)
	Art.circle(canvas, Vector2(100, 178), 4.8, Color("#6efbe8", 0.95))
	Art.circle(canvas, Vector2(100, 178), 10.5, Color("#6efbe8", 0.16))
	Art.rrect(canvas, Vector2(100, 190), 17.0, 6.0, 2.0, Color("#c6dde2"), Color("#8db1b8", 0.6), 1.0)
	# 脸
	_ai_face(canvas, Vector2(100, 80), 0.95)
	# 脸侧的两缕长发
	var left_lock: Array = [Vector2(72, 58), Vector2(63, 80), Vector2(59, 113), Vector2(63, 150), Vector2(50, 186), Vector2(64, 180), Vector2(74, 148), Vector2(77, 113), Vector2(82, 82)]
	Art.poly(canvas, left_lock, Color("#f1f8f8", 0.98))
	Art.poly(canvas, [Vector2(67, 80), Vector2(64, 114), Vector2(66, 146), Vector2(56, 178), Vector2(63, 176), Vector2(72, 146), Vector2(73, 113), Vector2(77, 84)], Color("#bdd3db", 0.7))
	Art.polyline(canvas, left_lock, Color("#8ca7b0", 0.58), 1.2, true)
	Art.polyline(canvas, [Vector2(70, 70), Vector2(64, 105), Vector2(65, 142), Vector2(57, 174)], Color(1, 1, 1, 0.75), 1.5)
	var right_lock: Array = [Vector2(128, 58), Vector2(137, 80), Vector2(141, 113), Vector2(137, 150), Vector2(150, 186), Vector2(136, 180), Vector2(126, 148), Vector2(123, 113), Vector2(118, 82)]
	Art.poly(canvas, right_lock, Color("#f1f8f8", 0.98))
	Art.poly(canvas, [Vector2(133, 80), Vector2(136, 114), Vector2(134, 146), Vector2(144, 178), Vector2(137, 176), Vector2(128, 146), Vector2(127, 113), Vector2(123, 84)], Color("#c5dae1", 0.68))
	Art.polyline(canvas, right_lock, Color("#8ca7b0", 0.58), 1.2, true)
	Art.polyline(canvas, [Vector2(130, 70), Vector2(136, 105), Vector2(135, 142), Vector2(143, 174)], Color(1, 1, 1, 0.7), 1.5)
	# 刘海：从右侧分开，柔和地扫过额头
	var bang1: Array = [Vector2(103, 42), Vector2(90, 45), Vector2(77, 55), Vector2(70, 68), Vector2(78, 70), Vector2(89, 58), Vector2(100, 51)]
	Art.poly(canvas, bang1, Color("#fbfdfc", 0.98))
	Art.polyline(canvas, [Vector2(100, 48), Vector2(89, 54), Vector2(80, 66)], Color("#bdd1d9", 0.68), 1.3)
	Art.polyline(canvas, bang1, Color("#91abb4", 0.5), 1.0, true)
	var bang2: Array = [Vector2(104, 43), Vector2(114, 46), Vector2(125, 56), Vector2(132, 69), Vector2(124, 72), Vector2(115, 59), Vector2(106, 52)]
	Art.poly(canvas, bang2, Color("#fafdfc", 0.98))
	Art.polyline(canvas, [Vector2(108, 49), Vector2(118, 57), Vector2(125, 69)], Color("#bdd1d9", 0.62), 1.2)
	Art.polyline(canvas, bang2, Color("#91abb4", 0.5), 1.0, true)
	var bang3: Array = [Vector2(103, 42), Vector2(96, 50), Vector2(92, 61), Vector2(95, 70), Vector2(102, 58), Vector2(106, 49)]
	Art.poly(canvas, bang3, Color("#ffffff", 0.92))
	Art.polyline(canvas, [Vector2(102, 48), Vector2(97, 58), Vector2(96, 67)], Color("#c7d8de", 0.55), 1.0)
	# 头顶发丝高光与冷色阴影
	Art.polyline(canvas, [Vector2(74, 58), Vector2(82, 39), Vector2(103, 29), Vector2(127, 39), Vector2(136, 58)], Color("#ffffff", 0.78), 2.2)
	Art.polyline(canvas, [Vector2(82, 45), Vector2(103, 35), Vector2(124, 43)], Color("#ffffff", 0.48), 1.4)
	Art.polyline(canvas, [Vector2(80, 61), Vector2(88, 45), Vector2(102, 38)], Color("#a9c7d1", 0.5), 1.2)
	# 银白发饰，形如一弯月光
	Art.arc(canvas, Vector2(76, 51), 9.0, -1.0, 1.65, Color("#f8ffff", 0.95), 2.6)
	Art.circle(canvas, Vector2(75, 59), 2.6, Color("#6ff4e4", 0.95))
	Art.circle(canvas, Vector2(75, 59), 6.2, Color("#6ff4e4", 0.18))
	# 耳边通讯器
	Art.circle(canvas, Vector2(133, 84), 6.4, Color("#eef9f8"))
	Art.ring(canvas, Vector2(133, 84), 6.4, Color("#9dc4c7", 0.85), 1.0)
	Art.circle(canvas, Vector2(134, 84), 3.1, Color("#54e8da", 0.92))
	Art.circle(canvas, Vector2(134, 84), 6.5, Color("#69f5e3", 0.15))
	Art.polyline(canvas, [Vector2(130, 90), Vector2(120, 102), Vector2(110, 104)], Color("#eefaf8", 0.85), 1.9)
	Art.circle(canvas, Vector2(109, 104), 2.0, Color("#d7fffa"))
	# 额前细发与面部反光
	Art.polyline(canvas, [Vector2(80, 57), Vector2(86, 48), Vector2(99, 41)], Color("#ffffff", 0.55), 1.2)
	Art.ellipse(canvas, Vector2(74, 88), 7.8, 3.0, Color(1.0, 0.68, 0.7, 0.22), 0.1)
	Art.ellipse(canvas, Vector2(128, 88), 7.8, 3.0, Color(1.0, 0.68, 0.7, 0.20), -0.1)
	# 发尾的暖光与细小数字粒子
	for i in 8:
		var t := fposmod(time * 0.1 + float(i) * 0.16, 1.0)
		Art.circle(canvas, Vector2(30.0 + float(i) * 22.0 + sin(t * 5.0 + i) * 8.0, 150.0 - t * 70.0), 1.5, Color("#dbfff9", 0.55 * (1.0 - t)))
	for i in 4:
		Art.line(canvas, Vector2(18.0 + float(i) * 46.0, 169.0 + float(i % 2) * 7.0), Vector2(31.0 + float(i) * 46.0, 169.0 + float(i % 2) * 7.0), Color(0.77, 1.0, 0.95, 0.25), 1.2)

static func draw_ai(canvas: CanvasItem, rect: Rect2, time: float = 0.0) -> void:
	_set_local(canvas, rect)
	_p_ai(canvas, time)
	_frame(canvas, Color("#9ff5e6"))
	_reset(canvas)

class_name PortraitArt
extends RefCounted
## 厚涂电影感兵种立绘与战术辅助 AI「爱」的肖像：硬朗轮廓、冷暖对撞、工业背景与程序化笔触。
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
		_far_industry(canvas, rng, accent)
	# 地平线暖雾
	Art.ellipse(canvas, Vector2(96, 164), 92.0, 19.0, Color(accent, 0.20), 0.0)
	Art.ellipse(canvas, Vector2(150, 178), 80.0, 15.0, Color(0.09, 0.22, 0.19, 0.26), 0.0)
	# 厚重的暗部与光照方向：让远景真正退到人物后面
	Art.poly(canvas, [Vector2(0, 0), Vector2(200, 0), Vector2(200, 26), Vector2(145, 16), Vector2(72, 30), Vector2(0, 18)], Color(0.02, 0.06, 0.075, 0.18))
	Art.poly(canvas, [Vector2(0, 154), Vector2(38, 168), Vector2(70, 200), Vector2(0, 200)], Color(0.02, 0.06, 0.06, 0.22))
	Art.poly(canvas, [Vector2(200, 148), Vector2(164, 165), Vector2(131, 200), Vector2(200, 200)], Color(0.025, 0.065, 0.07, 0.24))
	# 笔触、飞溅与小颗粒
	for i in 36:
		var p2 := Vector2(rng.randf_range(4, 196), rng.randf_range(4, 196))
		var col2 := Color(1.0, 0.92, 0.75, 0.06) if i % 2 == 0 else Color(0.05, 0.13, 0.12, 0.09)
		Art.ellipse(canvas, p2, rng.randf_range(8.0, 30.0), rng.randf_range(1.2, 3.4), col2, rng.randf_range(-0.3, 0.3))
		if i % 6 == 0:
			Art.ellipse(canvas, p2 + Vector2(3.0, -1.2), rng.randf_range(5.0, 18.0), rng.randf_range(0.7, 1.6), Color(accent.lightened(0.25), 0.12), rng.randf_range(-0.4, 0.4))
	for i in 20:
		var dp := Vector2(rng.randf_range(5, 195), rng.randf_range(8, 150))
		Art.circle(canvas, dp, rng.randf_range(0.8, 1.9), Color([accent, Color("#fff7df"), Color("#a9f4e7")][i % 3], 0.32))

static func _far_industry(canvas: CanvasItem, rng: RandomNumberGenerator, accent: Color) -> void:
	# 人类远征军的工业剪影：烟囱、管桥、吊臂与线缆，和精灵废墟叠成双城式的层次。
	var base_y := 168.0
	var shadow := Color("#1b302f")
	var mid := Color("#2c4642")
	# 左侧烟囱与厂房
	Art.poly(canvas, [Vector2(2, base_y), Vector2(2, 148), Vector2(10, 148), Vector2(10, 128), Vector2(15, 128), Vector2(15, 148), Vector2(29, 148), Vector2(29, base_y)], shadow)
	Art.poly(canvas, [Vector2(10, 128), Vector2(15, 128), Vector2(15, 137), Vector2(10, 137)], Color(accent, 0.18))
	Art.line(canvas, Vector2(6, 148), Vector2(6, 100), Color("#1b302f"), 2.2)
	Art.line(canvas, Vector2(6, 100), Vector2(2, 87), Color("#1b302f"), 2.0)
	Art.line(canvas, Vector2(6, 112), Vector2(16, 104), Color("#2a4541"), 1.7)
	# 右侧吊臂、桁架与管道
	Art.poly(canvas, [Vector2(170, base_y), Vector2(170, 143), Vector2(180, 143), Vector2(180, 152), Vector2(196, 152), Vector2(196, base_y)], mid)
	Art.line(canvas, Vector2(176, 146), Vector2(188, 106), Color("#1b302f"), 2.4)
	Art.line(canvas, Vector2(188, 106), Vector2(196, 100), Color("#1b302f"), 1.8)
	Art.line(canvas, Vector2(184, 119), Vector2(176, 109), Color("#1b302f"), 1.4)
	Art.line(canvas, Vector2(186, 112), Vector2(197, 113), Color("#2d4844"), 1.0)
	Art.line(canvas, Vector2(188, 106), Vector2(186, 144), Color("#3a5650"), 1.1)
	# 管道与烟
	Art.polyline(canvas, [Vector2(0, 174), Vector2(33, 170), Vector2(33, 137), Vector2(58, 137), Vector2(58, 160)], Color("#223a38", 0.8), 2.1)
	Art.polyline(canvas, [Vector2(194, 172), Vector2(161, 168), Vector2(161, 142), Vector2(139, 142), Vector2(139, 160)], Color("#314843", 0.75), 1.8)
	for i in 5:
		var sx := 8.0 + float(i) * 3.8
		Art.circle(canvas, Vector2(sx - float(i) * 1.2, 93.0 - float(i) * 5.0), 3.6 + float(i) * 1.3, Color(accent.lightened(0.22), 0.055 - float(i) * 0.007))
	for i in 4:
		Art.line(canvas, Vector2(116.0 + float(i) * 12.0, 78.0 + float(i % 2) * 3.0), Vector2(116.0 + float(i) * 12.0 + rng.randf_range(-2, 2), 122.0), Color(0.08, 0.14, 0.14, 0.30), 0.8)
	# 几盏远处灯火
	for i in 4:
		Art.circle(canvas, Vector2(rng.randf_range(8, 192), rng.randf_range(138, 156)), rng.randf_range(0.7, 1.3), Color(accent.lightened(0.25), 0.46))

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

static func _frame(canvas: CanvasItem, accent: Color, light_side: float = -1.0) -> void:
	Art.rrect(canvas, Vector2(100, 100), 198.0, 198.0, 7.0, Color.TRANSPARENT, Color(accent, 0.62), 2.0)
	Art.rrect(canvas, Vector2(100, 100), 192.0, 192.0, 5.0, Color.TRANSPARENT, Color(1, 0.96, 0.84, 0.16), 1.0)
	# 双城风格底片式色阶：一侧暖、一侧冷，底部压暗，突出脸部与装备的反光。
	var ls := -1.0
	if light_side > 0.0:
		ls = 1.0
	var key_col := Color(1.0, 0.78, 0.46) if ls < 0.0 else Color(0.63, 0.92, 1.0)
	var shadow_col := Color(0.04, 0.16, 0.20) if ls < 0.0 else Color(0.36, 0.18, 0.12)
	Art.poly(canvas, [Vector2(0, 0), Vector2(52, 0), Vector2(18, 126), Vector2(0, 154)], Color(key_col, 0.055))
	Art.poly(canvas, [Vector2(156, 0), Vector2(200, 0), Vector2(200, 104), Vector2(188, 94)], Color(shadow_col, 0.10))
	for i in 5:
		var t := float(i) / 4.0
		Art.ellipse(canvas, Vector2(0, 200), 34.0 + t * 15.0, 22.0 + t * 8.0, Color(0.025, 0.07, 0.075, 0.055 + t * 0.04), 0.0)
		Art.ellipse(canvas, Vector2(200, 200), 32.0 + t * 15.0, 24.0 + t * 8.0, Color(0.025, 0.07, 0.075, 0.055 + t * 0.04), 0.0)
	Art.ellipse(canvas, Vector2(ls * 8.0, 20.0), 30.0, 24.0, Color(key_col, 0.07), 0.0)
	Art.ellipse(canvas, Vector2(-ls * 200.0, 10.0), 38.0, 28.0, Color(shadow_col, 0.14), 0.0)
	# 粗粝的刷痕、刮痕与厚涂亮边
	var rng := RandomNumberGenerator.new()
	rng.seed = 7307
	for i in 48:
		var p := Vector2(rng.randf_range(4, 196), rng.randf_range(4, 196))
		var rx := rng.randf_range(6.0, 28.0)
		var ry := rng.randf_range(0.5, 2.3)
		var col := Color(1.0, 0.94, 0.8, 0.05) if i % 2 == 0 else Color(0.03, 0.11, 0.12, 0.06)
		Art.ellipse(canvas, p, rx, ry, col, rng.randf_range(-0.8, 0.8))
		if i % 5 == 0:
			Art.line(canvas, p, p + Vector2(rx * 0.9, -ry * 1.5), Color(1.0, 0.9, 0.72, 0.15), 0.7)
	for i in 11:
		var a := Vector2(rng.randf_range(6, 190), rng.randf_range(6, 190))
		var b := a + Vector2(rng.randf_range(7, 34), rng.randf_range(-8, 5))
		Art.line(canvas, a, b, Color(0.04, 0.08, 0.08, 0.10), rng.randf_range(0.7, 1.8))
	for i in 7:
		var cpos := Vector2(rng.randf_range(8, 192), rng.randf_range(8, 180))
		var ccol := Color(1.0, 0.88, 0.62, 0.42) if i % 2 == 0 else Color(0.56, 0.94, 0.88, 0.30)
		Art.circle(canvas, cpos, rng.randf_range(0.5, 1.3), ccol)
	# 边角厚涂高光：只压边缘，不盖住脸部。
	Art.polyline(canvas, [Vector2(4, 150), Vector2(4, 34), Vector2(28, 6)], Color(key_col, 0.25), 1.6)
	Art.polyline(canvas, [Vector2(196, 36), Vector2(191, 118)], Color(key_col.lightened(0.18), 0.16), 1.0)

# ---------------------------------------------------------------------------
# 人物基础部件
# ---------------------------------------------------------------------------

static func _face(canvas: CanvasItem, c: Vector2, s: float, skin: Color, shade: Color, eye: Color, brow: Color, lip: Color, mouth_mode: String = "calm", stubble: bool = false, feminine: bool = false, light_side: float = -1.0) -> void:
	# 更接近精雕插画的人脸：更小的眼睛、明确的眉骨/颧骨/下颌切面，
	# 以及冷阴影与暖高光两层光色。女性干员保留柔和一些的眼型与睫毛。
	var ls := -1.0
	if light_side > 0.0:
		ls = 1.0
	var eye_scale := 0.95 if feminine else 0.83
	var lash_w := 1.2 if feminine else 0.72
	# 颈部：喉部与下颌投影
	Art.poly(canvas, [c + Vector2(-12, 24) * s, c + Vector2(12, 24) * s, c + Vector2(16, 54) * s, c + Vector2(-16, 54) * s], shade.darkened(0.16))
	Art.poly(canvas, [c + Vector2(-8, 25) * s, c + Vector2(6, 25) * s, c + Vector2(7, 47) * s, c + Vector2(-8, 47) * s], skin.darkened(0.10))
	Art.ellipse(canvas, c + Vector2(0, 37) * s, 17.0 * s, 7.5 * s, Color(shade.darkened(0.25), 0.42))
	Art.line(canvas, c + Vector2(-9, 25) * s, c + Vector2(-5, 47) * s, Color(shade, 0.52), 1.1 * s)
	Art.line(canvas, c + Vector2(9, 25) * s, c + Vector2(8, 45) * s, Color(shade.darkened(0.12), 0.45), 1.0 * s)
	# 耳朵与内耳结构
	for side in [-1.0, 1.0]:
		var esx := float(side)
		var ear_c: Vector2 = c + Vector2(esx * 25.5, 3.5) * s
		Art.ellipse(canvas, ear_c, 5.2 * s, 9.5 * s, skin.darkened(0.05) if esx < 0.0 else shade, esx * 0.12)
		Art.ellipse(canvas, ear_c + Vector2(esx * 0.8, 1.2) * s, 2.1 * s, 5.2 * s, Color(shade.darkened(0.1), 0.38), esx * 0.1)
		Art.arc(canvas, ear_c + Vector2(esx * 0.4, 1.0) * s, 3.2 * s, -1.2 if esx > 0.0 else -2.0, 0.2 if esx > 0.0 else 1.2, Color(shade.lightened(0.18), 0.40), 0.8 * s)
	# 面部基底
	Art.ellipse(canvas, c + Vector2(0, 0.5) * s, 24.2 * s, 30.7 * s, skin)
	Art.poly(canvas, [c + Vector2(-24.0, -3.0) * s, c + Vector2(-22.0, 16.0) * s, c + Vector2(-13.0, 30.0) * s, c + Vector2(0, 35.0) * s, c + Vector2(13.0, 30.0) * s, c + Vector2(22.0, 16.0) * s, c + Vector2(24.0, -3.0) * s], skin)
	# 右侧冷阴影、下颌切面与颧骨凹陷
	Art.poly(canvas, [c + Vector2(8, -29) * s, c + Vector2(23, -6) * s, c + Vector2(20, 18) * s, c + Vector2(8, 31) * s, c + Vector2(0, 34) * s, c + Vector2(9, 10) * s, c + Vector2(10, -10) * s], Color(shade, 0.54))
	Art.poly(canvas, [c + Vector2(19, 0) * s, c + Vector2(22, 15) * s, c + Vector2(13, 29) * s, c + Vector2(8, 30) * s, c + Vector2(13, 14) * s, c + Vector2(14, 1) * s], Color(shade.darkened(0.12), 0.38))
	Art.poly(canvas, [c + Vector2(12, -27) * s, c + Vector2(23, -9) * s, c + Vector2(20, 4) * s, c + Vector2(13, -2) * s], Color(shade.darkened(0.16), 0.22))
	Art.ellipse(canvas, c + Vector2(12, 11) * s, 6.0 * s, 8.0 * s, Color(shade, 0.25), -0.3)
	Art.ellipse(canvas, c + Vector2(-12, 12) * s, 6.2 * s, 8.5 * s, Color(shade, 0.12), 0.3)
	Art.polyline(canvas, [c + Vector2(20.0, -1.0) * s, c + Vector2(19.3, 12.0) * s, c + Vector2(14.0, 27.0) * s], Color(shade.darkened(0.25), 0.38), 1.2 * s)
	# 受光侧：额角、颧骨与鼻梁的暖色厚涂
	Art.ellipse(canvas, c + Vector2(ls * 11.0, -15.0) * s, 10.0 * s, 8.0 * s, Color(skin.lightened(0.22), 0.27), ls * 0.25)
	Art.ellipse(canvas, c + Vector2(ls * 13.5, 10.5) * s, 7.0 * s, 2.6 * s, Color(skin.lightened(0.34), 0.34), ls * 0.35)
	Art.ellipse(canvas, c + Vector2(ls * 5.0, 30.0) * s, 6.2 * s, 2.4 * s, Color(skin.lightened(0.28), 0.25), 0.0)
	Art.ellipse(canvas, c + Vector2(-5.0, 4.0) * s, 2.6 * s, 3.0 * s, Color(skin.lightened(0.38), 0.18), 0.0)
	# 暖色面颊红晕、髭须阴影与皮肤颗粒
	Art.ellipse(canvas, c + Vector2(-14, 14) * s, 8.0 * s, 4.0 * s, Color(0.96, 0.58, 0.52, 0.13), -0.1)
	Art.ellipse(canvas, c + Vector2(14, 14) * s, 7.5 * s, 3.8 * s, Color(0.94, 0.54, 0.48, 0.09), 0.1)
	if stubble:
		Art.ellipse(canvas, c + Vector2(0, 15.3) * s, 8.0 * s, 2.4 * s, Color(shade.darkened(0.32), 0.20), 0.0)
		Art.ellipse(canvas, c + Vector2(0, 30.0) * s, 9.5 * s, 5.0 * s, Color(shade.darkened(0.28), 0.20), 0.0)
	for k in 5:
		var sp: Vector2 = c + Vector2(-17.0 + float(k) * 8.0, -12.0 + float(k % 3) * 9.0) * s
		Art.ellipse(canvas, sp, 3.2 * s, 1.0 * s, Color(skin.lightened(0.28), 0.10), -0.35)
	# 眼睛
	for side in [-1.0, 1.0]:
		var sx: float = float(side)
		var ex: Vector2 = c + Vector2(sx * 10.8, -2.0) * s
		var ew := 6.9 * eye_scale * s
		var eh := 4.15 * eye_scale * s
		# 眼窝阴影与眉骨投影
		Art.ellipse(canvas, ex + Vector2(-sx * 0.3, -0.8) * s, ew * 1.22, eh * 1.55, Color(shade.darkened(0.12), 0.26), sx * 0.10)
		Art.ellipse(canvas, ex + Vector2(0, -3.1) * s, ew * 1.28, eh * 0.58, Color(shade.darkened(0.18), 0.24), sx * 0.08)
		# 眼白：用杏仁形而非圆形，眼裂更窄，避免夸张的卡通瞪眼。
		var eye_pts: Array = [
			ex + Vector2(-ew, 0.25 * s), ex + Vector2(-ew * 0.55, -eh * 0.68), ex + Vector2(0, -eh * 0.94),
			ex + Vector2(ew * 0.55, -eh * 0.68), ex + Vector2(ew, 0.15 * s), ex + Vector2(ew * 0.52, eh * 0.72),
			ex + Vector2(0, eh * 0.90), ex + Vector2(-ew * 0.52, eh * 0.66)
		]
		Art.poly(canvas, eye_pts, Color("#dcccb8"))
		Art.poly(canvas, [ex + Vector2(-ew * 0.92, -eh * 0.15), ex + Vector2(-ew * 0.52, -eh * 0.68), ex + Vector2(0, -eh * 0.94), ex + Vector2(ew * 0.55, -eh * 0.68), ex + Vector2(ew * 0.92, -eh * 0.12), ex + Vector2(0, -eh * 0.25)], Color(0.12, 0.1, 0.09, 0.34))
		Art.ellipse(canvas, ex + Vector2(-sx * ew * 0.76, 0.2 * s), ew * 0.28, eh * 0.55, Color(shade, 0.22), sx * 0.18)
		# 虹膜与瞳孔：上眼睑压住虹膜顶部，眼神更沉静。
		var iris_r := 2.85 * eye_scale * s
		Art.ellipse(canvas, ex + Vector2(0, 0.28 * s), iris_r * 1.04, iris_r * 1.06, Color(eye.darkened(0.52), 0.98))
		Art.ellipse(canvas, ex + Vector2(0, 0.28 * s), iris_r * 0.82, iris_r * 0.84, eye)
		Art.ellipse(canvas, ex + Vector2(0, 0.28 * s), iris_r * 0.47, iris_r * 0.50, Color(0.04, 0.05, 0.06))
		Art.circle(canvas, ex + Vector2(ls * 0.9, -0.65) * s, 0.72 * s, Color(1, 1, 1, 0.93))
		Art.circle(canvas, ex + Vector2(-ls * 0.95, 1.0) * s, 0.38 * s, Color(1, 1, 1, 0.40))
		# 上眼睑、褶线、下睑、皮肤罩染与卧蚕
		Art.polyline(canvas, [ex + Vector2(-ew * 1.05, -eh * 0.15) * s, ex + Vector2(-ew * 0.7, -eh * 0.85) * s, ex + Vector2(0, -eh * 1.08) * s, ex + Vector2(ew * 0.7, -eh * 0.80) * s, ex + Vector2(ew * 1.02, -eh * 0.08) * s], Color(0.10, 0.075, 0.065, 0.96), 1.65 * s)
		Art.polyline(canvas, [ex + Vector2(-ew * 0.82, -eh * 1.32) * s, ex + Vector2(0, -eh * 1.72) * s, ex + Vector2(ew * 0.82, -eh * 1.22) * s], Color(shade, 0.40), 0.95 * s)
		Art.ellipse(canvas, ex + Vector2(0, -eh * 1.22) * s, ew * 1.15, eh * 0.52, Color(shade, 0.20), sx * 0.12)
		Art.polyline(canvas, [ex + Vector2(-ew * 0.72, eh * 0.92) * s, ex + Vector2(0, eh * 1.18) * s, ex + Vector2(ew * 0.72, eh * 0.88) * s], Color(shade.darkened(0.05), 0.50), 0.8 * s)
		Art.ellipse(canvas, ex + Vector2(0, eh * 1.62) * s, ew * 0.78, eh * 0.38, Color(shade, 0.22), sx * 0.12)
		# 睫毛
		Art.line(canvas, ex + Vector2(sx * ew * 0.96, -eh * 0.12) * s, ex + Vector2(sx * ew * 1.26, -eh * 0.62) * s, Color(0.1, 0.08, 0.07, 0.9), lash_w * s)
		if feminine:
			Art.line(canvas, ex + Vector2(sx * ew * 0.72, -eh * 0.56) * s, ex + Vector2(sx * ew * 1.0, -eh * 0.98) * s, Color(0.1, 0.08, 0.07, 0.75), 0.9 * s)
		# 有棱角的眉毛：男性眉压低并向太阳穴挑起，女性保留柔和弧度。
		var brow_w := 2.5 if not feminine else 1.75
		var inner_y := -8.0 if not feminine else -8.35
		var mid_y := -9.15 if not feminine else -10.1
		var outer_y := -10.2 if not feminine else -9.45
		Art.polyline(canvas, [ex + Vector2(-sx * 8.4, inner_y) * s, ex + Vector2(-sx * 2.6, mid_y) * s, ex + Vector2(sx * 3.2, mid_y - 0.4) * s, ex + Vector2(sx * 8.7, outer_y) * s], brow, brow_w * s)
		Art.polyline(canvas, [ex + Vector2(-sx * 6.8, inner_y - 0.9) * s, ex + Vector2(sx * 0.2, mid_y - 1.1) * s, ex + Vector2(sx * 7.4, outer_y - 0.25) * s], Color(brow.lightened(0.26), 0.26), 0.8 * s)
		if not feminine:
			for bk in 3:
				var bp: Vector2 = ex + Vector2(sx * (-5.5 + float(bk) * 4.6), inner_y - 0.2) * s
				Art.line(canvas, bp, bp + Vector2(sx * 1.7, -1.0) * s, Color(0.04, 0.035, 0.03, 0.45), 0.8 * s)
	# 鼻梁、鼻翼与鼻孔
	Art.polyline(canvas, [c + Vector2(-1.0, -1.5) * s, c + Vector2(-2.7, 8.8) * s, c + Vector2(1.0, 11.5) * s, c + Vector2(4.1, 10.2) * s], Color(shade, 0.62), 1.35 * s)
	Art.ellipse(canvas, c + Vector2(ls * 1.6, 4.0) * s, 1.4 * s, 4.2 * s, Color(skin.lightened(0.36), 0.27), 0.0)
	Art.ellipse(canvas, c + Vector2(1.0, 11.8) * s, 4.0 * s, 1.45 * s, Color(shade, 0.32), 0.0)
	Art.circle(canvas, c + Vector2(-3.4, 10.3) * s, 1.15 * s, Color(shade.darkened(0.25), 0.52))
	Art.circle(canvas, c + Vector2(3.2, 10.1) * s, 1.15 * s, Color(shade.darkened(0.22), 0.40))
	Art.ellipse(canvas, c + Vector2(-ls * 3.2, 7.0) * s, 1.1 * s, 3.8 * s, Color(shade, 0.25), 0.0)
	# 法令纹与嘴角阴影
	Art.polyline(canvas, [c + Vector2(-6.2, 11.6) * s, c + Vector2(-8.1, 16.8) * s, c + Vector2(-7.4, 21.0) * s], Color(shade, 0.38), 1.0 * s)
	Art.polyline(canvas, [c + Vector2(6.2, 11.6) * s, c + Vector2(8.0, 16.8) * s, c + Vector2(7.3, 20.3) * s], Color(shade, 0.24), 0.9 * s)
	Art.ellipse(canvas, c + Vector2(0, 16.8) * s, 1.8 * s, 2.5 * s, Color(shade, 0.20), 0.0)
	# 嘴唇：上唇暗部、下唇高光与口角
	var lip_w := 8.1 if not feminine else 7.6
	if mouth_mode == "smile":
		Art.polyline(canvas, [c + Vector2(-lip_w, 19.8) * s, c + Vector2(-2.5, 22.2) * s, c + Vector2(4.6, 22.0) * s, c + Vector2(lip_w + 0.4, 19.3) * s], lip.darkened(0.06), 2.10 * s)
		Art.polyline(canvas, [c + Vector2(-4.2, 23.4) * s, c + Vector2(1.4, 24.3) * s, c + Vector2(5.4, 23.0) * s], Color(lip.lightened(0.28), 0.58), 1.05 * s)
		Art.line(canvas, c + Vector2(-lip_w - 0.2, 19.5) * s, c + Vector2(-lip_w - 1.3, 18.2) * s, Color(shade.darkened(0.2), 0.45), 0.85 * s)
		Art.line(canvas, c + Vector2(lip_w + 0.2, 19.1) * s, c + Vector2(lip_w + 1.0, 18.0) * s, Color(shade.darkened(0.2), 0.28), 0.7 * s)
	else:
		Art.polyline(canvas, [c + Vector2(-lip_w, 20.8) * s, c + Vector2(-2.4, 22.0) * s, c + Vector2(4.4, 21.4) * s, c + Vector2(lip_w + 0.3, 19.9) * s], lip.darkened(0.07), 2.0 * s)
		Art.polyline(canvas, [c + Vector2(-4.0, 23.6) * s, c + Vector2(1.5, 24.2) * s, c + Vector2(5.0, 23.1) * s], Color(lip.lightened(0.20), 0.36), 0.9 * s)
	Art.ellipse(canvas, c + Vector2(0, 25.4) * s, 4.8 * s, 1.1 * s, Color(shade.darkened(0.1), 0.34), 0.0)
	# 下颌高光、下巴切面与胡茬
	Art.polyline(canvas, [c + Vector2(-12.0, 30.0) * s, c + Vector2(-3.0, 34.2) * s, c + Vector2(5.0, 34.0) * s, c + Vector2(12.0, 30.0) * s], Color(skin.lightened(0.25), 0.45), 1.35 * s)
	Art.ellipse(canvas, c + Vector2(0, 30.0) * s, 2.8 * s, 1.5 * s, Color(shade.darkened(0.1), 0.28), 0.0)
	# 亮侧轮廓与暗侧冷光，让人物从背景里“切”出来
	Art.polyline(canvas, [c + Vector2(ls * 21.5, -9.0) * s, c + Vector2(ls * 22.8, 10.0) * s, c + Vector2(ls * 13.0, 30.0) * s], Color(1.0, 0.80, 0.55, 0.22), 1.3 * s)
	Art.polyline(canvas, [c + Vector2(-ls * 22.8, 3.0) * s, c + Vector2(-ls * 19.0, 20.0) * s, c + Vector2(-ls * 9.0, 32.0) * s], Color(0.38, 0.80, 0.83, 0.16), 1.1 * s)
	if stubble:
		for k in 20:
			var u := float(k)
			var ang := -0.75 + u * 0.09
			var sp2: Vector2 = c + Vector2(sin(ang) * 18.0, 21.0 + cos(ang) * 10.5) * s
			Art.line(canvas, sp2, sp2 + Vector2(0.4, 0.8 + float(k % 3) * 0.2) * s, Color(0.10, 0.085, 0.07, 0.38), 0.9 * s)

static func _hair_short(canvas: CanvasItem, c: Vector2, s: float, hair: Color, highlight: Color, swept: float = 1.0) -> void:
	# 后发与鬓角：用有方向的发束代替均匀的圆团，并加亮暗两层笔触。
	Art.ellipse(canvas, c + Vector2(0, -7) * s, 30.0 * s, 29.0 * s, hair.darkened(0.20))
	Art.poly(canvas, [c + Vector2(-28, -12) * s, c + Vector2(-23, 9) * s, c + Vector2(-18, -8) * s, c + Vector2(-21, -20) * s], hair.darkened(0.08))
	Art.poly(canvas, [c + Vector2(28, -12) * s, c + Vector2(22, 9) * s, c + Vector2(18, -8) * s, c + Vector2(21, -20) * s], hair.darkened(0.24))
	# 顶部与鬓角的发束
	for i in 6:
		var t := float(i) / 5.0
		var off := Vector2(-23.0 + t * 46.0, -18.0 - float(i % 2) * 3.5) * s
		var lock_col := Color(hair.lightened(0.04 + 0.04 * float(i % 3)), 0.96)
		Art.poly(canvas, [
			c + off + Vector2(-8.0, 3.0) * s, c + off + Vector2(-1.5 * swept, -7.5) * s,
			c + off + Vector2(8.5, -1.0) * s, c + off + Vector2(3.0 * swept, 5.5) * s
		], lock_col)
	# 发根暗线与发丝高光
	for i in 9:
		var x := -21.0 + float(i) * 5.25
		var top: Vector2 = c + Vector2(x, -25.0 - float(i % 3) * 2.2) * s
		var tip: Vector2 = top + Vector2((3.0 + float(i % 2) * 2.0) * swept, 11.0 + float(i % 3) * 2.0) * s
		Art.polyline(canvas, [top, top + Vector2(tip.x - top.x - 2.0 * s, 5.0 * s), tip], Color(hair.darkened(0.2), 0.45), 0.9 * s)
	for i in 4:
		var htop: Vector2 = c + Vector2(-18.0 + float(i) * 11.5, -27.0) * s
		Art.polyline(canvas, [htop, htop + Vector2(5.0 * swept, 2.0) * s, htop + Vector2(9.5 * swept, 0.5) * s], Color(highlight, 0.58), 1.25 * s)
	Art.ellipse(canvas, c + Vector2(-7, -27) * s, 15.0 * s, 4.6 * s, Color(highlight, 0.44), -0.25)
	# 被暖光咬住的边缘
	Art.polyline(canvas, [c + Vector2(-25.0, -16.0) * s, c + Vector2(-27.0, -5.0) * s, c + Vector2(-23.0, 2.0) * s], Color(highlight.lightened(0.18), 0.35), 1.2 * s)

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
	# 沿下颌与脸颊的胡须，避开嘴部；用束状边缘代替光滑椭圆，再压入细碎胡丝。
	for side in [-1.0, 1.0]:
		var sx := float(side)
		Art.poly(canvas, [
			c + Vector2(sx * 21.0, 7.0) * s, c + Vector2(sx * 22.0, 22.0) * s,
			c + Vector2(sx * 15.0, 29.0) * s, c + Vector2(sx * 9.0, 32.0) * s,
			c + Vector2(sx * 4.0, 27.0) * s, c + Vector2(sx * 12.0, 18.0) * s,
			c + Vector2(sx * 15.0, 8.0) * s
		], Color(color, 0.78))
		Art.poly(canvas, [
			c + Vector2(sx * 18.0, 10.0) * s, c + Vector2(sx * 19.0, 21.0) * s,
			c + Vector2(sx * 14.0, 27.0) * s, c + Vector2(sx * 11.0, 31.0) * s,
			c + Vector2(sx * 15.0, 22.0) * s
		], Color(color.lightened(0.10), 0.34))
		Art.ellipse(canvas, c + Vector2(sx * 7.0, 17.0) * s, 7.5 * s, 2.0 * s * fullness, Color(color, 0.80), sx * 0.16)
	# 下巴与下颌的胡须尖束
	for k in 5:
		var fx := -6.0 + float(k) * 3.0
		var fb := c + Vector2(fx, 31.0 + float(k % 2) * 2.0) * s
		Art.poly(canvas, [fb + Vector2(-2.6, 0.0) * s, fb + Vector2(2.6, 0.0) * s, fb + Vector2(-0.5, 5.0 + float(k % 3)) * s], Color(color, 0.68))
	Art.ellipse(canvas, c + Vector2(0, 29.0) * s, 10.0 * s * fullness, 5.6 * s * fullness, Color(color, 0.80))
	Art.polyline(canvas, [c + Vector2(-8.0, 17.0) * s, c + Vector2(0, 16.0) * s, c + Vector2(8.0, 17.0) * s], Color(color.lightened(0.22), 0.55), 1.0 * s)
	# 胡丝：亮部与暗部交错，让大块胡须不再是一张平涂色片。
	for k in 18:
		var alpha := 0.25 if k % 2 == 0 else 0.34
		var bstart: Vector2 = c + Vector2(-17.0 + float(k) * 2.0, 14.0 + float(k % 4) * 2.0) * s
		var bend: Vector2 = bstart + Vector2(0.7, 4.5 + float(k % 3)) * s
		Art.line(canvas, bstart, bend, Color(color.lightened(0.30) if k % 2 == 0 else color.darkened(0.32), alpha), 0.85 * s)
	Art.polyline(canvas, [c + Vector2(16.0, 9.0) * s, c + Vector2(19.0, 20.0) * s, c + Vector2(14.0, 29.0) * s], Color(0.98, 0.76, 0.50, 0.22), 1.1 * s)

static func _ponytail(canvas: CanvasItem, c: Vector2, s: float, hair: Color, shade: Color, hi: Color, side: float = 1.0) -> void:
	# 从头盔/发顶后方垂下的马尾，为女性干员提供清晰轮廓。
	var sx := side
	var pts: Array = [
		c + Vector2(sx * 19.0, -18.0) * s, c + Vector2(sx * 34.0, -10.0) * s,
		c + Vector2(sx * 46.0, 12.0) * s, c + Vector2(sx * 43.0, 42.0) * s,
		c + Vector2(sx * 35.0, 64.0) * s, c + Vector2(sx * 29.0, 48.0) * s,
		c + Vector2(sx * 33.0, 24.0) * s, c + Vector2(sx * 23.0, 0.0) * s
	]
	Art.poly(canvas, pts, Color(hair, 0.97))
	# 内层暗发、受光发束与尖端飞散
	Art.poly(canvas, [c + Vector2(sx * 29.0, -4.0) * s, c + Vector2(sx * 37.0, 20.0) * s, c + Vector2(sx * 35.0, 48.0) * s, c + Vector2(sx * 33.0, 24.0) * s], Color(shade, 0.42))
	Art.poly(canvas, [c + Vector2(sx * 39.0, 12.0) * s, c + Vector2(sx * 42.0, 37.0) * s, c + Vector2(sx * 36.0, 57.0) * s, c + Vector2(sx * 36.0, 33.0) * s], Color(hi, 0.28))
	Art.polyline(canvas, [pts[1], pts[2], pts[3], pts[4]], Color(shade, 0.76), 2.0 * s)
	Art.polyline(canvas, [c + Vector2(sx * 31.0, 0.0) * s, c + Vector2(sx * 38.0, 26.0) * s, c + Vector2(sx * 34.0, 52.0) * s], Color(hi, 0.58), 1.4 * s)
	# 发束内的分股亮线
	for k in 4:
		var hx := sx * (29.0 + float(k) * 3.0)
		Art.polyline(canvas, [c + Vector2(hx, 2.0 + float(k) * 4.0) * s, c + Vector2(hx + sx * 4.0, 25.0) * s, c + Vector2(hx + sx * 1.0, 48.0 - float(k) * 3.0) * s], Color(hi if k % 2 == 0 else shade, 0.36 if k % 2 == 0 else 0.50), 0.95 * s)
	# 发绳与耳边碎发
	Art.line(canvas, c + Vector2(sx * 22.0, -13.0) * s, c + Vector2(sx * 33.0, -7.0) * s, Color("#8d6a43"), 5.2 * s)
	Art.line(canvas, c + Vector2(sx * 22.0, -14.6) * s, c + Vector2(sx * 33.5, -8.8) * s, Color("#e5c385", 0.52), 1.0 * s)
	Art.ellipse(canvas, c + Vector2(sx * 24.0, -12.0) * s, 9.0 * s, 5.0 * s, Color(hi, 0.34), -0.3 * sx)
	Art.line(canvas, c + Vector2(sx * 35.0, 58.0) * s, c + Vector2(sx * 33.0, 72.0) * s, Color(hair.darkened(0.1), 0.85), 1.2 * s)
	Art.line(canvas, c + Vector2(sx * 38.0, 52.0) * s, c + Vector2(sx * 41.0, 66.0) * s, Color(hi, 0.38), 0.9 * s)
	Art.circle(canvas, c + Vector2(sx * 25.0, -12.0) * s, 2.2 * s, Color("#ffd58a", 0.8))

static func _frame_light(canvas: CanvasItem, color: Color, side: float = -1.0) -> void:
	# 大块斜射光、厚涂光带与对应侧的冷暗面。
	var rng := RandomNumberGenerator.new()
	rng.seed = 4931 + int(side * 17.0)
	if side < 0.0:
		Art.poly(canvas, [Vector2(4, 22), Vector2(17, 28), Vector2(24, 178), Vector2(6, 185)], Color(color, 0.13))
		Art.poly(canvas, [Vector2(0, 46), Vector2(21, 36), Vector2(51, 200), Vector2(26, 200)], Color(color, 0.065))
		Art.poly(canvas, [Vector2(24, 0), Vector2(48, 0), Vector2(72, 200), Vector2(58, 200)], Color(color, 0.038))
		Art.line(canvas, Vector2(9, 20), Vector2(8, 184), Color(color, 0.30), 2.1)
		Art.poly(canvas, [Vector2(200, 26), Vector2(188, 34), Vector2(177, 182), Vector2(200, 198)], Color(0.04, 0.18, 0.23, 0.10))
	else:
		Art.poly(canvas, [Vector2(196, 18), Vector2(186, 26), Vector2(181, 180), Vector2(195, 188)], Color(color, 0.12))
		Art.poly(canvas, [Vector2(200, 46), Vector2(180, 36), Vector2(151, 200), Vector2(174, 200)], Color(color, 0.06))
		Art.poly(canvas, [Vector2(175, 0), Vector2(152, 0), Vector2(128, 200), Vector2(142, 200)], Color(color, 0.035))
		Art.line(canvas, Vector2(191, 16), Vector2(192, 188), Color(color, 0.28), 2.1)
		Art.poly(canvas, [Vector2(0, 26), Vector2(15, 34), Vector2(24, 184), Vector2(0, 198)], Color(0.24, 0.12, 0.08, 0.10))
	# 斜射光里的浮尘与厚涂碎屑
	for i in 7:
		var dp := Vector2(rng.randf_range(10, 74) if side < 0.0 else rng.randf_range(126, 190), rng.randf_range(20, 180))
		Art.circle(canvas, dp, rng.randf_range(0.5, 1.4), Color(color.lightened(0.25), 0.22))

static func _edge(canvas: CanvasItem, pts: Array, color: Color, width: float = 1.4, closed: bool = false, glow: float = 0.0) -> void:
	# 一道亮边 + 低透明外晕，模拟厚涂时用硬笔勾出的受光棱线。
	if glow > 0.0:
		Art.polyline(canvas, pts, Color(color, color.a * 0.22), width + glow, closed)
	Art.polyline(canvas, pts, color, width, closed)

static func _rivets(canvas: CanvasItem, a: Vector2, b: Vector2, count: int, color: Color, radius: float = 1.0) -> void:
	for i in count:
		var t := (float(i) + 0.5) / float(count)
		var p := a.lerp(b, t)
		Art.circle(canvas, p, radius, color)
		Art.circle(canvas, p + Vector2(-radius * 0.28, -radius * 0.34), radius * 0.36, Color(1.0, 0.9, 0.72, 0.45))

static func _stitches(canvas: CanvasItem, a: Vector2, b: Vector2, count: int, color: Color, width: float = 1.0, extent: float = 0.55) -> void:
	# 沿布料边缘的一排短针脚。
	var dir := (b - a) / float(max(count, 1))
	for i in count:
		var mid := a + dir * (float(i) + 0.5)
		var half := dir * (0.5 * extent)
		Art.line(canvas, mid - half, mid + half, color, width)

static func _scratches(canvas: CanvasItem, rng_seed: int, origin: Vector2, area: Vector2, count: int, color: Color) -> void:
	# 固定种子的刮痕/磨砂，用于金属和皮革，不随时间闪烁。
	var rr := RandomNumberGenerator.new()
	rr.seed = rng_seed
	for i in count:
		var p := origin + Vector2(rr.randf_range(0.0, area.x), rr.randf_range(0.0, area.y))
		var d := Vector2(rr.randf_range(2.0, 8.0), rr.randf_range(-2.5, 2.0))
		Art.line(canvas, p, p + d, Color(color, rr.randf_range(0.16, 0.40)), rr.randf_range(0.5, 1.1))

static func _folds(canvas: CanvasItem, pts: Array, color: Color, width: float = 1.1) -> void:
	Art.polyline(canvas, pts, color, width)

static func _grad_fill(canvas: CanvasItem, pts: Array, top_col: Color, bottom_col: Color) -> void:
	# 在已有大色块上叠一层上亮下暗的半透明厚涂，保留底下细节但增加体积。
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
		cols.append(top_col.lerp(bottom_col, clampf((v2.y - min_y) / span, 0.0, 1.0)))
	Art.poly_gradient(canvas, pts, cols)

# ---------------------------------------------------------------------------
# 各兵种立绘
# ---------------------------------------------------------------------------

static func _p_scout(canvas: CanvasItem, time: float) -> void:
	_bg(canvas, Color("#0c3f4f"), Color("#d87b45"), Color("#163a33"), Vector2(150, 56), Color("#ffe0a0"), Color("#ffc27a"), 101)
	_frame_light(canvas, Color("#ffd28c"), -1.0)
	# 后发（侦察兵林原，女性）
	_hair_short(canvas, Vector2(100, 86), 0.9, Color("#6e4a30"), Color("#b7814e"), 1.0)
	# 肩部与轻装甲
	Art.poly(canvas, [Vector2(22, 200), Vector2(40, 141), Vector2(75, 120), Vector2(126, 120), Vector2(160, 142), Vector2(181, 200)], Color("#30564f"))
	Art.poly(canvas, [Vector2(40, 141), Vector2(82, 118), Vector2(118, 119), Vector2(160, 142), Vector2(146, 159), Vector2(102, 147), Vector2(61, 161)], Color("#416e61"))
	Art.poly(canvas, [Vector2(125, 132), Vector2(181, 200), Vector2(143, 200), Vector2(105, 144)], Color("#5d9584"))
	Art.poly(canvas, [Vector2(22, 200), Vector2(40, 141), Vector2(61, 161), Vector2(52, 200)], Color("#233f3b"))
	_grad_fill(canvas, [Vector2(22, 200), Vector2(40, 141), Vector2(75, 120), Vector2(126, 120), Vector2(160, 142), Vector2(181, 200)], Color(1.0, 0.80, 0.48, 0.16), Color(0.02, 0.07, 0.08, 0.36))
	_grad_fill(canvas, [Vector2(40, 141), Vector2(82, 118), Vector2(118, 119), Vector2(160, 142), Vector2(146, 159), Vector2(102, 147), Vector2(61, 161)], Color(1.0, 0.86, 0.62, 0.20), Color(0.02, 0.08, 0.08, 0.20))
	_grad_fill(canvas, [Vector2(125, 132), Vector2(181, 200), Vector2(143, 200), Vector2(105, 144)], Color(1.0, 0.78, 0.48, 0.14), Color(0.01, 0.08, 0.09, 0.42))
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
	_face(canvas, Vector2(100, 86), 0.9, Color("#e2b58d"), Color("#a87858"), Color("#5a9d8d"), Color("#4b3324"), Color("#b65f52"), "smile", false, true)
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
	# 前额碎发：只保留两侧鬓发，露出眉眼上方的额头。
	Art.poly(canvas, [Vector2(75, 65), Vector2(83, 58), Vector2(86, 64), Vector2(80, 74)], Color("#5f3f29"))
	Art.poly(canvas, [Vector2(112, 59), Vector2(121, 64), Vector2(116, 73), Vector2(108, 64)], Color("#5f3f29"))
	Art.line(canvas, Vector2(78, 68), Vector2(81, 57), Color("#b7814e", 0.55), 1.0)
	Art.line(canvas, Vector2(116, 64), Vector2(112, 57), Color("#b7814e", 0.45), 0.9)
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
	# 双城式厚涂收尾：肩甲分层、缝线、铆钉、皮革磨痕与轮廓光
	Art.poly(canvas, [Vector2(53, 166), Vector2(74, 130), Vector2(88, 126), Vector2(69, 165)], Color("#7db19e", 0.16))
	Art.polyline(canvas, [Vector2(41, 155), Vector2(52, 139), Vector2(75, 122)], Color("#ffd898", 0.45), 1.6)
	Art.polyline(canvas, [Vector2(155, 146), Vector2(176, 171), Vector2(181, 200)], Color("#2a4d45", 0.55), 1.5)
	_rivets(canvas, Vector2(36, 154), Vector2(49, 183), 4, Color("#e7c486"), 1.25)
	_rivets(canvas, Vector2(135, 148), Vector2(160, 161), 4, Color("#b7d7c8"), 1.1)
	_stitches(canvas, Vector2(67, 141), Vector2(124, 144), 10, Color("#ffe3b0"), 0.9, 0.4)
	_folds(canvas, [Vector2(86, 139), Vector2(96, 150), Vector2(109, 140)], Color("#7a3417", 0.55), 1.2)
	_folds(canvas, [Vector2(110, 137), Vector2(119, 157), Vector2(127, 166)], Color("#ffd28a", 0.32), 1.2)
	# 背包带、线缆与扣具
	Art.polyline(canvas, [Vector2(48, 132), Vector2(55, 156), Vector2(48, 190)], Color("#7c5d3c", 0.85), 3.0)
	Art.line(canvas, Vector2(50, 133), Vector2(55, 160), Color("#d7b073", 0.45), 0.9)
	Art.rrect(canvas, Vector2(52, 166), 12.0, 8.0, 2.0, Color("#d3aa66", 0.8), Color("#5e462f", 0.5), 1.0)
	_rivets(canvas, Vector2(38, 148), Vector2(38, 170), 3, Color("#d5b273"), 1.1)
	_scratches(canvas, 101, Vector2(32, 145), Vector2(38, 45), 9, Color("#ffe1aa"))
	# 头盔分区与识别标
	Art.polyline(canvas, [Vector2(74, 47), Vector2(100, 37), Vector2(129, 45)], Color("#e4f0dc", 0.5), 1.2)
	Art.polyline(canvas, [Vector2(96, 34), Vector2(92, 55)], Color("#1b3a35", 0.55), 1.3)
	Art.line(canvas, Vector2(76, 63), Vector2(98, 58), Color("#ffd394", 0.45), 1.2)
	_rivets(canvas, Vector2(84, 41), Vector2(122, 46), 4, Color("#c4d9c9"), 1.0)
	# 胸前枪带、弹匣与瞄准镜细节
	Art.polyline(canvas, [Vector2(31, 186), Vector2(89, 157)], Color("#2a403a", 0.6), 1.2)
	Art.line(canvas, Vector2(70, 172), Vector2(120, 146), Color("#162724", 0.45), 1.4)
	for i in 4:
		Art.line(canvas, Vector2(86.0 + i * 12.0, 154.0 - i * 5.6), Vector2(88.0 + i * 12.0, 147.0 - i * 5.6), Color("#142522", 0.6), 1.0)
	Art.rrect(canvas, Vector2(112, 142), 22.0, 5.0, 1.8, Color("#1b2f2b"), Color("#86b5a5", 0.55), 0.9)
	Art.circle(canvas, Vector2(119, 142), 2.0, Color("#7ce8d2", 0.45))
	Art.ellipse(canvas, Vector2(126, 158), 8.0, 2.2, Color("#ffe0a6", 0.3), -0.42)
	# 肩部暖色轮廓光与背面冷光
	_edge(canvas, [Vector2(29, 191), Vector2(42, 146), Vector2(72, 123)], Color(1.0, 0.80, 0.50, 0.38), 1.6, false, 3.0)
	_edge(canvas, [Vector2(159, 145), Vector2(177, 170), Vector2(182, 196)], Color(0.55, 0.95, 0.90, 0.28), 1.3)

static func _p_engineer(canvas: CanvasItem, time: float) -> void:
	# 清晨的工兵：扳手、安全帽、反光背心与工程吊臂
	_bg(canvas, Color("#113d49"), Color("#d78c48"), Color("#1c3a34"), Vector2(148, 52), Color("#ffe3b0"), Color("#ffcf88"), 404)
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
	_grad_fill(canvas, [Vector2(23, 200), Vector2(41, 142), Vector2(76, 120), Vector2(126, 120), Vector2(159, 143), Vector2(180, 200)], Color(1.0, 0.80, 0.48, 0.15), Color(0.02, 0.07, 0.08, 0.36))
	_grad_fill(canvas, [Vector2(41, 142), Vector2(82, 118), Vector2(118, 120), Vector2(159, 143), Vector2(145, 160), Vector2(102, 148), Vector2(62, 162)], Color(1.0, 0.86, 0.60, 0.20), Color(0.02, 0.08, 0.08, 0.22))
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
	# 反光背心：织带、拉链、分段反光条与臂章
	Art.line(canvas, Vector2(91, 120), Vector2(101, 167), Color("#6f4a24", 0.6), 1.2)
	Art.line(canvas, Vector2(105, 120), Vector2(104, 165), Color("#8f5f2c", 0.5), 0.9)
	_rivets(canvas, Vector2(70, 126), Vector2(72, 163), 4, Color("#b97a33"), 1.0)
	_stitches(canvas, Vector2(60, 148), Vector2(62, 187), 8, Color("#ffe6b2"), 0.9, 0.35)
	Art.polyline(canvas, [Vector2(69, 138), Vector2(131, 138)], Color("#fff0cb", 0.4), 0.8)
	for i in 4:
		Art.line(canvas, Vector2(72.0 + i * 17.0, 169.0), Vector2(74.0 + i * 17.0, 176.0), Color("#fff0cb", 0.3), 0.8)
	Art.gear(canvas, Vector2(63, 153), 6.0, Color("#ffd89c", 0.65), 8, Color("#7d4f20", 0.6), 0.2, 0.25)
	# 肩部铆钉、皮革背带与背包
	_rivets(canvas, Vector2(28, 168), Vector2(34, 141), 4, Color("#d5b273"), 1.1)
	Art.rrect(canvas, Vector2(39, 143), 12.0, 10.0, 2.5, Color("#d3aa66", 0.85), Color("#5e462f", 0.5), 1.0)
	Art.polyline(canvas, [Vector2(22, 200), Vector2(33, 159), Vector2(45, 149)], Color(1, 0.80, 0.48, 0.25), 1.5)
	# 工具：卷起的图纸、扳手与扣具细节
	Art.polyline(canvas, [Vector2(42, 142), Vector2(43, 161), Vector2(51, 160)], Color("#6b4a2a", 0.55), 1.0)
	Art.line(canvas, Vector2(41, 146), Vector2(50, 140), Color("#f0d4a2", 0.45), 1.2)
	Art.ellipse(canvas, Vector2(170, 104), 5.0, 3.2, Color("#2b4640", 0.8), -0.35)
	Art.line(canvas, Vector2(132, 155), Vector2(145, 134), Color("#f5fbf4", 0.45), 1.0)
	Art.polyline(canvas, [Vector2(132, 155), Vector2(145, 134), Vector2(164, 115)], Color("#263e39", 0.35), 1.0)
	# 安全帽与护目镜的分区、磨损
	Art.polyline(canvas, [Vector2(75, 53), Vector2(97, 42), Vector2(123, 48)], Color("#ffe7ba", 0.55), 1.4)
	Art.polyline(canvas, [Vector2(96, 37), Vector2(94, 66)], Color("#8f5c28", 0.5), 1.2)
	Art.polyline(canvas, [Vector2(76, 73), Vector2(102, 76)], Color("#4f371f", 0.55), 1.4)
	_scratches(canvas, 202, Vector2(64, 42), Vector2(66, 36), 8, Color("#4a3423"))
	Art.arc(canvas, Vector2(78, 72), 5.2, -2.4, -0.7, Color("#c9fff1", 0.5), 1.4)
	Art.arc(canvas, Vector2(103, 63), 8.0, -1.2, 0.6, Color("#75f0dc", 0.3), 1.2)
	# 面部年龄线、手上的烟尘与金属屑
	Art.polyline(canvas, [Vector2(80.5, 86), Vector2(76.8, 84.0)], Color(0.63, 0.43, 0.31, 0.55), 0.8)
	Art.polyline(canvas, [Vector2(119.5, 86), Vector2(123.2, 84.0)], Color(0.63, 0.43, 0.31, 0.5), 0.8)
	Art.polyline(canvas, [Vector2(86, 92), Vector2(94, 93)], Color(0.63, 0.43, 0.31, 0.35), 0.8)
	for i in 4:
		Art.circle(canvas, Vector2(146.0 + i * 4.0, 64.0 + i * 3.0), 0.9, Color("#ffd98d", 0.55))
	_edge(canvas, [Vector2(24, 197), Vector2(39, 148), Vector2(74, 122)], Color(1.0, 0.80, 0.48, 0.32), 1.5, false, 2.5)
	_edge(canvas, [Vector2(158, 143), Vector2(178, 171), Vector2(181, 197)], Color(0.55, 0.95, 0.9, 0.25), 1.2)

static func _p_mgunner(canvas: CanvasItem, time: float) -> void:
	_bg(canvas, Color("#191d31"), Color("#c86944"), Color("#1c332c"), Vector2(42, 66), Color("#ffd18e"), Color("#ffa06a"), 202)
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
	_grad_fill(canvas, [Vector2(4, 200), Vector2(18, 139), Vector2(53, 114), Vector2(145, 112), Vector2(186, 141), Vector2(198, 200)], Color(1.0, 0.79, 0.47, 0.14), Color(0.02, 0.06, 0.08, 0.40))
	_grad_fill(canvas, [Vector2(18, 139), Vector2(53, 114), Vector2(145, 112), Vector2(186, 141), Vector2(168, 166), Vector2(112, 143), Vector2(51, 158)], Color(1.0, 0.86, 0.60, 0.18), Color(0.02, 0.08, 0.08, 0.22))
	_grad_fill(canvas, [Vector2(145, 112), Vector2(186, 141), Vector2(198, 200), Vector2(160, 200), Vector2(132, 137)], Color(1.0, 0.80, 0.50, 0.14), Color(0.01, 0.08, 0.09, 0.40))
	_grad_fill(canvas, [Vector2(20, 146), Vector2(35, 116), Vector2(78, 116), Vector2(90, 142), Vector2(64, 166), Vector2(36, 164)], Color(1.0, 0.88, 0.62, 0.18), Color(0.02, 0.07, 0.08, 0.24))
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
	# 外骨骼装甲分区、通风口与液压软管
	Art.polyline(canvas, [Vector2(24, 141), Vector2(52, 119), Vector2(88, 120)], Color("#a8d2c1", 0.45), 1.5)
	Art.polyline(canvas, [Vector2(39, 126), Vector2(53, 147), Vector2(82, 151)], Color("#1a3031", 0.65), 1.4)
	Art.polyline(canvas, [Vector2(108, 118), Vector2(145, 124), Vector2(171, 146)], Color("#133032", 0.55), 1.8)
	for i in 3:
		Art.line(canvas, Vector2(70 + i * 8, 122), Vector2(72 + i * 8, 134), Color("#0f2324", 0.8), 2.0)
		Art.line(canvas, Vector2(71 + i * 8, 121), Vector2(73 + i * 8, 133), Color("#90c2b2", 0.25), 0.8)
	_rivets(canvas, Vector2(24, 146), Vector2(52, 122), 4, Color("#e0b573"), 1.2)
	_rivets(canvas, Vector2(104, 113), Vector2(145, 122), 4, Color("#c7a26a"), 1.1)
	# 软管与背带
	Art.polyline(canvas, [Vector2(93, 122), Vector2(105, 142), Vector2(100, 163)], Color("#213b38", 0.85), 3.2)
	Art.polyline(canvas, [Vector2(94, 122), Vector2(106, 142), Vector2(101, 163)], Color("#82b09d", 0.25), 0.9)
	Art.polyline(canvas, [Vector2(63, 117), Vector2(49, 156), Vector2(42, 190)], Color("#c1995b", 0.25), 1.3)
	_scratches(canvas, 303, Vector2(18, 120), Vector2(70, 42), 10, Color("#ffdfaa"))
	# 头盔与面甲：螺栓、接缝、磨损
	Art.polyline(canvas, [Vector2(73, 41), Vector2(100, 33), Vector2(129, 41)], Color("#e3d2a6", 0.45), 1.3)
	Art.polyline(canvas, [Vector2(100, 31), Vector2(101, 55)], Color("#152c2c", 0.65), 1.2)
	_rivets(canvas, Vector2(77, 55), Vector2(121, 54), 5, Color("#d8c08d"), 1.0)
	Art.polyline(canvas, [Vector2(67, 63), Vector2(132, 62)], Color("#ffdc9a", 0.35), 1.0)
	_scratches(canvas, 304, Vector2(68, 40), Vector2(56, 26), 7, Color("#0f2222"))
	# 重机枪：散热槽、供弹口、弹壳与枪管外套
	Art.rrect(canvas, Vector2(35, 170), 31.0, 15.0, 3.0, Color("#3b5e56", 0.9), Color("#a8cfbf", 0.35), 1.0)
	for i in 4:
		Art.line(canvas, Vector2(24 + i * 8, 165), Vector2(34 + i * 8, 187), Color("#0e1f1e", 0.75), 2.0)
		Art.line(canvas, Vector2(25 + i * 8, 165), Vector2(35 + i * 8, 187), Color("#86b3a5", 0.22), 0.8)
	for i in 3:
		Art.rrect(canvas, Vector2(150 + i * 9, 165), 5.0, 14.0, 1.5, Color("#243e39", 0.9), Color("#9cc1b5", 0.35), 0.8)
	Art.circle(canvas, Vector2(192, 161), 4.2, Color("#ffd18b", 0.2))
	Art.circle(canvas, Vector2(192, 161), 9.0, Color("#ffc377", 0.08))
	# 弹药与背带节点
	for i in 3:
		Art.circle(canvas, Vector2(100 + i * 11, 149 - i * 2), 2.2, Color("#ffe1a0", 0.55))
		Art.line(canvas, Vector2(100 + i * 11, 150), Vector2(101 + i * 11, 154), Color("#b78648", 0.6), 0.9)
	Art.polyline(canvas, [Vector2(64, 126), Vector2(118, 152), Vector2(160, 189)], Color("#f0c982", 0.2), 1.4)
	# 面部：眼角纹理、汗光与下颊切面
	Art.line(canvas, Vector2(82, 87), Vector2(78, 85), Color(0.36, 0.22, 0.15, 0.65), 0.9)
	Art.line(canvas, Vector2(118, 87), Vector2(122, 85), Color(0.36, 0.22, 0.15, 0.6), 0.9)
	Art.ellipse(canvas, Vector2(88, 95), 4.2, 1.8, Color(1, 0.82, 0.59, 0.20), -0.1)
	Art.ellipse(canvas, Vector2(112, 95), 4.2, 1.8, Color(1, 0.82, 0.59, 0.14), 0.1)
	# 暖色与冷色轮廓
	_edge(canvas, [Vector2(18, 143), Vector2(52, 116), Vector2(82, 117)], Color(1.0, 0.80, 0.48, 0.30), 1.5, false, 3.0)
	_edge(canvas, [Vector2(147, 114), Vector2(183, 140), Vector2(198, 188)], Color(0.55, 0.95, 0.90, 0.24), 1.3)

static func _p_grenadier(canvas: CanvasItem, time: float) -> void:
	_bg(canvas, Color("#24182c"), Color("#d17a52"), Color("#232e28"), Vector2(56, 62), Color("#ffe1a0"), Color("#ffbd7c"), 303)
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
	_grad_fill(canvas, [Vector2(18, 200), Vector2(40, 140), Vector2(78, 121), Vector2(122, 121), Vector2(157, 143), Vector2(179, 200)], Color(1.0, 0.79, 0.50, 0.16), Color(0.02, 0.07, 0.08, 0.36))
	_grad_fill(canvas, [Vector2(40, 140), Vector2(78, 120), Vector2(122, 120), Vector2(157, 143), Vector2(142, 161), Vector2(98, 147), Vector2(58, 160)], Color(1.0, 0.86, 0.62, 0.19), Color(0.02, 0.08, 0.08, 0.21))
	Art.rrect(canvas, Vector2(49, 145), 32.0, 47.0, 7.0, Color("#2c443e"), Color("#93b2a0", 0.5), 1.3)
	for i in 3:
		Art.rrect(canvas, Vector2(40, 150 + i * 12.0), 9.0, 13.0, 2.5, Color("#b88047"), Color("#4d3828", 0.6), 1.0)
		Art.line(canvas, Vector2(42, 154 + i * 12.0), Vector2(46, 158 + i * 12.0), Color("#ffe0a6", 0.5), 1.1)
	# 头部，女性炮手
	_face(canvas, Vector2(94, 88), 0.91, Color("#e6b893"), Color("#ad7a5b"), Color("#8a673e"), Color("#6e3a25"), Color("#c76d66"), "smile", false, true)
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
	# 榴弹发射器：散热环、瞄具、磨痕与皮带
	for i in 4:
		Art.line(canvas, Vector2(103 + i * 11, 86 - i * 5.4), Vector2(108 + i * 11, 96 - i * 5.0), Color("#132523", 0.75), 2.0)
		Art.line(canvas, Vector2(104 + i * 11, 86 - i * 5.4), Vector2(109 + i * 11, 96 - i * 5.0), Color("#abc8b9", 0.25), 0.8)
	Art.rrect(canvas, Vector2(38, 113), 22.0, 12.0, 3.0, Color("#203835", 0.9), Color("#c9a56a", 0.4), 1.0)
	Art.polyline(canvas, [Vector2(17, 126), Vector2(93, 87), Vector2(173, 42)], Color(1.0, 0.78, 0.45, 0.25), 1.5)
	_rivets(canvas, Vector2(37, 111), Vector2(62, 97), 4, Color("#e7d09a"), 1.0)
	_scratches(canvas, 404, Vector2(20, 44), Vector2(145, 70), 13, Color("#0f2221"))
	# 发丝高光与红色马尾的分股
	Art.polyline(canvas, [Vector2(68, 72), Vector2(72, 55), Vector2(87, 47), Vector2(107, 54), Vector2(113, 63)], Color("#ffd08d", 0.55), 1.6)
	Art.polyline(canvas, [Vector2(74, 84), Vector2(75, 61), Vector2(88, 52)], Color("#ffbf85", 0.35), 1.1)
	for i in 3:
		Art.polyline(canvas, [Vector2(34 + i * 4, 100 + i * 5), Vector2(38 + i * 4, 138 + i * 5), Vector2(34 + i * 4, 167 + i * 3)], Color("#f2b073", 0.35), 1.0)
	# 上身护甲与胸带
	Art.polyline(canvas, [Vector2(42, 139), Vector2(80, 121), Vector2(118, 121)], Color("#ffdb9e", 0.32), 1.5)
	Art.polyline(canvas, [Vector2(48, 143), Vector2(64, 164), Vector2(63, 187)], Color("#1b2d2a", 0.65), 1.4)
	_rivets(canvas, Vector2(77, 124), Vector2(139, 143), 5, Color("#d0b582"), 1.1)
	Art.rrect(canvas, Vector2(118, 146), 15.0, 11.0, 3.0, Color("#c58a4e", 0.45), Color("#ffd895", 0.4), 1.0)
	_stitches(canvas, Vector2(44, 149), Vector2(46, 184), 8, Color("#ffe6b2"), 0.9, 0.35)
	# 腰包、引信与手套
	for i in 2:
		Art.rrect(canvas, Vector2(60 + i * 22, 174), 17.0, 13.0, 3.0, Color("#7d5b36", 0.45), Color("#f1c88a", 0.35), 1.0)
		Art.circle(canvas, Vector2(60 + i * 22, 171), 1.7, Color("#ffdd9e", 0.8))
	Art.line(canvas, Vector2(50, 169), Vector2(113, 178), Color("#ffce87", 0.2), 1.2)
	Art.polyline(canvas, [Vector2(125, 167), Vector2(133, 181)], Color("#ebbc78", 0.25), 1.0)
	# 脸颊煤灰、雀斑与皮肤高光
	Art.ellipse(canvas, Vector2(108, 102), 7.0, 2.6, Color(0.2, 0.10, 0.06, 0.18), 0.3)
	Art.circle(canvas, Vector2(102, 100), 0.8, Color(0.32, 0.20, 0.16, 0.45))
	Art.circle(canvas, Vector2(106, 103), 0.7, Color(0.32, 0.20, 0.16, 0.40))
	Art.circle(canvas, Vector2(82, 99), 0.8, Color(0.32, 0.20, 0.16, 0.40))
	Art.ellipse(canvas, Vector2(82, 100), 5.0, 1.4, Color(1, 0.84, 0.66, 0.22), -0.2)
	# 轮廓光
	_edge(canvas, [Vector2(20, 200), Vector2(42, 144), Vector2(78, 122)], Color(1.0, 0.79, 0.47, 0.30), 1.5, false, 2.5)
	_edge(canvas, [Vector2(125, 132), Vector2(178, 199)], Color(0.56, 0.95, 0.9, 0.25), 1.3)
	_edge(canvas, [Vector2(64, 84), Vector2(65, 60), Vector2(86, 45)], Color(1.0, 0.80, 0.51, 0.35), 1.4)

static func _p_sniper(canvas: CanvasItem, time: float) -> void:
	_bg(canvas, Color("#0b2d39"), Color("#4f8a6d"), Color("#102b25"), Vector2(160, 46), Color("#d8ffe0"), Color("#8dffcf"), 404)
	# 半透明的林间光柱
	for i in 3:
		Art.poly(canvas, [Vector2(35.0 + float(i) * 45.0, 0), Vector2(55.0 + float(i) * 45.0, 0), Vector2(95.0 + float(i) * 40.0, 200), Vector2(64.0 + float(i) * 40.0, 200)], Color(0.61, 0.95, 0.76, 0.07))
	_frame_light(canvas, Color("#9fffe0"), 1.0)
	# 兜帽与披风的深绿体积
	Art.poly(canvas, [Vector2(12, 200), Vector2(36, 141), Vector2(73, 118), Vector2(128, 118), Vector2(163, 142), Vector2(191, 200)], Color("#27463b"))
	Art.poly(canvas, [Vector2(36, 141), Vector2(73, 118), Vector2(128, 118), Vector2(163, 142), Vector2(145, 170), Vector2(99, 151), Vector2(53, 171)], Color("#3a6554"))
	Art.poly(canvas, [Vector2(128, 132), Vector2(163, 142), Vector2(191, 200), Vector2(153, 200), Vector2(118, 149)], Color("#4e7c67"))
	_grad_fill(canvas, [Vector2(12, 200), Vector2(36, 141), Vector2(73, 118), Vector2(128, 118), Vector2(163, 142), Vector2(191, 200)], Color(0.72, 0.96, 0.78, 0.12), Color(0.01, 0.06, 0.05, 0.38))
	_grad_fill(canvas, [Vector2(36, 141), Vector2(73, 118), Vector2(128, 118), Vector2(163, 142), Vector2(145, 170), Vector2(99, 151), Vector2(53, 171)], Color(0.78, 1.0, 0.82, 0.16), Color(0.02, 0.08, 0.06, 0.22))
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
	_face(canvas, Vector2(103, 88), 0.88, Color("#d8b391"), Color("#9b7358"), Color("#5ca89a"), Color("#393a35"), Color("#a95e59"), "serious", true, false, 1.0)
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
	# 吉利服的织补、缠绳与枯叶
	for i in 8:
		var bx := 34.0 + i * 17.0
		Art.line(canvas, Vector2(bx, 146 + float(i % 2) * 11), Vector2(bx + 4.0, 174.0 + float(i % 3) * 6.0), Color("#a5c99c", 0.22), 0.9)
		Art.poly(canvas, [Vector2(bx + 1, 158), Vector2(bx + 7, 152), Vector2(bx + 8, 160), Vector2(bx + 2, 166)], Color(["#517a58", "#8d8052", "#3f644f"][i % 3], 0.66))
	Art.polyline(canvas, [Vector2(40, 142), Vector2(70, 122), Vector2(118, 121)], Color("#d6e9c4", 0.28), 1.3)
	Art.polyline(canvas, [Vector2(112, 146), Vector2(153, 199)], Color("#1a312b", 0.6), 1.3)
	# 兜帽边缘和抽绳
	Art.polyline(canvas, [Vector2(84, 38), Vector2(100, 58), Vector2(126, 70), Vector2(139, 89)], Color("#bce2c4", 0.4), 1.3)
	Art.polyline(canvas, [Vector2(83, 117), Vector2(102, 124), Vector2(127, 117)], Color("#d8f2d4", 0.35), 1.2)
	Art.line(canvas, Vector2(96, 124), Vector2(94, 148), Color("#b4d5b0", 0.5), 1.2)
	Art.circle(canvas, Vector2(94, 149), 2.1, Color("#efd79f", 0.75))
	# 披风褶皱与口袋
	Art.polyline(canvas, [Vector2(45, 148), Vector2(70, 153), Vector2(104, 148)], Color("#19372e", 0.55), 1.2)
	Art.polyline(canvas, [Vector2(51, 163), Vector2(86, 166), Vector2(132, 151)], Color("#d6e8cf", 0.18), 1.2)
	_rivets(canvas, Vector2(62, 155), Vector2(140, 151), 6, Color("#d0b47f"), 1.0)
	Art.poly(canvas, [Vector2(120, 165), Vector2(142, 174), Vector2(138, 192), Vector2(115, 179)], Color("#1e3a31", 0.55))
	_stitches(canvas, Vector2(120, 170), Vector2(136, 180), 5, Color("#e0e4b4"), 0.7, 0.45)
	# 步枪与瞄具：镜环、调焦鼓、反光
	for i in 2:
		Art.rrect(canvas, Vector2(157, 38 + i * 15), 13.0, 4.0, 1.2, Color("#243b35"), Color("#d7d2a0", 0.4), 0.8)
	Art.circle(canvas, Vector2(152, 58), 3.0, Color("#67877a", 0.65))
	Art.circle(canvas, Vector2(152, 58), 1.5, Color("#b8e6db", 0.55))
	Art.polyline(canvas, [Vector2(149, 199), Vector2(162, 130), Vector2(163, 84)], Color(0.8, 1.0, 0.9, 0.22), 1.2)
	Art.rrect(canvas, Vector2(152, 144), 8.0, 25.0, 2.0, Color("#3b3a2d"), Color("#c9bf8b", 0.4), 0.9)
	# 旧伤疤、眼角纹与胡须高光
	Art.line(canvas, Vector2(116, 91), Vector2(122, 104), Color("#b37865", 0.6), 1.1)
	Art.line(canvas, Vector2(85, 87), Vector2(81, 85.5), Color(0.40, 0.28, 0.22, 0.5), 0.8)
	Art.line(canvas, Vector2(121, 87), Vector2(125, 85.5), Color(0.40, 0.28, 0.22, 0.45), 0.8)
	Art.ellipse(canvas, Vector2(113, 106), 6.0, 1.4, Color(0.78, 0.76, 0.65, 0.30), 0.25)
	# 冷色轮廓光与林间萤火
	_edge(canvas, [Vector2(10, 200), Vector2(35, 144), Vector2(72, 120)], Color(0.95, 0.79, 0.48, 0.22), 1.4, false, 2.5)
	_edge(canvas, [Vector2(128, 120), Vector2(163, 142), Vector2(190, 198)], Color(0.59, 1.0, 0.82, 0.3), 1.4, false, 3.0)
	_edge(canvas, [Vector2(120, 37), Vector2(139, 61), Vector2(139, 88)], Color(0.64, 1.0, 0.85, 0.32), 1.3)

static func _p_tank(canvas: CanvasItem, time: float) -> void:
	_bg(canvas, Color("#20233a"), Color("#d0794d"), Color("#1e2f29"), Vector2(150, 64), Color("#ffd495"), Color("#ffb16f"), 505)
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
	_grad_fill(canvas, [Vector2(23, 167), Vector2(38, 132), Vector2(70, 118), Vector2(147, 115), Vector2(181, 137), Vector2(188, 165), Vector2(173, 176), Vector2(31, 177)], Color(1.0, 0.82, 0.52, 0.14), Color(0.01, 0.07, 0.08, 0.36))
	_grad_fill(canvas, [Vector2(38, 132), Vector2(70, 118), Vector2(147, 115), Vector2(181, 137), Vector2(152, 151), Vector2(78, 151), Vector2(47, 154)], Color(1.0, 0.88, 0.64, 0.18), Color(0.02, 0.08, 0.08, 0.16))
	_grad_fill(canvas, [Vector2(147, 115), Vector2(181, 137), Vector2(188, 165), Vector2(159, 172), Vector2(152, 151)], Color(1.0, 0.80, 0.50, 0.12), Color(0.01, 0.07, 0.08, 0.40))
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
	_grad_fill(canvas, [Vector2(66, 120), Vector2(75, 93), Vector2(112, 84), Vector2(143, 95), Vector2(152, 120), Vector2(137, 131), Vector2(81, 131)], Color(1.0, 0.82, 0.52, 0.15), Color(0.02, 0.08, 0.09, 0.32))
	_grad_fill(canvas, [Vector2(75, 93), Vector2(112, 84), Vector2(143, 95), Vector2(129, 109), Vector2(94, 108), Vector2(83, 116)], Color(1.0, 0.88, 0.64, 0.20), Color(0.02, 0.08, 0.08, 0.18))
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
	_bg(canvas, Color("#141a32"), Color("#c56845"), Color("#1a2f28"), Vector2(164, 58), Color("#ffd38b"), Color("#ffad70"), 606)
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
	_grad_fill(canvas, [Vector2(42, 122), Vector2(74, 98), Vector2(130, 101), Vector2(165, 121), Vector2(170, 145), Vector2(139, 160), Vector2(73, 157), Vector2(43, 146)], Color(1.0, 0.82, 0.52, 0.14), Color(0.01, 0.07, 0.08, 0.38))
	Art.poly(canvas, [Vector2(63, 113), Vector2(88, 95), Vector2(134, 98), Vector2(154, 112), Vector2(126, 128), Vector2(81, 125)], Color("#668a7b"))
	_grad_fill(canvas, [Vector2(63, 113), Vector2(88, 95), Vector2(134, 98), Vector2(154, 112), Vector2(126, 128), Vector2(81, 125)], Color(1.0, 0.88, 0.64, 0.18), Color(0.02, 0.08, 0.08, 0.20))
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
	_bg(canvas, Color("#1a4555"), Color("#9cbb8c"), Color("#284335"), Vector2(150, 52), Color("#f6ffdc"), Color("#98ffd0"), 707)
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
	_grad_fill(canvas, Art.rr_points(o, 112.0, 50.0, 22.0, 4), Color(1.0, 0.98, 0.88, 0.16), Color(0.06, 0.14, 0.12, 0.30))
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
			_p_fallback_unit(canvas, art_id, time)
	_frame(canvas, Color("#f4d595"))
	_reset(canvas)

static func _p_fallback_unit(canvas: CanvasItem, art_id: String, time: float) -> void:
	# v0.7 的新增单位使用战场模型的大幅缩放入画，并重新铺设战区背景与舞台光，
	# 保证新兵种在编队栏、选中卡与图鉴里仍与旧肖像保持同一套厚涂视觉语言。
	var def := GameData.get_unit_def(art_id)
	var faction := int(def.get("faction", GameData.HUMAN))
	var enemy_side := faction != GameData.HUMAN
	var is_boss := bool(def.get("is_boss", false))
	var top := Color("#17363a") if not enemy_side else Color("#292344")
	var mid := Color("#b78355") if not enemy_side else Color("#b77e88")
	var bottom := Color("#192c27") if not enemy_side else Color("#182623")
	var light := Color("#ffe2a7") if not enemy_side else Color("#e8ddff")
	var accent := Color("#ffd28c") if not enemy_side else Color("#e9bcff")
	match art_id:
		"tactical_drone":
			top = Color("#12333f")
			mid = Color("#cf8b50")
			accent = Color("#9be9dc")
		"electronic_bird":
			top = Color("#0e3740")
			mid = Color("#6fae9a")
			accent = Color("#8ff0df")
		"emp_trooper":
			top = Color("#14313d")
			mid = Color("#7daac0")
			accent = Color("#9edcf2")
		"firebug":
			top = Color("#322619")
			mid = Color("#d27d42")
			accent = Color("#ffb56e")
		"teapot":
			top = Color("#2f2d22")
			mid = Color("#b28d5e")
			accent = Color("#ecc27a")
		"black_fox":
			top = Color("#0e1e24")
			mid = Color("#b18c5c")
			accent = Color("#f1bc72")
		"titan":
			top = Color("#11262f")
			mid = Color("#d69a57")
			accent = Color("#ffe0a0")
		"necromancer", "skeleton":
			top = Color("#201d33")
			mid = Color("#6d7d62")
			accent = Color("#a8d59d")
		"chaos_mage":
			top = Color("#311b27")
			mid = Color("#bf6f4f")
			accent = Color("#ffb173")
		"astral_marksman", "thunder_mage":
			top = Color("#15344a")
			mid = Color("#72a5b5")
			accent = Color("#b7e5f1")
		"astral_colossus":
			top = Color("#1a2345")
			mid = Color("#c38c66")
			accent = Color("#d8b4fa")
	_bg(canvas, top, mid, bottom, Vector2(146, 58), light, accent, 700 + (art_id.hash() % 97), true)
	# 舞台光与城市废墟纵深
	Art.ellipse(canvas, Vector2(100, 104), 80.0, 80.0, Color(accent, 0.07), 0.0)
	Art.ellipse(canvas, Vector2(100, 170), 60.0, 13.0, Color(0.015, 0.02, 0.018, 0.5), 0.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5107 + art_id.hash()
	for i in 8:
		var pr := Vector2(rng.randf_range(18, 182), rng.randf_range(22, 160))
		Art.circle(canvas, pr, rng.randf_range(0.8, 1.8), Color(light, rng.randf_range(0.09, 0.24)))
	for i in 3:
		var t := fposmod(time * 0.10 + float(i) * 0.31, 1.0)
		Art.circle(canvas, Vector2(35.0 + i * 45.0 + sin(t * 5.0 + i) * 9.0, 150.0 - t * 90.0), 1.5, Color(accent, 0.22 * (1.0 - t)))
	# 武器平台投影、单位轮廓与轮廓光
	Art.ellipse(canvas, Vector2(100, 163), 60.0, 12.0, Color(0.02, 0.03, 0.025, 0.34), 0.0)
	var use_scale := 1.42
	var draw_center := Vector2(100, 113)
	if art_id in ["emp_trooper", "firebug", "black_fox"]:
		# 步兵采用胸像式近景，裁去腿部，保留头盔与武器。
		draw_center = Vector2(100, 154)
		use_scale = 2.34
	elif art_id in ["tactical_drone", "electronic_bird"]:
		draw_center = Vector2(100, 120)
		use_scale = 1.64
	elif art_id == "teapot":
		draw_center = Vector2(100, 130)
		use_scale = 1.48
	elif art_id == "titan":
		draw_center = Vector2(100, 132)
		use_scale = 1.38
	elif is_boss:
		draw_center = Vector2(100, 132)
		use_scale = 1.24
	var stub := {
		"art": art_id, "faction": faction, "hp": 100, "max_hp": 100, "ap": 2, "name": "",
		"guard": false, "is_boss": is_boss, "role": str(def.get("role", "")),
		"rank": int(def.get("start_rank", 0)), "attacks_left": 2, "moved": false,
		"channeling": false, "barrage_target": Vector2i.ZERO
	}
	WarArt.draw_unit(canvas, draw_center, stub, GameData.HUMAN, false, false, time, use_scale, false)
	_frame_light(canvas, light if not is_boss else Color("#ffd99a"), -1.0)
	# 前层暗角与细碎烟尘，让模型与背景融合
	Art.ellipse(canvas, Vector2(100, 195), 95.0, 28.0, Color(0.02, 0.035, 0.03, 0.24), 0.0)
	for i in 4:
		Art.circle(canvas, Vector2(rng.randf_range(40, 164), rng.randf_range(150, 184)), rng.randf_range(1.0, 2.2), Color(0.72, 0.77, 0.66, 0.90 * rng.randf_range(0.12, 0.26)))

static func draw_structure(canvas: CanvasItem, rect: Rect2, st: Dictionary, player_faction: int, time: float = 0.0) -> void:
	_set_local(canvas, rect)
	var faction := int(st.get("faction", player_faction))
	var warm := faction == player_faction
	_bg(canvas, Color("#173c45") if warm else Color("#2c2542"), Color("#c98852") if warm else Color("#b7777d"), Color("#1f332d"), Vector2(152, 58), Color("#ffe3a8") if warm else Color("#e2dcff"), Color("#ffd18b") if warm else Color("#e3b8ff"), 900 + int(st.get("id", 0)))
	_frame_light(canvas, Color("#ffd08b") if warm else Color("#e0bdf2"), -1.0)
	Art.ellipse(canvas, Vector2(100, 170), 83.0, 19.0, Color(0.12, 0.18, 0.14, 0.26), 0.0)
	WarArt.draw_structure(canvas, Vector2(100, 112), st, player_faction, false, false, time, 1.46, false)
	_frame(canvas, Color("#f4d595") if warm else Color("#d7b8e8"))
	_reset(canvas)

# ---------------------------------------------------------------------------
# 战术辅助 AI「爱」
# ---------------------------------------------------------------------------

static func _ai_bg(canvas: CanvasItem) -> void:
	_bands(canvas, Color("#03151d"), Color("#0c3741"), Color("#081920"))
	# 工业吊顶、错层斜梁与两侧的高架/机柜剪影
	Art.poly(canvas, [Vector2(0, 0), Vector2(200, 0), Vector2(200, 20), Vector2(147, 13), Vector2(118, 28), Vector2(87, 12), Vector2(33, 24), Vector2(0, 17)], Color("#05161c", 0.62))
	Art.poly(canvas, [Vector2(0, 0), Vector2(38, 0), Vector2(25, 54), Vector2(35, 118), Vector2(26, 161), Vector2(34, 200), Vector2(0, 200)], Color("#06181d"))
	Art.poly(canvas, [Vector2(0, 36), Vector2(22, 50), Vector2(19, 168), Vector2(0, 182)], Color(0.11, 0.19, 0.17, 0.75))
	Art.polyline(canvas, [Vector2(3, 53), Vector2(18, 64), Vector2(16, 152)], Color("#ffc27e", 0.20), 1.6)
	Art.poly(canvas, [Vector2(200, 0), Vector2(171, 0), Vector2(180, 57), Vector2(168, 114), Vector2(179, 158), Vector2(170, 200), Vector2(200, 200)], Color("#06191f"))
	Art.poly(canvas, [Vector2(200, 54), Vector2(176, 67), Vector2(182, 164), Vector2(200, 176)], Color(0.06, 0.18, 0.22, 0.78))
	for i in 5:
		Art.rrect(canvas, Vector2(191, 70.0 + i * 19.0), 12.0, 7.0, 2.0, Color("#5ee1e5" if i % 2 == 0 else "#ffae5c", 0.14 + float(i) * 0.018))
		Art.circle(canvas, Vector2(185.5, 73.5 + i * 19.0), 0.9, Color("#affcf7", 0.44))
	for i in 4:
		Art.rrect(canvas, Vector2(12, 88.0 + i * 21.0), 7.0, 10.0, 2.0, Color("#ffb060", 0.15 + float(i) * 0.02))
		Art.circle(canvas, Vector2(17, 92.0 + i * 21.0), 0.8, Color("#ffe7b4", 0.45))
	# 线缆与吊灯
	Art.polyline(canvas, [Vector2(25, 14), Vector2(50, 32), Vector2(76, 21), Vector2(101, 32), Vector2(128, 18), Vector2(153, 32), Vector2(178, 16)], Color("#041116", 0.75), 1.6)
	Art.polyline(canvas, [Vector2(0, 58), Vector2(26, 74), Vector2(45, 65)], Color("#091a20", 0.7), 1.8)
	Art.polyline(canvas, [Vector2(200, 76), Vector2(175, 72), Vector2(152, 58)], Color("#091a20", 0.7), 1.8)
	Art.line(canvas, Vector2(64, 0), Vector2(64, 25), Color("#0a1d22", 0.8), 1.2)
	Art.circle(canvas, Vector2(64, 27), 6.0, Color("#ffb761", 0.12))
	Art.circle(canvas, Vector2(64, 27), 2.2, Color("#ffd089", 0.8))
	# 中景雾气与头部背后的环形微光
	Art.ellipse(canvas, Vector2(100, 160), 88.0, 20.0, Color(0.22, 0.55, 0.56, 0.10))
	Art.ellipse(canvas, Vector2(100, 185), 110.0, 30.0, Color(0.03, 0.10, 0.12, 0.40))
	Art.ellipse(canvas, Vector2(100, 80), 68.0, 74.0, Color(0.20, 0.62, 0.64, 0.09))
	Art.ellipse(canvas, Vector2(100, 80), 52.0, 58.0, Color(0.33, 0.88, 0.82, 0.055))
	# 冷光尘埃
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	for i in 18:
		var p := Vector2(rng.randf_range(5, 195), rng.randf_range(10, 182))
		Art.circle(canvas, p, rng.randf_range(0.5, 1.2), Color("#bdfcf4", rng.randf_range(0.16, 0.38)))

static func _ai_face(canvas: CanvasItem, c: Vector2, s: float) -> void:
	# 采用与干员一致的面部基础，再叠加仿生接缝与虹膜光环，避免与队伍其他立绘割裂。
	var skin := Color("#f0dfd5")
	var shade := Color("#c48f97")
	_face(canvas, c, s, skin, shade, Color("#54bcdc"), Color("#8aa5b5"), Color("#b76a7d"), "smile", false, true)
	Art.polyline(canvas, [c + Vector2(-16, 3) * s, c + Vector2(-19, 13) * s, c + Vector2(-14, 24) * s], Color("#d3b2b7", 0.45), 0.9 * s)
	Art.polyline(canvas, [c + Vector2(16, 2) * s, c + Vector2(19, 12) * s, c + Vector2(14, 25) * s, c + Vector2(6, 31) * s], Color("#d3b2b7", 0.40), 0.9 * s)
	Art.circle(canvas, c + Vector2(-20.5, 15.0) * s, 1.2 * s, Color("#93f5ef", 0.85))
	Art.circle(canvas, c + Vector2(-20.5, 15.0) * s, 3.0 * s, Color("#8df7f0", 0.14))
	Art.circle(canvas, c + Vector2(17.5, 21.0) * s, 1.0 * s, Color("#a5f8f1", 0.7))
	Art.polyline(canvas, [c + Vector2(13.0, 6.5) * s, c + Vector2(17.2, 10.0) * s, c + Vector2(15.0, 13.0) * s], Color("#e2ffff", 0.35), 0.8 * s)
	for side in [-1.0, 1.0]:
		var ex := c + Vector2(float(side) * 10.8, -2.0) * s
		Art.ring(canvas, ex + Vector2(0, 0.28) * s, 2.95 * 0.95 * s, Color(0.46, 0.95, 0.98, 0.28), 0.6 * s)
	Art.circle(canvas, c + Vector2(-27.0, 6.5) * s, 2.0 * s, Color("#203e47", 0.75))
	Art.circle(canvas, c + Vector2(-27.0, 6.5) * s, 0.9 * s, Color("#85f1ed", 0.8))

static func _p_ai(canvas: CanvasItem, time: float) -> void:
	_ai_bg(canvas)
	# 环形数据界面
	for i in 3:
		Art.ring(canvas, Vector2(100, 88), 61.0 + float(i) * 4.0 + sin(time * 0.6 + float(i)) * 1.0, Color(0.62, 0.98, 0.94, 0.12 - float(i) * 0.028), 1.4)
	for k in 20:
		var a := float(k) / 20.0 * TAU + time * 0.05
		var r1 := 75.0 if k % 4 == 0 else 72.5
		Art.line(canvas, Vector2(100, 88) + Vector2(cos(a), sin(a)) * 70.0, Vector2(100, 88) + Vector2(cos(a), sin(a)) * r1, Color(0.76, 1.0, 0.96, 0.25), 1.0)
	# 悬浮 HUD 面板
	Art.rrect(canvas, Vector2(46, 34), 48.0, 22.0, 3.5, Color(0.03, 0.12, 0.15, 0.56), Color(0.55, 0.98, 0.92, 0.34), 1.0)
	Art.line(canvas, Vector2(28, 30), Vector2(60, 30), Color(0.8, 1.0, 0.94, 0.28), 1.1)
	for i in 3:
		Art.line(canvas, Vector2(28, 37.0 + i * 3.5), Vector2(38.0 + i * 6.0, 37.0 + i * 3.5), Color(0.55, 0.95, 0.92, 0.22), 0.8)
	Art.circle(canvas, Vector2(64.5, 34.0), 1.7, Color("#a3fcf3", 0.65))
	Art.rrect(canvas, Vector2(164, 44), 37.0, 18.0, 3.0, Color(0.03, 0.12, 0.15, 0.50), Color(0.55, 0.98, 0.92, 0.30), 0.9)
	for i in 3:
		Art.line(canvas, Vector2(151, 38.0 + i * 4.4), Vector2(165.0 + float(i % 2) * 7.0, 38.0 + i * 4.4), Color(0.65, 1.0, 0.94, 0.25), 0.8)
	Art.ring(canvas, Vector2(177, 47), 3.0, Color(0.6, 1.0, 0.95, 0.45), 0.8)
	Art.rrect(canvas, Vector2(170, 158), 35.0, 28.0, 3.0, Color(0.03, 0.12, 0.14, 0.42), Color(0.5, 0.9, 0.85, 0.26), 0.8)
	for i in 4:
		Art.line(canvas, Vector2(156, 146.0 + i * 6.0), Vector2(181.0 - i * 2.0, 146.0 + i * 6.0), Color(0.62, 0.96, 0.9, 0.20), 0.7)
	# 暖左冷右的环境光
	_frame_light(canvas, Color("#ffc27e"), -1.0)
	_frame_light(canvas, Color("#8ff6ed"), 1.0)
	# 头部周围的暗色衬托与后排长发
	Art.ellipse(canvas, Vector2(100, 88), 56.0, 60.0, Color(0.015, 0.06, 0.075, 0.32))
	var back_hair: Array = [Vector2(100, 29), Vector2(75, 32), Vector2(56, 45), Vector2(45, 73), Vector2(38, 110), Vector2(30, 146), Vector2(23, 181), Vector2(47, 191), Vector2(62, 174), Vector2(68, 138), Vector2(73, 104), Vector2(80, 72), Vector2(120, 72), Vector2(128, 104), Vector2(133, 138), Vector2(139, 174), Vector2(154, 191), Vector2(178, 181), Vector2(170, 146), Vector2(161, 110), Vector2(154, 73), Vector2(144, 45), Vector2(125, 32)]
	Art.poly(canvas, back_hair, Color("#dbe8ed", 0.99))
	Art.polyline(canvas, back_hair, Color("#7896a5", 0.75), 1.6, true)
	# 内层暗发：把银白长发的体积分成几大块，而不是一整片白
	Art.poly(canvas, [Vector2(71, 48), Vector2(54, 78), Vector2(47, 116), Vector2(39, 158), Vector2(29, 180), Vector2(48, 187), Vector2(61, 164), Vector2(65, 126), Vector2(68, 91), Vector2(78, 62)], Color("#9fbac9", 0.82))
	Art.poly(canvas, [Vector2(129, 48), Vector2(146, 78), Vector2(153, 116), Vector2(162, 158), Vector2(171, 180), Vector2(153, 187), Vector2(140, 164), Vector2(136, 126), Vector2(132, 91), Vector2(122, 62)], Color("#a8c2ce", 0.76))
	Art.poly(canvas, [Vector2(80, 72), Vector2(72, 110), Vector2(76, 150), Vector2(88, 186), Vector2(100, 191), Vector2(112, 186), Vector2(124, 150), Vector2(128, 110), Vector2(120, 72)], Color("#7d9cab", 0.42))
	# 长发受光发束
	Art.polyline(canvas, [Vector2(72, 59), Vector2(55, 86), Vector2(47, 126), Vector2(38, 162)], Color("#f7ffff", 0.72), 1.8)
	Art.polyline(canvas, [Vector2(128, 59), Vector2(145, 86), Vector2(153, 126), Vector2(162, 162)], Color("#e9fbff", 0.62), 1.8)
	Art.polyline(canvas, [Vector2(65, 76), Vector2(52, 110), Vector2(47, 146), Vector2(37, 175)], Color("#ffffff", 0.40), 1.2)
	Art.polyline(canvas, [Vector2(135, 76), Vector2(148, 110), Vector2(153, 146), Vector2(163, 175)], Color("#c7f6ff", 0.42), 1.2)
	for i in 5:
		var hx := 52.0 + i * 8.5
		Art.polyline(canvas, [Vector2(100.0 - hx, 86.0 + i * 12.0), Vector2(100.0 - hx - 5.0, 122.0 + i * 10.0), Vector2(100.0 - hx - 4.0, 164.0 + i * 4.0)], Color("#6d8e9e", 0.28), 0.9)
		Art.polyline(canvas, [Vector2(100.0 + hx, 86.0 + i * 12.0), Vector2(100.0 + hx + 5.0, 122.0 + i * 10.0), Vector2(100.0 + hx + 4.0, 164.0 + i * 4.0)], Color("#6d8e9e", 0.24), 0.9)
	# 长发边缘飞散
	Art.polyline(canvas, [Vector2(31, 165), Vector2(20, 184), Vector2(25, 194)], Color("#c5e5ed", 0.55), 1.0)
	Art.polyline(canvas, [Vector2(170, 164), Vector2(181, 182), Vector2(176, 195)], Color("#ccecf2", 0.5), 1.0)
	Art.polyline(canvas, [Vector2(53, 168), Vector2(45, 184), Vector2(50, 194)], Color("#e6f8fb", 0.35), 0.9)
	# 肩部制服：白色陶瓷纤维、深青内衬与肩线
	Art.poly(canvas, [Vector2(25, 200), Vector2(41, 161), Vector2(76, 140), Vector2(124, 140), Vector2(159, 161), Vector2(175, 200)], Color("#dfecef"))
	Art.poly(canvas, [Vector2(41, 161), Vector2(76, 140), Vector2(100, 150), Vector2(124, 140), Vector2(159, 161), Vector2(143, 180), Vector2(100, 164), Vector2(57, 181)], Color("#f7fcfd", 0.98))
	Art.poly(canvas, [Vector2(25, 200), Vector2(41, 161), Vector2(57, 181), Vector2(51, 200)], Color("#203f4a", 0.98))
	Art.poly(canvas, [Vector2(175, 200), Vector2(159, 161), Vector2(143, 180), Vector2(149, 200)], Color("#1b3742", 0.98))
	_grad_fill(canvas, [Vector2(25, 200), Vector2(41, 161), Vector2(76, 140), Vector2(124, 140), Vector2(159, 161), Vector2(175, 200)], Color(1.0, 0.86, 0.60, 0.12), Color(0.02, 0.10, 0.12, 0.30))
	_grad_fill(canvas, [Vector2(41, 161), Vector2(76, 140), Vector2(100, 150), Vector2(124, 140), Vector2(159, 161), Vector2(143, 180), Vector2(100, 164), Vector2(57, 181)], Color(1.0, 0.96, 0.84, 0.16), Color(0.04, 0.13, 0.15, 0.20))
	Art.polyline(canvas, [Vector2(43, 165), Vector2(57, 188)], Color("#7ff5e9", 0.6), 1.7)
	Art.polyline(canvas, [Vector2(157, 165), Vector2(143, 188)], Color("#7ff5e9", 0.6), 1.7)
	Art.polyline(canvas, [Vector2(52, 195), Vector2(120, 195)], Color("#b1cdd3", 0.55), 1.2)
	Art.polyline(canvas, [Vector2(33, 196), Vector2(49, 166), Vector2(72, 145)], Color("#7d9ba4", 0.6), 1.2)
	Art.polyline(canvas, [Vector2(166, 196), Vector2(151, 165), Vector2(128, 145)], Color("#8da9b0", 0.55), 1.2)
	# 胸甲与两臂内衬的分片缝线
	Art.polyline(canvas, [Vector2(68, 147), Vector2(77, 165), Vector2(70, 185)], Color("#9db5bc", 0.6), 1.1)
	Art.polyline(canvas, [Vector2(132, 147), Vector2(123, 165), Vector2(130, 185)], Color("#9db5bc", 0.55), 1.1)
	for i in 3:
		Art.line(canvas, Vector2(86 + i * 5, 150), Vector2(86 + i * 5, 160), Color("#b9d1d5", 0.35), 0.8)
	Art.circle(canvas, Vector2(52, 168), 2.2, Color("#8ff8ef", 0.65))
	Art.circle(canvas, Vector2(52, 168), 6.0, Color("#8ff8ef", 0.12))
	Art.circle(canvas, Vector2(148, 168), 2.2, Color("#8ff8ef", 0.55))
	Art.circle(canvas, Vector2(148, 168), 6.0, Color("#8ff8ef", 0.10))
	# 胸前能量核心的底座和导管
	Art.line(canvas, Vector2(74, 162), Vector2(100, 176), Color("#4ae4d6", 0.85), 2.8)
	Art.line(canvas, Vector2(100, 176), Vector2(126, 162), Color("#4ae4d6", 0.85), 2.8)
	Art.line(canvas, Vector2(82, 169), Vector2(100, 178), Color("#dfecec", 0.55), 1.1)
	Art.line(canvas, Vector2(100, 178), Vector2(118, 169), Color("#dfecec", 0.55), 1.1)
	Art.rrect(canvas, Vector2(100, 178), 17.0, 17.0, 5.0, Color("#0b2c35", 0.85), Color("#b9faf4", 0.38), 1.0)
	Art.circle(canvas, Vector2(100, 178), 5.6, Color("#5ff4ea", 0.95))
	Art.circle(canvas, Vector2(100, 178), 11.5, Color("#5ff4ea", 0.14))
	Art.rrect(canvas, Vector2(100, 190), 17.0, 6.0, 2.0, Color("#c6dde2"), Color("#8db1b8", 0.6), 1.0)
	# 脸（高领压在颈部之上）
	_ai_face(canvas, Vector2(100, 80), 0.95)
	Art.poly(canvas, [Vector2(79, 125), Vector2(121, 125), Vector2(134, 146), Vector2(115, 158), Vector2(100, 153), Vector2(85, 158), Vector2(66, 146)], Color("#dfecef"))
	Art.poly(canvas, [Vector2(84, 128), Vector2(116, 128), Vector2(126, 145), Vector2(100, 151), Vector2(74, 145)], Color("#f7fcfd"))
	Art.polyline(canvas, [Vector2(83, 131), Vector2(100, 140), Vector2(117, 131)], Color("#9ab8c2", 0.65), 1.1)
	Art.polyline(canvas, [Vector2(86, 136), Vector2(100, 145), Vector2(114, 136)], Color("#50dcd2", 0.8), 1.4)
	Art.polyline(canvas, [Vector2(70, 146), Vector2(84, 157), Vector2(100, 153), Vector2(116, 157), Vector2(130, 146)], Color("#d7e9ea", 0.7), 1.2)
	Art.line(canvas, Vector2(100, 153), Vector2(100, 163), Color("#70e5dc", 0.55), 1.0)
	Art.circle(canvas, Vector2(72, 146), 1.5, Color("#7ff8f0", 0.7))
	Art.circle(canvas, Vector2(128, 146), 1.5, Color("#7ff8f0", 0.6))
	# 脸侧长发、刘海与分股
	var left_lock: Array = [Vector2(72, 58), Vector2(63, 80), Vector2(59, 113), Vector2(63, 150), Vector2(50, 186), Vector2(64, 180), Vector2(74, 148), Vector2(77, 113), Vector2(82, 82)]
	Art.poly(canvas, left_lock, Color("#e6f1f4", 0.98))
	Art.poly(canvas, [Vector2(67, 80), Vector2(64, 114), Vector2(66, 146), Vector2(56, 178), Vector2(63, 176), Vector2(72, 146), Vector2(73, 113), Vector2(77, 84)], Color("#afc8d2", 0.78))
	Art.polyline(canvas, left_lock, Color("#7897a6", 0.62), 1.2, true)
	Art.polyline(canvas, [Vector2(70, 70), Vector2(64, 105), Vector2(65, 142), Vector2(57, 174)], Color("#ffffff", 0.75), 1.4)
	Art.polyline(canvas, [Vector2(77, 85), Vector2(73, 117), Vector2(70, 149)], Color("#607f8e", 0.42), 1.0)
	Art.polyline(canvas, [Vector2(66, 92), Vector2(63, 124), Vector2(64, 153)], Color("#f5ffff", 0.32), 0.9)
	var right_lock: Array = [Vector2(128, 58), Vector2(137, 80), Vector2(141, 113), Vector2(137, 150), Vector2(150, 186), Vector2(136, 180), Vector2(126, 148), Vector2(123, 113), Vector2(118, 82)]
	Art.poly(canvas, right_lock, Color("#e6f1f4", 0.98))
	Art.poly(canvas, [Vector2(133, 80), Vector2(136, 114), Vector2(134, 146), Vector2(144, 178), Vector2(137, 176), Vector2(128, 146), Vector2(127, 113), Vector2(123, 84)], Color("#b6ced8", 0.72))
	Art.polyline(canvas, right_lock, Color("#7897a6", 0.60), 1.2, true)
	Art.polyline(canvas, [Vector2(130, 70), Vector2(136, 105), Vector2(135, 142), Vector2(143, 174)], Color("#ffffff", 0.70), 1.4)
	Art.polyline(canvas, [Vector2(123, 85), Vector2(127, 117), Vector2(130, 149)], Color("#607f8e", 0.40), 1.0)
	Art.polyline(canvas, [Vector2(135, 92), Vector2(138, 124), Vector2(137, 154)], Color("#f5ffff", 0.28), 0.9)
	# 刘海：从右侧分开，柔和地扫过额头
	var bang1: Array = [Vector2(103, 42), Vector2(90, 45), Vector2(77, 55), Vector2(70, 68), Vector2(78, 70), Vector2(89, 58), Vector2(100, 51)]
	Art.poly(canvas, bang1, Color("#f2fafb", 0.98))
	Art.polyline(canvas, [Vector2(100, 48), Vector2(89, 54), Vector2(80, 66)], Color("#a9c4cf", 0.72), 1.3)
	Art.polyline(canvas, bang1, Color("#84a2af", 0.55), 1.0, true)
	var bang2: Array = [Vector2(104, 43), Vector2(114, 46), Vector2(125, 56), Vector2(132, 69), Vector2(124, 72), Vector2(115, 59), Vector2(106, 52)]
	Art.poly(canvas, bang2, Color("#eef8f9", 0.98))
	Art.polyline(canvas, [Vector2(108, 49), Vector2(118, 57), Vector2(125, 69)], Color("#a9c4cf", 0.66), 1.2)
	Art.polyline(canvas, bang2, Color("#84a2af", 0.5), 1.0, true)
	var bang3: Array = [Vector2(103, 42), Vector2(96, 50), Vector2(92, 61), Vector2(95, 70), Vector2(102, 58), Vector2(106, 49)]
	Art.poly(canvas, bang3, Color("#fbfeff", 0.92))
	Art.polyline(canvas, [Vector2(102, 48), Vector2(97, 58), Vector2(96, 67)], Color("#b4cdd7", 0.60), 1.0)
	Art.polyline(canvas, [Vector2(74, 56), Vector2(69, 68), Vector2(72, 78)], Color("#ffffff", 0.34), 0.8)
	# 头顶发丝高光、根部分缝与冷色反光
	Art.polyline(canvas, [Vector2(74, 58), Vector2(82, 39), Vector2(103, 29), Vector2(127, 39), Vector2(136, 58)], Color("#ffffff", 0.78), 2.2)
	Art.polyline(canvas, [Vector2(82, 45), Vector2(103, 35), Vector2(124, 43)], Color("#ffffff", 0.48), 1.4)
	Art.polyline(canvas, [Vector2(80, 61), Vector2(88, 45), Vector2(102, 38)], Color("#7f9ba9", 0.6), 1.1)
	Art.polyline(canvas, [Vector2(115, 45), Vector2(124, 51), Vector2(130, 62)], Color("#87a5b2", 0.45), 0.9)
	# 银白发饰：弯月与垂珠
	Art.arc(canvas, Vector2(76, 51), 9.0, -1.0, 1.65, Color("#f8ffff", 0.95), 2.6)
	Art.arc(canvas, Vector2(76, 51), 5.4, -0.6, 1.2, Color("#a6fff5", 0.6), 1.1)
	Art.circle(canvas, Vector2(75, 59), 2.7, Color("#6ff4e4", 0.95))
	Art.circle(canvas, Vector2(75, 59), 6.4, Color("#6ff4e4", 0.18))
	Art.polyline(canvas, [Vector2(82, 63), Vector2(86, 76), Vector2(84, 86)], Color("#d4eff2", 0.65), 0.9)
	Art.circle(canvas, Vector2(84, 87), 1.6, Color("#9ffcf4", 0.8))
	# 耳边通讯器、天线与导线
	Art.circle(canvas, Vector2(133, 84), 6.4, Color("#eef9f8"))
	Art.ring(canvas, Vector2(133, 84), 6.4, Color("#9dc4c7", 0.85), 1.0)
	Art.circle(canvas, Vector2(134, 84), 3.1, Color("#54e8da", 0.92))
	Art.circle(canvas, Vector2(134, 84), 6.5, Color("#69f5e3", 0.15))
	Art.line(canvas, Vector2(138, 80), Vector2(143, 65), Color("#9fc4c5", 0.75), 1.2)
	Art.circle(canvas, Vector2(143.5, 63.5), 1.6, Color("#a8fff5", 0.85))
	Art.polyline(canvas, [Vector2(130, 90), Vector2(120, 102), Vector2(110, 104)], Color("#eefaf8", 0.85), 1.9)
	Art.circle(canvas, Vector2(109, 104), 2.0, Color("#d7fffa"))
	# 额前细发与面部反光
	Art.polyline(canvas, [Vector2(80, 57), Vector2(86, 48), Vector2(99, 41)], Color("#ffffff", 0.55), 1.2)
	Art.ellipse(canvas, Vector2(74, 88), 7.8, 3.0, Color(1.0, 0.68, 0.7, 0.20), 0.1)
	Art.ellipse(canvas, Vector2(128, 88), 7.8, 3.0, Color(1.0, 0.68, 0.7, 0.18), -0.1)
	# 最后压上两侧的冷暖和轮廓光
	_edge(canvas, [Vector2(61, 48), Vector2(49, 80), Vector2(42, 119), Vector2(34, 155)], Color(1.0, 0.80, 0.48, 0.32), 1.3, false, 2.4)
	_edge(canvas, [Vector2(139, 48), Vector2(151, 80), Vector2(158, 119), Vector2(166, 155)], Color(0.66, 1.0, 0.95, 0.38), 1.3, false, 2.8)
	_edge(canvas, [Vector2(29, 198), Vector2(44, 162), Vector2(75, 142)], Color(1.0, 0.80, 0.48, 0.26), 1.3)
	_edge(canvas, [Vector2(159, 162), Vector2(174, 198)], Color(0.66, 1.0, 0.95, 0.26), 1.2)
	# 胸前核心随时间的呼吸光
	var pulse := 0.5 + 0.5 * sin(time * 2.2)
	Art.circle(canvas, Vector2(100, 178), 13.0 + pulse * 3.0, Color("#6dfbea", 0.08 + pulse * 0.06))
	# 发尾的冷光与数字粒子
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

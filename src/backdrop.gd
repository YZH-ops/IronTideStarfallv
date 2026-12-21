class_name Backdrop
extends Control
## 战地手绘背景：低饱和天空、硝烟、雾林与两台战争机器。

var mode := "title"
var faction := GameData.HUMAN
var time := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 10.0 or h < 10.0:
		return
	var sc := clampf(min(w / 1440.0, h / 900.0), 0.68, 1.25)
	_draw_war_scene(w, h, sc)
	if mode == "campaign":
		# 战役界面保留明亮的天空与晨光，面板浮在手绘背景之上
		draw_rect(Rect2(0, 0, w, h), Color(0.04, 0.065, 0.06, 0.14))

func _vertical_gradient(top: Color, bottom: Color, steps: int = 36) -> void:
	var h := size.y
	var w := size.x
	for i in steps:
		var t := float(i) / float(max(1, steps - 1))
		draw_rect(Rect2(0, h * float(i) / float(steps), w, h / float(steps) + 2.0), top.lerp(bottom, t))

func _draw_war_scene(w: float, h: float, sc: float) -> void:
	# 天空：精灵世界的清晨——青蓝到杏金色的渐变
	_vertical_gradient(Color("#174a6b"), Color("#f6b873"), 48)
	# 左侧初升的太阳与金色晨雾
	_soft_glow(Vector2(w * 0.16, h * 0.55), 520.0 * sc, Color("#ffd28c"), 1.7)
	_soft_glow(Vector2(w * 0.34, h * 0.48), 380.0 * sc, Color("#ffae7a"), 0.55)
	draw_circle(Vector2(w * 0.15, h * 0.555), 74.0 * sc, Color(1.0, 0.87, 0.6, 0.88))
	draw_circle(Vector2(w * 0.15, h * 0.555), 90.0 * sc, Color(1.0, 0.8, 0.46, 0.16))
	# 右侧精灵之月与青绿色天光
	_soft_glow(Vector2(w * 0.86, h * 0.18), 390.0 * sc, Color("#9aefea"), 0.85)
	_soft_glow(Vector2(w * 0.80, h * 0.44), 450.0 * sc, Color("#79c8ac"), 0.45)
	var moon_c := Vector2(w * 0.875, h * 0.17)
	draw_circle(moon_c, 50.0 * sc, Color(0.82, 0.96, 0.95, 0.85))
	draw_circle(moon_c, 62.0 * sc, Color(0.68, 0.9, 0.88, 0.22))
	draw_circle(moon_c, 42.0 * sc, Color(0.94, 0.99, 0.93, 0.55))
	draw_circle(moon_c + Vector2(-15, 7) * sc, 34.0 * sc, Color(0.7, 0.83, 0.8, 0.22))
	# 天空的手绘干刷笔触
	for i in 42:
		var bx := w * fposmod(sin(float(i) * 9.17 + 0.9) * 8113.7, 1.0)
		var by := h * (0.03 + 0.46 * fposmod(sin(float(i) * 3.71 + 2.2) * 4111.3, 1.0))
		var bright := i % 2 == 0
		var bc := Color(0.95, 0.88, 0.72, 0.075) if bright else Color(0.08, 0.2, 0.24, 0.10)
		Art.ellipse(self, Vector2(bx, by), (24.0 + 60.0 * fposmod(sin(float(i) * 1.7) * 931.1, 1.0)) * sc, (2.0 + 3.5 * float(i % 4)) * sc, bc, -0.05)
	# 云层：大块手绘笔触
	_clouds(w, h, sc)
	# 远方山脊与林线
	_ridge(w, h, h * 0.53, 110.0 * sc, Color("#44656a"), 3.7, 0.9)
	_ridge(w, h, h * 0.59, 78.0 * sc, Color("#31574d"), 7.1, 2.1)
	_far_tree_line(w, h, sc)
	# 地平线上的远处火光与烟柱
	_distant_fires(w, h, sc)
	# 中景：被晨光唤醒的谷地
	draw_rect(Rect2(0, h * 0.61, w, h * 0.39), Color("#274c3a"))
	_ridge(w, h, h * 0.66, 46.0 * sc, Color("#213f32"), 11.4, 0.2)
	# 谷地上的金色草浪与远处水光
	for i in 5:
		Art.ellipse(self, Vector2(w * (0.18 + 0.18 * float(i)), h * (0.67 + 0.025 * float(i % 3))), w * 0.16, h * 0.022, Color(0.98, 0.78, 0.46, 0.07 - float(i) * 0.008), -0.05)
	# 右侧：古树与守望者
	_draw_tree_and_sentinel(w, h, sc)
	# 左侧：重装步行机
	_draw_walker(w, h, sc)
	# 地表薄雾与烟尘
	_fog_layers(w, h, sc)
	# 前景：烧焦的草、碎石和铁丝
	_foreground(w, h, sc)
	# 余烬与灰
	_draw_ash(w, h, sc)
	# 中央暗部，保证标题与菜单可读
	_center_darken(w, h)
	# 银幕暗角
	_vignette(w, h)

func _soft_glow(center: Vector2, radius: float, color: Color, strength: float) -> void:
	for i in 10:
		var t := float(i) / 10.0
		var r := radius * (1.0 - t * 0.75)
		draw_circle(center, r, Color(color.r, color.g, color.b, 0.075 * strength * (1.0 - t * 0.4)))

func _clouds(w: float, h: float, sc: float) -> void:
	var clouds := [
		[Vector2(0.10, 0.20), 0.20, 0.075, Color("#f6c29b"), 0.47],
		[Vector2(0.30, 0.13), 0.24, 0.070, Color("#e7c9aa"), 0.42],
		[Vector2(0.52, 0.22), 0.28, 0.085, Color("#93c6ce"), 0.42],
		[Vector2(0.76, 0.12), 0.23, 0.065, Color("#73b1be"), 0.43],
		[Vector2(0.93, 0.26), 0.17, 0.07, Color("#69a5b1"), 0.45],
		[Vector2(0.18, 0.36), 0.30, 0.070, Color("#f1ae84"), 0.38],
		[Vector2(0.48, 0.39), 0.34, 0.080, Color("#a9d1d4"), 0.25],
		[Vector2(0.83, 0.40), 0.30, 0.075, Color("#74b29a"), 0.34],
		[Vector2(0.63, 0.08), 0.20, 0.055, Color("#6aa3b2"), 0.38]
	]
	for c in clouds:
		var center: Vector2 = Vector2(w * float(c[0].x), h * float(c[0].y))
		center.x += sin(time * 0.02 + float(c[0].y) * 7.0) * 14.0 * sc
		var rx := w * float(c[1]) + sin(time * 0.015 + float(c[0].x) * 3.0) * 8.0
		var ry := h * float(c[2])
		var col: Color = c[3]
		Art.ellipse(self, center, rx, ry, Color(col, float(c[4])), 0.02)
		Art.ellipse(self, center + Vector2(-rx * 0.28, ry * 0.2), rx * 0.62, ry * 0.72, Color(col.lightened(0.06), float(c[4]) * 0.55), 0.04)
		Art.ellipse(self, center + Vector2(rx * 0.3, ry * 0.15), rx * 0.55, ry * 0.58, Color(col.darkened(0.12), float(c[4]) * 0.65), -0.03)
	# 右上月光与左侧晨光穿透云层
	for i in 3:
		var t := float(i) / 3.0
		draw_line(Vector2(w * 0.86, h * 0.15), Vector2(w * (0.64 - t * 0.09), h * (0.58 + t * 0.04)), Color(0.72, 0.95, 0.9, 0.055), 26.0 * sc)
		draw_line(Vector2(w * 0.87, h * 0.16), Vector2(w * (0.74 - t * 0.07), h * (0.6 + t * 0.03)), Color(0.68, 0.92, 0.88, 0.04), 17.0 * sc)
		draw_line(Vector2(w * 0.13, h * 0.54), Vector2(w * (0.38 + t * 0.08), h * (0.8 + t * 0.04)), Color(1.0, 0.82, 0.5, 0.07), 30.0 * sc)

func _ridge(w: float, h: float, base_y: float, amp: float, color: Color, seed_num: float, phase: float = 0.0) -> void:
	var pts: Array = [Vector2(-40, h + 30)]
	var steps := 30
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var x := -40.0 + (w + 80.0) * t
		var y := base_y - amp * (0.42 + 0.32 * sin(t * 8.0 + seed_num + phase) + 0.22 * sin(t * 21.0 + seed_num * 2.1) + 0.12 * sin(t * 43.0 + phase * 2.0))
		pts.append(Vector2(x, y))
	pts.append(Vector2(w + 40, h + 30))
	Art.poly(self, pts, Color(color, 0.94))

func _draw_pine_silhouette(canvas: CanvasItem, base: Vector2, height: float, color: Color, rng: RandomNumberGenerator) -> void:
	Art.line(canvas, base, base + Vector2(0, -height * 0.95), Color(color.darkened(0.15), 0.9), max(1.2, height * 0.035))
	for layer in 4:
		var t := float(layer) / 4.0
		var w := height * (0.28 - t * 0.06)
		var y := base.y - height * (0.28 + t * 0.58)
		var pts := [Vector2(base.x + rng.randf_range(-3, 3), y - height * 0.2), Vector2(base.x + w, y + height * 0.09), Vector2(base.x + w * 0.25, y + height * 0.04), Vector2(base.x - w, y + height * 0.08)]
		Art.poly(canvas, pts, Color(color, 0.95))

func _far_tree_line(w: float, h: float, sc: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 811
	for i in 38:
		var x := w * (0.02 + 0.96 * fposmod(sin(float(i) * 7.7 + 2.1) * 9173.3, 1.0))
		var gy := h * (0.605 + sin(float(i) * 1.9) * 0.012)
		var height := (22.0 + 34.0 * fposmod(sin(float(i) * 3.3) * 1531.1, 1.0)) * sc
		_draw_pine_silhouette(self, Vector2(x, gy), height, Color("#1e4636"), rng)
	# 远景林线的晨雾
	for i in 3:
		var y := h * (0.585 + float(i) * 0.012)
		Art.ellipse(self, Vector2(w * 0.5, y), w * 0.62, 26.0 * sc, Color(0.85, 0.82, 0.65, 0.11 - float(i) * 0.02))

func _distant_fires(w: float, h: float, sc: float) -> void:
	# 几处远处的火光与烟柱
	var fire_positions := [0.20, 0.25, 0.59]
	for i in fire_positions.size():
		var fx := w * float(fire_positions[i])
		var fy := h * 0.60
		var pulse := 0.6 + 0.4 * sin(time * 2.2 + float(i) * 1.9)
		Art.ellipse(self, Vector2(fx, fy - 2.0 * sc), 17.0 * sc, 5.5 * sc, Color(0.98, 0.54, 0.26, 0.24 + 0.09 * pulse))
		Art.circle(self, Vector2(fx, fy - 3.0 * sc), (1.7 + 0.6 * pulse) * sc, Color(1.0, 0.73, 0.38, 0.75))
		# 远处的断墙残骸
		Art.poly(self, [Vector2(fx - 22.0 * sc, fy), Vector2(fx - 20.0 * sc, fy - 16.0 * sc), Vector2(fx - 8.0 * sc, fy - 22.0 * sc), Vector2(fx - 4.0 * sc, fy - 9.0 * sc), Vector2(fx + 8.0 * sc, fy - 12.0 * sc), Vector2(fx + 14.0 * sc, fy)], Color("#30483d", 0.95))
		for k in 3:
			var t := fposmod(time * 0.03 + float(i) * 0.27 + float(k) * 0.33, 1.0)
			var sx := fx + sin(t * 4.0 + float(k) + i) * 9.0 * sc + t * 22.0 * sc
			Art.ellipse(self, Vector2(sx, fy - 14.0 * sc - t * 120.0 * sc), (9.0 + t * 22.0) * sc, (7.0 + t * 16.0) * sc, Color(0.62, 0.6, 0.52, 0.16 * (1.0 - t)))
	# 远处被烧毁的瞭望塔
	var tx := w * 0.61
	var ty := h * 0.60
	Art.rrect(self, Vector2(tx, ty - 42.0 * sc), 7.0 * sc, 84.0 * sc, 1.0, Color("#2b453b", 0.96))
	Art.poly(self, [Vector2(tx - 22.0 * sc, ty - 58.0 * sc), Vector2(tx, ty - 92.0 * sc), Vector2(tx + 20.0 * sc, ty - 54.0 * sc)], Color("#2b453b", 0.96))
	Art.line(self, Vector2(tx - 12.0 * sc, ty - 24.0 * sc), Vector2(tx + 14.0 * sc, ty - 20.0 * sc), Color("#32483d", 0.9), 2.2 * sc)

func _draw_tree_and_sentinel(w: float, h: float, sc: float) -> void:
	# 古树的巨大轮廓
	var ta := Vector2(w * 0.845, h * 0.735)
	# 背后被月光照亮的雾气
	_soft_glow(Vector2(w * 0.86, h * 0.36), 330.0 * sc, Color("#8dd6af"), 0.55)
	# 树干与板根
	var bark := Color("#2f3325", 0.98)
	var bark_hi := Color("#625437", 0.92)
	var trunk := [
		ta + Vector2(-92, 34) * sc, ta + Vector2(-64, 4) * sc, ta + Vector2(-52, -70) * sc,
		ta + Vector2(-28, -150) * sc, ta + Vector2(0, -196) * sc, ta + Vector2(34, -146) * sc,
		ta + Vector2(58, -64) * sc, ta + Vector2(72, 0) * sc, ta + Vector2(100, 34) * sc
	]
	Art.poly(self, trunk, bark)
	Art.poly(self, [ta + Vector2(-64, 4) * sc, ta + Vector2(-52, -70) * sc, ta + Vector2(-28, -150) * sc, ta + Vector2(0, -196) * sc, ta + Vector2(-12, -82) * sc, ta + Vector2(-20, 30) * sc], bark_hi)
	# 树皮沟壑
	for i in 5:
		var sx := -38.0 + float(i) * 19.0
		var pts: Array = []
		for j in 4:
			pts.append(ta + Vector2(sx + sin(float(j) * 1.2 + i) * 5.0, -110.0 + float(j) * 38.0) * sc)
		Art.polyline(self, pts, Color(0.12, 0.14, 0.09, 0.5), 2.0 * sc)
		Art.polyline(self, [pts[0] + Vector2(2, 0) * sc, pts[1] + Vector2(3, 0) * sc, pts[2] + Vector2(3, 0) * sc, pts[3] + Vector2(2, 0) * sc], Color(0.88, 0.68, 0.38, 0.35), 1.2 * sc)
	# 巨根
	for i in 7:
		var dir := -1.0 if i % 2 == 0 else 1.0
		var t := float(i / 2)
		Art.polyline(self, Art.bezier_pts(ta + Vector2(dir * (20.0 + t * 18.0), 4.0 + t * 22.0) * sc, ta + Vector2(dir * (56.0 + t * 25.0), 30.0) * sc, ta + Vector2(dir * (100.0 + t * 40.0), 40.0 + t * 12.0) * sc, 8), bark, (12.0 - t * 2.4) * sc)
	# 枝干：向左侧与上方伸展
	var branches := [
		[Vector2(-20, -150), Vector2(-90, -230), Vector2(-158, -262)],
		[Vector2(24, -160), Vector2(94, -234), Vector2(168, -252)],
		[Vector2(-8, -190), Vector2(-56, -276), Vector2(-82, -322)],
		[Vector2(12, -192), Vector2(38, -286), Vector2(62, -330)],
		[Vector2(-42, -108), Vector2(-140, -172), Vector2(-202, -164)],
		[Vector2(48, -112), Vector2(150, -168), Vector2(214, -154)],
		[Vector2(-64, -224), Vector2(-120, -292), Vector2(-118, -342)]
	]
	for b in branches:
		var p0 := ta + (b[0] as Vector2) * sc
		var p1 := ta + (b[1] as Vector2) * sc
		var p2 := ta + (b[2] as Vector2) * sc
		Art.polyline(self, Art.bezier_pts(p0, p1, p2, 12), Color("#2c3325", 0.97), 9.0 * sc)
		for k in 2:
			var endp := p2 + Vector2((-18.0 + 36.0 * k), -22.0) * sc
			Art.line(self, p2, endp, Color("#313424", 0.9), 3.2 * sc)
	# 树冠：先铺一层暗部体积，再用不规则叶团与刷痕叠出层次
	var clusters := [
		Vector2(-164, -266), Vector2(-70, -312), Vector2(50, -336), Vector2(152, -270),
		Vector2(-216, -182), Vector2(-108, -224), Vector2(4, -254), Vector2(114, -230),
		Vector2(214, -178), Vector2(-142, -338), Vector2(-34, -372), Vector2(92, -382),
		Vector2(170, -330), Vector2(-206, -252), Vector2(238, -238), Vector2(20, -306),
		Vector2(-70, -382), Vector2(64, -422)
	]
	# 底层连成一体的深绿叶幕
	for i in clusters.size():
		var bc := ta + (clusters[i] as Vector2) * sc
		Art.ellipse(self, bc, 62.0 * sc, 42.0 * sc, Color("#1e4e38", 0.72), -0.25 + float(i % 3) * 0.16)
	for i in clusters.size():
		var c := ta + (clusters[i] as Vector2) * sc
		var rx := (49.0 if i < 8 else 38.0) * sc
		var ry := rx * (0.66 + 0.1 * float(i % 3))
		_foliage_mass(c, rx, ry, i, sc, false)
		_foliage_mass(c + Vector2(-rx * 0.18, -ry * 0.22), rx * 0.66, ry * 0.58, i + 31, sc, true)
	# 精灵古树上缀着的银白花与微光
	for i in 30:
		var cl2 := clusters[i % clusters.size()] as Vector2
		var bp := ta + cl2 * sc + Vector2(sin(float(i) * 3.7 + 0.6) * 45.0, cos(float(i) * 2.1) * 28.0) * sc
		var bcol: Color = [Color("#fff2d2"), Color("#ffd2d9"), Color("#bdf5ff"), Color("#f9f1b8")][i % 4]
		Art.circle(self, bp, (1.8 + 0.8 * float(i % 3)) * sc, Color(bcol, 0.72))
		Art.circle(self, bp + Vector2(-1.0, -1.0) * sc, 0.9 * sc, Color(1, 1, 0.95, 0.85))
	# 叶团边缘的干刷飞白
	for i in 60:
		var cl := clusters[i % clusters.size()] as Vector2
		var c3 := ta + cl * sc + Vector2(sin(float(i) * 4.3) * 52.0, cos(float(i) * 2.7) * 32.0) * sc
		var lc := Color(0.52, 0.78, 0.48, 0.24) if i % 3 != 0 else Color(0.08, 0.26, 0.18, 0.36)
		Art.ellipse(self, c3, (5.0 + 8.0 * fposmod(sin(float(i) * 2.1) * 917.3, 1.0)) * sc, 2.0 * sc, lc, -0.35 + float(i % 5) * 0.15)
	# 让树冠融入晨雾
	for i in 3:
		Art.ellipse(self, ta + Vector2(10, -286 + i * 34) * sc, 260.0 * sc, 62.0 * sc, Color(0.55, 0.75, 0.62, 0.08), -0.15 + float(i) * 0.08)
	# 树冠下垂的光尘
	for i in 11:
		var c2 := ta + (clusters[i] as Vector2) * sc
		var t := fposmod(time * 0.035 + float(i) * 0.173, 1.0)
		var p := c2 + Vector2(sin(float(i) * 2.3 + t * 4.0) * 14.0, t * (118.0 + float(i % 4) * 12.0)) * sc
		Art.circle(self, p, 1.5 * sc, Color(0.86, 0.9, 0.58, 0.24 + 0.35 * (1.0 - t)))
	# 树下石阵与薄雾
	Art.ellipse(self, Vector2(w * 0.84, h * 0.78), 270.0 * sc, 52.0 * sc, Color(0.32, 0.55, 0.42, 0.36))
	for i in 3:
		var x := w * (0.735 + float(i) * 0.052)
		Art.rrect(self, Vector2(x, h * 0.76), 15.0 * sc, (30.0 + float(i % 2) * 14.0) * sc, 2.0, Color("#4c5140", 0.95))
		Art.line(self, Vector2(x - 4.0 * sc, h * 0.76 - 18.0 * sc), Vector2(x + 4.0 * sc, h * 0.76 - 22.0 * sc), Color(0.82, 0.76, 0.55, 0.45), 1.5 * sc)
		Art.ellipse(self, Vector2(x + 1.0, h * 0.79), 12.0 * sc, 5.0 * sc, Color(0.58, 0.78, 0.52, 0.35), 0.2)
	# 守望者：披风、鹿角与长杖
	var es := sc * 1.14
	var ea := Vector2(w * 0.782, h * 0.79)
	var sil := Color("#13291f", 0.97)
	# 披风与长袍
	Art.poly(self, [ea + Vector2(-15, -50) * es, ea + Vector2(13, -50) * es, ea + Vector2(32, 18) * es, ea + Vector2(-30, 20) * es, ea + Vector2(-22, -10) * es], sil)
	Art.poly(self, [ea + Vector2(-4, -48) * es, ea + Vector2(13, -48) * es, ea + Vector2(25, 18) * es, ea + Vector2(2, 20) * es], Color("#1e4030", 0.9))
	# 头与兜帽
	Art.circle(self, ea + Vector2(0, -60) * es, 10.5 * es, sil)
	Art.poly(self, [ea + Vector2(-11, -62) * es, ea + Vector2(0, -78) * es, ea + Vector2(12, -62) * es, ea + Vector2(8, -52) * es, ea + Vector2(-8, -52) * es], Color("#0b120e", 0.97))
	# 鹿角
	for sx in [-1.0, 1.0]:
		var base := ea + Vector2(sx * 7.0, -70) * es
		Art.line(self, base, base + Vector2(sx * 20.0, -32.0) * es, Color("#9cc3a4", 0.95), 2.6 * es)
		Art.line(self, base + Vector2(sx * 9.0, -15.0) * es, base + Vector2(sx * 28.0, -18.0) * es, Color("#9cc3a4", 0.95), 2.0 * es)
		Art.line(self, base + Vector2(sx * 15.0, -24.0) * es, base + Vector2(sx * 12.0, -40.0) * es, Color("#9cc3a4", 0.95), 1.8 * es)
	# 长杖与微弱月辉
	var staff_top := ea + Vector2(36, -108) * es + Vector2(0, sin(time * 0.9) * 2.0) * sc
	Art.line(self, ea + Vector2(28, 22) * es, staff_top, Color("#6b6545", 0.96), 3.2 * es)
	Art.arc(self, staff_top + Vector2(0, -10) * es, 10.0 * es, -2.7, 0.7, Color(0.78, 0.98, 0.82, 0.88), 2.0 * es)
	Art.circle(self, staff_top + Vector2(0, -10) * es, 4.6 * es, Color(0.72, 1.0, 0.84, 0.55 + 0.22 * sin(time * 1.4)))
	Art.circle(self, staff_top + Vector2(0, -10) * es, 1.8 * es, Color(1.0, 1.0, 0.9, 0.95))
	# 腰间佩刀
	Art.line(self, ea + Vector2(-16, -2) * es, ea + Vector2(18, 9) * es, Color("#8b8876", 0.55), 2.2 * es)
	# 披风边缘冷光
	Art.polyline(self, [ea + Vector2(-15, -50) * es, ea + Vector2(-22, -10) * es, ea + Vector2(-30, 20) * es], Color(0.78, 0.92, 0.72, 0.6), 1.8 * es)
	Art.polyline(self, [ea + Vector2(10, -48) * es, ea + Vector2(19, -8) * es, ea + Vector2(27, 15) * es], Color(0.65, 0.82, 0.64, 0.45), 1.4 * es)
	# 月光在兜帽和肩头的亮面
	Art.line(self, ea + Vector2(-9, -64) * es, ea + Vector2(2, -76) * es, Color(0.92, 0.98, 0.8, 0.65), 1.6 * es)

func _foliage_mass(center: Vector2, rx: float, ry: float, seed_i: int, sc: float, lit: bool) -> void:
	# 不做清晰描边，用多层不规则半透明笔触把叶团融在一起，接近油画罩染
	var rng := RandomNumberGenerator.new()
	rng.seed = 3001 + seed_i * 97
	for layer in 3:
		var pts: Array = []
		var n := 30
		var layer_scale := 1.0 + float(layer) * 0.035 + rng.randf_range(-0.02, 0.02)
		for i in n:
			var a := TAU * float(i) / float(n)
			var base := 1.0 + 0.15 * sin(a * 3.0 + float(seed_i) * 0.9) + 0.08 * sin(a * 7.0 + float(seed_i) * 1.7) + rng.randf_range(-0.06, 0.07)
			pts.append(center + Vector2(cos(a) * rx * (base * layer_scale + 0.05), sin(a) * ry * (base * layer_scale + 0.05)))
		var base_col := Color(0.1, 0.25, 0.17, 0.36) if not lit else Color(0.22, 0.44, 0.27, 0.28)
		Art.poly(self, pts, base_col)
	# 大笔触叠加：暗部与受光部
	for k in 14:
		var a2 := rng.randf_range(0.0, TAU)
		var dist := rng.randf_range(0.0, 0.62)
		var p := center + Vector2(cos(a2) * rx * dist, sin(a2) * ry * dist)
		var erx := rng.randf_range(0.16, 0.42) * rx
		var ery := rng.randf_range(0.10, 0.26) * ry
		var col: Color
		if lit:
			col = Color(0.38, 0.68, 0.36, rng.randf_range(0.10, 0.24)) if k % 3 != 0 else Color(0.62, 0.82, 0.42, rng.randf_range(0.08, 0.18))
			if k % 5 == 0:
				col = Color(0.98, 0.82, 0.46, rng.randf_range(0.06, 0.14))
			p += Vector2(0.16 * rx, -0.18 * ry)
		else:
			col = Color(0.04, 0.16, 0.11, rng.randf_range(0.16, 0.32)) if k % 2 == 0 else Color(0.12, 0.3, 0.2, rng.randf_range(0.10, 0.20))
		Art.ellipse(self, p, erx, ery, col, rng.randf_range(-0.6, 0.4))
	# 少量斜向刷痕
	for k in 5:
		var p2 := center + Vector2(rng.randf_range(-0.65, 0.65) * rx, rng.randf_range(-0.5, 0.5) * ry)
		var col2 := Color(0.62, 0.82, 0.48, 0.18) if lit else Color(0.05, 0.16, 0.11, 0.24)
		Art.ellipse(self, p2, rng.randf_range(0.18, 0.4) * rx, rng.randf_range(0.035, 0.075) * ry, col2, -0.4)

func _draw_walker(w: float, h: float, sc: float) -> void:
	sc *= 1.13
	var a := Vector2(w * 0.145, h * 0.80)
	var body := Color("#172c26", 0.98)
	var plate := Color("#284238", 0.98)
	var plate_hi := Color("#426555", 0.95)
	var rim := Color(1.0, 0.78, 0.47, 0.85)
	var rim_cool := Color(0.55, 0.9, 0.78, 0.5)
	# 背后暖光，为步行机勾边
	_soft_glow(a + Vector2(-10, -70) * sc, 330.0 * sc, Color("#ffc47e"), 0.55)
	# 阴影
	Art.ellipse(self, a + Vector2(8, 74) * sc, 130.0 * sc, 28.0 * sc, Color(0.10, 0.14, 0.10, 0.42))
	# 左腿（反关节）
	var leg_col := Color("#152922", 0.98)
	# 后腿
	Art.poly(self, [a + Vector2(24, -12) * sc, a + Vector2(52, -18) * sc, a + Vector2(72, 24) * sc, a + Vector2(56, 38) * sc, a + Vector2(40, 22) * sc], leg_col)
	Art.poly(self, [a + Vector2(52, 30) * sc, a + Vector2(84, 34) * sc, a + Vector2(74, 70) * sc, a + Vector2(44, 58) * sc], leg_col)
	Art.poly(self, [a + Vector2(40, 58) * sc, a + Vector2(78, 68) * sc, a + Vector2(98, 78) * sc, a + Vector2(42, 82) * sc, a + Vector2(24, 74) * sc], Color("#1b2f27", 0.98))
	Art.polyline(self, [a + Vector2(52, 30) * sc, a + Vector2(84, 34) * sc, a + Vector2(74, 70) * sc], rim_cool, 2.0 * sc)
	# 前腿
	Art.poly(self, [a + Vector2(-42, -14) * sc, a + Vector2(-14, -8) * sc, a + Vector2(-18, 26) * sc, a + Vector2(-42, 48) * sc, a + Vector2(-64, 26) * sc], leg_col)
	Art.poly(self, [a + Vector2(-64, 28) * sc, a + Vector2(-36, 46) * sc, a + Vector2(-42, 70) * sc, a + Vector2(-80, 68) * sc], leg_col)
	Art.poly(self, [a + Vector2(-80, 68) * sc, a + Vector2(-42, 70) * sc, a + Vector2(-22, 80) * sc, a + Vector2(-88, 82) * sc], Color("#1b2f27", 0.98))
	Art.polyline(self, [a + Vector2(-42, -14) * sc, a + Vector2(-64, 26) * sc, a + Vector2(-64, 28) * sc, a + Vector2(-80, 68) * sc], rim, 2.2 * sc)
	Art.circle(self, a + Vector2(-40, 46) * sc, 11.0 * sc, Color("#0e1410", 0.98))
	Art.ring(self, a + Vector2(-40, 46) * sc, 11.0 * sc, Color(0.3, 0.32, 0.26, 0.65), 1.6 * sc)
	Art.circle(self, a + Vector2(55, 36) * sc, 10.0 * sc, Color("#0d120f", 0.98))
	# 液压杆
	Art.line(self, a + Vector2(-34, -10) * sc, a + Vector2(-52, 34) * sc, Color(0.32, 0.31, 0.25, 0.7), 3.0 * sc)
	Art.line(self, a + Vector2(26, -8) * sc, a + Vector2(62, 32) * sc, Color(0.25, 0.27, 0.23, 0.6), 2.8 * sc)
	# 车身
	var hull := [
		a + Vector2(-78, -58) * sc, a + Vector2(-40, -86) * sc, a + Vector2(38, -82) * sc,
		a + Vector2(70, -52) * sc, a + Vector2(58, 0) * sc, a + Vector2(-54, 4) * sc, a + Vector2(-84, -24) * sc
	]
	Art.poly(self, hull, body)
	Art.poly(self, [a + Vector2(-78, -58) * sc, a + Vector2(-40, -86) * sc, a + Vector2(38, -82) * sc, a + Vector2(22, -54) * sc, a + Vector2(-56, -44) * sc], plate)
	Art.poly(self, [a + Vector2(-56, -44) * sc, a + Vector2(22, -54) * sc, a + Vector2(16, -12) * sc, a + Vector2(-48, -4) * sc], plate_hi)
	# 装甲板缝线与铆钉
	for i in 4:
		Art.line(self, a + Vector2(-42 + i * 17.0, -76 + i * 2.0) * sc, a + Vector2(-36 + i * 16.0, -22 + i * 1.0) * sc, Color(0.035, 0.045, 0.038, 0.8), 1.5 * sc)
	for i in 7:
		Art.circle(self, a + Vector2(-62 + i * 17.0, -62 + (i % 2) * 6.0) * sc, 1.5 * sc, Color(0.35, 0.31, 0.23, 0.65))
	# 车体前部斜面与观察窗
	Art.poly(self, [a + Vector2(22, -56) * sc, a + Vector2(66, -46) * sc, a + Vector2(42, -22) * sc, a + Vector2(16, -12) * sc], plate)
	Art.poly(self, [a + Vector2(30, -42) * sc, a + Vector2(54, -40) * sc, a + Vector2(46, -32) * sc, a + Vector2(28, -32) * sc], Color(0.1, 0.16, 0.14, 0.95))
	Art.line(self, a + Vector2(31, -37) * sc, a + Vector2(52, -36) * sc, Color(1.0, 0.78, 0.44, 0.78), 2.2 * sc)
	# 侧面拖曳的破布/伪装网
	Art.poly(self, [a + Vector2(-44, -36) * sc, a + Vector2(-18, -34) * sc, a + Vector2(-24, -4) * sc, a + Vector2(-52, 2) * sc], Color("#2a2b22", 0.9))
	Art.line(self, a + Vector2(-40, -30) * sc, a + Vector2(-42, -6) * sc, Color(0.44, 0.37, 0.27, 0.4), 1.5 * sc)
	Art.line(self, a + Vector2(-30, -32) * sc, a + Vector2(-28, -4) * sc, Color(0.44, 0.37, 0.27, 0.3), 1.2 * sc)
	# 炮塔
	var turret := [
		a + Vector2(-26, -86) * sc, a + Vector2(-12, -114) * sc, a + Vector2(26, -111) * sc,
		a + Vector2(46, -88) * sc, a + Vector2(38, -65) * sc, a + Vector2(-20, -64) * sc
	]
	Art.poly(self, turret, body)
	Art.poly(self, [a + Vector2(-26, -86) * sc, a + Vector2(-12, -114) * sc, a + Vector2(20, -112) * sc, a + Vector2(6, -88) * sc, a + Vector2(-14, -78) * sc], plate_hi)
	Art.polyline(self, [a + Vector2(-26, -86) * sc, a + Vector2(-12, -114) * sc, a + Vector2(26, -111) * sc, a + Vector2(46, -88) * sc], rim, 2.2 * sc)
	# 车长/驾驶舱盖
	Art.rrect(self, a + Vector2(-2, -118) * sc, 22.0 * sc, 12.0 * sc, 3.0 * sc, Color("#111712", 0.98))
	Art.line(self, a + Vector2(-7, -116) * sc, a + Vector2(8, -117) * sc, Color(0.7, 0.55, 0.33, 0.5), 2.0 * sc)
	Art.circle(self, a + Vector2(11, -123) * sc, 2.0 * sc, Color(0.82, 0.6, 0.32, 0.8))
	# 炮管：抬起指向右上方
	var gun_base := a + Vector2(30, -96) * sc
	var gun_tip := a + Vector2(172, -128) * sc
	Art.line(self, gun_base, gun_tip, Color("#172a24", 0.98), 12.0 * sc)
	Art.line(self, gun_base, gun_tip, Color("#345044", 0.98), 7.6 * sc)
	Art.line(self, gun_base + Vector2(0, -2.5) * sc, gun_tip + Vector2(-4, -3.5) * sc, Color(0.48, 0.43, 0.33, 0.5), 2.0 * sc)
	Art.rrect(self, gun_tip, 26.0 * sc, 15.0 * sc, 2.5 * sc, Color("#111611", 0.98), Color(0.33, 0.31, 0.24, 0.55), 1.2 * sc)
	Art.circle(self, gun_base + Vector2(2, 0) * sc, 16.0 * sc, Color("#0d120e", 0.98))
	Art.ring(self, gun_base + Vector2(2, 0) * sc, 16.0 * sc, Color(0.36, 0.32, 0.24, 0.65), 1.8 * sc)
	# 车尾排气与烟
	Art.rrect(self, a + Vector2(-74, -76) * sc, 16.0 * sc, 13.0 * sc, 2.0 * sc, Color("#101510", 0.95))
	for k in 3:
		var t := fposmod(time * 0.035 + float(k) * 0.33, 1.0)
		Art.ellipse(self, a + Vector2(-88.0 - t * 46.0, -84.0 - t * 70.0) * sc, (12.0 + t * 22.0) * sc, (9.0 + t * 16.0) * sc, Color(0.24, 0.24, 0.2, 0.15 * (1.0 - t) * 1.8), -0.2)
	# 车灯与把手
	Art.circle(self, a + Vector2(-67, -50) * sc, 4.2 * sc, Color("#2a2b22", 0.95))
	Art.circle(self, a + Vector2(-68, -50) * sc, 2.6 * sc, Color(1.0, 0.78, 0.42, 0.75 + 0.22 * sin(time * 1.6)))
	Art.circle(self, a + Vector2(-67, -50) * sc, 1.1 * sc, Color(1.0, 0.95, 0.75, 0.9))
	Art.line(self, a + Vector2(-28, -118) * sc, a + Vector2(2, -126) * sc, Color(0.3, 0.3, 0.25, 0.9), 2.0 * sc)
	# 车体上的小旗/识别布条
	Art.line(self, a + Vector2(-56, -82) * sc, a + Vector2(-74, -128) * sc, Color("#282820", 0.9), 2.2 * sc)
	Art.poly(self, [a + Vector2(-74, -128) * sc, a + Vector2(-104, -120) * sc, a + Vector2(-92, -106) * sc, a + Vector2(-68, -112) * sc], Color(0.38, 0.26, 0.18, 0.85))
	# 车体前的草与泥
	for i in 7:
		var x := -96.0 + float(i) * 26.0
		tuft_static(self, a + Vector2(x, 78.0 + sin(float(i) * 1.7) * 6.0) * sc, Color(0.26, 0.28, 0.2, 0.85), 1.3 * sc)
	# 随行的步兵剪影（强调尺度）
	_infantry_silhouette(a + Vector2(124, 2) * sc, 0.92 * sc, false)
	_infantry_silhouette(a + Vector2(146, 8) * sc, 0.84 * sc, true)
	_infantry_silhouette(a + Vector2(108, 12) * sc, 0.78 * sc, false)

func _infantry_silhouette(base: Vector2, s: float, crouch: bool) -> void:
	var col := Color("#163129", 0.97)
	var rim := Color(1.0, 0.8, 0.5, 0.7)
	if crouch:
		Art.poly(self, [base + Vector2(-9, 0) * s, base + Vector2(-5, -24) * s, base + Vector2(8, -27) * s, base + Vector2(13, -12) * s, base + Vector2(17, 0) * s], col)
		Art.line(self, base + Vector2(-5, -24) * s, base + Vector2(-12, -36) * s, col, 7.0 * s)
		Art.circle(self, base + Vector2(-3, -31) * s, 6.5 * s, col)
		Art.line(self, base + Vector2(-2, -20) * s, base + Vector2(28, -30) * s, Color("#18352c", 0.96), 2.6 * s)
	else:
		Art.poly(self, [base + Vector2(-8, 0) * s, base + Vector2(-5, -34) * s, base + Vector2(5, -38) * s, base + Vector2(9, -22) * s, base + Vector2(7, 0) * s], col)
		Art.line(self, base + Vector2(-5, -33) * s, base + Vector2(-1, 0) * s, Color(0.18, 0.2, 0.16, 0.5), 1.2 * s)
		Art.circle(self, base + Vector2(0, -46) * s, 7.0 * s, col)
		Art.ellipse(self, base + Vector2(0, -50) * s, 9.0 * s, 4.0 * s, Color("#0d130f", 0.98))
		Art.line(self, base + Vector2(4, -32) * s, base + Vector2(24, -20) * s, Color("#18352c", 0.96), 2.8 * s)
		Art.line(self, base + Vector2(22, -21) * s, base + Vector2(34, -34) * s, Color("#18352c", 0.96), 2.0 * s)
		Art.polyline(self, [base + Vector2(-5, -34) * s, base + Vector2(-5, -12) * s, base + Vector2(-6, 0) * s], rim, 1.4 * s)

func tuft_static(canvas: CanvasItem, pos: Vector2, color: Color, s: float) -> void:
	Art.line(canvas, pos, pos + Vector2(-5, -14) * s, color, 1.6 * s)
	Art.line(canvas, pos, pos + Vector2(1, -19) * s, color.lightened(0.08), 1.5 * s)
	Art.line(canvas, pos, pos + Vector2(7, -11) * s, color.darkened(0.08), 1.6 * s)

func _fog_layers(w: float, h: float, sc: float) -> void:
	# 几条横向雾带，遮住地平线和地面接缝
	var layers := [
		[h * 0.62, 0.58, Color(0.98, 0.8, 0.56, 0.13)],
		[h * 0.66, 0.64, Color(0.82, 0.86, 0.66, 0.11)],
		[h * 0.71, 0.70, Color(0.62, 0.82, 0.7, 0.10)],
		[h * 0.76, 0.74, Color(0.78, 0.86, 0.66, 0.10)]
	]
	for i in layers.size():
		var layer: Array = layers[i]
		var cy := float(layer[0]) + sin(time * 0.05 + float(i) * 1.3) * 5.0 * sc
		var col: Color = layer[2]
		Art.ellipse(self, Vector2(w * 0.5, cy), w * float(layer[1]), 40.0 * sc, col, 0.0)
		Art.ellipse(self, Vector2(w * 0.27, cy + 7.0 * sc), w * 0.3, 26.0 * sc, Color(col, col.a * 1.2), 0.0)
		Art.ellipse(self, Vector2(w * 0.73, cy - 4.0 * sc), w * 0.32, 30.0 * sc, Color(col, col.a * 1.1), 0.0)

func _foreground(w: float, h: float, sc: float) -> void:
	# 前景：被阳光照亮的草地与泥径
	var pts := [Vector2(-20, h + 20), Vector2(-20, h * 0.80), Vector2(w * 0.12, h * 0.77), Vector2(w * 0.3, h * 0.82), Vector2(w * 0.52, h * 0.80), Vector2(w * 0.7, h * 0.83), Vector2(w * 0.88, h * 0.79), Vector2(w + 20, h * 0.82), Vector2(w + 20, h + 20)]
	Art.poly(self, pts, Color("#1b3b2e", 0.98))
	# 草地与泥土笔触
	for i in 24:
		var x := w * fposmod(sin(float(i) * 5.17 + 1.2) * 7123.1, 1.0)
		var y := h * (0.83 + 0.14 * fposmod(sin(float(i) * 2.91 + 0.4) * 4371.7, 1.0))
		var rx := (40.0 + 80.0 * fposmod(sin(float(i) * 3.1) * 511.3, 1.0)) * sc
		var col := Color(0.34, 0.54, 0.34, 0.35) if i % 2 == 0 else Color(0.18, 0.3, 0.22, 0.32)
		Art.ellipse(self, Vector2(x, y), rx, (5.0 + 4.0 * float(i % 3)) * sc, col, -0.06)
		var warm := Color(0.95, 0.76, 0.42, 0.12) if i % 3 == 0 else Color(0.48, 0.7, 0.44, 0.10)
		Art.ellipse(self, Vector2(x + 40.0, y - 7.0), rx * 0.55, 3.0 * sc, warm, -0.08)
	# 草丛
	var rng := RandomNumberGenerator.new()
	rng.seed = 552
	for i in 28:
		var x2 := w * (float(i) / 27.0) + rng.randf_range(-12, 12)
		var y2 := h * (0.80 + 0.13 * fposmod(sin(float(i) * 2.3 + 0.7) * 819.1, 1.0))
		if i > 9 and i < 17:
			continue
		tuft_static(self, Vector2(x2, y2), Color(0.36, 0.58, 0.36, 0.9), rng.randf_range(0.9, 1.7) * sc)
		if i % 4 == 0:
			tuft_static(self, Vector2(x2 + 8.0 * sc, y2 + 2.0 * sc), Color(0.7, 0.62, 0.36, 0.8), 1.1 * sc)
	# 星辉野花
	for i in 22:
		var fx := w * fposmod(sin(float(i) * 4.3 + 2.2) * 6191.3, 1.0)
		var fy := h * (0.82 + 0.13 * fposmod(sin(float(i) * 2.7 + 1.3) * 3311.7, 1.0))
		var fc: Color = [Color("#ffe394"), Color("#ffc4c8"), Color("#b7ecff"), Color("#d5b5ff")][i % 4]
		Art.circle(self, Vector2(fx, fy), 2.2 * sc, Color(fc, 0.85))
		Art.circle(self, Vector2(fx - 0.7, fy - 0.7), 0.9 * sc, Color(1, 1, 0.94, 0.9))
	# 散落的旧机械零件与断矛
	Art.gear(self, Vector2(w * 0.35, h * 0.88), 14.0 * sc, Color(0.66, 0.55, 0.35, 0.72), 8, Color(0.22, 0.3, 0.24, 0.6), 0.4, 0.3)
	Art.circle(self, Vector2(w * 0.635, h * 0.9), 2.6 * sc, Color(0.86, 0.75, 0.48, 0.7))
	Art.line(self, Vector2(w * 0.44, h * 0.92), Vector2(w * 0.52, h * 0.85), Color(0.72, 0.58, 0.36, 0.7), 3.0 * sc)
	Art.line(self, Vector2(w * 0.31, h * 0.935), Vector2(w * 0.33, h * 0.86), Color(0.6, 0.5, 0.34, 0.65), 2.4 * sc)
	# 底部轻微压暗，便于界面阅读
	for i in 5:
		var t := float(i) / 5.0
		draw_rect(Rect2(0, h - (h * 0.12 * (1.0 - t) + 6.0), w, 20.0), Color(0, 0, 0, 0.035))

func _draw_ash(w: float, h: float, sc: float) -> void:
	# 清晨的光尘与星辉孢子，比灰烬更明亮
	for i in 38:
		var fx := fposmod(sin(float(i) * 17.31 + 3.7) * 17311.7, 1.0)
		var fy := fposmod(sin(float(i) * 31.11 + 9.1) * 23711.3, 1.0)
		var speed := 0.009 + 0.015 * fposmod(sin(float(i) * 5.3 + 1.9) * 431.7, 1.0)
		var y := fposmod(fy - time * speed, 1.0)
		var x := w * fx + sin(time * 0.4 + float(i) * 1.7) * 26.0 * sc
		var is_ember := i % 4 == 0
		var col := Color(1.0, 0.78, 0.46, 0.55) if is_ember else Color(0.72, 0.95, 0.9, 0.35)
		var r := (1.0 + 1.5 * fposmod(sin(float(i) * 3.3) * 391.1, 1.0)) * sc
		if is_ember:
			Art.circle(self, Vector2(x, y * h), r * 2.0, Color(col, 0.18))
		Art.circle(self, Vector2(x, y * h), r, col)

func _center_darken(w: float, h: float) -> void:
	# 标题区域后面的柔和暖暗部，保证文字可读但不压暗整幅画
	for i in 9:
		var t := float(i) / 9.0
		draw_circle(Vector2(w * 0.5, h * 0.45), (w * 0.42) * (1.0 - t * 0.72), Color(0.06, 0.08, 0.06, 0.012))
	# 顶/底部轻微暗带
	for i in 6:
		var t := float(i) / 6.0
		draw_rect(Rect2(0, 0, w, h * 0.10 * (1.0 - t) + 2.0), Color(0.04, 0.1, 0.1, 0.05 * (1.0 - t * 0.5)))
		draw_rect(Rect2(0, h - h * 0.11 * (1.0 - t), w, h * 0.11 * (1.0 - t) + 2.0), Color(0, 0, 0, 0.06 * (1.0 - t * 0.4)))

func _vignette(w: float, h: float) -> void:
	# 左右与四角的轻柔暗角
	for i in 8:
		var t := float(i) / 8.0
		var lw := w * 0.13 * (1.0 - t)
		draw_rect(Rect2(0, 0, lw, h), Color(0.02, 0.05, 0.05, 0.022))
		draw_rect(Rect2(w - lw, 0, lw, h), Color(0.02, 0.05, 0.05, 0.022))

class_name RouteMap
extends Control
## 战役地图：旧式军用测绘地图与三枚路线印章。

var faction := GameData.HUMAN
var mission_index := 0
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
	if w < 20.0 or h < 20.0:
		return
	var human := faction == GameData.HUMAN
	var accent := Color("#b39a6b") if human else Color("#91a68d")
	var rng := RandomNumberGenerator.new()
	rng.seed = 4117 + (0 if human else 23)
	# 地图纸基与内框
	Art.rrect(self, Vector2(w * 0.5, h * 0.5), w, h, 4.0, Color("#111510"), Color("#343a30"), 1.2)
	Art.rrect(self, Vector2(w * 0.5, h * 0.5), w - 8.0, h - 8.0, 3.0, Color("#141a13"), Color(accent, 0.22), 1.0)
	# 纸张污渍与刷痕
	for i in 70:
		var p := Vector2(rng.randf_range(4, w - 4), rng.randf_range(4, h - 4))
		var c := Color(0.30, 0.27, 0.19, rng.randf_range(0.025, 0.07)) if i % 2 == 0 else Color(0.02, 0.03, 0.02, rng.randf_range(0.05, 0.12))
		Art.ellipse(self, p, rng.randf_range(14.0, 52.0), rng.randf_range(2.0, 6.0), c, rng.randf_range(-0.25, 0.25))
	# 四角暗部
	var corners: Array = [Vector2(0, 0), Vector2(w, 0), Vector2(0, h), Vector2(w, h)]
	for i in 4:
		var c2: Vector2 = corners[i]
		Art.ellipse(self, c2, w * 0.22, h * 0.35, Color(0.01, 0.015, 0.012, 0.35), 0.0)
	# 等高线与山体阴影
	for i in 5:
		var pts: Array = []
		var base_y := h * (0.68 + float(i) * 0.035)
		for j in 30:
			var t := float(j) / 29.0
			pts.append(Vector2(w * (0.05 + 0.9 * t), base_y + sin(t * 8.0 + float(i) * 1.1) * (7.0 - float(i) * 0.6)))
		Art.polyline(self, pts, Color(0.48, 0.45, 0.35, 0.18), 1.0)
	Art.poly(self, [Vector2(-10, h * 0.94), Vector2(w * 0.06, h * 0.78), Vector2(w * 0.13, h * 0.86), Vector2(w * 0.2, h * 0.72), Vector2(w * 0.3, h * 0.9), Vector2(w * 0.32, h + 10)], Color("#0c110d", 0.55))
	Art.poly(self, [Vector2(w * 0.68, h + 10), Vector2(w * 0.73, h * 0.81), Vector2(w * 0.81, h * 0.74), Vector2(w * 0.88, h * 0.83), Vector2(w * 0.95, h * 0.72), Vector2(w + 10, h * 0.9), Vector2(w + 10, h + 10)], Color("#0b100c", 0.55))
	# 河流与浅滩：暗蓝灰的墨线
	var river: Array = []
	for i in 36:
		var t2 := float(i) / 35.0
		river.append(Vector2(w * (0.02 + 0.96 * t2), h * (0.62 + 0.12 * sin(t2 * 4.2 + 1.0) - 0.22 * t2 + 0.04 * sin(t2 * 13.0))))
	Art.polyline(self, river, Color(0.04, 0.06, 0.055, 0.55), 15.0)
	Art.polyline(self, river, Color("#3f5860", 0.50), 9.0)
	Art.polyline(self, river, Color("#6f8584", 0.22), 2.0)
	for ford_x in [0.33, 0.63]:
		var fy := h * (0.62 + 0.12 * sin(float(ford_x) * 4.2 + 1.0) - 0.22 * float(ford_x) + 0.04 * sin(float(ford_x) * 13.0))
		Art.line(self, Vector2(w * float(ford_x) - 9.0, fy - 6.0), Vector2(w * float(ford_x) + 9.0, fy + 6.0), Color(0.62, 0.55, 0.43, 0.55), 2.0)
	# 林区与地图标记（小簇针叶树，不用卡通三角形）
	for c in 12:
		var x := w * rng.randf_range(0.06, 0.94)
		var y := h * rng.randf_range(0.18, 0.76)
		if abs(x - w * 0.5) < w * 0.2 and y > h * 0.25 and y < h * 0.72:
			continue
		for k in 3:
			var tx := x + float(k) * 6.0 - 6.0
			var ty := y + float(k % 2) * 4.0
			Art.line(self, Vector2(tx, ty), Vector2(tx, ty - 12.0), Color(0.05, 0.07, 0.055, 0.8), 2.0)
			for layer in 2:
				var ly := ty - 5.0 - float(layer) * 6.0
				Art.poly(self, [Vector2(tx, ly - 10.0), Vector2(tx + 5.0, ly), Vector2(tx - 5.0, ly)], Color(0.11, 0.17, 0.13, 0.9))
	if human:
		# 人类阵营侧：远处的工坊与烟囱剪影
		for i in 3:
			var fx := w * (0.06 + float(i) * 0.05)
			var fh := 18.0 + float(i % 2) * 12.0
			Art.rrect(self, Vector2(fx, h - 22.0 - fh * 0.5), 22.0, fh, 1.0, Color(0.07, 0.08, 0.07, 0.8))
			Art.rrect(self, Vector2(fx - 9.0, h - 30.0 - fh), 4.0, 20.0, 1.0, Color(0.07, 0.08, 0.07, 0.8))
	else:
		# 精灵阵营侧：古树剪影
		for i in 3:
			var fx2 := w * (0.06 + float(i) * 0.055)
			Art.line(self, Vector2(fx2, h - 14.0), Vector2(fx2, h - 34.0 - float(i % 2) * 7.0), Color(0.06, 0.08, 0.06, 0.8), 3.0)
			for k in 3:
				Art.ellipse(self, Vector2(fx2 + float(k - 1) * 7.0, h - 38.0 - float(k % 2) * 7.0 - float(i % 2) * 5.0), 10.0, 6.0, Color(0.08, 0.12, 0.09, 0.85), float(k) * 0.4)
	# 罗盘
	_compass(Vector2(w - 48.0, h - 48.0), 22.0, accent)
	# 章节节点位置
	var pts := [Vector2(w * 0.17, h * 0.49), Vector2(w * 0.50, h * 0.33), Vector2(w * 0.83, h * 0.50)]
	# 路线：手绘虚线
	for seg in 2:
		var p0: Vector2 = pts[seg]
		var p1: Vector2 = pts[seg + 1]
		var mid := (p0 + p1) * 0.5 + Vector2(0.0, (-38.0 if seg == 0 else 34.0))
		var curve := Art.bezier_pts(p0, mid, p1, 28)
		var done: bool = seg < mission_index
		for i in curve.size():
			if i % 3 == 2:
				continue
			var col := Color(0.80, 0.72, 0.55, 0.80) if done else Color(0.58, 0.55, 0.44, 0.34)
			Art.ellipse(self, curve[i], 3.4 if done else 2.2, 1.6 if done else 1.2, col, 0.3)
	# 节点
	var key := "human" if human else "elf"
	for i in 3:
		var c: Vector2 = pts[i]
		var completed := i < mission_index
		var current := i == mission_index and mission_index < 3
		var locked := i > mission_index
		var col := accent if completed else (Ui.C_GOLD_BRIGHT if current else Color("#66706b"))
		if locked:
			Art.circle(self, c, 23.0, Color("#0d120e"))
			Art.ring(self, c, 23.0, Color("#3a4138"), 1.8)
			Art.rrect(self, c + Vector2(0, 4), 14.0, 11.0, 2.0, Color("#4c5349"))
			Art.arc(self, c + Vector2(0, -4), 5.5, PI, TAU, Color("#4c5349"), 2.0)
			Art.circle(self, c + Vector2(0, 4), 1.6, Color("#171d17"))
		else:
			if current:
				var pulse := 0.5 + 0.5 * sin(time * 2.6)
				Art.ring(self, c, 31.0 + pulse * 2.0, Color(col, 0.22 + 0.20 * pulse), 2.4)
				Art.ring(self, c, 36.0 + pulse * 2.0, Color(col, 0.08), 1.4)
			Art.circle(self, c, 26.0, Color("#0c100d"))
			Art.circle(self, c, 22.0, Color(col, 0.14 if completed else 0.20))
			Art.ring(self, c, 23.0, Color(col, 0.92), 2.0)
			Art.ring(self, c, 18.0, Color(col, 0.22), 1.0)
			if completed:
				Art.polyline(self, [c + Vector2(-9, 1), c + Vector2(-3, 8), c + Vector2(11, -8)], Color(0.84, 0.8, 0.67, 0.9), 3.0, false)
			else:
				var f := Ui.font("title_bold")
				draw_string(f, c + Vector2(-20, 9), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 40, 22, Color(col.lightened(0.16)))
		# 章节点位刻线
		for k in 4:
			var a := PI * 0.25 + float(k) * PI * 0.5
			Art.line(self, c + Vector2(cos(a), sin(a)) * 27.0, c + Vector2(cos(a), sin(a)) * 31.0, Color(col, 0.35 if not locked else 0.12), 1.2)
		# 文字
		var f_small := Ui.font("body")
		var f_title := Ui.font("title_bold")
		var mission_name := str(GameData.MISSIONS[i][key]["name"])
		var chapter_txt := str(GameData.MISSIONS[i].chapter) + (" · 已完成" if completed else (" · 下一战" if current else ""))
		var text_col := Ui.C_TEXT if not locked else Ui.C_DIM
		if current:
			text_col = Ui.C_GOLD_BRIGHT
		draw_string(f_small, Vector2(c.x - 100.0, c.y + 46.0), chapter_txt, HORIZONTAL_ALIGNMENT_CENTER, 200.0, 12, Color(col if not locked else Ui.C_DIM, 0.9))
		draw_string(f_title, Vector2(c.x - 110.0, c.y + 67.0), mission_name, HORIZONTAL_ALIGNMENT_CENTER, 220.0, 18, text_col)
	# 图例
	var legend := [["已完成", accent], ["下一战", Ui.C_GOLD_BRIGHT], ["未解锁", Color("#5f6863")]]
	var lx := w - 226.0
	for it in legend:
		Art.circle(self, Vector2(lx, 17.0), 3.2, it[1])
		draw_string(Ui.font("body"), Vector2(lx + 8.0, 21.0), str(it[0]), HORIZONTAL_ALIGNMENT_LEFT, 60.0, 11, Ui.C_MUTED)
		lx += 70.0
	# 左下角的手写比例尺记号
	Art.line(self, Vector2(18.0, h - 18.0), Vector2(82.0, h - 18.0), Color(0.62, 0.57, 0.44, 0.4), 1.4)
	for k in 4:
		Art.line(self, Vector2(18.0 + float(k) * 21.3, h - 22.0), Vector2(18.0 + float(k) * 21.3, h - 14.0), Color(0.62, 0.57, 0.44, 0.4), 1.2)
	draw_string(Ui.font("latin_light"), Vector2(88.0, h - 14.0), "FIELD CHART  ·  1 : 25000", HORIZONTAL_ALIGNMENT_LEFT, 220.0, 10, Color(0.6, 0.56, 0.45, 0.45))

func _compass(c: Vector2, r: float, accent: Color) -> void:
	Art.circle(self, c, r, Color(0.03, 0.04, 0.035, 0.35))
	Art.ring(self, c, r, Color(accent, 0.5), 1.2)
	Art.ring(self, c, r * 0.72, Color(accent, 0.22), 0.8)
	for i in 8:
		var a := float(i) * PI * 0.25 - PI * 0.5
		var inner := r * (0.25 if i % 2 == 0 else 0.55)
		var outer := r * (0.95 if i % 2 == 0 else 0.78)
		Art.line(self, c + Vector2(cos(a), sin(a)) * inner, c + Vector2(cos(a), sin(a)) * outer, Color(accent, 0.75 if i % 2 == 0 else 0.4), 1.6 if i % 2 == 0 else 1.0)
	draw_string(Ui.font("latin"), c + Vector2(-8.0, -r - 4.0), "N", HORIZONTAL_ALIGNMENT_CENTER, 16.0, 11, Color(accent, 0.8))

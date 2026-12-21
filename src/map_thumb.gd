class_name MapThumb
extends Control
## 战役选择界面的手绘战术预览：连续地形，不显示六边形网格。

var map_id := "austat"

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)

func _draw() -> void:
	var m: Dictionary = GameData.MAPS.get(map_id, {})
	if m.is_empty():
		return
	var w := size.x
	var h := size.y
	Art.rrect(self, Vector2(w * 0.5, h * 0.5), w, h, 6.0, Color("#0b0f0c"), Color("#343d34"), 1.2)
	var p := WarArt.palette(str(m.biome))
	var cols := int(m.cols)
	var rows := int(m.rows)
	var r: float = min((w - 24.0) / (float(cols) * 1.732 + 1.0), (h - 28.0) / (float(rows) * 1.5 + 0.5))
	r = max(r, 4.0)
	var hex_w: float = r * 1.732
	var row_h: float = r * 1.5
	var total_w: float = hex_w * (float(cols) + 0.5)
	var total_h: float = row_h * float(rows - 1) + r * 2.0
	var ox: float = (w - total_w) * 0.5
	var oy: float = (h - total_h) * 0.5 + 2.0
	# 一整块连续地面：特殊地形用相互重叠的柔和色块表示，而不是逐格六边形。
	draw_rect(Rect2(ox - r * 0.2, oy - r * 0.1, total_w + r * 0.4, total_h), (p.ground as Color).darkened(0.08))
	for row in range(rows):
		var line := str(m.rows_data[row])
		for c in range(cols):
			var ch := line.substr(c, 1)
			var terr := str(GameData.CHAR_TO_TERRAIN.get(ch, "plain"))
			var center := Vector2(ox + hex_w * (float(c) + (0.5 if row % 2 == 1 else 0.0) + 0.5), oy + r + float(row) * row_h)
			var col: Color = p.ground
			match terr:
				"forest":
					col = p.leaf
				"hill":
					col = p.hill
				"highpoint":
					col = p.hill_hi
				"trench":
					col = Color("#5a4835")
				"water":
					col = p.water
				"shallow":
					col = p.shallow
				"mountain":
					col = p.rock
			if terr != "plain":
				Art.ellipse(self, center, r * 1.22, r * 1.04, col.darkened(0.08))
			if terr == "forest":
				Art.circle(self, center + Vector2(-r * 0.2, -r * 0.15), r * 0.28, (p.leaf_hi as Color).darkened(0.15))
				Art.circle(self, center + Vector2(r * 0.25, r * 0.15), r * 0.23, (p.leaf_lo as Color).darkened(0.05))
			elif terr == "mountain":
				Art.poly(self, [center + Vector2(0, -r * 0.7), center + Vector2(r * 0.55, r * 0.35), center + Vector2(-r * 0.55, r * 0.35)], (p.rock_hi as Color).darkened(0.12))
			elif terr == "water":
				Art.ellipse(self, center + Vector2(0, 0), r * 0.55, r * 0.16, Color(0.55, 0.68, 0.67, 0.16))
			elif terr == "highpoint":
				Art.ring(self, center, r * 0.36, Color("#f2dba6", 0.8), 1.2)
				Art.circle(self, center, r * 0.16, Color("#ffe9b5", 0.9))
			elif terr == "trench":
				Art.line(self, center + Vector2(-r * 0.52, r * 0.1), center + Vector2(-r * 0.16, -r * 0.18), Color("#2c2118", 0.75), 1.4)
				Art.line(self, center + Vector2(-r * 0.16, -r * 0.18), center + Vector2(r * 0.16, r * 0.14), Color("#2c2118", 0.75), 1.4)
				Art.line(self, center + Vector2(r * 0.16, r * 0.14), center + Vector2(r * 0.5, -r * 0.1), Color("#2c2118", 0.75), 1.4)
	var center_px := Vector2(w * 0.5, h * 0.5)
	# 两侧阵营起点与推进方向
	var map_core_h: Vector2i = m.get("core_h", Vector2i(3, 7))
	var map_core_e: Vector2i = m.get("core_e", Vector2i(16, 6))
	var ph := _map_to_px(map_core_h, ox, oy, hex_w, row_h, r)
	var pe := _map_to_px(map_core_e, ox, oy, hex_w, row_h, r)
	Art.ring(self, ph, r * 1.35, Color("#a9c1b1", 0.8), 1.6)
	Art.circle(self, ph, r * 0.7, Color("#263c39"))
	Art.ring(self, pe, r * 1.55, Color("#c17a68", 0.85), 1.8)
	Art.circle(self, pe, r * 0.8, Color("#5a2d28"))
	Art.circle(self, pe, r * 0.35, Color("#d8b49a", 0.9))
	# 资源点与敌方防线属于需要侦察的情报，不在这张战役预览图上预先标明。
	# 进攻箭头
	Art.line(self, ph + Vector2(r * 1.8, 0), pe + Vector2(-r * 2.2, 0), Color(0.82, 0.72, 0.52, 0.35), 1.4)
	for i in 3:
		var t := (float(i) + 0.5) / 3.0
		var ap := ph.lerp(pe, t)
		Art.line(self, ap, ap + Vector2(-5, -4), Color(0.82, 0.72, 0.52, 0.4), 1.2)
		Art.line(self, ap, ap + Vector2(-5, 4), Color(0.82, 0.72, 0.52, 0.4), 1.2)
	# 底部标签与边框
	Art.rrect(self, Vector2(center_px.x, h - 15.0), w - 8.0, 20.0, 2.0, Color(0.02, 0.03, 0.025, 0.72))
	draw_string(Ui.font("body"), Vector2(12, h - 8), "奥斯塔特 · 城东推进路线", HORIZONTAL_ALIGNMENT_LEFT, w * 0.7, 10, Color(0.76, 0.72, 0.6, 0.82))
	draw_string(Ui.font("latin_light"), Vector2(w - 144, h - 8), "SECTOR 28 × 18", HORIZONTAL_ALIGNMENT_LEFT, 132, 9, Color(0.6, 0.56, 0.45, 0.55))

func _map_to_px(tile: Vector2i, ox: float, oy: float, hex_w: float, row_h: float, r: float) -> Vector2:
	return Vector2(ox + hex_w * (float(tile.x) + (0.5 if tile.y % 2 == 1 else 0.0) + 0.5), oy + r + float(tile.y) * row_h)

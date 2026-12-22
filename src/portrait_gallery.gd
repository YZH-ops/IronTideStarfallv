class_name PortraitGallery
extends Control
## 开发用立绘检视页：--qa=portraits

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#1f3b33"))
	draw_rect(Rect2(0, 0, size.x, 64), Color("#142a25"))
	draw_string(Ui.font("title_bold"), Vector2(26, 44), "厚涂立绘检视", HORIZONTAL_ALIGNMENT_LEFT, 500, 28, Ui.C_GOLD_BRIGHT)
	draw_string(Ui.font("body"), Vector2(size.x - 540, 40), "全兵种厚涂立绘 + 战术辅助 AI「爱」", HORIZONTAL_ALIGNMENT_LEFT, 520, 14, Color("#c6d1bf"))
	var ids: Array[String] = ["scout", "engineer", "mgunner", "grenadier", "sniper", "tank", "hound", "medic", "tactical_drone", "electronic_bird", "emp_trooper", "firebug", "teapot", "black_fox", "titan", "ai"]
	var cols := 8
	var gap := 12.0
	var cell_w: float = (size.x - 56.0 - gap * float(cols - 1)) / float(cols)
	var side: float = min(cell_w - 10.0, 260.0)
	var row_h := side + 98.0
	for i in ids.size():
		var col := i % cols
		var row := i / cols
		var cell := Vector2(28.0 + float(col) * (cell_w + gap), 84.0 + float(row) * row_h)
		var rect := Rect2(cell.x + (cell_w - side) * 0.5, cell.y, side, side)
		draw_rect(rect.grow(6), Color("#142b25"))
		if str(ids[i]) == "ai":
			PortraitArt.draw_ai(self, rect, 0.0)
			draw_string(Ui.font("semibold"), Vector2(cell.x, cell.y + side + 30.0), "战术辅助 AI · 爱", HORIZONTAL_ALIGNMENT_LEFT, cell_w, 14, Ui.C_GOLD_BRIGHT)
			draw_string(Ui.font("body"), Vector2(cell.x, cell.y + side + 50.0), "love / tactical link", HORIZONTAL_ALIGNMENT_LEFT, cell_w, 11, Color("#a9d9cf"))
		else:
			PortraitArt.draw_unit(self, rect, str(ids[i]), 0.0)
			var gid := "medic_drone" if str(ids[i]) == "medic" else str(ids[i])
			var d := GameData.get_unit_def(gid)
			draw_string(Ui.font("semibold"), Vector2(cell.x, cell.y + side + 30.0), str(d.name), HORIZONTAL_ALIGNMENT_LEFT, cell_w, 14, Ui.C_GOLD_BRIGHT)
			var call := str(d.get("callsign", ""))
			var sub := "%s · %s" % [str(ids[i]), str(d.title)]
			if call != "":
				sub = "%s · %s · %s" % [call, str(d.title), str(ids[i])]
			draw_string(Ui.font("body"), Vector2(cell.x, cell.y + side + 50.0), sub, HORIZONTAL_ALIGNMENT_LEFT, cell_w, 11, Color("#a9d9cf"))

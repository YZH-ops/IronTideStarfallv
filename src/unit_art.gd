class_name UnitArt
extends RefCounted
## 单位与建筑的程序化立绘。

const BRASS := Color("#c9a35a")
const BRASS_HI := Color("#efd394")
const BRASS_LO := Color("#7b5c2e")
const STEEL := Color("#8d9ea6")
const STEEL_HI := Color("#d3e0e2")
const STEEL_LO := Color("#4b5b62")
const IRON := Color("#232d33")
const CLOTH := Color("#7a322c")
const GLOW := Color("#6be8d2")
const FIRE := Color("#ffb356")
const SILVER := Color("#c6dae0")
const VIOLET := Color("#ad96ff")
const LEAF := Color("#4f9d76")
const LEAF_HI := Color("#a9e6b5")
const LEAF_LO := Color("#275b48")
const SKIN := Color("#e8d3b6")
const BARK := Color("#5b4030")
const BARK_LO := Color("#37261c")

# ---------------------------------------------------------------------------
# 单位
# ---------------------------------------------------------------------------

static func draw_unit(canvas: CanvasItem, center: Vector2, unit: Dictionary, player_faction: int, selected: bool = false, hovered: bool = false, time: float = 0.0, scale: float = 1.0, show_bars: bool = true) -> void:
	var faction := int(unit.faction)
	var team_col := Ui.C_TEAL if faction == player_faction else Ui.C_RED
	var is_boss := bool(unit.get("is_boss", false))
	var s := scale
	if is_boss:
		s *= 1.17
	var ring_center := center + Vector2(0, 20.0 * s)
	var o := center + Vector2(0, -2.0 * s)
	var pulse := 0.5 + 0.5 * sin(time * 3.0)
	# 阴影与底座
	Art.ellipse(canvas, ring_center + Vector2(0, 9.0 * s), 31.0 * s, 11.0 * s, Color(0, 0, 0, 0.34))
	if is_boss:
		Art.ring(canvas, center + Vector2(0, 4.0 * s), 38.0 * s + pulse * 2.0, Color(0.97, 0.78, 0.42, 0.35 + pulse * 0.25), 3.5 * s)
		Art.circle(canvas, center + Vector2(0, 4.0 * s), 34.0 * s, Color(0.95, 0.68, 0.35, 0.06 + pulse * 0.04))
	Art.circle(canvas, ring_center, 28.0 * s, Color(0.04, 0.07, 0.09, 0.86))
	Art.circle(canvas, ring_center, 25.0 * s, Color(team_col, 0.17))
	Art.ring(canvas, ring_center, 28.0 * s, Color(team_col, 0.9), 2.7 * s)
	Art.ring(canvas, ring_center, 22.5 * s, Color(team_col, 0.28), 1.2 * s)
	if selected:
		Art.ring(canvas, ring_center, 33.5 * s + pulse * 1.8, Color("#f0d18b"), 2.4 * s)
		Art.ring(canvas, ring_center, 37.0 * s + pulse * 2.4, Color(0.94, 0.82, 0.55, 0.25), 1.4 * s)
	elif hovered:
		Art.ring(canvas, ring_center, 32.0 * s, Color(1, 1, 1, 0.45), 1.8 * s)
	# 身体
	var art := str(unit.art)
	match art:
		"engineer":
			_human_engineer(canvas, o, s, time)
		"guard":
			_human_guard(canvas, o, s, time)
		"rifleman":
			_human_rifleman(canvas, o, s, time)
		"mortar":
			_human_mortar(canvas, o, s, time)
		"steam":
			_human_steam(canvas, o, s, time)
		"lorekeeper":
			_elf_lorekeeper(canvas, o, s, time)
		"dancer":
			_elf_dancer(canvas, o, s, time)
		"ranger":
			_elf_ranger(canvas, o, s, time)
		"mage":
			_elf_mage(canvas, o, s, time)
		"ent":
			_elf_ent(canvas, o, s, time)
		_:
			Art.circle(canvas, o, 18.0 * s, STEEL)
	if is_boss:
		var crown_pos := o + Vector2(0, -52.0) * s
		Art.draw_icon(canvas, "crown", crown_pos, 28.0 * s, Color("#f2d28e"))
	# 状态与血条
	if bool(unit.get("guard", false)):
		Art.draw_icon(canvas, "shield", center + Vector2(-29.0 * s, -28.0 * s), 19.0 * s, Color("#8fdbe8"))
	if show_bars:
		var bar_w := 54.0 * s
		var bar_h := 5.5 * s
		var bar := Rect2(center.x - bar_w * 0.5, center.y + 37.5 * s, bar_w, bar_h)
		Art.rrect(canvas, bar.get_center(), bar_w + 4.0 * s, bar_h + 4.0 * s, 3.0 * s, Color(0.03, 0.05, 0.06, 0.88), Color(0.55, 0.62, 0.64, 0.5), 1.0)
		var ratio: float = clampf(float(unit.hp) / float(unit.max_hp), 0.0, 1.0)
		var hp_col := Color("#7bd78e") if ratio > 0.5 else (Color("#e2bf67") if ratio > 0.25 else Color("#ef6f78"))
		if faction != player_faction and not is_boss:
			hp_col = Color("#e56c72") if ratio > 0.25 else Color("#c34c58")
		if ratio > 0.0:
			var fw: float = max(3.0, (bar_w - 2.0 * s) * ratio)
			var fill := Rect2(bar.position.x + 1.0 * s, bar.position.y + 1.0 * s, fw, bar_h - 2.0 * s)
			Art.rrect(canvas, fill.get_center(), fill.size.x, fill.size.y, 2.0 * s, hp_col)
		if faction == player_faction:
			for i in 2:
				var p := center + Vector2(-5.0 * s + float(i) * 10.0 * s, 48.5 * s)
				Art.circle(canvas, p, 3.3 * s, Color("#f0d18b") if int(unit.ap) > i else Color(0.16, 0.21, 0.23, 0.95))
				if int(unit.ap) > i:
					Art.circle(canvas, p, 1.4 * s, Color("#fff2c8"))
		if is_boss:
			Art.ellipse(canvas, center + Vector2(0, 37.5 * s), 63.0 * s, 11.0 * s, Color(0.02, 0.03, 0.04, 0.8))
			_label_centered(canvas, str(unit.name), center + Vector2(0, 40.5 * s), 17, Color("#f5d899"))

static func _label_centered(canvas: CanvasItem, text: String, center: Vector2, size: int, color: Color) -> void:
	var f := Ui.font("semibold")
	var w := 260.0
	canvas.draw_string(f, center + Vector2(-w * 0.5 + 1.0, size * 0.35 + 1.0), text, HORIZONTAL_ALIGNMENT_CENTER, w, size, Color(0, 0, 0, 0.8))
	canvas.draw_string(f, center + Vector2(-w * 0.5, size * 0.35), text, HORIZONTAL_ALIGNMENT_CENTER, w, size, color)

static func _legs(canvas: CanvasItem, o: Vector2, s: float, x1: float = 8.0, w: float = 10.0, color: Color = STEEL_LO) -> void:
	for sx in [-1.0, 1.0]:
		Art.rrect(canvas, o + Vector2(sx * x1, 22.0) * s, w * s, 18.0 * s, 3.0 * s, color, IRON, 1.4 * s)
		Art.rrect(canvas, o + Vector2(sx * x1, 30.0) * s, (w + 3.0) * s, 6.0 * s, 2.0 * s, IRON)

static func _human_engineer(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	_legs(canvas, o, s, 8.0, 10.0)
	# 背包与气罐
	Art.rrect(canvas, o + Vector2(-18, -3) * s, 15.0 * s, 26.0 * s, 4.0 * s, BRASS_LO, IRON, 1.5 * s)
	Art.rrect(canvas, o + Vector2(-19, -12) * s, 11.0 * s, 9.0 * s, 3.0 * s, BRASS)
	Art.line(canvas, o + Vector2(-13, -16) * s, o + Vector2(-4, -26) * s, STEEL, 2.4 * s)
	# 左臂
	Art.line(canvas, o + Vector2(-15, 0) * s, o + Vector2(-22, 12) * s, STEEL_LO, 6.0 * s)
	Art.circle(canvas, o + Vector2(-22, 13) * s, 4.5 * s, STEEL)
	# 躯干与胸甲
	Art.rrect(canvas, o + Vector2(0, 4) * s, 31.0 * s, 32.0 * s, 9.0 * s, STEEL_LO, IRON, 2.0 * s)
	Art.rrect(canvas, o + Vector2(0, 2) * s, 21.0 * s, 20.0 * s, 4.5 * s, BRASS, BRASS_HI, 1.2 * s)
	for px in [-6.0, 6.0]:
		Art.circle(canvas, o + Vector2(px, -3.0) * s, 1.4 * s, BRASS_LO)
	Art.line(canvas, o + Vector2(-7, 8) * s, o + Vector2(7, 8) * s, BRASS_LO, 1.5 * s)
	# 肩甲
	Art.circle(canvas, o + Vector2(-17, -5) * s, 7.2 * s, BRASS)
	Art.circle(canvas, o + Vector2(16, -5) * s, 7.2 * s, BRASS)
	Art.ring(canvas, o + Vector2(-17, -5) * s, 7.2 * s, BRASS_LO, 1.2 * s)
	# 右臂与扳手
	Art.line(canvas, o + Vector2(15, 1) * s, o + Vector2(23, 9) * s, STEEL_LO, 6.0 * s)
	Art.circle(canvas, o + Vector2(24, 10) * s, 4.2 * s, STEEL_HI)
	Art.line(canvas, o + Vector2(22, 11) * s, o + Vector2(31, -5) * s, STEEL_HI, 3.6 * s)
	Art.arc(canvas, o + Vector2(32.5, -8.5) * s, 5.2 * s, 0.3, 2.4, STEEL_HI, 3.2 * s)
	# 头部
	Art.circle(canvas, o + Vector2(0, -22) * s, 11.0 * s, STEEL_LO)
	Art.circle(canvas, o + Vector2(0, -24) * s, 9.0 * s, BRASS)
	Art.rrect(canvas, o + Vector2(1, -22) * s, 14.0 * s, 5.2 * s, 2.2 * s, IRON)
	Art.circle(canvas, o + Vector2(5, -22) * s, 1.8 * s, GLOW)
	Art.line(canvas, o + Vector2(7, -31) * s, o + Vector2(11, -41) * s, STEEL, 1.8 * s)
	Art.circle(canvas, o + Vector2(11, -42) * s, 2.0 + sin(time * 3.0) * 0.4, GLOW)

static func _human_guard(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	_legs(canvas, o, s, 10.0, 12.0)
	# 右臂与战锤
	Art.line(canvas, o + Vector2(20, 1) * s, o + Vector2(28, 12) * s, STEEL_LO, 8.0 * s)
	Art.line(canvas, o + Vector2(26, 16) * s, o + Vector2(35, -20) * s, BRASS_LO, 4.6 * s)
	Art.rrect(canvas, o + Vector2(36, -23) * s, 17.0 * s, 12.0 * s, 2.5 * s, STEEL_HI, IRON, 1.5 * s)
	# 躯干
	Art.rrect(canvas, o + Vector2(0, 3) * s, 42.0 * s, 36.0 * s, 11.0 * s, STEEL_LO, IRON, 2.2 * s)
	Art.rrect(canvas, o + Vector2(2, 1) * s, 28.0 * s, 24.0 * s, 6.0 * s, BRASS_LO, BRASS, 1.4 * s)
	Art.line(canvas, o + Vector2(-8, -6) * s, o + Vector2(10, 8) * s, Color(BRASS_HI, 0.5), 2.0 * s)
	# 肩甲
	for sx in [-1.0, 1.0]:
		Art.circle(canvas, o + Vector2(sx * 25.0, -7.0) * s, 12.0 * s, STEEL)
		Art.circle(canvas, o + Vector2(sx * 25.0, -9.0) * s, 8.0 * s, BRASS)
		Art.ring(canvas, o + Vector2(sx * 25.0, -7.0) * s, 12.0 * s, IRON, 1.8 * s)
		Art.poly(canvas, [o + Vector2(sx * 33.0, -18.0) * s, o + Vector2(sx * 40.0, -27.0) * s, o + Vector2(sx * 27.0, -17.0) * s], BRASS_HI)
	# 头
	Art.circle(canvas, o + Vector2(0, -27) * s, 11.5 * s, STEEL)
	Art.circle(canvas, o + Vector2(0, -29) * s, 9.5 * s, BRASS)
	Art.rrect(canvas, o + Vector2(1, -27) * s, 15.0 * s, 5.0 * s, 2.2 * s, IRON)
	Art.circle(canvas, o + Vector2(5, -27) * s, 1.8 * s, GLOW)
	Art.line(canvas, o + Vector2(0, -37) * s, o + Vector2(0, -45) * s, BRASS_HI, 3.0 * s)
	# 塔盾
	var sc := o + Vector2(-19, 8) * s
	var shp := Art.shield_shape(sc, 29.0 * s, 45.0 * s)
	Art.poly(canvas, shp, BRASS)
	Art.polyline(canvas, shp, BRASS_HI, 2.0 * s, true)
	var inner := Art.shield_shape(sc, 20.0 * s, 32.0 * s)
	Art.poly(canvas, inner, BRASS_LO)
	Art.polyline(canvas, inner, Color("#e8c982"), 1.4 * s, true)
	Art.gear(canvas, sc + Vector2(0, -2) * s, 7.0 * s, BRASS_HI, 8, Color("#3d2f1b"), time * 0.04, 0.3)

static func _human_rifleman(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 披风
	Art.poly(canvas, [o + Vector2(-12, -4) * s, o + Vector2(-22, 22) * s, o + Vector2(-4, 22) * s, o + Vector2(0, 2) * s], COLOR_CLOTH_DARK())
	_legs(canvas, o, s, 7.0, 9.0)
	# 躯干
	Art.rrect(canvas, o + Vector2(0, 4) * s, 27.0 * s, 32.0 * s, 8.0 * s, STEEL_LO, IRON, 2.0 * s)
	Art.rrect(canvas, o + Vector2(0, 0) * s, 18.0 * s, 16.0 * s, 4.0 * s, STEEL)
	Art.line(canvas, o + Vector2(-5, 8) * s, o + Vector2(6, 8) * s, BRASS, 2.0 * s)
	# 肩
	for sx in [-1.0, 1.0]:
		Art.circle(canvas, o + Vector2(sx * 16.0, -5.0) * s, 6.4 * s, BRASS)
	# 头
	Art.circle(canvas, o + Vector2(0, -22) * s, 10.5 * s, STEEL_LO)
	Art.circle(canvas, o + Vector2(0, -24) * s, 8.5 * s, STEEL)
	Art.rrect(canvas, o + Vector2(2, -23) * s, 13.0 * s, 4.8 * s, 2.2 * s, IRON)
	Art.circle(canvas, o + Vector2(6, -23) * s, 1.9 * s, GLOW)
	Art.line(canvas, o + Vector2(-5, -31) * s, o + Vector2(-8, -39) * s, STEEL, 1.5 * s)
	# 长铳
	var a := o + Vector2(-29, 8) * s
	var b := o + Vector2(32, -15) * s
	Art.line(canvas, a, b, Color("#3a2b22"), 6.8 * s)
	Art.line(canvas, a.lerp(b, 0.28), b, STEEL_HI, 3.2 * s)
	Art.poly(canvas, [a + Vector2(-7, 2) * s, a + Vector2(2, -4) * s, a + Vector2(11, 3) * s, a + Vector2(3, 9) * s], Color("#5a3d2a"))
	Art.circle(canvas, o + Vector2(3, -5) * s, 4.2 * s, IRON)
	Art.ring(canvas, o + Vector2(3, -5) * s, 4.2 * s, GLOW, 1.3 * s)
	Art.line(canvas, o + Vector2(24, -22) * s, o + Vector2(38, -20) * s, BRASS_HI, 1.8 * s)
	# 手臂
	Art.line(canvas, o + Vector2(12, 1) * s, o + Vector2(8, 6) * s, STEEL, 5.5 * s)
	Art.line(canvas, o + Vector2(-13, 1) * s, o + Vector2(-17, 9) * s, STEEL, 5.5 * s)

static func COLOR_CLOTH_DARK() -> Color:
	return Color("#3a2422")

static func _human_mortar(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 履带底盘
	Art.rrect(canvas, o + Vector2(0, 23) * s, 53.0 * s, 16.0 * s, 6.0 * s, IRON, Color("#0f1519"), 2.0 * s)
	for wx in [-17.0, 0.0, 17.0]:
		Art.circle(canvas, o + Vector2(wx, 24) * s, 6.0 * s, STEEL_LO)
		Art.circle(canvas, o + Vector2(wx, 24) * s, 3.0 * s, BRASS_LO)
	Art.line(canvas, o + Vector2(-25, 17) * s, o + Vector2(25, 17) * s, STEEL, 2.0 * s)
	# 弹药箱
	Art.rrect(canvas, o + Vector2(-20, 5) * s, 14.0 * s, 20.0 * s, 3.0 * s, BRASS_LO, IRON, 1.4 * s)
	for i in 2:
		Art.rrect(canvas, o + Vector2(-22 + i * 7.0, -8) * s, 5.0 * s, 11.0 * s, 2.0 * s, FIRE.darkened(0.25))
	# 躯干
	Art.rrect(canvas, o + Vector2(-2, 2) * s, 30.0 * s, 30.0 * s, 9.0 * s, STEEL_LO, IRON, 2.0 * s)
	Art.rrect(canvas, o + Vector2(-2, 0) * s, 19.0 * s, 17.0 * s, 4.0 * s, BRASS_LO, BRASS, 1.3 * s)
	# 炮管
	var base := o + Vector2(0, -10) * s
	var muzzle := o + Vector2(27, -40) * s
	Art.line(canvas, base, muzzle, Color("#1b2429"), 15.0 * s)
	Art.line(canvas, base, muzzle.lerp(base, 0.08), STEEL_LO, 11.0 * s)
	Art.line(canvas, base.lerp(muzzle, 0.25), base.lerp(muzzle, 0.92), STEEL, 5.0 * s)
	Art.circle(canvas, base, 10.0 * s, BRASS_LO)
	Art.ring(canvas, base, 10.0 * s, BRASS_HI, 1.5 * s)
	Art.circle(canvas, muzzle, 9.0 * s, IRON)
	Art.ring(canvas, muzzle, 9.0 * s, BRASS, 2.4 * s)
	Art.circle(canvas, muzzle, 5.2 * s, Color("#0e1418"))
	Art.line(canvas, base.lerp(muzzle, 0.42), o + Vector2(12, -12) * s, BRASS_HI, 2.0 * s)
	# 头
	Art.circle(canvas, o + Vector2(-9, -23) * s, 9.0 * s, STEEL)
	Art.circle(canvas, o + Vector2(-9, -25) * s, 7.2 * s, BRASS)
	Art.rrect(canvas, o + Vector2(-7, -24) * s, 11.0 * s, 4.2 * s, 1.8 * s, IRON)
	Art.circle(canvas, o + Vector2(-3, -24) * s, 1.6 * s, FIRE)
	# 右臂
	Art.line(canvas, o + Vector2(12, 0) * s, o + Vector2(19, 6) * s, STEEL, 5.0 * s)

static func _human_steam(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	_legs(canvas, o, s, 11.0, 13.0)
	# 躯干
	Art.rrect(canvas, o + Vector2(0, 4) * s, 43.0 * s, 39.0 * s, 12.0 * s, STEEL_LO, IRON, 2.4 * s)
	Art.rrect(canvas, o + Vector2(0, 0) * s, 30.0 * s, 25.0 * s, 8.0 * s, BRASS_LO, BRASS, 1.8 * s)
	# 锅炉
	var pulse := 0.5 + 0.5 * sin(time * 3.4)
	Art.circle(canvas, o + Vector2(0, 2) * s, 14.0 * s, IRON)
	Art.circle(canvas, o + Vector2(0, 2) * s, 11.0 * s, FIRE.darkened(0.25))
	Art.circle(canvas, o + Vector2(0, 2) * s, 7.5 * s + pulse * 1.2, FIRE)
	Art.circle(canvas, o + Vector2(-2, 0) * s, 3.0 * s, Color("#ffe7a8"))
	Art.ring(canvas, o + Vector2(0, 2) * s, 14.0 * s, BRASS, 2.2 * s)
	# 肩甲
	for sx in [-1.0, 1.0]:
		Art.circle(canvas, o + Vector2(sx * 25.0, -8.0) * s, 13.0 * s, BRASS_LO)
		Art.circle(canvas, o + Vector2(sx * 25.0, -9.0) * s, 10.0 * s, BRASS)
		Art.ring(canvas, o + Vector2(sx * 25.0, -8.0) * s, 13.0 * s, IRON, 1.8 * s)
		Art.poly(canvas, [o + Vector2(sx * 31.0, -18.0) * s, o + Vector2(sx * 38.0, -30.0) * s, o + Vector2(sx * 25.0, -19.0) * s], BRASS_HI)
	# 左臂
	Art.line(canvas, o + Vector2(-22, 2) * s, o + Vector2(-31, 15) * s, STEEL_LO, 9.0 * s)
	Art.rrect(canvas, o + Vector2(-32, 19) * s, 13.0 * s, 11.0 * s, 3.0 * s, STEEL, IRON, 1.3 * s)
	# 头部
	Art.circle(canvas, o + Vector2(0, -29) * s, 11.5 * s, STEEL_LO)
	Art.circle(canvas, o + Vector2(0, -31) * s, 9.3 * s, STEEL)
	Art.rrect(canvas, o + Vector2(1, -29) * s, 15.0 * s, 5.0 * s, 2.2 * s, IRON)
	Art.circle(canvas, o + Vector2(5, -29) * s, 1.9 * s, GLOW)
	# 盔冠
	Art.poly(canvas, [o + Vector2(0, -38) * s, o + Vector2(4, -55) * s, o + Vector2(11, -42) * s, o + Vector2(3, -36) * s], CLOTH)
	Art.poly(canvas, [o + Vector2(-2, -38) * s, o + Vector2(-9, -48) * s, o + Vector2(-7, -36) * s], BRASS_HI)
	# 右臂与巨锤
	Art.line(canvas, o + Vector2(22, 3) * s, o + Vector2(29, 12) * s, STEEL_LO, 9.0 * s)
	Art.line(canvas, o + Vector2(29, 25) * s, o + Vector2(29, -27) * s, BRASS_LO, 5.2 * s)
	Art.line(canvas, o + Vector2(29, 25) * s, o + Vector2(29, -27) * s, Color("#b08a4a"), 1.6 * s)
	Art.rrect(canvas, o + Vector2(29, -33) * s, 28.0 * s, 17.0 * s, 3.5 * s, STEEL_HI, IRON, 2.0 * s)
	Art.rrect(canvas, o + Vector2(29, -33) * s, 11.0 * s, 20.0 * s, 2.0 * s, BRASS)
	Art.circle(canvas, o + Vector2(29, 12) * s, 4.5 * s, STEEL_HI)

static func _elf_robe(canvas: CanvasItem, o: Vector2, s: float, main: Color, dark: Color, trim: Color) -> void:
	Art.poly(canvas, [o + Vector2(-13, -8) * s, o + Vector2(13, -8) * s, o + Vector2(24, 29) * s, o + Vector2(-24, 29) * s], dark)
	Art.poly(canvas, [o + Vector2(-9, -8) * s, o + Vector2(10, -8) * s, o + Vector2(16, 29) * s, o + Vector2(-15, 29) * s], main)
	Art.line(canvas, o + Vector2(0, -8) * s, o + Vector2(0, 29) * s, trim, 1.6 * s)
	Art.line(canvas, o + Vector2(-11, 9) * s, o + Vector2(12, 9) * s, trim, 2.2 * s)

static func _elf_leaf_crown(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	for sx in [-1.0, 1.0]:
		Art.line(canvas, o + Vector2(sx * 7.0, -28.0) * s, o + Vector2(sx * 14.0, -40.0) * s, BRASS_LO, 2.0 * s)
		Art.line(canvas, o + Vector2(sx * 11.0, -34.0) * s, o + Vector2(sx * 18.0, -38.0) * s, BRASS_LO, 1.6 * s)
		Art.ellipse(canvas, o + Vector2(sx * 15.0, -42.0) * s, 4.0 * s, 2.4 * s, LEAF_HI, sx * 0.6)
		Art.ellipse(canvas, o + Vector2(sx * 19.0, -37.0) * s, 3.4 * s, 2.0 * s, LEAF, sx * 0.9)

static func _elf_lorekeeper(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 法杖
	var staff_top := o + Vector2(23, -26) * s + Vector2(0, sin(time * 1.5) * 1.5) * s
	Art.line(canvas, o + Vector2(20, 27) * s, staff_top, Color("#755638"), 3.6 * s)
	Art.line(canvas, o + Vector2(20, 27) * s, staff_top, Color("#a27f50"), 1.2 * s)
	Art.ring(canvas, staff_top + Vector2(0, -8) * s, 8.0 * s, Color("#e6c77e"), 2.2 * s)
	Art.circle(canvas, staff_top + Vector2(0, -8) * s, 5.0 * s + sin(time * 2.2) * 0.5, GLOW)
	Art.circle(canvas, staff_top + Vector2(-1.5, -9.5) * s, 1.8 * s, Color("#e6fffa"))
	Art.ellipse(canvas, staff_top + Vector2(6, -16) * s, 5.5 * s, 2.5 * s, LEAF_HI, 0.7)
	_elf_robe(canvas, o, s, Color("#2d6b57"), Color("#183f36"), Color("#e1c47d"))
	# 手臂
	Art.line(canvas, o + Vector2(-11, -2) * s, o + Vector2(-21, 10) * s, Color("#2d6b57"), 5.5 * s)
	Art.circle(canvas, o + Vector2(-22, 12) * s, 3.6 * s, SKIN)
	Art.line(canvas, o + Vector2(11, -2) * s, o + Vector2(20, -6) * s, Color("#2d6b57"), 5.0 * s)
	Art.circle(canvas, o + Vector2(20, -7) * s, 3.4 * s, SKIN)
	# 头与叶冠
	Art.circle(canvas, o + Vector2(0, -21) * s, 8.4 * s, SKIN)
	Art.poly(canvas, [o + Vector2(-8, -22) * s, o + Vector2(-14, -14) * s, o + Vector2(-6, -14) * s], Color("#b9dcc5"))
	Art.poly(canvas, [o + Vector2(8, -22) * s, o + Vector2(14, -14) * s, o + Vector2(6, -14) * s], Color("#b9dcc5"))
	Art.poly(canvas, [o + Vector2(-8, -24) * s, o + Vector2(0, -33) * s, o + Vector2(9, -24) * s, o + Vector2(5, -20) * s, o + Vector2(-5, -20) * s], Color("#2c6b56"))
	Art.circle(canvas, o + Vector2(-3.2, -21) * s, 1.2 * s, Color("#1a2b26"))
	Art.circle(canvas, o + Vector2(3.2, -21) * s, 1.2 * s, Color("#1a2b26"))
	_elf_leaf_crown(canvas, o, s, time)

static func _elf_dancer(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 月轮
	Art.arc(canvas, o + Vector2(0, -6) * s, 30.0 * s, -2.45, 0.95, Color(0.72, 0.62, 1.0, 0.45), 3.6 * s)
	Art.arc(canvas, o + Vector2(0, -6) * s, 35.0 * s, -1.8, 0.3, Color(0.72, 0.62, 1.0, 0.16), 1.6 * s)
	# 披风
	Art.poly(canvas, [o + Vector2(-10, -6) * s, o + Vector2(-26, 24) * s, o + Vector2(-2, 20) * s, o + Vector2(4, 0) * s], Color("#2a3f5c"))
	Art.poly(canvas, [o + Vector2(12, -2) * s, o + Vector2(24, 22) * s, o + Vector2(8, 20) * s], Color("#24364f"))
	# 腿
	Art.line(canvas, o + Vector2(-5, 14) * s, o + Vector2(-11, 31) * s, Color("#1d3a4c"), 6.0 * s)
	Art.line(canvas, o + Vector2(6, 14) * s, o + Vector2(13, 30) * s, Color("#1d3a4c"), 6.0 * s)
	Art.rrect(canvas, o + Vector2(-12, 32) * s, 9.0 * s, 5.0 * s, 2.0 * s, SILVER)
	Art.rrect(canvas, o + Vector2(14, 31) * s, 9.0 * s, 5.0 * s, 2.0 * s, SILVER)
	# 躯干
	Art.rrect(canvas, o + Vector2(0, 1) * s, 22.0 * s, 29.0 * s, 7.0 * s, Color("#264453"), IRON, 1.6 * s)
	Art.rrect(canvas, o + Vector2(0, -2) * s, 17.0 * s, 15.0 * s, 4.0 * s, Color("#b9c9cd"))
	Art.poly(canvas, [o + Vector2(-6, 9) * s, o + Vector2(6, 9) * s, o + Vector2(0, 19) * s], Color("#4d8a88"))
	# 手臂
	Art.line(canvas, o + Vector2(-8, -3) * s, o + Vector2(-27, -11) * s, Color("#264453"), 5.2 * s)
	Art.line(canvas, o + Vector2(8, -3) * s, o + Vector2(27, -17) * s, Color("#264453"), 5.2 * s)
	# 双刃
	var hl := o + Vector2(-28, -12) * s
	var hr := o + Vector2(28, -18) * s
	Art.arc(canvas, hl + Vector2(-8, 3) * s, 17.0 * s, -2.25, -0.45, SILVER, 3.0 * s)
	Art.arc(canvas, hl + Vector2(-11, 1) * s, 20.0 * s, -2.1, -0.85, Color(0.78, 0.95, 1.0, 0.5), 1.2 * s)
	Art.arc(canvas, hr + Vector2(8, 0) * s, 18.0 * s, PI + 0.45, PI + 2.25, SILVER, 3.0 * s)
	Art.arc(canvas, hr + Vector2(11, 2) * s, 20.0 * s, PI + 0.85, PI + 2.1, Color(0.78, 0.95, 1.0, 0.5), 1.2 * s)
	Art.circle(canvas, hl, 3.3 * s, SKIN)
	Art.circle(canvas, hr, 3.3 * s, SKIN)
	# 头
	Art.circle(canvas, o + Vector2(0, -21) * s, 8.2 * s, SKIN)
	Art.poly(canvas, [o + Vector2(-8, -22) * s, o + Vector2(-15, -27) * s, o + Vector2(-7, -26) * s], SKIN)
	Art.poly(canvas, [o + Vector2(8, -22) * s, o + Vector2(15, -27) * s, o + Vector2(7, -26) * s], SKIN)
	Art.poly(canvas, [o + Vector2(-9, -24) * s, o + Vector2(0, -34) * s, o + Vector2(10, -25) * s, o + Vector2(4, -19) * s, o + Vector2(-1, -27) * s, o + Vector2(-5, -20) * s], Color("#d6e3e4"))
	Art.poly(canvas, [o + Vector2(-3, -37) * s, o + Vector2(4, -33) * s, o + Vector2(9, -39) * s, o + Vector2(1, -29) * s], Color("#8ecdd2"))
	Art.circle(canvas, o + Vector2(-3, -21.5) * s, 1.15 * s, Color("#1b2b2f"))
	Art.circle(canvas, o + Vector2(3, -21.5) * s, 1.15 * s, Color("#1b2b2f"))

static func _elf_ranger(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 箭袋
	Art.rrect(canvas, o + Vector2(-17, -6) * s, 9.0 * s, 25.0 * s, 3.0 * s, BARK_LO, Color("#1f1610"), 1.3 * s)
	for i in 3:
		Art.line(canvas, o + Vector2(-20 + i * 3.0, -18) * s, o + Vector2(-19 + i * 4.0, -26) * s, LEAF, 2.0 * s)
		Art.ellipse(canvas, o + Vector2(-19 + i * 4.0, -27) * s, 2.4 * s, 3.4 * s, LEAF_HI)
	# 斗篷
	Art.poly(canvas, [o + Vector2(-11, -7) * s, o + Vector2(11, -7) * s, o + Vector2(19, 28) * s, o + Vector2(-21, 28) * s], Color("#23483a"))
	Art.poly(canvas, [o + Vector2(-8, -6) * s, o + Vector2(2, -6) * s, o + Vector2(5, 25) * s, o + Vector2(-4, 25) * s], Color("#315e46"))
	Art.line(canvas, o + Vector2(-11, 9) * s, o + Vector2(14, 9) * s, Color("#c9aa6a"), 2.0 * s)
	# 弓
	var bow_pts: Array = []
	for i in 13:
		var t := float(i) / 12.0
		var y := lerpf(-30.0, 30.0, t)
		var x := 19.0 + sin(t * PI) * 17.0
		bow_pts.append(o + Vector2(x, y) * s)
	Art.polyline(canvas, bow_pts, Color("#8a6a3c"), 3.6 * s)
	Art.polyline(canvas, bow_pts, Color("#d6b574"), 1.1 * s)
	Art.line(canvas, o + Vector2(19, -30) * s, o + Vector2(19, 30) * s, Color(0.86, 0.92, 0.9, 0.6), 1.2 * s)
	Art.line(canvas, o + Vector2(-2, -2) * s, o + Vector2(34, -2) * s, SILVER, 2.0 * s)
	Art.poly(canvas, [o + Vector2(38, -2) * s, o + Vector2(31, -6) * s, o + Vector2(31, 2) * s], Color("#e6f3f1"))
	# 手臂
	Art.line(canvas, o + Vector2(-10, -2) * s, o + Vector2(-3, 2) * s, Color("#315e46"), 5.0 * s)
	Art.line(canvas, o + Vector2(10, -2) * s, o + Vector2(24, -4) * s, Color("#315e46"), 5.0 * s)
	# 头与兜帽
	Art.circle(canvas, o + Vector2(0, -22) * s, 8.2 * s, Color("#e4d0b4"))
	Art.poly(canvas, [o + Vector2(-11, -20) * s, o + Vector2(0, -36) * s, o + Vector2(12, -20) * s, o + Vector2(8, -9) * s, o + Vector2(-8, -9) * s], Color("#2e6148"))
	Art.poly(canvas, [o + Vector2(-7, -21) * s, o + Vector2(0, -31) * s, o + Vector2(8, -21) * s, o + Vector2(3, -17) * s, o + Vector2(-3, -17) * s], Color("#183d2e"))
	Art.circle(canvas, o + Vector2(-3, -20.5) * s, 1.2 * s, GLOW)
	Art.circle(canvas, o + Vector2(3, -20.5) * s, 1.2 * s, GLOW)
	# 箭羽
	Art.ellipse(canvas, o + Vector2(0, -37) * s, 3.0 * s, 5.0 * s, LEAF_HI, -0.4)

static func _elf_mage(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 法杖与悬浮星轨
	var staff_top := o + Vector2(-24, -26) * s + Vector2(0, sin(time * 1.6) * 1.8) * s
	Art.line(canvas, o + Vector2(-19, 28) * s, staff_top, Color("#6c5b76"), 3.4 * s)
	Art.line(canvas, o + Vector2(-19, 28) * s, staff_top, Color("#cfc2e8"), 1.1 * s)
	for i in 2:
		var sy := staff_top + Vector2(0, -8) * s
		Art.arc(canvas, sy, (9.0 + i * 4.0) * s, time * 0.8 + float(i), time * 0.8 + float(i) + 4.0, Color(VIOLET, 0.55 - i * 0.15), 1.8 * s)
	Art.poly(canvas, Art.star(staff_top + Vector2(0, -8) * s, 9.0 * s + sin(time * 2.0) * 0.7, 3.6 * s, 4, time * 0.3), Color("#d8ceff"))
	Art.circle(canvas, staff_top + Vector2(0, -8) * s, 3.2 * s, Color("#f4efff"))
	# 长袍
	Art.poly(canvas, [o + Vector2(-13, -8) * s, o + Vector2(13, -8) * s, o + Vector2(25, 29) * s, o + Vector2(-23, 29) * s], Color("#2b2e60"))
	Art.poly(canvas, [o + Vector2(-8, -8) * s, o + Vector2(11, -8) * s, o + Vector2(17, 29) * s, o + Vector2(-12, 29) * s], Color("#44458a"))
	Art.line(canvas, o + Vector2(0, -8) * s, o + Vector2(2, 29) * s, Color("#c9d2e6"), 1.5 * s)
	Art.line(canvas, o + Vector2(-11, 9) * s, o + Vector2(13, 9) * s, Color("#e1c47d"), 2.2 * s)
	Art.poly(canvas, [o + Vector2(-12, -8) * s, o + Vector2(0, -2) * s, o + Vector2(12, -8) * s, o + Vector2(9, -14) * s, o + Vector2(-9, -14) * s], Color("#d5d8e8"))
	# 手臂
	Art.line(canvas, o + Vector2(-11, -2) * s, o + Vector2(-18, -7) * s, Color("#44458a"), 5.0 * s)
	Art.line(canvas, o + Vector2(11, -2) * s, o + Vector2(21, 8) * s, Color("#44458a"), 5.0 * s)
	Art.circle(canvas, o + Vector2(22, 10) * s, 3.4 * s, SKIN)
	# 头与尖帽
	Art.circle(canvas, o + Vector2(0, -22) * s, 8.0 * s, SKIN)
	Art.poly(canvas, [o + Vector2(-11, -24) * s, o + Vector2(-2, -40) * s, o + Vector2(2, -48) * s, o + Vector2(8, -36) * s, o + Vector2(12, -24) * s], Color("#3a3a7a"))
	Art.poly(canvas, [o + Vector2(-11, -24) * s, o + Vector2(12, -24) * s, o + Vector2(8, -19) * s, o + Vector2(-9, -19) * s], Color("#c9d2e6"))
	Art.poly(canvas, [o + Vector2(-8, -25) * s, o + Vector2(-6, -13) * s, o + Vector2(-2, -25) * s], Color("#dbe2ea"))
	Art.poly(canvas, [o + Vector2(8, -25) * s, o + Vector2(6, -13) * s, o + Vector2(2, -25) * s], Color("#dbe2ea"))
	Art.circle(canvas, o + Vector2(-3, -22) * s, 1.15 * s, Color("#1d2334"))
	Art.circle(canvas, o + Vector2(3, -22) * s, 1.15 * s, Color("#1d2334"))
	# 月牙冠
	Art.arc(canvas, o + Vector2(0, -36) * s, 8.0 * s, -2.5, 0.6, Color("#f0dc9c"), 2.0 * s)
	for i in 2:
		var sp := o + Vector2(-18 + i * 36.0, -18 + i * 8.0) * s
		Art.circle(canvas, sp + Vector2(sin(time * 1.7 + i * 2.0) * 3.0, cos(time * 1.3 + i) * 3.0) * s, 2.0 * s, Color("#e6dcff"))

static func _elf_ent(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 根须
	Art.ellipse(canvas, o + Vector2(0, 28) * s, 34.0 * s, 11.0 * s, Color(0, 0, 0, 0.28))
	for i in 4:
		var sx := -1.0 if i % 2 == 0 else 1.0
		var rx := sx * (18.0 + float(i / 2) * 10.0)
		Art.line(canvas, o + Vector2(sx * 8.0, 24.0) * s, o + Vector2(rx, 31.0) * s, BARK_LO, 5.0 * s)
	# 树干
	Art.poly(canvas, [o + Vector2(-16, -10) * s, o + Vector2(16, -10) * s, o + Vector2(22, 28) * s, o + Vector2(-21, 28) * s], BARK)
	Art.poly(canvas, [o + Vector2(-16, -10) * s, o + Vector2(-5, -10) * s, o + Vector2(-7, 28) * s, o + Vector2(-21, 28) * s], BARK_LO)
	Art.line(canvas, o + Vector2(7, -6) * s, o + Vector2(10, 25) * s, Color("#7a583e"), 1.8 * s)
	Art.line(canvas, o + Vector2(13, 2) * s, o + Vector2(14, 20) * s, Color("#7a583e"), 1.4 * s)
	Art.line(canvas, o + Vector2(-10, 4) * s, o + Vector2(-12, 22) * s, Color("#8a6042"), 1.6 * s)
	# 树洞符文
	Art.circle(canvas, o + Vector2(0, 8) * s, 7.5 * s + sin(time * 2.0) * 0.5, Color("#1e3630"))
	Art.poly(canvas, Art.star(o + Vector2(0, 8) * s, 5.2 * s, 2.4 * s, 4), GLOW)
	# 面部
	for sx in [-1.0, 1.0]:
		Art.ellipse(canvas, o + Vector2(sx * 6.5, -3.5) * s, 3.2 * s, 2.4 * s, Color("#e8d687"))
		Art.circle(canvas, o + Vector2(sx * 6.0, -3.5) * s, 1.1 * s, Color("#1b2a24"))
	Art.line(canvas, o + Vector2(-4, 1) * s, o + Vector2(4, 1) * s, Color("#2b1d14"), 1.8 * s)
	# 树枝双臂
	Art.line(canvas, o + Vector2(-14, -2) * s, o + Vector2(-33, -20) * s, BARK, 7.0 * s)
	Art.line(canvas, o + Vector2(-33, -20) * s, o + Vector2(-40, -34) * s, BARK, 5.0 * s)
	Art.line(canvas, o + Vector2(-31, -18) * s, o + Vector2(-42, -16) * s, BARK, 4.0 * s)
	Art.line(canvas, o + Vector2(14, -3) * s, o + Vector2(35, -23) * s, BARK, 7.0 * s)
	Art.line(canvas, o + Vector2(35, -23) * s, o + Vector2(41, -36) * s, BARK, 5.0 * s)
	Art.line(canvas, o + Vector2(33, -21) * s, o + Vector2(43, -18) * s, BARK, 4.0 * s)
	# 树冠
	var canopy := [Vector2(-24, -28), Vector2(20, -34), Vector2(0, -40), Vector2(-8, -24), Vector2(12, -23), Vector2(-32, -36), Vector2(33, -40), Vector2(0, -54)]
	for i in canopy.size():
		var cp: Vector2 = o + (canopy[i] as Vector2) * s
		var r := (12.0 if i < 5 else 9.5) * s
		Art.circle(canvas, cp, r, LEAF_LO if i % 2 == 0 else LEAF)
		Art.circle(canvas, cp + Vector2(-r * 0.25, -r * 0.3), r * 0.52, Color(LEAF if i % 2 == 0 else LEAF_HI))
		Art.circle(canvas, cp + Vector2(-r * 0.38, -r * 0.45), r * 0.16, Color(0.85, 1.0, 0.84, 0.55))
	Art.circle(canvas, o + Vector2(6, -38) * s, 2.2 * s, Color("#f3d68c"))
	Art.circle(canvas, o + Vector2(-16, -42) * s, 1.8 * s, Color("#f3d68c"))
	if bool(false):
		pass

static func _elf_boss_extra(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 大祭司的月环与灵光
	Art.arc(canvas, o + Vector2(0, -12) * s, 38.0 * s + sin(time * 2.0) * 1.5, -2.65, -0.5, Color(0.84, 0.76, 1.0, 0.55), 2.8 * s)
	Art.arc(canvas, o + Vector2(0, -12) * s, 43.0 * s, -2.2, -0.95, Color(0.76, 0.95, 0.9, 0.3), 1.5 * s)

# ---------------------------------------------------------------------------
# 建筑
# ---------------------------------------------------------------------------

static func draw_structure(canvas: CanvasItem, center: Vector2, st: Dictionary, player_faction: int, selected: bool = false, hovered: bool = false, time: float = 0.0, scale: float = 1.0, show_ui: bool = true) -> void:
	var faction := int(st.faction)
	var def := GameData.get_structure_def(str(st.def_id))
	var is_core := bool(def.get("is_core", false))
	var team_col := Ui.C_TEAL if faction == player_faction else Ui.C_RED
	var s := scale * (1.08 if is_core else 1.0)
	var o := center + Vector2(0, 0)
	var pulse := 0.5 + 0.5 * sin(time * 2.8)
	# 底座
	Art.ellipse(canvas, o + Vector2(0, 30.0) * s, 45.0 * s, 17.0 * s, Color(0.02, 0.04, 0.05, 0.45))
	Art.ellipse(canvas, o + Vector2(0, 26.0) * s, 41.0 * s, 14.0 * s, Color(0.05, 0.08, 0.1, 0.9))
	Art.polyline(canvas, Art.ellipse_poly(o + Vector2(0, 26.0) * s, 41.0 * s, 14.0 * s), Color(team_col, 0.75), 2.4 * s, true)
	if selected:
		Art.ellipse(canvas, o + Vector2(0, 26.0) * s, 48.0 * s, 19.0 * s, Color(0.94, 0.82, 0.55, 0.12 + pulse * 0.08))
		Art.polyline(canvas, Art.ellipse_poly(o + Vector2(0, 26.0) * s, 49.0 * s + pulse * 1.5, 20.0 * s + pulse), Color("#f0d18b"), 2.4 * s, true)
	elif hovered:
		Art.polyline(canvas, Art.ellipse_poly(o + Vector2(0, 26.0) * s, 46.0 * s, 18.0 * s), Color(1, 1, 1, 0.42), 1.8 * s, true)
	# 建筑艺术
	var art := str(st.art)
	match art:
		"core_h":
			_struct_core_h(canvas, o, s, time)
		"workshop_h":
			_struct_workshop_h(canvas, o, s, time)
		"heavy_h":
			_struct_heavy_h(canvas, o, s, time)
		"turret_h":
			_struct_turret(canvas, o, s, time, 1.0)
		"repair_h":
			_struct_repair_h(canvas, o, s, time)
		"core_e":
			_struct_core_e(canvas, o, s, time)
		"altar_e":
			_struct_altar_e(canvas, o, s, time)
		"grove_e":
			_struct_grove_e(canvas, o, s, time)
		"tower_e":
			_struct_tower_e(canvas, o, s, time)
		"fountain_e":
			_struct_fountain_e(canvas, o, s, time)
		_:
			Art.circle(canvas, o, 25.0 * s, STEEL_LO)
	# 正在施工
	if bool(st.get("under_construction", false)):
		Art.ellipse(canvas, o + Vector2(0, 2.0) * s, 38.0 * s, 32.0 * s, Color(0.02, 0.05, 0.07, 0.56))
		var sc := Color("#e2bd75")
		for sx in [-1.0, 1.0]:
			Art.line(canvas, o + Vector2(sx * 27.0, 30.0) * s, o + Vector2(sx * 27.0, -26.0) * s, sc, 2.2 * s)
		for yy in [-26.0, -4.0, 16.0]:
			Art.line(canvas, o + Vector2(-27, yy) * s, o + Vector2(27, yy) * s, sc, 2.0 * s)
		Art.line(canvas, o + Vector2(-27, 30.0) * s, o + Vector2(27, 16.0) * s, sc, 1.8 * s)
		Art.line(canvas, o + Vector2(-27, 16.0) * s, o + Vector2(27, 30.0) * s, sc, 1.8 * s)
	if bool(st.get("is_spawner", false)) and faction != player_faction and not is_core:
		var mc := o + Vector2(0, -50.0) * s + Vector2(0, sin(time * 2.6) * 2.0)
		Art.poly(canvas, Art.diamond(mc, 7.0, 9.0), Color(0.15, 0.04, 0.06, 0.9))
		Art.polyline(canvas, Art.diamond(mc, 7.0, 9.0), Color(0.94, 0.44, 0.47, 0.95), 1.8, true)
		Art.circle(canvas, mc, 2.6 + pulse * 0.7, Color("#ef7078"))
	# 界面信息
	if show_ui:
		var bar_w := 78.0 * s
		var bar_h := 6.0 * s
		var bar_y := center.y + 43.0 * s
		Art.rrect(canvas, Vector2(center.x, bar_y + bar_h * 0.5), bar_w + 4.0, bar_h + 4.0, 3.0, Color(0.03, 0.05, 0.06, 0.9), Color(0.55, 0.62, 0.64, 0.5), 1.0)
		var ratio: float = clampf(float(st.hp) / float(st.max_hp), 0.0, 1.0)
		var hp_col := Color("#7bd78e") if faction == player_faction else Color("#e56c72")
		if ratio <= 0.25:
			hp_col = Color("#ef6f78")
		if ratio > 0.0:
			var fw: float = max(3.0, (bar_w - 2.0) * ratio)
			Art.rrect(canvas, Vector2(center.x - bar_w * 0.5 + 1.0 + fw * 0.5, bar_y + bar_h * 0.5), fw, bar_h - 2.0, 2.5, hp_col)
		if bool(st.get("under_construction", false)):
			_label_centered(canvas, "施工中 · 还需 %d 回合" % int(st.build_left), Vector2(center.x, center.y - 55.0 * s), 15, Color("#f0d18b"))
		elif bool(st.get("is_spawner", false)) and faction != player_faction and not is_core:
			_label_centered(canvas, "敌方兵营", Vector2(center.x, center.y - 60.0 * s), 14, Color("#f2a1a6"))

static func _struct_core_h(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 圆润的机库基座
	var base := Art.ellipse_poly(o + Vector2(0, 22) * s, 45.0 * s, 21.0 * s, 0.0, 20)
	Art.poly(canvas, base, Color("#243138"))
	Art.polyline(canvas, base, Color("#5c7077"), 2.2 * s, true)
	# 侧翼机库
	Art.rrect(canvas, o + Vector2(-28, 8) * s, 23.0 * s, 31.0 * s, 4.0 * s, STEEL_LO, IRON, 1.6 * s)
	Art.rrect(canvas, o + Vector2(28, 8) * s, 23.0 * s, 31.0 * s, 4.0 * s, STEEL_LO, IRON, 1.6 * s)
	for sx in [-28.0, 28.0]:
		Art.line(canvas, o + Vector2(sx - 6, 10) * s, o + Vector2(sx + 6, 10) * s, BRASS, 2.0 * s)
		Art.rrect(canvas, o + Vector2(sx, 16) * s, 10.0 * s, 8.0 * s, 2.0 * s, GLOW.darkened(0.35))
		Art.line(canvas, o + Vector2(sx, 5) * s, o + Vector2(sx, -18) * s, STEEL, 3.0 * s)
		Art.circle(canvas, o + Vector2(sx, -20) * s, 3.4 * s, BRASS)
	# 主堡
	Art.rrect(canvas, o + Vector2(0, 8) * s, 44.0 * s, 36.0 * s, 8.0 * s, Color("#39484f"), IRON, 2.2 * s)
	Art.rrect(canvas, o + Vector2(0, 4) * s, 34.0 * s, 26.0 * s, 6.0 * s, STEEL_LO, BRASS_LO, 1.5 * s)
	# 大齿轮
	Art.circle(canvas, o + Vector2(0, 2) * s, 19.0 * s, Color("#142227"))
	Art.gear(canvas, o + Vector2(0, 2) * s, 14.0 * s, BRASS, 10, Color("#132227"), time * 0.1, 0.28)
	Art.circle(canvas, o + Vector2(0, 2) * s, 6.0 * s + sin(time * 2.0) * 0.5, Color(GLOW, 0.25))
	Art.circle(canvas, o + Vector2(0, 2) * s, 3.6 * s, GLOW)
	# 塔楼与天线
	Art.rrect(canvas, o + Vector2(0, -21) * s, 25.0 * s, 22.0 * s, 5.0 * s, STEEL_LO, IRON, 1.8 * s)
	Art.rrect(canvas, o + Vector2(0, -25) * s, 17.0 * s, 7.0 * s, 2.5 * s, BRASS)
	Art.line(canvas, o + Vector2(3, -29) * s, o + Vector2(6, -47) * s, STEEL_HI, 2.0 * s)
	Art.circle(canvas, o + Vector2(6, -48) * s, 3.0 + sin(time * 4.0) * 0.6, GLOW)
	Art.arc(canvas, o + Vector2(6, -48) * s, 8.0 + sin(time * 2.0) * 3.0, -2.2, -0.8, Color(GLOW, 0.4), 1.4)
	# 警示条纹
	for i in 4:
		Art.line(canvas, o + Vector2(-19 + i * 10.0, 21) * s, o + Vector2(-14 + i * 10.0, 27) * s, Color("#e4bd69"), 2.6 * s)

static func _struct_workshop_h(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 厂房主体
	Art.rrect(canvas, o + Vector2(0, 10) * s, 62.0 * s, 34.0 * s, 5.0 * s, Color("#435159"), IRON, 2.0 * s)
	# 锯齿屋顶
	for i in 2:
		var x := -20.0 + float(i) * 27.0
		Art.poly(canvas, [o + Vector2(x, -7) * s, o + Vector2(x + 16, -22) * s, o + Vector2(x + 27, -7) * s], BRASS_LO)
		Art.poly(canvas, [o + Vector2(x + 16, -22) * s, o + Vector2(x + 27, -7) * s, o + Vector2(x + 20, -7) * s], BRASS)
		Art.polyline(canvas, [o + Vector2(x, -7) * s, o + Vector2(x + 16, -22) * s, o + Vector2(x + 27, -7) * s], BRASS_HI, 1.4 * s)
	# 烟囱
	Art.rrect(canvas, o + Vector2(-22, -30) * s, 11.0 * s, 25.0 * s, 3.0 * s, STEEL_LO, IRON, 1.5 * s)
	Art.rrect(canvas, o + Vector2(-22, -42) * s, 13.0 * s, 5.0 * s, 2.0 * s, BRASS)
	for i in 3:
		var t := fmod(time * 0.18 + float(i) * 0.33, 1.0)
		Art.circle(canvas, o + Vector2(-22 + sin(t * 4.0 + i) * 5.0, -48 - t * 22.0) * s, (5.5 + t * 5.0) * s, Color(0.75, 0.8, 0.8, 0.25 * (1.0 - t)))
	# 齿轮门楣与大门
	Art.circle(canvas, o + Vector2(6, 3) * s, 13.0 * s, IRON)
	Art.gear(canvas, o + Vector2(6, 3) * s, 9.5 * s, BRASS, 8, Color("#1e2a2f"), time * 0.16, 0.3)
	Art.rrect(canvas, o + Vector2(18, 17) * s, 14.0 * s, 16.0 * s, 3.0 * s, Color("#1a272d"), BRASS_LO, 1.4 * s)
	Art.rrect(canvas, o + Vector2(-16, 18) * s, 12.0 * s, 10.0 * s, 2.0 * s, Color(GLOW.darkened(0.45)))
	# 管道
	Art.line(canvas, o + Vector2(-8, 14) * s, o + Vector2(-31, 14) * s, STEEL_HI, 2.2 * s)
	Art.line(canvas, o + Vector2(24, 0) * s, o + Vector2(31, -8) * s, STEEL_HI, 2.2 * s)

static func _struct_heavy_h(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 龙门架
	Art.line(canvas, o + Vector2(-27, 20) * s, o + Vector2(-27, -24) * s, STEEL_LO, 5.0 * s)
	Art.line(canvas, o + Vector2(27, 20) * s, o + Vector2(27, -24) * s, STEEL_LO, 5.0 * s)
	Art.line(canvas, o + Vector2(-31, -24) * s, o + Vector2(31, -24) * s, STEEL, 6.0 * s)
	Art.line(canvas, o + Vector2(-27, 10) * s, o + Vector2(27, 20) * s, STEEL_LO, 3.0 * s)
	Art.line(canvas, o + Vector2(-27, 20) * s, o + Vector2(27, 10) * s, STEEL_LO, 3.0 * s)
	# 吊钩
	Art.line(canvas, o + Vector2(19, -21) * s, o + Vector2(19, -8) * s, BRASS, 2.0 * s)
	Art.arc(canvas, o + Vector2(19, -3) * s, 5.5 * s, -1.2, 2.4, BRASS_HI, 2.8 * s)
	# 平台与巨炮
	Art.rrect(canvas, o + Vector2(0, 18) * s, 54.0 * s, 16.0 * s, 4.0 * s, Color("#39474e"), IRON, 1.8 * s)
	var a := o + Vector2(-12, 6) * s
	var b := o + Vector2(33, -12) * s
	Art.line(canvas, a, b, IRON, 14.0 * s)
	Art.line(canvas, a, b, STEEL_LO, 10.0 * s)
	Art.line(canvas, a.lerp(b, 0.2), b, STEEL, 3.5 * s)
	Art.circle(canvas, a, 11.0 * s, BRASS_LO)
	Art.ring(canvas, a, 11.0 * s, BRASS_HI, 1.6 * s)
	Art.gear(canvas, a, 6.0 * s, BRASS, 8, Color("#1f2a2f"), time * 0.2, 0.28)
	Art.circle(canvas, b, 7.5 * s, IRON)
	Art.ring(canvas, b, 7.5 * s, BRASS, 2.0 * s)
	# 炮弹堆
	for i in 2:
		Art.rrect(canvas, o + Vector2(-22 + i * 7.0, 10) * s, 5.5 * s, 12.0 * s, 2.0 * s, FIRE.darkened(0.3))
	# 警示条纹
	for i in 4:
		Art.line(canvas, o + Vector2(-23 + i * 12.0, 24) * s, o + Vector2(-17 + i * 12.0, 12) * s, Color("#e4bd69"), 2.4 * s)

static func _struct_turret(canvas: CanvasItem, o: Vector2, s: float, time: float, dir: float) -> void:
	# 基座
	Art.circle(canvas, o + Vector2(0, 17) * s, 24.0 * s, Color("#2e3b42"))
	Art.ring(canvas, o + Vector2(0, 17) * s, 24.0 * s, BRASS_LO, 2.2 * s)
	Art.rrect(canvas, o + Vector2(0, 10) * s, 32.0 * s, 18.0 * s, 5.0 * s, STEEL_LO, IRON, 1.8 * s)
	# 炮塔
	Art.circle(canvas, o + Vector2(0, -5) * s, 17.0 * s, Color("#37484f"))
	Art.ring(canvas, o + Vector2(0, -5) * s, 17.0 * s, IRON, 2.2 * s)
	Art.rrect(canvas, o + Vector2(0, -8) * s, 21.0 * s, 13.0 * s, 5.0 * s, BRASS_LO, BRASS, 1.3 * s)
	Art.circle(canvas, o + Vector2(4.0 * dir, -9) * s, 3.2 * s, GLOW)
	for yy in [-10.0, 0.0]:
		var a := o + Vector2(8.0 * dir, yy - 5.0) * s
		var b := o + Vector2(38.0 * dir, yy - 8.0) * s
		Art.line(canvas, a, b, IRON, 7.0 * s)
		Art.line(canvas, a, b, STEEL, 3.2 * s)
		Art.circle(canvas, b, 4.4 * s, BRASS)
		Art.circle(canvas, b, 2.2 * s, IRON)
	# 警示灯
	Art.circle(canvas, o + Vector2(0, -25) * s, 3.5 + sin(time * 4.0) * 0.6, Color("#ef8f6e"))

static func _struct_repair_h(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	Art.rrect(canvas, o + Vector2(0, 12) * s, 58.0 * s, 30.0 * s, 5.0 * s, Color("#3b4a51"), IRON, 2.0 * s)
	Art.poly(canvas, [o + Vector2(-31, 0) * s, o + Vector2(0, -18) * s, o + Vector2(31, 0) * s], BRASS_LO)
	Art.polyline(canvas, [o + Vector2(-31, 0) * s, o + Vector2(0, -18) * s, o + Vector2(31, 0) * s], BRASS_HI, 1.8 * s)
	# 十字标志
	Art.rrect(canvas, o + Vector2(0, 5) * s, 25.0 * s, 9.0 * s, 3.0 * s, Color("#dff8f0"))
	Art.rrect(canvas, o + Vector2(0, 5) * s, 9.0 * s, 25.0 * s, 3.0 * s, Color("#dff8f0"))
	Art.rrect(canvas, o + Vector2(0, 5) * s, 14.0 * s, 4.0 * s, 1.8 * s, GLOW)
	Art.rrect(canvas, o + Vector2(0, 5) * s, 4.0 * s, 14.0 * s, 1.8 * s, GLOW)
	# 维修臂与焊花
	var arm_base := o + Vector2(24, 8) * s
	Art.line(canvas, arm_base, o + Vector2(33, -12) * s, STEEL_HI, 3.6 * s)
	Art.line(canvas, o + Vector2(33, -12) * s, o + Vector2(25, -18) * s, BRASS, 2.6 * s)
	Art.circle(canvas, o + Vector2(25, -18) * s, 2.5 + sin(time * 6.0) * 1.0, Color("#ffe6a3"))
	Art.arc(canvas, o + Vector2(25, -18) * s, 7.0, time * 3.0, time * 3.0 + 1.6, Color(1.0, 0.8, 0.45, 0.6), 1.4)
	# 气罐
	Art.rrect(canvas, o + Vector2(-25, 10) * s, 9.0 * s, 20.0 * s, 4.0 * s, STEEL_LO, IRON, 1.3 * s)
	Art.line(canvas, o + Vector2(-25, 4) * s, o + Vector2(-25, 0) * s, BRASS, 2.0 * s)

static func _struct_core_e(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 月轮与树根
	Art.arc(canvas, o + Vector2(0, 4) * s, 43.0 * s, -2.8, -0.35, Color(0.74, 0.66, 1.0, 0.4), 3.0 * s)
	Art.arc(canvas, o + Vector2(0, 4) * s, 48.0 * s, -2.3, -0.8, Color(0.74, 0.66, 1.0, 0.16), 1.6 * s)
	# 根
	for i in 6:
		var ang := -2.8 + float(i) * 0.62
		var a := Vector2(cos(ang), sin(ang) * 0.42) * 24.0 * s + o + Vector2(0, 21) * s
		var b := Vector2(cos(ang), sin(ang) * 0.5) * 39.0 * s + o + Vector2(0, 24) * s
		Art.line(canvas, a, b, BARK_LO, 5.0 * s)
		Art.line(canvas, a, b, BARK, 2.0 * s)
	# 主干
	Art.poly(canvas, [o + Vector2(-19, 24) * s, o + Vector2(-13, -10) * s, o + Vector2(13, -10) * s, o + Vector2(20, 24) * s], BARK)
	Art.poly(canvas, [o + Vector2(-19, 24) * s, o + Vector2(-13, -10) * s, o + Vector2(-2, -10) * s, o + Vector2(-5, 24) * s], BARK_LO)
	Art.line(canvas, o + Vector2(7, -6) * s, o + Vector2(11, 21) * s, Color("#856043"), 1.8 * s)
	Art.line(canvas, o + Vector2(-9, 0) * s, o + Vector2(-12, 18) * s, Color("#8a6445"), 1.5 * s)
	# 圣树之心
	var pulse := 0.5 + 0.5 * sin(time * 2.3)
	Art.circle(canvas, o + Vector2(0, 3) * s, 12.0 * s, Color(GLOW, 0.12 + pulse * 0.08))
	Art.arc(canvas, o + Vector2(0, 3) * s, 10.0 * s, -2.5, 0.7, Color("#dff2b0"), 2.4 * s)
	Art.arc(canvas, o + Vector2(0, 3) * s, 7.0 * s, 0.6, 3.4, Color("#8ed8ac"), 2.0 * s)
	Art.circle(canvas, o + Vector2(0, 3) * s, 4.0 * s + pulse * 0.8, Color("#c4f7df"))
	# 树冠
	var parts := [Vector2(-25, -27), Vector2(22, -32), Vector2(2, -42), Vector2(-7, -22), Vector2(12, -20), Vector2(-34, -38), Vector2(35, -42), Vector2(-12, -48), Vector2(16, -52)]
	for i in parts.size():
		var cp: Vector2 = o + (parts[i] as Vector2) * s
		var r := (13.0 if i < 5 else 10.5) * s
		Art.circle(canvas, cp, r, Color("#1c4a3e") if i % 2 == 0 else Color("#286550"))
		Art.circle(canvas, cp + Vector2(-r * 0.25, -r * 0.28), r * 0.55, Color("#3e8c6b") if i % 2 == 0 else Color("#66b688"))
		Art.circle(canvas, cp + Vector2(-r * 0.42, -r * 0.42), r * 0.15, Color(0.88, 1.0, 0.86, 0.6))
	# 垂藤与光点
	for i in 3:
		var x := -21.0 + i * 21.0
		Art.line(canvas, o + Vector2(x, -18) * s, o + Vector2(x + sin(time * 1.2 + i) * 2.0, 0) * s, Color("#3f8565"), 1.6 * s)
		for j in 2:
			var t := fmod(time * 0.22 + float(i) * 0.3 + float(j) * 0.5, 1.0)
			Art.circle(canvas, o + Vector2(x + 6 + i * 2, -8 - t * 28.0) * s, 1.8 * s, Color(1.0, 0.9, 0.62, 0.75 * (1.0 - t * 0.5)))

static func _struct_altar_e(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 地面法阵
	Art.ellipse(canvas, o + Vector2(0, 22) * s, 37.0 * s, 14.0 * s, Color("#203d3b"))
	Art.polyline(canvas, Art.ellipse_poly(o + Vector2(0, 22) * s, 37.0 * s, 14.0 * s), Color("#d6b877", 0.7), 2.0 * s, true)
	Art.polyline(canvas, Art.ellipse_poly(o + Vector2(0, 22) * s, 27.0 * s, 10.0 * s), Color(VIOLET, 0.45), 1.6 * s, true)
	# 立石
	var stones := [Vector2(-28, 4), Vector2(-15, -6), Vector2(15, -6), Vector2(28, 4)]
	for i in stones.size():
		var c: Vector2 = o + (stones[i] as Vector2) * s
		var h := (24.0 if i % 2 == 0 else 31.0) * s
		var w := 12.0 * s
		Art.poly(canvas, [c + Vector2(-w, 18 * s), c + Vector2(-w * 0.7, -h * 0.6), c + Vector2(0, -h), c + Vector2(w * 0.75, -h * 0.5), c + Vector2(w, 18 * s)], Color("#6d7887"))
		Art.poly(canvas, [c + Vector2(-w, 18 * s), c + Vector2(-w * 0.7, -h * 0.6), c + Vector2(0, -h), c + Vector2(-w * 0.15, 18 * s)], Color("#8e9bab"))
		Art.polyline(canvas, [c + Vector2(-w, 18 * s), c + Vector2(-w * 0.7, -h * 0.6), c + Vector2(0, -h), c + Vector2(w * 0.75, -h * 0.5), c + Vector2(w, 18 * s)], Color("#252e3a"), 1.5 * s)
		Art.line(canvas, c + Vector2(0, -h * 0.55), c + Vector2(0, 6 * s), Color(GLOW, 0.55 + 0.2 * sin(time * 2 + i)), 1.8 * s)
		Art.circle(canvas, c + Vector2(0, -h * 0.56), 2.0 * s, Color("#d9fff6"))
	# 悬浮星辉
	var bob := sin(time * 1.7) * 3.0
	var sc := o + Vector2(0, -20 + bob) * s
	Art.circle(canvas, sc, 20.0 * s, Color(VIOLET, 0.08))
	Art.circle(canvas, sc, 11.0 * s, Color(VIOLET, 0.2))
	Art.arc(canvas, sc, 14.0 * s, -2.7, -0.6, Color("#ead9ff"), 3.2 * s)
	Art.arc(canvas, sc, 17.0 * s + sin(time * 2.0) * 1.6, time * 0.8, time * 0.8 + 2.0, Color(VIOLET, 0.7), 2.0 * s)
	Art.poly(canvas, Art.star(sc, 7.5 * s, 3.2 * s, 4, time * 0.25), Color("#f1e8ff"))
	Art.circle(canvas, sc, 2.8 * s, Color("#ffffff"))
	# 光柱
	Art.poly(canvas, [sc + Vector2(-9, -18) * s, sc + Vector2(9, -18) * s, sc + Vector2(20, 62) * s, sc + Vector2(-20, 62) * s], Color(VIOLET, 0.05))

static func _struct_grove_e(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 左右古树交织成拱门
	for side in [-1.0, 1.0]:
		var x: float = 25.0 * float(side)
		Art.poly(canvas, [o + Vector2(x - 10.0 * side, 27) * s, o + Vector2(x - 6.0 * side, -8) * s, o + Vector2(x + 8.0 * side, -22) * s, o + Vector2(x + 15.0 * side, 27) * s], BARK if side < 0.0 else BARK_LO)
		Art.line(canvas, o + Vector2(x, -6) * s, o + Vector2(x, 23) * s, Color("#866042"), 1.8 * s)
		for i in 4:
			var t := float(i) / 3.0
			var a := o + Vector2(x * 0.75, -18.0 - t * 12.0) * s
			var b := o + Vector2(side * (34.0 + t * 14.0), -30.0 - t * 16.0) * s
			Art.line(canvas, a, b, BARK, 4.0 * s)
	# 拱门树干
	Art.poly(canvas, [o + Vector2(-18, 27) * s, o + Vector2(-12, -12) * s, o + Vector2(0, -30) * s, o + Vector2(12, -12) * s, o + Vector2(18, 27) * s, o + Vector2(10, 27) * s, o + Vector2(8, 2) * s, o + Vector2(0, -6) * s, o + Vector2(-8, 2) * s, o + Vector2(-10, 27) * s], BARK)
	Art.poly(canvas, [o + Vector2(-8, 27) * s, o + Vector2(-6, 2) * s, o + Vector2(0, -4) * s, o + Vector2(6, 2) * s, o + Vector2(8, 27) * s], Color("#11231f"))
	# 门内灵光
	var pulse := 0.5 + 0.5 * sin(time * 2.0)
	Art.ellipse(canvas, o + Vector2(0, 14) * s, 7.0 * s, 16.0 * s, Color(GLOW, 0.18 + 0.12 * pulse))
	Art.arc(canvas, o + Vector2(0, 8) * s, 8.0 * s, 0.2, PI - 0.2, Color("#b8ffe6"), 2.0 * s)
	# 树冠
	var parts := [Vector2(-31, -30), Vector2(30, -32), Vector2(-16, -40), Vector2(14, -42), Vector2(0, -48), Vector2(-34, -18), Vector2(34, -20)]
	for i in parts.size():
		var cp: Vector2 = o + (parts[i] as Vector2) * s
		var r := (13.0 if i < 2 else 11.0) * s
		Art.circle(canvas, cp, r, Color("#1c4a3e") if i % 2 == 0 else Color("#28634f"))
		Art.circle(canvas, cp + Vector2(-r * 0.25, -r * 0.25), r * 0.55, Color("#3f896a") if i % 2 == 0 else Color("#5bab80"))
		Art.circle(canvas, cp + Vector2(-r * 0.4, -r * 0.4), r * 0.16, Color(0.88, 1.0, 0.86, 0.55))
	# 垂灯
	for i in 3:
		var x := -25.0 + i * 25.0
		var ly := -14.0 + sin(time * 1.5 + i) * 1.5
		Art.line(canvas, o + Vector2(x, -28) * s, o + Vector2(x, ly) * s, Color("#3a6652"), 1.5 * s)
		Art.circle(canvas, o + Vector2(x, ly + 3) * s, 4.2 * s, Color(0.96, 0.78, 0.42, 0.28))
		Art.circle(canvas, o + Vector2(x, ly + 3) * s, 2.4 * s, Color("#f5d58c"))

static func _struct_tower_e(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 基座
	Art.ellipse(canvas, o + Vector2(0, 24) * s, 28.0 * s, 10.0 * s, Color("#263a4a"))
	Art.polyline(canvas, Art.ellipse_poly(o + Vector2(0, 24) * s, 28.0 * s, 10.0 * s), SILVER, 2.0 * s, true)
	# 塔身
	var body := [o + Vector2(-13, 24) * s, o + Vector2(-7, -18) * s, o + Vector2(0, -30) * s, o + Vector2(7, -18) * s, o + Vector2(13, 24) * s]
	Art.poly(canvas, body, Color("#708294"))
	Art.poly(canvas, [o + Vector2(-13, 24) * s, o + Vector2(-7, -18) * s, o + Vector2(0, -30) * s, o + Vector2(-1, 24) * s], Color("#a8bac8"))
	Art.polyline(canvas, body, Color("#273342"), 1.8 * s, true)
	for i in 3:
		var y := 16.0 - float(i) * 12.0
		Art.line(canvas, o + Vector2(-6 + i * 0.5, y) * s, o + Vector2(6 - i * 0.5, y) * s, Color("#2d3e50"), 1.4 * s)
		Art.rrect(canvas, o + Vector2(0, y - 5.0) * s, 4.0 * s, 6.0 * s, 1.5 * s, Color(GLOW.darkened(0.25)))
	# 顶部水晶
	var bob := sin(time * 2.0) * 1.4
	var tc := o + Vector2(0, -38 + bob) * s
	Art.circle(canvas, tc, 15.0 * s, Color(VIOLET, 0.1))
	Art.poly(canvas, [tc + Vector2(0, -15) * s, tc + Vector2(9, 0) * s, tc + Vector2(4, 12) * s, tc + Vector2(-5, 12) * s, tc + Vector2(-9, 0) * s], Color("#b9c9ff"))
	Art.poly(canvas, [tc + Vector2(0, -15) * s, tc + Vector2(9, 0) * s, tc + Vector2(2, 2) * s], Color("#eef1ff"))
	Art.poly(canvas, [tc + Vector2(0, -15) * s, tc + Vector2(2, 2) * s, tc + Vector2(-9, 0) * s], Color("#6e7fd6"))
	# 环绕星轨
	Art.arc(canvas, tc, 18.0 * s, time * 0.9, time * 0.9 + 2.2, Color(VIOLET, 0.75), 2.0 * s)
	Art.arc(canvas, tc, 22.0 * s, -time * 0.7 + 1.0, -time * 0.7 + 3.0, Color(GLOW, 0.45), 1.4 * s)
	Art.circle(canvas, tc + Vector2(cos(time) * 20.0, sin(time) * 7.0 - 3.0) * s, 2.6 * s, Color("#e9e3ff"))

static func _struct_fountain_e(canvas: CanvasItem, o: Vector2, s: float, time: float) -> void:
	# 石质水池
	Art.ellipse(canvas, o + Vector2(0, 16) * s, 38.0 * s, 18.0 * s, Color("#4d5d6c"))
	Art.ellipse(canvas, o + Vector2(0, 14) * s, 34.0 * s, 15.0 * s, Color("#8b9b9d"))
	Art.ellipse(canvas, o + Vector2(0, 15) * s, 29.0 * s, 11.5 * s, Color("#1f5d64"))
	Art.ellipse(canvas, o + Vector2(-4, 13) * s, 20.0 * s, 6.0 * s, Color("#4ba3a3"))
	Art.ellipse(canvas, o + Vector2(-9, 11) * s, 9.0 * s, 2.4 * s, Color("#b3f0e8", 0.7))
	# 池边石沿纹路
	for i in 6:
		var ang := TAU * float(i) / 6.0 + 0.3
		var p := o + Vector2(cos(ang) * 31.0, 14.0 + sin(ang) * 14.0) * s
		Art.circle(canvas, p, 2.4 * s, Color("#d5d3bc", 0.6))
	# 月牙雕塑
	Art.arc(canvas, o + Vector2(0, -10) * s, 23.0 * s, -2.65, -0.45, Color("#c4d3dd"), 5.0 * s)
	Art.arc(canvas, o + Vector2(0, -10) * s, 23.0 * s, -2.4, -0.7, Color(VIOLET, 0.45), 1.4 * s)
	# 莲花与灵光
	var bob := sin(time * 1.9) * 1.5
	var lc := o + Vector2(0, 10 + bob) * s
	for i in 6:
		var a := TAU * float(i) / 6.0
		Art.ellipse(canvas, lc + Vector2(cos(a) * 8.0, sin(a) * 3.4) * s, 6.5 * s, 2.6 * s, Color("#7fd4b5") if i % 2 == 0 else Color("#b1e5e2"), a)
	Art.circle(canvas, lc, 4.2 * s, Color("#f0e1a6"))
	Art.circle(canvas, lc, 2.0 * s, Color("#fffbe6"))
	for i in 3:
		var t := fmod(time * 0.24 + float(i) * 0.33, 1.0)
		Art.circle(canvas, lc + Vector2(sin(t * 5.0 + i) * 16.0, -t * 34.0) * s, 1.7 * s, Color(0.78, 0.98, 0.94, 0.7 * (1.0 - t * 0.4)))

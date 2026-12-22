class_name SelectionCard
extends Control
## 底部操作栏左侧的选中实体信息卡：左侧为兵种/建筑的手绘立绘。

const PORTRAIT_RECT := Rect2(12, 10, 146, 146)

signal portrait_double_clicked

var state: BattleState
var player_faction := 1
var kind := ""
var entity_id := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	custom_minimum_size = Vector2(380, 166)
	tooltip_text = "双击左侧立绘：将镜头移动到当前选中的单位或建筑。"
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and event.double_click:
		if PORTRAIT_RECT.has_point(event.position) and kind != "" and entity_id != 0:
			accept_event()
			portrait_double_clicked.emit()

func set_unit(p_state: BattleState, p_id: int) -> void:
	state = p_state
	kind = "unit"
	entity_id = p_id
	queue_redraw()

func set_structure(p_state: BattleState, p_id: int) -> void:
	state = p_state
	kind = "structure"
	entity_id = p_id
	queue_redraw()

func clear(p_state: BattleState) -> void:
	state = p_state
	kind = ""
	entity_id = 0
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	Art.rrect(self, size * 0.5, w, h, 10.0, Color("#1b322c"), Color("#6e9787"), 1.3)
	Art.rrect(self, Vector2(5.0, h * 0.5), 3.0, h - 22.0, 1.5, Color(Ui.C_TEAL, 0.85))
	if state == null:
		return
	var ent: Dictionary = {}
	if kind == "unit":
		ent = state.units.get(entity_id, {})
	elif kind == "structure":
		ent = state.structures.get(entity_id, {})
	var f_bold := Ui.font("semibold")
	var f_reg := Ui.font("body")
	var f_small := Ui.font("body")
	if ent.is_empty():
		# 未选中时展示战术辅助 AI「爱」，避免左下角空着
		PortraitArt.draw_ai(self, PORTRAIT_RECT, 0.0)
		var x0 := 174.0
		draw_string(f_bold, Vector2(x0, 34.0), "战术辅助 AI · 爱", HORIZONTAL_ALIGNMENT_LEFT, w - x0 - 12.0, 18, Ui.C_GOLD_BRIGHT)
		draw_string(f_small, Vector2(x0, 55.0), "待命中 · 战术频道在线", HORIZONTAL_ALIGNMENT_LEFT, w - x0 - 12.0, 12, Ui.C_TEAL)
		Art.line(self, Vector2(x0, 66.0), Vector2(w - 12.0, 66.0), Color(Ui.C_TEAL, 0.25), 1.0)
		draw_string(f_reg, Vector2(x0, 90.0), "选择一支部队或建筑，", HORIZONTAL_ALIGNMENT_LEFT, w - x0 - 12.0, 14, Ui.C_TEXT)
		draw_string(f_reg, Vector2(x0, 112.0), "我会调出它的手绘立绘与资料。", HORIZONTAL_ALIGNMENT_LEFT, w - x0 - 12.0, 14, Ui.C_TEXT)
		draw_string(f_small, Vector2(x0, 143.0), "「需要雷达或炮火支援时，直接叫我。」", HORIZONTAL_ALIGNMENT_LEFT, w - x0 - 12.0, 11, Ui.C_DIM)
		return
	var is_player := int(ent.get("faction", player_faction)) == player_faction
	var tag_col := Ui.C_TEAL if is_player else Ui.C_RED
	# 左侧手绘立绘
	if kind == "unit":
		PortraitArt.draw_unit(self, PORTRAIT_RECT, str(ent.get("art", "")), 0.0)
	else:
		PortraitArt.draw_structure(self, PORTRAIT_RECT, ent, player_faction, 0.0)
	var x0 := 174.0
	var name_str := str(ent.name)
	draw_string(f_bold, Vector2(x0, 32.0), name_str, HORIZONTAL_ALIGNMENT_LEFT, w - x0 - 64.0, 21, Ui.C_TEXT)
	# 阵营标签
	var tag := "我方" if is_player else "敌方"
	var tag_w := f_small.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 14.0
	Art.rrect(self, Vector2(w - 14.0 - tag_w * 0.5, 25.0), tag_w, 20.0, 10.0, Color(tag_col, 0.16), Color(tag_col, 0.55), 1.0)
	draw_string(f_small, Vector2(w - 14.0 - tag_w, 39.0), tag, HORIZONTAL_ALIGNMENT_LEFT, tag_w, 11, tag_col)
	# 类型与军衔
	var role_str := "建筑"
	var role_col := Ui.C_MUTED
	if kind == "unit":
		var def := state.get_unit_def(ent)
		var callsign := str(ent.get("callsign", ""))
		if callsign != "":
			role_str = "%s · %s · %s" % [str(def.title), callsign, state.unit_rank_name(ent)]
		else:
			role_str = "%s · %s" % [str(def.title), state.unit_rank_name(ent)]
		if state.unit_rank(ent) == 2:
			role_col = Ui.C_GOLD_BRIGHT
	draw_string(f_small, Vector2(x0, 53.0), role_str, HORIZONTAL_ALIGNMENT_LEFT, w - x0 - 16.0, 12, role_col)
	# 血条
	var bar_w: float = max(80.0, w - x0 - 86.0)
	var bar_y := 66.0
	var hp_txt := "%d / %d" % [int(ent.hp), int(ent.max_hp)]
	draw_string(f_small, Vector2(x0 + bar_w + 6.0, bar_y + 7.0), hp_txt, HORIZONTAL_ALIGNMENT_LEFT, 68.0, 11, Ui.C_MUTED)
	Art.rrect(self, Vector2(x0 + bar_w * 0.5, bar_y + 3.0), bar_w + 2.0, 8.0, 4.0, Color("#0e1e19"), Color(0.55, 0.68, 0.62, 0.4), 1.0)
	var ratio: float = clampf(float(ent.hp) / float(ent.max_hp), 0.0, 1.0)
	if ratio > 0.0:
		var hp_col := Color("#a9d486") if ratio > 0.5 else (Color("#e0b36a") if ratio > 0.25 else Color("#e07961"))
		Art.rrect(self, Vector2(x0 + 1.0 + (bar_w - 2.0) * ratio * 0.5, bar_y + 3.0), max(2.0, (bar_w - 2.0) * ratio), 5.0, 2.5, hp_col)
	if kind == "unit":
		var def2 := state.get_unit_def(ent)
		# 行动点
		draw_string(f_small, Vector2(x0, 98.0), "行动点", HORIZONTAL_ALIGNMENT_LEFT, 60.0, 12, Ui.C_MUTED)
		for i in 2:
			var p := Vector2(x0 + 57.0 + float(i) * 16.0, 93.5)
			Art.circle(self, p, 5.3, Color("#ffd47f") if int(ent.ap) > i else Color("#38574c"))
			if int(ent.ap) > i:
				Art.circle(self, p, 2.2, Color("#fff1c9"))
		if bool(ent.guard):
			Art.draw_icon(self, "shield", Vector2(x0 + 96.0, 93.5), 17.0, Color("#93d8ca"))
			draw_string(f_small, Vector2(x0 + 108.0, 98.0), "防御", HORIZONTAL_ALIGNMENT_LEFT, 120.0, 12, Color("#93d8ca"))
		# 属性
		var stats := "攻%d  甲%d  移%d  程%s  视%d" % [int(ent.atk), int(ent.armor), int(ent.move), _range_str(int(def2.range_min), int(def2.range_max)), int(ent.vision)]
		draw_string(f_reg, Vector2(x0, 121.0), stats, HORIZONTAL_ALIGNMENT_LEFT, w - x0 - 12.0, 13, Color("#e4e6d6"))
		# 附加信息：人口、击毁数与晋升进度
		var extra := "人口 %d" % int(ent.pop)
		if str(ent.role) == "boss":
			if int(ent.id) == int(state.boss_id):
				extra = "敌方统帅 · 高威胁目标"
			elif int(ent.faction) == int(state.player_faction):
				extra = "终极单位 · 高威胁目标"
			else:
				extra = "Boss 单位 · 高威胁目标"
		elif state.unit_rank(ent) >= 2:
			extra += " · 王牌技能已解锁"
		else:
			extra += " · 击毁 %d/%d" % [min(int(ent.get("xp", 0)), GameData.RANK_ACE_XP), GameData.RANK_ACE_XP]
		if int(ent.hp) * 100 < int(ent.max_hp) * 40:
			extra += " · 生命垂危"
		draw_string(f_small, Vector2(x0, 143.0), extra, HORIZONTAL_ALIGNMENT_LEFT, w - x0 - 12.0, 12, Ui.C_MUTED)
	else:
		var sdef := state.get_structure_def(ent)
		var status := "已就绪"
		var status_col := Ui.C_GREEN
		if int(ent.get("disabled_turns", 0)) > 0:
			status = "磁暴瘫痪 · %d 回合" % int(ent.disabled_turns)
			status_col = Ui.C_GOLD_BRIGHT
		elif bool(ent.under_construction):
			status = "建造中 · 还需 %d 回合" % int(ent.build_left)
			status_col = Ui.C_GOLD_BRIGHT
		elif not ent.queue.is_empty():
			status = "生产队列 %d / %d" % [ent.queue.size(), GameData.MAX_QUEUE]
			status_col = Ui.C_GOLD_BRIGHT
		draw_string(f_small, Vector2(x0, 95.0), "状态", HORIZONTAL_ALIGNMENT_LEFT, 40.0, 12, Ui.C_MUTED)
		draw_string(f_bold, Vector2(x0 + 36.0, 95.0), status, HORIZONTAL_ALIGNMENT_LEFT, w - x0 - 44.0, 13, status_col)
		var tags: Array = []
		if bool(sdef.is_core):
			tags.append("核心")
		if not sdef.produces.is_empty():
			tags.append("生产")
		if not sdef.get("researches", []).is_empty():
			tags.append("科技研究")
		if bool(sdef.get("is_boss_center", false)):
			tags.append("BOSS 建造")
		if sdef.is_core:
			tags.append("基地建设")
		if bool(sdef.get("is_turret", false)):
			tags.append("自动炮击 射程 %d" % int(sdef.turret_range))
		if bool(sdef.get("is_healer", false)):
			tags.append("回合治疗 %d" % int(sdef.heal_amount))
		if bool(sdef.get("is_collector", false)):
			tags.append("资源采集")
		if int(sdef.get("aura_radius", 0)) > 0:
			tags.append("护盾光环 %d 格" % int(sdef.aura_radius))
		if bool(ent.get("is_spawner", false)) and not bool(sdef.is_core):
			tags.append("持续增援")
		var tx := x0
		for tg in tags:
			var tw := f_small.get_string_size(str(tg), HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 14.0
			if tx + tw > w - 10.0:
				break
			Art.rrect(self, Vector2(tx + tw * 0.5, 119.0), tw, 19.0, 9.0, Color(1, 1, 1, 0.06), Color(0.7, 0.86, 0.78, 0.35), 1.0)
			draw_string(f_small, Vector2(tx + 7.0, 132.0), str(tg), HORIZONTAL_ALIGNMENT_LEFT, tw, 11, Ui.C_MUTED)
			tx += tw + 6.0
		draw_string(f_small, Vector2(x0, 150.0), "护甲 %d · 视野 %d" % [int(ent.armor), int(ent.vision)], HORIZONTAL_ALIGNMENT_LEFT, w - x0 - 12.0, 11, Ui.C_DIM)

func _range_str(rmin: int, rmax: int) -> String:
	if rmin == rmax:
		return str(rmax)
	return "%d-%d" % [rmin, rmax]

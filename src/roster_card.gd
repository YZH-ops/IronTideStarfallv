class_name RosterCard
extends Control
## 左侧编队列表中的可点击卡片（部队 / 建筑共用）。

signal card_pressed(kind: String, id: int)

var kind := "unit"
var state: BattleState
var player_faction := 1
var entity_id := 0
var selected := false
var hover := false

func configure(p_kind: String, p_state: BattleState, p_player: int, p_id: int, p_selected: bool) -> void:
	kind = p_kind
	state = p_state
	player_faction = p_player
	entity_id = p_id
	selected = p_selected
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	custom_minimum_size = Vector2(0, 50 if kind == "unit" else 46)
	queue_redraw()

func _ready() -> void:
	mouse_entered.connect(func(): hover = true; queue_redraw())
	mouse_exited.connect(func(): hover = false; queue_redraw())
	gui_input.connect(_on_gui_input)

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		accept_event()
		emit_signal("card_pressed", kind, entity_id)

func set_selected(v: bool) -> void:
	selected = v
	queue_redraw()

func _draw() -> void:
	if state == null or size.x <= 4.0:
		return
	var ent: Dictionary = state.units.get(entity_id, {}) if kind == "unit" else state.structures.get(entity_id, {})
	if ent.is_empty():
		return
	var bg := Color("#1e332c")
	var border := Color("#456459")
	if selected:
		bg = Color("#2d4d42")
		border = Ui.C_GOLD
	elif hover:
		bg = Color("#233c33")
		border = Color("#4b5245")
	Art.rrect(self, size * 0.5, size.x, size.y, 8.0, Color(bg, 0.94), border, 1.4 if selected else 1.0)
	if selected:
		Art.rrect(self, Vector2(3.0, size.y * 0.5), 3.0, size.y - 14.0, 1.5, Ui.C_TEAL)
	# 头像
	var pc := Vector2(30.0, size.y * 0.5 - 1.0)
	if kind == "unit":
		WarArt.draw_unit(self, pc, ent, player_faction, false, false, 0.0, 0.46, false)
	else:
		WarArt.draw_structure(self, pc + Vector2(0, 1), ent, player_faction, false, false, 0.0, 0.37, false)
	# 名称
	var f_name := Ui.font("semibold")
	var f_small := Ui.font("body")
	var name_col := Ui.C_GOLD_BRIGHT if selected else Ui.C_TEXT
	draw_string(f_name, Vector2(60, 19), str(ent.name), HORIZONTAL_ALIGNMENT_LEFT, size.x - 100.0, 15, name_col)
	# 血条
	var bar_x := 60.0
	var bar_w: float = max(40.0, size.x - 70.0)
	var bar_y := 25.0 if kind == "unit" else 24.0
	var bar_h := 4.5
	Art.rrect(self, Vector2(bar_x + bar_w * 0.5, bar_y + bar_h * 0.5), bar_w + 2.0, bar_h + 2.0, 2.5, Color("#10201b"), Color(0.5, 0.58, 0.6, 0.35), 1.0)
	var ratio: float = clampf(float(ent.hp) / float(ent.max_hp), 0.0, 1.0)
	if ratio > 0.0:
		var hp_col := Color("#94a37f") if ratio > 0.5 else (Color("#b39c67") if ratio > 0.25 else Color("#a25c4e"))
		if kind == "structure":
			hp_col = Ui.C_TEAL if ratio > 0.3 else Ui.C_RED
		Art.rrect(self, Vector2(bar_x + 1.0 + (bar_w - 2.0) * ratio * 0.5, bar_y + bar_h * 0.5), max(2.0, (bar_w - 2.0) * ratio), bar_h - 1.0, 2.0, hp_col)
	# 右侧信息
	if kind == "unit":
		for i in 2:
			var p := Vector2(size.x - 18.0 + float(i) * 9.0, 14.0)
			Art.circle(self, p, 2.7, Color("#c2ad84") if int(ent.ap) > i else Color("#355146"))
		var st_txt := "生命 %d/%d" % [int(ent.hp), int(ent.max_hp)]
		var rank := state.unit_rank(ent)
		if rank == 2:
			st_txt += " · 王牌"
		elif rank == 1:
			st_txt += " · 老兵"
		if bool(ent.guard):
			st_txt += " · 盾墙"
		if int(ent.ap) <= 0:
			st_txt += " · 待命"
		draw_string(f_small, Vector2(60, size.y - 6.0), st_txt, HORIZONTAL_ALIGNMENT_LEFT, size.x - 68.0, 11, Ui.C_MUTED)
	else:
		var st := "已就绪"
		if bool(ent.under_construction):
			st = "施工中 · 还需 %d 回合" % int(ent.build_left)
		elif not ent.queue.is_empty():
			st = "生产队列 %d" % ent.queue.size()
		draw_string(f_small, Vector2(60, size.y - 5.0), st, HORIZONTAL_ALIGNMENT_LEFT, size.x - 68.0, 11, Ui.C_MUTED)

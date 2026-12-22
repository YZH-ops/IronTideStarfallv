class_name CampaignScreen
extends Control
## 单战役选择界面：从列表选中“奥斯塔特 · 废墟”，然后进入这张地图。

var main
var faction := GameData.HUMAN
var content_root: Control
var mission_card: PanelContainer
var completed := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bd := CachedBackdrop.new()
	bd.mode = "campaign"
	bd.faction = faction
	add_child(bd)
	bd.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.05, 0.045, 0.10)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_content()

func _accent() -> Color:
	return Ui.C_HUMAN

func _key() -> String:
	return "human"

func _build_content() -> void:
	content_root = Control.new()
	content_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(content_root)
	content_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var prog: Dictionary = main.get_progress(GameData.HUMAN)
	completed = int(prog.get("mission", 0)) >= 1
	var info: Dictionary = GameData.CAMPAIGNS["human"]
	var m: Dictionary = GameData.MISSIONS[0]
	var mi: Dictionary = m["human"]
	var root := Ui.vbox(12)
	content_root.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 26.0
	root.offset_right = -26.0
	root.offset_top = 16.0
	root.offset_bottom = -16.0
	# ---------- 顶栏 ----------
	var header := Ui.hbox(12)
	root.add_child(header)
	var back := Ui.button("← 返回标题", "ghost", 15, Vector2(118, 38))
	back.pressed.connect(func(): main.show_title())
	header.add_child(back)
	header.add_child(Ui.title_label("战役", 34, Ui.C_GOLD_BRIGHT))
	var vline := ColorRect.new()
	vline.color = Color(Ui.C_GOLD_DIM, 0.5)
	vline.custom_minimum_size = Vector2(1, 30)
	vline.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(vline)
	header.add_child(EmblemView.make(GameData.HUMAN, 44))
	var fv := Ui.vbox(0)
	fv.alignment = BoxContainer.ALIGNMENT_CENTER
	header.add_child(fv)
	fv.add_child(Ui.label(GameData.faction_name(GameData.HUMAN), 21, _accent().lightened(0.15), "title_bold"))
	fv.add_child(Ui.label("公元 2107 · %s" % str(info.war_title), 13, Ui.C_MUTED))
	header.add_child(Ui.spacer())
	header.add_child(Ui.chip("战役已通关" if completed else "战役待命", Ui.C_GOLD_BRIGHT if completed else Ui.C_TEAL, Color(Ui.C_GOLD if completed else Ui.C_TEAL, 0.12)))
	# ---------- 主体 ----------
	var body := Ui.hbox(16)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(body)
	# 左列：作战列表
	var left := Ui.vbox(10)
	left.custom_minimum_size = Vector2(400, 0)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 0.82
	body.add_child(left)
	var list_head := Ui.hbox(8)
	left.add_child(list_head)
	list_head.add_child(Ui.label("作战列表", 20, Ui.C_GOLD_BRIGHT, "title_bold"))
	list_head.add_child(Ui.spacer())
	list_head.add_child(Ui.label("奥斯塔特战区 · 1 场战斗", 12, Ui.C_DIM))
	# 战役卡片
	mission_card = Ui.panel(Color(0.085, 0.14, 0.12, 0.94), Color(_accent(), 0.8), 10, 12, 10)
	mission_card.mouse_filter = Control.MOUSE_FILTER_STOP
	mission_card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mission_card.tooltip_text = "点击选择并进入这场战斗"
	mission_card.gui_input.connect(_on_card_input)
	left.add_child(mission_card)
	var card_v := Ui.vbox(8)
	mission_card.add_child(card_v)
	var thumb_panel := Ui.panel(Color(0.07, 0.12, 0.105, 0.96), Color("#2d3730"), 4, 4, 4)
	thumb_panel.custom_minimum_size = Vector2(0, 212)
	thumb_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_v.add_child(thumb_panel)
	var thumb := MapThumb.new()
	thumb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	thumb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	thumb_panel.add_child(thumb)
	var chip_row := Ui.hbox(8)
	card_v.add_child(chip_row)
	chip_row.add_child(Ui.chip(str(m.chapter), _accent(), Color(_accent(), 0.12)))
	chip_row.add_child(Ui.chip("已选中", Ui.C_GOLD_BRIGHT, Color(Ui.C_GOLD, 0.14)))
	chip_row.add_child(Ui.spacer())
	chip_row.add_child(Ui.label("点击卡片或下方按钮进入", 11, Ui.C_DIM))
	var card_bottom := Ui.hbox(8)
	card_v.add_child(card_bottom)
	var card_text := Ui.vbox(2)
	card_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card_bottom.add_child(card_text)
	card_text.add_child(Ui.label(str(mi.name), 27, Ui.C_GOLD_BRIGHT, "title_bold"))
	card_text.add_child(Ui.label(str(mi.tagline), 14, Color("#cbbd9c"), "semibold"))
	var enter_small := Ui.button("进入战场", "primary", 15, Vector2(120, 42))
	enter_small.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	enter_small.pressed.connect(_on_enter_pressed)
	card_bottom.add_child(enter_small)
	# 战区概况补充
	var intel_panel := Ui.panel(Color(0.085, 0.135, 0.12, 0.88), Color("#303a31"), 8, 12, 10)
	intel_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(intel_panel)
	var intel := Ui.vbox(6)
	intel_panel.add_child(intel)
	intel.add_child(Ui.label("战区速览", 15, Ui.C_GOLD_BRIGHT, "semibold"))
	intel.add_child(_wrap_label("爱已经把奥斯塔特的轨道影像与已知战场资料整理到右侧简报里；轨道登陆点、银叶大道、中央运河断桥与月辉外庭的地标会随推进逐渐亮起，更远处的资源点与防线需要派侦察兵探明。", 13, Ui.C_MUTED))
	var facts := Ui.hbox(8)
	intel.add_child(facts)
	facts.add_child(_fact("战场", "28 × 18 战区"))
	facts.add_child(_fact("资源点", "8 合金残骸 · 4 能源井"))
	facts.add_child(_fact("敌军", "星穹圣所 · 星穹巨像"))
	# 右列：作战简报
	var right := Ui.vbox(10)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio = 1.18
	body.add_child(right)
	var brief_panel := Ui.panel(Color(0.085, 0.14, 0.12, 0.92), Color("#5a7f6f"), 10, 16, 13)
	brief_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(brief_panel)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	brief_panel.add_child(scroll)
	var brief := Ui.vbox(8)
	brief.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(brief)
	var bchip := Ui.hbox(8)
	brief.add_child(bchip)
	bchip.add_child(Ui.chip(str(m.chapter), _accent(), Color(_accent(), 0.12)))
	bchip.add_child(Ui.spacer())
	if completed:
		bchip.add_child(Ui.chip("已通关 · 可再次部署", Ui.C_GOLD_BRIGHT, Color(Ui.C_GOLD, 0.12)))
	brief.add_child(Ui.label(str(mi.name), 36, Ui.C_GOLD_BRIGHT, "title_bold"))
	brief.add_child(Ui.label(str(mi.tagline), 16, _accent().lightened(0.15), "semibold"))
	brief.add_child(Ui.hsep(Color(_accent(), 0.25)))
	# 背景介绍由战术辅助 AI「爱」来讲，而不是旁白说明
	var ai_box := AiDialogue.new()
	ai_box.configure(GameData.ai_intro_lines(), 138.0, false)
	ai_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brief.add_child(ai_box)
	var obj_panel := Ui.panel(Color(0.035, 0.045, 0.038, 0.92), Color(_accent(), 0.32), 8, 12, 9)
	brief.add_child(obj_panel)
	var obj_v := Ui.vbox(3)
	obj_panel.add_child(obj_v)
	obj_v.add_child(Ui.label("胜利条件", 12, _accent().lightened(0.18), "semibold"))
	obj_v.add_child(Ui.label(GameData.objective_title(m), 18, Ui.C_GOLD_BRIGHT, "title_bold"))
	obj_v.add_child(_wrap_label(GameData.objective_brief(m, GameData.HUMAN), 13, Ui.C_MUTED))
	# 可用部队
	brief.add_child(Ui.label("本场可用部队", 14, Ui.C_GOLD, "semibold"))
	var units_grid := GridContainer.new()
	units_grid.columns = 2
	units_grid.add_theme_constant_override("h_separation", 8)
	units_grid.add_theme_constant_override("v_separation", 5)
	brief.add_child(units_grid)
	for uid in ["scout", "engineer", "mgunner", "grenadier", "sniper", "hound", "tank", "medic_drone"]:
		var ud := GameData.get_unit_def(uid)
		units_grid.add_child(_unit_chip(ud))
	var cmd_row := Ui.hbox(8)
	brief.add_child(cmd_row)
	cmd_row.add_child(_command_chip("雷达扫描", "1 指挥点 · 揭示半径 4 的迷雾"))
	cmd_row.add_child(_command_chip("炮火支援", "2 指挥点 · 呼叫轨道炮击"))
	# 作战提示
	var tip_panel := Ui.panel(Color(0.09, 0.14, 0.11, 0.72), Color("#5a7f6f"), 8, 12, 9)
	brief.add_child(tip_panel)
	var tip_v := Ui.vbox(3)
	tip_panel.add_child(tip_v)
	tip_v.add_child(Ui.label("作战提示", 12, Ui.C_GOLD, "semibold"))
	tip_v.add_child(_wrap_label(str(mi.tips), 13, Color("#c1bfb1")))
	brief.add_child(Ui.spacer(false, 4))
	# 底部主按钮
	var footer := Ui.hbox(12)
	right.add_child(footer)
	var note := Ui.vbox(1)
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(note)
	note.add_child(Ui.label("已选中战役：%s" % str(mi.name), 13, Ui.C_TEXT, "semibold"))
	note.add_child(Ui.label("进入战场后将建立前线基地，与星辉守军展开回合制战斗。", 11, Ui.C_DIM))
	var primary := Ui.button("再次进入战场" if completed else "进入战场 · 奥斯塔特废墟", "primary", 20, Vector2(300, 58))
	primary.pressed.connect(_on_enter_pressed)
	footer.add_child(primary)

func _wrap_label(text: String, font_size: int, color: Color, font_name: String = "") -> Label:
	var l: Label
	if font_name == "":
		l = Ui.label(text, font_size, color)
	else:
		l = Ui.label(text, font_size, color, font_name)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

func _fact(title: String, value: String) -> Control:
	var p := Ui.panel(Color(0.065, 0.11, 0.095, 0.85), Color("#2a332b"), 6, 9, 7)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := Ui.vbox(2)
	p.add_child(v)
	v.add_child(Ui.label(title, 11, Ui.C_DIM))
	v.add_child(_wrap_label(value, 12, Ui.C_TEXT, "semibold"))
	return p

func _unit_chip(ud: Dictionary) -> Control:
	var p := Ui.panel(Color(0.075, 0.13, 0.11, 0.9), Color("#303b33"), 6, 9, 6)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var h := Ui.hbox(8)
	p.add_child(h)
	var dot := ColorRect.new()
	dot.color = Ui.C_TEAL
	dot.custom_minimum_size = Vector2(3, 18)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(dot)
	var v := Ui.vbox(1)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	v.add_child(Ui.label(str(ud.name), 13, Ui.C_TEXT, "semibold"))
	v.add_child(Ui.label("%s · 人口 %d · %d 合金" % [GameData.role_name(str(ud.role)), int(ud.pop), int(ud.cost_gears)], 10, Ui.C_DIM))
	return p

func _command_chip(title: String, desc: String) -> Control:
	var p := Ui.panel(Color(0.045, 0.06, 0.06, 0.92), Color(Ui.C_GOLD, 0.28), 6, 10, 7)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := Ui.vbox(1)
	p.add_child(v)
	v.add_child(Ui.label(title, 13, Ui.C_GOLD_BRIGHT, "semibold"))
	v.add_child(Ui.label(desc, 10, Ui.C_MUTED))
	return p

func _on_card_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_on_enter_pressed()

func _on_enter_pressed() -> void:
	Sound.play("click", -10.0, 0.95)
	main.start_battle(GameData.HUMAN, 0)

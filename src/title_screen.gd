class_name TitleScreen
extends Control

var main
var backdrop: Control

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop = CachedBackdrop.new()
	backdrop.mode = "title"
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_corner_badges()
	_build_center()
	_build_footer()

func _build_corner_badges() -> void:
	var topbar := Ui.hbox(0)
	topbar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(topbar)
	topbar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	topbar.offset_left = 34.0
	topbar.offset_right = -34.0
	topbar.offset_top = 26.0
	topbar.offset_bottom = 86.0
	# 左上角：人类阵营
	var left := Ui.hbox(10)
	topbar.add_child(left)
	left.add_child(EmblemView.make(GameData.HUMAN, 46))
	var lv := Ui.vbox(0)
	lv.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_child(lv)
	lv.add_child(_shadow_label(Ui.label("人类远征军", 18, Ui.C_HUMAN, "title_bold")))
	lv.add_child(_shadow_label(Ui.label("公元 2107 · 近未来远征群", 12, Color("#ffe2a8"))))
	topbar.add_child(Ui.spacer())
	# 右上角：精灵阵营
	var right := Ui.hbox(10)
	topbar.add_child(right)
	var rv := Ui.vbox(0)
	rv.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_child(rv)
	var t1 := _shadow_label(Ui.label("星辉议会", 18, Ui.C_ELF, "title_bold"))
	t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rv.add_child(t1)
	var t2 := _shadow_label(Ui.label("奥斯塔特 · 月辉守军", 12, Color("#d5f3d9")))
	t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rv.add_child(t2)
	right.add_child(EmblemView.make(GameData.ELF, 46))

func _build_center() -> void:
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_top = -12.0
	var content := Ui.vbox(0)
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(content)
	# 标题
	var title := Ui.label("铁潮与星辉", 112, Ui.C_GOLD_BRIGHT, "title_bold")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.05, 0.92))
	title.add_theme_constant_override("outline_size", 12)
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	title.add_theme_constant_override("shadow_offset_x", 0)
	title.add_theme_constant_override("shadow_offset_y", 7)
	content.add_child(title)
	var sub := Ui.label("I R O N   T I D E   &   S T A R F A L L", 19, Color("#ffe4ad"), "latin")
	sub.add_theme_color_override("font_shadow_color", Color(0.01, 0.05, 0.06, 0.7))
	sub.add_theme_constant_override("shadow_offset_x", 1)
	sub.add_theme_constant_override("shadow_offset_y", 2)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(sub)
	var gap1 := Control.new()
	gap1.custom_minimum_size = Vector2(0, 6)
	gap1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(gap1)
	var tagline := _shadow_label(Ui.label("公元 2107  ·  奥斯塔特城废墟  ·  人类近未来远征军", 18, Color("#fff0d0")))
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(tagline)
	# 装饰分隔线
	var deco := Ui.hbox(10)
	deco.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_child(deco)
	var line_l := ColorRect.new()
	line_l.color = Color(Ui.C_GOLD, 0.5)
	line_l.custom_minimum_size = Vector2(78, 1)
	deco.add_child(line_l)
	var dc := Ui.label("◆", 10, Ui.C_GOLD)
	deco.add_child(dc)
	var line_r := ColorRect.new()
	line_r.color = Color(Ui.C_GOLD, 0.5)
	line_r.custom_minimum_size = Vector2(78, 1)
	deco.add_child(line_r)
	var gap2 := Control.new()
	gap2.custom_minimum_size = Vector2(0, 24)
	gap2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(gap2)
	# 菜单
	var menu := Ui.vbox(11)
	menu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content.add_child(menu)
	var started: bool = main != null and main.has_continue()
	var go := Ui.button("继续战役" if started else "开始战役", "primary", 19, Vector2(318, 54))
	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	go.pressed.connect(func(): main.show_campaign(GameData.HUMAN))
	menu.add_child(go)
	var sub2 := Ui.label("奥斯塔特 · 废墟  —  选择战役并进入战场", 13, Color("#f4ead1"))
	sub2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu.add_child(sub2)
	var helpb := Ui.button("指挥官手册", "secondary", 18, Vector2(318, 50))
	helpb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	helpb.pressed.connect(func(): main.open_help())
	menu.add_child(helpb)
	var quitb := Ui.button("退出游戏", "ghost", 17, Vector2(318, 44))
	quitb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	quitb.pressed.connect(func(): get_tree().quit())
	menu.add_child(quitb)
	# 爱的问候：让 AI 从标题界面就开始陪伴
	var gap3 := Control.new()
	gap3.custom_minimum_size = Vector2(0, 16)
	gap3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(gap3)
	var ai := AiDialogue.new()
	ai.configure([GameData.ai_title_line()], 76.0, true)
	ai.custom_minimum_size = Vector2(620, 0)
	ai.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content.add_child(ai)

func _progress_phrase(next_mission: int) -> String:
	if next_mission >= 3:
		return "战役已通关"
	if next_mission <= 0:
		return "尚未开战"
	return "进度 %d / 3" % next_mission

func _build_footer() -> void:
	var foot := Ui.hbox(0)
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(foot)
	foot.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	foot.offset_left = 34.0
	foot.offset_right = -34.0
	foot.offset_top = -42.0
	foot.offset_bottom = -18.0
	foot.add_child(_shadow_label(Ui.label("小队侦察 · 干员声线 · 工兵采矿 · 王牌技能", 13, Color(0.95, 0.91, 0.78, 0.95))))
	foot.add_child(Ui.spacer())
	var right_tip := _shadow_label(Ui.label("v0.6.0  ·  Godot 4.8  ·  自动存档", 13, Color(0.9, 0.88, 0.76, 0.92)))
	right_tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	foot.add_child(right_tip)

func _shadow_label(lbl: Label) -> Label:
	lbl.add_theme_color_override("font_shadow_color", Color(0.02, 0.05, 0.05, 0.75))
	lbl.add_theme_constant_override("shadow_offset_x", 1)
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	return lbl

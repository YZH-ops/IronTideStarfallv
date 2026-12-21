class_name FactionSelectScreen
extends Control

var main

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bd := CachedBackdrop.new()
	bd.mode = "title"
	add_child(bd)
	bd.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.035, 0.045, 0.66)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var root := Ui.vbox(12)
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 26.0
	root.offset_right = -26.0
	root.offset_top = 22.0
	root.offset_bottom = -20.0
	# 标题
	var head := Ui.vbox(4)
	root.add_child(head)
	var h1 := Ui.title_label("选择你的阵营", 44, Ui.C_GOLD_BRIGHT)
	h1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_child(h1)
	var h2 := Ui.label("两个视角，同一场战争。选择一方，开始三章战役。", 16, Ui.C_MUTED)
	h2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_child(h2)
	# 卡片
	var cards_center := CenterContainer.new()
	cards_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(cards_center)
	var cards := Ui.hbox(26)
	cards.alignment = BoxContainer.ALIGNMENT_CENTER
	cards_center.add_child(cards)
	cards.add_child(_make_card(GameData.HUMAN))
	cards.add_child(_make_card(GameData.ELF))
	var foot := Ui.label("两个阵营的战役进度、战功与军械库相互独立。所有战斗规则一致，兵种与建筑完全不同。", 13, Ui.C_DIM)
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(foot)
	# 返回按钮
	var back := Ui.button("← 返回标题", "ghost", 15, Vector2(126, 38))
	add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	back.position = Vector2(22, 20)
	back.pressed.connect(func(): main.show_title())

func _card_style(faction: int, hover: bool) -> StyleBoxFlat:
	var accent := Ui.C_HUMAN if faction == GameData.HUMAN else Ui.C_ELF
	var border := accent if hover else Color(accent, 0.42)
	var bg := Color("#1d241d") if hover else Color("#131713")
	return Ui.stylebox(bg, border, 2 if hover else 1, 16, 24, 20, 12 if hover else 6)

func _make_card(faction: int) -> Control:
	var info: Dictionary = GameData.CAMPAIGNS[GameData.faction_key(faction)]
	var prog: Dictionary = main.get_progress(faction)
	var accent := Ui.C_HUMAN if faction == GameData.HUMAN else Ui.C_ELF
	var accent2 := Ui.C_TEAL if faction == GameData.HUMAN else Ui.C_VIOLET
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(492, 0)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.add_theme_stylebox_override("panel", _card_style(faction, false))
	card.mouse_entered.connect(func():
		card.add_theme_stylebox_override("panel", _card_style(faction, true))
	)
	card.mouse_exited.connect(func():
		card.add_theme_stylebox_override("panel", _card_style(faction, false))
	)
	var v := Ui.vbox(6)
	card.add_child(v)
	# 顶部细色彩条
	var strip := ColorRect.new()
	strip.color = Color(accent, 0.78)
	strip.custom_minimum_size = Vector2(0, 3)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(strip)
	var spacer0 := Control.new()
	spacer0.custom_minimum_size = Vector2(0, 2)
	v.add_child(spacer0)
	var emblem := EmblemView.make(faction, 96)
	v.add_child(emblem)
	var title := Ui.label(str(info.name), 35, accent.lightened(0.14), "title_bold")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	var war := Ui.label("战役 · %s" % info.war_title, 19, Ui.C_GOLD_BRIGHT, "semibold")
	war.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(war)
	var motto := Ui.label("「%s」" % info.motto, 14, Ui.C_MUTED)
	motto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(motto)
	v.add_child(Ui.hsep(Color(accent, 0.22)))
	var desc := Ui.label(str(info.short), 15, Ui.C_TEXT)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(440, 0)
	v.add_child(desc)
	var feat_text := ""
	for ft in info.features:
		feat_text += "[color=#%s]◆[/color]  %s\n" % [accent.to_html(false), str(ft)]
	feat_text = feat_text.strip_edges()
	var feats := Ui.rich(feat_text, 14, Color("#c8c5b8"))
	feats.custom_minimum_size = Vector2(440, 0)
	v.add_child(feats)
	v.add_child(Ui.spacer(false, 2))
	# 进度
	var ptext := "尚未开始战役"
	if int(prog.mission) >= 3:
		ptext = "战役已通关 · 军械库已投入 %d 战功" % int(prog.honors)
	elif main.progress_started(prog):
		ptext = "当前进度：已完成 %d / 3 章 · 战功 %d" % [int(prog.mission), int(prog.honors)]
	ptext += "" if not main.progress_started(prog) else "\n再次开始将重置该阵营的进度与军械库。"
	var pl := Ui.label(ptext, 13, (Ui.C_GOLD if main.progress_started(prog) else Ui.C_MUTED))
	pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(pl)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 4)
	v.add_child(gap)
	var btn := Ui.button("开始战役 · %s" % info.war_title, "primary", 18, Vector2(0, 50))
	btn.pressed.connect(func(): main.request_new_campaign(faction))
	v.add_child(btn)
	var flavor := Ui.label(str(info.kicker) + "  ·  三章战役", 12, Color(accent2, 0.8))
	flavor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(flavor)
	return card

class_name AiDialogue
extends PanelContainer
## 战术辅助 AI「爱」的对白面板：肖像 + 对白 + 在线状态。

var portrait: AiPortraitView
var text_box: VBoxContainer
var compact := false

func configure(lines: Array, portrait_size: float = 148.0, p_compact: bool = false) -> AiDialogue:
	compact = p_compact
	add_theme_stylebox_override("panel", Ui.stylebox(Color(0.065, 0.135, 0.125, 0.95), Color(0.48, 0.93, 0.84, 0.58), 1, 12, 13, 10, 5))
	var row := Ui.hbox(12)
	add_child(row)
	portrait = AiPortraitView.new()
	portrait.portrait_size = portrait_size
	row.add_child(portrait)
	var col := Ui.vbox(5)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(col)
	# 标题行：名字 + 在线状态
	var head := Ui.hbox(8)
	col.add_child(head)
	var name_l := Ui.label("战术辅助 AI · 爱", 16 if not compact else 14, Ui.C_GOLD_BRIGHT, "title_bold")
	head.add_child(name_l)
	var dot := ColorRect.new()
	dot.color = Ui.C_TEAL
	dot.custom_minimum_size = Vector2(6, 6)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(dot)
	head.add_child(Ui.label("在线", 11, Ui.C_TEAL, "semibold"))
	head.add_child(Ui.spacer())
	head.add_child(Ui.label("LOVE / 战术频道", 10, Ui.C_DIM, "latin_light"))
	# 对白正文：每一句独立成行，读起来更像对话
	text_box = Ui.vbox(3)
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_box.add_theme_constant_override("separation", 3)
	col.add_child(text_box)
	for i in lines.size():
		var line_col := Color("#c9fff4") if i == 0 else Color("#eef3e5")
		var one := Ui.label(str(lines[i]), 14 if not compact else 13, line_col)
		one.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		one.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_box.add_child(one)
	# 底部提示
	if not compact:
		col.add_child(Ui.hsep(Color(0.48, 0.93, 0.84, 0.20)))
		col.add_child(Ui.label("「我会一直在线。需要雷达或炮火支援时，直接叫我。」", 11, Ui.C_DIM))
	return self

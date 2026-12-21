class_name Ui
extends RefCounted
## 统一视觉风格与控件工厂。

const C_BG := Color("#15231f")
const C_BG2 := Color("#1d312b")
const C_PANEL := Color("#1b2e28")
const C_PANEL2 := Color("#274038")
const C_PANEL3 := Color("#36564d")
const C_BORDER := Color("#5a8274")
const C_BORDER_SOFT := Color("#335149")
const C_GOLD := Color("#ddb56d")
const C_GOLD_BRIGHT := Color("#f7e0ab")
const C_GOLD_DIM := Color("#a5895b")
const C_TEXT := Color("#f4eedf")
const C_MUTED := Color("#bdc5b6")
const C_DIM := Color("#8fa094")
const C_TEAL := Color("#67d6c3")
const C_TEAL_DARK := Color("#2f7569")
const C_RED := Color("#e67c63")
const C_RED_DARK := Color("#7a392e")
const C_GREEN := Color("#a7d583")
const C_VIOLET := Color("#b99ce4")
const C_HUMAN := Color("#e4b66d")
const C_ELF := Color("#8bdaa8")
const C_HUMAN_DARK := Color("#493d29")
const C_ELF_DARK := Color("#254435")

static var _font_cache: Dictionary = {}
static var _style_cache: Dictionary = {}

static func _make_system_font(names: Array, weight: int) -> SystemFont:
	var f := SystemFont.new()
	var arr := PackedStringArray()
	for n in names:
		arr.append(str(n))
	f.font_names = arr
	f.font_weight = weight
	f.allow_system_fallback = true
	return f

static func font(kind: String = "body") -> Font:
	if _font_cache.has(kind):
		return _font_cache[kind]
	var f: Font
	match kind:
		"title":
			f = _make_system_font(["STKaiti", "KaiTi", "华文楷体", "楷体", "Microsoft YaHei UI", "Microsoft YaHei"], 400)
		"title_bold":
			f = _make_system_font(["STKaiti", "KaiTi", "华文楷体", "楷体", "Microsoft YaHei UI", "Microsoft YaHei"], 700)
		"bold":
			f = _make_system_font(["Microsoft YaHei UI", "Microsoft YaHei", "微软雅黑", "Segoe UI"], 700)
		"semibold":
			f = _make_system_font(["Microsoft YaHei UI", "Microsoft YaHei", "微软雅黑", "Segoe UI"], 600)
		"latin":
			f = _make_system_font(["Bahnschrift", "Segoe UI", "Arial"], 600)
		"latin_light":
			f = _make_system_font(["Bahnschrift", "Segoe UI", "Arial"], 300)
		_:
			f = _make_system_font(["Microsoft YaHei UI", "Microsoft YaHei", "微软雅黑", "Segoe UI"], 400)
	_font_cache[kind] = f
	return f

static func build_theme() -> Theme:
	var t := Theme.new()
	t.default_font = font("body")
	t.default_font_size = 16
	t.set_color("font_color", "Label", C_TEXT)
	return t

static func label(text: String, size: int = 16, color: Color = C_TEXT, kind: String = "body") -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", font(kind))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l

static func title_label(text: String, size: int = 42, color: Color = C_GOLD_BRIGHT) -> Label:
	var l := label(text, size, color, "title_bold")
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 3)
	return l

static func rich(text: String, size: int = 16, color: Color = C_TEXT, kind: String = "body") -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_theme_font_override("normal_font", font(kind))
	r.add_theme_font_override("bold_font", font("bold"))
	r.add_theme_font_override("italics_font", font(kind))
	r.add_theme_font_override("bold_italics_font", font("bold"))
	r.add_theme_font_override("mono_font", font("body"))
	r.add_theme_font_size_override("normal_font_size", size)
	r.add_theme_font_size_override("bold_font_size", size)
	r.add_theme_font_size_override("italics_font_size", size)
	r.add_theme_font_size_override("bold_italics_font_size", size)
	r.add_theme_font_size_override("mono_font_size", size)
	r.add_theme_color_override("default_color", color)
	r.text = text
	return r

static func stylebox(bg: Color, border: Color = Color.TRANSPARENT, border_w: int = 1, radius: int = 10, pad_h: int = 16, pad_v: int = 10, shadow: int = 0) -> StyleBoxFlat:
	var key := "%s|%s|%d|%d|%d|%d|%d" % [bg.to_html(), border.to_html(), border_w, radius, pad_h, pad_v, shadow]
	if _style_cache.has(key):
		return _style_cache[key]
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	if shadow > 0:
		sb.shadow_color = Color(0, 0, 0, 0.35)
		sb.shadow_size = shadow
		sb.shadow_offset = Vector2(0, 3)
	_style_cache[key] = sb
	return sb

static func panel(bg: Color = C_PANEL, border: Color = C_BORDER, radius: int = 12, pad_h: int = 14, pad_v: int = 12, border_w: int = 1, shadow: int = 0) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", stylebox(bg, border, border_w, radius, pad_h, pad_v, shadow))
	return p

static func panel_with_style(sb: StyleBoxFlat) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", sb)
	return p

static func button(text: String, variant: String = "secondary", font_size: int = 16, min_size: Vector2 = Vector2(0, 0)) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", font("semibold" if variant != "primary" else "bold"))
	b.add_theme_font_size_override("font_size", font_size)
	if min_size != Vector2.ZERO:
		b.custom_minimum_size = min_size
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	apply_button_style(b, variant)
	return b

static func apply_button_style(b: Button, variant: String) -> void:
	var normal: StyleBoxFlat
	var hover: StyleBoxFlat
	var pressed: StyleBoxFlat
	var disabled: StyleBoxFlat
	var font_col: Color
	var hover_col: Color
	match variant:
		"primary":
			normal = stylebox(Color("#e1b36d"), Color("#f7e0ab"), 1, 4, 22, 12, 3)
			hover = stylebox(Color("#f2cc91"), Color("#fff0c9"), 1, 4, 22, 12, 4)
			pressed = stylebox(Color("#b98a4f"), Color("#e1b36d"), 1, 4, 22, 12, 1)
			disabled = stylebox(Color("#403d32"), Color("#58523f"), 1, 4, 22, 12)
			font_col = Color("#1b1510")
			hover_col = Color("#140f0a")
		"danger":
			normal = stylebox(Color("#44251f"), Color("#a75b4b"), 1, 4, 20, 10)
			hover = stylebox(Color("#5c2f27"), Color("#e28a76"), 1, 4, 20, 10)
			pressed = stylebox(Color("#301813"), Color("#b96655"), 1, 4, 20, 10)
			disabled = stylebox(Color("#25211c"), Color("#3e3830"), 1, 4, 20, 10)
			font_col = Color("#f4c9bc")
			hover_col = Color("#ffe9e0")
		"ghost":
			normal = stylebox(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 4, 14, 8)
			hover = stylebox(Color(1, 1, 1, 0.05), Color(C_BORDER), 1, 4, 14, 8)
			pressed = stylebox(Color(0, 0, 0, 0.18), Color(C_GOLD_DIM), 1, 4, 14, 8)
			disabled = stylebox(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 4, 14, 8)
			font_col = C_TEXT
			hover_col = C_GOLD_BRIGHT
		"tab":
			normal = stylebox(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 3, 10, 7)
			hover = stylebox(Color(1, 1, 1, 0.04), Color(C_BORDER_SOFT), 1, 3, 10, 7)
			pressed = stylebox(Color(0, 0, 0, 0.15), Color(C_GOLD_DIM), 1, 3, 10, 7)
			disabled = stylebox(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 3, 10, 7)
			font_col = C_MUTED
			hover_col = C_TEXT
		"action":
			normal = stylebox(Color("#253f37"), Color("#608c7b"), 1, 4, 12, 8)
			hover = stylebox(Color("#34584c"), Color(C_GOLD), 1, 4, 12, 8, 2)
			pressed = stylebox(Color("#1a2e28"), Color(C_GOLD_DIM), 1, 4, 12, 8)
			disabled = stylebox(Color("#1b2b26"), Color("#345048"), 1, 4, 12, 8)
			font_col = C_TEXT
			hover_col = C_GOLD_BRIGHT
		_:
			normal = stylebox(Color("#253f37"), Color("#5f8a79"), 1, 4, 20, 10)
			hover = stylebox(Color("#34584c"), Color(C_GOLD), 1, 4, 20, 10, 2)
			pressed = stylebox(Color("#1a2e28"), Color(C_GOLD_DIM), 1, 4, 20, 10)
			disabled = stylebox(Color("#1c2c27"), Color("#36534a"), 1, 4, 20, 10)
			font_col = C_TEXT
			hover_col = C_GOLD_BRIGHT
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("disabled", disabled)
	b.add_theme_stylebox_override("focus", hover)
	b.add_theme_color_override("font_color", font_col)
	b.add_theme_color_override("font_hover_color", hover_col)
	b.add_theme_color_override("font_pressed_color", hover_col)
	b.add_theme_color_override("font_focus_color", hover_col)
	b.add_theme_color_override("font_disabled_color", Color("#7f9187"))

static func set_tab_style(b: Button, active: bool) -> void:
	if active:
		b.add_theme_stylebox_override("normal", stylebox(Color("#305046"), C_GOLD_DIM, 1, 3, 10, 7))
		b.add_theme_stylebox_override("hover", stylebox(Color("#3a6052"), C_GOLD, 1, 3, 10, 7))
		b.add_theme_color_override("font_color", C_GOLD_BRIGHT)
		b.add_theme_color_override("font_hover_color", C_GOLD_BRIGHT)
	else:
		b.add_theme_stylebox_override("normal", stylebox(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 3, 10, 7))
		b.add_theme_stylebox_override("hover", stylebox(Color(1, 1, 1, 0.04), C_BORDER_SOFT, 1, 3, 10, 7))
		b.add_theme_color_override("font_color", C_MUTED)
		b.add_theme_color_override("font_hover_color", C_TEXT)

static func hbox(sep: int = 8) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h

static func vbox(sep: int = 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v

static func spacer(horizontal: bool = true, min_size: float = 0.0) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if horizontal:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if min_size > 0.0:
			c.custom_minimum_size.x = min_size
	else:
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
		if min_size > 0.0:
			c.custom_minimum_size.y = min_size
	return c

static func margin(child: Control, left: int = 0, top: int = 0, right: int = 0, bottom: int = 0) -> MarginContainer:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", left)
	m.add_theme_constant_override("margin_top", top)
	m.add_theme_constant_override("margin_right", right)
	m.add_theme_constant_override("margin_bottom", bottom)
	m.add_child(child)
	return m

static func hsep(color: Color = C_BORDER_SOFT) -> ColorRect:
	var r := ColorRect.new()
	r.color = color
	r.custom_minimum_size = Vector2(0, 1)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

static func chip(text: String, color: Color = C_GOLD, bg: Color = Color(0, 0, 0, 0.28), size: int = 13) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", stylebox(bg, color.darkened(0.35), 1, 12, 10, 4))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := label(text, size, color, "semibold")
	p.add_child(l)
	return p

static func full_rect(c: Control) -> Control:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c

static func fade_in(c: CanvasItem, duration: float = 0.25) -> void:
	c.modulate.a = 0.0
	var tw := c.create_tween()
	tw.tween_property(c, "modulate:a", 1.0, duration)

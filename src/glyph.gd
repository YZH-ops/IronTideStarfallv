class_name GlyphIcon
extends Control

var kind := "gear"
var color := Ui.C_GOLD
var icon_size := 20.0

static func make(p_kind: String, p_size: float = 20.0, p_color: Color = Ui.C_GOLD) -> GlyphIcon:
	var g := GlyphIcon.new()
	g.kind = p_kind
	g.icon_size = p_size
	g.color = p_color
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.custom_minimum_size = Vector2(p_size + 6.0, p_size + 6.0)
	g.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return g

func _draw() -> void:
	Art.draw_icon(self, kind, size * 0.5, icon_size, color)

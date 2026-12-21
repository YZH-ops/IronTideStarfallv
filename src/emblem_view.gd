class_name EmblemView
extends Control

var faction := GameData.HUMAN
var emblem_radius := 0.0
var time := 0.0

static func make(p_faction: int, p_size: float) -> EmblemView:
	var e := EmblemView.new()
	e.faction = p_faction
	e.emblem_radius = p_size * 0.46
	e.mouse_filter = Control.MOUSE_FILTER_IGNORE
	e.custom_minimum_size = Vector2(p_size, p_size)
	e.size = Vector2(p_size, p_size)
	e.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	e.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return e

func _ready() -> void:
	set_process(true)

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	var r: float = emblem_radius if emblem_radius > 0.0 else min(size.x, size.y) * 0.46
	WarArt.draw_emblem(self, size * 0.5, r, faction, time)

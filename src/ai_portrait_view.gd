class_name AiPortraitView
extends Control
## 战术辅助 AI「爱」的肖像控件（带轻微呼吸动画）。

var time := 0.0
var portrait_size := 150.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	custom_minimum_size = Vector2(portrait_size, portrait_size)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	queue_redraw()

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	time += delta
	queue_redraw()

func _draw() -> void:
	if size.x < 4.0 or size.y < 4.0:
		return
	PortraitArt.draw_ai(self, Rect2(Vector2.ZERO, size), time)

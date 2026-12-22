class_name AiPortraitView
extends Control
## 战术辅助 AI「爱」的肖像控件（带轻微呼吸动画）。

var time := 0.0
var portrait_size := 150.0
var _redraw_accum := 0.0
const REDRAW_INTERVAL := 0.05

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
	_redraw_accum += delta
	# AI 肖像现在包含较密的笔触与光效；装饰性动画按 20fps 重绘，避免每帧重放整套矢量指令。
	if _redraw_accum >= REDRAW_INTERVAL:
		_redraw_accum = 0.0
		queue_redraw()

func _draw() -> void:
	if size.x < 4.0 or size.y < 4.0:
		return
	PortraitArt.draw_ai(self, Rect2(Vector2.ZERO, size), time)

class_name MiniMap
extends Control
## 右下角小地图：把小地图内容缓存到 SubViewport 纹理，控制绘制频率并保留点击/拖动跳转。

signal target_requested(world_pos: Vector2)

var state: BattleState
var world: BattleWorld
var player_faction := 1
var _dragging := false
var _map_rect := Rect2()
var _viewport: SubViewport
var _canvas: MiniMapCanvas
var _accum := 0.0
var _last_size := Vector2i.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_viewport = SubViewport.new()
	_viewport.transparent_bg = true
	_viewport.disable_3d = true
	_viewport.gui_disable_input = true
	_viewport.render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_viewport)
	_canvas = MiniMapCanvas.new()
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_viewport.add_child(_canvas)
	resized.connect(_on_resized)
	_sync_canvas()
	queue_redraw()
	call_deferred("_render")

func _on_resized() -> void:
	_map_rect = Rect2()
	_sync_canvas()
	_render()

func _sync_canvas() -> void:
	if _viewport == null or _canvas == null:
		return
	_canvas.state = state
	_canvas.world = world
	_canvas.player_faction = player_faction
	var target := Vector2i(max(1, int(ceil(size.x))), max(1, int(ceil(size.y))))
	if target != _last_size:
		_last_size = target
		_viewport.size = target
		_canvas.size = Vector2(target)
	if _map_rect.size.x <= 0.0:
		_pass_layout()
	_canvas.map_rect = _map_rect

func _render() -> void:
	if _viewport == null or state == null or world == null:
		return
	_sync_canvas()
	if _map_rect.size.x <= 0.0:
		return
	_canvas.queue_redraw()
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_accum += delta
	if _accum >= 0.07:
		_accum = 0.0
		_render()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		if event.pressed:
			_emit_at(event.position)
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		_emit_at(event.position)
		accept_event()

func _emit_at(local: Vector2) -> void:
	if world == null:
		return
	if _map_rect.size.x <= 0.0:
		_pass_layout()
	if _map_rect.size.x <= 0.0:
		return
	var nx := clampf((local.x - _map_rect.position.x) / _map_rect.size.x, 0.0, 1.0)
	var ny := clampf((local.y - _map_rect.position.y) / _map_rect.size.y, 0.0, 1.0)
	var wp := Vector2(nx * world.world_size.x, ny * world.world_size.y)
	emit_signal("target_requested", wp)

func _draw() -> void:
	if _viewport != null:
		var tex := _viewport.get_texture()
		if tex != null:
			draw_texture_rect(tex, Rect2(Vector2.ZERO, size), false)

func _pass_layout() -> void:
	var pad := 8.0
	var avail := size - Vector2(pad * 2.0, pad * 2.0)
	if world == null or avail.x <= 0.0 or avail.y <= 0.0:
		return
	var aspect := world.world_size.x / world.world_size.y
	var map_w := avail.x
	var map_h := map_w / aspect
	if map_h > avail.y:
		map_h = avail.y
		map_w = map_h * aspect
	_map_rect = Rect2(Vector2((size.x - map_w) * 0.5, (size.y - map_h) * 0.5), Vector2(map_w, map_h))

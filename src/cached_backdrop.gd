class_name CachedBackdrop
extends Control
## 将昂贵的标题/战役手绘背景只渲染一次到纹理，之后每帧只绘制一张贴图。
## 视觉内容与原 Backdrop 一致，但不逐帧重画上千个矢量笔触。

var mode := "title"
var faction := GameData.HUMAN

var _viewport: SubViewport
var _scene: Backdrop
var _last_size := Vector2i(-1, -1)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_viewport = SubViewport.new()
	_viewport.transparent_bg = false
	_viewport.disable_3d = true
	_viewport.gui_disable_input = true
	_viewport.render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_viewport)
	_scene = Backdrop.new()
	_scene.mode = mode
	_scene.faction = faction
	_scene.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scene.time = 2.0
	_viewport.add_child(_scene)
	# Backdrop 在 _ready 中会重新打开 process，因此等它入树后再冻结。
	_scene.set_process(false)
	resized.connect(_refresh_cache)
	_refresh_cache()
	queue_redraw()

func _refresh_cache() -> void:
	if _viewport == null:
		return
	var target := Vector2i(max(1, int(ceil(size.x))), max(1, int(ceil(size.y))))
	if target == _last_size:
		return
	_last_size = target
	_viewport.size = target
	_scene.size = Vector2(target)
	_scene.queue_redraw()
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE

func _draw() -> void:
	if _viewport == null:
		return
	var tex := _viewport.get_texture()
	if tex != null:
		draw_texture_rect(tex, Rect2(Vector2.ZERO, size), false)

class_name BattleWorld
extends Node2D
## 战场世界：相机、静态地形层与动态绘制层。

signal view_changed

const PAD := 92.0
const R := 58.0
const HEX_W := 100.459
const ROW_H := 87.0
const EFFECT_COLORS := {
	"teal": Color("#5ad8c4"), "red": Color("#b4685a"), "gold": Color("#efd08c"),
	"green": Color("#8ed891"), "violet": Color("#b69cff"), "white": Color("#f2f6f2"),
	"orange": Color("#bb8457")
}

var state: BattleState
var cols := 20
var rows := 14
var world_size := Vector2(2200, 1400)
var camera: Camera2D
var terrain_layer: TerrainLayer
var terrain_viewport: SubViewport
var terrain_sprite: Sprite2D
var static_overlay_viewport: SubViewport
var static_overlay_layer: StaticOverlayLayer
var static_overlay_sprite: Sprite2D
var fog_viewport: SubViewport
var fog_layer: FogLayer
var fog_sprite: Sprite2D
var fog_material: ShaderMaterial
var base_layer: WorldBaseLayer
var dynamic_layer: DynamicLayer
var overlay_signature := -1
var overlay_check_accum := 0.0
var focus := Vector2.ZERO
var zoom := 0.8
var min_zoom := 0.5
var max_zoom := 1.2
var open_center := Vector2(720, 450)
var open_size := Vector2(834, 616)
var viewport_size := Vector2(1440, 900)
var camera_input_enabled := true
var last_viewport_size := Vector2.ZERO
var _first_layout := true

func compute_layout(p_cols: int, p_rows: int) -> Dictionary:
	cols = p_cols
	rows = p_rows
	world_size = Vector2(PAD * 2.0 + HEX_W * (float(cols) + 0.5), PAD * 2.0 + R * 2.0 + ROW_H * float(rows - 1))
	return {"cols": cols, "rows": rows, "world_size": world_size}

func create(state_ref: BattleState) -> void:
	state = state_ref
	compute_layout(state.cols, state.rows)
	for ch in get_children():
		ch.queue_free()
	camera = Camera2D.new()
	camera.enabled = true
	camera.position_smoothing_enabled = false
	add_child(camera)
	camera.make_current()
	# 静态地图只绘制一次到 SubViewport 纹理中，之后每帧只渲染一张贴图，
	# 避免 500 多个六边形格子的矢量绘制指令在每一帧被重新提交。
	base_layer = WorldBaseLayer.new()
	base_layer.world = self
	base_layer.z_index = -11
	add_child(base_layer)
	terrain_viewport = SubViewport.new()
	terrain_viewport.size = Vector2i(int(ceil(world_size.x)), int(ceil(world_size.y)))
	terrain_viewport.transparent_bg = true
	terrain_viewport.disable_3d = true
	terrain_viewport.gui_disable_input = true
	terrain_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	terrain_viewport.render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE
	add_child(terrain_viewport)
	terrain_layer = TerrainLayer.new()
	terrain_layer.world = self
	terrain_layer.state = state
	terrain_layer.z_index = 0
	terrain_viewport.add_child(terrain_layer)
	terrain_sprite = Sprite2D.new()
	terrain_sprite.centered = false
	terrain_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	terrain_sprite.texture = terrain_viewport.get_texture()
	terrain_sprite.z_index = -10
	add_child(terrain_sprite)
	# 资源点缓存为透明贴图，只有归属变化时才重新烘焙。
	static_overlay_viewport = SubViewport.new()
	static_overlay_viewport.size = terrain_viewport.size
	static_overlay_viewport.transparent_bg = true
	static_overlay_viewport.disable_3d = true
	static_overlay_viewport.gui_disable_input = true
	static_overlay_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	# 资源点归属会随战局变化而重新烘焙；每次重绘前必须清空旧纹理。
	static_overlay_viewport.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	add_child(static_overlay_viewport)
	static_overlay_layer = StaticOverlayLayer.new()
	static_overlay_layer.world = self
	static_overlay_layer.state = state
	static_overlay_viewport.add_child(static_overlay_layer)
	static_overlay_sprite = Sprite2D.new()
	static_overlay_sprite.centered = false
	static_overlay_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	static_overlay_sprite.texture = static_overlay_viewport.get_texture()
	static_overlay_sprite.z_index = -9
	add_child(static_overlay_sprite)
	# 战争迷雾单独烘焙在低分辨率贴图中，再通过模糊着色器显示为柔软的雾。
	# 半分辨率已足够，模糊会让网格边界完全消失在雾里。
	var fog_size := Vector2i(int(ceil(world_size.x * 0.5)), int(ceil(world_size.y * 0.5)))
	var fog_factor := Vector2(float(fog_size.x) / world_size.x, float(fog_size.y) / world_size.y)
	fog_viewport = SubViewport.new()
	fog_viewport.size = fog_size
	fog_viewport.transparent_bg = true
	fog_viewport.disable_3d = true
	fog_viewport.gui_disable_input = true
	fog_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	# 视野会随着移动、雷达与回合不断变化；每次重绘前必须清空旧迷雾，
	# 否则即使状态里已经“看见”，旧的黑色雾团仍会残留在纹理上。
	fog_viewport.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	add_child(fog_viewport)
	fog_layer = FogLayer.new()
	fog_layer.world = self
	fog_layer.state = state
	fog_layer.scale = fog_factor
	fog_viewport.add_child(fog_layer)
	fog_sprite = Sprite2D.new()
	fog_sprite.centered = false
	fog_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	fog_sprite.texture = fog_viewport.get_texture()
	fog_sprite.scale = Vector2(1.0 / fog_factor.x, 1.0 / fog_factor.y)
	fog_sprite.z_index = -8
	var fog_shader = load("res://src/fog_blur.gdshader")
	if fog_shader != null:
		fog_material = ShaderMaterial.new()
		fog_material.shader = fog_shader
		fog_material.set_shader_parameter("texel_size", Vector2(1.0 / float(fog_size.x), 1.0 / float(fog_size.y)))
		fog_sprite.material = fog_material
	add_child(fog_sprite)
	dynamic_layer = DynamicLayer.new()
	dynamic_layer.world = self
	dynamic_layer.state = state
	dynamic_layer.z_index = 0
	add_child(dynamic_layer)
	zoom = _fit_zoom()
	var core := state.get_player_core()
	if not core.is_empty():
		focus = hex_center(core.pos)
	else:
		focus = world_size * 0.5
	_clamp_focus()
	_apply_camera()
	_first_layout = false
	if terrain_layer != null:
		terrain_layer.queue_redraw()
	if terrain_viewport != null:
		terrain_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	refresh_static_overlay(true)
	if dynamic_layer != null:
		dynamic_layer.queue_redraw()
	set_process(true)

func refresh_terrain() -> void:
	# 工兵架设浮桥等地形变化后，重新烘焙地形缓存。
	if terrain_layer != null:
		terrain_layer.queue_redraw()
	if terrain_viewport != null:
		terrain_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE

func refresh_static_overlay(force: bool = false) -> void:
	if state == null or static_overlay_viewport == null:
		return
	var sig := state.world_visual_signature()
	if not force and sig == overlay_signature:
		return
	overlay_signature = sig
	static_overlay_layer.queue_redraw()
	static_overlay_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	if fog_layer != null and fog_viewport != null:
		fog_layer.queue_redraw()
		fog_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE

func hex_center(pos: Vector2i) -> Vector2:
	return Vector2(PAD + HEX_W * (float(pos.x) + 0.5 * float(pos.y & 1) + 0.5), PAD + R + float(pos.y) * ROW_H)

func world_bounds() -> Rect2:
	return Rect2(Vector2.ZERO, world_size)

func _fit_zoom() -> float:
	var zx := open_size.x / (HEX_W * 8.3)
	var zy := open_size.y / (ROW_H * 6.7)
	return clampf(min(zx, zy), min_zoom, max_zoom)

func set_open_area(rect: Rect2) -> void:
	open_center = rect.position + rect.size * 0.5
	open_size = rect.size
	if _first_layout:
		_first_layout = false
		zoom = _fit_zoom()
		var core := state.get_player_core() if state != null else {}
		if not core.is_empty():
			focus = hex_center(core.pos)
	_clamp_focus()
	_apply_camera()
	emit_signal("view_changed")

func _process(delta: float) -> void:
	if camera == null:
		return
	var vs := get_viewport_rect().size
	if vs != last_viewport_size:
		last_viewport_size = vs
		viewport_size = vs
		_clamp_focus()
		_apply_camera()
	# 视野或资源点归属变化可能发生在 UI 刷新之外，低频率检查一次缓存签名。
	overlay_check_accum += delta
	if overlay_check_accum >= 0.25:
		overlay_check_accum = 0.0
		refresh_static_overlay()
	# 键盘平移
	var move := Vector2.ZERO
	if camera_input_enabled:
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			move.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			move.x += 1.0
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			move.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			move.y += 1.0
	if move != Vector2.ZERO:
		focus += move.normalized() * 680.0 * delta / zoom
		_clamp_focus()
		_apply_camera()
		emit_signal("view_changed")

func _clamp_focus() -> void:
	var half_w := open_size.x * 0.5 / zoom
	var half_h := open_size.y * 0.5 / zoom
	if world_size.x <= half_w * 2.0:
		focus.x = world_size.x * 0.5
	else:
		focus.x = clampf(focus.x, half_w, world_size.x - half_w)
	if world_size.y <= half_h * 2.0:
		focus.y = world_size.y * 0.5
	else:
		focus.y = clampf(focus.y, half_h, world_size.y - half_h)

func _apply_camera() -> void:
	if camera == null:
		return
	viewport_size = get_viewport_rect().size
	var shift := (open_center - viewport_size * 0.5) / zoom
	camera.position = focus - shift
	camera.zoom = Vector2(zoom, zoom)

func world_to_screen(world_pos: Vector2) -> Vector2:
	return (world_pos - focus) * zoom + open_center

func screen_to_world(screen_pos: Vector2) -> Vector2:
	return focus + (screen_pos - open_center) / zoom

func get_view_world_rect() -> Rect2:
	var sz := open_size / zoom
	return Rect2(focus - sz * 0.5, sz)

func focus_on_world(world_pos: Vector2) -> void:
	focus = world_pos
	_clamp_focus()
	_apply_camera()
	emit_signal("view_changed")

func focus_on_hex(pos: Vector2i) -> void:
	focus_on_world(hex_center(pos))

func pan_by_screen(delta: Vector2) -> void:
	focus -= delta / zoom
	_clamp_focus()
	_apply_camera()
	emit_signal("view_changed")

func zoom_at(screen_pos: Vector2, factor: float) -> void:
	var anchor_world := screen_to_world(screen_pos)
	zoom = clampf(zoom * factor, min_zoom, max_zoom)
	# 让锚点保持在光标下
	focus = anchor_world - (screen_pos - open_center) / zoom
	_clamp_focus()
	_apply_camera()
	emit_signal("view_changed")

func nearest_hex(world_pos: Vector2) -> Vector2i:
	if state == null:
		return Vector2i(-1, -1)
	var r_est := int(round((world_pos.y - PAD - R) / ROW_H))
	var best := Vector2i(-1, -1)
	var best_d := 1.0e9
	for r in range(r_est - 1, r_est + 2):
		if r < 0 or r >= rows:
			continue
		var x_est := int(round((world_pos.x - PAD - HEX_W * (0.5 + 0.5 * float(r & 1))) / HEX_W))
		for c in range(x_est - 1, x_est + 2):
			if c < 0 or c >= cols:
				continue
			var p := Vector2i(c, r)
			var cc := hex_center(p)
			var d := cc.distance_squared_to(world_pos)
			if d < best_d:
				best_d = d
				best = p
	if best.x < 0:
		return Vector2i(-1, -1)
	if best_d > (R * 1.06) * (R * 1.06):
		return Vector2i(-1, -1)
	return best

# ---------------------------------------------------------------------------
# 动态层交互接口
# ---------------------------------------------------------------------------

func set_interaction(data: Dictionary) -> void:
	if dynamic_layer != null:
		dynamic_layer.interaction = data
		dynamic_layer.queue_redraw()

func add_floating_text(world_pos: Vector2, text: String, color: Color = Color.WHITE, font_size: int = 24, life: float = 0.95, rise: float = 46.0) -> void:
	if dynamic_layer != null:
		dynamic_layer.effects.append({"kind": "text", "pos": world_pos, "text": text, "color": color, "life": life, "max_life": life, "size": font_size, "rise": rise})

func add_beam(from: Vector2, to: Vector2, color: Color, width: float = 4.0, life: float = 0.26) -> void:
	if dynamic_layer != null:
		dynamic_layer.effects.append({"kind": "beam", "pos": from, "pos2": to, "color": color, "life": life, "max_life": life, "width": width})

func add_burst(pos: Vector2, color: Color, radius: float = 34.0, life: float = 0.45) -> void:
	if dynamic_layer != null:
		dynamic_layer.effects.append({"kind": "burst", "pos": pos, "color": color, "radius": radius, "life": life, "max_life": life})

func add_ring(pos: Vector2, color: Color, radius: float = 42.0, life: float = 0.65) -> void:
	if dynamic_layer != null:
		dynamic_layer.effects.append({"kind": "ring", "pos": pos, "color": color, "radius": radius, "life": life, "max_life": life})

func add_slash(pos: Vector2, color: Color, life: float = 0.3, angle: float = -0.6) -> void:
	if dynamic_layer != null:
		dynamic_layer.effects.append({"kind": "slash", "pos": pos, "color": color, "life": life, "max_life": life, "angle": angle})

func add_lightning(from: Vector2, to: Vector2, color: Color, life: float = 0.32) -> void:
	if dynamic_layer != null:
		dynamic_layer.effects.append({"kind": "lightning", "pos": from, "pos2": to, "color": color, "life": life, "max_life": life, "seed": int(from.x + to.y)})

func animate_move(unit_id: int, path: Array, duration: float = 0.26) -> void:
	if dynamic_layer == null or path.size() < 2:
		return
	# 状态里的位置和视野已经在移动开始时更新；先强制刷新一次迷雾与资源缓存，
	# 让画面立刻跟随单位移动，而不是等整个动画结束后才重画。
	refresh_static_overlay(true)
	var d := dynamic_layer
	var tw := create_tween()
	tw.tween_method(func(t: float): _move_tween_step(unit_id, path, t), 0.0, 1.0, duration)
	await tw.finished
	d.overrides.erase(unit_id)
	d.queue_redraw()
	refresh_static_overlay(true)

func _move_tween_step(unit_id: int, path: Array, t: float) -> void:
	if dynamic_layer == null:
		return
	var segs := path.size() - 1
	var f: float = clampf(t, 0.0, 1.0) * float(segs)
	var i := min(segs - 1, int(floor(f)))
	var frac := f - float(i)
	var a := hex_center(path[i])
	var b := hex_center(path[i + 1])
	dynamic_layer.overrides[unit_id] = a.lerp(b, frac)
	dynamic_layer.queue_redraw()

func clear_overrides() -> void:
	if dynamic_layer != null:
		dynamic_layer.overrides.clear()

# ---------------------------------------------------------------------------
# 静态地形层
# ---------------------------------------------------------------------------

class WorldBaseLayer extends Node2D:
	var world

	func _draw() -> void:
		if world == null:
			return
		var ws: Vector2 = world.world_size
		# 地图纹理之外的廉价底色，只提供 3 个矩形，避免额外的每帧绘制开销。
		draw_rect(Rect2(Vector2(-2000, -2000), ws + Vector2(4000, 4000)), Color("#1d312b"))
		draw_rect(Rect2(-36, -36, ws.x + 72, ws.y + 72), Color("#2b473d"))
		draw_rect(Rect2(-14, -14, ws.x + 28, ws.y + 28), Color(0.13, 0.22, 0.18, 0.95))

class TerrainLayer extends Node2D:
	var world
	var state: BattleState

	func _draw() -> void:
		if state == null:
			return
		# 地图外围的深色画布与柔光
		var ws: Vector2 = world.world_size
		draw_rect(Rect2(Vector2(-2000, -2000), ws + Vector2(4000, 4000)), Color("#1d312b"))
		draw_rect(Rect2(-36, -36, ws.x + 72, ws.y + 72), Color("#2b473d"))
		draw_rect(Rect2(-14, -14, ws.x + 28, ws.y + 28), Color(0.13, 0.22, 0.18, 0.95))
		var biome := state.biome
		# 一整块连续的地面底色；地形色块与细节再分两遍叠加。
		WarArt.draw_terrain_ground(self, biome, ws)
		for r in range(state.rows):
			for c in range(state.cols):
				var center_p: Vector2 = world.hex_center(Vector2i(c, r))
				var patch_rng := RandomNumberGenerator.new()
				patch_rng.seed = r * 593 + c * 227 + state.mission_index * 17 + 3
				var terr_p := state.terrain_at(Vector2i(c, r))
				WarArt.draw_terrain_patch(self, center_p, terr_p, biome, patch_rng)
		for r in range(state.rows):
			for c in range(state.cols):
				var center: Vector2 = world.hex_center(Vector2i(c, r))
				var tile_rng := RandomNumberGenerator.new()
				tile_rng.seed = r * 977 + c * 131 + state.mission_index * 11 + 5
				var terr := state.terrain_at(Vector2i(c, r))
				WarArt.draw_terrain_tile(self, center, terr, biome, tile_rng, c, r)
		if biome == "ruins":
			for lm in state.map_def.get("landmarks", []):
				var lpos: Vector2i = lm.pos
				WarArt.draw_landmark_label(self, world.hex_center(lpos), str(lm.get("name", "")), str(lm.get("kind", "")))
		# 把地形笔触溢出到地图外的部分裁掉，保持地图边界干净。
		var mask_col := Color("#1d312b")
		draw_rect(Rect2(-2000.0, -2000.0, ws.x + 4000.0, 2000.0 + 12.0), mask_col)
		draw_rect(Rect2(-2000.0, ws.y + 12.0, ws.x + 4000.0, 2000.0), mask_col)
		draw_rect(Rect2(-2000.0, -12.0, 2000.0 + 12.0, ws.y + 24.0), mask_col)
		draw_rect(Rect2(ws.x + 12.0, -12.0, 2000.0, ws.y + 24.0), mask_col)
		draw_rect(Rect2(0.0, 0.0, ws.x, ws.y), Color(0.20, 0.32, 0.26, 0.95), false, 8.0)

# ---------------------------------------------------------------------------
# 动态层
# ---------------------------------------------------------------------------

class StaticOverlayLayer extends Node2D:
	# 缓存层：资源点。只有资源点归属变化时才重新绘制。
	var world
	var state: BattleState

	func _draw() -> void:
		if state == null:
			return
		for nd in state.nodes:
			WarArt.draw_resource_node(self, world.hex_center(nd.pos), str(nd.kind), int(nd.owner), state.player_faction, false, 0.0)

class FogLayer extends Node2D:
	# 单独烘焙的战争迷雾；显示时会经过模糊着色器，让边界像雾而不是六边形贴片。
	var world
	var state: BattleState

	func _fog_blob(center: Vector2, col: Color, rng: RandomNumberGenerator, rx: float = 62.0, ry: float = 60.0) -> void:
		var c := center + Vector2(rng.randf_range(-3.0, 3.0), rng.randf_range(-3.0, 3.0))
		var base_pts: Array = Art.ellipse_poly(c, rx, ry, rng.randf_range(-0.28, 0.28), 20)
		var pts := PackedVector2Array()
		for bp in base_pts:
			var dir: Vector2 = (bp as Vector2) - c
			pts.append(c + dir * rng.randf_range(0.90, 1.04))
		Art.poly(self, pts, col)

	func _draw() -> void:
		if state == null:
			return
		var rng := RandomNumberGenerator.new()
		rng.seed = 7703
		var fog_unexplored := Color(0.055, 0.085, 0.10, 0.95)
		# 已探索的区域永远不再被迷雾遮住；只有从未探索过的格子才继续覆盖浓雾。
		# 雾团采用不规则椭圆并相互重叠，再配合模糊着色器，边界不会露出六边形格线。
		for r in range(state.rows):
			for c in range(state.cols):
				if bool(state.visible[r][c]) or bool(state.explored[r][c]):
					continue
				_fog_blob(world.hex_center(Vector2i(c, r)), fog_unexplored, rng, 63.0, 61.0)
		for r in range(state.rows):
			for c in range(state.cols):
				if bool(state.explored[r][c]):
					continue
				var h := (r * 73 + c * 41) % 17
				if h == 0:
					Art.circle(self, world.hex_center(Vector2i(c, r)) + Vector2(18, -12), 1.3, Color(0.78, 0.92, 0.92, 0.10))

class DynamicLayer extends Node2D:
	var world
	var state: BattleState
	var interaction: Dictionary = {}
	var overrides: Dictionary = {}
	var effects: Array = []
	var time := 0.0
	var idle_accum := 0.0
	var _sorted_time := 0.0

	func _process(delta: float) -> void:
		time += delta
		if not effects.is_empty():
			for i in range(effects.size() - 1, -1, -1):
				effects[i].life = float(effects[i].life) - delta
				if float(effects[i].life) <= 0.0:
					effects.remove_at(i)
		# 待机时以约 30fps 更新环境动画，节省大量 CPU 矢量录制时间；
		# 移动与技能特效期间仍保持 60fps。
		if not effects.is_empty() or not overrides.is_empty():
			idle_accum = 0.0
			queue_redraw()
			return
		idle_accum += delta
		if idle_accum >= 0.033:
			idle_accum = min(idle_accum - 0.033, 0.033)
			queue_redraw()

	func _draw() -> void:
		if state == null:
			return
		var hover: Vector2i = interaction.get("hover", Vector2i(-1, -1))
		# 资源点与战争迷雾已经烘焙在上方的静态缓存层中，这里只绘制需要每帧变化的元素。
		# 1. 高亮与范围预览
		_draw_highlights()
		# 2. 单位与建筑
		_draw_entities()
		# 3. 目标标记
		_draw_markers()
		# 4. 特效
		_draw_effects()
		# 5. 鼠标悬停格
		if hover.x >= 0:
			var hk := str(interaction.get("hover_kind", "none"))
			var hc: Color = Color(1, 1, 1, 0.35)
			match hk:
				"enemy", "target", "build_invalid":
					hc = Ui.C_RED
				"ally":
					hc = Ui.C_GREEN
				"tile", "tile_target":
					hc = Ui.C_GOLD_BRIGHT
				"build_valid":
					hc = Ui.C_GREEN
				"reachable":
					hc = Ui.C_TEAL
				"inspect":
					hc = Color(1, 1, 1, 0.35)
				_:
					hc = Color(1, 1, 1, 0.25)
			# 普通查看（未选中单位/没有进入技能或建筑模式）不显示六边形格框。
			if hk in ["enemy", "target", "ally", "build_valid", "build_invalid", "tile", "tile_target", "reachable", "tile"]:
				var lw := 2.4 if hk in ["enemy", "target", "ally", "build_valid", "build_invalid", "tile", "tile_target"] else 1.6
				Art.draw_hex_outline(self, world.hex_center(hover), 56.0, Color(hc, 0.9), lw)
				if hk in ["enemy", "target", "ally", "tile", "tile_target"]:
					var hc_hover: Vector2 = world.hex_center(hover)
					Art.poly(self, Art.hex_points(hc_hover, 55.5), Color(hc.r, hc.g, hc.b, 0.16))
					Art.draw_hex_outline(self, hc_hover, 55.5, Color(hc.r, hc.g, hc.b, 0.88), 2.0)

	func _draw_fog() -> void:
		var fog_unexplored := Color(0.055, 0.085, 0.10, 0.93)
		var fog_explored := Color(0.07, 0.11, 0.11, 0.32)
		for r in range(state.rows):
			for c in range(state.cols):
				if bool(state.visible[r][c]):
					continue
				var center: Vector2 = world.hex_center(Vector2i(c, r))
				var col := fog_explored if bool(state.explored[r][c]) else fog_unexplored
				Art.poly(self, Art.hex_points(center, 59.2), col)
				if not bool(state.explored[r][c]):
					# 未探索区域偶尔有淡淡的星点
					var h := (r * 73 + c * 41) % 17
					if h == 0:
						Art.circle(self, center + Vector2(18, -12), 1.3, Color(0.78, 0.92, 0.92, 0.14))
		# 迷雾中的细线，让已探索区域有边界感
		for r in range(state.rows):
			for c in range(state.cols):
				if bool(state.visible[r][c]):
					continue
				var center: Vector2 = world.hex_center(Vector2i(c, r))
				if bool(state.explored[r][c]):
					Art.draw_hex_outline(self, center, 58.0, Color(0.55, 0.72, 0.64, 0.13), 1.0)

	func _draw_highlights() -> void:
		var pulse := 0.5 + 0.5 * sin(time * 3.2)
		var view_rect: Rect2 = world.get_view_world_rect().grow(80.0)
		var reach: Array = interaction.get("reachable", [])
		for p in reach:
			var hc_reach: Vector2 = world.hex_center(p)
			if not view_rect.has_point(hc_reach):
				continue
			Art.poly(self, Art.hex_points(hc_reach, 55.5), Color(0.62, 0.73, 0.62, 0.14 + pulse * 0.025))
			Art.draw_hex_outline(self, hc_reach, 55.5, Color(0.80, 0.86, 0.72, 0.58 + pulse * 0.10), 1.6)
		var target_color := str(interaction.get("target_color", "red"))
		var tc := Ui.C_RED
		if target_color == "gold":
			tc = Ui.C_GOLD_BRIGHT
		elif target_color == "green":
			tc = Ui.C_GREEN
		for p in interaction.get("targets", []):
			var hc_t: Vector2 = world.hex_center(p)
			if not view_rect.has_point(hc_t):
				continue
			Art.poly(self, Art.hex_points(hc_t, 55.5), Color(tc.r, tc.g, tc.b, 0.19 + pulse * 0.03))
			Art.draw_hex_outline(self, hc_t, 55.5, Color(tc.r, tc.g, tc.b, 0.82), 1.8)
		for p in interaction.get("build_tiles", []):
			var hc_b: Vector2 = world.hex_center(p)
			if not view_rect.has_point(hc_b):
				continue
			Art.poly(self, Art.hex_points(hc_b, 55.5), Color(0.58, 0.65, 0.46, 0.16 + pulse * 0.025))
			Art.draw_hex_outline(self, hc_b, 55.5, Color(0.72, 0.78, 0.58, 0.74), 1.6)
		# 范围预览
		var aoe: Array = interaction.get("aoe_tiles", [])
		for p in aoe:
			var hc_a: Vector2 = world.hex_center(p)
			if not view_rect.has_point(hc_a):
				continue
			Art.poly(self, Art.hex_points(hc_a, 56.0), Color(0.64, 0.34, 0.28, 0.24))
			Art.draw_hex_outline(self, hc_a, 56.0, Color(0.82, 0.52, 0.43, 0.84), 2.0)
		if interaction.has("aoe_center"):
			var ac: Vector2i = interaction.aoe_center
			if ac.x >= 0 and view_rect.has_point(world.hex_center(ac)):
				Art.draw_hex_outline(self, world.hex_center(ac), 56.0, Color(0.82, 0.74, 0.58, 0.78), 1.8)
		# 路径预览
		var path: Array = interaction.get("path", [])
		if path.size() >= 2:
			for i in range(path.size() - 1):
				var a: Vector2 = world.hex_center(path[i])
				var b: Vector2 = world.hex_center(path[i + 1])
				Art.line(self, a, b, Color(0.75, 0.74, 0.62, 0.55), 2.4)
			for i in range(1, path.size()):
				var pc: Vector2 = world.hex_center(path[i])
				Art.circle(self, pc, 3.6, Color(0.04, 0.05, 0.04, 0.8))
				Art.circle(self, pc, 2.6, Color(0.74, 0.68, 0.53, 0.85))
			var end_c: Vector2 = world.hex_center(path[path.size() - 1])
			Art.ring(self, end_c, 13.0 + pulse * 1.5, Color(0.76, 0.68, 0.52, 0.55), 1.6)
		# 技能范围边界线（不填充的射程提示可省略）

	func _soft_hex(p: Vector2i, color: Color, fill_alpha: float, line_alpha: float, width: float) -> void:
		var c: Vector2 = world.hex_center(p)
		Art.poly(self, Art.hex_points(c, 55.5), Color(color.r, color.g, color.b, fill_alpha))
		Art.draw_hex_outline(self, c, 55.5, Color(color.r, color.g, color.b, line_alpha), width)

	func _draw_entities() -> void:
		var list: Array = []
		var selected_unit := int(interaction.get("selected_unit", 0))
		var selected_structure := int(interaction.get("selected_structure", 0))
		var hover_kind := str(interaction.get("hover_entity_kind", ""))
		var hover_id := int(interaction.get("hover_entity_id", 0))
		# 画面外的单位不需要提交矢量绘制指令。
		var view_rect: Rect2 = world.get_view_world_rect().grow(160.0)
		for st in state.structures.values():
			if int(st.faction) != state.player_faction and not state.is_visible(st.pos):
				continue
			var center: Vector2 = world.hex_center(st.pos)
			if not view_rect.has_point(center):
				continue
			list.append({"kind": "structure", "id": int(st.id), "pos": st.pos, "x": center.x, "y": center.y, "center": center})
		for u in state.units.values():
			if int(u.faction) != state.player_faction and not state.is_visible(u.pos):
				continue
			var center2: Vector2 = world.hex_center(u.pos)
			if overrides.has(int(u.id)):
				center2 = overrides[int(u.id)]
			if not view_rect.has_point(center2):
				continue
			list.append({"kind": "unit", "id": int(u.id), "pos": u.pos, "x": center2.x, "y": center2.y + 0.1, "center": center2})
		list.sort_custom(func(a, b):
			if abs(float(a.y) - float(b.y)) < 0.01:
				return float(a.x) < float(b.x)
			return float(a.y) < float(b.y)
		)
		for item in list:
			var kind := str(item.kind)
			var eid := int(item.id)
			var hov := hover_kind == kind and hover_id == eid
			if kind == "unit":
				var u: Dictionary = state.units[eid]
				WarArt.draw_unit(self, item.center, u, state.player_faction, selected_unit == eid, hov, time, 1.2, true, state.unit_is_stealthed(u))
			else:
				var st: Dictionary = state.structures[eid]
				WarArt.draw_structure(self, item.center, st, state.player_faction, selected_structure == eid, hov, time, 1.08, true)

	func _draw_markers() -> void:
		var view_rect: Rect2 = world.get_view_world_rect().grow(120.0)
		var objective := str(state.mission.objective)
		# 第二章：全部资源点为目标
		for nd in state.nodes:
			if bool(nd.objective):
				var owner_col := Color("#b9bbb0")
				if int(nd.owner) == state.player_faction:
					owner_col = Ui.C_TEAL
				elif int(nd.owner) != 0:
					owner_col = Ui.C_RED
				var mc: Vector2 = world.hex_center(nd.pos)
				if view_rect.has_point(mc):
					Art.draw_objective_marker(self, mc, owner_col, time, true)
		# 敌方核心与统帅
		if state.structures.has(state.enemy_core_id):
			var core: Dictionary = state.structures[state.enemy_core_id]
			var cc: Vector2 = world.hex_center(core.pos)
			if view_rect.has_point(cc):
				WarArt.draw_objective_marker(self, cc, Ui.C_RED, time, true)
		if state.boss_id > 0 and state.units.has(state.boss_id):
			var boss: Dictionary = state.units[state.boss_id]
			var c: Vector2 = world.hex_center(boss.pos)
			if not view_rect.has_point(c):
				return
			WarArt.draw_objective_marker(self, c, Color("#b6a27a"), time + 0.7, true, Color(0.82, 0.75, 0.6))
			var f := Ui.font("semibold")
			var label := "敌方统帅"
			var tw := f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
			Art.rrect(self, c + Vector2(0, -79), tw + 16.0, 21.0, 2.0, Color(0.04, 0.05, 0.04, 0.82), Color(0.6, 0.52, 0.38, 0.55), 1.0)
			draw_string(f, c + Vector2(-tw * 0.5, -64.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#d5c4a2"))

	func _draw_effects() -> void:
		for e in effects:
			var kind := str(e.kind)
			var life: float = max(0.001, float(e.life))
			var max_life: float = max(0.001, float(e.max_life))
			var t: float = 1.0 - clampf(life / max_life, 0.0, 1.0)
			var col: Color = e.color
			match kind:
				"beam":
					var a: Vector2 = e.pos
					var b: Vector2 = e.pos2
					var alpha: float = (1.0 - t) * 0.9
					Art.line(self, a, b, Color(col, alpha * 0.25), float(e.width) * 2.6)
					Art.line(self, a, b, Color(col.lightened(0.35), alpha), float(e.width))
					Art.circle(self, a.lerp(b, t), 5.5, Color(col.lightened(0.5), alpha))
				"burst":
					var r: float = float(e.radius) * (0.35 + t * 0.85)
					Art.circle(self, e.pos, r, Color(col, (1.0 - t) * 0.18))
					Art.ring(self, e.pos, r, Color(col.lightened(0.2), (1.0 - t) * 0.85), 3.0)
					for i in 10:
						var ang := TAU * float(i) / 10.0 + float(i) * 0.4
						var p0: Vector2 = e.pos + Vector2(cos(ang), sin(ang)) * r * 0.55
						var p1: Vector2 = e.pos + Vector2(cos(ang), sin(ang)) * r * 1.25
						Art.line(self, p0, p1, Color(col.lightened(0.25), (1.0 - t) * 0.65), 2.0)
				"ring":
					var rr: float = float(e.radius) * (0.5 + t * 0.75)
					Art.ring(self, e.pos, rr, Color(col, (1.0 - t) * 0.9), 3.2)
					Art.ring(self, e.pos, rr * 0.72, Color(col.lightened(0.3), (1.0 - t) * 0.45), 1.6)
				"slash":
					var c: Vector2 = e.pos
					var ang: float = float(e.angle)
					var alpha2: float = (1.0 - t) * 0.95
					Art.arc(self, c + Vector2(-10, -4), 30.0, ang, ang + 2.2, Color(col, alpha2), 4.5)
					Art.arc(self, c + Vector2(-4, 2), 26.0, ang + 0.8, ang + 2.7, Color(col.lightened(0.4), alpha2 * 0.8), 2.4)
					Art.arc(self, c, 36.0, ang + 0.3, ang + 1.5, Color(1, 1, 1, alpha2 * 0.45), 1.8)
				"lightning":
					var a2: Vector2 = e.pos
					var b2: Vector2 = e.pos2
					var rng := RandomNumberGenerator.new()
					rng.seed = int(e.get("seed", 1)) + int(t * 10.0)
					var pts: Array = [a2]
					for i in range(1, 6):
						var f := float(i) / 6.0
						var base := a2.lerp(b2, f)
						var perp := (b2 - a2).orthogonal().normalized()
						pts.append(base + perp * rng.randf_range(-16.0, 16.0))
					pts.append(b2)
					Art.polyline(self, pts, Color(col, (1.0 - t) * 0.35), 6.0)
					Art.polyline(self, pts, Color(col.lightened(0.5), (1.0 - t) * 0.95), 2.2)
				"text":
					var y_off := float(e.rise) * t
					var alpha3: float = 1.0 if t < 0.55 else (1.0 - (t - 0.55) / 0.45)
					var fsize := int(e.size)
					var f := Ui.font("bold")
					var txt := str(e.text)
					var w := 260.0
					var pos: Vector2 = e.pos + Vector2(0, -18.0 - y_off)
					draw_string(f, pos + Vector2(-w * 0.5 + 1.5, fsize * 0.35 + 1.5), txt, HORIZONTAL_ALIGNMENT_CENTER, w, fsize, Color(0, 0, 0, alpha3 * 0.8))
					draw_string(f, pos + Vector2(-w * 0.5, fsize * 0.35), txt, HORIZONTAL_ALIGNMENT_CENTER, w, fsize, Color(col, alpha3))
		# 战斗结束时的暗角

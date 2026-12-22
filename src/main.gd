extends Control
## 游戏主控：场景切换、存档、战役进度、弹窗与全局帮助。

const SAVE_PATH := "user://savegame.json"
const SAVE_VERSION := 1

var save_data: Dictionary = {}
var world_holder: Node2D
var ui_layer: CanvasLayer
var screen_root: Control
var modal_layer: CanvasLayer
var modal_root: Control
var modal_stack: Array = []
var current_screen: Control
var grain_layer: CanvasLayer
var grain_rect: TextureRect
var qa_mode := ""
var qa_ready := false
var active_save_path := SAVE_PATH

func _ready() -> void:
	theme = Ui.build_theme()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var win := get_window()
	if win != null:
		win.min_size = Vector2i(1280, 760)
		win.title = "铁潮与星辉 · 奥斯塔特 2107"
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		qa_mode = str(args[0]).trim_prefix("--qa=")
		active_save_path = "user://qa_save.json"
		var qa_path := ProjectSettings.globalize_path(active_save_path)
		if FileAccess.file_exists(active_save_path):
			DirAccess.remove_absolute(qa_path)
	_load_save()
	world_holder = Node2D.new()
	world_holder.name = "WorldHolder"
	add_child(world_holder)
	ui_layer = CanvasLayer.new()
	ui_layer.name = "UILayer"
	ui_layer.layer = 1
	add_child(ui_layer)
	screen_root = Control.new()
	screen_root.name = "ScreenRoot"
	screen_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(screen_root)
	screen_root.position = Vector2.ZERO
	screen_root.size = get_viewport_rect().size
	modal_layer = CanvasLayer.new()
	modal_layer.name = "ModalLayer"
	modal_layer.layer = 30
	add_child(modal_layer)
	modal_root = Control.new()
	modal_root.name = "ModalRoot"
	modal_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	modal_layer.add_child(modal_root)
	modal_root.position = Vector2.ZERO
	modal_root.size = get_viewport_rect().size
	# 轻微胶片颗粒/纸张纹理，叠在战场与界面上，营造手绘战争质感
	if ResourceLoader.exists("res://assets/fx/grain.png"):
		grain_layer = CanvasLayer.new()
		grain_layer.name = "GrainLayer"
		grain_layer.layer = 15
		add_child(grain_layer)
		grain_rect = TextureRect.new()
		grain_rect.texture = load("res://assets/fx/grain.png")
		grain_rect.stretch_mode = TextureRect.STRETCH_TILE
		grain_rect.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		grain_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		grain_rect.modulate = Color(1.0, 0.96, 0.86, 0.022)
		grain_layer.add_child(grain_rect)
		grain_rect.position = Vector2.ZERO
		grain_rect.size = get_viewport_rect().size
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	Sound.enabled = bool(save_data.get("sound", true))
	show_title()
	if qa_mode != "":
		print("QA_MODE ", qa_mode, " user_args=", OS.get_cmdline_user_args())
		call_deferred("_qa_start")
	queue_redraw()

func _on_viewport_size_changed() -> void:
	var vs := get_viewport_rect().size
	if screen_root != null:
		screen_root.position = Vector2.ZERO
		screen_root.size = vs
	if modal_root != null:
		modal_root.position = Vector2.ZERO
		modal_root.size = vs
	if grain_rect != null:
		grain_rect.position = Vector2.ZERO
		grain_rect.size = vs

# ---------------------------------------------------------------------------
# 存档与进度
# ---------------------------------------------------------------------------

func _default_campaign() -> Dictionary:
	return {"mission": 0, "honors": 0, "upgrades": []}

func _default_save() -> Dictionary:
	return {
		"version": SAVE_VERSION, "last_faction": "", "sound": true,
		"campaigns": {"human": _default_campaign(), "elf": _default_campaign()}
	}

func _load_save() -> void:
	save_data = _default_save()
	if not FileAccess.file_exists(active_save_path):
		return
	var f := FileAccess.open(active_save_path, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		return
	var d: Dictionary = parsed
	save_data.last_faction = str(d.get("last_faction", ""))
	save_data.sound = bool(d.get("sound", true))
	var camps = d.get("campaigns", {})
	if camps is Dictionary:
		for key in ["human", "elf"]:
			if camps.has(key) and camps[key] is Dictionary:
				var src: Dictionary = camps[key]
				var dst := _default_campaign()
				dst.mission = clampi(int(src.get("mission", 0)), 0, 1)
				dst.honors = max(0, int(src.get("honors", 0)))
				var ups = src.get("upgrades", [])
				if ups is Array:
					for u in ups:
						dst.upgrades.append(str(u))
				save_data.campaigns[key] = dst
	if save_data.last_faction != "human" and save_data.last_faction != "elf":
		save_data.last_faction = ""

func save_game() -> void:
	var f := FileAccess.open(active_save_path, FileAccess.WRITE)
	if f == null:
		push_warning("无法写入存档：" + str(FileAccess.get_open_error()))
		return
	f.store_string(JSON.stringify(save_data, "\t"))
	f.close()

func faction_key(faction: int) -> String:
	return "human" if faction == GameData.HUMAN else "elf"

func faction_from_key(key: String) -> int:
	return GameData.HUMAN if key == "human" else GameData.ELF

func get_progress(faction: int) -> Dictionary:
	var key := faction_key(faction)
	if not save_data.campaigns.has(key):
		save_data.campaigns[key] = _default_campaign()
	return save_data.campaigns[key]

func progress_started(prog: Dictionary) -> bool:
	return int(prog.mission) > 0 or int(prog.honors) > 0 or not prog.upgrades.is_empty()

func has_continue() -> bool:
	return str(save_data.last_faction) != ""

func get_last_progress() -> Dictionary:
	if not has_continue():
		return {}
	return get_progress(faction_from_key(str(save_data.last_faction)))

func complete_mission(faction: int, mission_idx: int, first_clear: bool) -> Dictionary:
	var prog := get_progress(faction)
	var newly := int(prog.mission) <= mission_idx
	prog.mission = max(int(prog.mission), mission_idx + 1)
	save_data.last_faction = faction_key(faction)
	save_game()
	return {"reward": 0, "unlocked": false, "newly_completed": newly}

func purchase_upgrade(faction: int, upgrade_id: String) -> bool:
	var prog := get_progress(faction)
	if upgrade_id in prog.upgrades:
		return false
	var up := GameData.upgrade_by_id(upgrade_id)
	if up.is_empty():
		return false
	if int(prog.honors) < int(up.cost):
		return false
	prog.honors = int(prog.honors) - int(up.cost)
	prog.upgrades.append(upgrade_id)
	save_game()
	return true

func reset_campaign(faction: int) -> void:
	save_data.campaigns[faction_key(faction)] = _default_campaign()
	save_data.last_faction = faction_key(faction)
	save_game()

# ---------------------------------------------------------------------------
# 场景切换
# ---------------------------------------------------------------------------

func _clear_world() -> void:
	for ch in world_holder.get_children():
		world_holder.remove_child(ch)
		ch.queue_free()

func _prepare_screen() -> void:
	close_all_modals()
	if is_instance_valid(current_screen):
		screen_root.remove_child(current_screen)
		current_screen.queue_free()
	current_screen = null
	_clear_world()

func _set_screen(screen: Control) -> void:
	_prepare_screen()
	current_screen = screen
	screen_root.add_child(screen)

func show_title() -> void:
	var s := TitleScreen.new()
	s.main = self
	_set_screen(s)

func show_faction_select() -> void:
	var s := FactionSelectScreen.new()
	s.main = self
	_set_screen(s)

func show_campaign(_faction: int = GameData.HUMAN) -> void:
	save_data.last_faction = "human"
	save_game()
	var s := CampaignScreen.new()
	s.main = self
	s.faction = GameData.HUMAN
	_set_screen(s)

func start_battle(faction: int, mission_idx: int) -> void:
	# 当前版本只有一场战役、一张地图，且玩家固定为人类远征军。
	var use_faction := GameData.HUMAN
	var prog := get_progress(use_faction)
	var first_clear := int(prog.mission) == 0
	var s := BattleScreen.new()
	s.main = self
	s.player_faction = use_faction
	s.mission_index = 0
	s.first_clear = first_clear
	s.player_upgrades = []
	_set_screen(s)

func continue_campaign() -> void:
	if not has_continue():
		show_title()
		return
	show_campaign(faction_from_key(str(save_data.last_faction)))

func request_new_campaign(faction: int) -> void:
	var prog := get_progress(faction)
	if progress_started(prog):
		var content := _build_reset_confirm(faction, prog)
		show_modal(content, true)
	else:
		_start_new_campaign(faction)

func _start_new_campaign(faction: int) -> void:
	reset_campaign(faction)
	show_campaign(faction)

func _build_reset_confirm(faction: int, prog: Dictionary) -> Control:
	var panel := Ui.panel(Color("#182b25"), Color(Ui.C_GOLD_DIM), 14, 28, 24, 1, 10)
	panel.custom_minimum_size = Vector2(560, 0)
	var v := Ui.vbox(14)
	panel.add_child(v)
	v.add_child(Ui.title_label("重新开始战役？", 34, Ui.C_GOLD_BRIGHT))
	var prog_text := "战役进度：第 %d 章 / 3 · 战功 %d" % [int(prog.mission), int(prog.honors)]
	if int(prog.mission) >= 3:
		prog_text = "战役进度：已通关 · 战功 %d" % int(prog.honors)
	v.add_child(Ui.label(prog_text, 16, Ui.C_GOLD, "semibold"))
	var info := Ui.label("重新开始将清空%s的战役进度、战功与已购军械库升级，且无法撤销。是否继续？" % GameData.faction_name(faction), 16, Ui.C_TEXT)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size.x = 500
	v.add_child(info)
	v.add_child(Ui.hsep())
	var row := Ui.hbox(10)
	row.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(row)
	var cancel := Ui.button("取消", "secondary", 15, Vector2(104, 44))
	cancel.pressed.connect(func(): close_modal())
	row.add_child(cancel)
	var cont := Ui.button("继续现有战役", "secondary", 15, Vector2(158, 44))
	cont.pressed.connect(func():
		close_all_modals()
		show_campaign(faction)
	)
	row.add_child(cont)
	var restart := Ui.button("重新开始", "danger", 15, Vector2(132, 44))
	restart.pressed.connect(func():
		close_all_modals()
		_start_new_campaign(faction)
	)
	row.add_child(restart)
	return panel

# ---------------------------------------------------------------------------
# 弹窗
# ---------------------------------------------------------------------------

func show_modal(content: Control, dismissible: bool = false, on_close: Callable = Callable(), dim_alpha: float = 0.42) -> void:
	var overlay := Control.new()
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	modal_root.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0.025, 0.055, 0.06, dim_alpha)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_child(content)
	modal_stack.append({"overlay": overlay, "dismissible": dismissible, "on_close": on_close})
	Ui.fade_in(overlay, 0.16)

func close_modal() -> void:
	if modal_stack.is_empty():
		return
	var top: Dictionary = modal_stack.pop_back()
	var overlay: Control = top.overlay
	if is_instance_valid(overlay):
		modal_root.remove_child(overlay)
		overlay.queue_free()
	var cb: Callable = top.on_close
	if cb.is_valid():
		cb.call_deferred()

func close_all_modals() -> void:
	while not modal_stack.is_empty():
		var top: Dictionary = modal_stack.pop_back()
		var overlay: Control = top.overlay
		if is_instance_valid(overlay):
			modal_root.remove_child(overlay)
			overlay.queue_free()

func is_modal_open() -> bool:
	return not modal_stack.is_empty()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if not modal_stack.is_empty():
			var top: Dictionary = modal_stack.back()
			if bool(top.dismissible):
				close_modal()
			get_viewport().set_input_as_handled()

# ---------------------------------------------------------------------------
# 自动化验收模式（开发用）：godot --path . -- --qa=title|faction|campaign|battle
# ---------------------------------------------------------------------------

func _qa_save_shot(shot_name: String) -> void:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var dir := ProjectSettings.globalize_path("res://qa")
	DirAccess.make_dir_recursive_absolute(dir)
	var path := dir.path_join(shot_name + ".png")
	var err := img.save_png(path)
	print("QA_SHOT ", shot_name, " -> ", path, " err=", err, " size=", img.get_size())

func _qa_wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout

func _qa_start() -> void:
	await _qa_wait(0.45)
	var mode := qa_mode
	if mode == "title":
		await _qa_save_shot("01_title")
	elif mode == "campaign":
		save_data.campaigns.human = {"mission": 0, "honors": 0, "upgrades": []}
		save_data.last_faction = "human"
		show_campaign(GameData.HUMAN)
		await _qa_wait(0.45)
		await _qa_save_shot("03_campaign_human")
	elif mode == "campaign_done":
		save_data.campaigns.human = {"mission": 1, "honors": 0, "upgrades": []}
		save_data.last_faction = "human"
		save_game()
		show_campaign(GameData.HUMAN)
		await _qa_wait(0.45)
		await _qa_save_shot("03b_campaign_done")
	elif mode == "battle":
		start_battle(GameData.HUMAN, 0)
		await _qa_wait(0.7)
		await _qa_save_shot("05_battle_briefing")
		close_all_modals()
		await _qa_wait(0.45)
		await _qa_save_shot("06_battle_human")
		var bs = current_screen
		if bs is BattleScreen:
			var arr: Array = bs.state.get_player_units()
			if arr.size() > 1:
				bs._select_unit(int(arr[1].id), false)
				await _qa_wait(0.3)
				await _qa_save_shot("07_battle_human_unit")
			if bs.has_method("_qa_show_commander"):
				bs._qa_show_commander()
				await _qa_wait(0.35)
				await _qa_save_shot("07b_battle_commander")
			if bs.has_method("_qa_radar_demo"):
				bs._qa_radar_demo()
				await _qa_wait(0.9)
				var far: Vector2i = bs.state.structures[bs.state.enemy_core_id].pos if bs.state.structures.has(bs.state.enemy_core_id) else Vector2i(16, 6)
				bs.world.focus_on_hex(far)
				await _qa_wait(0.45)
				await _qa_save_shot("07c_battle_radar_reveal")
	elif mode == "battle_artillery":
		start_battle(GameData.HUMAN, 0)
		await _qa_wait(0.6)
		close_all_modals()
		await _qa_wait(0.35)
		var ba = current_screen
		if ba is BattleScreen:
			var scout: Dictionary = {}
			for uu in ba.state.get_player_units():
				if str(uu.def_id) == "scout":
					scout = uu
			var enemy_list: Array = ba.state.get_enemy_units()
			if not scout.is_empty() and not enemy_list.is_empty():
				var e0: Dictionary = enemy_list[0]
				var spot := Vector2i(-1, -1)
				for nb in BattleState.neighbors(scout.pos):
					if ba.state.in_bounds(nb) and not ba.state.occupied(nb) and ba.state.terrain_passable(ba.state.terrain_at(nb)):
						spot = nb
						break
				if spot.x >= 0:
					e0.pos = spot
					ba.state._update_visibility()
					ba._refresh_hud()
					var abtn := _find_button_containing(ba, "炮火支援")
					if abtn != null:
						abtn.emit_signal("pressed")
						await _qa_wait(0.4)
						await _qa_save_shot("12_artillery_targeting")
						ba._on_map_click(ba.world.world_to_screen(ba.world.hex_center(spot)))
						await _qa_wait(1.0)
						await _qa_save_shot("12b_artillery_result")
						print("QA_ARTILLERY target=", spot, " enemy_alive=", ba.state.units.has(int(e0.id)), " cp=", ba.state.command_points, " cd=", ba.state.artillery_cd)
	elif mode == "mechanics":
		start_battle(GameData.HUMAN, 0)
		await _qa_wait(0.6)
		close_all_modals()
		await _qa_wait(0.35)
		var bm = current_screen
		if bm is BattleScreen:
			var eng: Dictionary = {}
			for uq in bm.state.get_player_units():
				if str(uq.def_id) == "engineer":
					eng = uq
			var node_pos := Vector2i(6, 10)
			var nd: Dictionary = bm.state.get_node_at(node_pos)
			var spot := Vector2i(-1, -1)
			for nb in BattleState.neighbors(node_pos):
				if bm.state.in_bounds(nb) and not bm.state.occupied(nb) and bm.state.terrain_passable(bm.state.terrain_at(nb)):
					spot = nb
					break
			if not eng.is_empty() and not nd.is_empty() and spot.x >= 0:
				eng.pos = spot
				bm.state._update_visibility()
				bm._select_unit(int(eng.id), true)
				await _qa_wait(0.45)
				bm._on_skill_pressed(1)
				await _qa_wait(0.35)
				bm._on_map_click(bm.world.world_to_screen(bm.world.hex_center(node_pos)))
				await _qa_wait(2.6)
				var cid := 0
				for ss in bm.state.structures.values():
					if ss.pos == node_pos and bool(ss.get("is_collector", false)):
						cid = int(ss.id)
				if cid > 0:
					bm._select_structure(cid, true)
					await _qa_wait(0.5)
					await _qa_save_shot("16_collector_built")
				bm._select_unit(int(eng.id), true)
				bm.state._award_kill_xp(eng, 3)
				bm._refresh_hud()
				await _qa_wait(0.45)
				await _qa_save_shot("16b_ace_unlocked")
				bm.world.focus_on_hex(bm.state.get_enemy_core().pos)
				await _qa_wait(0.2)
				var dbl := InputEventMouseButton.new()
				dbl.button_index = MOUSE_BUTTON_LEFT
				dbl.pressed = true
				dbl.double_click = true
				dbl.position = Vector2(80, 80)
				bm.selection_card._gui_input(dbl)
				await _qa_wait(0.3)
				var focus_delta: float = bm.world.focus.distance_to(bm.world.hex_center(eng.pos))
				print("QA_MECH collector=", cid, " node_owner=", int(nd.owner), " income=", bm.state.income_gears, "/", bm.state.income_aether, " focus_delta=", focus_delta, " voice_construction=", Sound.voice_available("construction_complete"), " voice_extractor=", Sound.voice_available("extractor_online"), " voice_scout=", Sound.voice_available("scout_move"), " voice_engineer=", Sound.voice_available("engineer_move"), " voice_grenadier=", Sound.voice_available("grenadier_attack"), " voice_select=", Sound.voice_available("scout_select"), " rank=", bm.state.unit_rank(eng))
	elif mode == "vision":
		start_battle(GameData.HUMAN, 0)
		await _qa_wait(0.6)
		close_all_modals()
		await _qa_wait(0.6)
		var bv = current_screen
		if bv is BattleScreen:
			bv._clear_selection()
			bv._refresh_hud()
			await _qa_wait(0.5)
			await _qa_save_shot("17_vision_start")
			var scout: Dictionary = {}
			for uq in bv.state.get_player_units():
				if str(uq.def_id) == "scout":
					scout = uq
			if not scout.is_empty():
				bv._select_unit(int(scout.id), true)
				await _qa_wait(0.55)
				await _qa_save_shot("17b_scout_range")
				var visible_before := 0
				for r in range(bv.state.rows):
					for c in range(bv.state.cols):
						if bool(bv.state.visible[r][c]):
							visible_before += 1
				var reach: Dictionary = bv.state.get_reachable(scout)
				var dest: Vector2i = scout.pos
				var second := Vector2i(-1, -1)
				var best_x := -999
				for p in reach.dist.keys():
					if p == scout.pos:
						continue
					if int(p.x) > best_x:
						best_x = int(p.x)
						dest = p
				for p in reach.dist.keys():
					if p != scout.pos and p != dest:
						second = p
						break
				await bv._execute_player_move(int(scout.id), dest)
				bv.world.focus_on_hex(scout.pos)
				await _qa_wait(0.65)
				var visible_after := 0
				for r in range(bv.state.rows):
					for c in range(bv.state.cols):
						if bool(bv.state.visible[r][c]):
							visible_after += 1
				var second_ok := false
				if second.x >= 0:
					second_ok = bv.state.move_unit(int(scout.id), second)
				var moved_flag := bool(scout.get("moved", false))
				await _qa_save_shot("17c_fog_after_move")
				var fog_alpha_scout := -1.0
				if bv.world.fog_viewport != null:
					var fog_img: Image = bv.world.fog_viewport.get_texture().get_image()
					if fog_img != null and fog_img.get_width() > 0:
						var scout_world: Vector2 = bv.world.hex_center(scout.pos)
						var px := clampf(scout_world.x / bv.world.world_size.x * float(fog_img.get_width()), 0.0, float(fog_img.get_width() - 1))
						var py := clampf(scout_world.y / bv.world.world_size.y * float(fog_img.get_height()), 0.0, float(fog_img.get_height() - 1))
						fog_alpha_scout = fog_img.get_pixel(int(px), int(py)).a
				print("QA_VISION vision=", int(scout.vision), " visible_before=", visible_before, " visible_after=", visible_after, " fog_alpha_at_scout=", fog_alpha_scout, " moved=", moved_flag, " second_move=", second_ok, " voices=", Sound.voice_available("scout_move"), "/", Sound.voice_available("sniper_move"), " crew=", str(scout.get("crew", "")))
	elif mode == "perf_title":
		var vt := DisplayServer.window_get_vsync_mode()
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		await _qa_wait(2.0)
		print("QA_PERF title fps=", Engine.get_frames_per_second(), " process_ms=", Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, " draw_calls=", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " primitives=", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		DisplayServer.window_set_vsync_mode(vt)
	elif mode == "perf_campaign":
		var vc := DisplayServer.window_get_vsync_mode()
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		show_campaign(GameData.HUMAN)
		await _qa_wait(2.0)
		print("QA_PERF campaign fps=", Engine.get_frames_per_second(), " process_ms=", Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, " draw_calls=", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " primitives=", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		DisplayServer.window_set_vsync_mode(vc)
	elif mode == "perf":
		var vsync_before := DisplayServer.window_get_vsync_mode()
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		start_battle(GameData.HUMAN, 0)
		await _qa_wait(0.6)
		close_all_modals()
		await _qa_wait(1.5)
		print("QA_PERF battle_idle fps=", Engine.get_frames_per_second(), " process_ms=", Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, " draw_calls=", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " primitives=", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		DisplayServer.window_set_vsync_mode(vsync_before)
	elif mode == "battle_empty":
		start_battle(GameData.HUMAN, 0)
		await _qa_wait(0.6)
		close_all_modals()
		await _qa_wait(0.35)
		var be = current_screen
		if be is BattleScreen:
			be._clear_selection()
			await _qa_wait(0.35)
			await _qa_save_shot("15_battle_empty")
	elif mode == "battle_result":
		start_battle(GameData.HUMAN, 0)
		await _qa_wait(0.6)
		close_all_modals()
		await _qa_wait(0.35)
		var br = current_screen
		if br is BattleScreen:
			br.state.phase = BattleState.PHASE_VICTORY
			br.state.result_turn = 9
			br._show_result()
			await _qa_wait(0.5)
			await _qa_save_shot("11_battle_result")
	elif mode == "gallery":
		var g := ArtGallery.new()
		_set_screen(g)
		await _qa_wait(0.45)
		await _qa_save_shot("13_art_gallery")
	elif mode == "portraits":
		var pg := PortraitGallery.new()
		_set_screen(pg)
		await _qa_wait(0.45)
		await _qa_save_shot("14_portraits")
	elif mode == "help":
		open_help()
		await _qa_wait(0.4)
		await _qa_save_shot("04_help")
	elif mode == "title_progress":
		save_data.campaigns.human = {"mission": 1, "honors": 0, "upgrades": []}
		save_data.last_faction = "human"
		save_game()
		show_title()
		await _qa_wait(0.35)
		await _qa_save_shot("01b_title_continue")
	elif mode == "smoke":
		# 点击真实界面按钮走一遍：标题 -> 战役选择 -> 进入战场 -> 关闭简报 -> 我方结束回合
		await _qa_smoke_flow()
	elif mode == "v07":
		await _qa_v07_showcase()
	await _qa_wait(0.15)
	get_tree().quit(0)

func _qa_smoke_flow() -> void:
	if current_screen is TitleScreen:
		var b := _find_button_containing(current_screen, "战役")
		if b != null:
			b.emit_signal("pressed")
			await _qa_wait(0.4)
	print("QA_SMOKE 标题之后: ", current_screen.get_script().get_global_name() if current_screen != null and current_screen.get_script() != null else "null")
	if current_screen is CampaignScreen:
		var go := _find_button_containing(current_screen, "进入战场")
		if go != null:
			go.emit_signal("pressed")
			await _qa_wait(1.0)
			await _qa_save_shot("09_smoke_battle_briefing")
			close_all_modals()
			await _qa_wait(0.4)
			await _qa_save_shot("09_smoke_battle")
			var bs = current_screen
			if bs is BattleScreen:
				bs._on_end_turn_pressed()
				# 本版放慢了移动与技能动画，敌方回合约需 15-20 秒。
				await _qa_wait(24.0)
				await _qa_save_shot("10_smoke_after_enemy_turn")

func _qa_free_tile(st: BattleState, center: Vector2i, dmin: int = 1, dmax: int = 12) -> Vector2i:
	for d in range(dmin, dmax + 1):
		for r in range(st.rows):
			for c in range(st.cols):
				var p := Vector2i(c, r)
				if BattleState.hex_distance(center, p) != d:
					continue
				if not st.in_bounds(p) or st.occupied(p) or st.node_at.has(p):
					continue
				if not st.get_entity_at(p).is_empty() or not st.terrain_passable(st.terrain_at(p)):
					continue
				return p
	return Vector2i(-1, -1)

func _qa_v07_showcase() -> void:
	# v0.7 画面检视：轨道科技中心、新兵种、浮桥与泰坦投放。
	start_battle(GameData.HUMAN, 0)
	await _qa_wait(0.6)
	close_all_modals()
	await _qa_wait(0.4)
	var bs = current_screen
	if not (bs is BattleScreen):
		return
	var st: BattleState = bs.state
	for r in range(st.rows):
		for c in range(st.cols):
			st.visible[r][c] = true
			st.explored[r][c] = true
	st.gears = 3200
	st.aether = 900
	st.pop_cap = 40
	var tc_pos := _qa_free_tile(st, Vector2i(6, 11), 1, 8)
	var ws_pos := _qa_free_tile(st, Vector2i(6, 11), 1, 8)
	var hv_pos := _qa_free_tile(st, Vector2i(6, 11), 1, 8)
	var tc_id := st._create_structure("tech_h", GameData.HUMAN, tc_pos, 1.0)
	var ws_id := st._create_structure("workshop_h", GameData.HUMAN, ws_pos, 1.0)
	var hv_id := st._create_structure("heavy_h", GameData.HUMAN, hv_pos, 1.0)
	st._update_visibility()
	for r in range(st.rows):
		for c in range(st.cols):
			st.visible[r][c] = true
			st.explored[r][c] = true
	bs.world.refresh_static_overlay(true)
	bs.world.focus_on_hex(tc_pos)
	bs._select_structure(tc_id, true)
	bs._refresh_hud()
	await _qa_wait(0.45)
	await _qa_save_shot("18_v07_tech_center")
	# 完成全部研究，展示新兵种与解锁后的兵营
	for tech_id in ["tech_drone", "tech_emp", "tech_advanced", "tech_final"]:
		st._complete_research(str(tech_id), st.structures[tc_id])
	st.consume_events()
	st.gears = 3200
	st.aether = 900
	for def_id in ["tactical_drone", "electronic_bird", "emp_trooper", "firebug", "teapot", "black_fox"]:
		var up := _qa_free_tile(st, Vector2i(8, 12), 1, 10)
		if up.x >= 0:
			st._create_unit(str(def_id), GameData.HUMAN, up, true)
	bs.world.focus_on_hex(Vector2i(6, 12))
	bs._select_structure(ws_id, true)
	bs._refresh_hud()
	await _qa_wait(0.45)
	await _qa_save_shot("19_v07_workshop_unlocked")
	# 选中黑狐展示新肖像与技能
	var fox_id := 0
	for u in st.get_player_units():
		if str(u.def_id) == "black_fox":
			fox_id = int(u.id)
			break
	if fox_id > 0:
		bs._select_unit(fox_id, true)
		bs._refresh_hud()
		await _qa_wait(0.4)
		await _qa_save_shot("19b_v07_black_fox")
	# 浮桥可视化
	st.gears = 3200
	var bridge_pos := Vector2i(-1, -1)
	var bridge_land := Vector2i(-1, -1)
	for r in range(st.rows):
		for c in range(st.cols):
			if bridge_pos.x >= 0:
				break
			if st.terrain_at(Vector2i(c, r)) != "water":
				continue
			for nb in BattleState.neighbors(Vector2i(c, r)):
				if not st.in_bounds(nb) or st.occupied(nb) or st.node_at.has(nb):
					continue
				if not st.terrain_passable(st.terrain_at(nb)):
					continue
				bridge_pos = Vector2i(c, r)
				bridge_land = nb
				break
		if bridge_pos.x >= 0:
			break
	if bridge_pos.x >= 0:
		var eng_id := st._create_unit("engineer", GameData.HUMAN, bridge_land, true)
		if eng_id > 0:
			await bs._execute_player_skill(eng_id, 2, bridge_pos)
			bs.world.focus_on_hex(bridge_pos)
			bs._refresh_hud()
			await _qa_wait(0.45)
			await _qa_save_shot("20_v07_float_bridge")
	# 最终方案瞄准与泰坦投放
	st.researched_techs.append("tech_final")
	st.gears = 3200
	st.aether = 900
	st._update_visibility()
	for r in range(st.rows):
		for c in range(st.cols):
			st.visible[r][c] = true
			st.explored[r][c] = true
	bs._on_commander_pressed("final")
	await _qa_wait(0.35)
	var targets := st.get_final_solution_targets()
	if not targets.is_empty():
		var drop: Vector2i = targets[0]
		bs.world.focus_on_hex(drop)
		bs._refresh_hud()
		await _qa_wait(0.35)
		await _qa_save_shot("21_v07_final_targeting")
		await bs._try_commander_target(drop)
		var titan_id := 0
		for u2 in st.get_player_units():
			if str(u2.def_id) == "titan":
				titan_id = int(u2.id)
				break
		if titan_id > 0:
			bs._select_unit(titan_id, true)
		bs.world.refresh_static_overlay(true)
		bs._refresh_hud()
		await _qa_wait(0.5)
		await _qa_save_shot("21b_v07_titan")
	print("QA_V07 tech=", tc_id, " workshop=", ws_id, " heavy=", hv_id, " fox=", fox_id, " bridge=", bridge_pos, " titan=", st.titan_alive())

func _find_button_by_text(root: Node, text: String) -> Button:
	for ch in root.get_children():
		if ch is Button and (ch as Button).text == text:
			return ch
		var r := _find_button_by_text(ch, text)
		if r != null:
			return r
	return null

func _find_button_containing(root: Node, text: String) -> Button:
	for ch in root.get_children():
		if ch is Button and (ch as Button).text.find(text) >= 0:
			return ch
		var r := _find_button_containing(ch, text)
		if r != null:
			return r
	return null

func open_help() -> void:
	var content := _build_help_content()
	show_modal(content, true)

func _build_help_content() -> Control:
	var panel := Ui.panel(Color("#182b25"), Color(Ui.C_GOLD_DIM), 16, 26, 22, 1, 12)
	panel.custom_minimum_size = Vector2(1000, 0)
	var v := Ui.vbox(12)
	panel.add_child(v)
	var head := Ui.hbox(12)
	v.add_child(head)
	head.add_child(Ui.title_label("指挥官手册", 36, Ui.C_GOLD_BRIGHT))
	head.add_child(Ui.spacer())
	head.add_child(Ui.label("战术辅助 AI「爱」· 作战数据库", 14, Ui.C_TEAL))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(948, 574)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(scroll)
	var rich := Ui.rich(_help_bbcode(), 16, Ui.C_TEXT)
	rich.custom_minimum_size = Vector2(920, 0)
	rich.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rich.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scroll.add_child(rich)
	var footer := Ui.hbox(12)
	v.add_child(footer)
	footer.add_child(Ui.label("提示：将鼠标悬停在地图、单位或按钮上可查看详细说明。", 13, Ui.C_DIM))
	footer.add_child(Ui.spacer())
	var close_btn := Ui.button("关闭  [Esc]", "primary", 16, Vector2(170, 44))
	close_btn.pressed.connect(func(): close_modal())
	footer.add_child(close_btn)
	return panel

func _help_bbcode() -> String:
	var gold := "#d5c4a2"
	var teal := "#9db4a8"
	var muted := "#a3a395"
	return "\n".join([
		"[color=%s][b]一、战场与回合[/b][/color]" % gold,
		"· 公元 2107 年，人类联合远征军降落在精灵世界。奥斯塔特曾是星辉议会最辉煌的城市，如今只剩坍塌的高塔与仍在运转的月辉枢纽。你扮演人类远征军，在 28×18 的废墟战场上建立前线基地、生产部队并推进到城东。地图上的旧城注记会标出推进路线：轨道登陆点 → 银叶大道 → 中央运河断桥 → 月辉外庭 → 星穹圣所 → 月辉枢纽；部队靠近时也会留下沿途的地标记录。",
		"· 战斗规则采用六边形格移动的回合制。战场画面是一整块连续手绘地图，平时不显示六边形格线；只有选中单位查看移动范围、或进入技能/建筑瞄准时，才会叠加显示对应的六边形。",
		"· 每个单位每回合拥有 [color=%s]2 点行动点[/color]：移动消耗 1 点，普通攻击消耗 1 点，技能消耗 1-2 点并有独立冷却。[b]每名单位每回合只能移动一次[/b]；但移动前或移动后仍可攻击、治疗或使用技能，不能连续移动两次。" % teal,
		"· [b]视野与战争迷雾[/b]：开局只能看见我方单位与建筑周围的区域，远处的地形、资源点与敌军都在迷雾中。不同兵种视野不同（侦察兵 8、医疗无人机 7、狙击手与猎犬 6、机枪兵 5、工兵与炮手 4、坦克 3；电子鸟固定 3 格视野，战术无人机 6，泰坦 4）；单位走过的路线与沿途视野会永久揭开为“已探索”地形，已探索的地形不会再变黑；但敌方单位是动态的，离开我方当前视野后会重新隐藏，只有再次进入当前视野才会被发现。残楼高台与钟楼高台额外提供 +1 视野。",
		"· 本版重整了双方阵营的攻击、生命与工事耐久，让交火更接近即时战略游戏的节奏：低血量单位会被集中火力迅速清除，重甲与掩体依然能拉开交换比；请利用掩体、高地、包围、科技兵种与王牌技能取得优势。",
		"",
		"[color=%s][b]二、人类远征军兵种[/b][/color]" % gold,
		"· [b]侦察兵 · 林原（女）[/b]：移动 6、视野 8，最灵活的人类步兵，适合抢占资源点与侦察；由前线指挥中心生产。",
		"· [b]工兵 · 周牧（男）[/b]：血量 52、移动 3、视野 4 的工程单位，能在相邻资源点上使用“修建采集器”（消耗 30 合金），能在相邻水面架设“浮桥”（消耗 20 合金），也能抢修单位与建筑。晋升王牌后还能使用“特种爆破”（消耗 110 合金），直接炸毁射程 1 内的一座敌方建筑。由前线指挥中心生产，开局自带一名。",
		"· [b]医疗无人机 · 白鸽（女声 AI）[/b]：移动 6、视野 7 的悬浮支援单位，能用“纳米修复”治疗友军；由前线指挥中心生产。",
		"· [b]机枪兵 · 阿德巴约（男）[/b]：移动 3、视野 5 的重装步兵，高生命值，适合正面压制；由步兵营房生产。",
		"· [b]炮手 · 艾琳（女）[/b]：移动 3、视野 4，携带榴弹发射器，能用“高爆榴弹”打击掩体后的一片敌人，对建筑伤害很高；由步兵营房生产。",
		"· [b]狙击手 · 伊万（男）[/b]：移动 4、视野 6、射程极远，普通攻击与“定点狙杀”无视掩体，但自身脆弱；由步兵营房生产。",
		"· [b]机械猎犬-07（男声 AI）[/b]：移动 8、视野 6 的四足突击单位，全场最快，适合追击与包抄；由重装工厂生产。",
		"· [b]攻城坦克 · 重锤车组（男）[/b]：移动 3、视野 3 的重装甲主力，主炮与范围炮击都很强，对建筑尤其有效，但需要能源；无法驶上工兵浮桥。由重装工厂生产。",
		"· [b]战术无人机 · 蜂鸟[/b]：由轨道科技中心生产，需要先研究“无人战术协议”。它可以无视地形，穿过任何单位与建筑飞行和攻击，但不能停在已被占据的格子上；攻击无视视线阻挡。",
		"· [b]电子鸟 · 信鸽[/b]：同样由轨道科技中心生产。无法攻击，拥有 3 格视野；静止时隐身，只有敌人靠近到 1 格内才会显形。使用“静默巡航”可以在移动后重新隐匿，但敌人贴身时仍然会显形。",
		"· [b]磁暴步兵 · 雷隼[/b]：由步兵营房生产，需要研究“磁暴与燃烧武器”。每回合只能发动一次攻击；磁暴脉冲会覆盖目标周围 4 格，范围内的所有单位下回合无法移动，范围内的敌方防御建筑瘫痪 2 个回合。",
		"· [b]纵火者 · 灯笼[/b]：由步兵营房生产，需要研究“磁暴与燃烧武器”。射程只有 1 格，但火焰对敌方建筑和轻护甲单位（护甲 ≤ 1）伤害更高；王牌技能可以喷吐更大范围的烈焰。",
		"· [b]茶壶 · 茶壶-03 车组[/b]：由重装工厂生产，需要研究“高级武器计划”。它的曲射炮射程 3-7/3-8 格但无法直接攻击：使用曲射校射后会在原地引导 1 回合，炮弹在我方下个回合开始时落下。血量与装甲低于主战坦克，且无法驶上工兵浮桥。",
		"· [b]黑狐 · 黑狐（王牌）[/b]：由轨道科技中心生产，需要研究“高级武器计划”。出生即为王牌，配备反器材步枪，对敌方建筑和重甲单位（护甲 ≥ 3）伤害更高；反器材射击无视掩体。",
		"· [b]泰坦 · 轨道投放[/b]：研究“最终方案”后，通过战术指挥栏的“最终方案”按钮消耗 700 合金与 150 能源投放。它是大后期终极单位，攻高、护甲与生命厚、移动缓慢；无视地形移动消耗与地形影响，但无法通过深水、坍塌建筑与工兵浮桥。同一时间只能有一台泰坦。",
		"",
		"[color=%s][b]三、基地、资源与生产[/b][/color]" % gold,
		"· 选中[b]前线指挥中心[/b]，可以在底部面板生产侦察兵、工兵、医疗无人机，或者建造新建筑。",
		"· [b]步兵营房[/b]（90 合金）生产机枪兵、炮手、狙击手，并在“磁暴与燃烧武器”研究完成后解锁磁暴步兵与纵火者；[b]重装工厂[/b]（135 合金）生产机械猎犬、攻城坦克与茶壶；[b]轨道科技中心[/b]（160 合金 + 40 能源，2 回合）生产战术无人机、电子鸟与黑狐，并负责四项科技研究；[b]哨戒机炮[/b]会自动炮击敌人；[b]战地维修站[/b]在回合开始时治疗周围友军。",
		"· 建筑只能建在己方建筑 3 格范围内的碎石空地上，不能与资源点、其他建筑或单位重叠。建筑在下个我方回合开始时完工。每座建筑同一时间只能生产一个单位，生产队列最多 3 个；同一队列也被科技研究共用。",
		"· [color=%s]步兵通路保护[/color]：任何建筑（包括建在资源点上的采集器）都不能切断现有的步兵通路。放下建筑后如果会让某些可通行区域变成死路，系统会拒绝放置，并用提示说明原因。资源点本身可以通行，但一旦修建采集器就会占住那格；地图已经预留了多条绕行路线。" % gold,
		"· [b]轨道科技中心与四项研究[/b]：[b]无人战术协议[/b]（140 合金 + 30 能源，2 回合）解锁战术无人机与电子鸟；[b]磁暴与燃烧武器[/b]（160 合金 + 40 能源，2 回合）解锁磁暴步兵与纵火者；[b]高级武器计划[/b]（240 合金 + 60 能源，2 回合）解锁茶壶与黑狐；[b]最终方案[/b]（420 合金 + 100 能源，3 回合，需先完成高级武器计划）解锁泰坦投放。研究在轨道科技中心内排队，完工后新单位会出现在对应生产建筑中。",
		"· [b]泰坦投放[/b]：最终方案研究完成后，战术指挥栏会出现可用的「最终方案」。它消耗 700 合金与 150 能源，不消耗指挥点；点击轨道科技中心 6 格内、当前可见且未被占据的空地即可投放泰坦。泰坦需要 6 人口；轨道科技中心被摧毁后不能继续投放。",
		"· [color=%s]资源点不会再被单位踩踏占领。[/color]地图上共有 12 个中立资源点：8 处合金残骸与 4 处能源井。选中工兵，点击“修建采集器”，再点击相邻且空置的资源点（消耗 30 合金），采集器立即上线；[color=%s]合金残骸[/color]每回合采集 26 合金，[color=%s]能源井[/color]每回合采集 4 能源。" % [gold, gold, gold],
		"· 采集器是补给线的核心：它被摧毁后，对应资源点会重新变为中立。星辉的游击单位会主动向资源点推进并攻击采集器；没有采集器就没有后续收入。",
		"· 本战役我方人口上限为 24，敌方为 10。敌方会从月辉枢纽、咏星祭坛和星穹圣所持续增援；星辉壁垒会为周围 2 格内的星辉单位提供 12% 减伤，月棱重炮台射程为 4 格。星穹圣所还会在第 10 回合启动星穹巨像；它是星辉可建造的 BOSS 单位，也可以被王牌工兵直接爆破或由泰坦、坦克、黑狐集火摧毁。",
		"· 星辉守军的新兵种：亡灵法师会召唤骸骨士兵；混沌法师投掷范围火球；神射法师的魔矢最多贯穿直线 5 格；雷电法师命中的单位下一回合失去 1 点行动力且无法移动；月钢守卫与星界游骑补充前排和高速游击力量。",
		"",
		"[color=%s][b]四、指挥官技能[/b][/color]" % gold,
		"· 指挥官技能显示在地图上方。你每回合获得 [color=%s]1 点指挥点[/color]（开局 2 点，上限 5 点）。" % teal,
		"· [b]雷达扫描[/b]：消耗 1 指挥点，冷却 3 回合。点击地图上任意位置，揭示该处半径 4 格内的视野，持续 2 个我方回合；结束后地形仍会保留为已探索，但敌方单位会重新隐入战争迷雾。",
		"· [b]炮火支援[/b]：消耗 2 指挥点，冷却 4 回合。点击一块可见且有敌人的区域，呼叫轨道炮击覆盖中心及周围 1 格内的敌人；对单位基础伤害 80，对建筑基础伤害 115，再按目标装甲减免。它是拆除敌方工事的重要手段。",
		"· [b]最终方案[/b]：不消耗指挥点，但需要研究“最终方案”、一座仍在运转的轨道科技中心、700 合金与 150 能源、6 点空闲人口，且当前没有存活的泰坦。点击科技中心 6 格内的可见空地即可投放泰坦。",
		"· 点击技能按钮进入瞄准模式，再点击地图确认；右键或 Esc 取消。冷却中、资源不足或条件不满足时按钮会提示原因。",
		"",
		"[color=%s][b]五、地形与掩体[/b][/color]" % gold,
		"· [color=%s]异星植被[/color]：移动消耗 2；其中的单位受到来自 2 格以外的伤害降低 25%%，作为掩体。" % teal,
		"· [color=%s]残楼高台[/color]：移动消耗 2；在该格发起的攻击伤害 +15%%，远程攻击射程 +1，视野 +1。" % teal,
		"· [color=%s]钟楼高台[/color]：移动消耗 2；制高点，在该格发起的攻击伤害 +20%%，远程攻击射程 +1，视野 +1。" % teal,
		"· [color=%s]战壕[/color]：移动消耗 2；其中的单位受到来自 2 格以外的伤害降低 40%%，近战攻击也仍有 15%% 减伤。战壕是撕开防线的关键地形。" % teal,
		"· [color=%s]浅滩栈桥[/color]：移动消耗 2，可通行。[color=%s]深水区[/color]与[color=%s]坍塌建筑[/color]不可通行；坍塌建筑还会阻挡远程攻击的视线。" % [teal, muted, muted],
		"· [color=%s]工兵浮桥[/color]：工兵花费 20 合金在相邻水面架设，步兵与轻型单位可正常通过；坦克、茶壶与泰坦等重型装甲无法驶上浮桥。浮桥会永久保留在战场上。",
		"· [b]泰坦与战术无人机[/b]：两者不受地形带来的伤害加成或掩体影响；泰坦仍然不能进入深水、坍塌建筑和浮桥，战术无人机则可以越过任何地形、单位和建筑，但只能停在未被占据的格子上。",
		"· [b]电子鸟隐匿[/b]：电子鸟静止时不会被敌人发现或选为目标；只有敌方单位或建筑靠近到 1 格内才会显形。它每次移动都会显形到自己的下个回合，可以用“静默巡航”提前重新隐匿。",
		"· [b]包围[/b]：一个单位贴身相邻着 2 个敌方单位时，所有攻击方对它造成的伤害 +15%%；相邻 3 个及以上时 +30%%。包围同时影响敌我双方。",
		"· [b]建筑伤害[/b]：人类步兵（包括狙击手、机枪兵、工兵与医疗无人机）对建筑只造成 50%% 伤害；炮手与攻城坦克对建筑造成 155%% 伤害，轨道炮火也会对建筑造成高额伤害。",
		"· [b]军衔与王牌技能[/b]：部队亲手击毁敌方单位会获得经验；击毁 1 个晋升老兵，击毁 3 个晋升王牌。大多数作战单位都有一个专属王牌技能，只有晋升王牌后才能使用；黑狐与泰坦出生即为王牌，电子鸟与召唤出的骸骨士兵则没有王牌技能。左右两侧的军衔徽记会显示在单位血条上。",
		"· 从 2 格以外命中掩体中的单位时，多数攻击会受到减伤；狙击手与“高爆榴弹”等少数手段无视掩体。",
		"",
		"[color=%s][b]六、操作方式[/b][/color]" % gold,
		"· [b]鼠标左键[/b]：选择我方单位/建筑；点击移动范围内的格子移动；点击敌人进行普通攻击；目标模式下确认技能或指挥官技能目标。",
		"· [b]鼠标右键[/b]：取消技能、建造或指挥官瞄准；没有瞄准时取消选中。右键或中键拖动平移地图；滚轮缩放。",
		"· [b]WASD / 方向键[/b]：平移；点击或拖动[b]小地图[/b]跳转视野；左侧编队面板可切换单位或基地。",
		"· [b]空格[/b]：结束我方回合；[b]Tab[/b]：切换到下一个可行动单位；[b]Esc[/b]：取消瞄准 / 打开暂停菜单；[b]H[/b]：打开本手册。",
		"· 数字键 [b]1-9[/b] 快速选择编队中的第 1-9 个单位。",
		"· [b]双击左下角人物立绘[/b]：把镜头移动到当前选中的单位或建筑；移动动画与敌方行动动画已放慢，方便观察。",
		"· 基地与指挥频道保留原来的女性指挥音（建设完成、单位就绪、雷达与炮火支援等）；战斗单位的移动、攻击与治疗由各自干员配音，男声与女声混编（例如林原 “Scout, moving out.”、周牧 “Engineer on the move.”、艾琳 “Grenade out!”）。所有配音可在系统音量中统一调节。",
		"",
		"[color=%s][b]七、当前战役目标[/b][/color]" % gold,
		"· 在奥斯塔特废墟中建立前线基地，沿轨道登陆点、银叶大道与中央运河断桥推进，攻入月辉外庭，并摧毁城东的[b]月辉枢纽[/b]。我方前线指挥中心被毁则立即战败。",
		"· 敌军在月辉枢纽、咏星祭坛与星穹圣所设有增援点，月辉塔会自动攻击接近的部队；城东还部署着两座星辉壁垒与两座月棱重炮台。开局只有基地附近视野，建议先派侦察兵探明资源点与城东防线；用雷达的临时视野配合炮火支援，先拆壁垒与炮台，再让步兵、炮手、坦克与科技兵种推进到月辉枢纽。",
		"· 战役进度会自动保存。当前版本只包含这一场战役和这一张地图，后续会继续扩展。",
		""
	])

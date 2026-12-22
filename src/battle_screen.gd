class_name BattleScreen
extends Control
## 战斗界面：HUD、地图交互、动画、战报与结果弹窗。

var main
var player_faction := GameData.HUMAN
var mission_index := 0
var first_clear := true
var player_upgrades: Array = []

var state: BattleState
var world: BattleWorld

var selected_unit_id := 0
var selected_structure_id := 0
var left_tab := "buildings"
var target_skill_idx := -1
var build_def_id := ""
var commander_mode := ""

var hover_hex := Vector2i(-1, -1)
var _highlight_reachable: Array = []
var _highlight_targets: Array = []
var _highlight_build: Array = []
var _target_color := "red"
var _reach: Dictionary = {}
var _open_rect := Rect2()

var _busy := false
var _result_shown := false
var _reward_granted := 0
var _layout_ready := false
var _last_layout_size := Vector2(-1, -1)
var _pan_active := false
var _pan_button := 0
var _pan_start := Vector2.ZERO
var _pan_last := Vector2.ZERO
var _pan_moved := false
var _last_tip_bb := ""
var _toast_tween: Tween

var top_bar: PanelContainer
var left_panel: PanelContainer
var right_panel: PanelContainer
var dock: PanelContainer
var turn_label: Label
var phase_label: Label
var gear_value: Label
var aether_value: Label
var pop_value: Label
var gear_caption: Label
var aether_caption: Label
var objective_holder: VBoxContainer
var minimap: MiniMap
var log_view: RichTextLabel
var selection_card: SelectionCard
var action_title: Label
var action_hint: Label
var action_buttons: HBoxContainer
var action_footer: HBoxContainer
var end_turn_button: Button
var end_turn_hint: Label
var map_tip_panel: PanelContainer
var map_tip_rich: RichTextLabel
var toast_panel: PanelContainer
var toast_label: Label
var commander_bar: PanelContainer
var cp_label: Label
var radar_btn: Button
var artillery_btn: Button
var final_btn: Button
var commander_hint: Label

func _key() -> String:
	return "human" if player_faction == GameData.HUMAN else "elf"

func _accent() -> Color:
	return Ui.C_TEAL if player_faction == GameData.HUMAN else Ui.C_ELF

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	position = Vector2.ZERO
	state = BattleState.new()
	state.setup(player_faction, mission_index, player_upgrades)
	state.consume_events()
	world = BattleWorld.new()
	world.name = "BattleWorld"
	main.world_holder.add_child(world)
	world.create(state)
	world.view_changed.connect(_on_view_changed)
	selected_structure_id = state.player_core_id
	selected_unit_id = 0
	left_tab = "buildings"
	_build_hud()
	_layout_hud()
	_refresh_hud()
	_show_briefing()
	Sound.play("turn", -12.0)

func _vcenter(c: Control) -> Control:
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return c

# ---------------------------------------------------------------------------
# HUD 构建
# ---------------------------------------------------------------------------

func _build_hud() -> void:
	_build_top_bar()
	left_panel = Ui.panel(Color(0.08, 0.135, 0.117, 0.95), Color("#5a7f6f"), 12, 10, 10, 1, 5)
	left_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(left_panel)
	right_panel = Ui.panel(Color(0.08, 0.135, 0.117, 0.95), Color("#5a7f6f"), 12, 12, 10, 1, 5)
	right_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(right_panel)
	_build_right_content()
	dock = Ui.panel(Color(0.075, 0.13, 0.112, 0.96), Color("#5b8172"), 12, 14, 12, 1, 6)
	dock.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dock)
	_build_dock_content()
	_build_commander_bar()
	_build_map_tooltip()
	_build_toast()

func _build_commander_bar() -> void:
	commander_bar = Ui.panel(Color(0.075, 0.13, 0.112, 0.95), Color("#5e8273"), 8, 9, 6, 1, 4)
	commander_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(commander_bar)
	var row := Ui.hbox(8)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	commander_bar.add_child(row)
	row.add_child(_vcenter(Ui.label("战术指挥", 14, Ui.C_GOLD_BRIGHT, "semibold")))
	cp_label = Ui.label("指挥点 2/5", 12, Ui.C_MUTED, "semibold")
	row.add_child(_vcenter(cp_label))
	radar_btn = Ui.button("雷达扫描", "action", 13, Vector2(146, 36))
	radar_btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
	radar_btn.focus_mode = Control.FOCUS_NONE
	radar_btn.autowrap_mode = TextServer.AUTOWRAP_OFF
	radar_btn.pressed.connect(_on_commander_pressed.bind("radar"))
	row.add_child(radar_btn)
	artillery_btn = Ui.button("炮火支援", "action", 13, Vector2(146, 36))
	artillery_btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
	artillery_btn.focus_mode = Control.FOCUS_NONE
	artillery_btn.autowrap_mode = TextServer.AUTOWRAP_OFF
	artillery_btn.pressed.connect(_on_commander_pressed.bind("artillery"))
	row.add_child(artillery_btn)
	final_btn = Ui.button("最终方案", "action", 13, Vector2(146, 36))
	final_btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
	final_btn.focus_mode = Control.FOCUS_NONE
	final_btn.autowrap_mode = TextServer.AUTOWRAP_OFF
	final_btn.pressed.connect(_on_commander_pressed.bind("final"))
	row.add_child(final_btn)
	commander_hint = Ui.label("", 11, Ui.C_DIM)
	commander_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	commander_hint.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(_vcenter(commander_hint))

func _build_top_bar() -> void:
	top_bar = Ui.panel(Color(0.075, 0.13, 0.112, 0.96), Color("#5b8172"), 12, 12, 8, 1, 6)
	top_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(top_bar)
	var hb := Ui.hbox(10)
	top_bar.add_child(hb)
	hb.add_child(_vcenter(EmblemView.make(player_faction, 34)))
	hb.add_child(_vcenter(Ui.label("铁潮与星辉", 19, Ui.C_GOLD_BRIGHT, "title_bold")))
	var sep := ColorRect.new()
	sep.color = Color(0.42, 0.55, 0.58, 0.35)
	sep.custom_minimum_size = Vector2(1, 24)
	hb.add_child(_vcenter(sep))
	var m: Dictionary = GameData.MISSIONS[mission_index]
	var mname := "%s · %s" % [m.chapter, str(m[_key()].name)]
	hb.add_child(_vcenter(Ui.label(mname, 15, Ui.C_TEXT, "semibold")))
	hb.add_child(Ui.spacer())
	turn_label = Ui.label("第 1 回合", 16, Ui.C_TEXT, "semibold")
	hb.add_child(_vcenter(turn_label))
	phase_label = Ui.label("我方行动", 15, Ui.C_TEAL, "semibold")
	hb.add_child(_vcenter(phase_label))
	hb.add_child(Ui.spacer())
	var gears := _make_res_block("gear", Ui.C_GOLD)
	gear_value = gears.value
	gear_caption = gears.caption
	hb.add_child(gears.node)
	var aether := _make_res_block("aether", Ui.C_TEAL)
	aether_value = aether.value
	aether_caption = aether.caption
	hb.add_child(aether.node)
	var pop := _make_res_block("helm", Ui.C_ELF)
	pop_value = pop.value
	hb.add_child(pop.node)
	hb.add_child(Ui.spacer())
	var help_btn := Ui.button("?", "ghost", 17, Vector2(34, 32))
	help_btn.tooltip_text = "指挥官手册 [H]"
	help_btn.pressed.connect(_on_help_pressed)
	hb.add_child(_vcenter(help_btn))
	var menu_btn := Ui.button("菜单", "ghost", 14, Vector2(56, 32))
	menu_btn.tooltip_text = "暂停菜单 [Esc]"
	menu_btn.pressed.connect(_open_pause_menu)
	hb.add_child(_vcenter(menu_btn))

func _make_res_block(icon_kind: String, color: Color) -> Dictionary:
	var h := Ui.hbox(5)
	h.add_child(_vcenter(GlyphIcon.make(icon_kind, 19.0, color)))
	var v := Ui.vbox(0)
	var cap := Ui.label("", 10, Ui.C_MUTED)
	var val := Ui.label("0", 15, Ui.C_TEXT, "semibold")
	v.add_child(cap)
	v.add_child(val)
	h.add_child(v)
	return {"node": h, "caption": cap, "value": val}

func _build_right_content() -> void:
	var v := Ui.vbox(7)
	right_panel.add_child(v)
	var head := Ui.hbox(6)
	v.add_child(head)
	head.add_child(Ui.label("作战目标", 16, Ui.C_GOLD_BRIGHT, "semibold"))
	head.add_child(Ui.spacer())
	head.add_child(Ui.label("情报与推进", 11, Ui.C_DIM))
	objective_holder = Ui.vbox(3)
	v.add_child(objective_holder)
	v.add_child(Ui.hsep())
	var mh := Ui.hbox(6)
	v.add_child(mh)
	mh.add_child(Ui.label("战局图", 14, Ui.C_TEXT, "semibold"))
	mh.add_child(Ui.spacer())
	mh.add_child(Ui.label("点击或拖动跳转", 11, Ui.C_DIM))
	minimap = MiniMap.new()
	minimap.state = state
	minimap.world = world
	minimap.player_faction = player_faction
	minimap.custom_minimum_size = Vector2(0, 176)
	minimap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	minimap.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	v.add_child(minimap)
	minimap.target_requested.connect(_on_minimap_target)
	v.add_child(Ui.hsep())
	var lh := Ui.hbox(6)
	v.add_child(lh)
	lh.add_child(Ui.label("战报", 14, Ui.C_TEXT, "semibold"))
	lh.add_child(Ui.spacer())
	lh.add_child(Ui.label("最近动态", 11, Ui.C_DIM))
	log_view = Ui.rich("", 12, Ui.C_MUTED)
	log_view.fit_content = false
	log_view.scroll_active = true
	log_view.scroll_following = true
	log_view.selection_enabled = false
	log_view.custom_minimum_size = Vector2(0, 56)
	log_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_view.mouse_filter = Control.MOUSE_FILTER_STOP
	v.add_child(log_view)

func _build_dock_content() -> void:
	var hb := Ui.hbox(10)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	dock.add_child(hb)
	selection_card = SelectionCard.new()
	selection_card.state = state
	selection_card.player_faction = player_faction
	selection_card.custom_minimum_size = Vector2(380, 166)
	selection_card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	selection_card.portrait_double_clicked.connect(_on_portrait_double_clicked)
	hb.add_child(selection_card)
	hb.add_child(_vsep())
	var act := Ui.vbox(3)
	act.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	act.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(act)
	var ah := Ui.hbox(8)
	act.add_child(ah)
	action_title = Ui.label("行动", 15, Ui.C_GOLD_BRIGHT, "semibold")
	ah.add_child(action_title)
	action_hint = Ui.label("", 12, Ui.C_MUTED)
	action_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action_hint.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	ah.add_child(action_hint)
	action_buttons = Ui.hbox(6)
	action_buttons.custom_minimum_size = Vector2(0, 78)
	act.add_child(action_buttons)
	action_footer = Ui.hbox(6)
	action_footer.custom_minimum_size = Vector2(0, 26)
	act.add_child(action_footer)
	hb.add_child(_vsep())
	var end_v := Ui.vbox(4)
	end_v.alignment = BoxContainer.ALIGNMENT_CENTER
	end_v.custom_minimum_size = Vector2(134, 0)
	hb.add_child(end_v)
	end_turn_button = Ui.button("结束回合\n[空格]", "primary", 18, Vector2(134, 76))
	end_turn_button.pressed.connect(_on_end_turn_pressed)
	end_v.add_child(end_turn_button)
	end_turn_hint = Ui.label("", 11, Ui.C_MUTED)
	end_turn_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_v.add_child(end_turn_hint)

func _vsep() -> ColorRect:
	var r := ColorRect.new()
	r.color = Color(0.42, 0.55, 0.58, 0.22)
	r.custom_minimum_size = Vector2(1, 0)
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

func _build_map_tooltip() -> void:
	map_tip_panel = PanelContainer.new()
	map_tip_panel.add_theme_stylebox_override("panel", Ui.stylebox(Color(0.07, 0.14, 0.13, 0.97), Color("#6fb0a7"), 1, 10, 11, 9, 8))
	map_tip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_tip_panel.visible = false
	add_child(map_tip_panel)
	map_tip_rich = Ui.rich("", 14, Ui.C_TEXT)
	map_tip_rich.fit_content = true
	map_tip_rich.scroll_active = false
	map_tip_rich.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	map_tip_rich.custom_minimum_size = Vector2(322, 0)
	map_tip_rich.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_tip_panel.add_child(map_tip_rich)

func _build_toast() -> void:
	toast_panel = PanelContainer.new()
	toast_panel.add_theme_stylebox_override("panel", Ui.stylebox(Color(0.08, 0.16, 0.15, 0.96), Color(Ui.C_GOLD_DIM, 0.8), 1, 16, 16, 7, 5))
	toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_panel.visible = false
	add_child(toast_panel)
	toast_label = Ui.label("", 14, Ui.C_TEXT, "semibold")
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_panel.add_child(toast_label)

func _layout_hud() -> void:
	var vp := get_viewport_rect().size
	if vp.x < 100.0 or vp.y < 100.0:
		return
	var w := vp.x
	var h := vp.y
	top_bar.position = Vector2(12, 10)
	top_bar.size = Vector2(w - 24.0, 52.0)
	var dock_h := 206.0
	var dock_y := h - 12.0 - dock_h
	dock.position = Vector2(12, dock_y)
	dock.size = Vector2(w - 24.0, dock_h)
	var left_w := 256.0
	var right_w := 296.0
	var top_y := 74.0
	var panel_h := dock_y - 12.0 - top_y
	left_panel.position = Vector2(12, top_y)
	left_panel.size = Vector2(left_w, panel_h)
	right_panel.position = Vector2(w - 12.0 - right_w, top_y)
	right_panel.size = Vector2(right_w, panel_h)
	_open_rect = Rect2(12.0 + left_w + 12.0, top_y, (w - 12.0 - right_w - 12.0) - (12.0 + left_w + 12.0), (dock_y - 12.0) - top_y)
	if world != null:
		world.set_open_area(_open_rect)
	if commander_bar != null:
		commander_bar.position = Vector2(_open_rect.position.x + 10.0, _open_rect.position.y + 10.0)
		commander_bar.reset_size()
	_last_layout_size = vp
	_layout_ready = true
	if toast_panel != null and toast_panel.visible:
		toast_panel.position = Vector2(_open_rect.position.x + _open_rect.size.x * 0.5 - toast_panel.size.x * 0.5, _open_rect.position.y + 68.0)

func _process(_delta: float) -> void:
	if state == null or main == null:
		return
	var vp := get_viewport_rect().size
	if vp != _last_layout_size:
		_layout_hud()
		_refresh_hud()
	if _pan_active:
		var still_down: bool = Input.is_mouse_button_pressed(_pan_button)
		if not still_down:
			_pan_active = false
			_pan_moved = false
	if world != null:
		world.camera_input_enabled = not main.is_modal_open()
	var modal_open: bool = main.is_modal_open()
	if modal_open:
		if hover_hex.x >= 0:
			hover_hex = Vector2i(-1, -1)
			_update_interaction()
		_hide_tooltip()
		return
	if _pan_active:
		_hide_tooltip()
		return
	var mouse := get_viewport().get_mouse_position()
	var new_hover := Vector2i(-1, -1)
	var over_commander := commander_bar != null and commander_bar.visible and commander_bar.get_global_rect().has_point(mouse)
	if _open_rect.has_point(mouse) and not over_commander:
		new_hover = world.nearest_hex(world.screen_to_world(mouse))
	if new_hover != hover_hex:
		hover_hex = new_hover
		_update_interaction()
		_update_tooltip(mouse)
	else:
		_update_tooltip(mouse)

# ---------------------------------------------------------------------------
# 输入
# ---------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if state == null or main == null or main.is_modal_open():
		return
	if event is InputEventKey:
		if event.pressed and not event.echo:
			_handle_key(event.keycode)
	elif event is InputEventMouseButton:
		_handle_mouse_button(event)
	elif event is InputEventMouseMotion:
		_handle_mouse_motion(event)

func _handle_key(key: int) -> void:
	var player_turn := state.phase == BattleState.PHASE_PLAYER and not _busy
	match key:
		KEY_SPACE:
			if player_turn:
				_on_end_turn_pressed()
				get_viewport().set_input_as_handled()
		KEY_ESCAPE:
			if player_turn:
				if target_skill_idx >= 0 or build_def_id != "" or commander_mode != "":
					_cancel_modes_and_refresh()
				else:
					_open_pause_menu()
				get_viewport().set_input_as_handled()
		KEY_TAB:
			if player_turn:
				_select_next_unit()
				get_viewport().set_input_as_handled()
		KEY_H:
			if player_turn:
				_on_help_pressed()
				get_viewport().set_input_as_handled()
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9:
			if player_turn:
				var idx := int(key - KEY_1)
				var arr := state.get_player_units()
				if idx >= 0 and idx < arr.size():
					_select_unit(int(arr[idx].id), true)
					get_viewport().set_input_as_handled()

func _handle_mouse_button(mb: InputEventMouseButton) -> void:
	if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
		if _open_rect.has_point(mb.position):
			world.zoom_at(mb.position, 1.1)
			get_viewport().set_input_as_handled()
		return
	if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
		if _open_rect.has_point(mb.position):
			world.zoom_at(mb.position, 1.0 / 1.1)
			get_viewport().set_input_as_handled()
		return
	if mb.button_index == MOUSE_BUTTON_RIGHT or mb.button_index == MOUSE_BUTTON_MIDDLE:
		if mb.pressed:
			_pan_active = true
			_pan_button = mb.button_index
			_pan_start = mb.position
			_pan_last = mb.position
			_pan_moved = false
			get_viewport().set_input_as_handled()
		else:
			if _pan_active and _pan_button == mb.button_index:
				_pan_active = false
				var was_moved := _pan_moved
				var was_right := mb.button_index == MOUSE_BUTTON_RIGHT
				_pan_moved = false
				if was_right and not was_moved:
					if state.phase == BattleState.PHASE_PLAYER and not _busy:
						_cancel_or_deselect()
				get_viewport().set_input_as_handled()
		return
	if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
		if _open_rect.has_point(mb.position) and not _busy and state.phase == BattleState.PHASE_PLAYER:
			_on_map_click(mb.position)
			get_viewport().set_input_as_handled()

func _handle_mouse_motion(mm: InputEventMouseMotion) -> void:
	if _pan_active:
		var delta := mm.position - _pan_last
		if not _pan_moved and (mm.position - _pan_start).length() > 4.0:
			_pan_moved = true
		if _pan_moved:
			world.pan_by_screen(delta)
		_pan_last = mm.position
		get_viewport().set_input_as_handled()

func _on_map_click(screen_pos: Vector2) -> void:
	var hex := world.nearest_hex(world.screen_to_world(screen_pos))
	if hex.x < 0:
		return
	if commander_mode != "":
		_try_commander_target(hex)
		return
	if build_def_id != "":
		_try_place_building(hex)
		return
	if target_skill_idx >= 0:
		_try_target_skill(hex)
		return
	var ent := state.get_entity_at(hex)
	if not ent.is_empty():
		if int(ent.faction) == player_faction:
			if str(ent.kind) == "unit":
				_select_unit(int(ent.id), false)
			else:
				_select_structure(int(ent.id), false)
			return
		var visible_enemy := state.is_visible(hex)
		if not visible_enemy:
			_show_toast("目标处于战争迷雾中。")
			return
		if selected_unit_id != 0 and state.units.has(selected_unit_id):
			var u: Dictionary = state.units[selected_unit_id]
			var sk := state.get_skill(u, 0)
			var udef := state.get_unit_def(u)
			if bool(udef.get("cannot_attack", false)):
				_show_toast("该单位无法攻击；请使用侦察或隐匿技能，或移动到安全位置。")
			elif not sk.is_empty() and str(sk.target) != "self" and state.skill_is_attack(sk) and int(u.ap) >= int(sk.ap) and state.is_valid_skill_target_at(u, sk, hex, true):
				_execute_player_skill(selected_unit_id, 0, hex)
			else:
				_show_toast("目标不在普通攻击范围内，请先移动或使用技能。")
		else:
			_show_toast("先选择一支我方部队，再发起攻击。")
		return
	# 空格
	if selected_unit_id != 0 and state.units.has(selected_unit_id):
		if _highlight_reachable.has(hex):
			_execute_player_move(selected_unit_id, hex)
		elif bool(state.units[selected_unit_id].get("moved", false)):
			_show_toast("本回合已经移动过了，只能再进行攻击或使用技能。")
		else:
			_show_toast("无法到达该位置。")
	else:
		_clear_selection()

func _cancel_or_deselect() -> void:
	if target_skill_idx >= 0 or build_def_id != "" or commander_mode != "":
		_cancel_modes_and_refresh()
		return
	if selected_unit_id != 0 or selected_structure_id != 0:
		_clear_selection()

func _cancel_modes_and_refresh() -> void:
	target_skill_idx = -1
	build_def_id = ""
	commander_mode = ""
	_rebuild_highlights()
	_update_interaction()
	_refresh_hud()
	_hide_tooltip()

# ---------------------------------------------------------------------------
# 选择与模式
# ---------------------------------------------------------------------------

func _clear_modes() -> void:
	target_skill_idx = -1
	build_def_id = ""
	commander_mode = ""

func _clear_selection() -> void:
	selected_unit_id = 0
	selected_structure_id = 0
	_clear_modes()
	_rebuild_highlights()
	_update_interaction()
	_refresh_hud()

func _validate_selection() -> void:
	if selected_unit_id != 0 and not state.units.has(selected_unit_id):
		selected_unit_id = 0
	if selected_structure_id != 0 and not state.structures.has(selected_structure_id):
		selected_structure_id = 0
	if selected_unit_id != 0 and state.units.has(selected_unit_id) and int(state.units[selected_unit_id].faction) != player_faction:
		selected_unit_id = 0
	if selected_structure_id != 0 and state.structures.has(selected_structure_id) and int(state.structures[selected_structure_id].faction) != player_faction:
		selected_structure_id = 0

func _select_unit(id: int, center_camera: bool) -> void:
	if not state.units.has(id) or int(state.units[id].faction) != player_faction:
		return
	selected_unit_id = id
	selected_structure_id = 0
	left_tab = "units"
	_clear_modes()
	if center_camera:
		world.focus_on_hex(state.units[id].pos)
	_refresh_hud.call_deferred()
	Sound.play("select", -16.0)
	var select_voice := _unit_voice_key(state.units[id], "select")
	if select_voice != "":
		Sound.play_voice(select_voice, -13.0)

func _select_structure(id: int, center_camera: bool) -> void:
	if not state.structures.has(id) or int(state.structures[id].faction) != player_faction:
		return
	selected_structure_id = id
	selected_unit_id = 0
	left_tab = "buildings"
	_clear_modes()
	if center_camera:
		world.focus_on_hex(state.structures[id].pos)
	_refresh_hud.call_deferred()
	Sound.play("select", -16.0)

func _select_next_unit() -> void:
	var arr := state.get_player_units()
	if arr.is_empty():
		return
	var current_idx := -1
	for i in arr.size():
		if int(arr[i].id) == selected_unit_id:
			current_idx = i
			break
	for step in range(1, arr.size() + 1):
		var idx := (current_idx + step) % arr.size()
		var u: Dictionary = arr[idx]
		if int(u.ap) > 0 or arr.size() == 1:
			_select_unit(int(u.id), true)
			return
	# 没有可行动单位时仍选择下一个单位
	_select_unit(int(arr[(current_idx + 1) % arr.size()].id), true)

func _on_card_pressed(kind: String, id: int) -> void:
	if _busy or state.phase != BattleState.PHASE_PLAYER or main.is_modal_open():
		return
	if kind == "unit":
		_select_unit(id, false)
	else:
		_select_structure(id, false)

func _on_portrait_double_clicked() -> void:
	if state == null or main.is_modal_open():
		return
	var pos := Vector2i(-1, -1)
	var ent_name := ""
	if selected_unit_id != 0 and state.units.has(selected_unit_id):
		pos = state.units[selected_unit_id].pos
		ent_name = str(state.units[selected_unit_id].name)
	elif selected_structure_id != 0 and state.structures.has(selected_structure_id):
		pos = state.structures[selected_structure_id].pos
		ent_name = str(state.structures[selected_structure_id].name)
	if pos.x < 0 or world == null:
		return
	world.focus_on_hex(pos)
	Sound.play("click", -12.0, 1.08)
	_show_toast("镜头已定位：%s" % ent_name)

func _on_tab_pressed(tab: String) -> void:
	left_tab = tab
	_refresh_left.call_deferred()

func _on_skill_pressed(idx: int) -> void:
	if _busy or state.phase != BattleState.PHASE_PLAYER or selected_unit_id == 0 or not state.units.has(selected_unit_id):
		return
	var u: Dictionary = state.units[selected_unit_id]
	var reason := state.skill_disabled_reason(u, idx)
	if reason != "":
		_show_toast(reason)
		return
	if target_skill_idx == idx:
		target_skill_idx = -1
		call_deferred("_refresh_hud")
		return
	var sk := state.get_skill(u, idx)
	if str(sk.target) == "self":
		_execute_player_skill(selected_unit_id, idx, u.pos)
		return
	build_def_id = ""
	commander_mode = ""
	target_skill_idx = idx
	call_deferred("_refresh_hud")

func _on_build_pressed(def_id: String) -> void:
	if _busy or state.phase != BattleState.PHASE_PLAYER:
		return
	var reason := state.build_disabled_reason(def_id)
	if reason != "":
		_show_toast(reason)
		return
	target_skill_idx = -1
	commander_mode = ""
	build_def_id = def_id
	call_deferred("_refresh_hud")

func _on_produce_pressed(def_id: String) -> void:
	if _busy or state.phase != BattleState.PHASE_PLAYER or selected_structure_id == 0:
		return
	var reason := state.production_disabled_reason(selected_structure_id, def_id)
	if reason != "":
		_show_toast(reason)
		return
	if state.enqueue_production(selected_structure_id, def_id):
		state.consume_events()
		Sound.play("click", -10.0, 1.05)
		_refresh_hud.call_deferred()

func _on_research_pressed(tech_id: String) -> void:
	if _busy or state.phase != BattleState.PHASE_PLAYER or selected_structure_id == 0:
		return
	var reason := state.tech_disabled_reason(selected_structure_id, tech_id)
	if reason != "":
		_show_toast(reason)
		return
	if state.enqueue_research(selected_structure_id, tech_id):
		state.consume_events()
		Sound.play("click", -10.0, 0.95)
		_refresh_hud.call_deferred()

func _on_cancel_queue_pressed(structure_id: int, index: int) -> void:
	if _busy or state.phase != BattleState.PHASE_PLAYER:
		return
	if state.cancel_production(structure_id, index):
		state.consume_events()
		Sound.play("click", -12.0, 0.9)
		_refresh_hud.call_deferred()

func _on_help_pressed() -> void:
	if _busy or state.phase != BattleState.PHASE_PLAYER:
		return
	main.open_help()

func _open_pause_menu() -> void:
	if _busy or state.phase != BattleState.PHASE_PLAYER or _result_shown:
		return
	var m: Dictionary = GameData.MISSIONS[mission_index]
	var panel := Ui.panel(Color("#182b25"), Color(Ui.C_GOLD_DIM, 0.8), 14, 26, 22, 1, 10)
	panel.custom_minimum_size = Vector2(400, 0)
	var v := Ui.vbox(10)
	panel.add_child(v)
	v.add_child(Ui.title_label("暂停", 38, Ui.C_GOLD_BRIGHT))
	v.add_child(Ui.label("%s · %s" % [m.chapter, str(m[_key()].name)], 15, Ui.C_MUTED))
	v.add_child(Ui.hsep())
	var cont := Ui.button("继续作战", "primary", 17, Vector2(0, 48))
	cont.pressed.connect(func(): main.close_modal())
	v.add_child(cont)
	var help := Ui.button("指挥官手册", "secondary", 16, Vector2(0, 44))
	help.pressed.connect(func(): main.open_help())
	v.add_child(help)
	var restart := Ui.button("重新开始本关", "secondary", 16, Vector2(0, 44))
	restart.pressed.connect(func():
		main.close_all_modals()
		main.start_battle(player_faction, mission_index)
	)
	v.add_child(restart)
	var back := Ui.button("返回战役地图", "secondary", 16, Vector2(0, 44))
	back.pressed.connect(func():
		main.close_all_modals()
		main.show_campaign(player_faction)
	)
	v.add_child(back)
	var title := Ui.button("返回标题", "secondary", 16, Vector2(0, 44))
	title.pressed.connect(func():
		main.close_all_modals()
		main.show_title()
	)
	v.add_child(title)
	var quit := Ui.button("退出游戏", "danger", 15, Vector2(0, 42))
	quit.pressed.connect(func(): get_tree().quit())
	v.add_child(quit)
	main.show_modal(panel, true)

# ---------------------------------------------------------------------------
# 玩家行动
# ---------------------------------------------------------------------------

func _finish_action() -> void:
	_busy = false
	_validate_selection()
	_refresh_hud()
	if state.phase == BattleState.PHASE_VICTORY or state.phase == BattleState.PHASE_DEFEAT:
		_show_result()

func _execute_player_move(unit_id: int, dest: Vector2i) -> void:
	if _busy or state.phase != BattleState.PHASE_PLAYER:
		return
	_busy = true
	target_skill_idx = -1
	build_def_id = ""
	commander_mode = ""
	if not state.move_unit(unit_id, dest):
		_busy = false
		_show_toast("无法到达该位置。")
		return
	var evs := state.consume_events()
	await _play_events(evs)
	_finish_action()

func _execute_player_skill(unit_id: int, skill_idx: int, target: Vector2i) -> void:
	if _busy or state.phase != BattleState.PHASE_PLAYER:
		return
	_busy = true
	target_skill_idx = -1
	build_def_id = ""
	commander_mode = ""
	if not state.use_skill(unit_id, skill_idx, target):
		_busy = false
		_show_toast("无法使用该技能。")
		_refresh_hud()
		return
	var evs := state.consume_events()
	await _play_events(evs)
	_finish_action()

func _try_target_skill(hex: Vector2i) -> void:
	if target_skill_idx < 0 or selected_unit_id == 0 or not state.units.has(selected_unit_id):
		return
	var u: Dictionary = state.units[selected_unit_id]
	var sk := state.get_skill(u, target_skill_idx)
	if _highlight_targets.has(hex) and state.is_valid_skill_target_at(u, sk, hex, true):
		_execute_player_skill(selected_unit_id, target_skill_idx, hex)
	else:
		_show_toast("这里不是有效的目标。右键取消。")

func _on_commander_pressed(kind: String) -> void:
	if _busy or state.phase != BattleState.PHASE_PLAYER:
		return
	var reason := state.commander_disabled_reason(kind)
	var cname := "雷达扫描" if kind == "radar" else ("炮火支援" if kind == "artillery" else "最终方案")
	if reason != "":
		_show_toast("%s 暂不可用：%s" % [cname, reason])
		return
	target_skill_idx = -1
	build_def_id = ""
	if commander_mode == kind:
		commander_mode = ""
		_refresh_hud.call_deferred()
		return
	commander_mode = kind
	Sound.play("click", -11.0, 1.0)
	_refresh_hud.call_deferred()
	if kind == "radar":
		_show_toast("雷达扫描：点击地图上任意位置部署。右键取消。")
	elif kind == "artillery":
		_show_toast("炮火支援：点击高亮区域呼叫轨道炮击。右键取消。")
	else:
		_show_toast("最终方案：点击轨道科技中心 6 格内的可见空地，投放泰坦。右键取消。")

func _try_commander_target(hex: Vector2i) -> void:
	if _busy or state.phase != BattleState.PHASE_PLAYER or commander_mode == "":
		return
	if commander_mode == "radar":
		_busy = true
		if not state.use_radar(hex):
			_busy = false
			_show_toast("无法在此部署雷达扫描。")
			return
		commander_mode = ""
		var evs := state.consume_events()
		await _play_events(evs)
		_finish_action()
		return
	if commander_mode == "artillery":
		if not state.is_visible(hex):
			_show_toast("炮火支援只能瞄准当前可见区域。")
			return
		if state.artillery_victims(hex).is_empty():
			_show_toast("这块区域没有可见的敌方目标。")
			return
		_busy = true
		if not state.use_artillery(hex):
			_busy = false
			_show_toast("炮火支援暂不可用。")
			return
		commander_mode = ""
		var evs2 := state.consume_events()
		await _play_events(evs2)
		_finish_action()
		return
	if commander_mode == "final":
		if not state.get_final_solution_targets().has(hex):
			_show_toast("请选择轨道科技中心 6 格内的可见空地。")
			return
		_busy = true
		if not state.use_final_solution(hex):
			_busy = false
			_show_toast("最终方案暂不可用：%s" % state.commander_disabled_reason("final"))
			return
		commander_mode = ""
		var evs3 := state.consume_events()
		await _play_events(evs3)
		_finish_action()
		return

func _qa_show_commander() -> void:
	if state.phase == BattleState.PHASE_PLAYER and commander_mode == "":
		_on_commander_pressed("radar")
		_refresh_hud()

func _qa_radar_demo() -> void:
	if state.phase != BattleState.PHASE_PLAYER or not state.structures.has(state.enemy_core_id):
		return
	if commander_mode == "":
		commander_mode = "radar"
	var far: Vector2i = state.structures[state.enemy_core_id].pos
	_on_map_click(world.world_to_screen(world.hex_center(far)))

func _try_place_building(hex: Vector2i) -> void:
	if build_def_id == "" or _busy or state.phase != BattleState.PHASE_PLAYER:
		return
	var def_id := build_def_id
	if not state.can_build_at(def_id, hex):
		_show_toast(_build_invalid_reason(def_id, hex))
		return
	_busy = true
	if not state.build_structure(def_id, hex):
		_busy = false
		_show_toast("这里无法建造。")
		return
	build_def_id = ""
	var ent := state.get_entity_at(hex)
	if not ent.is_empty() and str(ent.kind) == "structure":
		selected_unit_id = 0
		selected_structure_id = int(ent.id)
		left_tab = "buildings"
	var evs := state.consume_events()
	await _play_events(evs)
	_busy = false
	_validate_selection()
	_refresh_hud()

func _on_end_turn_pressed() -> void:
	if _busy or state.phase != BattleState.PHASE_PLAYER:
		return
	_busy = true
	target_skill_idx = -1
	build_def_id = ""
	commander_mode = ""
	Sound.play("turn", -9.0)
	state.end_player_turn()
	var evs := state.consume_events()
	await _play_events(evs)
	_refresh_hud()
	if state.phase == BattleState.PHASE_ENEMY:
		await _run_enemy_turn()
	else:
		_busy = false
		_refresh_hud()
		if state.phase == BattleState.PHASE_VICTORY or state.phase == BattleState.PHASE_DEFEAT:
			_show_result()

func _run_enemy_turn() -> void:
	_busy = true
	var focus_before: Vector2 = world.focus
	while state.phase == BattleState.PHASE_ENEMY:
		var uid := -1
		if state.ai_index >= 0 and state.ai_index < state.ai_queue.size():
			uid = int(state.ai_queue[state.ai_index])
		if uid >= 0 and state.units.has(uid):
			_focus_if_offscreen(state.units[uid].pos)
		var acted := state.enemy_step()
		var evs := state.consume_events()
		if not evs.is_empty():
			await _play_events(evs)
		_refresh_hud()
		if state.phase != BattleState.PHASE_ENEMY:
			break
		if not acted:
			state.end_enemy_turn()
			evs = state.consume_events()
			if not evs.is_empty():
				await _play_events(evs)
			_refresh_hud()
			break
		await get_tree().create_timer(0.34).timeout
	_busy = false
	if state.phase == BattleState.PHASE_PLAYER and world != null:
		world.focus_on_world(focus_before)
	_refresh_hud()
	if state.phase == BattleState.PHASE_VICTORY or state.phase == BattleState.PHASE_DEFEAT:
		_show_result()

func _focus_if_offscreen(pos: Vector2i) -> void:
	if world == null or not _layout_ready:
		return
	var sp := world.world_to_screen(world.hex_center(pos))
	var safe := _open_rect.grow(-30.0)
	if not safe.has_point(sp):
		world.focus_on_hex(pos)

func _on_minimap_target(world_pos: Vector2) -> void:
	if world != null:
		world.focus_on_world(world_pos)

func _on_view_changed() -> void:
	# 视野变化后，下一帧的 _process 会刷新悬停格
	pass

# ---------------------------------------------------------------------------
# 事件动画
# ---------------------------------------------------------------------------

func _style_color(style: String) -> Color:
	match style:
		"heal":
			return Color("#9aad85")
		"guard":
			return Color("#92a9a1")
		"artillery":
			return Color("#c79563")
		"quake":
			return Color("#b9936c")
		"magic", "starfall":
			return Color("#a39aab")
		"nature_shot":
			return Color("#98aa86")
		"pierce":
			return Color("#9fb3a8")
		"fire":
			return Color("#df8848")
		"lightning":
			return Color("#9ec7e6")
		"emp":
			return Color("#79c7e8")
		"necro":
			return Color("#96b17d")
		"build":
			return Color("#c7b484")
		"demolish":
			return Color("#e0a06a")
		"turret":
			return Color("#d2b27e")
		"shot":
			return Color("#cdb68d")
		_:
			return Color("#c2ad84")

func _hex_center_of(pos: Vector2i) -> Vector2:
	return world.hex_center(pos)

func _unit_voice_key(unit: Dictionary, kind: String) -> String:
	if unit.is_empty():
		return ""
	var def := state.get_unit_def(unit)
	var profile := str(def.get("voice_profile", ""))
	if profile == "":
		return ""
	var key := "%s_%s" % [profile, kind]
	return key if Sound.voice_available(key) else ""

func _play_events(evs: Array) -> void:
	for ev in evs:
		var etype := str(ev.get("type", ""))
		match etype:
			"move":
				var path: Array = ev.path
				# 放慢移动动画：让每一步移动、转向与路线都能被看清。
				var duration: float = clampf(0.38 + 0.11 * float(path.size() - 1), 0.44, 1.25)
				Sound.play("move", -15.0, 1.0)
				var mv_unit := state.units.get(int(ev.unit_id), {})
				if not mv_unit.is_empty() and int(mv_unit.faction) == player_faction:
					var mv_voice := _unit_voice_key(mv_unit, "move")
					Sound.play_voice(mv_voice if mv_voice != "" else "move_out", -10.0)
				await world.animate_move(int(ev.unit_id), path, duration)
			"skill":
				# 施法/开火前的蓄力停顿，让动作有清楚的起手。
				var windup_c := _hex_center_of(ev.caster_pos)
				world.add_ring(windup_c, Color(_style_color(str(ev.style)), 0.7), 34.0, 0.45)
				await get_tree().create_timer(0.20).timeout
				_play_skill_visual(ev)
				if int(ev.get("faction", 0)) == player_faction:
					# 基地/指挥频道（雷达、炮火、施工与生产）继续使用原来的女性指挥音；
					# 战斗单位的移动、攻击与治疗则由各自干员声线配音。
					var sk_effect := str(ev.get("effect", ""))
					var caster_u: Dictionary = state.units.get(int(ev.get("caster_unit_id", 0)), {})
					if sk_effect == "build_collector":
						pass
					elif sk_effect == "damage":
						var atk_voice := _unit_voice_key(caster_u, "attack")
						Sound.play_voice(atk_voice if atk_voice != "" else "engaging", -9.0)
					else:
						var sup_voice := _unit_voice_key(caster_u, "support")
						Sound.play_voice(sup_voice if sup_voice != "" else "acknowledged", -10.0)
				await get_tree().create_timer(0.30).timeout
			"turret":
				var from_c := _hex_center_of(ev.from)
				var to_c := _hex_center_of(ev.target_pos)
				var tcol := Color("#d2b27e") if int(state.get_structure(int(ev.structure_id)).get("faction", 0)) == player_faction else Color("#bd7e68")
				world.add_ring(from_c, Color(tcol, 0.72), 30.0, 0.55)
				world.add_beam(from_c, to_c, tcol, 4.0, 0.42)
				world.add_burst(to_c, tcol, 26.0, 0.50)
				Sound.play("shot", -12.0, 0.9)
				await get_tree().create_timer(0.12).timeout
			"hit":
				var tpos: Vector2i = ev.pos
				var c := _hex_center_of(tpos) + Vector2(randf_range(-10.0, 10.0), -22.0)
				if str(ev.effect) == "heal":
					world.add_floating_text(c, "+%d" % int(ev.amount), Color("#a3b08b"), 24, 1.15, 38.0)
					world.add_ring(_hex_center_of(tpos), Color("#a3b08b"), 26.0, 0.72)
				else:
					world.add_floating_text(c, "-%d" % int(ev.amount), Color("#cc9a6d"), 26, 1.15, 44.0)
					world.add_burst(_hex_center_of(tpos), Color("#c9a77d"), 20.0, 0.42)
					Sound.play("hit", -15.0, randf_range(0.92, 1.08))
			"guard":
				var gpos: Vector2i = ev.pos
				world.add_ring(_hex_center_of(gpos), Color("#92a9a1"), 38.0, 0.65)
				world.add_floating_text(_hex_center_of(gpos) + Vector2(0, -38), "防御姿态", Color("#a3bab2"), 18, 0.85, 28.0)
				Sound.play("magic", -18.0, 1.2)
			"death":
				var dpos: Vector2i = ev.pos
				var dc := Ui.C_RED if int(ev.faction) == player_faction else Color("#c9ad82")
				world.add_burst(_hex_center_of(dpos), dc, 44.0, 0.75)
				world.add_ring(_hex_center_of(dpos), dc, 36.0, 0.78)
				Sound.play("hit", -10.0, 0.75)
				if int(ev.faction) == player_faction:
					if str(ev.get("kind", "unit")) == "structure":
						Sound.play_voice("structure_lost", -6.0)
					else:
						Sound.play_voice("unit_lost", -6.0)
				await get_tree().create_timer(0.18).timeout
			"capture":
				var npos: Vector2i = ev.pos
				var ocol := Ui.C_TEAL if int(ev.owner) == player_faction else Ui.C_RED
				world.add_ring(_hex_center_of(npos), ocol, 50.0, 0.75)
				world.add_floating_text(_hex_center_of(npos) + Vector2(0, -38), "已占领", ocol.lightened(0.25), 19, 0.9, 32.0)
				Sound.play("capture", -10.0, 1.05 if int(ev.owner) == player_faction else 0.85)
			"collector_built":
				var cpos: Vector2i = ev.pos
				var ccol := Ui.C_TEAL if int(ev.faction) == player_faction else Ui.C_RED
				world.add_ring(_hex_center_of(cpos), ccol, 48.0, 0.8)
				world.add_burst(_hex_center_of(cpos), Ui.C_GOLD_BRIGHT, 26.0, 0.5)
				world.add_floating_text(_hex_center_of(cpos) + Vector2(0, -40), "采集器上线", Ui.C_GOLD_BRIGHT, 18, 1.15, 30.0)
				Sound.play("build", -10.0, 1.15)
				if int(ev.faction) == player_faction:
					Sound.play_voice("extractor_online", -6.0)
				await get_tree().create_timer(0.16).timeout
			"collector_lost":
				var lpos: Vector2i = ev.pos
				world.add_ring(_hex_center_of(lpos), Ui.C_RED, 48.0, 0.8)
				world.add_floating_text(_hex_center_of(lpos) + Vector2(0, -40), "采集器被毁", Ui.C_RED.lightened(0.2), 18, 1.15, 30.0)
				await get_tree().create_timer(0.12).timeout
			"rank":
				var rpos: Vector2i = ev.pos
				var is_ace := int(ev.rank) >= 2
				var rcol := Ui.C_GOLD_BRIGHT if is_ace else Color("#9fd2c1")
				var rr := 62.0 if is_ace else 42.0
				world.add_ring(_hex_center_of(rpos), rcol, rr, 0.9)
				world.add_burst(_hex_center_of(rpos), rcol, 30.0 if is_ace else 18.0, 0.55)
				world.add_floating_text(_hex_center_of(rpos) + Vector2(0, -48), "王牌晋升！" if is_ace else "晋升老兵", rcol.lightened(0.2), 21 if is_ace else 18, 1.3, 34.0)
				if is_ace:
					Sound.play("turn", -9.0, 1.18)
				if int(ev.faction) == player_faction:
					Sound.play_voice("promotion_ace" if is_ace else "field_promotion", -5.0)
				await get_tree().create_timer(0.22).timeout
			"spawn":
				var spos: Vector2i = ev.pos
				var scol := Ui.C_TEAL if int(ev.faction) == player_faction else Ui.C_RED
				world.add_ring(_hex_center_of(spos), scol, 36.0, 0.72)
				world.add_floating_text(_hex_center_of(spos) + Vector2(0, -36), "抵达", scol.lightened(0.25), 17, 1.0, 26.0)
				Sound.play("spawn", -14.0, 1.0)
				if int(ev.faction) == player_faction:
					Sound.play_voice("unit_ready", -7.0)
				await get_tree().create_timer(0.10).timeout
			"build_start":
				var bpos: Vector2i = ev.pos
				world.add_ring(_hex_center_of(bpos), Ui.C_GOLD_BRIGHT, 48.0, 0.85)
				Sound.play("build", -11.0, 1.0)
				if int(ev.get("faction", 0)) == player_faction:
					Sound.play_voice("construction_started", -9.0)
			"build_done":
				var bpos2: Vector2i = ev.pos
				world.add_ring(_hex_center_of(bpos2), Ui.C_GREEN, 48.0, 0.9)
				world.add_floating_text(_hex_center_of(bpos2) + Vector2(0, -42), "建造完成", Ui.C_GOLD_BRIGHT, 18, 1.15, 30.0)
				Sound.play("build", -10.0, 1.15)
				if int(ev.get("faction", 0)) == player_faction:
					var done_def := GameData.get_structure_def(str(ev.get("def_id", "")))
					if bool(done_def.get("is_collector", false)):
						Sound.play_voice("extractor_online", -6.0)
					else:
						Sound.play_voice("construction_complete", -5.0)
				await get_tree().create_timer(0.12).timeout
			"commander":
				var cmd_pos := _hex_center_of(ev.pos)
				var cmd_kind := str(ev.get("kind", ""))
				if cmd_kind == "radar":
					var radar_r := 56.0 * float(BattleState.RADAR_RADIUS) * world.zoom
					world.add_ring(cmd_pos, Ui.C_TEAL, max(120.0, radar_r), 0.95)
					world.add_ring(cmd_pos, Ui.C_TEAL, max(64.0, radar_r * 0.5), 0.75)
					world.add_burst(cmd_pos, Ui.C_TEAL, 170.0, 0.55)
					world.add_floating_text(cmd_pos + Vector2(0, -44), "雷达扫描", Ui.C_TEAL.lightened(0.3), 20, 1.15, 28.0)
					Sound.play("turn", -11.0, 1.25)
					Sound.play_voice("radar_complete", -6.0)
				elif cmd_kind == "final":
					world.add_ring(cmd_pos, Color("#9fd8e8"), 150.0, 1.0)
					world.add_ring(cmd_pos, Color("#e1c58e"), 100.0, 0.9)
					world.add_burst(cmd_pos, Color("#e5cc9a"), 160.0, 0.85)
					for i in 6:
						var foff := Vector2(randf_range(-72.0, 72.0), randf_range(-52.0, 52.0))
						world.add_burst(cmd_pos + foff, Color("#c9b184"), randf_range(26.0, 62.0), randf_range(0.4, 0.7))
					world.add_lightning(cmd_pos + Vector2(80, -250), cmd_pos, Color("#f0d9a9"), 0.4)
					world.add_lightning(cmd_pos + Vector2(-120, -190), cmd_pos, Color("#a7d6e6"), 0.45)
					world.add_floating_text(cmd_pos + Vector2(0, -48), "泰坦投放", Color("#f0dbad"), 23, 1.4, 34.0)
					Sound.play("turn", -8.0, 1.1)
					Sound.play("hit", -8.0, 0.55)
					Sound.play_voice("fire_mission", -5.0)
				else:
					world.add_ring(cmd_pos, Color("#c8aa7c"), 132.0, 0.9)
					world.add_burst(cmd_pos, Color("#c7a074"), 150.0, 0.7)
					for i in 5:
						var off := Vector2(randf_range(-66.0, 66.0), randf_range(-46.0, 46.0))
						world.add_burst(cmd_pos + off, Color("#c59a6c"), randf_range(28.0, 56.0), randf_range(0.35, 0.6))
						world.add_ring(cmd_pos + off, Color("#b68c62"), randf_range(22.0, 40.0), 0.5)
					world.add_lightning(cmd_pos + Vector2(-90, -220), cmd_pos, Color("#d8b990"), 0.35)
					world.add_floating_text(cmd_pos + Vector2(0, -44), "炮火支援", Color("#dcc7a4"), 21, 1.3, 30.0)
					Sound.play("shot", -8.0, 0.65)
					Sound.play("hit", -10.0, 0.75)
					Sound.play_voice("fire_mission", -5.0)
				await get_tree().create_timer(0.18).timeout
			"bridge_built":
				var br_pos: Vector2i = ev.pos
				world.refresh_terrain()
				world.add_ring(_hex_center_of(br_pos), Color("#c8b484"), 46.0, 0.85)
				world.add_floating_text(_hex_center_of(br_pos) + Vector2(0, -34), "浮桥架设", Color("#e2d0a2"), 18, 1.05, 28.0)
				Sound.play("build", -11.0, 1.1)
				await get_tree().create_timer(0.18).timeout
			"tech_done":
				var tech_pos := Vector2i.ZERO
				var tech_st := state.structures.get(int(ev.get("structure_id", 0)), {})
				if not tech_st.is_empty():
					tech_pos = tech_st.pos
				world.add_ring(_hex_center_of(tech_pos), Ui.C_TEAL, 58.0, 0.95)
				world.add_burst(_hex_center_of(tech_pos), Ui.C_TEAL, 34.0, 0.55)
				world.add_floating_text(_hex_center_of(tech_pos) + Vector2(0, -44), "研究完成", Ui.C_GOLD_BRIGHT, 19, 1.2, 30.0)
				Sound.play("turn", -10.0, 1.14)
				await get_tree().create_timer(0.2).timeout
			"narrative":
				var npos: Vector2i = ev.pos
				world.add_ring(_hex_center_of(npos), Ui.C_GOLD_BRIGHT, 62.0, 0.9)
				world.add_burst(_hex_center_of(npos), Ui.C_GOLD_BRIGHT, 28.0, 0.5)
				world.add_floating_text(_hex_center_of(npos) + Vector2(0, -48), str(ev.get("name", "")), Ui.C_GOLD_BRIGHT, 20, 1.35, 32.0)
				_show_toast("发现地标 · %s" % str(ev.get("name", "")))
				Sound.play("turn", -13.0, 1.1)
				await get_tree().create_timer(0.2).timeout
			"outcome":
				pass
			_:
				pass

func _play_skill_visual(ev: Dictionary) -> void:
	var effect := str(ev.effect)
	var style := str(ev.style)
	var col := _style_color(style)
	var caster_c := _hex_center_of(ev.caster_pos)
	var target_c := _hex_center_of(ev.target_pos)
	var ttype := str(ev.target_type)
	var radius := int(ev.radius)
	if effect == "build_collector":
		world.add_beam(caster_c, target_c, Color("#d8bf88"), 3.0, 0.42)
		world.add_ring(target_c, Color("#d8bf88"), 40.0, 0.9)
		world.add_burst(target_c, Color("#f0d69f"), 32.0, 0.65)
		Sound.play("build", -10.0, 1.08)
		return
	if effect == "heal":
		world.add_beam(caster_c, target_c, Color("#9aad85"), 3.0, 0.48)
		world.add_ring(target_c, Color("#9aad85"), 34.0, 0.9)
		Sound.play("magic", -14.0, 1.25)
		return
	if effect == "guard":
		world.add_ring(caster_c, Color("#92a9a1"), 38.0, 0.95)
		world.add_burst(caster_c, Color("#92a9a1"), 24.0, 0.56)
		Sound.play("magic", -17.0, 1.1)
		return
	if effect == "build_bridge":
		world.add_beam(caster_c, target_c, Color("#cdbb8d"), 3.0, 0.42)
		world.add_ring(target_c, Color("#c4b27f"), 42.0, 0.85)
		world.add_burst(target_c, Color("#e2d09f"), 26.0, 0.6)
		world.add_floating_text(target_c + Vector2(0, -34), "浮桥架设", Color("#e1d0a2"), 18, 0.95, 26.0)
		Sound.play("build", -11.0, 1.1)
		return
	if effect == "demolish_structure":
		world.add_beam(caster_c, target_c, Color("#e0a06a"), 4.0, 0.35)
		world.add_ring(target_c, Color("#df945e"), 86.0, 0.9)
		world.add_burst(target_c, Color("#e4a46c"), 76.0, 0.75)
		world.add_ring(target_c, Color("#15100c"), 48.0, 0.6)
		Sound.play("hit", -8.0, 0.62)
		return
	if effect == "delayed_barrage":
		world.add_beam(caster_c, target_c, Color("#c9b38a"), 2.4, 0.36)
		world.add_ring(target_c, Color("#d7bd8f"), 46.0, 0.9)
		world.add_ring(target_c, Color("#c0a479"), 62.0, 0.75)
		world.add_floating_text(target_c + Vector2(0, -36), "校射中", Color("#dfccaa"), 18, 1.0, 24.0)
		Sound.play("click", -14.0, 0.8)
		return
	if effect == "delayed_barrage_hit":
		var hit_r := max(72.0, 38.0 * float(max(1, radius)))
		world.add_lightning(target_c + Vector2(70, -230), target_c, Color("#dcc29a"), 0.38)
		world.add_ring(target_c, Color("#d8bd92"), hit_r, 0.9)
		world.add_burst(target_c, Color("#d9a675"), hit_r * 0.75, 0.78)
		world.add_ring(target_c, Color("#8a684b"), hit_r * 0.55, 0.7)
		Sound.play("shot", -9.0, 0.62)
		Sound.play("hit", -8.0, 0.7)
		return
	if effect == "emp":
		var emp_r := max(96.0, 54.0 * float(max(1, radius)) * world.zoom)
		world.add_ring(target_c, Color("#83cdea"), emp_r, 0.95)
		world.add_ring(target_c, Color("#bde9fb"), emp_r * 0.62, 0.8)
		world.add_burst(target_c, Color("#7cc4e6"), emp_r * 0.7, 0.6)
		for i in 5:
			var ang := randf_range(0.0, TAU)
			var arc_to := target_c + Vector2(cos(ang), sin(ang)) * randf_range(28.0, emp_r * 0.8)
			world.add_lightning(target_c, arc_to, Color("#a9dcf1"), randf_range(0.28, 0.46))
		world.add_floating_text(target_c + Vector2(0, -52), "EMP 磁暴脉冲", Color("#bfe7f6"), 20, 1.15, 30.0)
		Sound.play("magic", -8.0, 0.65)
		return
	if effect == "vanish":
		world.add_ring(caster_c, Color("#9de4e8"), 46.0, 0.85)
		world.add_ring(caster_c, Color("#3d7f88"), 28.0, 0.7)
		world.add_floating_text(caster_c + Vector2(0, -36), "静默巡航", Color("#c2eff1"), 18, 0.95, 24.0)
		Sound.play("magic", -15.0, 1.35)
		return
	if effect == "summon":
		world.add_ring(caster_c, Color("#a7b58c"), 54.0, 0.85)
		world.add_burst(caster_c, Color("#7f9174"), 44.0, 0.65)
		world.add_ring(caster_c, Color("#5a6c58"), 36.0, 0.7)
		world.add_floating_text(caster_c + Vector2(0, -36), "亡者归来", Color("#c6d2b2"), 18, 1.0, 26.0)
		Sound.play("magic", -12.0, 0.72)
		return
	match style:
		"slash":
			world.add_slash(target_c, col, 0.48, randf_range(-0.9, 0.2))
			if ttype == "self" or radius > 0:
				world.add_burst(caster_c, col, 80.0, 0.68)
			Sound.play("slash", -12.0)
		"shot":
			world.add_beam(caster_c, target_c, col, 3.0, 0.4)
			world.add_burst(target_c, col, 22.0 if radius == 0 else 40.0, 0.5)
			Sound.play("shot", -12.0)
		"pierce":
			world.add_beam(caster_c, target_c, col, 4.6, 0.46)
			world.add_beam(caster_c, target_c, Color(1, 1, 1, 0.8), 1.6, 0.42)
			Sound.play("shot", -11.0, 1.25)
		"artillery":
			world.add_beam(caster_c, target_c, col, 5.0, 0.5)
			var r := 30.0 if radius == 0 else 88.0
			world.add_burst(target_c, col, r, 0.85)
			world.add_ring(target_c, Color("#c7ac82"), 36.0 if radius == 0 else 80.0, 0.9)
			Sound.play("shot", -11.0, 0.72)
		"quake":
			world.add_burst(caster_c, col, 88.0, 0.8)
			world.add_ring(caster_c, Color("#c3a27c"), 70.0, 0.85)
			Sound.play("hit", -9.0, 0.65)
		"magic":
			world.add_beam(caster_c, target_c, col, 3.8, 0.48)
			world.add_burst(target_c, col, 28.0 if radius == 0 else 80.0, 0.72)
			world.add_ring(target_c, Color("#c2bac8"), 28.0 if radius == 0 else 72.0, 0.8)
			Sound.play("magic", -12.0, 0.95)
		"starfall":
			world.add_beam(caster_c, target_c, col, 4.0, 0.5)
			world.add_burst(target_c, col, 92.0, 0.9)
			world.add_ring(target_c, Color("#bdb4bf"), 78.0, 0.95)
			world.add_lightning(caster_c, target_c, col, 0.54)
			Sound.play("magic", -10.0, 0.82)
		"fire":
			world.add_beam(caster_c, target_c, col, 3.6, 0.42)
			world.add_burst(target_c, col, 32.0 if radius == 0 else 82.0, 0.72)
			world.add_ring(target_c, Color("#e9a35f"), 30.0 if radius == 0 else 74.0, 0.82)
			Sound.play("magic", -11.0, 0.9)
		"lightning":
			world.add_lightning(caster_c, target_c, col, 0.46)
			world.add_burst(target_c, col, 28.0 if radius == 0 else 76.0, 0.62)
			world.add_ring(target_c, Color("#d5eaf5"), 28.0 if radius == 0 else 70.0, 0.8)
			Sound.play("magic", -11.0, 1.08)
		"emp":
			world.add_burst(target_c, col, 42.0, 0.65)
			world.add_ring(target_c, Color("#bfe7f6"), 46.0, 0.8)
			Sound.play("magic", -12.0, 0.72)
		"necro":
			world.add_beam(caster_c, target_c, col, 3.4, 0.44)
			world.add_burst(target_c, col, 30.0 if radius == 0 else 78.0, 0.7)
			world.add_ring(target_c, Color("#c0cba9"), 28.0 if radius == 0 else 72.0, 0.8)
			Sound.play("magic", -12.0, 0.8)
		"nature_shot":
			world.add_beam(caster_c, target_c, col, 3.0, 0.4)
			world.add_ring(target_c, col, 26.0, 0.68)
			Sound.play("shot", -14.0, 1.2)
		"turret":
			world.add_beam(caster_c, target_c, col, 3.4, 0.4)
			Sound.play("shot", -13.0, 0.95)
		_:
			world.add_beam(caster_c, target_c, col, 3.4, 0.42)
			world.add_burst(target_c, col, 36.0 if radius > 0 else 20.0, 0.52)
			Sound.play("slash", -14.0)

# ---------------------------------------------------------------------------
# 文本、提示与面板刷新
# ---------------------------------------------------------------------------

func _show_toast(text: String) -> void:
	toast_label.text = text
	toast_panel.reset_size()
	toast_panel.position = Vector2(_open_rect.position.x + _open_rect.size.x * 0.5 - toast_panel.size.x * 0.5, _open_rect.position.y + 68.0)
	toast_panel.visible = true
	toast_panel.modulate.a = 1.0
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(1.5)
	_toast_tween.tween_property(toast_panel, "modulate:a", 0.0, 0.35)
	_toast_tween.tween_callback(func(): toast_panel.visible = false)

func _hide_tooltip() -> void:
	if map_tip_panel != null:
		map_tip_panel.visible = false

func _update_tooltip(mouse_pos: Vector2) -> void:
	if map_tip_panel == null or state == null or hover_hex.x < 0 or main.is_modal_open():
		_hide_tooltip()
		return
	var bb := _tooltip_bbcode(hover_hex)
	if bb == "":
		_hide_tooltip()
		return
	if bb != _last_tip_bb:
		_last_tip_bb = bb
		map_tip_rich.text = bb
		map_tip_panel.reset_size()
	map_tip_panel.visible = true
	var sz := map_tip_panel.size
	var x := mouse_pos.x + 18.0
	var y := mouse_pos.y + 18.0
	if x + sz.x > size.x - 8.0:
		x = mouse_pos.x - sz.x - 14.0
	if y + sz.y > size.y - 8.0:
		y = size.y - sz.y - 8.0
	x = clampf(x, 8.0, max(8.0, size.x - sz.x - 8.0))
	y = clampf(y, 8.0, max(8.0, size.y - sz.y - 8.0))
	map_tip_panel.position = Vector2(x, y)

func _range_max_text(unit: Dictionary, skill_idx: int) -> String:
	var sk := state.get_skill(unit, skill_idx)
	var rmin := int(sk.range_min)
	var rmax := state.get_skill_range_max(unit, skill_idx)
	if rmin == rmax:
		return str(rmax)
	return "%d-%d" % [rmin, rmax]

func _terrain_bb(pos: Vector2i) -> String:
	var terr := state.terrain_at(pos)
	var ti := GameData.terrain_info(terr)
	var name_col := "#9cb3a7" if terr in ["forest", "hill", "highpoint", "trench", "shallow"] else "#c4c0b2"
	if terr in ["highpoint", "hill", "trench"]:
		name_col = "#d6c8a4"
	var bb := "[color=#d5c4a2][b]%s[/b][/color]\n[color=#a3a395]%s[/color]" % [str(ti.name), str(ti.desc)]
	var node := state.get_node_at(pos)
	if not node.is_empty():
		bb += "\n" + _node_line(node, true)
	return bb

func _owner_name(owner: int) -> String:
	if owner == 0:
		return "中立"
	return GameData.faction_name(owner)

func _owner_color(owner: int) -> String:
	if owner == player_faction:
		return Ui.C_TEAL.to_html(false)
	if owner == 0:
		return "#b9bbb0"
	return Ui.C_RED.to_html(false)

func _node_line(node: Dictionary, with_desc: bool = false) -> String:
	var name_txt := str(GameData.NODE_NAMES[node.kind])
	var oc := _owner_color(int(node.owner))
	var bb := "[color=#d5c4a2][b]%s[/b][/color]  [color=#%s]%s控制[/color]" % [name_txt, oc, _owner_name(int(node.owner))]
	if with_desc:
		bb += "\n[color=#a3a395]%s[/color]" % str(GameData.NODE_DESC[node.kind])
		if int(node.owner) == GameData.NEUTRAL:
			bb += "\n[color=#d5c4a2]需要工兵在相邻格使用「修建采集器」。[/color]"
	return bb

func _hidden_intel_bb(pos: Vector2i) -> String:
	if state.structures.has(state.enemy_core_id):
		var ec: Dictionary = state.structures[state.enemy_core_id]
		if ec.pos == pos:
			return "[color=#c57c6d][b]敌方月辉枢纽[/b][/color]\n[color=#a3a395]情报位置。靠近并进入视野后可查看其状态。[/color]"
	if state.boss_id > 0 and state.units.has(state.boss_id):
		var b: Dictionary = state.units[state.boss_id]
		if b.pos == pos:
			return "[color=#c4ae85][b]敌方统帅[/b][/color]\n[color=#a3a395]情报位置。击败统帅并摧毁核心即可获胜。[/color]"
	var node := state.get_node_at(pos)
	if not node.is_empty() and bool(node.objective):
		return _node_line(node, true) + "\n[color=#777d71]尚未进入视野。[/color]"
	return ""

func _build_invalid_reason(def_id: String, pos: Vector2i) -> String:
	var reason := state.build_disabled_reason(def_id)
	if reason != "":
		return reason
	if state.terrain_at(pos) != "plain":
		return "只能建在空旷的草地上"
	if not state.get_node_at(pos).is_empty():
		return "不能覆盖资源点"
	if state.occupied(pos):
		return "此处已有单位或建筑"
	if not state._in_build_zone(pos):
		return "必须位于己方已完工建筑 3 格范围内"
	if state.would_block_infantry_route(pos):
		return "会切断步兵通路，不能在此建造"
	return "此处无法建造"

func _short_build_info(def: Dictionary) -> String:
	match str(def.get("id", "")):
		"workshop_h": return "步兵/特种兵"
		"heavy_h": return "重装/曲射"
		"tech_h": return "科技研究"
		"turret_h": return "自动炮击"
		"repair_h": return "区域维修"
		"altar_e": return "精灵兵营"
		"grove_e": return "古树兵营"
		"sanctum_e": return "精英/BOSS"
		"tower_e": return "自动攻击"
		"fountain_e": return "范围治疗"
		"bastion_e": return "护盾壁垒"
		"prism_e": return "远程炮台"
	if not def.produces.is_empty():
		return "生产单位"
	return "建筑"

func _structure_spawn_note(st: Dictionary) -> String:
	if bool(st.get("is_spawner", false)):
		return "\n[color=#c57c6d]增援：每 %d 回合一次，剩余 %d 回合[/color]" % [int(st.spawn_every), max(1, int(st.spawn_countdown))]
	return ""

func _unit_tooltip(u: Dictionary, default_basic_preview: bool) -> String:
	var def := state.get_unit_def(u)
	var fcol := Ui.C_TEAL if int(u.faction) == player_faction else Ui.C_RED
	var role_txt := str(def.title)
	var bb := "[color=#%s][b]%s[/b][/color]  [color=#8f9385]%s · %s[/color]\n" % [fcol.to_html(false), str(u.name), role_txt, GameData.role_name(str(u.role))]
	var crew_txt := str(u.get("crew", ""))
	if crew_txt != "":
		bb += "[color=#8f9385]档案：%s[/color]\n" % crew_txt
	if bool(u.is_boss):
		if int(u.id) == int(state.boss_id):
			bb += "[color=#c4ae85]敌方统帅 · 高威胁目标[/color]\n"
		elif int(u.faction) == player_faction:
			bb += "[color=#c4ae85]终极单位 · 高威胁目标[/color]\n"
		else:
			bb += "[color=#c4ae85]Boss 单位 · 高威胁目标[/color]\n"
	bb += "生命 [color=#a3b08b]%d[/color] / %d   [color=#a3a395]行动点 %d / 2[/color]\n" % [int(u.hp), int(u.max_hp), int(u.ap)]
	bb += "[color=#c0bdaf]攻击 %d · 护甲 %d · 移动 %d · 射程 %s · 视野 %d[/color]\n" % [int(u.atk), int(u.armor), int(u.move), _unit_range_str(int(u.range_min), int(u.range_max)), int(u.vision)]
	var rank := state.unit_rank(u)
	var rank_col := "#d5c4a2" if rank >= 2 else "#9b9e91"
	bb += "[color=%s]军衔：%s · 击毁 %d（王牌需 %d）[/color]\n" % [rank_col, state.unit_rank_name(u), int(u.get("xp", 0)), GameData.RANK_ACE_XP]
	var tags := state.unit_status_tags(u)
	if not tags.is_empty():
		bb += "[color=#92a9a1]状态：%s[/color]\n" % "；".join(tags)
	if bool(u.guard):
		bb += "[color=#92a9a1]防御姿态：受到的伤害 -35%[/color]\n"
	bb += "[color=#9b9e91]%s[/color]" % str(def.desc)
	if default_basic_preview and selected_unit_id != 0 and state.units.has(selected_unit_id) and int(u.faction) != player_faction:
		var su: Dictionary = state.units[selected_unit_id]
		var bsk := state.get_skill(su, 0)
		if int(su.ap) >= 1 and state.is_valid_skill_target_at(su, bsk, u.pos, true):
			bb += "\n[color=#d5c4a2]普通攻击预计伤害：%d[/color]" % state.preview_damage(su, bsk, "unit", u)
	var names: Array = []
	var skills: Array = def.skills
	for i in skills.size():
		var sk: Dictionary = skills[i]
		var extra := ""
		if int(sk.ap) != 1:
			extra += " %dAP" % int(sk.ap)
		if int(sk.cd) > 0:
			extra += " 冷却%d" % int(sk.cd)
		if bool(sk.get("ace", false)) and state.is_skill_locked(u, sk):
			extra += "（王牌解锁）"
		names.append("%s%s" % [str(sk.name), extra])
	bb += "\n[color=#868b7d]技能：%s[/color]" % "、".join(names)
	return bb

func _unit_range_str(rmin: int, rmax: int) -> String:
	if rmin == rmax:
		return str(rmax)
	return "%d-%d" % [rmin, rmax]

func _structure_tooltip(st: Dictionary) -> String:
	var def := state.get_structure_def(st)
	var fcol := Ui.C_TEAL if int(st.faction) == player_faction else Ui.C_RED
	var bb := "[color=#%s][b]%s[/b][/color]  [color=#8f9385]%s · %s[/color]\n" % [fcol.to_html(false), str(st.name), _side_cn(int(st.faction)), GameData.faction_name(int(st.faction))]
	bb += "生命 [color=#a3b08b]%d[/color] / %d   [color=#a3a395]护甲 %d[/color]\n" % [int(st.hp), int(st.max_hp), int(st.armor)]
	var st_tags := state.structure_status_tags(st)
	if not st_tags.is_empty():
		bb += "[color=#c4ae85]状态：%s[/color]\n" % "；".join(st_tags)
	bb += "[color=#9b9e91]%s[/color]" % str(def.desc)
	if bool(def.get("is_collector", false)):
		var nd := state.get_node_at(st.pos)
		if not nd.is_empty():
			bb += "\n[color=#a3b08b]采集：%s（%s +%d / 回合）[/color]" % [str(GameData.NODE_NAMES[nd.kind]), _owner_name(int(nd.owner)), int(GameData.NODE_INCOME[nd.kind])]
		if bool(st.under_construction):
			bb += "\n[color=#c4ae85]建造中，完工后开始产出。[/color]"
	elif int(def.get("aura_radius", 0)) > 0:
		bb += "\n[color=#c57c6d]护盾光环：周围 %d 格内的星辉单位受到伤害 -%d%%。[/color]" % [int(def.aura_radius), int(round((1.0 - float(def.aura_damage_mult)) * 100.0))]
	if bool(st.under_construction):
		bb += "\n[color=#c4ae85]建造中：还需 %d 个我方回合完工。[/color]" % int(st.build_left)
	elif not st.queue.is_empty():
		var qnames: Array = []
		for item in st.queue:
			if str(item.get("kind", "unit")) == "tech":
				var td := GameData.get_tech_def(str(item.def_id))
				qnames.append("研究 %s(%d回合)" % [str(td.get("name", "科技")), int(item.turns_left)])
			else:
				var ud := GameData.get_unit_def(str(item.def_id))
				qnames.append("%s(%d回合)" % [str(ud.name), int(item.turns_left)])
		bb += "\n[color=#c4ae85]生产队列：%s[/color]" % "、".join(qnames)
	bb += _structure_spawn_note(st)
	return bb

func _skill_target_tooltip(u: Dictionary, skill: Dictionary, target: Vector2i, valid: bool) -> String:
	var bb := "[color=#d5c4a2][b]【%s】[/b][/color]\n[color=#a3a395]%s[/color]\n" % [str(skill.name), str(skill.desc)]
	if not valid:
		bb += "[color=#868b7d]请点击高亮范围内的有效目标。右键取消。[/color]"
		return bb
	match str(skill.effect):
		"heal":
			var ent := state.get_entity_at(target)
			if not ent.is_empty():
				var te := state.get_entity(str(ent.kind), int(ent.id))
				bb += "[color=#a3b08b]恢复生命：%d（%d → %d）[/color]" % [state.preview_heal(skill, te), int(te.hp), int(te.hp) + state.preview_heal(skill, te)]
		"build_collector":
			var nd := state.get_node_at(target)
			if not nd.is_empty():
				bb += "[color=#a3b08b]在此修建采集器：%s（%s +%d / 回合）[/color]" % [str(GameData.NODE_NAMES[nd.kind]), _owner_name(state.player_faction), int(GameData.NODE_INCOME[nd.kind])]
			bb += "\n[color=#b9b7a8]消耗 %d 合金。采集器建成后即可被敌方攻击。[/color]" % int(skill.get("cost_gears", 0))
		"damage":
			if str(skill.target) == "tile":
				var victims := state.affected_targets_for_preview(u, skill, target)
				if victims.is_empty():
					bb += "[color=#a3a395]范围内没有敌人。[/color]"
				else:
					bb += "[color=#c57c6d]预计命中 %d 个目标：[/color]" % victims.size()
					for v in victims:
						var te2 := state.get_entity(str(v.kind), int(v.id))
						if te2.is_empty():
							continue
						var dmg := state.preview_damage(u, skill, str(v.kind), te2)
						bb += "\n  · %s  预计 -%d（%d → %d）" % [str(te2.name), dmg, int(te2.hp), max(0, int(te2.hp) - dmg)]
			else:
				var ent2 := state.get_entity_at(target)
				if not ent2.is_empty():
					var te3 := state.get_entity(str(ent2.kind), int(ent2.id))
					if not te3.is_empty():
						var dmg2 := state.preview_damage(u, skill, str(ent2.kind), te3)
						bb += "[color=#cc9a6d]预计伤害：%d（%d → %d）[/color]" % [dmg2, int(te3.hp), max(0, int(te3.hp) - dmg2)]
						if int(te3.hp) - dmg2 <= 0:
							bb += "\n[color=#d5c4a2]此次攻击足以击毁目标。[/color]"
	return bb

func _side_cn(faction: int) -> String:
	return "我方" if faction == player_faction else "敌方"

func _tooltip_bbcode(pos: Vector2i) -> String:
	var vis := state.is_visible(pos)
	var exp := bool(state.explored[pos.y][pos.x]) if state.in_bounds(pos) else false
	if not vis and not exp and commander_mode == "":
		var intel := _hidden_intel_bb(pos)
		if intel != "":
			return intel
		return "[color=#a3a395][b]未探索区域[/b][/color]\n[color=#777d71]派部队靠近以获取情报。[/color]"
	if commander_mode == "radar":
		return "[color=#d5c4a2][b]雷达扫描[/b][/color]\n[color=#9db4a8]左键点击此处部署[/color]，揭示该格周围半径 %d 格内的视野，持续 %d 个我方回合。\n[color=#868b7d]右键或 Esc 取消。[/color]" % [BattleState.RADAR_RADIUS, BattleState.RADAR_LAST_TURNS]
	if commander_mode == "final":
		var fvalid := state.get_final_solution_targets().has(pos)
		var fbb := "[color=#d5c4a2][b]最终方案 · 泰坦投放[/b][/color]\n"
		if fvalid:
			fbb += "[color=#9db4a8]左键点击此处投放泰坦。[/color]\n"
		else:
			fbb += "[color=#c57c6d]只能选择轨道科技中心 6 格内、当前可见且未被占据的空地。[/color]\n"
		fbb += "[color=#868b7d]右键或 Esc 取消。[/color]"
		return fbb
	if commander_mode == "artillery":
		var victims := state.artillery_victims(pos)
		var abb := "[color=#d5c4a2][b]炮火支援[/b][/color]\n"
		if not vis:
			return abb + "[color=#c57c6d]只能瞄准当前可见区域。[/color]"
		if victims.is_empty():
			return abb + "[color=#c57c6d]此处覆盖范围内没有可见的敌方目标。[/color]"
		abb += "[color=#9db4a8]覆盖中心及周围 %d 格，发现 %d 个目标。[/color]\n" % [BattleState.ARTILLERY_RADIUS, victims.size()]
		abb += "[color=#868b7d]对单位基础伤害 %d，对建筑基础伤害 %d，再按装甲减免。左键确认，右键取消。[/color]" % [BattleState.ARTILLERY_UNIT_DAMAGE, BattleState.ARTILLERY_STRUCTURE_DAMAGE]
		return abb
	var ent := state.get_entity_at(pos)
	var ent_visible := false
	if not ent.is_empty():
		ent_visible = int(ent.faction) == player_faction or vis
		if ent_visible and str(ent.kind) == "unit" and int(ent.faction) != player_faction:
			var eunit := state.get_entity("unit", int(ent.id))
			if not eunit.is_empty() and state.unit_hidden_from_faction(eunit, player_faction):
				ent_visible = false
	# 建造模式
	if build_def_id != "":
		var def := GameData.get_structure_def(build_def_id)
		var ok := state.can_build_at(build_def_id, pos)
		var bb := "[color=#d5c4a2][b]建造：%s[/b][/color]\n" % str(def.name)
		bb += "[color=#a3a395]消耗：%s，%d 回合完工。[/color]\n" % [_cost_text(int(def.cost_gears), int(def.cost_aether)), 1 + int(def.build_turns)]
		if ok:
			bb += "[color=#a3b08b]可以在此建造。左键确认，右键取消。[/color]"
		else:
			bb += "[color=#c57c6d]无法建造：%s。[/color]" % _build_invalid_reason(build_def_id, pos)
		bb += "\n[color=#868b7d]%s[/color]" % str(GameData.terrain_info(state.terrain_at(pos)).name)
		return bb
	# 技能瞄准
	if target_skill_idx >= 0 and selected_unit_id != 0 and state.units.has(selected_unit_id):
		var u: Dictionary = state.units[selected_unit_id]
		var sk := state.get_skill(u, target_skill_idx)
		if not sk.is_empty():
			var valid := state.is_valid_skill_target_at(u, sk, pos, true)
			return _skill_target_tooltip(u, sk, pos, valid)
	# 普通查看
	if ent_visible:
		if str(ent.kind) == "unit":
			return _unit_tooltip(state.units[int(ent.id)], true)
		else:
			return _structure_tooltip(state.structures[int(ent.id)])
	var bb2 := _terrain_bb(pos)
	var lm := state.landmark_at(pos)
	if not lm.is_empty():
		bb2 = "[color=#d5c4a2][b]地标 · %s[/b][/color]\n[color=#9db4a8]%s[/color]\n\n%s" % [str(lm.get("name", "")), str(lm.get("desc", "")), bb2]
	if not vis:
		bb2 += "\n[color=#777d71]（已探索，当前不在视野内）[/color]"
	return bb2

func _cost_text(gears: int, aether: int) -> String:
	var parts: Array = []
	if gears > 0:
		parts.append("%d 合金" % gears)
	if aether > 0:
		parts.append("%d 能源" % aether)
	if parts.is_empty():
		return "无"
	return " + ".join(parts)

# ---------------------------------------------------------------------------
# 目标与悬停高亮
# ---------------------------------------------------------------------------

func _rebuild_highlights() -> void:
	_highlight_reachable = []
	_highlight_targets = []
	_highlight_build = []
	_reach = {}
	_target_color = "red"
	if state.phase != BattleState.PHASE_PLAYER:
		return
	if commander_mode == "radar":
		_target_color = "gold"
		return
	if commander_mode == "final":
		_highlight_targets = state.get_final_solution_targets()
		_target_color = "gold"
		return
	if commander_mode == "artillery":
		_highlight_targets = state.get_artillery_centers()
		_target_color = "gold"
		return
	if build_def_id != "":
		_highlight_build = state.get_valid_build_tiles(build_def_id)
		return
	if target_skill_idx >= 0 and selected_unit_id != 0 and state.units.has(selected_unit_id):
		var u: Dictionary = state.units[selected_unit_id]
		var sk := state.get_skill(u, target_skill_idx)
		if not sk.is_empty():
			_highlight_targets = state.get_valid_skill_targets(u, target_skill_idx, true)
			if str(sk.target) == "enemy":
				_target_color = "red"
			elif str(sk.target) == "ally":
				_target_color = "green"
			else:
				_target_color = "gold"
		return
	if selected_unit_id != 0 and state.units.has(selected_unit_id):
		var u2: Dictionary = state.units[selected_unit_id]
		if int(u2.ap) > 0 and not bool(u2.get("moved", false)):
			_reach = state.get_reachable(u2)
			# 过滤掉被占据的终点：战术无人机可以穿行，但不能停在单位或建筑上。
			for p in state.get_move_destinations(u2):
				_highlight_reachable.append(p)

func _tiles_in_radius(center: Vector2i, radius: int) -> Array:
	var out: Array = []
	for r in range(center.y - radius, center.y + radius + 1):
		for c in range(center.x - radius, center.x + radius + 1):
			var p := Vector2i(c, r)
			if state.in_bounds(p) and BattleState.hex_distance(center, p) <= radius:
				out.append(p)
	return out

func _update_interaction() -> void:
	if world == null or state == null:
		return
	var data := {
		"selected_unit": selected_unit_id, "selected_structure": selected_structure_id,
		"reachable": _highlight_reachable, "targets": _highlight_targets,
		"target_color": _target_color, "build_tiles": _highlight_build,
		"hover": Vector2i(-1, -1), "hover_kind": "none",
		"hover_entity_kind": "", "hover_entity_id": 0
	}
	var h := hover_hex
	if state.in_bounds(h):
		data.hover = h
		var ent := state.get_entity_at(h)
		var vis := state.is_visible(h)
		var ent_visible := not ent.is_empty() and (int(ent.faction) == player_faction or vis)
		if ent_visible and str(ent.kind) == "unit" and int(ent.faction) != player_faction:
			var hidden_u := state.get_entity("unit", int(ent.id))
			if not hidden_u.is_empty() and state.unit_hidden_from_faction(hidden_u, player_faction):
				ent_visible = false
		if ent_visible:
			data.hover_entity_kind = str(ent.kind)
			data.hover_entity_id = int(ent.id)
		if commander_mode == "radar":
			data.hover_kind = "tile_target"
		elif commander_mode == "final":
			if _highlight_targets.has(h):
				data.hover_kind = "tile_target"
			else:
				data.hover_kind = "none"
		elif commander_mode == "artillery":
			if _highlight_targets.has(h):
				data.hover_kind = "tile_target"
				data["aoe_tiles"] = _tiles_in_radius(h, BattleState.ARTILLERY_RADIUS)
				data["aoe_center"] = h
			else:
				data.hover_kind = "none"
		elif build_def_id != "":
			data.hover_kind = "build_valid" if _highlight_build.has(h) else "build_invalid"
		elif target_skill_idx >= 0 and selected_unit_id != 0 and state.units.has(selected_unit_id):
			var u: Dictionary = state.units[selected_unit_id]
			var sk := state.get_skill(u, target_skill_idx)
			if not sk.is_empty() and _highlight_targets.has(h):
				data.hover_kind = "enemy" if str(sk.target) == "enemy" else ("ally" if str(sk.target) == "ally" else "tile_target")
				if str(sk.effect) == "pierce_line":
					var line := BattleState.hex_line(u.pos, h)
					var line_preview: Array = []
					for i in range(1, min(line.size(), int(sk.get("line_max", 5)) + 1)):
						line_preview.append(line[i])
					data["aoe_tiles"] = line_preview
					data["aoe_center"] = h
				elif str(sk.target) == "tile":
					var aoe_tiles := _tiles_in_radius(h, int(sk.radius))
					data["aoe_tiles"] = aoe_tiles
					data["aoe_center"] = h
			else:
				data.hover_kind = "none"
		else:
			if selected_unit_id != 0 and state.units.has(selected_unit_id) and _highlight_reachable.has(h):
				data.hover_kind = "reachable"
				var su: Dictionary = state.units[selected_unit_id]
				if not _reach.is_empty():
					data["path"] = state.build_move_path(su, h, _reach)
			elif ent_visible:
				if selected_unit_id != 0 and state.units.has(selected_unit_id) and int(ent.faction) != player_faction and vis:
					var su2: Dictionary = state.units[selected_unit_id]
					var bsk := state.get_skill(su2, 0)
					if not bsk.is_empty() and str(bsk.target) != "self" and state.skill_is_attack(bsk) and int(su2.ap) >= int(bsk.ap) and state.is_valid_skill_target_at(su2, bsk, h, true):
						data.hover_kind = "enemy"
					else:
						data.hover_kind = "inspect"
				else:
					data.hover_kind = "inspect"
			else:
				data.hover_kind = "none"
	world.set_interaction(data)

# ---------------------------------------------------------------------------
# HUD 刷新
# ---------------------------------------------------------------------------

func _refresh_hud() -> void:
	if state == null or not _layout_ready:
		return
	_validate_selection()
	_refresh_top()
	_refresh_commander()
	_refresh_left()
	_refresh_right()
	_rebuild_highlights()
	_refresh_dock()
	_update_interaction()
	# 视野变化后立刻刷新战争迷雾缓存，而不是等待下一次定时检查。
	if world != null:
		world.refresh_static_overlay()
	if not main.is_modal_open():
		_update_tooltip(get_viewport().get_mouse_position())
	else:
		_hide_tooltip()

func _refresh_commander() -> void:
	if commander_bar == null:
		return
	cp_label.text = "指挥点 %d/%d" % [int(state.command_points), int(state.max_command_points)]
	var playable: bool = state.phase == BattleState.PHASE_PLAYER and not _busy
	radar_btn.disabled = not playable
	artillery_btn.disabled = not playable
	final_btn.disabled = not playable
	var rtxt := "雷达扫描 %d点" % BattleState.RADAR_COST
	if int(state.radar_cd) > 0:
		rtxt = "雷达扫描 %d回合" % int(state.radar_cd)
	elif commander_mode == "radar":
		rtxt = "◆ 雷达扫描"
	radar_btn.text = rtxt
	var atxt := "炮火支援 %d点" % BattleState.ARTILLERY_COST
	if int(state.artillery_cd) > 0:
		atxt = "炮火支援 %d回合" % int(state.artillery_cd)
	elif commander_mode == "artillery":
		atxt = "◆ 炮火支援"
	artillery_btn.text = atxt
	var ftxt := "最终方案"
	if not state.has_tech("tech_final"):
		ftxt = "最终方案·未解锁"
	elif not state.has_completed_structure(BattleState.TECH_CENTER_ID, player_faction):
		ftxt = "最终方案·无中心"
	elif state.titan_alive():
		ftxt = "泰坦已部署"
	if commander_mode == "final":
		ftxt = "◆ 最终方案"
	final_btn.text = ftxt
	var rreason := state.commander_disabled_reason(BattleState.COMMANDER_RADAR)
	var areason := state.commander_disabled_reason(BattleState.COMMANDER_ARTILLERY)
	var freason := state.commander_disabled_reason(BattleState.COMMANDER_FINAL)
	var fcost: Dictionary = GameData.FINAL_SOLUTION_COST
	radar_btn.tooltip_text = "雷达扫描\n消耗 1 指挥点 · 冷却 3 回合\n揭示目标周围半径 4 格内的视野，持续 %d 个我方回合；结束后当地只保留已探索地形，敌方单位会重新隐入战争迷雾。\n当前：%s" % [BattleState.RADAR_LAST_TURNS, rreason if rreason != "" else "可以部署"]
	artillery_btn.tooltip_text = "炮火支援\n消耗 2 指挥点 · 冷却 4 回合\n炮击一块可见区域，对中心及周围 1 格的敌人造成伤害（对单位基础 %d，对建筑基础 %d，再按装甲减免；对建筑有明显加成）。\n当前：%s" % [BattleState.ARTILLERY_UNIT_DAMAGE, BattleState.ARTILLERY_STRUCTURE_DAMAGE, areason if areason != "" else "可以呼叫"]
	final_btn.tooltip_text = "最终方案 · 泰坦投放\n消耗 %d 合金、%d 能源，不消耗指挥点\n先研究「最终方案」，并确保轨道科技中心仍在运转；同一时间只能有一台泰坦。\n点击科技中心 6 格内的可见空地，投放终极单位泰坦。\n当前：%s" % [int(fcost.gears), int(fcost.aether), freason if freason != "" else "可以呼叫"]
	if commander_mode == "radar":
		commander_hint.text = "点击任意格部署雷达 · 右键取消"
	elif commander_mode == "artillery":
		commander_hint.text = "点击高亮区域呼叫炮击 · 右键取消"
	elif commander_mode == "final":
		commander_hint.text = "点击科技中心 6 格内的可见空地投放泰坦 · 右键取消"
	elif state.phase != BattleState.PHASE_PLAYER:
		commander_hint.text = ""
	elif int(state.radar_pos.x) >= 0 and int(state.turn) <= int(state.radar_until_turn):
		var radar_left := max(1, int(state.radar_until_turn) - int(state.turn) + 1)
		commander_hint.text = "雷达扫描生效中 · 剩余 %d 个我方回合" % radar_left
	else:
		commander_hint.text = "每回合 +1 指挥点"
	commander_bar.reset_size()

func _refresh_top() -> void:
	turn_label.text = "第 %d 回合" % state.turn
	match state.phase:
		BattleState.PHASE_PLAYER:
			phase_label.text = "我方行动"
			phase_label.add_theme_color_override("font_color", Ui.C_TEAL)
		BattleState.PHASE_ENEMY:
			phase_label.text = "敌方行动"
			phase_label.add_theme_color_override("font_color", Ui.C_RED)
		BattleState.PHASE_VICTORY:
			phase_label.text = "作战胜利"
			phase_label.add_theme_color_override("font_color", Ui.C_GOLD_BRIGHT)
		_:
			phase_label.text = "作战失败"
			phase_label.add_theme_color_override("font_color", Ui.C_RED)
	gear_value.text = "%d" % state.gears
	aether_value.text = "%d" % state.aether
	gear_caption.text = "合金  +%d/回合" % state.income_gears
	aether_caption.text = "能源  +%d/回合" % state.income_aether
	pop_value.text = "%d / %d" % [state.pop_used(player_faction), state.pop_cap]

func _refresh_left() -> void:
	for c in left_panel.get_children():
		left_panel.remove_child(c)
		c.queue_free()
	var v := Ui.vbox(7)
	left_panel.add_child(v)
	var head := Ui.hbox(6)
	v.add_child(head)
	head.add_child(Ui.label("作战编队", 15, Ui.C_GOLD_BRIGHT, "semibold"))
	head.add_child(Ui.spacer())
	head.add_child(Ui.label("人口 %d/%d" % [state.pop_used(player_faction), state.pop_cap], 11, Ui.C_MUTED))
	var tabs := Ui.hbox(4)
	v.add_child(tabs)
	var unit_count := state.get_player_units().size()
	var struct_count := state.get_player_structures().size()
	var tab_u := Ui.button("部队  %d" % unit_count, "tab", 13, Vector2(0, 32))
	tab_u.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Ui.set_tab_style(tab_u, left_tab == "units")
	tab_u.pressed.connect(_on_tab_pressed.bind("units"))
	tabs.add_child(tab_u)
	var tab_b := Ui.button("基地  %d" % struct_count, "tab", 13, Vector2(0, 32))
	tab_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Ui.set_tab_style(tab_b, left_tab == "buildings")
	tab_b.pressed.connect(_on_tab_pressed.bind("buildings"))
	tabs.add_child(tab_b)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(scroll)
	var list := Ui.vbox(5)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	if left_tab == "units":
		var arr := state.get_player_units()
		if arr.is_empty():
			var empty := Ui.label("暂无部队。选中前线指挥中心，生产侦察兵、工兵、医疗无人机或建造步兵营房。", 12, Ui.C_DIM)
			empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			list.add_child(empty)
		for u in arr:
			var card := RosterCard.new()
			var is_sel := int(u.id) == selected_unit_id
			card.configure("unit", state, player_faction, int(u.id), is_sel)
			card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			card.tooltip_text = _unit_tooltip(u, false)
			card.card_pressed.connect(_on_card_pressed)
			list.add_child(card)
	else:
		var sarr := state.get_player_structures()
		for st in sarr:
			var card2 := RosterCard.new()
			card2.configure("structure", state, player_faction, int(st.id), int(st.id) == selected_structure_id)
			card2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			card2.tooltip_text = _structure_tooltip(st)
			card2.card_pressed.connect(_on_card_pressed)
			list.add_child(card2)

func _refresh_right() -> void:
	for c in objective_holder.get_children():
		objective_holder.remove_child(c)
		c.queue_free()
	var r := Ui.rich(_objective_bbcode(), 14, Ui.C_TEXT)
	r.custom_minimum_size = Vector2(240, 0)
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	objective_holder.add_child(r)
	log_view.text = _log_bbcode()

func _objective_bbcode() -> String:
	var mode := str(state.mission.objective)
	var bb := "[color=#d5c4a2][b]%s[/b][/color]\n" % GameData.objective_title(state.mission)
	if mode == GameData.OBJ_DESTROY_CORE:
		if state.structures.has(state.enemy_core_id):
			bb += "[color=#c57c6d]◆ 敌方月辉枢纽：仍在运作[/color]\n"
		else:
			bb += "[color=#a3b08b]◆ 敌方月辉枢纽：已摧毁[/color]\n"
		bb += "[color=#c0bdaf]◆ 我方前线指挥中心：%s[/color]" % ("安全" if state.structures.has(state.player_core_id) else "已失守")
		var prog := state.narrative_progress()
		if int(prog.total) > 0:
			if str(prog.next) == "":
				bb += "\n[color=#a3b08b]地标 %d/%d · 已抵达月辉枢纽[/color]" % [int(prog.seen), int(prog.total)]
			else:
				bb += "\n[color=#868b7d]地标 %d/%d · 当前位置：%s · 下一站：%s[/color]" % [int(prog.seen), int(prog.total), str(prog.last), str(prog.next)]
		if bool(state.mission.extra_barracks):
			bb += "\n[color=#868b7d]敌方咏星祭坛与星穹圣所会持续增援，城东还部署着星辉壁垒与月棱重炮台。[/color]"
		if int(state.mission.get("enemy_colossus_turn", -1)) > 0:
			bb += "\n[color=#868b7d]星穹圣所将在第 %d 回合启动星穹巨像；它可被直接爆破或集火摧毁。[/color]" % int(state.mission.enemy_colossus_turn)
		bb += "\n[color=#868b7d]派工兵到资源点旁修建采集器；步兵拆建筑效率很低，请用炮手、坦克、黑狐、泰坦或炮火支援。[/color]"
	elif mode == GameData.OBJ_HOLD_NODES:
		var owned := state.owned_objective_nodes(player_faction)
		var need := int(state.hold_needed)
		var cnt := int(state.hold_count)
		var tgt := int(state.hold_target)
		var oc := "#a3b08b" if owned >= need else "#c0bdaf"
		bb += "[color=%s]◆ 已控制资源点：%d / %d（需要 %d）[/color]\n" % [oc, owned, state.objective_node_count(), need]
		bb += "[color=#d5c4a2]◆ 守住进度：%d / %d 回合[/color]\n" % [cnt, tgt]
		if owned >= need:
			bb += "[color=#c57c6d]已满足控制条件！撑过敌方反扑即可推进进度。[/color]"
		else:
			bb += "[color=#c57c6d]还需占领 %d 处资源点。[/color]" % (need - owned)
		bb += "\n[color=#868b7d]在每个我方回合开始时结算。敌方兵营：%d 座[/color]" % _enemy_barracks_alive()
	else:
		var btxt := "已击败" if state.boss_defeated else "仍存活"
		var bcol := "#a3b08b" if state.boss_defeated else "#c57c6d"
		var ctxt := "已摧毁" if not state.structures.has(state.enemy_core_id) else "仍在运作"
		var ccol := "#a3b08b" if not state.structures.has(state.enemy_core_id) else "#c57c6d"
		bb += "[color=%s]◆ 敌方统帅：%s[/color]\n" % [bcol, btxt]
		bb += "[color=%s]◆ 敌方指挥核心：%s[/color]\n" % [ccol, ctxt]
		bb += "[color=#c57c6d]◆ 我方前线指挥中心：%s[/color]\n" % ("安全" if state.structures.has(state.player_core_id) else "已失守")
		bb += "[color=#868b7d]两个目标全部完成才能获胜。敌方兵营：%d 座[/color]" % _enemy_barracks_alive()
	return bb

func _enemy_barracks_alive() -> int:
	var n := 0
	for st in state.structures.values():
		if int(st.faction) == state.enemy_faction and bool(st.get("is_spawner", false)):
			n += 1
	return n

func _log_bbcode() -> String:
	var tone_colors := {
		"turn": "#d5c4a2", "player": "#9db4a8", "enemy": "#c57c6d", "good": "#a3b08b",
		"bad": "#b4685a", "gold": "#d5c4a2", "info": "#a3a395", "capture": "#d5c4a2"
	}
	var lines: Array = []
	var start := max(0, state.logs.size() - 24)
	for i in range(start, state.logs.size()):
		var entry: Dictionary = state.logs[i]
		var tone := str(entry.get("tone", "info"))
		var col := str(tone_colors.get(tone, "#a3a395"))
		var txt := str(entry.text)
		lines.append("[color=%s]%s[/color]" % [col, txt])
	return "\n".join(lines)

func _skill_button_text(u: Dictionary, idx: int) -> String:
	var sk := state.get_skill(u, idx)
	var is_ace := bool(sk.get("ace", false))
	var locked := state.is_skill_locked(u, sk)
	var line1 := ("★ " if is_ace else "") + str(sk.name)
	var ap_txt := "%d 行动点" % int(sk.ap)
	var cd := int(state.units[int(u.id)].cooldowns[idx])
	var line3 := ""
	if locked:
		ap_txt = "王牌技能 · 未解锁"
		line3 = "击毁 %d/%d 晋升王牌" % [min(int(u.get("xp", 0)), GameData.RANK_ACE_XP), GameData.RANK_ACE_XP]
	else:
		if int(sk.cd) > 0:
			if cd > 0:
				ap_txt += " · 冷却 %d" % cd
			else:
				ap_txt += " · 冷却 %d" % int(sk.cd)
		match str(sk.effect):
			"heal":
				line3 = "恢复 %d · 射程 %s" % [int(round(float(sk.power))), _range_max_text(u, idx)]
			"guard":
				line3 = "减伤 35% · 自身"
			"build_collector":
				line3 = "建造采集器 · %d 合金" % int(sk.get("cost_gears", 0))
			"build_bridge":
				line3 = "相邻水面 · %d 合金" % int(sk.get("cost_gears", 0))
			"demolish_structure":
				line3 = "直接摧毁建筑 · %d 合金" % int(sk.get("cost_gears", 0))
			"emp":
				line3 = "半径 %d · 压制 1 回合" % int(sk.radius)
			"delayed_barrage":
				line3 = "下回合落下 · 半径 %d" % int(sk.radius)
			"pierce_line":
				line3 = "直线 5 格 · 伤害 %d%%" % int(round(float(sk.power) * 100.0))
			"summon":
				line3 = "召唤 %d 名 · 自身周围" % int(sk.get("summon_count", 1))
			"vanish":
				line3 = "立刻隐匿 · 需无敌人贴身"
			_:
				var pct := int(round(float(sk.power) * 100.0))
				if str(sk.target) == "tile":
					line3 = "范围 %d%% · 半径 %d" % [pct, int(sk.radius)]
				elif str(sk.target) == "self":
					line3 = "周围 %d 格 · %d%%" % [int(sk.radius), pct]
				else:
					line3 = "伤害 %d%% · 射程 %s" % [pct, _range_max_text(u, idx)]
	return "%s\n%s\n%s" % [line1, ap_txt, line3]

func _skill_tooltip_text(u: Dictionary, idx: int) -> String:
	var sk := state.get_skill(u, idx)
	var reason := state.skill_disabled_reason(u, idx)
	var txt := "%s\n%s\n消耗 %d 行动点" % [str(sk.name), str(sk.desc), int(sk.ap)]
	if int(sk.cd) > 0:
		txt += " · 冷却 %d 回合" % int(sk.cd)
	if int(sk.get("cost_gears", 0)) > 0:
		txt += " · %d 合金" % int(sk.get("cost_gears", 0))
	if bool(sk.get("ace", false)):
		txt = "王牌技能（击毁 3 个敌方单位后解锁）\n" + txt
	if reason != "":
		txt += "\n[当前无法使用：%s]" % reason
	return txt

func _short_cost_text(gears: int, aether: int) -> String:
	var parts: Array = []
	if gears > 0:
		parts.append("%d合" % gears)
	if aether > 0:
		parts.append("%d能" % aether)
	if parts.is_empty():
		return "免费"
	return "+".join(parts)

func _make_action_button(text: String, tip: String, disabled: bool, cb: Callable) -> Button:
	var b := Ui.button(text, "action", 12, Vector2(102, 76))
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.tooltip_text = tip
	b.disabled = disabled
	b.pressed.connect(cb)
	return b

func _refresh_dock() -> void:
	for c in action_buttons.get_children():
		action_buttons.remove_child(c)
		c.queue_free()
	for c in action_footer.get_children():
		action_footer.remove_child(c)
		c.queue_free()
	# 选中信息
	if selected_unit_id != 0 and state.units.has(selected_unit_id):
		selection_card.set_unit(state, selected_unit_id)
	elif selected_structure_id != 0 and state.structures.has(selected_structure_id):
		selection_card.set_structure(state, selected_structure_id)
	else:
		selection_card.clear(state)
	# 结束回合按钮
	var can_end := state.phase == BattleState.PHASE_PLAYER and not _busy
	end_turn_button.disabled = not can_end
	if state.phase == BattleState.PHASE_PLAYER:
		var ready := 0
		for u in state.get_player_units():
			if int(u.ap) > 0:
				ready += 1
		end_turn_hint.text = "可行动单位 %d" % ready if ready > 0 else "所有单位已待命"
	elif state.phase == BattleState.PHASE_ENEMY:
		end_turn_hint.text = "敌方行动中…"
	else:
		end_turn_hint.text = ""
	# 阶段：敌方
	if state.phase == BattleState.PHASE_ENEMY:
		action_title.text = "敌方回合"
		action_hint.text = "正在结算敌方行动，请稍候…"
		var wait := Ui.label("敌方部队正在调动。你可以平移地图观察战局。", 14, Ui.C_MUTED)
		action_buttons.add_child(wait)
		return
	if state.phase != BattleState.PHASE_PLAYER:
		action_title.text = "战斗结束"
		action_hint.text = "查看战果"
		return
	# 指挥官技能瞄准模式
	if commander_mode != "":
		action_title.text = "战术指挥"
		var cname := "雷达扫描" if commander_mode == "radar" else ("炮火支援" if commander_mode == "artillery" else "最终方案")
		action_hint.text = "%s · 右键取消" % cname
		var ccancel := Ui.button("取消瞄准  [右键]", "secondary", 14, Vector2(170, 44))
		ccancel.pressed.connect(_cancel_modes_and_refresh)
		action_buttons.add_child(ccancel)
		if commander_mode == "radar":
			action_footer.add_child(Ui.label("点击地图上任意位置部署雷达，揭示目标周围半径 %d 格的视野，持续 %d 个我方回合。" % [BattleState.RADAR_RADIUS, BattleState.RADAR_LAST_TURNS], 12, Ui.C_MUTED))
		elif commander_mode == "artillery":
			action_footer.add_child(Ui.label("点击金色高亮的中心格呼叫轨道炮击；红色预览为覆盖范围。", 12, Ui.C_MUTED))
		else:
			action_footer.add_child(Ui.label("点击金色高亮格投放泰坦：必须位于轨道科技中心 6 格内、当前可见且未被占据。", 12, Ui.C_MUTED))
		return
	# 建造模式
	if build_def_id != "":
		var def := GameData.get_structure_def(build_def_id)
		action_title.text = "基地建设"
		action_hint.text = "放置【%s】· 右键取消" % str(def.name)
		var cancel := Ui.button("取消建造  [右键]", "secondary", 14, Vector2(160, 44))
		cancel.pressed.connect(_cancel_modes_and_refresh)
		action_buttons.add_child(cancel)
		action_footer.add_child(Ui.label("点击绿色高亮格放置建筑；建筑将在下个我方回合开始时完工。", 12, Ui.C_MUTED))
		return
	# 技能瞄准模式
	if target_skill_idx >= 0 and selected_unit_id != 0 and state.units.has(selected_unit_id):
		var u: Dictionary = state.units[selected_unit_id]
		var sk := state.get_skill(u, target_skill_idx)
		if not sk.is_empty():
			action_title.text = "选择目标"
			action_hint.text = "【%s】· 右键取消" % str(sk.name)
			_add_unit_skill_buttons(u, false)
			var target_tip := "点击高亮范围内的有效目标；再次点击同名技能也可以取消。"
			if str(sk.target) == "node":
				target_tip = "点击金色高亮的资源点，工兵会在那里修建采集器；右键取消。"
			var tip := Ui.label(target_tip, 12, Ui.C_MUTED)
			action_footer.add_child(tip)
			return
		_clear_modes()
	# 普通模式：选中单位
	if selected_unit_id != 0 and state.units.has(selected_unit_id):
		var u2: Dictionary = state.units[selected_unit_id]
		var udef := state.get_unit_def(u2)
		action_title.text = "行动"
		action_hint.text = "选择技能，或点击高亮格移动"
		_add_unit_skill_buttons(u2, true)
		if bool(udef.get("cannot_attack", false)):
			action_footer.add_child(Ui.label("电子鸟无法攻击。静止不动时隐身，只有敌人靠近 1 格内才会显形；每次移动都会暂时暴露。", 12, Ui.C_MUTED))
		elif bool(u2.get("channeling", false)):
			action_footer.add_child(Ui.label("正在引导曲射炮火，炮弹将在下个回合开始落到目标区域；引导期间不能移动，并且本回合不能再次攻击。", 12, Ui.C_GOLD_BRIGHT))
		elif int(u2.ap) <= 0:
			action_footer.add_child(Ui.label("该单位本回合的行动点已耗尽。", 12, Ui.C_MUTED))
		elif bool(u2.get("moved", false)):
			action_footer.add_child(Ui.label("本回合已移动；仍可攻击或使用技能，但不能再次移动。", 12, Ui.C_MUTED))
		else:
			action_footer.add_child(Ui.label("每回合只能移动一次；移动后仍可攻击或使用技能。", 12, Ui.C_MUTED))
			if int(udef.get("attack_limit", 2)) <= 1:
				action_footer.add_child(Ui.label("该单位每回合只能发动一次攻击。", 12, Ui.C_MUTED))
		return
	# 普通模式：选中建筑
	if selected_structure_id != 0 and state.structures.has(selected_structure_id):
		var st: Dictionary = state.structures[selected_structure_id]
		var sdef := state.get_structure_def(st)
		if bool(sdef.get("is_collector", false)):
			var nd := state.get_node_at(st.pos)
			action_title.text = "资源采集器"
			action_hint.text = "我方回合开始时结算资源"
			var cl := Ui.label("每回合产出：%s +%d。" % [str(GameData.NODE_NAMES.get(str(nd.get("kind", "")), "资源")), int(GameData.NODE_INCOME.get(str(nd.get("kind", "")), 0))], 14, Ui.C_TEXT)
			action_buttons.add_child(cl)
			action_footer.add_child(Ui.label("采集器是敌方游击部队的优先目标。工兵可以在其他中立资源点继续修建采集器。", 12, Ui.C_MUTED))
			return
		if bool(st.under_construction):
			action_title.text = "施工中"
			action_hint.text = "还需 %d 个我方回合完工" % int(st.build_left)
			var wl := Ui.label("这座建筑将在下个我方回合开始时投入使用。", 14, Ui.C_MUTED)
			action_buttons.add_child(wl)
			return
		var has_research: bool = not sdef.get("researches", []).is_empty()
		if bool(sdef.is_core):
			action_title.text = "生产与建设"
			action_hint.text = "生产部队，或建造新的基地建筑"
		elif has_research:
			action_title.text = "生产与研究"
			action_hint.text = "生产高科技单位，或研究新科技"
		else:
			action_title.text = "生产"
			action_hint.text = "选择单位开始生产"
		var produced_any := false
		for def_id in sdef.produces:
			var ud := GameData.get_unit_def(str(def_id))
			if ud.is_empty():
				continue
			produced_any = true
			var reason := state.production_disabled_reason(selected_structure_id, str(def_id))
			var cost := _cost_text(int(ud.cost_gears), int(ud.cost_aether))
			var txt := "%s\n%s\n人口%d · %d回合" % [str(ud.name), cost, int(ud.pop), int(ud.build_turns)]
			var tip := "%s\n%s\n消耗：%s · 人口 %d · 生产 %d 回合" % [str(ud.name), str(ud.desc), cost, int(ud.pop), int(ud.build_turns)]
			if str(ud.get("require_tech", "")) != "":
				tip += "\n科技需求：%s" % GameData.tech_unlock_name(str(ud.get("require_tech", "")))
			if int(ud.get("start_rank", 0)) >= 2:
				tip += "\n该单位出生即为王牌。"
			if reason != "":
				tip += "\n[当前无法生产：%s]" % reason
			action_buttons.add_child(_make_action_button(txt, tip, reason != "", _on_produce_pressed.bind(str(def_id))))
		if has_research:
			for tech_id_v in sdef.get("researches", []):
				var tech_id := str(tech_id_v)
				var tdef := GameData.get_tech_def(tech_id)
				if tdef.is_empty():
					continue
				var treason := state.tech_disabled_reason(selected_structure_id, tech_id)
				var tcost := _cost_text(int(tdef.get("cost_gears", 0)), int(tdef.get("cost_aether", 0)))
				var tcompact := _short_cost_text(int(tdef.get("cost_gears", 0)), int(tdef.get("cost_aether", 0)))
				var ttxt := ""
				if state.has_tech(tech_id):
					ttxt = "%s\n已完成\n%s" % [str(tdef.name), "✓ 已研究"]
				else:
					ttxt = "%s\n%s\n研究 %d回合" % [str(tdef.name), tcompact, int(tdef.get("turns", 1))]
				var ttip := "%s\n%s\n消耗：%s · 研究 %d 回合" % [str(tdef.name), str(tdef.get("desc", "")), tcost, int(tdef.get("turns", 1))]
				var reqs: Array = tdef.get("requires", [])
				if not reqs.is_empty():
					var rnames: Array = []
					for req in reqs:
						rnames.append(GameData.tech_unlock_name(str(req)))
					ttip += "\n前置科技：%s" % "、".join(rnames)
				if treason != "":
					ttip += "\n[当前无法研究：%s]" % treason
				action_buttons.add_child(_make_action_button(ttxt, ttip, treason != "", _on_research_pressed.bind(tech_id)))
		if bool(sdef.is_core):
			for bdef_id in GameData.build_order(player_faction):
				var bdef := GameData.get_structure_def(str(bdef_id))
				if bdef.is_empty():
					continue
				var breason := state.build_disabled_reason(str(bdef_id))
				var short_info := _short_build_info(bdef)
				if str(bdef.get("unlock", "")) == "heavy" and not GameData.is_heavy_unlocked(mission_index):
					short_info = "第一章后解锁"
				var btxt := "%s\n%s\n%s" % [str(bdef.name), short_info, _short_cost_text(int(bdef.cost_gears), int(bdef.cost_aether))]
				var btip := "%s\n消耗：%s\n%s" % [str(bdef.name), _cost_text(int(bdef.cost_gears), int(bdef.cost_aether)), str(bdef.desc)]
				if breason != "":
					btip += "\n[当前无法建造：%s]" % breason
				action_buttons.add_child(_make_action_button(btxt, btip, breason != "", _on_build_pressed.bind(str(bdef_id))))
		# 队列
		if not sdef.produces.is_empty() or has_research:
			action_footer.add_child(Ui.label("队列", 12, Ui.C_MUTED))
			if st.queue.is_empty():
				action_footer.add_child(Ui.label("空", 12, Ui.C_DIM))
			else:
				for i in st.queue.size():
					var item: Dictionary = st.queue[i]
					var qname := ""
					var qprefix := ""
					if str(item.get("kind", "unit")) == "tech":
						var qtdef := GameData.get_tech_def(str(item.def_id))
						qname = str(qtdef.get("name", "研究项目"))
						qprefix = "研究 "
					else:
						var qdef := GameData.get_unit_def(str(item.def_id))
						qname = str(qdef.get("name", "生产项目"))
					var qbtn := Ui.button("%s%s(%d回合) ×" % [qprefix, qname, int(item.turns_left)], "ghost", 12, Vector2(0, 22))
					qbtn.tooltip_text = "点击取消该项研究并返还资源。" if str(item.get("kind", "unit")) == "tech" else "点击取消该项生产并返还资源。"
					qbtn.pressed.connect(_on_cancel_queue_pressed.bind(selected_structure_id, i))
					action_footer.add_child(qbtn)
			if has_research:
				action_footer.add_child(Ui.spacer())
				action_footer.add_child(Ui.label("研究完成后，新单位会在对应建筑中解锁", 11, Ui.C_DIM))
			elif not bool(sdef.is_core):
				action_footer.add_child(Ui.spacer())
				action_footer.add_child(Ui.label("建造请选择前线指挥中心", 11, Ui.C_DIM))
		else:
			if bool(sdef.get("is_turret", false)):
				action_footer.add_child(Ui.label("哨戒机炮会在每个我方回合结束时自动攻击 3 格内的一名敌人。", 12, Ui.C_MUTED))
			elif bool(sdef.get("is_healer", false)):
				action_footer.add_child(Ui.label("战地维修站会在每个我方回合开始时治疗周围 1 格内的友方单位与建筑。", 12, Ui.C_MUTED))
			else:
				action_footer.add_child(Ui.label("该建筑无需下达指令。", 12, Ui.C_MUTED))
		return
	# 无选中
	action_title.text = "行动"
	action_hint.text = "选择部队或建筑"
	action_footer.add_child(Ui.label("选择编队中的单位移动与战斗；选中工兵后点击「修建采集器」，再点击相邻的资源点建立采集器。", 12, Ui.C_MUTED))

func _add_unit_skill_buttons(u: Dictionary, normal_mode: bool) -> void:
	var def := state.get_unit_def(u)
	var skills: Array = def.skills
	for i in skills.size():
		var sk: Dictionary = skills[i]
		var reason := state.skill_disabled_reason(u, i)
		var disabled := reason != ""
		if target_skill_idx == i:
			disabled = false
		var txt := _skill_button_text(u, i)
		var tip := _skill_tooltip_text(u, i)
		var b := _make_action_button(txt, tip, disabled, _on_skill_pressed.bind(i))
		if bool(sk.get("ace", false)) and not state.is_skill_locked(u, sk):
			b.add_theme_stylebox_override("normal", Ui.stylebox(Color("#303a2c"), Ui.C_GOLD, 1, 8, 12, 8))
			b.add_theme_stylebox_override("hover", Ui.stylebox(Color("#3c4634"), Ui.C_GOLD_BRIGHT, 2, 8, 12, 8))
		if target_skill_idx == i:
			b.add_theme_stylebox_override("normal", Ui.stylebox(Color("#243b3a"), Ui.C_GOLD, 2, 8, 12, 8))
			b.add_theme_stylebox_override("hover", Ui.stylebox(Color("#2c4846"), Ui.C_GOLD_BRIGHT, 2, 8, 12, 8))
		action_buttons.add_child(b)

# ---------------------------------------------------------------------------
# 简报、结果与暂停附属
# ---------------------------------------------------------------------------

func _show_briefing() -> void:
	var m: Dictionary = GameData.MISSIONS[mission_index]
	var mi: Dictionary = m[_key()]
	var panel := Ui.panel(Color("#182b25"), Color(Ui.C_GOLD_DIM, 0.85), 16, 30, 24, 1, 12)
	panel.custom_minimum_size = Vector2(720, 0)
	var v := Ui.vbox(10)
	panel.add_child(v)
	var chip_row := Ui.hbox(8)
	v.add_child(chip_row)
	chip_row.add_child(Ui.chip("%s · %s" % [m.chapter, GameData.CAMPAIGNS[_key()].war_title], _accent(), Color(_accent(), 0.1)))
	chip_row.add_child(Ui.spacer())
	chip_row.add_child(Ui.chip("指挥官技能：雷达扫描 / 炮火支援 / 最终方案", Ui.C_GOLD_BRIGHT, Color(Ui.C_GOLD, 0.1)))
	v.add_child(Ui.title_label(str(mi.name), 42, Ui.C_GOLD_BRIGHT))
	v.add_child(Ui.label(str(mi.tagline), 17, _accent().lightened(0.12), "semibold"))
	v.add_child(Ui.hsep(Color(_accent(), 0.28)))
	# 战场简报由战术辅助 AI「爱」来讲
	var ai_box := AiDialogue.new()
	ai_box.configure(GameData.ai_briefing_lines(), 124.0, false)
	ai_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(ai_box)
	var obj_panel := Ui.panel(Color(0.075, 0.125, 0.105, 0.9), Color(_accent(), 0.3), 9, 14, 10)
	v.add_child(obj_panel)
	var ov := Ui.vbox(4)
	obj_panel.add_child(ov)
	ov.add_child(Ui.label("胜利条件", 12, _accent().lightened(0.15), "semibold"))
	ov.add_child(Ui.label(GameData.objective_title(m), 17, Ui.C_TEXT, "semibold"))
	var ob := Ui.label(GameData.objective_brief(m, player_faction), 13, Ui.C_MUTED)
	ob.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ob.custom_minimum_size.x = 630
	ov.add_child(ob)
	var tip_panel := Ui.panel(Color(0.09, 0.14, 0.11, 0.72), Color("#5a7f6f"), 9, 14, 10)
	v.add_child(tip_panel)
	var tv := Ui.vbox(4)
	tip_panel.add_child(tv)
	tv.add_child(Ui.label("作战提示", 12, Ui.C_GOLD, "semibold"))
	var tips := Ui.label("开局建议：选中前线指挥中心，先建造步兵营房并补充机枪兵或炮手，再视资源建造重装工厂、哨戒机炮与轨道科技中心；研究无人战术、磁暴与高级武器后解锁新兵种，最终方案则能投放泰坦。指挥点每回合 +1，雷达扫描、炮火支援与最终方案都在地图上方的战术指挥栏。", 13, Color("#e4e2cf"))
	tips.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tips.custom_minimum_size.x = 630
	tv.add_child(tips)
	var footer := Ui.hbox(10)
	v.add_child(footer)
	footer.add_child(Ui.label("选择部队按 1-9 或点击左侧编队；选中前线指挥中心后可在底部面板生产与建造。", 12, Ui.C_DIM))
	footer.add_child(Ui.spacer())
	var start := Ui.button("开始部署", "primary", 19, Vector2(180, 50))
	start.pressed.connect(func():
		Sound.play("click", -10.0, 0.95)
		main.close_modal()
	)
	footer.add_child(start)
	main.show_modal(panel, false)

func _stat_block(value: String, caption: String, color: Color) -> Control:
	var p := Ui.panel(Color(0.075, 0.12, 0.1, 0.85), Color("#5a7f6f"), 8, 10, 8)
	p.custom_minimum_size = Vector2(104, 72)
	var v := Ui.vbox(0)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(v)
	var l1 := Ui.label(value, 25, color, "title_bold")
	l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l1)
	var l2 := Ui.label(caption, 12, Ui.C_MUTED)
	l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l2)
	return p

func _show_result() -> void:
	if _result_shown:
		return
	_result_shown = true
	_busy = false
	target_skill_idx = -1
	build_def_id = ""
	commander_mode = ""
	_refresh_hud()
	var victory := state.phase == BattleState.PHASE_VICTORY
	var prog_result := {"reward": 0, "unlocked": false}
	if victory:
		prog_result = main.complete_mission(player_faction, mission_index, first_clear)
		_reward_granted = int(prog_result.reward)
		Sound.play("victory", -6.0)
		Sound.play_voice("victory", -5.0)
	else:
		Sound.play("defeat", -7.0)
		Sound.play_voice("defeat", -5.0)
	var m: Dictionary = GameData.MISSIONS[mission_index]
	var mi: Dictionary = m[_key()]
	var border := Ui.C_GOLD if victory else Ui.C_RED
	var panel := Ui.panel(Color("#182b25"), Color(border, 0.75), 16, 30, 26, 1, 14)
	panel.custom_minimum_size = Vector2(760, 0)
	var v := Ui.vbox(10)
	panel.add_child(v)
	var top_row := Ui.hbox(10)
	v.add_child(top_row)
	top_row.add_child(EmblemView.make(player_faction, 70))
	var tv := Ui.vbox(0)
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	top_row.add_child(tv)
	var big := Ui.title_label("大 捷" if victory else "战 败", 58, Ui.C_GOLD_BRIGHT if victory else Ui.C_RED)
	tv.add_child(big)
	tv.add_child(Ui.label("%s · %s" % [m.chapter, str(mi.name)], 16, Ui.C_MUTED))
	top_row.add_child(Ui.spacer())
	var side_tv := Ui.vbox(0)
	side_tv.alignment = BoxContainer.ALIGNMENT_CENTER
	top_row.add_child(side_tv)
	var side1 := Ui.label("战役目标达成" if victory else "前线指挥中心失守", 16, Ui.C_GOLD_BRIGHT if victory else Ui.C_RED, "semibold")
	side1.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	side_tv.add_child(side1)
	var side2 := Ui.label(GameData.objective_title(m), 12, Ui.C_MUTED)
	side2.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	side_tv.add_child(side2)
	v.add_child(Ui.hsep(Color(border, 0.3)))
	var ai_result := AiDialogue.new()
	ai_result.configure([GameData.ai_victory_line() if victory else GameData.ai_defeat_line()], 88.0, true)
	ai_result.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(ai_result)
	var stats_row := Ui.hbox(8)
	stats_row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(stats_row)
	stats_row.add_child(_stat_block(str(state.result_turn if state.result_turn > 0 else state.turn), "作战回合", Ui.C_GOLD_BRIGHT))
	stats_row.add_child(_stat_block(str(int(state.stats.kills)), "击毁敌军", Ui.C_TEAL))
	stats_row.add_child(_stat_block(str(int(state.stats.losses)), "损失单位", Ui.C_RED))
	stats_row.add_child(_stat_block(str(int(state.stats.produced)), "生产单位", Ui.C_TEXT))
	stats_row.add_child(_stat_block(str(int(state.stats.built)), "建造建筑", Ui.C_TEXT))
	stats_row.add_child(_stat_block(str(int(state.stats.captures)), "占领资源点", Ui.C_GREEN))
	if victory:
		var reward_row := Ui.hbox(8)
		v.add_child(reward_row)
		reward_row.add_child(Ui.chip("战役完成 · 战役进度已保存" if bool(prog_result.get("newly_completed", false)) else "再次通关 · 进度已保存", Ui.C_GOLD_BRIGHT, Color(Ui.C_GOLD, 0.12)))
		var hl := Ui.label("进度已自动保存。返回战役地图可再次进入本场战斗；这个版本先完成奥斯塔特这一场战役与这一张地图，之后会继续扩展。", 12, Ui.C_DIM)
		hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(hl)
	else:
		var hint2 := Ui.label("小提示：保护前线指挥中心，用侦察兵获取视野，利用异星植被与残楼高台组织交叉火力；危急时用炮火支援清理扎堆的守军。", 12, Ui.C_DIM)
		hint2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(hint2)
	var btn_row := Ui.hbox(10)
	btn_row.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(btn_row)
	if victory:
		var replay := Ui.button("再次部署", "secondary", 16, Vector2(130, 46))
		replay.pressed.connect(func(): main.call_deferred("start_battle", player_faction, mission_index))
		btn_row.add_child(replay)
		var back := Ui.button("返回战役地图", "primary", 18, Vector2(200, 48))
		back.pressed.connect(func(): main.call_deferred("show_campaign", player_faction))
		btn_row.add_child(back)
	else:
		var back2 := Ui.button("返回战役地图", "secondary", 16, Vector2(160, 46))
		back2.pressed.connect(func(): main.call_deferred("show_campaign", player_faction))
		btn_row.add_child(back2)
		var retry := Ui.button("重新部署", "primary", 18, Vector2(170, 48))
		retry.pressed.connect(func(): main.call_deferred("start_battle", player_faction, mission_index))
		btn_row.add_child(retry)
	main.show_modal(panel, false)

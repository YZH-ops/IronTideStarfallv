class_name ArtGallery
extends Control
## 开发用美术检视页：把所有单位与建筑画在一屏，检查渲染是否正常。
## 通过 --qa=gallery 进入。

var player_faction := GameData.HUMAN

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	queue_redraw()

func _unit_stub(def_id: String, index: int) -> Dictionary:
	var d := GameData.get_unit_def(def_id)
	return {
		"id": index + 1, "def_id": def_id, "art": str(d.art), "faction": int(d.faction),
		"name": str(d.name), "role": str(d.role), "hp": int(d.hp), "max_hp": int(d.hp), "ap": 2,
		"guard": false, "is_boss": bool(d.is_boss)
	}

func _structure_stub(def_id: String, index: int) -> Dictionary:
	var d := GameData.get_structure_def(def_id)
	return {
		"id": 100 + index, "def_id": def_id, "art": str(d.art), "faction": int(d.faction),
		"name": str(d.name), "hp": int(d.hp), "max_hp": int(d.hp),
		"under_construction": false, "is_spawner": false
	}

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#0d110e"))
	draw_rect(Rect2(0, 0, size.x, 62), Color("#080b09"))
	draw_string(Ui.font("title_bold"), Vector2(26, 42), "美术检视 · 奥斯塔特 2107", HORIZONTAL_ALIGNMENT_LEFT, 600, 26, Ui.C_GOLD_BRIGHT)
	draw_string(Ui.font("body"), Vector2(size.x - 420, 38), "人类近未来部队 / 星辉守军 / 基地建筑", HORIZONTAL_ALIGNMENT_LEFT, 400, 13, Ui.C_MUTED)
	var human_ids := ["scout", "engineer", "medic_drone", "mgunner", "grenadier", "sniper", "hound", "tank", "tactical_drone", "electronic_bird", "emp_trooper", "firebug", "teapot", "black_fox", "titan"]
	var enemy_ids := ["lorekeeper", "dancer", "ranger", "mage", "ent", "priestess", "necromancer", "skeleton", "chaos_mage", "astral_marksman", "thunder_mage", "moonsteel_guard", "astral_rider", "astral_colossus"]
	draw_string(Ui.font("semibold"), Vector2(26, 84), "人类远征军", HORIZONTAL_ALIGNMENT_LEFT, 300, 15, Ui.C_TEAL)
	for row in 2:
		for i in 8:
			var idx := row * 8 + i
			if idx >= human_ids.size():
				break
			var c := Vector2(84.0 + float(i) * 150.0, 124.0 + float(row) * 112.0)
			var u := _unit_stub(human_ids[idx], idx)
			var hdef := GameData.get_unit_def(human_ids[idx])
			var is_hboss := bool(hdef.get("is_boss", false))
			var uscale := 0.56 if is_hboss else 0.74
			WarArt.draw_unit(self, c, u, player_faction, false, false, 0.0, uscale, not is_hboss)
			draw_string(Ui.font("semibold"), Vector2(c.x - 68, c.y + 50.0), str(hdef.name), HORIZONTAL_ALIGNMENT_CENTER, 136, 12, Ui.C_TEXT)
			draw_string(Ui.font("latin_light"), Vector2(c.x - 68, c.y + 63.0), human_ids[idx], HORIZONTAL_ALIGNMENT_CENTER, 136, 9, Ui.C_DIM)
	draw_string(Ui.font("semibold"), Vector2(26, 324), "星辉议会", HORIZONTAL_ALIGNMENT_LEFT, 300, 15, Color("#c18a7a"))
	for row in 2:
		for i in 7:
			var idx2 := row * 7 + i
			if idx2 >= enemy_ids.size():
				break
			var c2 := Vector2(110.0 + float(i) * 171.0, 368.0 + float(row) * 112.0)
			var u2 := _unit_stub(enemy_ids[idx2], 20 + idx2)
			var edef := GameData.get_unit_def(enemy_ids[idx2])
			var is_eboss := bool(edef.get("is_boss", false))
			var escale := 0.56 if is_eboss else 0.74
			WarArt.draw_unit(self, c2, u2, player_faction, false, false, 0.0, escale, not is_eboss)
			draw_string(Ui.font("semibold"), Vector2(c2.x - 80, c2.y + 50.0), str(edef.name), HORIZONTAL_ALIGNMENT_CENTER, 160, 12, Ui.C_TEXT)
			draw_string(Ui.font("latin_light"), Vector2(c2.x - 80, c2.y + 63.0), enemy_ids[idx2], HORIZONTAL_ALIGNMENT_CENTER, 160, 9, Ui.C_DIM)
	draw_string(Ui.font("semibold"), Vector2(26, 576), "人类基地", HORIZONTAL_ALIGNMENT_LEFT, 300, 15, Ui.C_TEAL)
	var human_structure_ids := ["core_h", "workshop_h", "heavy_h", "tech_h", "turret_h", "repair_h", "collector_h"]
	var spacing: float = (size.x - 160.0) / float(max(1, human_structure_ids.size() - 1))
	for i in human_structure_ids.size():
		var c3 := Vector2(80.0 + float(i) * spacing, 630.0)
		var st := _structure_stub(human_structure_ids[i], i)
		WarArt.draw_structure(self, c3, st, player_faction, false, false, 0.0, 0.68, true)
		draw_string(Ui.font("semibold"), Vector2(c3.x - 84, 690), str(GameData.get_structure_def(st.def_id).name), HORIZONTAL_ALIGNMENT_CENTER, 168, 12, Ui.C_TEXT)
	draw_string(Ui.font("semibold"), Vector2(26, 712), "星辉建筑", HORIZONTAL_ALIGNMENT_LEFT, 300, 15, Color("#c18a7a"))
	var enemy_structures := ["core_e", "altar_e", "grove_e", "sanctum_e", "tower_e", "fountain_e", "bastion_e", "prism_e"]
	var spacing2: float = (size.x - 160.0) / float(max(1, enemy_structures.size() - 1))
	for i in enemy_structures.size():
		var c4 := Vector2(80.0 + float(i) * spacing2, 766.0)
		var st2 := _structure_stub(enemy_structures[i], 20 + i)
		WarArt.draw_structure(self, c4, st2, player_faction, false, false, 0.0, 0.60, true)
		draw_string(Ui.font("semibold"), Vector2(c4.x - 84, 826), str(GameData.get_structure_def(enemy_structures[i]).name), HORIZONTAL_ALIGNMENT_CENTER, 168, 12, Ui.C_TEXT)

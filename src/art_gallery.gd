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
	var human_ids := ["scout", "engineer", "medic_drone", "mgunner", "grenadier", "sniper", "hound", "tank"]
	var enemy_ids := ["lorekeeper", "dancer", "ranger", "mage", "ent", "priestess"]
	draw_string(Ui.font("semibold"), Vector2(26, 92), "人类远征军", HORIZONTAL_ALIGNMENT_LEFT, 300, 16, Ui.C_TEAL)
	for i in human_ids.size():
		var c := Vector2(92.0 + float(i) * 138.0, 198.0)
		var u := _unit_stub(human_ids[i], i)
		WarArt.draw_unit(self, c, u, player_faction, false, false, 0.0, 1.05, true)
		draw_string(Ui.font("semibold"), Vector2(c.x - 66, 262), str(GameData.get_unit_def(human_ids[i]).name), HORIZONTAL_ALIGNMENT_CENTER, 132, 14, Ui.C_TEXT)
		draw_string(Ui.font("latin_light"), Vector2(c.x - 66, 278), human_ids[i], HORIZONTAL_ALIGNMENT_CENTER, 132, 10, Ui.C_DIM)
	draw_string(Ui.font("semibold"), Vector2(26, 326), "星辉议会", HORIZONTAL_ALIGNMENT_LEFT, 300, 16, Color("#c18a7a"))
	for i in enemy_ids.size():
		var c2 := Vector2(92.0 + float(i) * 138.0, 432.0)
		var u2 := _unit_stub(enemy_ids[i], 20 + i)
		WarArt.draw_unit(self, c2, u2, player_faction, false, false, 0.0, 1.05, true)
		draw_string(Ui.font("semibold"), Vector2(c2.x - 66, 496), str(GameData.get_unit_def(enemy_ids[i]).name), HORIZONTAL_ALIGNMENT_CENTER, 132, 14, Ui.C_TEXT)
		draw_string(Ui.font("latin_light"), Vector2(c2.x - 66, 512), enemy_ids[i], HORIZONTAL_ALIGNMENT_CENTER, 132, 10, Ui.C_DIM)
	draw_string(Ui.font("semibold"), Vector2(26, 562), "人类基地", HORIZONTAL_ALIGNMENT_LEFT, 300, 16, Ui.C_TEAL)
	var human_structure_ids := ["core_h", "workshop_h", "heavy_h", "turret_h", "repair_h", "collector_h"]
	var max_count: int = max(human_structure_ids.size(), 7)
	var spacing: float = (size.x - 160.0) / float(max(1, max_count - 1))
	for i in human_structure_ids.size():
		var c3 := Vector2(80.0 + float(i) * spacing, 700.0)
		var st := _structure_stub(human_structure_ids[i], i)
		WarArt.draw_structure(self, c3, st, player_faction, false, false, 0.0, 0.92 if str(st.def_id) != "collector_h" else 1.0, true)
		draw_string(Ui.font("semibold"), Vector2(c3.x - 84, 770), str(GameData.get_structure_def(st.def_id).name), HORIZONTAL_ALIGNMENT_CENTER, 168, 13, Ui.C_TEXT)
	draw_string(Ui.font("semibold"), Vector2(26, 812), "星辉建筑", HORIZONTAL_ALIGNMENT_LEFT, 300, 16, Color("#c18a7a"))
	var enemy_structures := ["core_e", "altar_e", "grove_e", "tower_e", "fountain_e", "bastion_e", "prism_e"]
	for i in enemy_structures.size():
		var c4 := Vector2(80.0 + float(i) * spacing, 852.0)
		var st2 := _structure_stub(enemy_structures[i], 20 + i)
		WarArt.draw_structure(self, c4, st2, player_faction, false, false, 0.0, 0.70, true)
		draw_string(Ui.font("semibold"), Vector2(c4.x - 84, 910), str(GameData.get_structure_def(enemy_structures[i]).name), HORIZONTAL_ALIGNMENT_CENTER, 168, 12, Ui.C_TEXT)

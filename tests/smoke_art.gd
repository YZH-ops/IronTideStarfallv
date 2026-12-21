extends SceneTree
func _init():
	var paths = ["res://src/ui.gd","res://src/game_data.gd","res://src/battle_state.gd","res://src/art.gd","res://src/unit_art.gd","res://src/battle_world.gd","res://src/glyph.gd","res://src/emblem_view.gd","res://src/roster_card.gd","res://src/selection_card.gd","res://src/minimap.gd","res://src/backdrop.gd","res://src/route_map.gd"]
	for p in paths:
		var s = load(p)
		print("loaded ", p, " => ", s != null)
	var w = BattleWorld.new()
	print("layout ", w.compute_layout(20, 14))
	w.free()
	print("SMOKE OK")
	quit(0)

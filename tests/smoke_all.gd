extends SceneTree
func _init():
	var paths = ["res://src/ui.gd","res://src/game_data.gd","res://src/battle_state.gd","res://src/art.gd","res://src/unit_art.gd","res://src/battle_world.gd","res://src/glyph.gd","res://src/emblem_view.gd","res://src/roster_card.gd","res://src/selection_card.gd","res://src/minimap.gd","res://src/backdrop.gd","res://src/route_map.gd","res://src/title_screen.gd","res://src/faction_select_screen.gd","res://src/campaign_screen.gd","res://src/battle_screen.gd","res://src/main.gd","res://src/sound.gd"]
	var ok=true
	for p in paths:
		var s = load(p)
		if s == null:
			ok=false; print("FAILED ", p)
	print("COMPILE SMOKE ", "OK" if ok else "FAILED")
	quit(0 if ok else 1)

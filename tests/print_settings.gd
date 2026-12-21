extends SceneTree
func _init():
	print("treat=", ProjectSettings.get_setting("debug/gdscript/warnings/treat_warnings_as_errors"))
	print("inference=", ProjectSettings.get_setting("debug/gdscript/warnings/inference_on_variant"))
	print("enable=", ProjectSettings.get_setting("debug/gdscript/warnings/enable"))
	quit()

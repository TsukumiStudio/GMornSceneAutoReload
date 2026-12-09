extends SceneTree


func _initialize() -> void:
	var plugin_script := load("res://addons/gmorn_scene_auto_reload/plugin.gd")
	assert(plugin_script != null, "EditorPluginスクリプトを読み込めない")
	var config := ConfigFile.new()
	assert(config.load("res://addons/gmorn_scene_auto_reload/plugin.cfg") == OK,
		"plugin.cfgを読み込めない")
	assert(config.get_value("plugin", "name") == "GMornSceneAutoReload",
		"プラグイン名が一致しない")
	var path := "res://.godot/verify_refresh_result"
	var error: Error = plugin_script._write_result(path, "verify", "blocked", "unsaved")
	var response: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if error != OK or response != {"id": "verify", "status": "blocked", "message": "unsaved"}:
		push_error("Explicit refresh result does not preserve the request ID and status")
		quit(1)
		return
	DirAccess.remove_absolute(path)
	print("GMORN SCENE AUTO RELOAD VERIFY: PASS")
	quit(0)

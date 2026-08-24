extends SceneTree


func _initialize() -> void:
	var plugin_script := load("res://addons/gmorn_scene_auto_reload/plugin.gd")
	assert(plugin_script != null, "EditorPluginスクリプトを読み込めない")
	var config := ConfigFile.new()
	assert(config.load("res://addons/gmorn_scene_auto_reload/plugin.cfg") == OK,
		"plugin.cfgを読み込めない")
	assert(config.get_value("plugin", "name") == "GMornSceneAutoReload",
		"プラグイン名が一致しない")
	print("GMORN SCENE AUTO RELOAD VERIFY: PASS")
	quit(0)

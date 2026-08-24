@tool
extends EditorPlugin

const IMPORT_WHEN_UNFOCUSED_SETTING := \
	"interface/editor/behavior/import_resources_when_unfocused"
const SAVE_ON_FOCUS_LOSS_SETTING := \
	"interface/editor/behavior/save_on_focus_loss"

var _reload_queued := false


func _enter_tree() -> void:
	var filesystem := EditorInterface.get_resource_filesystem()
	if not filesystem.resources_reload.is_connected(_on_resources_reload):
		filesystem.resources_reload.connect(_on_resources_reload)
	var settings := EditorInterface.get_editor_settings()
	if not bool(settings.get_setting(IMPORT_WHEN_UNFOCUSED_SETTING)):
		settings.set_setting(IMPORT_WHEN_UNFOCUSED_SETTING, true)
	if not bool(settings.get_setting(SAVE_ON_FOCUS_LOSS_SETTING)):
		settings.set_setting(SAVE_ON_FOCUS_LOSS_SETTING, true)


func _exit_tree() -> void:
	var filesystem := EditorInterface.get_resource_filesystem()
	if filesystem.resources_reload.is_connected(_on_resources_reload):
		filesystem.resources_reload.disconnect(_on_resources_reload)


func _on_resources_reload(paths: PackedStringArray) -> void:
	if _reload_queued:
		return
	var scene_changed := false
	for path in paths:
		if path.ends_with(".tscn"):
			scene_changed = true
			break
	if not scene_changed:
		return
	_reload_queued = true
	_reload_saved_open_scenes.call_deferred()


func _reload_saved_open_scenes() -> void:
	_reload_queued = false
	var unsaved := EditorInterface.get_unsaved_scenes()
	var reloaded := PackedStringArray()
	for path in EditorInterface.get_open_scenes():
		if unsaved.has(path):
			push_warning("外部変更を検出しましたが、未保存のため再読込を保留: %s" % path)
			continue
		EditorInterface.reload_scene_from_path(path)
		reloaded.append(path)
	if not reloaded.is_empty():
		print("外部変更によりシーンを自動再読込: %s" % ", ".join(reloaded))

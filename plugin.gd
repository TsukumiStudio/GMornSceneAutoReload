@tool
extends EditorPlugin

const IMPORT_WHEN_UNFOCUSED_SETTING := \
	"interface/editor/behavior/import_resources_when_unfocused"
const SAVE_ON_FOCUS_LOSS_SETTING := \
	"interface/editor/behavior/save_on_focus_loss"

const REQUEST := "res://.godot/editor_refresh.request"
const RESULT := "res://.godot/editor_refresh.result"
const MENU := "外部変更を反映"

var _reload_queued := false
var _request_elapsed := 0.0
var _refreshing := false


func _enter_tree() -> void:
	add_tool_menu_item(MENU, _refresh.bind("menu"))
	set_process(DisplayServer.get_name() != "headless")
	var filesystem := EditorInterface.get_resource_filesystem()
	if not filesystem.resources_reload.is_connected(_on_resources_reload):
		filesystem.resources_reload.connect(_on_resources_reload)
	var settings := EditorInterface.get_editor_settings()
	if not bool(settings.get_setting(IMPORT_WHEN_UNFOCUSED_SETTING)):
		settings.set_setting(IMPORT_WHEN_UNFOCUSED_SETTING, true)
	if not bool(settings.get_setting(SAVE_ON_FOCUS_LOSS_SETTING)):
		settings.set_setting(SAVE_ON_FOCUS_LOSS_SETTING, true)


func _exit_tree() -> void:
	remove_tool_menu_item(MENU)
	set_process(false)
	var filesystem := EditorInterface.get_resource_filesystem()
	if filesystem.resources_reload.is_connected(_on_resources_reload):
		filesystem.resources_reload.disconnect(_on_resources_reload)


func _on_resources_reload(paths: PackedStringArray) -> void:
	if _reload_queued or _refreshing:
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
	if _refreshing:
		return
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


func _process(delta: float) -> void:
	_request_elapsed += delta
	if _request_elapsed >= 0.5:
		_request_elapsed = 0.0
		_poll_request()

func _poll_request() -> void:
	if _refreshing or not FileAccess.file_exists(REQUEST):
		return
	var request_id := FileAccess.get_file_as_string(REQUEST).strip_edges()
	if DirAccess.remove_absolute(REQUEST) != OK:
		return
	_refresh(request_id)

func _refresh(request_id: String) -> void:
	if _refreshing:
		return
	_refreshing = true
	if _blocked(request_id):
		return
	var filesystem := EditorInterface.get_resource_filesystem()
	while filesystem.is_scanning():
		await get_tree().process_frame
	filesystem.scan()
	while filesystem.is_scanning():
		await get_tree().process_frame
	if _blocked(request_id):
		return
	var scenes := EditorInterface.get_open_scenes()
	for path in scenes:
		# 親だけでなく、継承元・instance・Themeのキャッシュも更新する。
		if ResourceLoader.load(path, "PackedScene", ResourceLoader.CACHE_MODE_REPLACE_DEEP) == null:
			_finish(request_id, "failed", "シーンを読み込めません: " + path)
			return
		EditorInterface.reload_scene_from_path(path)
	_finish(request_id, "updated", "%d件のシーンを再読込しました。" % scenes.size())

func _blocked(request_id: String) -> bool:
	if EditorInterface.is_playing_scene():
		_finish(request_id, "blocked", "ゲーム実行中のため更新を保留しました。停止後に再実行してください。")
		return true
	var unsaved := EditorInterface.get_unsaved_scenes()
	if not unsaved.is_empty():
		_finish(request_id, "blocked", "未保存の編集を保持しました。保存内容を確認してから再実行してください: " + ", ".join(unsaved))
		return true
	return false

func _finish(request_id: String, status: String, message: String) -> void:
	var error := _write_result(RESULT, request_id, status, message)
	if error != OK:
		push_warning("Editor refresh result could not be written: %s" % error_string(error))
	print("Editor Refresh: " + message)
	_refreshing = false


static func _write_result(path: String, request_id: String, status: String, message: String) -> Error:
	var temporary := path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify({"id": request_id, "status": status, "message": message}))
	file.close()
	return DirAccess.rename_absolute(temporary, path)

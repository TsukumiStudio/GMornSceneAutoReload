@tool
extends "plugin.gd"


func _enter_tree() -> void:
	super()
	_verify_refresh.call_deferred()


func _verify_refresh() -> void:
	var filesystem := EditorInterface.get_resource_filesystem()
	await get_tree().process_frame
	while filesystem.is_scanning():
		await get_tree().process_frame
	EditorInterface.open_scene_from_path("res://verify_scene.tscn")
	if not await _check_request("verify-saved", "updated"):
		get_tree().quit(1)
		return
	EditorInterface.mark_scene_as_unsaved()
	if not await _check_request("verify-dirty", "blocked"):
		get_tree().quit(1)
		return
	print("GMORN EXPLICIT REFRESH VERIFY: PASS")
	get_tree().quit(0)


func _check_request(id: String, expected: String) -> bool:
	var file := FileAccess.open(REQUEST, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(id)
	file.close()
	_poll_request()
	for frame in 300:
		var response: Variant = JSON.parse_string(FileAccess.get_file_as_string(RESULT)) if FileAccess.file_exists(RESULT) else null
		if response is Dictionary and response.get("id") == id:
			if response.get("status") == expected and not FileAccess.file_exists(REQUEST):
				return true
			break
		await get_tree().process_frame
	push_error("Explicit refresh did not return '%s' for %s" % [expected, id])
	return false

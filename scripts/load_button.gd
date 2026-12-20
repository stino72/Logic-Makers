class_name LoadButton
extends QuickBarButton

var file_access_web: FileAccessWeb = FileAccessWeb.new()

func _ready() -> void:
	file_access_web.load_started.connect(_on_file_load_started)
	file_access_web.loaded.connect(_on_file_loaded_web)
	file_access_web.progress.connect(_on_progress)
	file_access_web.error.connect(_on_error)


func _on_pressed() -> void:
	if SaveManager.has_objects_to_save():
		Global.notif.show_notifcation("Deleting", "If you load a file all your current work will be deleted. Are you sure?")
		Global.notif.show_option_1("Yes", true, load_file)
		Global.notif.show_option_2("No")
	else:
		load_file()


func load_file() -> void:
	if OS.get_name() == "Web":
		file_access_web.open(".json")
	else:
		DisplayServer.file_dialog_show("Load file", "res://local save files/", "",
		false, DisplayServer.FILE_DIALOG_MODE_OPEN_FILE, ["*.json"], loaded_file_app)


func _on_file_load_started(file_name: String) -> void:
	print(file_name)
	Global.notif.show_notifcation("Loading File", "Loading File: " + file_name + ", please wait")
	Global.notif.show_loading_bar()


func _on_error(error_message: String) -> void:
	Global.notif.show_notifcation("Load Error", "[b]Error: [/b]" + error_message)
	Global.notif.show_option_1("Ok")


func _on_progress(current_bytes: int, total_bytes: int) -> void:
	var percentage: float = float(current_bytes) / float(total_bytes) * 100
	Global.notif.update_loading_bar(percentage)


func _on_file_loaded_web(file_name: String, _type: String, base64_data: String) -> void:
	Global.notif.hide_notifcation()
	var error: SaveManager.LOAD_ERROR = await SaveManager.load_file(Marshalls.base64_to_utf8(base64_data))
	if error == SaveManager.LOAD_ERROR.load_completed:
		Global.loaded_file_name = file_name
	set_notification(error)


func loaded_file_app(status: bool, selected_paths: PackedStringArray, _selected_filter_index: int) -> void:
	if status:
		var path: String = selected_paths[0]

		var error: SaveManager.LOAD_ERROR = await SaveManager.load_from_disk(path)
		if error == SaveManager.LOAD_ERROR.load_completed:
			Global.loaded_file_name = path.get_file()
			Global.loaded_file_path = path.get_base_dir()

		set_notification(error)


func set_notification(error: SaveManager.LOAD_ERROR, launch_arg: bool = false) -> void:
	match error:
		SaveManager.LOAD_ERROR.load_completed:
			Global.notif.show_notifcation("Load", "Loading completed")
		SaveManager.LOAD_ERROR.old_version:
			Global.notif.show_notifcation("Load", "Loading completed \n[b]WARNING:[/b] The File that was loaded was made in a older version, it might not have loaded correctly")
		SaveManager.LOAD_ERROR.file_doesnt_exist:
			Global.notif.show_notifcation("Load", "[b]Load Failed:[/b] File does not exist")
		SaveManager.LOAD_ERROR.is_preview:
			Global.notif.show_notifcation("Load", "[b]Load Failed:[/b] Cant load a file when in preview mode")
		SaveManager.LOAD_ERROR.gates_left:
			Global.notif.show_notifcation("Load", "[b]Load Failed:[/b] Gates left in build mode")
		SaveManager.LOAD_ERROR.connections_left:
			Global.notif.show_notifcation("Load", "[b]Load Failed:[/b] Connections left in build mode")
		SaveManager.LOAD_ERROR.parse_error when launch_arg == false:
			Global.notif.show_notifcation("Load", "[b]Load Failed:[/b] JSON parse error")
		SaveManager.LOAD_ERROR.parse_error when launch_arg == true:
			Global.notif.show_notifcation("Load", "[b]Load Failed:[/b] JSON parse error\nDiscord sometimes truncates the links on embeds, Try clicking the actual link.")
		SaveManager.LOAD_ERROR.invalid_file:
			Global.notif.show_notifcation("Load", "[b]Load Failed:[/b] Invalid Json file")

	Global.notif.show_option_1("Ok")

extends Button

@onready var button_icon: TextureRect = $icon

@onready var panel: Panel = $Panel

var file_access_web: FileAccessWeb = FileAccessWeb.new()

func _ready() -> void:
	file_access_web.load_started.connect(_on_file_load_started)
	file_access_web.loaded.connect(_on_file_loaded_web)
	file_access_web.progress.connect(_on_progress)
	file_access_web.error.connect(_on_error)


func _on_pressed() -> void:
	if OS.get_name() == "Web":
		file_access_web.open(".json")
	else:
		DisplayServer.file_dialog_show("Load file", 
		"res://local save files/", "", 
		false, DisplayServer.FILE_DIALOG_MODE_OPEN_FILE, ["*.json"], loaded_file_app)


func _on_file_load_started(file_name: String) -> void:
	print(file_name)


func _on_error(error_message: String) -> void:
	printerr(error_message)


func _on_progress(current_bytes: int, total_bytes: int) -> void:
	var percentage: float = float(current_bytes) / float(total_bytes) * 100
	prints(percentage, total_bytes)


func _on_file_loaded_web(file_name: String, _type: String, base64_data: String) -> void:
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	buildzone.save_manager.load_file(Marshalls.base64_to_utf8(base64_data))
	Global.loaded_file_name = file_name


func loaded_file_app(status: bool, selected_paths: PackedStringArray, _selected_filter_index: int) -> void:
	if status:
		var path: String = selected_paths[0]
		
		var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
		buildzone.save_manager.load_from_disk(path)
		
		Global.loaded_file_name = path.get_file()
		Global.loaded_file_path = path.get_base_dir()


func _on_close_button_pressed() -> void:
	button_pressed = false

func _on_mouse_entered() -> void:
	panel.show()

func _on_mouse_exited() -> void:
	panel.hide()

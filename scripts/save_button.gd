extends Button

const EMPTY_FILE_NAME_MESSAGE = "File name can not be empty"
const INVALID_CHAR_MESSAGE = "File name has invalid characters"
const NOTHING_TO_SAVE_MESSAGE = "Nothing to Save"
const VALID_FILE_NAME = "File name is valid"

@onready var button_icon: TextureRect = $icon

@onready var menu: NinePatchRect = $menu
@onready var panel: Panel = $Panel

@onready var line_edit: LineEdit = $"menu/save button/VBoxContainer/LineEdit"
@onready var info_label: Label = $"menu/save button/VBoxContainer/info label"
@onready var save_button: Button = $"menu/save button/VBoxContainer/save button"

func _ready() -> void:
	menu.hide()
	toggle_mode = true if OS.get_name() == "Web" else false


func _on_close_button_pressed() -> void:
	button_pressed = false


func _on_toggled(toggled_on: bool) -> void:
	if OS.get_name() != "Web":
		return
	
	line_edit.text = Global.loaded_file_name
	is_file_name_valid(line_edit.text)
	menu.visible = toggled_on
	var mat: ShaderMaterial = button_icon.material
	mat.set_shader_parameter("modulate", toggled_on)


func _on_pressed() -> void:
	if OS.get_name() == "Web":
		return
	
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	if not buildzone.save_manager.has_objects_to_save():
		return
	
	DisplayServer.file_dialog_show("Load file", 
	Global.loaded_file_path, Global.loaded_file_name, 
	false, DisplayServer.FILE_DIALOG_MODE_SAVE_FILE, ["*.json"], saved_file)


func _on_save_button_pressed() -> void:
	if OS.get_name() != "Web":
		return
	
	if is_file_name_valid(line_edit.text):
		var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
		var error: SaveManager.SAVE_ERROR = buildzone.save_manager.save_to_web(line_edit.text)
		if error == SaveManager.SAVE_ERROR.save_completed:
			button_pressed = false
			Global.loaded_file_name = line_edit.text


func _on_line_edit_text_changed(new_text: String) -> void:
	is_file_name_valid(new_text)


func is_file_name_valid(file_name: String) -> bool:
	if file_name == "":
		info_label.text = EMPTY_FILE_NAME_MESSAGE
		save_button.disabled = true
		return false
	
	if not file_name.is_valid_filename():
		info_label.text = INVALID_CHAR_MESSAGE
		save_button.disabled = true
		return false
	
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	if not buildzone.save_manager.has_objects_to_save():
		info_label.text = NOTHING_TO_SAVE_MESSAGE
		save_button.disabled = true
		return false
	
	info_label.text = VALID_FILE_NAME
	save_button.disabled = false
	return true


func saved_file(status: bool, selected_paths: PackedStringArray, _selected_filter_index: int) -> void:
	if status:
		var path: String = selected_paths[0]
		if not path.ends_with(".json"):
			path += ".json"
		
		var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
		var error: SaveManager.SAVE_ERROR = buildzone.save_manager.save_to_disk(path)
		if error == SaveManager.SAVE_ERROR.save_completed:
			Global.loaded_file_name = path.get_file()
			Global.loaded_file_path = path.get_base_dir()


func _on_line_edit_text_submitted(_new_text: String) -> void:
	Global.is_editing_text = false


func _on_line_edit_focus_exited() -> void:
	Global.is_editing_text = false


func _on_line_edit_focus_entered() -> void:
	Global.is_editing_text = true


func _on_mouse_entered() -> void:
	panel.show()

func _on_mouse_exited() -> void:
	panel.hide()

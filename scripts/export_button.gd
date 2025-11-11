extends Button

const EMPTY_FILE_NAME_MESSAGE = "File path can not be empty"
const INVALID_CHAR_MESSAGE = "File path has invalid characters"
const NOTHING_TO_SAVE_MESSAGE = "Nothing to Export"
const VALID_FILE_NAME = "File path is valid"

var selected_path: String = ""

@onready var panel: Panel = $Panel
@onready var menu: NinePatchRect = $menu
@onready var button_icon: TextureRect = $icon
@onready var location_edit: LineEdit = $"menu/app layout/VBoxContainer/location edit"

#@onready var name_edit: LineEdit = $"menu/save button/VBoxContainer/name edit"
@onready var slider: HSlider = $"menu/app layout/VBoxContainer/scale slider/background/Slider"
@onready var info_label: Label = $"menu/app layout/VBoxContainer/info label"
@onready var export_button: Button = $"menu/app layout/VBoxContainer/export button"


func _ready() -> void:
	#selected_path = OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	location_edit.text = "Select Path"
	is_file_name_valid(selected_path.get_file())


func _on_close_button_pressed() -> void:
	button_pressed = false


func _on_toggled(toggled_on: bool) -> void:
	menu.visible = toggled_on
	var mat: ShaderMaterial = button_icon.material
	mat.set_shader_parameter("modulate", toggled_on)
	is_file_name_valid(selected_path.get_file())


func _on_mouse_entered() -> void:
	panel.show()


func _on_mouse_exited() -> void:
	panel.hide()


func _on_location_button_pressed() -> void:
	if OS.get_name() == "Web":
		return
	
	var path: String
	if not selected_path:
		path = "res://local save files/Logic diagram.png"
	else:
		path = selected_path
	
	DisplayServer.file_dialog_show("Export Image", path.get_base_dir(), path.get_file(), 
	false, DisplayServer.FILE_DIALOG_MODE_SAVE_FILE, ["*.png"], set_file_location)


func set_file_location(status: bool, selected_paths: PackedStringArray, _selected_filter_index: int) -> void:
	if status:
		selected_path = selected_paths[0]
		location_edit.text = selected_path
		is_file_name_valid(selected_path.get_file())


func _on_save_button_pressed() -> void:
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	if not is_file_name_valid(selected_path.get_file()):
		return
	
	if OS.get_name() == "Web":
		return
	else:
		buildzone.image_export_manager.export_image(selected_path, slider.value)


func is_file_name_valid(file_name: String) -> bool:
	if file_name == "":
		info_label.text = EMPTY_FILE_NAME_MESSAGE
		export_button.disabled = true
		return false
	
	if not file_name.is_valid_filename():
		info_label.text = INVALID_CHAR_MESSAGE
		export_button.disabled = true
		return false
	
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	if not buildzone.save_manager.has_objects_to_save():
		info_label.text = NOTHING_TO_SAVE_MESSAGE
		export_button.disabled = true
		return false
	
	info_label.text = VALID_FILE_NAME
	export_button.disabled = false
	return true


func _on_location_edit_text_changed(_new_text: String) -> void:
	if selected_path:
		location_edit.text = selected_path
	else:
		location_edit.text = "Select Path"

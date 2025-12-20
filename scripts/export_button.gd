extends QuickBarButton

const EMPTY_FILE_NAME_MESSAGE = "File name can not be empty"
const INVALID_CHAR_MESSAGE = "File name has invalid characters"
const NOTHING_TO_SAVE_MESSAGE = "Nothing to Export"
const VALID_FILE_NAME = "File name is valid"

var selected_path: String = ""
var selected_name: String = ""

var last_text_mobile: String = ""

@onready var location_edit: LineEdit = $"menu/app layout/VBoxContainer/location edit"

#@onready var name_edit: LineEdit = $"menu/save button/VBoxContainer/name edit"
@onready var slider: HSlider = $"menu/app layout/VBoxContainer/scale slider/background/Slider"
@onready var info_label: Label = $"menu/app layout/VBoxContainer/info label"
@onready var export_button: Button = $"menu/app layout/VBoxContainer/export button"

@onready var location_label: Label = $"menu/app layout/VBoxContainer/location label"
@onready var location_button: Button = $"menu/app layout/VBoxContainer/location button"

func _ready() -> void:
	if OS.get_name() == "Web":
		location_label.text = "File Name:"
		location_edit.text = "Logic Diagram.png"
		location_edit.editable = true
		selected_name = location_edit.text
		location_button.hide()
		menu.size.y = 216
	else:
		location_edit.text = "Select Path"


func _process(_delta: float) -> void:
	location_edit.caret_column = Global.clamp_caret(location_edit.caret_column, location_edit.text)
	if Global.is_mobile and menu.visible:
		if location_edit.text != last_text_mobile:
			_on_location_edit_text_changed(location_edit.text)
			last_text_mobile = location_edit.text


func _on_toggled(_toggled_on: bool) -> void:
	is_file_name_valid(selected_name)


func _on_save_button_pressed() -> void:
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	if not is_file_name_valid(selected_name):
		return
	
	if OS.get_name() == "Web":
		buildzone.image_export_manager.export_image_web(selected_name, slider.value)
	else:
		buildzone.image_export_manager.export_image_app(selected_path + "/" + selected_name, slider.value)


func _on_location_button_pressed() -> void:
	if OS.get_name() == "Web":
		return
	
	var path: String
	if not selected_path:
		path = OS.get_system_dir(OS.SYSTEM_DIR_PICTURES) + "/Logic diagram.png"
	else:
		path = selected_path + "/" + selected_name
	
	DisplayServer.file_dialog_show("Export Image", path.get_base_dir(), path.get_file(), 
	false, DisplayServer.FILE_DIALOG_MODE_SAVE_FILE, ["*.png"], set_file_location)


func set_file_location(status: bool, selected_paths: PackedStringArray, _selected_filter_index: int) -> void:
	if status:
		print(selected_paths[0])
		selected_path = selected_paths[0].get_base_dir()
		selected_name = selected_paths[0].get_file()
		location_edit.text = selected_path + "/" + selected_name
		is_file_name_valid(selected_name)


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


func _on_location_edit_text_changed(new_text: String) -> void:
	if OS.get_name() == "Web":
		var caret_pos: int = location_edit.caret_column
		new_text = Global.add_extension(new_text, "png")
		location_edit.text = new_text
		location_edit.caret_column = Global.clamp_caret(caret_pos, new_text)
		selected_name = new_text
		is_file_name_valid(new_text)
	else:
		if selected_path:
			location_edit.text = selected_path + "/" + selected_name
		else:
			location_edit.text = "Select Path"


func _on_location_edit_focus_entered() -> void:
	Global.is_editing_text = true
	if Global.is_mobile:
		location_edit.caret_force_displayed = true
		location_edit.caret_column = location_edit.text.length() - 4


func _on_location_edit_focus_exited() -> void:
	Global.is_editing_text = false
	if Global.is_mobile:
		location_edit.caret_force_displayed = false


func _on_location_edit_text_submitted(_new_text: String) -> void:
	Global.is_editing_text = false

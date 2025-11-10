extends Control

const FILE_PATH = "res://local save files/{name}.json"

const EMPTY_FILE_NAME_MESSAGE = "File name can not be empty"
const INVALID_CHAR_MESSAGE = "File name has invalid characters"
const ALREADY_EXISTS_MESSAGE = "File name already exists"
const VALID_FILE_NAME = "File name is valid"

@onready var line_edit: LineEdit = $VBoxContainer/LineEdit
@onready var info_label: Label = $"VBoxContainer/info label"
@onready var button: Button = $VBoxContainer/Button
@onready var save_button: Button = $"../.."

func _ready() -> void:
	_on_line_edit_text_changed(line_edit.text)


func _on_line_edit_text_changed(new_text: String) -> void:
	is_file_name_valid(new_text)


func is_file_name_valid(file_name: String) -> bool:
	if file_name == "":
		info_label.text = EMPTY_FILE_NAME_MESSAGE
		button.disabled = true
		return false
	
	if not file_name.is_valid_filename():
		info_label.text = INVALID_CHAR_MESSAGE
		button.disabled = true
		return false
	
	if FileAccess.file_exists(FILE_PATH.format({"name": file_name})):
		info_label.text = ALREADY_EXISTS_MESSAGE
		button.disabled = false
		return true
	
	info_label.text = VALID_FILE_NAME
	button.disabled = false
	return true


func _on_button_pressed() -> void:
	if is_file_name_valid(line_edit.text):
		var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
		var error: SaveManager.SAVE_ERROR = buildzone.save_manager.save(FILE_PATH.format({"name": line_edit.text}))
		if error == SaveManager.SAVE_ERROR.save_completed:
			save_button.button_pressed = false


func _on_line_edit_text_submitted(_new_text: String) -> void:
	Global.is_editing_text = false
	print("false")


func _on_line_edit_focus_exited() -> void:
	Global.is_editing_text = false
	print("false")


func _on_line_edit_focus_entered() -> void:
	Global.is_editing_text = true
	print("true")
